class_name SideBoard
extends RefCounted
## The table one sits at to eat or read, with its stool: things in space,
## so that it stands before the figure from wherever that is seen. They
## grow out of the ground with the pose's SET, which lays the meal from 1 to 2.
## [codeblock]
## SideBoard.paint_table(brush, subject)
## [/codeblock]

const _LEG := Color("7a4436")
const _LEG_FAR := Color("66382e")
const _FRAME := Color("8a4f3d")
const _TOP := Color("b9745a")
const _EDGE := Color("a05c47")
const _SEAT := Color("a8644a")
const _LINE: float = 2.5
## Along the way the figure looks: its near and its far end, and half its width.
const _ENDS := Vector2(14.0, 60.0)
const _HALF: float = 23.0
const _HEIGHT: float = 38.0
const _THICK: float = 3.4
const _STOOL_X: float = -3.0
const _STOOL_HALF: float = 11.0
const _STOOL_HEIGHT: float = 26.0
const _SEAT_THICK: float = 4.6
## How far down a thing is seen for each unit it is nearer to us.
const _NEARER: float = 0.2


## Whether the figure hides it, or it the figure.
static func is_behind(s: SideSubject) -> bool:
	return s.frame.is_flat and s.frame.sine < 0.0


static func paint_table(brush: SideBrush, s: SideSubject) -> void:
	var up := minf(s.v[SidePose.SET], 1.0)
	var middle := (_ENDS.x + _ENDS.y) / 2.0
	var half := Vector2((_ENDS.y - _ENDS.x) / 2.0, _HALF)
	_paint_legs(brush, s, middle, half - Vector2(3.0, 2.4), _HEIGHT, 1.8)
	_paint_slab(brush, s, middle, half - Vector2(2.6, 2.0), _HEIGHT - _THICK, 3.6, _FRAME, _FRAME)
	_paint_slab(brush, s, middle, half, _HEIGHT, _THICK, _TOP, _EDGE)
	if s.v[SidePose.PROP] == SideProps.Held.CUP:
		SideFurniture.paint_pot(brush, Transform2D(Vector2(_get_size(s), 0.0), Vector2(0.0, _get_size(s) * up), _see(s, Vector3(middle + 9.0, _HEIGHT, 0.0))))
	elif s.v[SidePose.SET] > 1.02:
		SideMeal.paint_dishes(brush, _get_size(s), minf(s.v[SidePose.SET] - 1.0, 1.0), func(x: float, z: float) -> Vector2: return _see(s, Vector3(x, _HEIGHT, z)))


static func paint_stool(brush: SideBrush, s: SideSubject) -> void:
	var half := Vector2(_STOOL_HALF, _STOOL_HALF * 0.7)
	_paint_legs(brush, s, _STOOL_X, half - Vector2(1.6, 1.2), _STOOL_HEIGHT, 1.5)
	_paint_slab(brush, s, _STOOL_X, half - Vector2(2.0, 1.6), 12.0, 2.6, _FRAME, _FRAME)
	_paint_slab(brush, s, _STOOL_X, half, _STOOL_HEIGHT, _SEAT_THICK, _SEAT, _SEAT.darkened(0.08))


static func _get_size(s: SideSubject) -> float:
	return SideProps.SIZE * s.frame.body.leg_scale


# x along the way the figure looks, y up, z to its near side.
static func _see(s: SideSubject, point: Vector3) -> Vector2:
	var size := _get_size(s)
	var seen: Vector2 = s.project.call(Vector2(point.x, -point.y * minf(s.v[SidePose.SET], 1.0)) * size, point.z * size)
	return seen + Vector2(0.0, point.z * size * _NEARER * s.frame.cosine)


# Its corners round the middle, the one nearest to us last but one.
static func _get_corners(half: Vector2) -> Array[Vector2]:
	return [Vector2(-half.x, -half.y), Vector2(half.x, -half.y), Vector2(half.x, half.y), Vector2(-half.x, half.y)]


# Larger is nearer to us.
static func _get_near(s: SideSubject, corner: Vector2) -> float:
	return corner.x * s.frame.sine + corner.y * s.frame.cosine


static func _paint_legs(brush: SideBrush, s: SideSubject, middle: float, half: Vector2, height: float, thick: float) -> void:
	var corners := _get_corners(half)
	corners.sort_custom(func(a: Vector2, b: Vector2) -> bool: return _get_near(s, a) < _get_near(s, b))
	for index: int in corners.size():
		var top := _see(s, Vector3(middle + corners[index].x, height - 1.0, corners[index].y))
		var foot := _see(s, Vector3(middle + corners[index].x, 0.0, corners[index].y))
		var side := Vector2(thick * _get_size(s), 0.0)
		brush.draw(PackedVector2Array([top - side, top + side, foot + side, foot - side]), _LEG if index > 1 else _LEG_FAR, _LINE)


# A flat box: its top and the sides that are turned to us.
static func _paint_slab(brush: SideBrush, s: SideSubject, middle: float, half: Vector2, height: float, thick: float, top: Color, edge: Color) -> void:
	const TURNED_AWAY: float = 0.02
	var corners := _get_corners(half)
	var lid := PackedVector2Array()
	var low := PackedVector2Array()
	for corner: Vector2 in corners:
		lid.append(_see(s, Vector3(middle + corner.x, height, corner.y)))
		low.append(_see(s, Vector3(middle + corner.x, height - thick, corner.y)))
	brush.draw(lid, top, _LINE)
	for index: int in corners.size():
		var next := (index + 1) % corners.size()
		if _get_near(s, (corners[index] + corners[next]).normalized()) > TURNED_AWAY:
			brush.draw(PackedVector2Array([lid[index], lid[next], low[next], low[index]]), edge, _LINE)
