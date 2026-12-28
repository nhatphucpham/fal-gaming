extends StagePlace
## A prison under the ground: sweating stone, cells behind bars, chains and
## torches.

const _STONE := Color("6a6c74")
const _IRON := Color("35333a")


func paint_far(b: StageBrush) -> void:
	var stone := b.light.lit(_STONE).darkened(0.34)
	_fill(b, stone)
	for row: int in 18:
		var y := -2.0 - row * 13.0
		_band(b, y, 0.8, stone.darkened(0.3))
		for column: int in 26:
			var x := -StageBrush.REACH + (column + 0.5 * (row % 2)) * 26.0
			b.quad(x, y - 12.4, 0.8, 12.6, stone.darkened(0.3))
			if (column * 7 + row * 3) % 5 == 0:
				b.quad(x + 1, y - 12, 24.6, 12, Color(stone.lightened(0.08) if row % 2 else stone.darkened(0.12), 0.7))
	_paint_cell(b, 0, 28)
	for x: float in [-92.0, 92.0, -184.0, 184.0]:
		_paint_cell(b, x, 26)


func paint_middle(b: StageBrush) -> void:
	var stone := b.light.lit(_STONE).darkened(0.18)
	for x: float in [-138.0, -46.0, 46.0, 138.0, -230.0, 230.0]:
		b.quad(x - 9, -330, 18, 340, stone)
		b.quad(x + 3, -330, 6, 340, stone.darkened(0.16))
		for row: int in 11:
			b.quad(x - 9, -14.0 - row * 13.0, 18, 0.7, stone.darkened(0.28))
		b.quad(x - 12, -108, 24, 6, stone.lightened(0.05))
		PlaceParts.torch(b, x, -66)
	# Arches from pillar to pillar.
	for x: float in [-184.0, -92.0, 0.0, 92.0, 184.0]:
		var arch := PackedVector2Array([Vector2(x - 46, -330), Vector2(x - 46, -100)])
		for step: int in 13:
			var angle := PI + PI * step / 12.0
			arch.append(Vector2(x + cos(angle) * 38.0, -100.0 + sin(angle) * 22.0))
		arch.append_array(PackedVector2Array([Vector2(x + 46, -100), Vector2(x + 46, -330)]))
		b.poly(arch, stone.darkened(0.1))


func paint_near(b: StageBrush) -> void:
	for x: float in [-112.0, -70.0, 74.0, 116.0]:
		_paint_chain(b, Vector2(x, -330), 236.0 + 14.0 * sin(x), absf(x) < 100.0)
	var straw := b.light.lit(Color("a98a50"))
	for heap: float in [-108.0, 132.0]:
		b.oval(Vector2(heap, FOOT), Vector2(25, 6), straw.darkened(0.2))
		for index: int in 34:
			var at := Vector2(heap + b.dice.randf_range(-24, 24), FOOT - b.dice.randf_range(-1, 5))
			b.line(at, at + Vector2.from_angle(b.dice.randf_range(-0.7, 0.7)) * 9.0, straw.darkened(b.dice.randf() * 0.25), 0.7)
	_paint_rack(b, 78, FOOT + 1)
	b.poly(PackedVector2Array([Vector2(-76, FOOT + 1), Vector2(-79, FOOT - 11), Vector2(-61, FOOT - 11), Vector2(-64, FOOT + 1)]), b.light.lit(Color("6b4a34")))
	b.quad(-79, FOOT - 9, 18, 1.4, _IRON)
	b.fade(-330, -104, Color(0, 0, 0.03, 0.4), Color(0, 0, 0.03, 0.3))
	b.fade(-104, -60, Color(0, 0, 0.03, 0.3), Color(0, 0, 0.03, 0))


func paint_ground(b: StageBrush) -> void:
	var stone := b.light.lit(_STONE).darkened(0.08)
	b.floor_plane(stone)
	for index: int in 80:
		var at := pick_spot(b)
		b.oval(at, Vector2(b.dice.randf_range(7, 15), 2.0) * StageBrush.get_size_at(at.y), Color(stone.darkened(0.18) if index % 2 else stone.lightened(0.06), 0.5))
	lay_slabs(b, stone.darkened(0.3), 0.28, 34.0, true)
	for x: float in [-138.0, -46.0, 46.0, 138.0]:
		b.blot(Vector2(x * 0.8, -17), Vector2(25, 6), Color(1.0, 0.6, 0.25, 0.2), true)
	for spot: Vector3 in [Vector3(-74, 12, 22), Vector3(58, -13, 14)]:
		b.oval(Vector2(spot.x, spot.y), Vector2(spot.z, spot.z * 0.13), stone.darkened(0.36))


func paint_roadside(b: StageBrush, half: float, side: float, turn: int) -> void:
	var stone := b.light.lit(_STONE).darkened(0.12)
	if turn % 2 == 0:
		var x := side * (half + 22.0)
		b.quad(x - 11, -330, 22, 331, stone)
		b.quad(x + 3, -330, 8, 331, stone.darkened(0.16))
		PlaceParts.torch(b, x - side * 11.0, -62)
	else:
		_paint_bars(b, side * (half + 58.0), 1.0, 30, 96)


func paint_from_above(b: StageBrush, aerial: StageAerial, at: Vector2, turn: int, row: float) -> void:
	var stone := b.light.lit(_STONE)
	if absf(row) > 100.0:
		aerial.paint_box(b, at, Vector2(38, 9), 48.0, stone)
		for bar: int in 7:
			b.quad(at.x - 17.0 + bar * 5.4, at.y + 9.0 * aerial.lying - 38.0 * aerial.upright, 1.6, 38.0 * aerial.upright, _IRON)
	elif turn == 0:
		b.oval(at, Vector2(22, 13 * aerial.lying), b.light.lit(Color("a98a50")))


func get_end_scale() -> float:
	return 0.55


static func _paint_cell(b: StageBrush, x: float, half: float) -> void:
	b.quad(x - half - 4, -92, half * 2.0 + 8, 96, b.light.lit(_STONE).darkened(0.22))
	b.quad(x - half, -88, half * 2.0, 92, Color("14131a"))
	# High up, a hole to the sky.
	b.quad(x - 8, -80, 16, 9, PlaceParts.get_window_light(b))
	for bar: int in 3:
		b.quad(x - 4.6 + bar * 4.2, -80, 1.0, 9, Color("14131a"))
	b.wash(PackedVector2Array([Vector2(x - 8, -71), Vector2(x + 8, -71), Vector2(x + 24, 0), Vector2(x - 6, 0)]), Color(PlaceParts.get_window_light(b), 0.1))
	_paint_bars(b, x, 2.0, half, 90)


static func _paint_bars(b: StageBrush, x: float, y: float, half: float, tall: float) -> void:
	const BARS: int = 9
	for bar: int in BARS:
		var at := x - half + bar * half * 2.0 / (BARS - 1)
		b.quad(at - 1.1, y - tall, 2.2, tall, _IRON)
		b.quad(at - 1.1, y - tall, 0.7, tall, _IRON.lightened(0.22))
	for rail: float in [0.12, 0.5, 0.9]:
		b.quad(x - half - 1, y - tall * rail - 1.4, half * 2.0 + 2, 2.8, _IRON.lightened(0.05))
	b.quad(x + half * 0.25 - 3.4, y - tall * 0.5 - 4, 6.8, 8, _IRON.lightened(0.16))


static func _paint_chain(b: StageBrush, from: Vector2, long: float, has_cuff: bool) -> void:
	var iron := _IRON.lightened(0.16)
	var y := from.y + long * 0.3
	var index := 0
	while y < from.y + long:
		if index % 2 == 0:
			b.oval(Vector2(from.x, y), Vector2(1.7, 3.0), iron)
			b.oval(Vector2(from.x, y), Vector2(0.7, 1.8), _IRON.darkened(0.4))
		else:
			b.quad(from.x - 0.6, y - 2.6, 1.2, 5.2, iron.darkened(0.12))
		y += 4.2
		index += 1
	if has_cuff:
		b.disc(Vector2(from.x, y + 2), 4.6, iron)
		b.disc(Vector2(from.x, y + 2), 3.0, _IRON.darkened(0.45))


# Where the jailer keeps his irons.
static func _paint_rack(b: StageBrush, x: float, y: float) -> void:
	var wood := b.light.lit(Color("6b4a34"))
	PlaceParts.table(b, x, y, 21, 21, wood)
	for tool: int in 4:
		b.line(Vector2(x - 14.0 + tool * 6.0, y - 23), Vector2(x - 10.0 + tool * 7.0, y - 36.0 - 3.0 * (tool % 2)), _IRON.lightened(0.12), 1.4)
	b.quad(x + 11, y - 30, 2, 8, b.light.lit(Color("e6dcc0")))
	PlaceParts.flame(b, Vector2(x + 12, y - 30), 2.0)
