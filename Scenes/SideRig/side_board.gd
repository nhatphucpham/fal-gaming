class_name SideBoard
extends RefCounted
## The table one sits at to eat or read, with its stool: things in space,
## so that it stands before the figure from wherever that is seen. They
## grow out of the ground with the pose's SET, which lays the meal from 1 to 2.
## [codeblock]
## SideBoard.paint_table(brush, subject)
## [/codeblock]
## The prop store has both without a figure (PropMeal).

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
const HEIGHT: float = 38.0
const _THICK: float = 3.4
const _STOOL_X: float = -3.0
const _STOOL_HALF: float = 11.0
const STOOL_HEIGHT: float = 26.0
const _SEAT_THICK: float = 4.6


## From where the furniture is seen, and how big it is.
class View:
	extends RefCounted
	var size: float = 1.0
	## How far it has come out of the ground, 0..1.
	var up: float = 1.0
	## Of the turn to us: the side it is seen from has cosine 1.
	var sine: float = 0.0
	var cosine: float = 1.0
	## How far down a thing is seen for each unit it is nearer to us.
	var nearer: float = 0.2
	## func(point: Vector2, to the near side: float) -> Vector2
	var project: Callable = func(point: Vector2, _z: float) -> Vector2: return point
	## In place of all that, func(point: Vector3) -> Vector2: for a table that
	## is not the figure's own, or one seen in perspective.
	var spot: Callable

	static func of(s: SideSubject) -> View:
		var view := View.new()
		view.size = SideProps.SIZE * s.frame.body.leg_scale
		view.up = minf(s.v[SidePose.SET], 1.0)
		view.sine = s.frame.sine
		view.cosine = s.frame.cosine
		view.project = s.project
		if s.seat != null:
			view.spot = s.seat.see
		return view

	## x along the way the figure looks, y up, z to its near side.
	func see(point: Vector3) -> Vector2:
		if spot.is_valid():
			return spot.call(point)
		var seen: Vector2 = project.call(Vector2(point.x, -point.y * up) * size, point.z * size)
		return seen + Vector2(0.0, point.z * size * nearer * cosine)

	## Larger is nearer to us.
	func get_near(corner: Vector2) -> float:
		return corner.x * sine + corner.y * cosine


## Whether the figure hides it, or it the figure.
static func is_behind(s: SideSubject) -> bool:
	return s.frame.is_flat and s.frame.sine < 0.0


static func paint_table(brush: SideBrush, s: SideSubject) -> void:
	var view := View.of(s)
	var middle := (_ENDS.x + _ENDS.y) / 2.0
	if s.seat != null:
		s.seat.paint_table.call(brush)
	else:
		paint_bare_table(brush, view, middle)
	if s.v[SidePose.PROP] == SideProps.Held.CUP:
		SideFurniture.paint_pot(brush, Transform2D(Vector2(view.size, 0.0), Vector2(0.0, view.size * view.up), view.see(Vector3(middle + 9.0, HEIGHT, 0.0))))
	elif s.v[SidePose.SET] > 1.02:
		SideMeal.paint_dishes(brush, view.size, minf(s.v[SidePose.SET] - 1.0, 1.0), func(x: float, z: float) -> Vector2: return view.see(Vector3(x, HEIGHT, z)))


static func paint_stool(brush: SideBrush, s: SideSubject) -> void:
	if s.seat == null:
		paint_bare_stool(brush, View.of(s), _STOOL_X)


## `middle`: where it stands, along the way the figure looks.
static func paint_bare_table(brush: SideBrush, view: View, middle: float) -> void:
	var half := Vector2((_ENDS.y - _ENDS.x) / 2.0, _HALF)
	_paint_legs(brush, view, middle, half - Vector2(3.0, 2.4), HEIGHT, 1.8)
	_paint_slab(brush, view, middle, half - Vector2(2.6, 2.0), HEIGHT - _THICK, 3.6, _FRAME, _FRAME)
	_paint_slab(brush, view, middle, half, HEIGHT, _THICK, _TOP, _EDGE)


static func paint_bare_stool(brush: SideBrush, view: View, middle: float, height: float = STOOL_HEIGHT) -> void:
	var half := Vector2(_STOOL_HALF, _STOOL_HALF * 0.7)
	_paint_legs(brush, view, middle, half - Vector2(1.6, 1.2), height, 1.5)
	_paint_slab(brush, view, middle, half - Vector2(2.0, 1.6), 12.0, 2.6, _FRAME, _FRAME)
	_paint_slab(brush, view, middle, half, height, _SEAT_THICK, _SEAT, _SEAT.darkened(0.08))


# Its corners round the middle, the one nearest to us last but one.
static func _get_corners(half: Vector2) -> Array[Vector2]:
	return [Vector2(-half.x, -half.y), Vector2(half.x, -half.y), Vector2(half.x, half.y), Vector2(-half.x, half.y)]


static func _paint_legs(brush: SideBrush, view: View, middle: float, half: Vector2, height: float, thick: float) -> void:
	var corners := _get_corners(half)
	corners.sort_custom(func(a: Vector2, b: Vector2) -> bool: return view.get_near(a) < view.get_near(b))
	for index: int in corners.size():
		var top := view.see(Vector3(middle + corners[index].x, height - 1.0, corners[index].y))
		var foot := view.see(Vector3(middle + corners[index].x, 0.0, corners[index].y))
		var side := Vector2(thick * view.size, 0.0)
		brush.draw(PackedVector2Array([top - side, top + side, foot + side, foot - side]), _LEG if index > 1 else _LEG_FAR, _LINE)


# A flat box: its top and the sides that are turned to us.
static func _paint_slab(brush: SideBrush, view: View, middle: float, half: Vector2, height: float, thick: float, top: Color, edge: Color) -> void:
	const TURNED_AWAY: float = 0.02
	var corners := _get_corners(half)
	var lid := PackedVector2Array()
	var low := PackedVector2Array()
	for corner: Vector2 in corners:
		lid.append(view.see(Vector3(middle + corner.x, height, corner.y)))
		low.append(view.see(Vector3(middle + corner.x, height - thick, corner.y)))
	brush.draw(lid, top, _LINE)
	for index: int in corners.size():
		var next := (index + 1) % corners.size()
		if view.get_near((corners[index] + corners[next]).normalized()) > TURNED_AWAY:
			brush.draw(PackedVector2Array([lid[index], lid[next], low[next], low[index]]), edge, _LINE)
