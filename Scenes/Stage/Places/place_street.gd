extends StagePlace
## A street of an old town: shop beside shop under tiled eaves, name boards
## and red lanterns, lit windows at night.

const _WALLS: Array[Color] = [Color("d2a765"), Color("b9835a"), Color("c7b48a"), Color("a8a083")]
const _TILE := Color("5d4038")
const _TIMBER := Color("5f3a28")
const SHOP_HALF: float = 27.0


func paint_far(b: StageBrush) -> void:
	b.sky_disc()
	b.ridge(-14, 40, 34, 2.0, false, b.light.far.lerp(b.light.sky_low, 0.35))
	PlaceParts.pagoda(b, 4, -12, 25, 4, b.light.far.lerp(b.light.sky_low, 0.12), b.light.far.darkened(0.1))


func paint_middle(b: StageBrush) -> void:
	for index: int in 13:
		var x := -276.0 + index * 46.0 + b.dice.randf_range(-6, 6)
		var tall := b.dice.randf_range(40, 62)
		if absf(x) < 26.0:
			tall = 26.0
		var wall := b.light.mid.lerp(b.light.lit(_WALLS[index % 4]), 0.25)
		b.quad(x - 20, -tall, 40, tall, wall)
		if b.light.stars > 0.2:
			b.quad(x - 9, -tall + 9, 6, 8, Color("f2b45c"))
			b.quad(x + 4, -tall + 9, 6, 8, Color("f2b45c"))
		b.roof(x, -tall + 2, 28, 15, b.light.mid.lerp(b.light.lit(_TILE), 0.3))


func paint_near(b: StageBrush) -> void:
	# A lane is left open in the middle.
	for index: int in 5:
		for side: float in [-1.0, 1.0]:
			_paint_shop(b, side * (48.0 + index * 57.0), FOOT, index * 2 + (1 if side > 0.0 else 0))
	b.line(Vector2(-24, -71), Vector2(0, -66), b.light.lit(_TIMBER), 0.5)
	b.line(Vector2(0, -66), Vector2(24, -71), b.light.lit(_TIMBER), 0.5)
	for x: float in [-14.0, 0.0, 14.0]:
		b.lantern(x, -60.0 if x == 0.0 else -62.0)


func paint_ground(b: StageBrush) -> void:
	var stone := b.light.lit(Color("8d8375"))
	b.floor_plane(stone)
	for index: int in 60:
		var at := pick_spot(b)
		b.oval(at, Vector2(9, 2.2) * StageBrush.get_size_at(at.y), Color(stone.lightened(0.1 * b.dice.randf()), 0.45))
	lay_slabs(b, stone.darkened(0.22), 0.2, 24.0, true)
	if b.light.stars > 0.2:
		# The lanterns on the worn stones.
		for x: float in [-92.0, -36.0, 38.0, 96.0]:
			b.blot(Vector2(x, -16), Vector2(24, 7), Color(1.0, 0.6, 0.25, 0.16), true)


func paint_roadside(b: StageBrush, half: float, side: float, turn: int) -> void:
	if turn % 2 == 0:
		_paint_shop(b, side * (half + 36.0), 0.0, turn + (1 if side > 0.0 else 0))


func paint_from_above(b: StageBrush, aerial: StageAerial, at: Vector2, turn: int, _row: float) -> void:
	aerial.paint_house(b, at, Color("5d4038").lightened(0.05 * turn))


static func _paint_shop(b: StageBrush, x: float, y: float, kind: int) -> void:
	const FLOOR: float = 42.0
	var wall := b.light.lit(_WALLS[kind % _WALLS.size()])
	var timber := b.light.lit(_TIMBER)
	var tile := b.light.lit(_TILE)
	var is_lit := b.light.stars > 0.2
	var inside := Color("e9a24e") if is_lit else b.light.near.darkened(0.35)
	b.quad(x - SHOP_HALF, y - 82, SHOP_HALF * 2.0, 82, wall)
	# Below: an open front between its posts, half of it shutters.
	b.quad(x - 20, y - 34, 40, 34, inside)
	var shutters := -1.0 if kind % 2 == 0 else 1.0
	for board: int in 4:
		b.quad(x + (2.0 if shutters > 0.0 else -20.0) + board * 4.6, y - 34, 4.0, 34, timber.lightened(0.08 + 0.03 * (board % 2)))
	if is_lit:
		PlaceParts.glow(b, Vector2(x - shutters * 9.0, y - 18), 26, Color("ffb35c"), 0.03)
	var shelf := x - shutters * 10.0
	for row: int in 2:
		b.quad(shelf - 8, y - 14 - row * 9.0, 16, 1.0, timber)
		for index: int in 4:
			b.disc(Vector2(shelf - 6.0 + index * 4.0, y - 16 - row * 9.0), 1.6, b.light.lit(_WALLS[(kind + index) % 4]).darkened(0.25))
	for post: float in [-SHOP_HALF, -21.0, 19.0, SHOP_HALF - 2.0]:
		b.quad(x + post, y - 82, 2.0, 82, timber)
	b.quad(x - SHOP_HALF, y - 3, SHOP_HALF * 2.0, 3, b.light.lit(StageProps.STONE))
	# Above: windows behind bars, and eaves over both.
	for window: float in [-17.0, 4.0]:
		PlaceParts.lattice(b, Rect2(x + window, y - 72, 13, 17), 4, 4, timber, Color("f3b965") if is_lit and (kind + int(window)) % 3 != 0 else b.light.near.darkened(0.12))
	_paint_eaves(b, x, y - FLOOR + 1.0, SHOP_HALF + 4.0, 9.0, tile)
	_paint_eaves(b, x, y - 80, SHOP_HALF + 6.0, 18.0, tile)
	# A name board that hangs out, and a lantern.
	var board_x := x + shutters * 23.0
	b.quad(board_x - 4, y - 75, 8, 25, b.light.lit(Color("9c3527")))
	b.quad(board_x - 3.2, y - 74, 6.4, 23, b.light.lit(Color("3a231c")))
	for mark: int in 3:
		b.quad(board_x - 1.8, y - 71.4 + mark * 7.0, 3.6, 1.0, b.light.lit(Palette.GOLD))
		b.quad(board_x - 0.5, y - 72.4 + mark * 7.0, 1.0, 4.6, b.light.lit(Palette.GOLD))
	b.lantern(x - shutters * 23.0, y - 27)


# A slope of tiles seen from the front.
static func _paint_eaves(b: StageBrush, x: float, y: float, half: float, tall: float, color: Color) -> void:
	b.poly(PackedVector2Array([Vector2(x - half + 5, y - tall), Vector2(x + half - 5, y - tall), Vector2(x + half, y - 1.5), Vector2(x + half + 1.5, y - 3), Vector2(x + half, y), Vector2(x - half, y), Vector2(x - half - 1.5, y - 3), Vector2(x - half, y - 1.5)]), color)
	var rib := -half + 5.0
	while rib < half - 3.0:
		b.line(Vector2(x + rib * (half - 5.0) / half, y - tall), Vector2(x + rib, y), color.darkened(0.2), 0.6)
		rib += 4.0
	b.quad(x - half, y - 1.2, half * 2.0, 1.6, color.lightened(0.14))
	b.quad(x - half + 4, y - tall - 1.2, half * 2.0 - 8, 2.2, color.lightened(0.08))
