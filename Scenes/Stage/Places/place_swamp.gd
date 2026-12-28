extends StagePlace
## A swamp: dead trees hung with moss in green mist, black water, and mud.

const _WATER := Color("4f6350")
const _MUD := Color("6d6248")
const _MOSS := Color("75884f")


func paint_far(b: StageBrush) -> void:
	b.sky_disc()
	var haze := b.light.far.lerp(b.light.lit(Color("7f9572")), 0.45)
	b.fade(-120, -30, Color(haze, 0), Color(haze, 0.6))
	for index: int in 30:
		_paint_trunk(b, -300.0 + index * 20.4 + b.dice.randf_range(-6, 6), b.dice.randf_range(1.6, 3.4), haze.lerp(b.light.far, 0.35))
	b.ridge(-12, 22, 18, 0.7, false, haze.darkened(0.08))
	b.mist(-26, 20, 0.3)


func paint_middle(b: StageBrush) -> void:
	var water := b.light.lit(_WATER).lerp(b.light.sky_low, 0.3)
	var bark := b.light.mid.lerp(b.light.lit(Color("5a5040")), 0.4)
	for x: float in [-212.0, -140.0, -92.0, -52.0, 48.0, 104.0, 170.0, 232.0]:
		_paint_dead_tree(b, x, -17, b.dice.randf_range(64, 96), bark)
	_band(b, -19, 200, water)
	for index: int in 50:
		var at := Vector2(b.dice.randf_range(-250, 250), b.dice.randf_range(-18, -8))
		b.oval(at, Vector2(b.dice.randf_range(4, 14), 0.7), Color(b.light.sky_low, 0.4) if index % 2 else b.light.mid.lerp(b.light.lit(_MOSS), 0.6))
	b.mist(-16, 9, 0.3)


func paint_near(b: StageBrush) -> void:
	_band(b, -13.5, 100, b.light.lit(_WATER))
	for index: int in 50:
		var at := Vector2(b.dice.randf_range(-240, 240), b.dice.randf_range(-13, -8))
		b.oval(at, Vector2(b.dice.randf_range(3, 9), 0.9), b.light.lit(_MOSS).darkened(0.1 * (index % 3)))
	var bark := b.light.near.lerp(b.light.lit(Color("5a4c3a")), 0.5)
	for spot: Vector2 in [Vector2(-128, 132), Vector2(118, 118), Vector2(-206, 120), Vector2(200, 134)]:
		_paint_dead_tree(b, spot.x, FOOT + 1, spot.y, bark)
	# A trunk that has fallen into the water.
	b.poly(PackedVector2Array([Vector2(46, FOOT + 1), Vector2(50, FOOT - 9), Vector2(96, FOOT - 18), Vector2(98, FOOT - 11), Vector2(58, FOOT + 1)]), bark.lightened(0.05))
	b.oval(Vector2(97, FOOT - 14.5), Vector2(2.4, 3.6), bark.lightened(0.25))
	for x: float in [-96.0, -74.0, 24.0, 78.0, 146.0, -168.0, 172.0]:
		StageProps.reeds(b, x)
	_paint_mushrooms(b, Vector2(72, FOOT - 13))


func paint_ground(b: StageBrush) -> void:
	var mud := b.light.lit(_MUD).lerp(b.light.ground, 0.25)
	b.floor_plane(mud)
	for index: int in 70:
		var at := pick_spot(b)
		b.oval(at, Vector2(b.dice.randf_range(7, 18), 2.2) * StageBrush.get_size_at(at.y), Color(mud.darkened(0.16) if index % 2 else b.light.lit(_MOSS), 0.45))
	for spot: Vector3 in [Vector3(-70, -17, 20), Vector3(48, -14, 24), Vector3(112, -20, 17), Vector3(-20, 19, 30), Vector3(96, 15, 26), Vector3(-126, 11, 22)]:
		b.oval(Vector2(spot.x, spot.y), Vector2(spot.z, spot.z * 0.12), b.light.lit(_WATER).darkened(0.1))
		b.oval(Vector2(spot.x - spot.z * 0.2, spot.y - spot.z * 0.02), Vector2(spot.z * 0.5, spot.z * 0.03), b.light.sky_low.lerp(b.light.lit(_WATER), 0.78))
	b.grass(64, b.light.lit(_MOSS).lerp(b.light.near, 0.35))


func paint_roadside(b: StageBrush, half: float, side: float, turn: int) -> void:
	var bark := b.light.near.lerp(b.light.lit(Color("5a4c3a")), 0.5)
	if turn % 2 == 0:
		_paint_dead_tree(b, side * (half + b.dice.randf_range(34, 70)), 0.0, b.dice.randf_range(90, 134), bark)
	else:
		StageProps.reeds(b, side * (half + 18.0))
	b.oval(Vector2(side * (half + 60.0), 0), Vector2(34, 1.8), b.light.lit(_WATER))


func paint_from_above(b: StageBrush, aerial: StageAerial, at: Vector2, turn: int, _row: float) -> void:
	if turn < 2:
		b.oval(at, Vector2(35, 25 * aerial.lying), b.light.lit(_WATER))
		for pad: int in 4:
			b.oval(at + Vector2(pad * 13.0 - 20.0, 5.0 * sin(pad * 2.0)), Vector2(5, 5 * aerial.lying), b.light.lit(_MOSS))
	else:
		aerial.shade(b, at, 14)
		PlaceParts.bare_tree(b, at.x, at.y, 52, b.light.near.lerp(b.light.lit(Color("5a4c3a")), 0.4))


static func _paint_trunk(b: StageBrush, x: float, half: float, color: Color) -> void:
	var lean := b.dice.randf_range(-14, 14)
	b.poly(PackedVector2Array([Vector2(x - half * 1.5, 0), Vector2(x - half * 0.8 + lean * 0.4, -110), Vector2(x - half * 0.6 + lean, -330), Vector2(x + half * 0.6 + lean, -330), Vector2(x + half * 0.8 + lean * 0.4, -110), Vector2(x + half * 1.5, 0)]), color)


# Its roots stand over the water, and moss hangs from its boughs.
static func _paint_dead_tree(b: StageBrush, x: float, y: float, tall: float, color: Color) -> void:
	for root: float in [-2.0, -1.0, 1.0, 2.0]:
		b.poly(PackedVector2Array([Vector2(x + root * tall * 0.015, y - tall * 0.17), Vector2(x + root * tall * 0.035, y - tall * 0.13), Vector2(x + root * tall * 0.085, y + 1), Vector2(x + root * tall * 0.066, y + 1)]), color)
	PlaceParts.bare_tree(b, x, y - tall * 0.09, tall, color)
	var moss := color.lerp(b.light.lit(_MOSS), 0.5)
	for index: int in 15:
		var part := b.dice.randf_range(-1.0, 1.0)
		var at := Vector2(x + part * tall * 0.36, y - tall * (0.9 - 0.3 * absf(part)))
		var long := b.dice.randf_range(0.08, 0.24) * tall
		b.poly(PackedVector2Array([at + Vector2(-1.5, 0), at + Vector2(1.5, 0), at + Vector2(0.4, long)]), Color(moss, 0.85))


static func _paint_mushrooms(b: StageBrush, at: Vector2) -> void:
	for index: int in 4:
		var foot := at + Vector2(index * 5.0 - 8.0, 1.0 - index * 0.9)
		var size := 2.2 + (index % 2) * 1.2
		PlaceParts.glow(b, foot - Vector2(0, size), size * 4.0, Color("a5f0c0"), 0.03)
		b.quad(foot.x - 0.5, foot.y - size * 1.4, 1.0, size * 1.4, Color("d8ecd0"))
		b.oval(foot - Vector2(0, size * 1.5), Vector2(size, size * 0.6), Color("8fdcb0"))
