class_name AboveBeast
extends AboveCreature
## A four-legged animal from above: a barrel between rings on its back and
## belly, legs set apart, a neck, and AboveBeastHead's head.

## Half the breadth of the barrel beside half its height, and how far out of
## that the feet stand.
const _BREADTH: float = 0.8
const _STANCE: float = 0.55
## Of a neck beside its height.
const _NECK: float = 0.78
## Rings of the barrel: how far along it, and their share of its full girth.
const _RINGS: PackedVector2Array = [
	Vector2(-0.07, 0.4), Vector2(-0.05, 0.62), Vector2(-0.02, 0.8), Vector2(0.03, 0.92), Vector2(0.09, 0.98),
	Vector2(0.17, 1.0), Vector2(0.27, 1.0), Vector2(0.38, 1.0), Vector2(0.5, 1.0), Vector2(0.62, 1.0),
	Vector2(0.73, 1.0), Vector2(0.83, 0.99), Vector2(0.91, 0.95), Vector2(0.98, 0.85), Vector2(1.03, 0.68),
	Vector2(1.06, 0.45),
]

var rig: BeastRig

var _frame: BeastFrame
var _coat: BeastCoat
var _line: float
## Half the breadth at the middle.
var _half: float


func _init(of_rig: BeastRig) -> void:
	rig = of_rig


func paint(clock: float, rider: BeastRider = null, is_saddled: bool = false) -> void:
	_frame = rig.frame
	_coat = rig.coat
	_line = _frame.kind.line * 2.0
	_half = _get_half(0.55).y
	for index: int in [BeastFrame.HIND + 1, BeastFrame.FORE + 1, BeastFrame.HIND, BeastFrame.FORE]:
		_paint_leg(index)
	var is_tail_up := _frame.pose.v[BeastPose.TAIL_UP] > 0.5 or _frame.kind.tail_id == &"nine"
	if not is_tail_up:
		_paint_tail(clock)
	var body := _paint_body()
	if is_tail_up:
		_paint_tail(clock)
	_paint_haunches(body)
	if rider != null or is_saddled:
		_paint_saddle(body)
	if _frame.kind.head_id == &"horse":
		_paint_mane(clock)
	if rider != null:
		_paint_rein(rider, -1.0)
	AboveBeastHead.new(self, _frame, _coat).paint()
	if rider != null:
		_paint_straps()
		_paint_rein(rider, 1.0)
		rider.paint_above(rig.pen, view)
		brush.canvas.transform = brush.place


func get_shade() -> PackedVector2Array:
	const LEAST: float = 0.45
	var near := clampf(1.0 - maxf(0.0, rig.frame.pose.v[BeastPose.Y] * rig.kind.unit) / 80.0, LEAST, 1.0)
	var points := PackedVector3Array()
	_frame = rig.frame
	for t: float in [0.0, 0.5, 1.0]:
		var half := _get_half(t).y * 1.25 * near
		points.append_array(AboveView.ring(Vector3(_frame.get_axis(t).x, 0.0, 0.0), Vector3(half, 0.0, 0.0), Vector3(0.0, 0.0, half), 24))
	return AboveView.enclose(view.project_all(points))


# Half the height (x) and half the breadth (y) of the barrel.
func _get_half(t: float) -> Vector2:
	var high := _frame.get_top(t).distance_to(_frame.get_low(t)) / 2.0
	var share := lerpf(0.72, 1.0, sin(PI * clampf(t * 0.8 + 0.1, 0.0, 1.0)))
	return Vector2(high, high * _BREADTH * share)


## On the barrel: `along` it from rump to chest, `round_deg` from the back (0)
## to the belly (180), above 0 on our side.
func on(along: float, round_deg: float) -> Vector3:
	var top := _frame.get_top(along)
	var low := _frame.get_low(along)
	var angle := deg_to_rad(round_deg)
	var half := _get_half(along)
	return lift(top.lerp(low, (1.0 - cos(angle)) / 2.0), half.y * sin(angle))


## The way out of the barrel there.
func out_of(along: float, round_deg: float) -> Vector3:
	var top := _frame.get_top(along)
	var up := lift(top) - lift(_frame.get_low(along))
	var angle := deg_to_rad(round_deg)
	return up.normalized() * cos(angle) + Vector3(0.0, 0.0, sin(angle))


func _paint_body() -> PackedVector2Array:
	var kind := _frame.kind
	var rings: Array[PackedVector3Array] = []
	for place: Vector2 in _RINGS:
		var ring := PackedVector3Array()
		# The frame ends at the rump and the chest; the round ends go on.
		var middle := lift(_frame.on(place.x, 0.5) + _frame.get_axis(1.0).direction_to(_frame.get_axis(0.0)) * _frame.kind.get_body_length() * (maxf(0.0, -place.x) - maxf(0.0, place.x - 1.0)))
		for index: int in AboveView.RING_SIDES:
			ring.append(middle.lerp(on(place.x, 360.0 * index / AboveView.RING_SIDES), place.y))
		rings.append(ring)
	var body := _soften(view.loft(rings))
	var radii := PackedFloat32Array()
	for radius: float in kind.neck_radii:
		radii.append(radius * _NECK)
	var neck := tube(PackedVector3Array([lift(_frame.neck[0]), lift(_frame.neck[1]), lift(_frame.neck[2])]), radii)
	var whole := AboveView.join([body, neck])
	brush.draw(whole, _coat.base, _line)
	brush.canvas.push_clip(whole)
	if BeastCoat.has(_coat.belly):
		_fill_round(-0.05, 1.05, 105.0, 180.0, _coat.belly_shade)
	_paint_marks()
	if BeastCoat.has(_coat.light):
		_fill_round(0.12, 0.92, -14.0, 6.0, _coat.light)
	brush.canvas.pop_clip(1)
	brush.shade_edge(whole, _coat.shade, Vector2(0.16, -0.24) * _half)
	return whole


# Rounds the corners that the frame's few points leave.
static func _soften(outline: PackedVector2Array) -> PackedVector2Array:
	const POINTS: int = 56
	const PASSES: int = 6
	var length := outline[-1].distance_to(outline[0])
	for index: int in range(1, outline.size()):
		length += outline[index - 1].distance_to(outline[index])
	var ring := PackedVector2Array()
	var step := length / POINTS
	var left := 0.0
	for index: int in outline.size():
		var from := outline[index]
		var to := outline[(index + 1) % outline.size()]
		var side := from.distance_to(to)
		while left < side:
			ring.append(from.lerp(to, left / side))
			left += step
		left -= side
	for turn: int in PASSES:
		var next := ring.duplicate()
		for index: int in ring.size():
			next[index] = (ring[index - 1] + ring[index] * 2.0 + ring[(index + 1) % ring.size()]) / 4.0
		ring = next
	return ring


# A stretch of the barrel between two turns round it.
func _fill_round(from: float, to: float, first_deg: float, last_deg: float, color: Color) -> void:
	const STEPS: int = 10
	var edge := PackedVector2Array()
	var back := PackedVector2Array()
	for index: int in STEPS + 1:
		var part := float(index) / STEPS
		# Pointed at both ends when it is a strip on the back.
		var width := sin(PI * part) if last_deg - first_deg < 40.0 else 1.0
		var along := lerpf(from, to, part)
		edge.append(view.project(on(along, first_deg * width)))
		back.append(view.project(on(along, last_deg * width)))
	back.reverse()
	brush.fill(edge + back, color)


func _paint_marks() -> void:
	match _coat.mark_id:
		&"tiger":
			for index: int in 11:
				_paint_stripe(0.05 + 0.088 * index, 58.0 + 34.0 * (index % 2), 0.02, _coat.stripe)
			for share: float in [0.3, 0.62]:
				var at := _frame.neck[0].lerp(_frame.neck[2], share)
				_paint_neck_stripe(at)
		&"tabby":
			for index: int in 7:
				_paint_stripe(0.08 + 0.13 * index, 72.0 + 20.0 * (index % 2), 0.026, _coat.stripe)
		&"saddle":
			_fill_round(-0.05, 1.0, -62.0, 62.0, _coat.saddle)
		&"patch":
			_paint_patch(0.12, 30.0, Vector2(0.2, 62.0))
			_paint_patch(0.66, -18.0, Vector2(0.15, 48.0))


# Across the back and down both flanks, to a point.
func _paint_stripe(at: float, down_deg: float, half: float, color: Color) -> void:
	const STEPS: int = 12
	var ahead := PackedVector2Array()
	var behind := PackedVector2Array()
	for index: int in STEPS + 1:
		var turn := lerpf(-1.0, 1.0, float(index) / STEPS)
		if out_of(at, turn * down_deg).dot(view.out) < -0.05:
			continue
		var wide := half * pow(maxf(0.0, 1.0 - absf(turn)), 0.55)
		var along := at + 0.03 * absf(turn) + 0.012 * sin(turn * 5.0 + at * 40.0)
		ahead.append(view.project(on(along + wide, turn * down_deg)))
		behind.append(view.project(on(along - wide, turn * down_deg)))
	behind.reverse()
	if ahead.size() > 2:
		brush.fill(ahead + behind, color)


func _paint_neck_stripe(at: Vector2) -> void:
	var half := _frame.kind.neck_radii[1] * _NECK
	var way := (_frame.neck[2] - _frame.neck[0]).normalized()
	var up := way.orthogonal() * half * 0.9
	brush.fill(PackedVector2Array([see(at, -half), see(at + up + way * 1.2), see(at, half), see(at + up - way * 1.6)]), _coat.stripe)


func _paint_patch(at: float, turn_deg: float, size: Vector2) -> void:
	const STEPS: int = 14
	var ring := PackedVector2Array()
	for index: int in STEPS:
		var way := Vector2.from_angle(TAU * index / STEPS)
		var reach := 1.0 + 0.12 * sin(TAU * 3.0 * index / STEPS)
		ring.append(view.project(on(at + way.x * size.x * reach, turn_deg + way.y * size.y * reach)))
	brush.fill(SideBrush.blob(ring), _coat.patch)


# Where the near legs grow out of the barrel.
func _paint_haunches(body: PackedVector2Array) -> void:
	brush.canvas.push_clip(body)
	for part: Vector2 in [Vector2(0.2, -1.0), Vector2(0.82, 1.0)]:
		var line := PackedVector2Array()
		for turn: float in [34.0, 56.0, 78.0, 100.0]:
			line.append(view.project(on(part.x - part.y * 0.1 * cos(deg_to_rad((turn - 34.0) * 1.8)), turn)))
		brush.trim(SideBrush.curve(line), _coat.shade, _line * 0.5)
	brush.canvas.pop_clip(1)


func _paint_leg(index: int) -> void:
	const HOOF_SPAN: float = 1.5
	var leg := _frame.legs[index]
	var radii := leg.get_limb().radii
	var side := -1.0 if leg.is_far else 1.0
	var out := side * _half * _STANCE
	var color := _coat.far if leg.is_far else _coat.base
	var dark := _coat.far_shade if leg.is_far else _coat.shade
	var root := lift(leg.root, out * 0.7)
	var upper := lift(leg.upper, out * 1.05)
	var lower := lift(leg.lower, out)
	var ankle := lift(leg.ankle, out)
	var toe := lift(leg.toe + Vector2(0.0, -radii[5] * 0.6), out)
	var has_sock := BeastCoat.has(_coat.sock)
	var low := color if not has_sock else (_coat.sock_shade if leg.is_far else _coat.sock)
	if _frame.kind.is_hoofed:
		brush.add(view.limb(ankle.lerp(toe, 0.4), toe, radii[5] * 1.1, radii[5] * HOOF_SPAN), _coat.hoof_far if leg.is_far else _coat.hoof)
	else:
		brush.add(view.limb(ankle, toe, radii[5] * 1.1, radii[5] * 1.35), low)
	brush.add(view.limb(lower, ankle, radii[4] * 1.05, radii[5]), low)
	brush.add(view.limb(upper, lower, radii[1] * 0.92, radii[3]), color)
	brush.shade_under(view.project(upper), view.project(lower), radii[2] * 0.8, dark, 1.0)
	brush.add(view.limb(root, upper, radii[0] * 0.72, radii[1]), color)
	brush.flush(_line)
	if _coat.mark_id == &"tiger" or _coat.mark_id == &"tabby":
		for share: float in [0.25, 0.55, 0.85]:
			brush.trim(SideBrush.across(view.project(upper.lerp(lower, share)), view.project(upper), view.project(lower), radii[2] * 0.7), _coat.stripe_far if leg.is_far and BeastCoat.has(_coat.stripe_far) else _coat.stripe, _line * 0.55)


func _paint_tail(clock: float) -> void:
	var kind := _frame.kind
	var width := kind.tail_width
	if kind.tail_id == &"nine":
		_paint_nine(clock)
		return
	var points := rig.get_tail().get_points(_frame)
	var asides := PackedFloat32Array()
	for index: int in points.size():
		asides.append(sin(clock - index * 0.2) * width * 0.4 * index / points.size() * _frame.pose.v[BeastPose.SWAY])
	match kind.tail_id:
		&"hair":
			var hair := ribbon(points, asides, func(t: float) -> float: return width * (lerpf(0.5, 1.0, smoothstep(0.0, 0.5, t)) if t < 0.5 else lerpf(1.0, 0.1, smoothstep(0.5, 1.0, t))))
			brush.draw(hair, _coat.hair, _line)
			brush.shade_edge(hair, _coat.hair_shade, Vector2(2.0, -1.6))
			brush.trim(ribbon_line(points, asides, 2, 9), _coat.hair_light, 1.1)
		&"tuft":
			brush.add(ribbon(points, asides, func(t: float) -> float: return lerpf(width, 1.1, t)), _coat.base)
			brush.flush(_line)
			brush.draw(ribbon(points.slice(8), asides.slice(8), func(t: float) -> float: return 4.0 * sin(PI * lerpf(0.15, 0.97, t))), _coat.hair, _line)
		&"round":
			var tail := ribbon(points, asides, func(t: float) -> float: return width * lerpf(1.15, kind.tail_end, t))
			brush.draw(tail, _coat.base, _line)
			brush.canvas.push_clip(tail)
			if BeastCoat.has(_coat.stripe):
				for index: int in range(1, points.size() - 2, 2):
					brush.trim(SideBrush.across(see(points[index], asides[index]), see(points[index]), see(points[index + 1]), width * 1.4), _coat.stripe, width * 0.8)
			if BeastCoat.has(_coat.tail_tip):
				brush.fill(SideBrush.dot(see(points[-1], asides[-1]), width * 2.4), _coat.tail_tip)
			brush.canvas.pop_clip(1)
		&"brush":
			_paint_brush(points, asides, width, 0.6, 0.35)
		_:
			var at := _frame.tail_root
			var curl := PackedVector2Array()
			for index: int in 9:
				var angle := index * 0.8
				curl.append(see(at + Vector2(-2.0 - index * 0.9, -2.0 - sin(angle) * 2.4), cos(angle) * 2.6))
			brush.line(SideBrush.curve(curl), SideBrush.INK, 2.6 + _line)
			brush.line(SideBrush.curve(curl), _coat.base, 2.6)


func ribbon_line(points: PackedVector2Array, asides: PackedFloat32Array, first: int, last: int) -> PackedVector2Array:
	var out := PackedVector2Array()
	for index: int in range(first, last):
		out.append(see(points[index], asides[index]) + Vector2(0.8, -0.8))
	return SideBrush.curve(out)


func _paint_brush(points: PackedVector2Array, asides: PackedFloat32Array, width: float, full: float, start: float) -> void:
	var tail := ribbon(points, asides, func(t: float) -> float: return width * BeastTailPainter.get_brush_width(t, full, start, 0.06, 0.7))
	brush.draw(tail, _coat.base, _line)
	brush.shade_edge(tail, _coat.shade, Vector2(1.6, -1.4))
	if BeastCoat.has(_coat.tail_tip):
		brush.canvas.push_clip(tail)
		var from := roundi(points.size() * 0.74)
		var middle := see(points[from], asides[from])
		var end := see(points[-1], asides[-1])
		var way := (end - middle).normalized()
		var out := way.orthogonal() * width * 2.0
		brush.fill(PackedVector2Array([middle + out, middle + out * 0.5 + way * 2.0, middle, middle - out * 0.5 + way * 2.0, middle - out, end - out + way * 9.0, end + out + way * 9.0]), _coat.tail_tip)
		brush.canvas.pop_clip(1)


# A fan as wide as it is high.
func _paint_nine(clock: float) -> void:
	const ORDER: PackedInt32Array = [0, 8, 1, 7, 2, 6, 3, 5, 4]
	const APART: float = 0.27
	var kind := _frame.kind
	for index: int in ORDER:
		var points := BeastTailPainter.get_fan_points(_frame, rig.get_tail().angles, clock, index)
		var asides := PackedFloat32Array()
		for joint: int in points.size():
			var t := float(joint) / (points.size() - 1)
			asides.append((index - 4) * APART * kind.tail_length * (t - 0.3 * t * t) * _frame.pose.v[BeastPose.FAN])
		_paint_brush(points, asides, kind.tail_width, 0.62, 0.3)


func _paint_mane(clock: float) -> void:
	const LOCKS: int = 8
	var wind := _frame.pose.v[BeastPose.WIND]
	var half := _frame.kind.neck_radii
	for index: int in LOCKS:
		var t := index / (LOCKS - 1.0)
		var at := _on_neck(t)
		var way := (_on_neck(minf(t + 0.1, 1.0)) - _on_neck(maxf(t - 0.1, 0.0))).normalized()
		var radius := lerpf(half[0] * 0.92, half[2], t)
		var crest := at + way.orthogonal() * radius
		var sway := 1.5 * sin(clock - index * 0.75) * _frame.pose.v[BeastPose.SWAY]
		var length := lerpf(14.0, 8.0, t)
		# It falls to our side.
		var tip := crest + Vector2(-3.0 - 9.0 * wind + sway, length * (1.0 - 0.6 * wind))
		brush.add(view.limb(lift(crest - way * 1.6), lift(tip, radius * 0.95), 4.0, 0.9), _coat.hair)
	brush.flush(_line * 0.8)
	var line := PackedVector2Array()
	for index: int in 5:
		var t := 0.1 + index * 0.2
		line.append(see(_on_neck(t) + Vector2(0.0, -lerpf(half[0] * 0.92, half[2], t) - 1.0), 1.0))
	brush.trim(SideBrush.curve(line), _coat.hair_light, 1.1)


func _on_neck(t: float) -> Vector2:
	return _frame.neck[0].lerp(_frame.neck[1], t * 2.0) if t < 0.5 else _frame.neck[1].lerp(_frame.neck[2], t * 2.0 - 1.0)


func _paint_saddle(body: PackedVector2Array) -> void:
	const DOWN: float = 96.0
	var pad := PackedVector2Array()
	var trim := PackedVector2Array()
	for step: int in 9:
		var turn := lerpf(-DOWN, DOWN, step / 8.0)
		pad.append(view.project(on(0.33, turn)))
		trim.append(view.project(on(0.36, turn * 0.92)))
	for step: int in 9:
		var turn := lerpf(DOWN, -DOWN, step / 8.0)
		pad.append(view.project(on(0.71, turn)))
		trim.append(view.project(on(0.68, turn * 0.92)))
	brush.canvas.push_clip(body)
	var shape := AboveView.enclose(pad)
	brush.draw(shape, BeastTack.PAD)
	brush.line(AboveView.enclose(trim), BeastTack.GOLD, 1.7, true)
	brush.shade_edge(shape, BeastTack.PAD.darkened(0.3))
	brush.canvas.pop_clip(1)
	var seat := lift(BeastTack.get_seat(_frame).origin + Vector2(0.0, -2.0))
	brush.draw(view.ball(seat, Basis.from_scale(Vector3(14.5, 3.5, 9.5))), BeastTack.LEATHER)
	brush.trim(view.project_all(AboveView.ring(seat + Vector3(0.0, 3.0, 0.0), Vector3(10.0, 0.0, 0.0), Vector3(0.0, 0.0, 6.0), 14)).slice(0, 8), BeastTack.LEATHER_LIGHT, 1.2)


# From the bit to the hand on the same side: 1 ours, -1 the far one.
func _paint_rein(rider: BeastRider, side: float) -> void:
	const BIT := Vector2(27.0, 5.0)
	var hand := rider.get_hands_above()[0 if side > 0.0 else 1]
	var bit := lift(_frame.head * BIT, side * 5.6)
	var middle := bit.lerp(hand, 0.5) + Vector3(0.0, -4.0, side * 6.0)
	var rein := SideBrush.curve(view.project_all(PackedVector3Array([bit, middle, hand])))
	brush.line(rein, SideBrush.INK, 2.6)
	brush.line(rein, BeastTack.STRAP, 1.1)


# Straps round the nose and the cheek, as far as we see round the head.
func _paint_straps() -> void:
	const STEPS: int = 10
	const REACH: float = 1.9
	var up := lift(Vector2.from_angle(_frame.head_turn - PI / 2.0))
	for strap: Array in [[Vector2(25.0, 1.6), Vector2(6.6, 6.2)], [Vector2(3.0, 0.8), Vector2(10.6, 8.0)]]:
		var middle: Vector2 = strap[0]
		var half: Vector2 = strap[1]
		var points := PackedVector3Array()
		var normals := PackedVector3Array()
		for step: int in STEPS + 1:
			var angle := lerpf(-REACH, REACH, float(step) / STEPS)
			var normal := up * cos(angle) + Vector3(0.0, 0.0, sin(angle))
			points.append(lift(_frame.head * middle) + up * cos(angle) * half.x + Vector3(0.0, 0.0, sin(angle) * half.y))
			normals.append(normal)
		for run: PackedVector2Array in view.trace(points, normals):
			brush.line(SideBrush.curve(run), SideBrush.INK, 2.8)
			brush.line(SideBrush.curve(run), BeastTack.STRAP, 1.3)
