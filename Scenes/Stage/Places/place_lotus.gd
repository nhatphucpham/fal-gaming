extends StagePlace
## A lotus pond with a pavilion on the water, willows, and a deck of boards
## to stand on.

const _PINK := Color("e88fa6")
const _PAD := Color("5f9160")
const _LACQUER := Color("9c3a2a")


func paint_far(b: StageBrush) -> void:
	b.sky_disc()
	b.ridge(-20, 58, 42, 1.4, false, b.light.far.lerp(b.light.sky_low, 0.45))
	b.ridge(-14, 34, 28, 0.3, false, b.light.far)
	b.mist(-20, 9, 0.35)


func paint_middle(b: StageBrush) -> void:
	for index: int in 24:
		StageWoods.paint_crown(b, Vector2(-300 + index * 26.0, -30), b.dice.randf_range(9, 16), -0.12)
	var water := _get_water(b)
	_band(b, -25, 200, water.lerp(b.light.sky_low, 0.3))
	_paint_pavilion(b, 20, -22)
	for index: int in 60:
		var at := Vector2(b.dice.randf_range(-250, 250), b.dice.randf_range(-22, -8))
		b.oval(at, Vector2(5.0, 0.9), b.light.mid.lerp(b.light.lit(_PAD), 0.5))
	for index: int in 26:
		var at := Vector2(b.dice.randf_range(-250, 250), b.dice.randf_range(-21, -10))
		if absf(at.x - 20.0) > 36.0:
			b.oval(at - Vector2(0, 2), Vector2(1.6, 1.8), b.light.mid.lerp(b.light.lit(_PINK), 0.7))


func paint_near(b: StageBrush) -> void:
	_band(b, -17, 120, _get_water(b))
	for index: int in 40:
		var at := Vector2(b.dice.randf_range(-240, 240), b.dice.randf_range(-16, -7))
		b.line(at, at + Vector2(b.dice.randf_range(5, 15), 0), Color(b.light.sky_low.lightened(0.3), 0.5), 0.5)
	for index: int in 46:
		var x := -240.0 + index * 10.6 + b.dice.randf_range(-4, 4)
		# Low in the middle, so that whoever stands there is seen.
		var tall := b.dice.randf_range(2, 7) + 13.0 * smoothstep(24.0, 90.0, absf(x))
		_paint_pad(b, Vector2(x, FOOT), tall, b.dice.randf_range(6, 10))
		if index % 3 == 0:
			_paint_flower(b, Vector2(x + 5.0, FOOT), tall + b.dice.randf_range(4, 9), 4.4)
	_paint_willow(b, -142, FOOT, 118)
	_paint_willow(b, 158, FOOT, 108)


func paint_ground(b: StageBrush) -> void:
	var wood := b.light.lit(Color("b98d64"))
	b.floor_plane(wood)
	b.quad(-StageBrush.REACH, StageBrush.GROUND_TOP, StageBrush.REACH * 2.0, 1.3, wood.lightened(0.16))
	lay_slabs(b, wood.darkened(0.24), 0.14, 0.0)
	for index: int in 90:
		var at := pick_spot(b)
		b.quad(at.x, at.y, b.dice.randf_range(8, 26) * StageBrush.get_size_at(at.y), 0.4, Color(wood.darkened(0.2), 0.5))


func paint_roadside(b: StageBrush, half: float, side: float, turn: int) -> void:
	for index: int in 5:
		var x := side * (half + 10.0 + index * 22.0 + b.dice.randf_range(-5, 5))
		_paint_pad(b, Vector2(x, 0), b.dice.randf_range(5, 17), 9.0)
		if (index + turn) % 3 == 0:
			_paint_flower(b, Vector2(x + 6, 0), b.dice.randf_range(14, 24), 5.0)
	if turn == 0:
		b.quad(side * half - 1.6, -20, 3.2, 21, b.light.lit(Color("7a5236")))


func paint_from_above(b: StageBrush, aerial: StageAerial, at: Vector2, turn: int, _row: float) -> void:
	for index: int in 5:
		var spot := at + Vector2(index * 13.0 - 28.0, b.dice.randf_range(-14, 14))
		b.oval(spot, Vector2(9, 9 * aerial.lying), b.light.near.lerp(b.light.lit(_PAD), 0.75).lightened(0.05 * (index % 3)))
		if (index + turn) % 3 == 0:
			b.oval(spot - Vector2(0, 5), Vector2(4, 3.4), b.light.lit(_PINK))
			b.oval(spot - Vector2(0, 5.4), Vector2(2, 1.7), b.light.lit(_PINK).lightened(0.35))


static func _get_water(b: StageBrush) -> Color:
	return b.light.sky_low.lerp(b.light.lit(Color("4d8580")), 0.55)


static func _paint_pad(b: StageBrush, foot: Vector2, tall: float, half: float) -> void:
	var color := b.light.near.lerp(b.light.lit(_PAD), 0.75).lightened(0.1 * b.dice.randf())
	b.line(foot, foot - Vector2(0, tall), color.darkened(0.2), 0.7)
	b.oval(foot - Vector2(0, tall), Vector2(half, half * 0.3), color)
	b.oval(foot - Vector2(half * 0.1, tall + half * 0.06), Vector2(half * 0.7, half * 0.16), color.lightened(0.1))


static func _paint_flower(b: StageBrush, foot: Vector2, tall: float, size: float) -> void:
	var pink := b.light.lit(_PINK)
	var at := foot - Vector2(0, tall)
	b.line(foot, at, b.light.near.lerp(b.light.lit(_PAD), 0.6), 0.7)
	for petal: int in 5:
		var angle := -PI / 2.0 + (petal - 2) * 0.52
		var tip := at + Vector2.from_angle(angle) * size * 1.5
		var side := Vector2.from_angle(angle).orthogonal() * size * 0.42
		b.poly(PackedVector2Array([at, at.lerp(tip, 0.55) + side, tip, at.lerp(tip, 0.55) - side]), pink.lightened(0.3 if petal % 2 else 0.12))


static func _paint_pavilion(b: StageBrush, x: float, y: float) -> void:
	var red := b.light.mid.lerp(b.light.lit(_LACQUER), 0.75)
	var stone := b.light.mid.lerp(b.light.lit(StageProps.STONE), 0.6)
	var tile := b.light.mid.lerp(b.light.lit(Color("7a4a3a")), 0.7)
	b.quad(x - 27, y - 5, 54, 8, stone)
	for pile: float in [-22.0, -8.0, 8.0, 22.0]:
		b.quad(x + pile - 1.6, y + 1, 3.2, 8, stone.darkened(0.2))
	if b.light.stars > 0.2:
		PlaceParts.glow(b, Vector2(x, y - 20), 30, Color("ffb35c"), 0.05)
	for post: float in [-22.0, -8.0, 8.0, 22.0]:
		b.quad(x + post - 1.2, y - 33, 2.4, 29, red)
	b.quad(x - 24, y - 12, 48, 1.4, red.darkened(0.1))
	for bar: int in 17:
		b.quad(x - 23.5 + bar * 2.9, y - 11, 0.6, 6, red.darkened(0.1))
	b.roof(x, y - 31, 35, 15, tile)
	b.quad(x - 11, y - 51, 22, 7, red.darkened(0.12))
	b.roof(x, y - 50, 21, 13, tile)
	b.disc(Vector2(x, y - 66), 1.8, b.light.lit(Palette.GOLD))


static func _paint_willow(b: StageBrush, x: float, y: float, tall: float) -> void:
	var bark := b.light.near.lerp(b.light.lit(Palette.WOOD), 0.3)
	var leaf := b.light.near.lerp(b.light.lit(Color("8aa858")), 0.6)
	var lean := -14.0 * signf(x)
	b.poly(PackedVector2Array([Vector2(x - 6, y + 1), Vector2(x + 6, y + 1), Vector2(x + lean + 3, y - tall * 0.78), Vector2(x + lean - 3, y - tall * 0.78)]), bark)
	var top := Vector2(x + lean, y - tall * 0.8)
	StageWoods.paint_crown(b, top, tall * 0.24, -0.1)
	for index: int in 34:
		var part := index / 33.0 * 2.0 - 1.0
		var from := top + Vector2(part * tall * 0.36, -tall * 0.13 * (1.0 - part * part) + b.dice.randf_range(-4, 4))
		var to := from + Vector2(part * 9.0, tall * b.dice.randf_range(0.34, 0.68))
		b.line(from, to, leaf.darkened(0.08 * (index % 3)), 1.3)
		for sprig: int in 4:
			b.oval(from.lerp(to, 0.25 + sprig * 0.22), Vector2(1.7, 3.4), leaf.lightened(0.04 * (sprig % 3)))
