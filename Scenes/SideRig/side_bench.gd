class_name SideBench
extends RefCounted
## A bamboo bench and, in front of it, a low table with a clay teapot. They
## grow out of the ground with the pose's SET: the bench up to 1, the table
## from 1 to 2. Seen from the side only.
## [codeblock]
## SideBench.paint(brush, subject)
## [/codeblock]

## It was drawn for legs of this size.
const _LEGS: float = 0.9143
const _LINE: float = 2.6
const _BAMBOO := Color("d8ac63")
const _BAMBOO_DARK := Color("a67a3f")
const _BAMBOO_LINE := Color("a87c40")
const _TABLE := Color("a9683f")
const _TABLE_DARK := Color("8a5236")
const _CLAY := Color("b4603f")
const _CLAY_LIGHT := Color("dd8f66")
const _HANDLE := Color("7d4a35")
const _CHINA := Color("eaf6f0")
const _CHINA_LINE := Color("4c8fb4")


static func paint(brush: SideBrush, s: SideSubject) -> void:
	if s.seat != null:
		return
	var before := brush.canvas.transform
	var size := s.frame.body.leg_scale / _LEGS
	var up := s.v[SidePose.SET]
	brush.canvas.transform = before * Transform2D(Vector2(size, 0.0), Vector2(0.0, size * minf(up, 1.0)), Vector2.ZERO)
	_paint_bench(brush)
	if up > 1.02:
		brush.canvas.transform = before * Transform2D(Vector2(size, 0.0), Vector2(0.0, size * minf(up - 1.0, 1.0)), Vector2.ZERO)
		_paint_table(brush, int(s.v[SidePose.PROP]) != SideProps.Held.CUP)
	brush.canvas.transform = before


## Where the seat ends under the knees and how high it is, for legs of `leg_scale`.
static func get_seat(leg_scale: float) -> Vector2:
	return Vector2(10.0, -21.6) * leg_scale / _LEGS


## The same height for furniture of that size, without the sign of the canvas.
static func get_seat_height(leg_scale: float) -> float:
	return -get_seat(leg_scale).y


static func _box(left: float, top: float, right: float, bottom: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(left, top), Vector2(right, top), Vector2(right, bottom), Vector2(left, bottom)])


static func _paint_bench(brush: SideBrush) -> void:
	const TOP: float = -21.6
	const LEFT: float = -31.0
	const RIGHT: float = 9.0
	for x: float in [LEFT + 7.0, RIGHT - 3.0]:
		brush.draw(SideBrush.limb(Vector2(x, TOP + 1.0), Vector2(x, -1.0), 1.3, 1.3), _BAMBOO_DARK, _LINE)
	for x: float in [LEFT + 2.4, RIGHT - 7.6]:
		brush.draw(SideBrush.limb(Vector2(x, TOP + 1.0), Vector2(x, 1.0), 1.3, 1.3), _BAMBOO, _LINE)
	brush.draw(SideBrush.limb(Vector2(LEFT + 3.0, TOP + 8.6), Vector2(RIGHT - 7.0, TOP + 8.6), 0.9, 0.9), _BAMBOO_DARK, _LINE)
	brush.draw(_box(LEFT - 1.0, TOP, RIGHT + 1.0, TOP + 3.6), _BAMBOO, _LINE)
	for slat: int in 8:
		var x := LEFT + 3.0 + slat * 4.6
		brush.trim(PackedVector2Array([Vector2(x, TOP + 0.6), Vector2(x, TOP + 3.0)]), _BAMBOO_LINE, 0.7)


static func _paint_table(brush: SideBrush, has_cup: bool) -> void:
	const TOP: float = -24.6
	const LEFT: float = 26.0
	const RIGHT: float = 58.0
	brush.draw(SideBrush.limb(Vector2(LEFT + 4.0, TOP + 2.0), Vector2(LEFT + 3.0, 0.8), 1.5, 1.2), _TABLE_DARK, _LINE)
	brush.draw(SideBrush.limb(Vector2(RIGHT - 4.0, TOP + 2.0), Vector2(RIGHT - 3.0, 0.8), 1.5, 1.2), _TABLE_DARK, _LINE)
	brush.draw(_box(LEFT, TOP, RIGHT, TOP + 3.0), _TABLE, _LINE)
	_paint_pot(brush, Vector2(45.0, TOP))
	if has_cup:
		_paint_cup(brush, Vector2(31.6, TOP - 2.9))


static func _paint_pot(brush: SideBrush, at: Vector2) -> void:
	var handle := SideBrush.shifted(SideOutline.read_shape("M-3.6-8Q0-15 3.6-8"), at)
	brush.line_around(handle, 1.2, 2.2)
	brush.line(handle, _HANDLE, 1.2)
	brush.draw(SideBrush.limb(at + Vector2(-4.0, -4.0), at + Vector2(-8.4, -7.6), 1.3, 0.8), _CLAY, _LINE)
	brush.draw(SideBrush.shifted(SideOutline.read_shape("M-4-.4Q-7.4-8.4 0-8.6Q7.4-8.4 4-.4Z"), at), _CLAY, _LINE)
	brush.line_around(SideBrush.shifted(SideOutline.read_shape("M-1.2-9.4L1.2-9.4"), at), 1.2, 1.8)
	brush.line(SideBrush.shifted(SideOutline.read_shape("M-1-9.4L1-9.4"), at), _CLAY, 1.2)
	brush.trim(SideBrush.shifted(SideOutline.read_shape("M1.4-6.6Q4-6 3.8-3.4"), at), _CLAY_LIGHT, 0.9)


static func _paint_cup(brush: SideBrush, at: Vector2) -> void:
	brush.draw(SideBrush.shifted(SideOutline.read_shape("M-2.8-2.4L2.8-2.4Q2.8 2 1.2 2.4L-1.2 2.4Q-2.8 2-2.8-2.4Z"), at), _CHINA, 2.2)
	brush.trim(SideBrush.shifted(SideOutline.read_shape("M-2.2-.2Q0 .8 2.2-.2"), at), _CHINA_LINE, 0.8)
