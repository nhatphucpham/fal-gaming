class_name PropYard
extends RefCounted
## Paints the large things of the prop store that a yard or a temple is
## dressed with: a plumeria tree, a hollow one, stone goats on their plinths, an altar, a
## locked back door, and wet footprints on stone.

const _BARK := Color("8d8478")
const _LEAF := Color("4c7a44")
const _PETAL := Color("fdf8ea")
const _HEART := Color("f6c544")
const _STONE := Color("98968c")
const _MOSS := Color("6d8a4a")
const _LACQUER := Color("9c2f25")
const _GOLD := Color("dcae50")
const _BRONZE := Color("8a6a3a")
const _TIMBER := Color("6f4a30")
const _WALL := Color("a59a86")
const _IRON := Color("4b4a50")
const _DUST := Color("cfc4ae")


## Old and bare below, its forked branches end in leaves and flowers.
static func paint_plumeria(brush: SideBrush, look: PropLook) -> void:
	const FORKS: Array[Array] = [
		[Vector2(-2, -92), Vector2(-40, -128), Vector2(-62, -160), 6.4, 3.0], [Vector2(-2, -92), Vector2(-18, -150), Vector2(-26, -196), 6.6, 3.0],
		[Vector2(2, -90), Vector2(30, -134), Vector2(30, -188), 7.0, 3.2], [Vector2(4, -84), Vector2(46, -112), Vector2(76, -152), 6.2, 2.8],
		[Vector2(-30, -120), Vector2(-62, -126), Vector2(-86, -138), 3.6, 2.2], [Vector2(30, -140), Vector2(52, -170), Vector2(62, -194), 3.8, 2.4],
	]
	const CROWNS: Array[Vector3] = [
		Vector3(-88, -146, 0.9), Vector3(-62, -172, 1.05), Vector3(-26, -208, 1.2), Vector3(78, -162, 1.0), Vector3(62, -204, 1.0), Vector3(30, -202, 1.1), Vector3(2, -186, 0.95), Vector3(-42, -152, 0.8), Vector3(48, -150, 0.8),
	]
	var bark := _BARK
	var leaf := look.get_color(_LEAF)
	for crown: Vector3 in CROWNS:
		_paint_leaves(brush, Vector2(crown.x, crown.y), crown.z, leaf.darkened(0.24), 9, 0.2)
	for fork: Array in FORKS:
		var from: float = fork[3]
		var to: float = fork[4]
		var half := func(t: float) -> float: return lerpf(from, to, t)
		brush.add(SideBrush.band(PackedVector2Array([fork[0], fork[1], fork[2]]), half, half).get_outline(), bark)
	var trunk := SideBrush.blob(PackedVector2Array([Vector2(-26, 2), Vector2(-14, -8), Vector2(-11, -34), Vector2(-15, -62), Vector2(-10, -92), Vector2(0, -100), Vector2(11, -92), Vector2(10, -64), Vector2(14, -34), Vector2(15, -9), Vector2(28, 2), Vector2(8, -2), Vector2(-6, -2)]))
	brush.add(trunk, bark)
	brush.flush()
	brush.shade_edge(trunk, bark.darkened(0.24), Vector2(7, -3))
	for knot: Array in [[Vector2(-3, -52), 3.6], [Vector2(5, -26), 2.8]]:
		brush.trim(SideBrush.ellipse(knot[0], Vector2(knot[1], knot[1] * 1.5), 0.2), bark.darkened(0.4), 0.9)
	for crack: Array in [[Vector2(-7, -12), Vector2(-5, -30), Vector2(-7, -44)], [Vector2(3, -62), Vector2(4, -76), Vector2(1, -88)], [Vector2(9, -10), Vector2(10, -18), Vector2(8, -22)]]:
		brush.trim(ShapeCanvas.smooth(PackedVector2Array(crack), 5), bark.darkened(0.3), 0.9)
	for index: int in CROWNS.size():
		var crown := CROWNS[index]
		var at := Vector2(crown.x, crown.y)
		_paint_leaves(brush, at + Vector2(0, 3), crown.z, leaf, 8, 0.55)
		for flower: int in 4:
			_paint_flower(brush, at + Vector2.from_angle(flower * 1.7 + index) * Vector2(9.0, 6.0) * crown.z, 5.0 * crown.z, flower + index * 0.7)
	# Some have fallen.
	for fallen: Vector2 in [Vector2(-46, 3), Vector2(-20, 7), Vector2(33, 5), Vector2(58, 1), Vector2(18, 10)]:
		_paint_flower(brush, fallen, 3.6, fallen.x, 0.5)


## Dead at the top and hollow, a red cloth round it: the tree whose roots
## kill (StageRoots, which has the drawing for both).
static func paint_hollow_tree(brush: SideBrush, look: PropLook) -> void:
	const SIZE: float = 1.85
	var pen := FxPen.new()
	pen.canvas = brush.canvas
	StageRoots.paint_tree(pen, StageRoots.Bark.new(), Vector2.ZERO, SIZE, look.seconds, 0.0)


## A goat lying on a plinth, both of one stone and mossy with age.
static func paint_goat(brush: SideBrush, look: PropLook) -> void:
	var stone := look.get_color(_STONE)
	if look.eye != null:
		PropAlong.paint_goat(brush, look.eye, stone)
		return
	paint_plinth(brush, look)
	var back := Vector2(0, -25)
	brush.add(_moved([Vector2(-16, 0.4), Vector2(-20.6, -4), Vector2(-20, -11), Vector2(-13, -15.4), Vector2(-2, -15.8), Vector2(8, -16.6), Vector2(13, -22), Vector2(18, -25), Vector2(22, -21), Vector2(21.4, -12), Vector2(20, -3), Vector2(15, 0.4)], back), stone)
	brush.add(_moved([Vector2(14.4, -24), Vector2(17, -30), Vector2(22, -30.4), Vector2(27, -26.6), Vector2(29, -23), Vector2(26.6, -20.8), Vector2(20, -20)], back), stone)
	brush.add(_moved([Vector2(8, 0), Vector2(9, -4.4), Vector2(15, -5.6), Vector2(23, -4.4), Vector2(25.4, -2), Vector2(23, 0)], back), stone.lightened(0.05))
	brush.add(_moved([Vector2(-18, 0), Vector2(-18.4, -6), Vector2(-13, -9.4), Vector2(-7, -7.6), Vector2(-4, -3.6), Vector2(2, -3), Vector2(4, -1), Vector2(2, 0)], back), stone.lightened(0.05))
	brush.add(_moved([Vector2(-19, -9.4), Vector2(-23.4, -12.4), Vector2(-22, -14.6), Vector2(-17, -13)], back), stone)
	brush.flush(2.6)
	# Horn, ear, beard and eye.
	var horn := ShapeCanvas.smooth(PackedVector2Array([Vector2(19, -30), Vector2(17.4, -35.4), Vector2(11.6, -36), Vector2(9.4, -31.6)]), 8)
	brush.line_around(Transform2D(0.0, back) * horn, 2.4, 2.0)
	brush.trim(Transform2D(0.0, back) * horn, stone.darkened(0.12), 2.4)
	brush.draw(_moved([Vector2(17.4, -28.4), Vector2(11.6, -26.4), Vector2(12.6, -23.8), Vector2(18, -25.6)], back), stone.darkened(0.06), 1.8)
	brush.draw(_moved([Vector2(25, -21.4), Vector2(24.4, -15.6), Vector2(22.6, -21)], back), stone.darkened(0.1), 1.6)
	brush.trim(PackedVector2Array([back + Vector2(21.6, -27.2), back + Vector2(23.8, -27.0)]), stone.darkened(0.55), 1.0)
	brush.trim(PackedVector2Array([back + Vector2(26, -22.8), back + Vector2(28.4, -23.2)]), stone.darkened(0.45), 0.6)
	for shade: Array in [[Vector2(-15, -3), Vector2(4, -3)], [Vector2(9, -13), Vector2(14, -8)]]:
		brush.trim(ShapeCanvas.smooth(PackedVector2Array([back + shade[0], back + (shade[0] + shade[1]) / 2.0 + Vector2(0, 1.6), back + shade[1]]), 8), stone.darkened(0.25), 1.0)
	for patch: Array in [[Vector2(-11, -15.6), Vector2(8.4, 2.2)], [Vector2(5, -16.4), Vector2(4.6, 1.6)], [Vector2(18.6, -30.6), Vector2(2.8, 1.2)], [Vector2(-15.4, -7.4), Vector2(3.0, 2.0)]]:
		_paint_moss(brush, back + patch[0], patch[1])


static func paint_plinth(brush: SideBrush, look: PropLook) -> void:
	var stone := look.get_color(_STONE)
	brush.add(_box(-24, -5, 48, 6), stone.darkened(0.08))
	brush.add(_box(-20, -20, 40, 16), stone.darkened(0.03))
	brush.add(_box(-23.4, -25, 46.8, 5.6), stone.lightened(0.06))
	brush.flush(2.6)
	brush.fill(_box(-20, -19.4, 40, 2.4), stone.darkened(0.28))
	brush.trim(PackedVector2Array([Vector2(-16, -15), Vector2(16, -15), Vector2(16, -7.6), Vector2(-16, -7.6), Vector2(-16, -15)]), stone.darkened(0.2), 0.8)
	brush.trim(ShapeCanvas.smooth(PackedVector2Array([Vector2(8, -25), Vector2(10, -20), Vector2(8.4, -14), Vector2(11, -10)]), 8), stone.darkened(0.4), 0.7)
	for patch: Array in [[Vector2(-17, -24.4), Vector2(6, 1.5)], [Vector2(12, -4.2), Vector2(9, 1.6)], [Vector2(-21, -3), Vector2(3.4, 2.2)]]:
		_paint_moss(brush, patch[0], patch[1])


## Red lacquer and gilt, with incense, candles and room for offerings.
static func paint_altar(brush: SideBrush, look: PropLook) -> void:
	const TOP: float = -54.0
	var lacquer := look.get_color(_LACQUER)
	if look.eye != null:
		PropAlong.paint_altar(brush, look.eye, lacquer, _GOLD, _paint_altar_front.bind(brush, lacquer), func(x: float) -> void: _paint_candle(brush, look, Vector2.ZERO, signf(x)), _paint_censer.bind(brush, look, Vector2.ZERO))
		return
	for x: float in [-52.0, 44.0]:
		brush.add(_box(x, TOP + 5, 8, -TOP - 5), lacquer.darkened(0.2))
	brush.add(_box(-49, -8, 98, 5), lacquer.darkened(0.25))
	brush.flush()
	_paint_altar_front(brush, lacquer)
	brush.draw(PackedVector2Array([Vector2(-62, TOP), Vector2(62, TOP), Vector2(57, TOP + 6), Vector2(-57, TOP + 6)]), lacquer.lightened(0.08))
	brush.trim(PackedVector2Array([Vector2(-59, TOP + 3), Vector2(59, TOP + 3)]), _GOLD, 1.2)
	for index: int in 15:
		var x := -52.5 + index * 7.5
		brush.fill(PackedVector2Array([Vector2(x - 3, TOP + 6), Vector2(x + 3, TOP + 6), Vector2(x, TOP + 9.6)]), _GOLD)
	for side: float in [-1.0, 1.0]:
		_paint_candle(brush, look, Vector2(side * 21.0, TOP), side)
	_paint_censer(brush, look, Vector2(0, TOP))


static func _paint_altar_front(brush: SideBrush, lacquer: Color) -> void:
	const TOP: float = -54.0
	brush.draw(_box(-46, TOP + 5, 92, 36), lacquer.darkened(0.08))
	for panel: float in [-30.0, 0.0, 30.0]:
		brush.trim(PackedVector2Array([Vector2(panel - 13, TOP + 11), Vector2(panel + 13, TOP + 11), Vector2(panel + 13, TOP + 36), Vector2(panel - 13, TOP + 36), Vector2(panel - 13, TOP + 11)]), _GOLD, 1.0)
		var middle := Vector2(panel, TOP + 23.5)
		for petal: int in 8:
			brush.fill(SideBrush.ellipse(middle + Vector2.from_angle(TAU * petal / 8.0) * 5.4, Vector2(3.2, 1.5), TAU * petal / 8.0), _GOLD.darkened(0.1 * (petal % 2)))
		brush.fill(SideBrush.dot(middle, 2.4), _GOLD.lightened(0.2))


## A back door in its wall, barred outside: dust lies on the lock. Opened, the
## bar leans on the wall and both leaves stand inwards.
static func paint_door(brush: SideBrush, look: PropLook) -> void:
	const FROM_STAGE := Vector3(0.0, 70.0, 260.0)
	var timber := look.get_color(_TIMBER)
	if look.eye != null:
		PropAlong.paint_door(brush, look.eye, _WALL, _paint_door_front.bind(brush, timber, look.opening, look.eye.get_place()))
	else:
		_paint_door_front(brush, timber, look.opening, FROM_STAGE)


# `eye`: from where it is looked at, for what is seen through the doorway.
static func _paint_door_front(brush: SideBrush, timber: Color, opening: float, eye: Vector3) -> void:
	const HALF: float = 118.0
	const HIGH: float = 142.0
	# The bar is off by then.
	const UNBARRED: float = 0.35
	var wall := _WALL
	brush.draw(_box(-HALF, -HIGH, HALF * 2.0, HIGH + 1.0), wall)
	brush.fill(_box(-HALF, -26, HALF * 2.0, 27), wall.darkened(0.22))
	var dice := RandomNumberGenerator.new()
	dice.seed = 3
	for index: int in 26:
		var side := -1.0 if index % 2 == 0 else 1.0
		var at := Vector2(side * dice.randf_range(54, 108), -dice.randf_range(4, HIGH - 12))
		var half := dice.randf_range(4, 10)
		if at.y > -26.0:
			brush.trim(PackedVector2Array([at + Vector2(-half, 0), at + Vector2(half, 0)]), wall.darkened(0.36), 0.8)
		else:
			brush.trim(PackedVector2Array([at, at + Vector2(half * 0.5, 1.4), at + Vector2(half, 0.6)]), wall.darkened(0.14), 0.6)
	# Frame, lintel and threshold.
	for x: float in [-49.0, 41.0]:
		brush.add(_box(x, -126, 8, 126), timber.darkened(0.12))
	brush.add(_box(-56, -133, 112, 9), timber)
	brush.flush()
	_paint_doorway(brush, timber, smoothstep(UNBARRED, 1.0, opening), eye)
	brush.draw(_box(-58, -6, 116, 8), _STONE.lightened(0.02))
	brush.trim(PackedVector2Array([Vector2(-56, -3.8), Vector2(56, -3.8)]), _STONE.darkened(0.2), 0.7)
	_paint_bar(brush, timber, smoothstep(0.0, UNBARRED, opening), opening <= UNBARRED)
	# The eaves over it.
	var tile := Color("4a4f57")
	brush.draw(SideBrush.blob(PackedVector2Array([Vector2(-128, -140), Vector2(-112, -147), Vector2(-96, -166), Vector2(96, -166), Vector2(112, -147), Vector2(128, -140), Vector2(100, -138), Vector2(-100, -138)])), tile)
	for index: int in 23:
		var x := -99.0 + index * 9.0
		brush.trim(PackedVector2Array([Vector2(x * 0.94, -164), Vector2(x, -141)]), tile.darkened(0.3), 0.9)
		brush.fill(SideBrush.dot(Vector2(x + 4.5, -140), 2.2, 10), tile.lightened(0.12))


## Bare feet that came from the left and stop: the last pair is the one at
## the right end.
static func paint_footprints(brush: SideBrush, look: PropLook) -> void:
	const STEPS: int = 8
	const STRIDE: float = 20.6
	var wet := look.get_color(Color("1c2636"))
	for index: int in STEPS:
		var side := -1.0 if index % 2 == 0 else 1.0
		# The two last ones stand side by side.
		var x := minf(index, STEPS - 1.4) * STRIDE - STEPS * STRIDE / 2.0 + 14.0
		var foot := Transform2D(side * 0.09, Vector2(x, side * 7.0))
		var strength := lerpf(0.5, 0.82, index / float(STEPS - 1))
		var sole := SideBrush.blob(PackedVector2Array([Vector2(-8.4, 0), Vector2(-6.4, -2.7), Vector2(-1.6, -1.9 * _arch(side)), Vector2(4.0, -3.7), Vector2(6.4, -1.6), Vector2(6.0, 2.4), Vector2(2.8, 3.7), Vector2(-1.6, 1.9 * _arch(-side)), Vector2(-6.4, 2.7)]))
		brush.fill(look.lay(foot * sole), Color(wet, strength))
		brush.fill(look.lay(foot * (Transform2D(0.0, Vector2(0.55, 0.42), 0.0, Vector2(0.6, -0.8)) * sole)), Color(0.72, 0.82, 0.95, strength * 0.34))
		for toe: int in 5:
			var at := Vector2(9.2 - absf(toe - 1.2) * 0.75, side * (toe - 1.9) * 1.75)
			brush.fill(look.lay(foot * SideBrush.dot(at, 1.35 - toe * 0.13, 10)), Color(wet, strength))
		# Drops that fell beside it.
		for drop: int in 2:
			var at := foot * Vector2(-4.0 + drop * 9.0, side * (6.0 + drop * 2.4))
			brush.fill(look.lay(SideBrush.dot(at, 1.0 - drop * 0.3, 10)), Color(wet, strength * 0.8))


static func _arch(side: float) -> float:
	return 1.0 if side > 0.0 else 0.35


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


static func _paint_candle(brush: SideBrush, look: PropLook, at: Vector2, side: float) -> void:
	brush.add(PackedVector2Array([at + Vector2(-4, 0), at + Vector2(4, 0), at + Vector2(1.4, -3.4), at + Vector2(-1.4, -3.4)]), _GOLD)
	brush.add(_box(at.x - 1.8, at.y - 13, 3.6, 10), Color("c93a2b"))
	brush.flush(2.0)
	var light := SideLight.State.new()
	light.age = look.seconds * 60.0 + side * 17.0
	SideLight.paint_fire(brush.canvas, at + Vector2(0, -13.6), light, 0.26)


static func _paint_censer(brush: SideBrush, look: PropLook, at: Vector2) -> void:
	for stick: float in [-2.2, 0.0, 2.2]:
		var tip := at + Vector2(stick * 1.5, -22 + absf(stick) * 0.6)
		brush.trim(PackedVector2Array([at + Vector2(stick * 0.6, -8), tip]), Color("a5452f"), 0.8)
		brush.fill(SideBrush.dot(tip, 0.8, 10), Color("ff8a3c"))
		var smoke := PackedVector2Array()
		for step: int in 7:
			var up := step / 6.0
			smoke.append(tip + Vector2(sin(look.seconds * 1.1 + up * 5.0 + stick) * 4.4 * up, -up * 26.0))
		brush.trim(ShapeCanvas.smooth(smoke, 4), Color(0.95, 0.94, 0.9, 0.26), 1.0)
	var bowl := SideBrush.blob(PackedVector2Array([at + Vector2(-8.4, -9), at + Vector2(-8, -4), at + Vector2(-4, -1), at + Vector2(4, -1), at + Vector2(8, -4), at + Vector2(8.4, -9)]))
	brush.draw(bowl, _BRONZE, 2.2)
	brush.shade_edge(bowl, _BRONZE.darkened(0.3))
	brush.draw(SideBrush.limb(at + Vector2(-8.6, -9.4), at + Vector2(8.6, -9.4), 1.1, 1.1), _BRONZE.lightened(0.15), 1.6)


# Long leaves that spread from the end of a branch; `low`: how many of them
# hang.
static func _paint_leaves(brush: SideBrush, at: Vector2, size: float, color: Color, count: int, low: float) -> void:
	for index: int in count:
		var part := index / float(count - 1)
		var angle := lerpf(-PI - low, low, part)
		var way := Vector2.from_angle(angle)
		var long := (25.0 + 5.0 * sin(index * 2.3)) * size
		var tip := at + way * long + Vector2(0, 4.0 * size)
		var aside := way.orthogonal() * 4.6 * size
		var middle := at.lerp(tip, 0.55)
		var shape := ShapeCanvas.smooth(PackedVector2Array([at, middle + aside, tip]), 8) + ShapeCanvas.smooth(PackedVector2Array([tip, middle - aside, at]), 8)
		brush.draw(shape, color.lightened(0.07 * (index % 3)), 2.0)
		brush.trim(PackedVector2Array([at, tip]), color.lightened(0.3), 0.6)


static func _paint_flower(brush: SideBrush, at: Vector2, size: float, turn: float, flat: float = 1.0) -> void:
	for petal: int in 5:
		var way := Vector2.from_angle(turn + TAU * petal / 5.0) * Vector2(1.0, flat)
		brush.add(SideBrush.ellipse(at + way * size * 0.55, Vector2(size * 0.55, size * 0.36 * lerpf(0.7, 1.0, flat)), way.angle()), _PETAL)
	brush.flush(1.3)
	brush.fill(SideBrush.ellipse(at, Vector2(size * 0.34, size * 0.34 * flat)), _HEART)


static func _paint_moss(brush: SideBrush, at: Vector2, half: Vector2) -> void:
	var points := PackedVector2Array()
	for index: int in 9:
		points.append(at + Vector2.from_angle(TAU * index / 9.0) * half * (0.8 + 0.3 * sin(index * 2.6 + at.x)))
	brush.fill(SideBrush.blob(points), Color(_MOSS, 0.86))
	brush.fill(SideBrush.ellipse(at + Vector2(-half.x * 0.25, -half.y * 0.3), half * Vector2(0.4, 0.35)), Color(_MOSS.lightened(0.18), 0.8))


static func _moved(points: Array, by: Vector2) -> PackedVector2Array:
	return SideBrush.shifted(SideBrush.blob(PackedVector2Array(points)), by)


static func _box(x: float, y: float, width: float, height: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(x, y), Vector2(x + width, y), Vector2(x + width, y + height), Vector2(x, y + height)])
