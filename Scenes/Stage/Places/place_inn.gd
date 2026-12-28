extends StagePlace
## A tavern: the counter with its wall of wine jars, tables with benches,
## lanterns under the beams.

const _BOARD := Color("9a6a44")
const _TIMBER := Color("5e3826")
const _JAR := Color("8a5a3c")


func paint_far(b: StageBrush) -> void:
	var board := b.light.lit(_BOARD).darkened(0.24)
	var timber := b.light.lit(_TIMBER)
	_fill(b, board)
	for index: int in 58:
		b.quad(-StageBrush.REACH + index * 11.6, -330, 0.8, 340, board.darkened(0.16))
	_band(b, -330, 208, timber.darkened(0.42))
	_band(b, -124, 6, timber)
	for index: int in 14:
		b.quad(-318.0 + index * 48.0, -330, 7, 208, timber.darkened(0.25))
	for x: float in [-172.0, -96.0, 96.0, 172.0]:
		PlaceParts.lattice(b, Rect2(x - 20, -92, 40, 50), 7, 8, timber, PlaceParts.get_window_light(b))
	_paint_shelves(b)


func paint_middle(b: StageBrush) -> void:
	var timber := b.light.lit(_TIMBER)
	for x: float in [-132.0, -60.0, 60.0, 132.0]:
		b.quad(x - 4, -330, 8, 340, timber.lightened(0.06))
		b.quad(x + 1, -330, 3, 340, timber.darkened(0.12))
	# The counter.
	b.quad(-42, -29, 84, 30, b.light.lit(_BOARD).darkened(0.08))
	for panel: int in 5:
		b.quad(-39.0 + panel * 16.0, -24, 13.4, 17, b.light.lit(_BOARD).darkened(0.22))
	b.quad(-46, -32, 92, 4, timber.lightened(0.14))
	PlaceParts.jar(b, -31, -32, 14, b.light.lit(_JAR), b.light.lit(Color("b23a2a")))
	PlaceParts.jar(b, 30, -32, 11, b.light.lit(Color("6a7a72")), b.light.lit(Color("d8c49a")))
	for bowl: int in 4:
		b.oval(Vector2(12, -33.4 - bowl * 1.3), Vector2(3.4, 1.0), b.light.lit(Color("e6dfcc")).darkened(0.08 * (bowl % 2)))
	# The sign of the house.
	b.quad(-26, -122, 52, 13, b.light.lit(Color("6d251c")))
	b.quad(-24, -120.4, 48, 9.8, b.light.lit(Color("341a14")))
	for mark: int in 4:
		var x := -18.0 + mark * 12.0
		b.quad(x - 3, -117, 6, 1.1, b.light.lit(Palette.GOLD))
		b.quad(x - 0.6, -118.6, 1.2, 6.4, b.light.lit(Palette.GOLD))
		b.quad(x - 2, -113.6, 4, 1.0, b.light.lit(Palette.GOLD))


func paint_near(b: StageBrush) -> void:
	for x: float in [-164.0, -84.0, 84.0, 164.0]:
		_paint_set(b, x, FOOT + 1.0, 1.0)
	for x: float in [-108.0, -48.0, 48.0, 108.0]:
		b.line(Vector2(x, -330), Vector2(x, -96), Palette.INK, 0.6)
		b.lantern(x, -90)


func paint_ground(b: StageBrush) -> void:
	var wood := b.light.lit(Color("8f6242"))
	b.floor_plane(wood)
	for index: int in 60:
		var at := pick_spot(b)
		b.oval(at, Vector2(16, 1.6) * StageBrush.get_size_at(at.y), Color(wood.lightened(0.08) if index % 2 else wood.darkened(0.1), 0.5))
	lay_boards(b, wood.darkened(0.28), 15.0)
	for x: float in [-84.0, 84.0]:
		b.blot(Vector2(x, -13), Vector2(30, 7), Color(1.0, 0.7, 0.35, 0.16), true)


func paint_roadside(b: StageBrush, half: float, side: float, turn: int) -> void:
	if turn == 0:
		_paint_set(b, side * (half + 42.0), 0.0, 1.1)
	elif turn == 2:
		b.quad(side * (half + 12.0) - 4, -330, 8, 331, b.light.lit(_TIMBER))
	elif turn == 1:
		b.lantern(side * (half + 6.0), -86)


func paint_from_above(b: StageBrush, aerial: StageAerial, at: Vector2, turn: int, _row: float) -> void:
	if turn % 2 == 1:
		return
	var wood := b.light.lit(_BOARD)
	for side: float in [-1.0, 1.0]:
		aerial.paint_box(b, at + Vector2(0, side * 16.0 * aerial.lying - 1.0), Vector2(17, 3.4), 9.0, wood.darkened(0.12))
		if side < 0.0:
			aerial.paint_box(b, at, Vector2(20, 10), 18.0, wood)
	b.oval(at + Vector2(-6, -18.0 * aerial.upright), Vector2(3.6, 3.0), b.light.lit(_JAR))
	b.oval(at + Vector2(6, -17.0 * aerial.upright), Vector2(3.4, 2.2), b.light.lit(Color("e6dfcc")))


func get_end_scale() -> float:
	return 0.55


static func _paint_shelves(b: StageBrush) -> void:
	var timber := b.light.lit(_TIMBER)
	b.quad(-54, -106, 108, 82, timber.darkened(0.3))
	for row: int in 3:
		var y := -84.0 + row * 23.0
		for index: int in 8:
			var x := -45.0 + index * 12.9
			var color := b.light.lit([_JAR, Color("6f4a3a"), Color("6a7a72")][(index + row * 2) % 3]).darkened(0.1)
			PlaceParts.jar(b, x, y, 13.0 + 3.0 * ((index + row) % 2), color, b.light.lit(Color("b23a2a")) if (index + row) % 3 else b.light.lit(Color("d8c49a")))
			if (index + row) % 3 == 0:
				b.quad(x - 2.4, y - 9.4, 4.8, 4.8, b.light.lit(Color("d9b46a")))
		b.quad(-54, y, 108, 2.6, timber.lightened(0.08))
	for x: float in [-56.0, -2.0, 52.0]:
		b.quad(x, -108, 4, 84, timber)


# A table with two benches, a wine jug and bowls.
static func _paint_set(b: StageBrush, x: float, y: float, size: float) -> void:
	var wood := b.light.lit(_BOARD).lightened(0.05)
	for side: float in [-1.0, 1.0]:
		PlaceParts.table(b, x + side * 27.0 * size, y, 8 * size, 12 * size, wood.darkened(0.1))
	PlaceParts.table(b, x, y, 20 * size, 23 * size, wood)
	PlaceParts.jar(b, x - 7 * size, y - 24 * size, 8.4 * size, b.light.lit(_JAR), b.light.lit(Color("b23a2a")))
	for bowl: float in [3.0, 11.0]:
		b.poly(PackedVector2Array([Vector2(x + (bowl - 3.2) * size, y - 27 * size), Vector2(x + (bowl + 3.2) * size, y - 27 * size), Vector2(x + (bowl + 1.6) * size, y - 24 * size), Vector2(x + (bowl - 1.6) * size, y - 24 * size)]), b.light.lit(Color("e6dfcc")))
