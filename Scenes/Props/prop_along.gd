class_name PropAlong
extends RefCounted
## The large things of a place as they are seen along the stage, from before
## or behind the characters: the painters of PropYard, PropDoor and PropClimb draw the
## same things from the stage's side. All of it is put where PropEye sees it.
## [codeblock]
## PropAlong.paint_elephant(brush, look.eye, stone)
## [/codeblock]

const _TILE := Color("8c4a35")
const _BRICK := Color("b0674a")
const _DARK := Color("1d1a22")
const _STONE := Color("98968c")
const _MOSS := Color("6d8a4a")
const _POST := Color("684630")
const _LINE: float = 2.4


## `paint_front`: its side view from under the top down, without legs;
## `paint_candle` func(x: float) and `paint_censer` func() stand on the top.
static func paint_altar(brush: SideBrush, eye: PropEye, lacquer: Color, gold: Color, paint_front: Callable, paint_candle: Callable, paint_censer: Callable) -> void:
	const TOP: float = 54.0
	const DEEP: float = 17.0
	for x: float in _far_first(eye, [-48.0, 48.0]):
		for z: float in [-DEEP + 3.0, DEEP - 3.0]:
			eye.paint_box(brush, Vector3(x - 4.0, 0.0, z - 3.0), Vector3(x + 4.0, TOP - 5.0, z + 3.0), lacquer.darkened(0.2))
	eye.paint_box(brush, Vector3(-46.0, 13.0, -DEEP), Vector3(46.0, TOP - 5.0, DEEP), lacquer.darkened(0.12))
	eye.paint_aslant(brush, DEEP, paint_front)
	var end := -46.0 * eye.way
	brush.trim(eye.see_all([Vector3(end, 18.0, -DEEP + 4.0), Vector3(end, 18.0, DEEP - 4.0), Vector3(end, 44.0, DEEP - 4.0), Vector3(end, 44.0, -DEEP + 4.0), Vector3(end, 18.0, -DEEP + 4.0)]), gold, 1.0)
	eye.paint_box(brush, Vector3(-62.0, TOP - 6.0, -DEEP - 4.0), Vector3(62.0, TOP, DEEP + 4.0), lacquer.lightened(0.04))
	brush.trim(eye.see_all([Vector3(-62.0 * eye.way, TOP - 3.0, -DEEP - 2.0), Vector3(-62.0 * eye.way, TOP - 3.0, DEEP + 2.0)]), gold, 1.2)
	for x: float in _far_first(eye, [-21.0, 0.0, 21.0]):
		eye.paint_facing(brush, x, TOP, 0.0, paint_censer if x == 0.0 else paint_candle.bind(x))


## The house with its door stands beside the way; `paint_front` and `paint_roof`
## draw it from the side.
static func paint_house(brush: SideBrush, eye: PropEye, wall: Color, tile: Color, paint_front: Callable, paint_roof: Callable) -> void:
	const DEEP: float = 72.0
	const OUT: float = 12.0
	const OVER: float = 10.0
	const THICK: float = 7.0
	var half := PropDoor.HALF
	var eaves := PropDoor.EAVES
	var ridge := PropDoor.RIDGE
	var middle := -DEEP / 2.0
	# The end that is turned to us, up into the gable, on its footing.
	var end := -half * eye.way
	var edge := -(half + OVER) * eye.way
	brush.draw(eye.see_all([Vector3(end, 0.0, 0.0), Vector3(end, eaves, 0.0), Vector3(end, ridge - THICK, middle), Vector3(end, eaves, -DEEP), Vector3(end, 0.0, -DEEP)]), wall.darkened(0.1))
	brush.fill(eye.see_all([Vector3(end, 16.0, 0.0), Vector3(end, 28.0, -14.0), Vector3(end, 22.0, -30.0), Vector3(end, 33.0, -48.0), Vector3(end, 25.0, -DEEP), Vector3(end, 16.0, -DEEP)]), wall.darkened(0.2))
	brush.draw(eye.see_all([Vector3(end, 0.0, 1.0), Vector3(end, 16.0, 1.0), Vector3(end, 16.0, -DEEP - 1.0), Vector3(end, 0.0, -DEEP - 1.0)]), _STONE.darkened(0.1))
	brush.trim(eye.see_all([Vector3(end, 8.0, 0.0), Vector3(end, 8.0, -DEEP)]), _STONE.darkened(0.35), 1.0)
	for joint: Vector2 in [Vector2(8, -14), Vector2(8, -38), Vector2(8, -60), Vector2(0, -26), Vector2(0, -50)]:
		brush.trim(eye.see_all([Vector3(end, joint.x, joint.y), Vector3(end, joint.x + 8.0, joint.y)]), _STONE.darkened(0.35), 1.0)
	# The tie beam, and a round window over it.
	for z: float in [-3.5, -DEEP + 3.5]:
		brush.draw(eye.see_all([Vector3(end, 16.0, z - 3.5), Vector3(end, eaves, z - 3.5), Vector3(end, eaves, z + 3.5), Vector3(end, 16.0, z + 3.5)]), _POST)
	brush.draw(eye.see_all([Vector3(end, eaves - 10.0, 0.0), Vector3(end, eaves - 2.0, 0.0), Vector3(end, eaves - 2.0, -DEEP), Vector3(end, eaves - 10.0, -DEEP)]), _POST)
	eye.paint_facing(brush, end, eaves + 18.0, middle, func() -> void:
		brush.draw(SideBrush.dot(Vector2.ZERO, 8.0), _POST)
		brush.fill(SideBrush.dot(Vector2.ZERO, 5.6), _DARK)
		for bar: float in [-2.4, 2.4]:
			brush.trim(PackedVector2Array([Vector2(bar, -5), Vector2(bar, 5)]), _POST, 1.4))
	# Under the roof where it stands out over that end.
	for side: Array in [[OUT, 0.0], [-DEEP - OUT, -DEEP]]:
		brush.fill(eye.see_all([Vector3(end, eaves - THICK, side[1]), Vector3(end, ridge - THICK, middle), Vector3(edge, ridge - THICK, middle), Vector3(edge, eaves - THICK, side[0])]), _DARK.lightened(0.08))
	eye.paint_aslant(brush, 0.0, paint_front)
	brush.fill(eye.see_all([Vector3(-half, eaves, 0.0), Vector3(half, eaves, 0.0), Vector3(half, eaves - 1.0, OUT), Vector3(-half, eaves - 1.0, OUT)]), _DARK.lightened(0.08))
	eye.paint_aslant(brush, OUT, paint_roof, (OUT - middle) / (ridge - eaves), eaves)
	brush.draw(eye.see_all([Vector3(edge, eaves, OUT), Vector3(edge, ridge, middle), Vector3(edge, eaves, -DEEP - OUT), Vector3(edge, eaves - THICK, -DEEP - OUT), Vector3(edge, ridge - THICK, middle), Vector3(edge, eaves - THICK, OUT)]), tile.darkened(0.15))


## Lying on its plinth, it looks to the right of the stage.
static func paint_goat(brush: SideBrush, eye: PropEye, stone: Color) -> void:
	const TOP: float = 25.0
	_paint_plinth(brush, eye, stone)
	var paint_trunk := func() -> void:
		brush.draw(_blob([Vector2(-11, 0.4), Vector2(-12.6, -7), Vector2(-8, -14.6), Vector2(0, -16.6), Vector2(8, -14.6), Vector2(12.6, -7), Vector2(11, 0.4)]), stone, _LINE)
		_paint_moss(brush, Vector2(-3, -15.4), Vector2(5, 1.5))
	var paint_rump := func() -> void:
		for side: float in [-1.0, 1.0]:
			brush.draw(_blob([Vector2(side * 3, 0), Vector2(side * 4, -7), Vector2(side * 9.6, -9.4), Vector2(side * 13.4, -5), Vector2(side * 12.6, 0)]), stone.lightened(0.05), 2.0)
		brush.draw(_blob([Vector2(-2, -9), Vector2(-2.4, -13.6), Vector2(0, -16.4), Vector2(2.4, -13.6), Vector2(2, -9)]), stone.darkened(0.05), 1.8)
	var paint_neck := func() -> void:
		brush.draw(_blob([Vector2(-8, 0.4), Vector2(-8.6, -10), Vector2(-5.4, -22), Vector2(0, -27), Vector2(5.4, -22), Vector2(8.6, -10), Vector2(8, 0.4)]), stone, _LINE)
	var paint_legs := func() -> void:
		for side: float in [-1.0, 1.0]:
			brush.draw(_blob([Vector2(side * 1.6, 0), Vector2(side * 2, -4.4), Vector2(side * 6, -5.8), Vector2(side * 10, -4), Vector2(side * 10, 0)]), stone.lightened(0.05), 2.0)
	var parts: Array[Array] = [[-16.0, paint_rump], [-4.0, paint_trunk], [14.0, paint_neck], [18.0, _paint_goat_head.bind(brush, stone, eye.way < 0.0)], [23.0, paint_legs]]
	_paint_parts(brush, eye, TOP, parts)


static func _paint_goat_head(brush: SideBrush, stone: Color, is_face: bool) -> void:
	for side: float in [-1.0, 1.0]:
		var horn := _curve([Vector2(side * 2.4, -31), Vector2(side * 4.6, -36), Vector2(side * 8.6, -35.4), Vector2(side * 9.0, -31.0)])
		brush.line_around(horn, 2.4, 2.0)
		brush.trim(horn, stone.darkened(0.12), 2.4)
		brush.draw(_blob([Vector2(side * 4, -28.6), Vector2(side * 10.4, -27.4), Vector2(side * 10, -24.8), Vector2(side * 4.4, -25.4)]), stone.darkened(0.06), 1.8)
	if is_face:
		brush.draw(_blob([Vector2(-1.8, -20), Vector2(0, -14.4), Vector2(1.8, -20)]), stone.darkened(0.1), 1.6)
	brush.draw(_blob([Vector2(-3.2, -31), Vector2(-5.4, -27), Vector2(-3.6, -21), Vector2(0, -19), Vector2(3.6, -21), Vector2(5.4, -27), Vector2(3.2, -31), Vector2(0, -32)]), stone, _LINE)
	if not is_face:
		return
	for side: float in [-1.0, 1.0]:
		brush.trim(PackedVector2Array([Vector2(side * 2.2, -27), Vector2(side * 4.0, -26.6)]), stone.darkened(0.55), 1.0)
		brush.trim(PackedVector2Array([Vector2(side * 0.6, -21.6), Vector2(side * 1.4, -22.2)]), stone.darkened(0.5), 0.7)


static func _paint_plinth(brush: SideBrush, eye: PropEye, stone: Color) -> void:
	eye.paint_box(brush, Vector3(-24, 0, -16), Vector3(24, 5, 16), stone.darkened(0.08))
	eye.paint_box(brush, Vector3(-20, 5, -13), Vector3(20, 20, 13), stone.darkened(0.03))
	var end := -20.0 * eye.way
	brush.trim(eye.see_all([Vector3(end, 8, -9), Vector3(end, 8, 9), Vector3(end, 16, 9), Vector3(end, 16, -9), Vector3(end, 8, -9)]), stone.darkened(0.2), 0.8)
	eye.paint_box(brush, Vector3(-23.4, 20, -15.6), Vector3(23.4, 25, 15.6), stone.lightened(0.02))
	eye.paint_facing(brush, -24.0 * eye.way, 3.0, 0.0, func() -> void:
		_paint_moss(brush, Vector2(-10, 0), Vector2(4.4, 1.6))
		_paint_moss(brush, Vector2(9, 1.4), Vector2(6, 1.4)))


## Lying down, its head to the right of the stage, the back worn flat.
static func paint_elephant(brush: SideBrush, eye: PropEye, stone: Color) -> void:
	const TOP: float = 10.0
	eye.paint_box(brush, Vector3(-46, 0, -25), Vector3(46, 6, 25), stone.darkened(0.1))
	eye.paint_box(brush, Vector3(-42, 6, -22), Vector3(42, TOP, 22), stone.lightened(0.02))
	var paint_rump := func() -> void:
		for side: float in [-1.0, 1.0]:
			brush.draw(_blob([Vector2(side * 6, 0), Vector2(side * 7, -11), Vector2(side * 14, -15), Vector2(side * 20, -9), Vector2(side * 19, 0)]), stone.lightened(0.05), 2.0)
		if eye.way > 0.0:
			var tail := _curve([Vector2(0, -27), Vector2(1.6, -18), Vector2(0.4, -8)])
			brush.line_around(tail, 2.6, 2.2)
			brush.trim(tail, stone.darkened(0.1), 2.6)
	var paint_body := func() -> void:
		brush.draw(_blob([Vector2(-15, 0), Vector2(-18.6, -10), Vector2(-17.6, -24), Vector2(-10, -33), Vector2(0, -34.4), Vector2(10, -33), Vector2(17.6, -24), Vector2(18.6, -10), Vector2(15, 0)]), stone, _LINE)
		# The cloth over its back.
		brush.trim(_curve([Vector2(-17.8, -16), Vector2(-15.4, -18.4), Vector2(-15.8, -26)]), stone.darkened(0.26), 1.2)
		brush.trim(_curve([Vector2(17.8, -16), Vector2(15.4, -18.4), Vector2(15.8, -26)]), stone.darkened(0.26), 1.2)
		_paint_moss(brush, Vector2(7, -32.6), Vector2(4.6, 1.5))
	var paint_legs := func() -> void:
		for side: float in [-1.0, 1.0]:
			brush.draw(_blob([Vector2(side * 5, 0), Vector2(side * 5.4, -8), Vector2(side * 11, -10.4), Vector2(side * 16.4, -7), Vector2(side * 16, 0)]), stone.lightened(0.05), 2.0)
	var parts: Array[Array] = [[-30.0, paint_rump], [-8.0, paint_body], [26.0, _paint_elephant_head.bind(brush, stone, eye.way < 0.0)], [22.0 if eye.way > 0.0 else 34.0, paint_legs]]
	if eye.way < 0.0:
		# The trunk curls up before the legs.
		parts.append([34.4, func() -> void:
			var trunk := _curve([Vector2(0, -27), Vector2(0.4, -14), Vector2(1.4, -5.4), Vector2(6.4, -3.6), Vector2(8.6, -8)])
			brush.line_around(trunk, 6.8, 2.6)
			brush.trim(trunk, stone.lightened(0.02), 6.8)
			for ring: float in [-22.0, -18.0, -14.0]:
				brush.trim(PackedVector2Array([Vector2(-2.8, ring), Vector2(3.2, ring)]), stone.darkened(0.28), 0.8)])
	_paint_parts(brush, eye, TOP, parts)


static func _paint_elephant_head(brush: SideBrush, stone: Color, is_face: bool) -> void:
	for side: float in [-1.0, 1.0]:
		brush.draw(_blob([Vector2(side * 7, -42), Vector2(side * 16, -43), Vector2(side * 22, -35), Vector2(side * 20, -23), Vector2(side * 14, -17), Vector2(side * 9, -23)]), stone.darkened(0.05), 2.0)
		if is_face:
			brush.trim(_curve([Vector2(side * 12, -39), Vector2(side * 17, -33), Vector2(side * 14.6, -23)]), stone.darkened(0.25), 0.9)
	brush.draw(_blob([Vector2(-6, -20), Vector2(-9.6, -28), Vector2(-10.4, -37), Vector2(-6.4, -45), Vector2(0, -44), Vector2(6.4, -45), Vector2(10.4, -37), Vector2(9.6, -28), Vector2(6, -20), Vector2(0, -18)]), stone.lightened(0.02), _LINE)
	_paint_moss(brush, Vector2(-3.6, -44), Vector2(3.6, 1.2))
	if not is_face:
		return
	for side: float in [-1.0, 1.0]:
		brush.trim(_curve([Vector2(side * 4.6, -33), Vector2(side * 6.4, -34.6), Vector2(side * 8.2, -33)]), stone.darkened(0.55), 1.2)
		brush.draw(_blob([Vector2(side * 5.4, -23.6), Vector2(side * 9, -24), Vector2(side * 13.4, -13.6), Vector2(side * 9, -17)]), stone.lightened(0.24), 1.6)


## It lies across the way, plastered and tiled, to both sides out of sight.
static func paint_wall(brush: SideBrush, eye: PropEye, plaster: Color) -> void:
	const HALF: float = 230.0
	const TOP: float = 76.0
	const TILE: float = 11.5
	var face := -8.0 * eye.way
	eye.paint_box(brush, Vector3(-10, 0, -HALF), Vector3(10, 6, HALF), plaster.darkened(0.3))
	eye.paint_box(brush, Vector3(-8, 6, -HALF), Vector3(8, TOP - 6.0, HALF), plaster)
	brush.fill(eye.see_all([Vector3(face, TOP - 13.0, -HALF), Vector3(face, TOP - 13.0, HALF), Vector3(face, TOP - 8.0, HALF), Vector3(face, TOP - 8.0, -HALF)]), plaster.darkened(0.2))
	# Where the plaster has come off.
	for bare: Vector3 in [Vector3(-96, 30, 1.2), Vector3(44, 22, 1.0), Vector3(150, 42, 0.8)]:
		eye.paint_facing(brush, face, bare.y, bare.x, _paint_bricks.bind(brush, bare.z))
	for crack: Vector2 in [Vector2(-30, 58), Vector2(98, 60), Vector2(-160, 56)]:
		eye.paint_facing(brush, face, crack.y, crack.x, func() -> void: brush.trim(_curve([Vector2(0, 0), Vector2(-3, 7), Vector2(1, 13), Vector2(-2, 19)]), plaster.darkened(0.4), 0.7))
	eye.paint_box(brush, Vector3(-10.6, TOP - 8.6, -HALF), Vector3(10.6, TOP - 4.0, HALF), _BRICK.lightened(0.06))
	eye.paint_box(brush, Vector3(-11, TOP - 4.0, -HALF), Vector3(11, TOP, HALF), _TILE)
	for index: int in int(HALF * 2.0 / TILE):
		var z := -HALF + (index + 0.5) * TILE
		eye.paint_facing(brush, -11.0 * eye.way, TOP - 2.4, z, func() -> void:
			brush.draw(SideBrush.dot(Vector2.ZERO, 3.7, 14), _TILE.lightened(0.05), 1.5)
			brush.trim(_curve([Vector2(-1.8, 1.0), Vector2(0, -0.8), Vector2(1.8, 1.0)]), _TILE.darkened(0.4), 0.8))


static func _paint_bricks(brush: SideBrush, size: float) -> void:
	var bare := PackedVector2Array()
	for point: Vector2 in _blob([Vector2(-15, -8), Vector2(-5, -12), Vector2(7, -9), Vector2(15, -2), Vector2(8, 7), Vector2(-4, 10), Vector2(-13, 5)]):
		bare.append(point * size)
	brush.fill(bare, _BRICK)
	brush.canvas.push_clip(bare)
	for course: int in 5:
		var y := (-9.0 + course * 5.0) * size
		brush.trim(PackedVector2Array([Vector2(-20, y), Vector2(20, y)]), _BRICK.darkened(0.35), 0.8)
		for joint: int in 4:
			var x := (-15.0 + joint * 10.0 + (course % 2) * 5.0) * size
			brush.trim(PackedVector2Array([Vector2(x, y), Vector2(x, y + 5.0 * size)]), _BRICK.darkened(0.35), 0.8)
	brush.canvas.pop_clip(1)


## The hole goes into the ground; its lid stands open to the right of the stage.
static func paint_cellar(brush: SideBrush, eye: PropEye, wood: Color, iron: Color) -> void:
	const WIDE: float = 17.0
	const RIM: float = 7.0
	var paint_lid := func() -> void:
		var top := eye.way * 2.5
		for z: float in [-WIDE + 3.0, WIDE - 3.0]:
			var prop := eye.see_all([Vector3(50, 0, z), Vector3(38, 36, z)])
			brush.line_around(prop, 2.0, 2.4)
			brush.trim(prop, wood.darkened(0.25), 2.0)
		brush.draw(eye.see_all([Vector3(24, 8, -WIDE), Vector3(24, 8, WIDE), Vector3(42, 49, WIDE), Vector3(42, 49, -WIDE)]), wood, _LINE)
		for plank: float in [-0.5, 0.0, 0.5]:
			brush.trim(eye.see_all([Vector3(24, 8, plank * WIDE), Vector3(42, 49, plank * WIDE)]), wood.darkened(0.3), 0.9)
		for band: float in [0.25, 0.72]:
			brush.trim(eye.see_all([Vector3(lerpf(24, 42, band) - top, lerpf(8, 49, band), -WIDE + 1.0), Vector3(lerpf(24, 42, band) - top, lerpf(8, 49, band), WIDE - 1.0)]), iron, 2.2)
	if eye.way > 0.0:
		paint_lid.call()
	eye.paint_box(brush, Vector3(-28, 0, -WIDE - 5.0), Vector3(30, RIM, WIDE + 5.0), _STONE)
	brush.fill(eye.see_all([Vector3(-22, RIM, -WIDE), Vector3(24, RIM, -WIDE), Vector3(24, RIM, WIDE), Vector3(-22, RIM, WIDE)]), _DARK)
	for z: float in [-6.0, 6.0]:
		var rail := eye.see_all([Vector3(3, RIM - 1.0, z), Vector3(3, 17, z)])
		brush.line_around(rail, 2.0, 2.2)
		brush.trim(rail, wood.lightened(0.1), 2.0)
	eye.paint_facing(brush, -28.0 * eye.way, 0.0, 0.0, func() -> void:
		for joint: float in [-10.0, 6.0]:
			brush.trim(PackedVector2Array([Vector2(joint, -6), Vector2(joint + 0.6, -0.4)]), _STONE.darkened(0.3), 0.9)
		_paint_moss(brush, Vector2(-15, -0.6), Vector2(5, 1.3)))
	if eye.way < 0.0:
		paint_lid.call()


# [x, paint], each of which draws what faces us there.
static func _paint_parts(brush: SideBrush, eye: PropEye, stand_at: float, parts: Array[Array]) -> void:
	parts.sort_custom(func(a: Array, b: Array) -> bool: return a[0] * eye.way > b[0] * eye.way)
	for part: Array in parts:
		eye.paint_facing(brush, part[0], stand_at, 0.0, part[1])


static func _far_first(eye: PropEye, places: Array[float]) -> Array[float]:
	var sorted := places.duplicate()
	sorted.sort_custom(func(a: float, b: float) -> bool: return a * eye.way > b * eye.way)
	return sorted


static func _paint_moss(brush: SideBrush, at: Vector2, half: Vector2) -> void:
	brush.fill(SideBrush.ellipse(at, half), Color(_MOSS, 0.9))


static func _blob(points: Array[Vector2]) -> PackedVector2Array:
	return SideBrush.blob(PackedVector2Array(points))


static func _curve(points: Array[Vector2]) -> PackedVector2Array:
	return ShapeCanvas.smooth(PackedVector2Array(points), 6)
