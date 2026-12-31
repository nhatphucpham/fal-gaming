class_name PropDoor
extends RefCounted
## The back of a small house with a locked door in it, in the prop store:
## plaster on a stone footing, a barred window to each side, a tiled roof.
## Opened, the bar leans on the wall and both leaves stand inwards.
## [codeblock]
## PropDoor.paint(brush, look)
## [/codeblock]

## Half the wall's width, and its height.
const HALF: float = 118.0
const HIGH: float = 142.0
## The roof: up to its eaves and its ridge.
const EAVES: float = 138.0
const RIDGE: float = 200.0

const _STONE := Color("98968c")
const _MOSS := Color("6d8a4a")
const _BRONZE := Color("8a6a3a")
const _TIMBER := Color("6f4a30")
const _WALL := Color("cbb68c")
const _BRICK := Color("a8604a")
const _TILE := Color("8a4b38")
const _IRON := Color("4b4a50")
const _DUST := Color("cfc4ae")
const _SHADE := Color("2a1c22")


static func paint(brush: SideBrush, look: PropLook) -> void:
	const FROM_STAGE := Vector3(0.0, 70.0, 260.0)
	var timber := look.get_color(_TIMBER)
	if look.eye != null:
		PropAlong.paint_house(brush, look.eye, _WALL, _TILE, _paint_front.bind(brush, timber, look.opening, look.eye.get_place()), _paint_roof.bind(brush))
	else:
		_paint_front(brush, timber, look.opening, FROM_STAGE)
		_paint_roof(brush)


# `eye`: from where it is looked at, for what is seen through the doorway.
static func _paint_front(brush: SideBrush, timber: Color, opening: float, eye: Vector3) -> void:
	# The bar is off by then.
	const UNBARRED: float = 0.35
	_paint_wall(brush)
	for side: float in [-1.0, 1.0]:
		_paint_window(brush, timber, side * 80.0)
		brush.draw(_box(side * 112.0 - 6.0, -HIGH, 12, HIGH - 15.0), timber.darkened(0.06))
		brush.fill(_box(side * 112.0 - 4.4, -HIGH, 2.6, HIGH - 16.4), timber.lightened(0.1))
	# Frame, lintel and threshold.
	for x: float in [-49.0, 41.0]:
		brush.add(_box(x, -126, 8, 126), timber.darkened(0.12))
	brush.add(_box(-56, -133, 112, 9), timber)
	brush.flush()
	_paint_doorway(brush, timber, smoothstep(UNBARRED, 1.0, opening), eye)
	brush.draw(_box(-58, -6, 116, 8), _STONE.lightened(0.02))
	brush.trim(PackedVector2Array([Vector2(-56, -3.8), Vector2(56, -3.8)]), _STONE.darkened(0.2), 0.7)
	# What the eaves keep from the light, and the ends of the rafters.
	brush.canvas.fill_gradient(_box(-HALF, -HIGH, HALF * 2.0, 40), Vector2(0, -HIGH), Vector2(0, -HIGH + 40.0), [0.0, 1.0], [Color(_SHADE, 0.55), Color(_SHADE, 0.0)])
	for index: int in 17:
		brush.add(_box(-114.5 + index * 14.0, -141, 5, 8), timber.darkened(0.2))
	brush.flush(1.8)
	_paint_bar(brush, timber, smoothstep(0.0, UNBARRED, opening), opening <= UNBARRED)


# Old plaster: stained from below, off the bricks here and there.
static func _paint_wall(brush: SideBrush) -> void:
	const FOOT: float = -16.0
	brush.draw(_box(-HALF, -HIGH, HALF * 2.0, HIGH), _WALL)
	brush.canvas.fill_gradient(_box(-HALF, FOOT - 34.0, HALF * 2.0, 34), Vector2(0, FOOT - 34.0), Vector2(0, FOOT), [0.0, 1.0], [Color(_MOSS.darkened(0.45), 0.0), Color(_MOSS.darkened(0.45), 0.42)])
	for bare: Vector3 in [Vector3(90, -33, 1.0), Vector3(-104, -112, 0.7)]:
		_paint_bricks(brush, Vector2(bare.x, bare.y), bare.z)
	for crack: Array in [[Vector2(100, -124), Vector2(97, -114), Vector2(101, -106), Vector2(98, -100)], [Vector2(-60, -40), Vector2(-63, -33), Vector2(-59, -27)], [Vector2(62, -56), Vector2(65, -48), Vector2(62, -42), Vector2(66, -35)]]:
		brush.trim(ShapeCanvas.smooth(PackedVector2Array(crack), 5), _WALL.darkened(0.42), 0.7)
	# The footing, two courses of cut stone.
	brush.draw(_box(-HALF - 3.0, FOOT, HALF * 2.0 + 6.0, 17), _STONE.darkened(0.12))
	for course: int in 2:
		for index: int in 11:
			var x := -HALF - 2.0 + index * 23.0 - course * 11.0
			var from := maxf(x, -HALF - 2.0)
			var to := minf(x + 22.0, HALF + 2.0)
			var tone := 0.08 * float((index * 5 + course * 3) % 4) - 0.1
			if to > from:
				brush.fill(_box(from, FOOT + 1.4 + course * 7.8, to - from, 6.8), _STONE.lightened(tone) if tone > 0.0 else _STONE.darkened(-tone))
	for patch: Vector2 in [Vector2(-96, FOOT), Vector2(74, FOOT), Vector2(108, FOOT + 7.6), Vector2(-68, FOOT + 7.6)]:
		brush.fill(SideBrush.blob(PackedVector2Array([patch + Vector2(-9, 0.6), patch + Vector2(-4, -1.8), patch + Vector2(3, -1.2), patch + Vector2(9, 0.6), patch + Vector2(4, 2.6), patch + Vector2(-3, 1.8)])), _MOSS)


static func _paint_bricks(brush: SideBrush, at: Vector2, size: float) -> void:
	var bare := PackedVector2Array()
	for point: Vector2 in SideBrush.blob(PackedVector2Array([Vector2(-14, -9), Vector2(-3, -13), Vector2(8, -10), Vector2(15, -1), Vector2(9, 9), Vector2(-5, 12), Vector2(-15, 5)])):
		bare.append(at + point * size)
	brush.trim(bare + PackedVector2Array([bare[0]]), _WALL.darkened(0.3), 1.6)
	brush.fill(bare, _BRICK.darkened(0.28))
	brush.canvas.push_clip(bare)
	for course: int in 6:
		for index: int in 5:
			var corner := at + Vector2(-24.0 + index * 10.0 + (course % 2) * 5.0, -13.0 + course * 4.6)
			brush.fill(_box(corner.x, corner.y, 9.2, 3.8), _BRICK.lightened(0.05 * ((index + course * 2) % 3)))
	brush.canvas.pop_clip(1)


# Turned wooden bars before a dark room.
static func _paint_window(brush: SideBrush, timber: Color, x: float) -> void:
	brush.draw(_box(x - 17, -104, 34, 42), timber.darkened(0.1))
	brush.fill(_box(x - 13, -100, 26, 34), timber.darkened(0.78))
	for index: int in 5:
		var bar := x - 10.4 + index * 5.2
		brush.fill(_box(bar - 1.1, -100, 2.2, 34), timber.lightened(0.04))
		for y: float in [-92.0, -83.0, -74.0]:
			brush.fill(SideBrush.dot(Vector2(bar, y), 1.7, 10), timber.lightened(0.1))
	brush.draw(_box(x - 20, -63, 40, 5), timber, 1.8)


# From the ridge (`down` 0) to the eaves (1), `along` -1..1: it sags and its corners rise.
static func _on_roof(along: float, down: float) -> Vector2:
	var low := -EAVES - 13.0 * pow(absf(along), 5.0)
	return Vector2(along * lerpf(106.0, 138.0, pow(down, 1.9)), lerpf(-RIDGE, low, down))


static func _paint_roof(brush: SideBrush) -> void:
	const RIBS: int = 27
	const COURSES: int = 8
	const STEPS: int = 10
	var edge := PackedVector2Array()
	for step: int in STEPS + 1:
		edge.append(_on_roof(-1.0, 1.0 - step / float(STEPS)))
	for step: int in STEPS + 1:
		edge.append(_on_roof(1.0, step / float(STEPS)))
	for step: int in range(1, RIBS):
		edge.append(_on_roof(1.0 - 2.0 * step / RIBS, 1.0))
	brush.draw(edge, _TILE.darkened(0.3))
	brush.canvas.push_clip(edge)
	for rib: int in RIBS:
		var along := -1.0 + (rib + 0.5) * 2.0 / RIBS
		for course: int in COURSES:
			var top := _on_roof(along, course / float(COURSES))
			var end := _on_roof(along, (course + 1) / float(COURSES))
			var tone := 0.05 * float((rib * 7 + course * 5) % 4)
			brush.trim(PackedVector2Array([top, end]), _TILE.lightened(tone), 6.2)
			brush.trim(PackedVector2Array([top + Vector2(1.2, 0), end + Vector2(1.2, -1)]), _TILE.lightened(tone + 0.14), 1.3)
			brush.trim(ShapeCanvas.smooth(PackedVector2Array([end + Vector2(-3.2, -1.4), end, end + Vector2(3.2, -1.4)]), 4), _TILE.darkened(0.5), 0.9)
	for patch: Array in [[-0.62, 0.5], [0.34, 0.76], [0.8, 0.36], [-0.2, 0.2]]:
		var at := _on_roof(patch[0], patch[1])
		brush.fill(SideBrush.blob(PackedVector2Array([at + Vector2(-8, 0), at + Vector2(-3, -2.4), at + Vector2(5, -1.6), at + Vector2(8, 0.8), at + Vector2(1, 2.4)])), Color(_MOSS, 0.7))
	brush.canvas.pop_clip(1)
	# Round ends of the tiles.
	for rib: int in RIBS:
		var at := _on_roof(-1.0 + (rib + 0.5) * 2.0 / RIBS, 1.0)
		brush.draw(SideBrush.dot(at, 3.3, 14), _TILE.lightened(0.12), 1.4)
		brush.fill(SideBrush.dot(at, 1.3, 10), _TILE.darkened(0.25))
	# The ridge, its ends curled up.
	brush.draw(ShapeCanvas.smooth(PackedVector2Array([Vector2(-107, -196), Vector2(-60, -195), Vector2(0, -194.6), Vector2(60, -195), Vector2(107, -196), Vector2(120, -204), Vector2(125, -217), Vector2(116, -210), Vector2(104, -205), Vector2(60, -203.6), Vector2(0, -203), Vector2(-60, -203.6), Vector2(-104, -205), Vector2(-116, -210), Vector2(-125, -217), Vector2(-120, -204), Vector2(-107, -196)]), 5), _STONE.lightened(0.12))
	brush.trim(PackedVector2Array([Vector2(-102, -200.4), Vector2(0, -198.8), Vector2(102, -200.4)]), _STONE.darkened(0.25), 0.9)


# The two leaves and, as far as they are open, the dark room behind.
static func _paint_doorway(brush: SideBrush, timber: Color, swing: float, eye: Vector3) -> void:
	const WIDEST: float = 1.36
	const DEEP: float = -90.0
	const FLOOR: float = 6.0
	var frame := _box(-41, -124, 82, 118)
	brush.fill(frame, timber.darkened(0.5 + 0.3 * swing))
	brush.canvas.push_clip(frame)
	if swing > 0.0:
		var ground := PackedVector2Array()
		for corner: Vector3 in [Vector3(-90, FLOOR, 0), Vector3(90, FLOOR, 0), Vector3(90, FLOOR, DEEP), Vector3(-90, FLOOR, DEEP)]:
			ground.append(_see_through(corner, eye))
		brush.fill(ground, _STONE.darkened(0.66))
	for leaf: float in [-1.0, 1.0]:
		_paint_leaf(brush, timber, leaf, swing * WIDEST, eye)
	brush.canvas.pop_clip(1)


# One leaf, turned inwards by `angle` on its hinge at the frame.
static func _paint_leaf(brush: SideBrush, timber: Color, leaf: float, angle: float, eye: Vector3) -> void:
	const HINGE: float = 40.4
	var turn := func(points: PackedVector2Array) -> PackedVector2Array:
		if angle == 0.0:
			return points
		var seen := PackedVector2Array()
		for point: Vector2 in points:
			var out := HINGE - absf(point.x)
			seen.append(_see_through(Vector3(leaf * (HINGE - out * cos(angle)), -point.y, -out * sin(angle)), eye))
		return seen
	var from := -40.4 if leaf < 0.0 else 0.6
	# Turned away from the light.
	var wood := timber.darkened(0.22 * sin(angle))
	brush.draw(turn.call(_box(from, -123, 39.8, 117)), wood.lightened(0.07), 2.0)
	for plank: int in 4:
		var x := from + (plank + 1) * 8.0
		brush.trim(turn.call(PackedVector2Array([Vector2(x, -122), Vector2(x, -7)])), wood.darkened(0.3), 0.7)
		brush.trim(turn.call(ShapeCanvas.smooth(PackedVector2Array([Vector2(x - 4, -116), Vector2(x - 3.2, -70), Vector2(x - 4.6, -14)]), 8)), wood.darkened(0.12), 0.45)
	for y: float in [-108.0, -22.0]:
		brush.draw(turn.call(_box(from + 1.6, y, 36.6, 5)), wood.darkened(0.14), 1.4)
		for nail: int in 3:
			brush.fill(turn.call(SideBrush.dot(Vector2(from + 7 + nail * 13, y + 2.5), 1.0, 10)), _IRON.lightened(0.2))
	if angle > 0.0:
		_paint_bracket(brush, leaf * 19.0, turn)


# Where `point`, behind the wall's face (z < 0), is seen on that face.
static func _see_through(point: Vector3, eye: Vector3) -> Vector2:
	var at := eye + (point - eye) * (eye.z / (eye.z - point.z))
	return Vector2(at.x, -at.y)


static func _paint_bracket(brush: SideBrush, x: float, turn: Callable) -> void:
	brush.draw(turn.call(_box(x - 3, -72, 6, 13)), _IRON, 1.6)


# The bar with its lock: `off` 0 across the door, 1 leaning on the wall.
static func _paint_bar(brush: SideBrush, timber: Color, off: float, is_shut: bool) -> void:
	const ACROSS := Vector2(0, -65.5)
	const LEANING := Vector2(-72, -29)
	var before := brush.canvas.transform
	var lean := -1.36 * off
	var middle := ACROSS.lerp(LEANING, off)
	brush.canvas.transform = before * Transform2D(lean, middle)
	brush.draw(_box(-30, -3.5, 60, 7), timber.darkened(0.28), 2.2)
	_paint_dust(brush, [Vector2(-30, -3.7), Vector2(-10, -4.7), Vector2(10, -4.4), Vector2(30, -3.7), Vector2(16, -1.9), Vector2(-14, -1.7)], 0.6 * (1.0 - off))
	brush.canvas.transform = before
	if is_shut:
		for x: float in [-19.0, 19.0]:
			_paint_bracket(brush, x, func(points: PackedVector2Array) -> PackedVector2Array: return points)
	# The lock hangs straight down from it.
	brush.canvas.transform = before * Transform2D(0.0, middle - ACROSS)
	_paint_lock(brush, 1.0 - off)
	brush.canvas.transform = before


static func _paint_lock(brush: SideBrush, dust: float) -> void:
	var shackle := ShapeCanvas.smooth(PackedVector2Array([Vector2(-4.4, -58), Vector2(-4.4, -66), Vector2(0, -70.4), Vector2(4.4, -66), Vector2(4.4, -58)]), 6)
	brush.line_around(shackle, 1.9, 1.7)
	brush.trim(shackle, _IRON.lightened(0.15), 1.9)
	var body := _box(-8, -60, 16, 12.6)
	brush.draw(body, _BRONZE, 2.2)
	brush.shade_edge(body, _BRONZE.darkened(0.3))
	brush.fill(SideBrush.dot(Vector2(0, -54.4), 1.5, 12), SideBrush.INK)
	brush.fill(PackedVector2Array([Vector2(-0.6, -54), Vector2(0.6, -54), Vector2(1.1, -50.4), Vector2(-1.1, -50.4)]), SideBrush.INK)
	# Dust that nobody has touched.
	_paint_dust(brush, [Vector2(-8, -60.2), Vector2(-3, -61.4), Vector2(3, -61.0), Vector2(8, -60.2), Vector2(6, -57.6), Vector2(1, -58.4), Vector2(-5, -57.2)], 0.85 * dust)
	for thread: Array in [[Vector2(8, -58), Vector2(12, -53), Vector2(17, -59.6)], [Vector2(8, -52), Vector2(14, -48), Vector2(19, -59)]]:
		brush.trim(ShapeCanvas.smooth(PackedVector2Array(thread), 5), Color(_DUST, 0.6 * dust), 0.3)


static func _paint_dust(brush: SideBrush, points: Array[Vector2], strength: float) -> void:
	if strength > 0.0:
		brush.fill(SideBrush.blob(PackedVector2Array(points)), Color(_DUST, strength))


static func _box(x: float, y: float, width: float, height: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(x, y), Vector2(x + width, y), Vector2(x + width, y + height), Vector2(x, y + height)])
