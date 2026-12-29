class_name SideNeckRing
extends RefCounted
## The place where the neck comes out of the clothes: a level ring that a
## collar goes round, seen from any side. A place on it is `turn`, in degrees
## as on a SideClothChart (0 the middle of the front, 90 the near side, 180
## behind), a height over the neck's end and a width beside the neck's.
## [codeblock]
## var ring := SideNeckRing.new(brush, subject)
## ring.paint_behind(tone, 2.0)
## ring.paint_neck()
## ring.paint_band(5.0, 355.0, -0.8, 2.0, tone)
## [/codeblock]

const _STEP: float = 9.0
const _SEAM: float = 0.9

var _brush: SideBrush
var _s: SideSubject
var _neck: SideNeck
var _middle: Vector2
var _level: Vector2 ## To the neck's edge on the right.
var _up: Vector2
var _aim: float ## Degrees; what is seen reaches from -aim to 180 - aim.


func _init(brush: SideBrush, subject: SideSubject) -> void:
	const FAR: float = 40.0
	const CUT_AT: float = 0.7
	_brush = brush
	_s = subject
	_neck = SideHeads.make_neck(brush, _s)
	_aim = rad_to_deg(atan2(_s.frame.sine, _s.frame.cosine))
	var end := _s.at[SideRig.NECK]
	_up = Vector2.UP if _s.is_full else (end - _s.at[SideRig.WAIST]).normalized()
	var level := _up.orthogonal() * -1.0
	if level.x < 0.0:
		level = -level
	_middle = end
	_level = level * 3.4
	var cut_at := end + _up * CUT_AT
	var least := INF
	var most := -INF
	for cut: PackedVector2Array in Geometry2D.intersect_polyline_with_polygon(PackedVector2Array([cut_at - level * FAR, cut_at + level * FAR]), _neck.outline):
		for point: Vector2 in cut:
			least = minf(least, (point - end).dot(level))
			most = maxf(most, (point - end).dot(level))
	if most > least:
		_middle = end + level * (least + most) / 2.0
		_level = level * (most - least) / 2.0


## What is round the far side stays at the edge.
func at(turn: float, height: float, wide: float = 1.0) -> Vector2:
	const DIP: float = 0.8 ## The front of a collar lies lower.
	const SAG: float = 0.9 ## And the side that is near us.
	var ahead := cos(deg_to_rad(turn))
	var lead := sin(deg_to_rad(turn + _aim))
	return _middle + _level * wide * cos(deg_to_rad(turn + _aim)) + _up * (height - ahead * DIP - lead * SAG)


## A place, or where its side goes out of sight.
func get_edge(turn: float, height: float, wide: float = 1.0) -> Vector2:
	return at(turn if is_seen(turn) else (-_aim if absf(wrapf(turn + _aim, -180.0, 180.0)) < 90.0 else 180.0 - _aim), height, wide)


func is_seen(turn: float) -> bool:
	return sin(deg_to_rad(turn + _aim)) > -0.02


## The parts between two turns that face us, or the ones that do not.
func get_spans(from: float, to: float, is_near: bool = true) -> Array[Vector2]:
	var out: Array[Vector2] = []
	var first := -_aim if is_near else 180.0 - _aim
	for round: float in [-720.0, -360.0, 0.0, 360.0]:
		var span := Vector2(maxf(from, first + round), minf(to, first + round + 180.0))
		if span.y - span.x > 1.0:
			out.append(span)
	return out


func get_line(span: Vector2, height: float, wide: float = 1.0) -> PackedVector2Array:
	var out := PackedVector2Array()
	var steps := maxi(2, ceili(absf(span.y - span.x) / _STEP))
	for index: int in steps + 1:
		out.append(at(lerpf(span.x, span.y, float(index) / steps), height, wide))
	return out


## The far inside of a collar; the neck is painted over it.
func paint_behind(tone: Color, top: float, from: float = 0.0, to: float = 360.0) -> void:
	for span: Vector2 in get_spans(from, to, false):
		var area := get_line(span, top, 1.1)
		var low := get_line(span, -1.5, 1.1)
		low.reverse()
		area.append_array(low)
		paint_area(area, tone)


## The neck again, down to the ring's near side.
func paint_neck() -> void:
	const TALL: float = 14.0
	var area := get_line(get_spans(-_aim, 180.0 - _aim)[0], -0.6, 1.02)
	area.append_array([area[-1] + _up * TALL, area[0] + _up * TALL])
	_brush.canvas.push_clip(area)
	_brush.fill(_neck.outline, _s.colors[SidePalette.SKIN])
	_neck.cast_shade(_brush, _s)
	_brush.canvas.pop_clip(1)


## Standing up round the neck, its corners in front cut round.
func paint_band(from: float, to: float, low: float, top: float, tone: Color, wide: float = 1.1) -> void:
	const CORNER: float = 26.0
	for span: Vector2 in get_spans(from, to):
		var area := PackedVector2Array()
		var steps := maxi(3, ceili((span.y - span.x) / _STEP))
		for index: int in steps + 1:
			var turn := lerpf(span.x, span.y, float(index) / steps)
			var corner := clampf(minf(turn - from, to - turn) / CORNER, 0.0, 1.0)
			area.append(at(turn, top - (top - low) * 0.42 * pow(1.0 - corner, 2.0), wide * 0.97))
		var under := get_line(span, low, wide)
		under.reverse()
		area.append_array(under)
		paint_area(area, tone)


## A turned-down leaf from the front to the back on one side. `edge`: its
## outer edge as Vector3(turn, height, width), from the throat on.
func paint_leaf(way: float, top: Vector2, edge: Array[Vector3], tone: Color) -> void:
	for span: Vector2 in _get_leaf_spans(way, edge[0].x, edge[-1].x):
		var area := PackedVector2Array()
		var low := PackedVector2Array()
		var steps := maxi(2, ceili((span.y - span.x) / _STEP))
		for index: int in steps + 1:
			var turn := lerpf(span.x, span.y, float(index) / steps)
			area.append(at(turn * way, lerpf(top.x, top.y, smoothstep(0.0, 80.0, turn)), 1.05))
		for index: int in edge.size() - 1:
			var from := maxf(edge[index].x, span.x)
			var to := minf(edge[index + 1].x, span.y)
			if to <= from:
				continue
			var parts := maxi(1, ceili((to - from) / _STEP))
			for part: int in parts + 1:
				var turn := lerpf(from, to, float(part) / parts)
				var place := edge[index].lerp(edge[index + 1], (turn - edge[index].x) / (edge[index + 1].x - edge[index].x))
				low.append(at(turn * way, place.y, place.z))
		low.reverse()
		area.append_array(low)
		paint_area(area, tone)


## Where the throat is open: as wide as `half` degrees on both sides at the
## ring, then along `edge`, which lists places on the cloth from there down to
## the lowest one.
func paint_opening(half: float, cloth: SideClothChart, edge: Array[Vector2], tone: Color) -> void:
	var spans := get_spans(-half, half)
	if spans.is_empty() or cloth.get_lead(edge[-1]) < -0.02:
		return
	var area := get_line(spans[0], 0.6, 1.0)
	for place: Vector2 in edge:
		area.append(cloth.at(place))
	for index: int in range(edge.size() - 2, -1, -1):
		area.append(cloth.at(Vector2(edge[index].x, -edge[index].y)))
	_brush.fill(area, tone)


## A flat band along a line of points, with square ends.
static func get_ribbon(line: PackedVector2Array, width: float) -> PackedVector2Array:
	var left := PackedVector2Array()
	var right := PackedVector2Array()
	for index: int in line.size():
		var way := (line[mini(index + 1, line.size() - 1)] - line[maxi(index - 1, 0)]).normalized().orthogonal() * width / 2.0
		left.append(line[index] + way)
		right.append(line[index] - way)
	right.reverse()
	return left + right


## Paints within `cloth` and, unless it `is_behind` the neck, round the ring, where a collar
## stands out of it.
func paint_over(cloth: PackedVector2Array, painted: Callable, is_behind: bool = false) -> void:
	const TALL: float = 9.0
	var zone := get_line(get_spans(-_aim, 180.0 - _aim)[0], -1.2, 1.7)
	zone.append_array([zone[-1] + _up * TALL, zone[0] + _up * TALL])
	for area: PackedVector2Array in ([cloth] if is_behind else [cloth, zone]):
		_brush.canvas.push_clip(area)
		painted.call()
		_brush.canvas.pop_clip(1)


## A lap: round the neck from behind to `from`, then along `rest`.
func get_lap(way: float, from: float, height: float, rest: PackedVector2Array) -> PackedVector2Array:
	const APART: float = 1.5
	var all := PackedVector2Array()
	for span: Vector2 in _get_leaf_spans(way, from, 180.0):
		all = get_line(Vector2(span.y, span.x) * way, height, 1.1)
	if all.is_empty() and rest.size() > 1:
		# It comes round from the far side.
		all = PackedVector2Array([at((from + 50.0) * way, height - 0.6, 0.9), at(from * way, height, 1.0)])
	all.append_array(rest)
	var line := PackedVector2Array()
	for index: int in all.size():
		if line.is_empty() or line[-1].distance_to(all[index]) > APART:
			line.append(all[index])
	if line.size() > 1:
		line[-1] = all[-1]
	return ShapeCanvas.smooth(line, 4) if line.size() > 2 else line


## Whether a lap on that side comes from behind the neck.
func is_far(way: float) -> bool:
	return _get_leaf_spans(way, 64.0, 180.0).is_empty()


func paint_ribbon(line: PackedVector2Array, width: float, tone: Color) -> void:
	if line.size() > 1:
		paint_area(get_ribbon(line, width), tone)


## An area with a fine line round it.
func paint_area(area: PackedVector2Array, tone: Color) -> void:
	_brush.fill(area, tone)
	area.append(area[0])
	_brush.seam(area, _SEAM)


# From 0 in front to 180 behind, on the side `way`.
func _get_leaf_spans(way: float, from: float, to: float) -> Array[Vector2]:
	if way > 0.0:
		return get_spans(from, to)
	var out: Array[Vector2] = []
	for span: Vector2 in get_spans(-to, -from):
		out.append(Vector2(-span.y, -span.x))
	return out

