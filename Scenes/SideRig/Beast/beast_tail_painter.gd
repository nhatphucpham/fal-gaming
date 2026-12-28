class_name BeastTailPainter
extends RefCounted
## Paints tails by kind: a horse's hair, a cow's tuft, the round tail of
## cats, the brush of wolf and fox, a pig's curl, and the fan of the nine
## tailed fox.

const _LAST: int = BeastTail.JOINTS


static func paint(pen: BeastPen, frame: BeastFrame, coat: BeastCoat, tail: BeastTail, clock: float) -> void:
	var kind := frame.kind
	var points := tail.get_points(frame)
	match kind.tail_id:
		&"hair":
			_paint_hair(pen, kind, coat, points)
		&"tuft":
			_paint_tuft(pen, kind, coat, points)
		&"round":
			_paint_round(pen, kind, coat, points)
		&"brush":
			_paint_brush(pen, kind, coat, points, tail.angles[-1])
		&"curl":
			_paint_curl(pen, frame, coat, clock)
		&"nine":
			_paint_nine(pen, frame, coat, tail.angles, clock)


# A tube along the tail; `get_width` gives its half width from root 0 to tip
# 1.
static func _get_tube(points: PackedVector2Array, get_width: Callable, steps: int = 3) -> BeastTube:
	var widths := PackedFloat32Array()
	for joint: int in points.size():
		widths.append(get_width.call(float(joint) / _LAST))
	return BeastTube.new(points, widths, steps)


static func _paint_hair(pen: BeastPen, kind: BeastKind, coat: BeastCoat, points: PackedVector2Array) -> void:
	const FULL: float = 0.55
	var width := kind.tail_width
	var tube := _get_tube(points, func(t: float) -> float:
		return width * (lerpf(0.42, 1.0, smoothstep(0.0, FULL, t)) if t < FULL else lerpf(1.0, 0.12, smoothstep(FULL, 1.0, t))))
	pen.shape(tube.outline, coat.hair, kind.line)
	pen.clip(tube.outline)
	pen.fill(tube.strip(1.2, 0.4), coat.hair_shade)
	pen.line(tube.edge(-0.5, 3, tube.size() - 5), coat.hair_light, 1.1)
	pen.line(tube.edge(0.05, 3, tube.size() - 5), coat.hair_light, 1.1)
	pen.unclip()


static func _paint_tuft(pen: BeastPen, kind: BeastKind, coat: BeastCoat, points: PackedVector2Array) -> void:
	var width := kind.tail_width
	var tube := _get_tube(points, func(t: float) -> float: return lerpf(width, 1.1, t))
	var tuft := BeastTube.new(points.slice(8), [1.4, 3.8, 4.0, 2.6, 0.4], 4)
	pen.ink(tube.outline, kind.line)
	pen.ink(tuft.outline, kind.line)
	pen.fill(tube.outline, coat.base)
	pen.clip(tube.outline)
	pen.fill(tube.strip(1.2, 0.1), coat.shade)
	pen.unclip()
	pen.fill(tuft.outline, coat.hair)


static func _paint_round(pen: BeastPen, kind: BeastKind, coat: BeastCoat, points: PackedVector2Array) -> void:
	var width := kind.tail_width
	var end := kind.tail_end
	var tube := _get_tube(points, func(t: float) -> float: return width * lerpf(1.15, end, t))
	var last := tube.size() - 1
	pen.shape(tube.outline, coat.base, kind.line)
	pen.clip(tube.outline)
	if BeastCoat.has(coat.belly):
		pen.fill(tube.strip(1.2, 0.35), coat.belly_shade)
	else:
		pen.fill(tube.strip(1.2, 0.2), coat.shade)
	if BeastCoat.has(coat.stripe):
		for index: int in range(5, tube.size() - 7, 5):
			pen.fill(tube.strip(1.3, -1.3, index, index + 2), coat.stripe)
	if BeastCoat.has(coat.tail_tip):
		pen.fill(tube.strip(1.5, -1.5, last - 5, last), coat.tail_tip)
		pen.dot(points[-1], width, coat.tail_tip)
	pen.unclip()


static func _paint_brush(pen: BeastPen, kind: BeastKind, coat: BeastCoat, points: PackedVector2Array, tip_angle: float) -> void:
	var width := kind.tail_width
	var tube := _get_tube(points, func(t: float) -> float: return width * get_brush_width(t, 0.6, 0.35, 0.06, 0.7))
	var last := tube.size() - 1
	pen.shape(tube.outline, coat.base, kind.line)
	pen.clip(tube.outline)
	pen.fill(tube.strip(1.2, 0.25), coat.belly_shade if BeastCoat.has(coat.belly) and not coat.has_dark_tail else coat.shade)
	if BeastCoat.has(coat.tail_tip):
		var from := roundi(tube.size() * 0.74)
		pen.fill([
			tube.at(from, 1.3), tube.at(from + 3, 0.5), tube.at(from, 0.1), tube.at(from + 3, -0.5), tube.at(from, -1.3),
			tube.at(last, -9.0), points[-1] + Vector2.from_angle(tip_angle) * 9.0, tube.at(last, 9.0),
		], coat.tail_tip)
	pen.unclip()


## Of a bushy tail, growing up to `full`, then round to the tip.
static func get_brush_width(t: float, full: float, start: float, end: float, power: float) -> float:
	if t < full:
		return lerpf(start, 1.0, smoothstep(0.0, full, t))
	return maxf(end, pow(maxf(0.0, cos((t - full) / (1.0 - full) * PI * 0.5)), power))


static func _paint_curl(pen: BeastPen, frame: BeastFrame, coat: BeastCoat, clock: float) -> void:
	const THICK: float = 2.6
	const CURL: PackedVector2Array = [Vector2(-9, -1), Vector2(-7, 4), Vector2(-5, -2), Vector2(-12, -6)]
	var at := frame.tail_root
	var rise := Vector2(0.0, sin(clock) * 1.2 * frame.pose.v[BeastPose.SWAY])
	var from := at + Vector2(2.0, 0.0)
	var points := PackedVector2Array([from])
	var control := from + Vector2(-6.0, -5.0) + rise
	for index: int in CURL.size():
		if index > 0:
			control = points[-1] * 2.0 - control
		points.append_array(BeastCurve.quad(points[-1], control, from + CURL[index]))
	pen.line(points, BeastPen.INK, THICK + frame.kind.line * 2.0)
	pen.line(points, coat.base, THICK)


# The outer tails first, the middle one on top.
static func _paint_nine(pen: BeastPen, frame: BeastFrame, coat: BeastCoat, angles: PackedFloat32Array, clock: float) -> void:
	const ORDER: PackedInt32Array = [0, 8, 1, 7, 2, 6, 3, 5, 4]
	var kind := frame.kind
	var width := kind.tail_width
	for index: int in ORDER:
		var points := get_fan_points(frame, angles, clock, index)
		var tube := _get_tube(points, func(t: float) -> float: return width * get_brush_width(t, 0.62, 0.3, 0.05, 0.75), 2)
		var last := tube.size() - 1
		pen.shape(tube.outline, coat.base, kind.line)
		pen.clip(tube.outline)
		pen.fill(tube.strip(1.2, 0.3) if index < 4 else tube.strip(-1.2, -0.3), coat.shade)
		var from := roundi(tube.size() * 0.72)
		pen.fill([
			tube.at(from, 1.4), tube.at(from + 3, 0.5), tube.at(from, 0.2), tube.at(from + 3, -0.3), tube.at(from, -0.6), tube.at(from + 2, -1.4),
			tube.at(last, -30.0), tube.at(last, 30.0),
		], coat.tail_tip)
		pen.unclip()


## Of one of the nine tails, 0 to 8 from the lowest up.
static func get_fan_points(frame: BeastFrame, angles: PackedFloat32Array, clock: float, index: int) -> PackedVector2Array:
	const ROOT_JOINT: int = 3
	var kind := frame.kind
	var v := frame.pose.v
	var spread := v[BeastPose.FAN]
	var side := index - 4.0
	var length := kind.tail_length * (1.0 - 0.035 * absf(side)) * lerpf(0.62, 1.0, minf(1.0, spread))
	var bend := 0.5 * (1.0 if side >= 0.0 else -1.0) * (0.4 + absf(side) * 0.2) * minf(1.0, spread + 0.2)
	var base := angles[ROOT_JOINT] - v[BeastPose.WIND] * 0.75 + side * 0.2 * spread
	var turns := PackedFloat32Array()
	# Each joint goes the way the one before it points.
	for joint: int in _LAST + 1:
		var t := maxf(0.0, joint - 1.0) / _LAST
		var sway := 0.26 * v[BeastPose.SWAY] * t * sin(clock - t * 2.6 + index * 1.31)
		turns.append(base + bend * t * t * 1.2 - bend * 0.35 * t + sway + (angles[_LAST] - angles[ROOT_JOINT]) * t * 0.7)
	return BeastTail.hang(frame.tail_root, turns, length, -kind.tail_width * 0.6 - 1.0)
