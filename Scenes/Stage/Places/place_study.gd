extends StagePlace
## A scholar's study: a round window on bamboo, shelves of books and
## scrolls, a desk with brushes.

const _WALL := Color("dccba6")
const _WOOD := Color("7a4a32")
const _BOOKS: Array[Color] = [Color("4f6d80"), Color("9a5a3c"), Color("c2a56a"), Color("61765a"), Color("7d4a52")]


func paint_far(b: StageBrush) -> void:
	var wall := b.light.lit(_WALL).darkened(0.1)
	var wood := b.light.lit(_WOOD)
	_fill(b, wall)
	_band(b, -330, 212, wood.darkened(0.4))
	_band(b, -118, 5, wood)
	_band(b, -28, 40, wood.darkened(0.12))
	_band(b, -29.4, 2, wood.lightened(0.1))
	for index: int in 24:
		b.quad(-StageBrush.REACH + index * 28.0, -26, 24, 16, wood.darkened(0.24))
	_paint_moon_window(b, Vector2(0, -72), 32)
	for x: float in [-64.0, 64.0, -176.0, 176.0]:
		_paint_scroll(b, x, -106, 0 if x < 0.0 else 1)


func paint_middle(b: StageBrush) -> void:
	for x: float in [-122.0, 122.0, -236.0, 236.0]:
		_paint_bookcase(b, x, -8)


func paint_near(b: StageBrush) -> void:
	var wood := b.light.lit(_WOOD)
	_paint_desk(b, 72, FOOT + 1)
	# A stand with a flower vase, and a screen behind it.
	_paint_screen(b, -96, FOOT + 1)
	PlaceParts.table(b, -52, FOOT + 1, 9, 25, wood)
	PlaceParts.jar(b, -52, FOOT - 25, 13, b.light.lit(Color("dfe6e4")), b.light.lit(Color("dfe6e4")))
	b.line(Vector2(-52, FOOT - 38), Vector2(-44, FOOT - 62), wood.darkened(0.2), 0.9)
	b.line(Vector2(-49, FOOT - 47), Vector2(-59, FOOT - 58), wood.darkened(0.2), 0.7)
	for bud: Vector2 in [Vector2(-44, -62), Vector2(-46, -54), Vector2(-59, -58), Vector2(-53, -51), Vector2(-41, -57)]:
		b.disc(Vector2(bud.x, FOOT + bud.y), 2.1, b.light.lit(Color("e38a94")))
		b.disc(Vector2(bud.x, FOOT + bud.y), 0.8, b.light.lit(Color("f7e3a8")))
	PlaceParts.paint_beam(b, Vector2(-22, -98), 44, -34)
	for x: float in [-186.0, 186.0]:
		b.quad(x - 5, -330, 10, 332, wood)
		b.quad(x + 1.4, -330, 3.6, 332, wood.darkened(0.16))


func paint_ground(b: StageBrush) -> void:
	var wood := b.light.lit(Color("9c6a48"))
	b.floor_plane(wood)
	lay_boards(b, wood.darkened(0.2), 18.0)
	# A rug under the cast.
	_paint_rug(b, 78.0, -19.0, 24.0, b.light.lit(Color("4f6672")), b.light.lit(Color("d2b985")))


func paint_roadside(b: StageBrush, half: float, side: float, turn: int) -> void:
	if turn % 2 == 0:
		_paint_bookcase(b, side * (half + 46.0), 0.0)


func paint_from_above(b: StageBrush, aerial: StageAerial, at: Vector2, turn: int, row: float) -> void:
	var wood := b.light.lit(_WOOD)
	if row < -100.0:
		aerial.paint_box(b, at, Vector2(30, 7), 62.0, wood)
		for shelf: int in 3:
			for book: int in 11:
				b.quad(at.x - 26.0 + book * 4.8, at.y + 7.0 * aerial.lying - (18.0 + shelf * 19.0) * aerial.upright, 4.0, 12.0 * aerial.upright, b.light.lit(_BOOKS[(book + shelf) % _BOOKS.size()]))
	elif turn == 0:
		aerial.paint_box(b, at, Vector2(25, 11), 19.0, wood.lightened(0.05))
		b.quad(at.x - 9, at.y - 23.0 * aerial.upright, 14, 9 * aerial.lying, b.light.lit(Color("efe6cf")))


func get_end_scale() -> float:
	return 0.55


static func _paint_moon_window(b: StageBrush, at: Vector2, half: float) -> void:
	var wood := b.light.lit(_WOOD)
	b.disc(at, half + 4.0, wood)
	b.disc(at, half, PlaceParts.get_window_light(b))
	var green := b.light.mid.lerp(b.light.lit(Color("6d9a5a")), 0.5)
	for stem: float in [-17.0, -8.0, 11.0, 19.0]:
		var reach := sqrt(half * half - stem * stem) - 0.6
		b.line(at + Vector2(stem, -reach), at + Vector2(stem, reach), green, 1.6)
		for leaf: int in 7:
			var from := at + Vector2(stem, -14.0 + leaf * 5.4)
			var tip := from + Vector2(7.0 if (leaf + int(stem)) % 2 else -7.0, 3.6)
			if tip.distance_to(at) < half - 1.0:
				b.poly(PackedVector2Array([from, from.lerp(tip, 0.5) + Vector2(0, -1.2), tip, from.lerp(tip, 0.5) + Vector2(0, 1.0)]), green.lightened(0.08))
	b.quad(at.x - 0.8, at.y - half, 1.6, half * 2.0, wood)
	b.quad(at.x - half, at.y - 0.8, half * 2.0, 1.6, wood)


# A hanging picture: 0 mountains, 1 writing.
static func _paint_scroll(b: StageBrush, x: float, y: float, kind: int) -> void:
	var paper := b.light.lit(Color("f0e6cc"))
	var ink := Palette.INK.lerp(paper, 0.3)
	b.quad(x - 11, y, 22, 60, b.light.lit(Color("7b8f8c")))
	b.quad(x - 8.6, y + 8, 17.2, 44, paper)
	if kind == 0:
		b.poly(PackedVector2Array([Vector2(x - 8.6, y + 44), Vector2(x - 3, y + 24), Vector2(x + 1, y + 34), Vector2(x + 5, y + 18), Vector2(x + 8.6, y + 32), Vector2(x + 8.6, y + 44)]), Color(ink, 0.5))
		b.disc(Vector2(x - 3, y + 15), 2.4, b.light.lit(Color("c2503c")))
	else:
		for column: int in 2:
			for mark: int in 5:
				var at := Vector2(x + 3.4 - column * 6.8, y + 14.0 + mark * 7.4)
				b.quad(at.x - 2, at.y - 1.8, 4, 0.9, ink)
				b.quad(at.x - 0.5, at.y - 2.8, 1.0, 5, ink)
				b.quad(at.x - 1.6, at.y + 1, 3.4, 0.8, ink)
	for rod: float in [0.0, 60.0]:
		b.quad(x - 13, y + rod - 1.4, 26, 2.8, b.light.lit(_WOOD))


static func _paint_bookcase(b: StageBrush, x: float, y: float) -> void:
	const HALF: float = 33.0
	const TALL: float = 88.0
	var wood := b.light.lit(_WOOD)
	b.quad(x - HALF, y - TALL, HALF * 2.0, TALL + 1, wood.darkened(0.42))
	for shelf: int in 4:
		var low := y - 5.0 - shelf * 21.0
		var at := x - HALF + 3.0
		while at < x + HALF - 6.0:
			var pick := b.dice.randi() % 6
			var color := b.light.lit(_BOOKS[pick % _BOOKS.size()])
			if pick == 5:
				# Scrolls in a heap.
				for roll: int in 3:
					var end := Vector2(at + 3.0 + [0.0, 5.0, 2.5][roll], low - [2.6, 2.6, 6.8][roll])
					b.disc(end, 2.5, b.light.lit(Color("e6d8b4")))
					b.disc(end, 0.9, wood)
				at += 12.0
				continue
			var wide := b.dice.randf_range(2.6, 4.6)
			var tall := b.dice.randf_range(11.0, 16.0)
			b.quad(at, low - tall, wide, tall, color)
			b.quad(at, low - tall * 0.8, wide, 1.4, color.lightened(0.35))
			at += wide + 0.5
		b.quad(x - HALF, low, HALF * 2.0, 2.4, wood)
	for side: float in [-HALF - 1.0, HALF - 2.0]:
		b.quad(x + side, y - TALL, 3, TALL + 1, wood)
	b.quad(x - HALF - 3, y - TALL - 3, HALF * 2.0 + 6, 4, wood.lightened(0.1))


static func _paint_desk(b: StageBrush, x: float, y: float) -> void:
	var wood := b.light.lit(_WOOD).lightened(0.06)
	PlaceParts.table(b, x, y, 34, 25, wood)
	b.quad(x + 10, y - 21, 20, 13, wood.darkened(0.14))
	b.quad(x + 18, y - 15.6, 4, 1.4, b.light.lit(Palette.GOLD))
	var paper := b.light.lit(Color("f0e6cc"))
	b.poly(PackedVector2Array([Vector2(x - 14, y - 26), Vector2(x + 8, y - 26), Vector2(x + 6, y - 28), Vector2(x - 12, y - 28)]), paper)
	# Brushes on their stand, an ink stone, a stack of books, a candle.
	b.quad(x - 29, y - 45, 13, 1.4, wood.darkened(0.3))
	for side: float in [-29.0, -17.2]:
		b.quad(x + side, y - 45, 1.2, 20, wood.darkened(0.3))
	for brush: int in 3:
		var at := x - 26.0 + brush * 3.6
		b.quad(at, y - 44, 0.9, 9, b.light.lit(Color("c9a062")))
		b.poly(PackedVector2Array([Vector2(at - 0.4, y - 35), Vector2(at + 1.3, y - 35), Vector2(at + 0.45, y - 30)]), Palette.INK)
	for book: int in 3:
		b.quad(x + 11.0 + book % 2, y - 28.8 - book * 3.0, 15, 2.8, b.light.lit(_BOOKS[book]))
		b.quad(x + 12.0 + book % 2, y - 28.2 - book * 3.0, 14, 1.4, paper.darkened(0.06))
	b.quad(x + 30, y - 34, 1.8, 8, b.light.lit(Color("efe2c4")))
	PlaceParts.flame(b, Vector2(x + 30.9, y - 34), 2.0)


static func _paint_screen(b: StageBrush, x: float, y: float) -> void:
	var wood := b.light.lit(_WOOD).darkened(0.12)
	var silk := b.light.lit(Color("e6dcc0"))
	for fold: int in 3:
		var left := x - 30.0 + fold * 20.0
		var tilt := 3.0 if fold % 2 == 0 else -3.0
		b.poly(PackedVector2Array([Vector2(left, y - 62 + tilt * 0.5), Vector2(left + 20, y - 62 - tilt * 0.5), Vector2(left + 20, y - tilt * 0.3), Vector2(left, y + tilt * 0.3)]), wood)
		b.poly(PackedVector2Array([Vector2(left + 2, y - 59 + tilt * 0.4), Vector2(left + 18, y - 59 - tilt * 0.4), Vector2(left + 18, y - 9), Vector2(left + 2, y - 9)]), silk.darkened(0.05 * (fold % 2)))
		# A crane among reeds, one on each fold.
		var at := Vector2(left + 10, y - 32)
		b.oval(at, Vector2(4.6, 2.6), b.light.lit(Color("fbf8ef")))
		b.line(at + Vector2(3, -1), at + Vector2(5, -9), b.light.lit(Color("fbf8ef")), 1.2)
		b.disc(at + Vector2(5, -9.6), 1.2, b.light.lit(Color("c2503c")))
		b.line(at + Vector2(0, 2), at + Vector2(0, 11), Palette.INK, 0.5)
		for reed: int in 3:
			b.line(Vector2(left + 4.0 + reed * 5.4, y - 9), Vector2(left + 3.0 + reed * 6.0, y - 24.0 - reed * 3.0), b.light.lit(Color("7d9a6a")), 0.7)


# Lying on the floor from `top` to `low`, `half` as wide at the cast's feet.
static func _paint_rug(b: StageBrush, half: float, top: float, low: float, color: Color, trim: Color) -> void:
	for inset: int in 3:
		var wide := half - inset * 4.0
		var up := top + inset * 1.2
		var down := low - inset * 2.6
		b.poly(PackedVector2Array([Vector2(StageBrush.get_x_at(-wide, up), up), Vector2(StageBrush.get_x_at(wide, up), up), Vector2(StageBrush.get_x_at(wide, down), down), Vector2(StageBrush.get_x_at(-wide, down), down)]), trim if inset == 1 else color)
