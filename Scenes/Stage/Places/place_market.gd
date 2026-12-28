extends StagePlace
## A country market: stalls under cloth, baskets of fruit and fish, strings
## of pennants over it.

const _AWNINGS: Array[Color] = [Color("b8503c"), Color("4f7f86"), Color("c29a45"), Color("6f8a52")]
const _GOODS: Array[Color] = [Color("d9822f"), Color("a63c34"), Color("7c9a3f"), Color("d8b84c"), Color("8a5a86")]
const _WOOD := Color("8a6240")


func paint_far(b: StageBrush) -> void:
	b.sky_disc()
	b.ridge(-16, 48, 36, 1.2, false, b.light.far.lerp(b.light.sky_low, 0.4))
	b.ridge(-8, 30, 24, 3.0, false, b.light.far)


func paint_middle(b: StageBrush) -> void:
	b.mist(-16, 10, 0.3)
	# Roofs of the village behind it.
	for index: int in 11:
		var x := -270.0 + index * 54.0 + b.dice.randf_range(-8, 8)
		var tall := b.dice.randf_range(26, 38)
		var wall := b.light.mid.lerp(b.light.lit(Color("c9ae84")), 0.42)
		b.quad(x - 19, -tall, 38, tall, wall)
		b.quad(x - 5, -tall * 0.7, 10, tall, wall.darkened(0.3))
		b.roof(x, -tall + 2, 28, 17, b.light.mid.lerp(b.light.lit(Color("7d5a3c")), 0.4))


func paint_near(b: StageBrush) -> void:
	for index: int in 6:
		_paint_stall(b, [-196.0, -130.0, -68.0, 66.0, 128.0, 194.0][index], FOOT, index)
	for span: int in 6:
		_hang_pennants(b, Vector2(-210.0 + span * 70.0, -82.0), 70.0, span)
	for x: float in [-28.0, 26.0]:
		_paint_basket(b, x, FOOT, 7.0, _GOODS[2 if x < 0.0 else 0])
	_paint_basket(b, -14.0, FOOT, 5.6, _GOODS[3])


func paint_ground(b: StageBrush) -> void:
	var dirt := b.light.ground.lerp(b.light.lit(Color("a88258")), 0.65)
	b.floor_plane(dirt)
	for index: int in 130:
		var at := pick_spot(b)
		var size := StageBrush.get_size_at(at.y)
		if index % 3 == 0:
			b.oval(at, Vector2(b.dice.randf_range(3, 9), 0.8) * size, Color(dirt.darkened(0.1), 0.7))
		else:
			PlaceParts.sliver(b, at, at + Vector2.from_angle(b.dice.randf_range(-0.4, 0.4)) * 6.0 * size, 0.5 * size, dirt.lerp(b.light.lit(Color("d8b870")), 0.6))
	b.stones(12, dirt.darkened(0.14))


func paint_roadside(b: StageBrush, half: float, side: float, turn: int) -> void:
	if turn % 2 == 0:
		_paint_stall(b, side * (half + 32.0), 0.0, turn + (1 if side > 0.0 else 0))
	else:
		_paint_basket(b, side * (half + 8.0), 0.0, 8.0, _GOODS[turn])


func paint_from_above(b: StageBrush, aerial: StageAerial, at: Vector2, turn: int, row: float) -> void:
	if turn == 3 or absf(row) > 260.0:
		aerial.paint_house(b, at, Color("7d5a3c"))
		return
	var cloth := b.light.lit(_AWNINGS[posmod(turn + roundi(row), _AWNINGS.size())])
	aerial.paint_box(b, at, Vector2(23, 12), 34.0, cloth)
	aerial.paint_stripes(b, at, Vector2(23, 12), 34.0, b.light.lit(Color("e8d9b8")))


static func _paint_stall(b: StageBrush, x: float, y: float, kind: int) -> void:
	const HALF: float = 25.0
	var wood := b.light.lit(_WOOD)
	var cloth := b.light.lit(_AWNINGS[kind % _AWNINGS.size()])
	b.quad(x - HALF, y - 48, HALF * 2.0, 48, b.light.near.darkened(0.22))
	for side: float in [-1.0, 1.0]:
		b.quad(x + side * (HALF - 1.0) - 1.1, y - 52, 2.2, 52, wood)
	# A shelf at the back and what hangs over it.
	b.quad(x - HALF + 2, y - 31, HALF * 2.0 - 4, 1.4, wood.darkened(0.2))
	for index: int in 6:
		var at := x - 18.0 + index * 7.2
		if kind % 2 == 0:
			PlaceParts.jar(b, at, y - 31, 6.0, b.light.lit(Color("7a4a34")), cloth.lightened(0.2))
		else:
			b.line(Vector2(at, y - 47), Vector2(at, y - 42), wood, 0.4)
			b.oval(Vector2(at, y - 38.5), Vector2(1.5, 4.0), b.light.lit(_GOODS[(kind + index) % 2]))
	# The counter with heaped baskets.
	b.quad(x - HALF - 1, y - 19, HALF * 2.0 + 2, 19, wood.darkened(0.12))
	for board: int in 5:
		b.quad(x - HALF - 1 + (board + 1) * 8.6, y - 19, 0.7, 19, wood.darkened(0.28))
	b.quad(x - HALF - 2.5, y - 20.5, HALF * 2.0 + 5, 2.4, wood.lightened(0.08))
	for index: int in 3:
		_paint_basket(b, x - 15.0 + index * 15.0, y - 20, 6.4, _GOODS[(kind + index * 2) % _GOODS.size()])
	# Striped cloth with a scalloped edge.
	const STRIPES: int = 8
	for stripe: int in STRIPES:
		var color := cloth if stripe % 2 == 0 else b.light.lit(Color("e8d9b8"))
		var from := stripe / float(STRIPES) * 2.0 - 1.0
		var to := (stripe + 1) / float(STRIPES) * 2.0 - 1.0
		b.poly(PackedVector2Array([Vector2(x + from * (HALF - 3), y - 62), Vector2(x + to * (HALF - 3), y - 62), Vector2(x + to * (HALF + 6), y - 48), Vector2(x + from * (HALF + 6), y - 48)]), color)
		b.oval(Vector2(x + (from + to) * 0.5 * (HALF + 6), y - 48), Vector2((HALF + 6) / STRIPES, 3.2), color.darkened(0.08))


static func _paint_basket(b: StageBrush, x: float, y: float, size: float, goods: Color) -> void:
	var straw := b.light.lit(Color("b98f55"))
	for index: int in 7:
		var up := 0.62 if index % 2 == 0 else 0.86
		b.disc(Vector2(x + (index / 6.0 * 2.0 - 1.0) * size * 0.68, y - size * up), size * 0.27, b.light.lit(goods).lightened(0.05 * (index % 3)))
	b.poly(PackedVector2Array([Vector2(x - size, y - size * 0.66), Vector2(x + size, y - size * 0.66), Vector2(x + size * 0.72, y), Vector2(x - size * 0.72, y)]), straw)
	for row: int in 2:
		b.line(Vector2(x - size * 0.9, y - size * (0.22 + row * 0.22)), Vector2(x + size * 0.9, y - size * (0.22 + row * 0.22)), straw.darkened(0.2), 0.5)
	b.quad(x - size * 1.06, y - size * 0.74, size * 2.12, size * 0.16, straw.lightened(0.1))


static func _hang_pennants(b: StageBrush, from: Vector2, wide: float, kind: int) -> void:
	const COUNT: int = 9
	var last := from
	for index: int in range(1, COUNT + 1):
		var s := float(index) / COUNT
		var at := from + Vector2(wide * s, 9.0 * sin(PI * s))
		b.line(last, at, b.light.lit(Palette.WOOD).darkened(0.3), 0.1)
		if index < COUNT:
			b.poly(PackedVector2Array([at + Vector2(-2.3, 0), at + Vector2(2.3, 0), at + Vector2(0, 6)]), b.light.lit(_AWNINGS[(kind + index) % _AWNINGS.size()]))
		last = at
