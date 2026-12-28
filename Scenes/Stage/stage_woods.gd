class_name StageWoods
extends RefCounted
## The old forest, painted for StagePlaces: trunks behind trunks in the haze,
## leaves that close overhead, light falling through, ferns and moss.

## Where the great trees of the near layer stand: x, half the trunk's width.
const TREES: Array[Vector2] = [
	Vector2(-266, 10), Vector2(-212, 13), Vector2(-160, 10), Vector2(-108, 14), Vector2(-60, 9.5), Vector2(55, 11.5), Vector2(104, 9), Vector2(150, 14.5), Vector2(202, 10), Vector2(254, 13),
]
const TOP: float = -330.0

const _BARK := Color("6b5140")
const _LEAF := Color("5b9146")
const _MOSS := Color("86a24c")


static func paint_far(b: StageBrush) -> void:
	b.sky_disc()
	var haze := b.light.far.lerp(b.light.sky_low, 0.5).lerp(b.light.lit(_LEAF), 0.14)
	var deep := b.light.far.lerp(b.light.lit(_LEAF), 0.26)
	b.ridge(-10, 70, 36, 0.7, false, haze)
	for index: int in 40:
		_crown(b, Vector2(-310 + index * 16.2, b.dice.randf_range(-250, -120)), b.dice.randf_range(20, 34), haze.lerp(deep, b.dice.randf_range(0.0, 0.5)))
	for index: int in 46:
		var x := -300.0 + index * 13.4 + b.dice.randf_range(-6, 6)
		_trunk(b, x, -6.0, b.dice.randf_range(0.8, 2.0), b.dice.randf_range(-8, 8), haze.lerp(deep, b.dice.randf_range(0.3, 0.7)))
	for index: int in 44:
		_crown(b, Vector2(-310 + index * 14.6, b.dice.randf_range(-20, -10)), b.dice.randf_range(8, 17), haze.lerp(deep, 0.6))
	b.mist(-24, 20, 0.3)


static func paint_middle(b: StageBrush) -> void:
	var leaf := b.light.mid.lerp(b.light.lit(_LEAF), 0.5)
	var bark := b.light.mid.lerp(b.light.lit(_BARK), 0.4)
	for index: int in 24:
		var x := -300.0 + index * 26.4 + b.dice.randf_range(-9, 9)
		# The middle stays open.
		if absf(x) < 18.0:
			x += 24.0 * signf(x + 0.01)
		var half := b.dice.randf_range(2.0, 4.2)
		_trunk(b, x, -4.0, half, b.dice.randf_range(-14, 14), bark)
		if index % 2 == 0:
			_branch(b, Vector2(x, b.dice.randf_range(-116, -70)), b.dice.randf_range(14, 24) * (1.0 if b.dice.randf() < 0.5 else -1.0), half * 0.4, bark, leaf)
	for index: int in 46:
		var x := -310.0 + index * 14.0 + b.dice.randf_range(-6, 6)
		var low := lerpf(-172.0, -128.0, clampf(absf(x) / 70.0, 0.0, 1.0))
		_crown(b, Vector2(x, low - b.dice.randf_range(0, 70)), b.dice.randf_range(20, 30), leaf.darkened(b.dice.randf_range(0.0, 0.16)))
	for index: int in 52:
		_crown(b, Vector2(-310 + index * 12.4, b.dice.randf_range(-12, -5)), b.dice.randf_range(6, 13), leaf.darkened(b.dice.randf_range(0.02, 0.2)))
	b.mist(-14, 9, 0.16)


static func paint_near(b: StageBrush) -> void:
	_light_shafts(b)
	var leaf := b.light.near.lerp(b.light.lit(_LEAF), 0.5)
	var bark := b.light.near.lerp(b.light.lit(_BARK), 0.66)
	b.quad(-StageBrush.REACH, -6, StageBrush.REACH * 2, 80, leaf.darkened(0.3))
	for index: int in 64:
		_crown(b, Vector2(-320.0 + index * 10.2, b.dice.randf_range(-13, -9)), b.dice.randf_range(5, 9), leaf.darkened(b.dice.randf_range(0.14, 0.28)))
	for tree: Vector2 in TREES:
		_great_tree(b, tree.x, tree.y, bark, leaf)
	for index: int in 44:
		var x := -320.0 + index * 15.0 + b.dice.randf_range(-6, 6)
		var low := lerpf(-214.0, -150.0, clampf((absf(x) - 14.0) / 50.0, 0.0, 1.0))
		_crown(b, Vector2(x, low - b.dice.randf_range(0, 66)), b.dice.randf_range(20, 32), leaf.darkened(b.dice.randf_range(0.02, 0.22)))
	for index: int in 84:
		var x := b.dice.randf_range(-310, 310)
		var size := b.dice.randf_range(10, 19) * lerpf(0.55, 1.0, smoothstep(20.0, 48.0, absf(x)))
		if index % 4 == 0:
			_crown(b, Vector2(x, -11), size * 0.62, leaf.darkened(b.dice.randf_range(0.0, 0.12)))
		else:
			_fern(b, Vector2(x, -8), size, leaf.lightened(b.dice.randf_range(0.0, 0.16)))


static func paint_ground(b: StageBrush) -> void:
	var earth := b.light.ground.lerp(b.light.lit(Color("5f6f38")), 0.75)
	var moss := b.light.lit(_MOSS)
	b.floor_plane(earth)
	for index: int in 34:
		var y := b.dice.randf_range(-6, 60)
		var under := earth.darkened(0.05 + 0.006 * maxf(y, 0.0))
		_patch(b, Vector2(b.dice.randf_range(-200, 200), y), b.dice.randf_range(14, 36), under.lerp(moss, 0.24) if index % 3 else under.darkened(0.14))
	if b.light.stars < 0.2:
		for index: int in 8:
			var at := Vector2(b.dice.randf_range(-170, 170), b.dice.randf_range(0, 26))
			for ring: int in 3:
				b.wash(_leafy(b, at, b.dice.randf_range(9, 16) * (1.0 - ring * 0.25), 0.13), Color(b.light.disc, 0.09))
	for index: int in 130:
		var at := Vector2(b.dice.randf_range(-190, 190), b.dice.randf_range(-7, 48))
		b.oval(at, Vector2(b.dice.randf_range(0.8, 1.9), 0.45), b.light.lit([Color("8f7a40"), Color("77592f"), Color("76893f")][index % 3]))
	# Farther back they lie closer.
	for index: int in 26:
		var y := b.dice.randf_range(StageBrush.GROUND_TOP, -7.0)
		_patch(b, Vector2(b.dice.randf_range(-260, 260), y), b.dice.randf_range(14, 36) * StageBrush.get_size_at(y), earth.lerp(moss, 0.24) if index % 3 else earth.darkened(0.14))
	for index: int in 90:
		var at := Vector2(b.dice.randf_range(-260, 260), b.dice.randf_range(StageBrush.GROUND_TOP + 1.0, -7.0))
		b.oval(at, Vector2(b.dice.randf_range(0.8, 1.9), 0.45) * StageBrush.get_size_at(at.y), b.light.lit([Color("8f7a40"), Color("77592f"), Color("76893f")][index % 3]))
	b.stones(7, b.light.ground.darkened(0.2))
	b.grass(70, earth.lerp(b.light.lit(_LEAF), 0.7))
	# Over the edge where the ground meets the wood.
	for index: int in 56:
		_fern(b, Vector2(b.dice.randf_range(-250, 250), StageBrush.GROUND_TOP + b.dice.randf_range(0.5, 3.0)), b.dice.randf_range(3.5, 8), earth.lerp(b.light.lit(_LEAF), b.dice.randf_range(0.45, 0.75)))
	for index: int in 14:
		var x := b.dice.randf_range(26, 190) * (1.0 if index % 2 else -1.0)
		_fern(b, Vector2(x, b.dice.randf_range(16, 46)), b.dice.randf_range(7, 12), earth.lerp(b.light.lit(_LEAF), 0.8))
	for spot: Vector2 in [Vector2(-39, 9), Vector2(-36.6, 10.4), Vector2(83, 21), Vector2(142, 8)]:
		b.quad(spot.x - 0.45, spot.y - 2.0, 0.9, 2.2, b.light.lit(Color("e6d9bd")))
		b.poly(_dome(spot + Vector2(0, -1.7), 1.8, 1.6), b.light.lit(Color("b5553a")))


## One side of a road through the forest, `half` as wide, at one of its
## stations (StageAvenue).
static func paint_roadside(b: StageBrush, side: float, half: float, turn: int) -> void:
	var leaf := b.light.near.lerp(b.light.lit(_LEAF), 0.5)
	var bark := b.light.near.lerp(b.light.lit(_BARK), 0.66)
	if turn == 3:
		_trunk(b, side * (half + b.dice.randf_range(70, 120)), 0.0, b.dice.randf_range(5, 8), side * 8.0, bark.darkened(0.1))
	elif turn % 2 == 0:
		_great_tree(b, side * (half + b.dice.randf_range(24, 46)), b.dice.randf_range(9, 13), bark, leaf)
	else:
		_trunk(b, side * (half + b.dice.randf_range(110, 170)), 0.0, b.dice.randf_range(7, 11), side * 8.0, bark.darkened(0.14))
	for index: int in 3:
		_crown(b, Vector2(side * (half + 14.0 + index * 34.0), b.dice.randf_range(-228, -168)), b.dice.randf_range(24, 34), leaf.darkened(b.dice.randf_range(0.02, 0.2)))
	for index: int in 7:
		_fern(b, Vector2(side * (half + b.dice.randf_range(6, 130)), 0.0), b.dice.randf_range(8, 17), leaf.lightened(b.dice.randf_range(0.0, 0.16)))


## The leaves of a tree on their own; `shade`: how much darker than usual.
static func paint_crown(b: StageBrush, center: Vector2, radius: float, shade: float) -> void:
	_crown(b, center, radius, b.light.near.lerp(b.light.lit(_LEAF), 0.5).darkened(shade))


static func _light_shafts(b: StageBrush) -> void:
	if b.light.stars > 0.2:
		return
	for shaft: Vector2 in [Vector2(-64, 13), Vector2(-14, 20), Vector2(38, 11), Vector2(118, 16), Vector2(-150, 14), Vector2(-34, 6)]:
		for ring: int in 3:
			var half := shaft.y * (1.0 - ring * 0.28)
			b.wash(PackedVector2Array([Vector2(shaft.x + 78 - half * 0.5, TOP), Vector2(shaft.x + 78 + half * 0.5, TOP), Vector2(shaft.x + half, -4), Vector2(shaft.x - half, -4)]), Color(b.light.disc, 0.055))


# From the ground out of the frame, a little bent, spreading at the foot.
static func _trunk(b: StageBrush, x: float, y: float, half: float, lean: float, color: Color) -> void:
	const STEPS: int = 9
	var left := PackedVector2Array()
	var right := PackedVector2Array()
	for step: int in STEPS + 1:
		var s := float(step) / STEPS
		var middle := Vector2(x + lean * s * s + sin(s * 5.0 + x) * half * 0.5, lerpf(y, TOP, s))
		var wide := half * (1.0 - 0.45 * s) + half * 0.8 * exp(-s * 26.0)
		left.append(middle - Vector2(wide, 0))
		right.append(middle + Vector2(wide, 0))
	right.reverse()
	b.poly(left + right, color)


static func _branch(b: StageBrush, from: Vector2, way: float, half: float, color: Color, leaf: Color) -> void:
	var tip := from + Vector2(way, -absf(way) * 0.55)
	b.poly(PackedVector2Array([from + Vector2(0, half * 1.6), from - Vector2(0, half * 1.6), tip]), color)
	_crown(b, tip, absf(way) * 0.42, leaf)


static func _great_tree(b: StageBrush, x: float, half: float, bark: Color, leaf: Color) -> void:
	for side: float in [-1.0, 1.0]:
		for root: int in 2:
			var out := half * (1.9 + root * 0.8) * b.dice.randf_range(0.85, 1.15)
			b.poly(PackedVector2Array([Vector2(x + side * half * 0.4, -20 + root * 7), Vector2(x + side * half * 1.15, -9 + root * 2), Vector2(x + side * out, 1.5 + root), Vector2(x + side * half * 0.3, 1)]), bark.darkened(0.06 + root * 0.05))
	_trunk(b, x, 0.0, half, b.dice.randf_range(-10, 10), bark)
	# The side away from the light, and furrows in the bark.
	b.wash(PackedVector2Array([Vector2(x + half * 0.35, TOP), Vector2(x + half * 0.5, TOP), Vector2(x + half * 0.92, -40), Vector2(x + half * 1.2, -2), Vector2(x + half * 0.3, -2)]), Color(bark.darkened(0.35), 0.45))
	for index: int in 30:
		var from := Vector2(x + b.dice.randf_range(-0.72, 0.6) * half, b.dice.randf_range(-190, -16))
		var way := Vector2(b.dice.randf_range(-0.8, 0.8), b.dice.randf_range(7, 26))
		var thick := b.dice.randf_range(0.25, 0.6)
		b.poly(PackedVector2Array([from, from + way * 0.5 + Vector2(thick, 0), from + way, from + way * 0.5 - Vector2(thick, 0)]), bark.darkened(b.dice.randf_range(0.14, 0.26)) if index % 4 else bark.lightened(0.09))
	# Moss climbs the lit side.
	for index: int in 26:
		var up := b.dice.randf_range(0.0, 0.62)
		b.poly(_leafy(b, Vector2(x - half * (1.0 - 0.75 * b.dice.randf() * (1.0 - up)), -9.0 - 44.0 * up * up), half * b.dice.randf_range(0.1, 0.26) * (1.2 - up)), bark.lerp(b.light.lit(_MOSS), 0.5))
	var way := b.dice.randf_range(22, 34) * (1.0 if x < 0.0 else -1.0)
	_branch(b, Vector2(x, b.dice.randf_range(-128, -92)), way, half * 0.24, bark.darkened(0.08), leaf.darkened(0.05))


# A clump of leaves: small heaps round a big one, each lighter where the sun
# is.
static func _crown(b: StageBrush, center: Vector2, radius: float, color: Color) -> void:
	const HEAPS: int = 6
	var turn := b.dice.randf() * TAU
	b.poly(_leafy(b, center, radius * 0.86), color)
	for heap: int in HEAPS:
		var way := Vector2.from_angle(turn + TAU * heap / HEAPS)
		var at := center + way * Vector2(0.8, 0.5) * radius
		var size := radius * b.dice.randf_range(0.36, 0.54)
		var light := clampf(-way.y * 0.7 - way.x * 0.4, -1.0, 1.0)
		b.poly(_leafy(b, at, size), color.lightened(0.07 * light) if light > 0.0 else color.darkened(-0.12 * light))
		b.poly(_leafy(b, at + Vector2(-0.24, -0.3) * size, size * 0.55), color.lightened(0.05 + 0.08 * maxf(light, 0.0)))


# `flat`: how high for its width.
static func _leafy(b: StageBrush, center: Vector2, radius: float, flat: float = 0.72) -> PackedVector2Array:
	const BOWS: int = 9
	const IN_BOW: int = 5
	var points := PackedVector2Array()
	var phase := b.dice.randf() * TAU
	for index: int in BOWS * IN_BOW:
		var angle := TAU * index / (BOWS * IN_BOW)
		var bow := absf(sin(angle * BOWS / 2.0 + phase))
		var own := 1.0 + 0.08 * sin(angle * 3.0 + phase * 2.0)
		points.append(center + Vector2.from_angle(angle) * Vector2(1.0, flat) * radius * own * (0.86 + 0.16 * bow))
	return points


static func _patch(b: StageBrush, center: Vector2, half: float, color: Color) -> void:
	b.poly(_leafy(b, center, half, 0.12), color)


# Fronds bowing out from one root.
static func _fern(b: StageBrush, root: Vector2, size: float, color: Color) -> void:
	const FRONDS: int = 6
	for frond: int in FRONDS:
		var side := (frond + 0.5) / FRONDS * 2.0 - 1.0 + b.dice.randf_range(-0.1, 0.1)
		var tip := root + Vector2(side * size, -size * (1.0 - 0.62 * absf(side)))
		var bend := root + Vector2(side * size * 0.42, -size * (0.86 - 0.2 * absf(side)))
		var last := root
		for step: int in range(1, 8):
			var s := step / 7.0
			var at := root.lerp(bend, s).lerp(bend.lerp(tip, s), s)
			var across := (at - last).orthogonal().normalized() * size * 0.15 * sin(PI * minf(s + 0.12, 1.0))
			var back := (at - last) * 0.5
			b.poly(PackedVector2Array([last, at + across - back, at, at - across - back]), color.darkened(0.12 * absf(side)))
			last = at


static func _dome(center: Vector2, half: float, tall: float) -> PackedVector2Array:
	var points := PackedVector2Array()
	for step: int in 9:
		var angle := PI + PI * step / 8.0
		points.append(center + Vector2(cos(angle) * half, sin(angle) * tall))
	return points
