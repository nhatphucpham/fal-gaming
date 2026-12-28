extends StagePlace
## A lady's chamber: a curtained bed, a mirror on its table, a screen of
## flowers and lamps under silk.

const _WALL := Color("d9a08c")
const _WOOD := Color("7d3f34")
const _SILK := Color("d8687a")


func paint_far(b: StageBrush) -> void:
	var wall := b.light.lit(_WALL).darkened(0.12)
	var wood := b.light.lit(_WOOD)
	_fill(b, wall)
	for index: int in 46:
		var at := Vector2(-StageBrush.REACH + 14.0 * index, -96.0 + 26.0 * (index % 3))
		_paint_blossom(b, at, 2.2, Color(wall.lightened(0.18), 0.8))
	_band(b, -330, 212, wood.darkened(0.42))
	_band(b, -118, 5, wood)
	_band(b, -22, 40, wood.darkened(0.1))
	for x: float in [-70.0, 176.0, -190.0]:
		PlaceParts.lattice(b, Rect2(x - 21, -96, 42, 56), 6, 8, wood, PlaceParts.get_window_light(b))


func paint_middle(b: StageBrush) -> void:
	_paint_bed(b, 56, -7)
	# Swags of silk along the beam.
	for index: int in 14:
		var x := -300.0 + index * 46.0
		b.poly(ShapeCanvas.smooth(PackedVector2Array([Vector2(x, -120), Vector2(x + 12, -108), Vector2(x + 23, -104), Vector2(x + 34, -108), Vector2(x + 46, -120)]), 4), b.light.lit(_SILK).darkened(0.1 + 0.06 * (index % 2)))


func paint_near(b: StageBrush) -> void:
	_paint_dresser(b, -84, FOOT + 1)
	_paint_flower_screen(b, 142, FOOT + 1)
	_paint_flower_screen(b, -152, FOOT + 1)
	for x: float in [-118.0, 112.0]:
		_paint_lamp(b, x, FOOT + 1)
	PlaceParts.paint_beam(b, Vector2(-80, -94), 34, 34)
	# Curtains drawn back at both ends.
	for side: float in [-1.0, 1.0]:
		var silk := b.light.lit(_SILK).darkened(0.16)
		for fold: int in 4:
			var x := side * (186.0 + fold * 9.0)
			b.poly(ShapeCanvas.smooth(PackedVector2Array([Vector2(x - 6, -330), Vector2(x - 5 - side * 6.0, -90), Vector2(x - 6, 2), Vector2(x + 6, 2), Vector2(x + 5 - side * 6.0, -90), Vector2(x + 6, -330)]), 4), silk.lightened(0.07 * (fold % 2)))


func paint_ground(b: StageBrush) -> void:
	var wood := b.light.lit(Color("8f5a48"))
	b.floor_plane(wood)
	lay_boards(b, wood.darkened(0.22), 18.0)
	var rug := b.light.lit(Color("a83f4e"))
	var gold := b.light.lit(Color("e0b970"))
	for ring: int in 4:
		b.oval(Vector2(0, 1), Vector2(92.0 - ring * 6.0, 19.0 - ring * 1.5), [rug, gold, rug, rug.lightened(0.07)][ring])
	for petal: int in 10:
		var way := Vector2.from_angle(TAU * petal / 10.0)
		b.oval(Vector2(0, 1) + way * Vector2(44, 9), Vector2(9, 2.2), gold.lerp(rug, 0.35))


func paint_roadside(b: StageBrush, half: float, side: float, turn: int) -> void:
	if turn == 0:
		_paint_flower_screen(b, side * (half + 44.0), 0.0)
	elif turn == 2:
		_paint_lamp(b, side * (half + 14.0), 0.0)


func paint_from_above(b: StageBrush, aerial: StageAerial, at: Vector2, turn: int, row: float) -> void:
	if turn == 0 and row < 0.0:
		aerial.paint_box(b, at, Vector2(31, 19), 14.0, b.light.lit(_SILK))
		b.quad(at.x - 27, at.y - 14.0 * aerial.upright - 15.0 * aerial.lying, 13, 24.0 * aerial.lying, b.light.lit(Color("f2dfc8")))
	elif turn == 2:
		aerial.paint_box(b, at, Vector2(17, 8), 20.0, b.light.lit(_WOOD))


func get_end_scale() -> float:
	return 0.55


static func _paint_blossom(b: StageBrush, at: Vector2, size: float, color: Color) -> void:
	for petal: int in 5:
		b.disc(at + Vector2.from_angle(TAU * petal / 5.0 - PI / 2.0) * size * 0.85, size * 0.5, color)


static func _paint_bed(b: StageBrush, x: float, y: float) -> void:
	var wood := b.light.lit(_WOOD)
	var silk := b.light.lit(_SILK)
	b.quad(x - 48, y - 96, 96, 97, wood.darkened(0.38))
	b.quad(x - 44, y - 82, 88, 60, silk.darkened(0.45))
	# Quilt and pillows.
	b.quad(x - 46, y - 24, 92, 10, b.light.lit(Color("f0d9c4")))
	b.poly(ShapeCanvas.smooth(PackedVector2Array([Vector2(x - 12, y - 22), Vector2(x - 4, y - 31), Vector2(x + 26, y - 32), Vector2(x + 44, y - 25), Vector2(x + 44, y - 14), Vector2(x - 14, y - 14)]), 4), silk.lightened(0.05))
	b.oval(Vector2(x - 31, y - 27), Vector2(10, 5), b.light.lit(Color("f6e8d6")))
	b.quad(x - 50, y - 15, 100, 16, wood)
	for panel: int in 5:
		b.quad(x - 46.0 + panel * 18.6, y - 12, 16, 9, wood.darkened(0.2))
		_paint_blossom(b, Vector2(x - 38.0 + panel * 18.6, y - 7.4), 1.8, b.light.lit(Palette.GOLD))
	for side: float in [-1.0, 1.0]:
		b.quad(x + side * 48.0 - 2, y - 98, 4, 99, wood)
		# Its curtains, tied back.
		b.poly(ShapeCanvas.smooth(PackedVector2Array([Vector2(x + side * 46, y - 92), Vector2(x + side * 10, y - 90), Vector2(x + side * 24, y - 66), Vector2(x + side * 41, y - 46), Vector2(x + side * 34, y - 16), Vector2(x + side * 47, y - 14)]), 4), silk.lightened(0.18))
		b.quad(x + side * 42.0 - 4, y - 48, 8, 2.6, b.light.lit(Palette.GOLD))
	b.quad(x - 53, y - 101, 106, 10, wood.lightened(0.05))
	for index: int in 7:
		_paint_blossom(b, Vector2(x - 42.0 + index * 14.0, y - 96), 2.0, b.light.lit(Palette.GOLD))


static func _paint_dresser(b: StageBrush, x: float, y: float) -> void:
	var wood := b.light.lit(_WOOD).lightened(0.05)
	PlaceParts.table(b, x, y, 23, 24, wood)
	b.quad(x - 18, y - 20, 36, 9, wood.darkened(0.14))
	for drawer: float in [-9.0, 9.0]:
		b.disc(Vector2(x + drawer, y - 15.4), 1.1, b.light.lit(Palette.GOLD))
	b.quad(x - 1.6, y - 30, 3.2, 6, wood.darkened(0.2))
	b.disc(Vector2(x, y - 44), 14.6, wood)
	b.disc(Vector2(x, y - 44), 12.4, b.light.sky_low.lerp(Color("d9e4e2"), 0.6))
	b.poly(PackedVector2Array([Vector2(x - 8, y - 42), Vector2(x + 1, y - 54), Vector2(x + 4, y - 53.4), Vector2(x - 6, y - 39)]), Color(1, 1, 1, 0.45))
	b.poly(PackedVector2Array([Vector2(x + 12, y - 25), Vector2(x + 13, y - 31), Vector2(x + 18, y - 31), Vector2(x + 19, y - 25)]), b.light.lit(Color("dfe6e4")))
	b.oval(Vector2(x - 14, y - 26.6), Vector2(4.4, 2.4), b.light.lit(Color("c2503c")))


static func _paint_flower_screen(b: StageBrush, x: float, y: float) -> void:
	var wood := b.light.lit(_WOOD)
	for fold: int in 3:
		var left := x - 28.5 + fold * 19.0
		b.quad(left, y - 66 + 2.0 * (fold % 2), 18.6, 66 - 2.0 * (fold % 2), wood)
		b.quad(left + 2, y - 62 + 2.0 * (fold % 2), 14.6, 50, b.light.lit(Color("f1dcc4")).darkened(0.05 * (fold % 2)))
		var branch := PackedVector2Array([Vector2(left + 3, y - 14), Vector2(left + 8, y - 30), Vector2(left + 6, y - 42), Vector2(left + 13, y - 56)])
		for index: int in 3:
			b.line(branch[index], branch[index + 1], b.light.lit(Color("6a4a3c")), 1.0)
		for index: int in 5:
			_paint_blossom(b, Vector2(left + 5.0 + 2.6 * (index % 4), y - 20.0 - index * 8.4), 1.7, b.light.lit(_SILK).lightened(0.05 * index))


static func _paint_lamp(b: StageBrush, x: float, y: float) -> void:
	var wood := b.light.lit(_WOOD)
	b.quad(x - 0.9, y - 52, 1.8, 52, wood)
	b.quad(x - 6, y - 2, 12, 2.4, wood)
	PlaceParts.glow(b, Vector2(x, y - 60), 34, Color("ffbe7a"), 0.035)
	b.poly(ShapeCanvas.smooth(PackedVector2Array([Vector2(x - 5, y - 51), Vector2(x - 8, y - 60), Vector2(x - 5, y - 69), Vector2(x + 5, y - 69), Vector2(x + 8, y - 60), Vector2(x + 5, y - 51)]), 4), Color("f7b877"))
	b.oval(Vector2(x, y - 59), Vector2(4, 6.4), Color("ffe3ae"))
	for cap: float in [-52.0, -70.6]:
		b.quad(x - 5.6, y + cap, 11.2, 2, wood)
