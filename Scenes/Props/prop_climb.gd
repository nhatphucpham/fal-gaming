class_name PropClimb
extends RefCounted
## Paints what people of a film climb: a stone elephant for a child to ride,
## the end of a tiled wall and the mouth of a cellar. Whoever climbs is in
## front of them; the top of each is its row's `ledge`.

const _STONE := Color("98968c")
const _MOSS := Color("6d8a4a")
const _PLASTER := Color("d8c9a6")
const _BRICK := Color("b0674a")
const _TILE := Color("8c4a35")
const _WOOD := Color("8a5a3a")
const _DARK := Color("1d1a22")
const _IRON := Color("4b4a50")


## Lying down with its trunk curled before it, the back worn flat.
static func paint_elephant(brush: SideBrush, look: PropLook) -> void:
	var stone := look.get_color(_STONE)
	if look.eye != null:
		PropAlong.paint_elephant(brush, look.eye, stone)
		return
	brush.add(_box(-46, -6, 92, 7), stone.darkened(0.1))
	brush.add(_box(-42, -10, 84, 5), stone.lightened(0.04))
	brush.flush(2.6)
	# Tail, body, the far tusk, head.
	brush.line_around(_curve([Vector2(-35, -34), Vector2(-40, -28), Vector2(-39, -18)]), 2.4, 2.2)
	brush.trim(_curve([Vector2(-35, -34), Vector2(-40, -28), Vector2(-39, -18)]), stone.darkened(0.1), 2.4)
	brush.add(_blob([Vector2(-34, -10), Vector2(-38, -20), Vector2(-36, -36), Vector2(-27, -43), Vector2(-12, -44.4), Vector2(4, -44), Vector2(15, -45), Vector2(22, -38), Vector2(24, -20), Vector2(20, -10)]), stone)
	brush.add(_blob([Vector2(13, -44), Vector2(18, -53), Vector2(27, -56), Vector2(36, -51), Vector2(39, -42), Vector2(40, -30), Vector2(38, -20), Vector2(33, -20), Vector2(32, -29), Vector2(27, -30), Vector2(18, -31)]), stone.lightened(0.02))
	brush.flush(2.6)
	# The trunk goes down and curls up on the plinth.
	var trunk := _curve([Vector2(36, -30), Vector2(36.4, -20), Vector2(34, -14.6), Vector2(28.6, -14.4), Vector2(27, -18)])
	brush.line_around(trunk, 6.8, 2.6)
	brush.trim(trunk, stone.lightened(0.02), 6.8)
	for ring: float in [-27.0, -23.4, -19.8]:
		brush.trim(PackedVector2Array([Vector2(33.6, ring), Vector2(39, ring - 0.6)]), stone.darkened(0.28), 0.8)
	brush.draw(_blob([Vector2(32, -31), Vector2(38, -28), Vector2(44, -30), Vector2(39, -25), Vector2(32, -27)]), stone.lightened(0.24), 1.6)
	# Folded legs.
	brush.draw(_blob([Vector2(-35, -10), Vector2(-35, -20), Vector2(-26, -26), Vector2(-15, -22), Vector2(-12, -14), Vector2(-2, -13), Vector2(0, -10)]), stone.lightened(0.05), 2.0)
	brush.draw(_blob([Vector2(8, -10), Vector2(9, -18), Vector2(16, -20), Vector2(24, -17), Vector2(27, -12), Vector2(25, -10)]), stone.lightened(0.05), 2.0)
	# Ear and eye, and a cloth carved over the back.
	brush.draw(_blob([Vector2(14, -48), Vector2(8, -46), Vector2(7, -36), Vector2(11, -27), Vector2(17, -29), Vector2(21, -38), Vector2(20, -46)]), stone.darkened(0.05), 2.0)
	brush.trim(_curve([Vector2(14, -44), Vector2(11, -38), Vector2(13, -32)]), stone.darkened(0.25), 0.9)
	brush.trim(_curve([Vector2(28.6, -44), Vector2(30.6, -45.4), Vector2(32.6, -44)]), stone.darkened(0.55), 1.2)
	brush.trim(PackedVector2Array([Vector2(-27, -42.6), Vector2(-25, -29), Vector2(3, -29), Vector2(5, -43.6)]), stone.darkened(0.26), 1.2)
	brush.trim(PackedVector2Array([Vector2(-24, -32), Vector2(2.4, -32)]), stone.darkened(0.2), 0.8)
	for flower: float in [-18.0, -10.6, -3.2]:
		brush.trim(SideBrush.ellipse(Vector2(flower, -37), Vector2(2.4, 2.4)), stone.darkened(0.2), 0.8)
	for patch: Array in [[Vector2(-31, -39.6), Vector2(4.4, 1.8)], [Vector2(-36, -9.4), Vector2(6, 1.2)], [Vector2(24, -9.4), Vector2(9, 1.2)], [Vector2(24, -54.6), Vector2(4, 1.2)]]:
		brush.fill(SideBrush.ellipse(patch[0], patch[1]), _MOSS)


## Seen from its end, so that one goes over it from left to right: plaster
## over brick, tiles on top.
static func paint_wall(brush: SideBrush, look: PropLook) -> void:
	const TOP: float = -76.0
	var plaster := look.get_color(_PLASTER)
	if look.eye != null:
		PropAlong.paint_wall(brush, look.eye, plaster)
		return
	brush.add(_box(-10, -6, 20, 8), plaster.darkened(0.3))
	brush.add(_box(-8, TOP + 8, 16, -TOP - 13), plaster)
	brush.flush(2.6)
	brush.fill(_box(3, TOP + 9, 4, -TOP - 15), plaster.darkened(0.12))
	brush.fill(_box(-7, TOP + 9, 14, 3), plaster.darkened(0.24))
	# Where the plaster has come off.
	var bare := _blob([Vector2(-7, -38), Vector2(-2, -41), Vector2(3, -36), Vector2(2, -27), Vector2(5, -20), Vector2(-1, -16), Vector2(-7, -19)])
	brush.fill(bare, _BRICK)
	for course: float in [-35.0, -30.0, -25.0, -20.0]:
		brush.trim(PackedVector2Array([Vector2(-6.6, course), Vector2(2, course)]), _BRICK.darkened(0.35), 0.8)
	for joint: Vector2 in [Vector2(-3, -35), Vector2(-5, -30), Vector2(0, -30), Vector2(-2.6, -25)]:
		brush.trim(PackedVector2Array([joint, joint + Vector2(0, 5)]), _BRICK.darkened(0.35), 0.8)
	brush.trim(ShapeCanvas.smooth(PackedVector2Array([Vector2(4, -62), Vector2(1, -55), Vector2(4, -49), Vector2(2, -44)]), 5), plaster.darkened(0.4), 0.7)
	# The coping: a course of brick, and round tiles from the end.
	brush.add(_box(-10.6, TOP + 4, 21.2, 4.6), _BRICK.lightened(0.06))
	brush.flush(2.4)
	for tile: float in [-7.4, 0.0, 7.4]:
		brush.draw(_blob([Vector2(tile - 4.2, TOP + 4.4), Vector2(tile - 3.6, TOP + 1), Vector2(tile, TOP - 0.6), Vector2(tile + 3.6, TOP + 1), Vector2(tile + 4.2, TOP + 4.4)]), _TILE, 1.9)
		brush.trim(_curve([Vector2(tile - 1.8, TOP + 3.4), Vector2(tile, TOP + 1.8), Vector2(tile + 1.8, TOP + 3.4)]), _TILE.darkened(0.4), 0.8)


## A frame of stone round the hole, its lid laid open behind it, a ladder's
## ends over the rim. What goes in is cut off at the near rim.
static func paint_cellar(brush: SideBrush, look: PropLook) -> void:
	var wood := look.get_color(_WOOD)
	if look.eye != null:
		PropAlong.paint_cellar(brush, look.eye, wood, _IRON)
		return
	# The lid leans against its prop.
	var lid := PackedVector2Array([Vector2(21, -9), Vector2(39, -50), Vector2(44, -48), Vector2(27, -7)])
	brush.line_around(PackedVector2Array([Vector2(50, 0), Vector2(38, -36)]), 2.0, 2.4)
	brush.trim(PackedVector2Array([Vector2(50, 0), Vector2(38, -36)]), wood.darkened(0.25), 2.0)
	brush.draw(lid, wood, 2.4)
	for plank: float in [0.3, 0.68]:
		var from := lid[0].lerp(lid[1], plank)
		brush.trim(PackedVector2Array([from, from + Vector2(5.4, 2)]), _IRON, 2.2)
	brush.draw(PackedVector2Array([Vector2(-27, -7), Vector2(-22, -12), Vector2(24, -12), Vector2(29, -7)]), _STONE.lightened(0.08), 2.4)
	brush.fill(PackedVector2Array([Vector2(-22, -7), Vector2(-18.6, -10.6), Vector2(20.6, -10.6), Vector2(24, -7)]), _DARK)
	for rail: float in [-2.0, 9.0]:
		brush.line_around(PackedVector2Array([Vector2(rail, -7), Vector2(rail + 0.6, -17)]), 2.0, 2.2)
		brush.trim(PackedVector2Array([Vector2(rail, -7), Vector2(rail + 0.6, -16.4)]), wood.lightened(0.1), 2.0)
	brush.add(_box(-28, -7, 58, 9), _STONE)
	brush.flush(2.6)
	for joint: float in [-12.0, 5.0, 18.0]:
		brush.trim(PackedVector2Array([Vector2(joint, -6), Vector2(joint + 0.6, 1)]), _STONE.darkened(0.3), 0.9)
	brush.fill(SideBrush.ellipse(Vector2(-20, 0.6), Vector2(6, 1.4)), _MOSS)
	brush.fill(SideBrush.ellipse(Vector2(24, -6), Vector2(4, 0.9)), _MOSS)


static func _box(x: float, y: float, width: float, height: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(x, y), Vector2(x + width, y), Vector2(x + width, y + height), Vector2(x, y + height)])


static func _blob(points: Array[Vector2]) -> PackedVector2Array:
	return SideBrush.blob(PackedVector2Array(points))


static func _curve(points: Array[Vector2]) -> PackedVector2Array:
	return ShapeCanvas.smooth(PackedVector2Array(points), 6)
