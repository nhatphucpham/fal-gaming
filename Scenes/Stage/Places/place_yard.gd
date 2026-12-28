extends StagePlace
## The yard of a village's communal house: its wide roof with dragons on the
## ridge, steps, an old banyan and red brick underfoot.

const _LACQUER := Color("8f3a2a")
const _TILE := Color("8a4b38")
const _LEAF := Color("55803f")


func paint_far(b: StageBrush) -> void:
	b.sky_disc()
	b.ridge(-16, 50, 38, 0.2, false, b.light.far.lerp(b.light.sky_low, 0.4))
	b.ridge(-8, 30, 26, 1.7, false, b.light.far)


func paint_middle(b: StageBrush) -> void:
	b.mist(-18, 12, 0.3)
	var leaf := b.light.mid.lerp(b.light.lit(_LEAF), 0.3)
	for index: int in 22:
		StageWoods.paint_crown(b, Vector2(-290 + index * 28.0, b.dice.randf_range(-44, -22)), b.dice.randf_range(17, 26), 0.05 * (index % 3))
	_band(b, -24, 60, leaf.darkened(0.1))
	for x: float in [-128.0, 142.0]:
		PlaceParts.palm(b, x, -10, 96, 14.0 * signf(x), b.light.mid.lerp(b.light.lit(Palette.WOOD), 0.4), leaf)


func paint_near(b: StageBrush) -> void:
	_paint_wall(b)
	_paint_hall(b, 0.0, FOOT, 1.0)
	_paint_banyan(b, -146.0, FOOT, 1.0)
	_paint_gate_pillar(b, 128.0, FOOT)
	_paint_gate_pillar(b, 176.0, FOOT)


func paint_ground(b: StageBrush) -> void:
	var brick := b.light.lit(Color("a8674a"))
	b.floor_plane(brick)
	for index: int in 80:
		var at := pick_spot(b)
		b.oval(at, Vector2(8, 2.0) * StageBrush.get_size_at(at.y), Color(brick.darkened(0.12 * b.dice.randf()), 0.5))
	lay_slabs(b, brick.darkened(0.24), 0.16, 17.0)
	for index: int in 26:
		var at := pick_spot(b)
		b.oval(at, Vector2(1.8, 0.7) * StageBrush.get_size_at(at.y), b.light.lit(Color("a09a45")))


func paint_roadside(b: StageBrush, half: float, side: float, turn: int) -> void:
	if turn == 0:
		_paint_banyan(b, side * (half + 66.0), 0.0, 0.9)
	elif turn == 2:
		_paint_gate_pillar(b, side * (half + 12.0), 0.0)


func paint_from_above(b: StageBrush, aerial: StageAerial, at: Vector2, turn: int, row: float) -> void:
	if absf(row) < 100.0:
		if turn == 0:
			aerial.paint_box(b, at, Vector2(6, 6), 40.0, b.light.lit(Color("d8c9a4")))
	elif turn < 2:
		aerial.paint_house(b, at, _TILE)
	else:
		aerial.paint_great_tree(b, at, b.dice.randf_range(46, 70))


# Low, plastered, with a tiled top.
static func _paint_wall(b: StageBrush) -> void:
	var plaster := b.light.lit(Color("cdb98e")).darkened(0.06)
	_band(b, FOOT - 22, 30, plaster)
	_band(b, FOOT - 5, 14, plaster.darkened(0.18))
	_band(b, FOOT - 26, 5, b.light.lit(_TILE))
	_band(b, FOOT - 26, 1.4, b.light.lit(_TILE).lightened(0.14))
	for index: int in 40:
		b.quad(-StageBrush.REACH + index * 16.6, FOOT - 17, 7, 7, plaster.darkened(0.3))


static func _paint_hall(b: StageBrush, x: float, y: float, size: float) -> void:
	const HALF: float = 72.0
	var red := b.light.lit(_LACQUER)
	var tile := b.light.lit(_TILE)
	var gold := b.light.lit(Palette.GOLD)
	var stone := b.light.lit(StageProps.STONE)
	var inside := Color("7a3d20") if b.light.stars > 0.2 else b.light.near.darkened(0.42)
	for step: int in 3:
		var half := (HALF + 8.0 - step * 4.0) * size
		b.quad(x - half, y - (step + 1) * 3.0, half * 2.0, 3.2, stone.lightened(0.05 * step))
	var floor_y := y - 9.0
	b.quad(x - HALF, floor_y - 36, HALF * 2.0, 36, inside)
	if b.light.stars > 0.2:
		PlaceParts.glow(b, Vector2(x, floor_y - 16), 52, Color("ffb35c"), 0.03)
	# Carved doors between the pillars, the middle ones open on an altar.
	for bay: int in 7:
		var left := x - HALF + bay * HALF * 2.0 / 7.0
		if bay != 3:
			PlaceParts.lattice(b, Rect2(left + 4.0, floor_y - 30, 13.0, 17), 4, 5, red.darkened(0.15), inside.lightened(0.2))
			b.quad(left + 1.8, floor_y - 11, 17.4, 11, red.darkened(0.2))
	b.quad(x - 7, floor_y - 9, 14, 9, red.darkened(0.3))
	b.quad(x - 8, floor_y - 10, 16, 1.6, gold)
	b.disc(Vector2(x, floor_y - 17), 5.0, gold.darkened(0.25))
	for pillar: int in 8:
		var at := x - HALF + pillar * HALF * 2.0 / 7.0
		b.quad(at - 1.9, floor_y - 36, 3.8, 36, red)
		b.quad(at + 0.5, floor_y - 36, 1.4, 36, red.darkened(0.2))
		b.quad(at - 2.6, floor_y - 2.2, 5.2, 2.6, stone)
	b.quad(x - 17, floor_y - 40, 34, 7, red.darkened(0.35))
	b.quad(x - 15, floor_y - 38.6, 30, 4.2, gold.darkened(0.1))
	b.roof(x, floor_y - 36, (HALF + 20.0) * size, 40, tile)
	for rib: int in 27:
		var part := (rib + 0.5) / 27.0 * 2.0 - 1.0
		b.line(Vector2(x + part * 40.0, floor_y - 74), Vector2(x + part * 72.0, floor_y - 37), tile.darkened(0.13), 0.7)
	# Two dragons and the moon between them.
	b.disc(Vector2(x, floor_y - 84), 3.6, gold)
	for side: float in [-1.0, 1.0]:
		var last := Vector2(x + side * 9.0, floor_y - 82)
		for index: int in range(1, 15):
			var s := index / 14.0
			var at := Vector2(x + side * (9.0 + 27.0 * s), floor_y - 80.0 - 2.6 * sin(s * 11.0) - 2.0)
			b.line(last, at, b.light.lit(Color("5f8f7c")), lerpf(3.0, 1.0, s))
			last = at
		b.disc(Vector2(x + side * 8.6, floor_y - 83), 2.4, b.light.lit(Color("5f8f7c")))


static func _paint_banyan(b: StageBrush, x: float, y: float, size: float) -> void:
	var bark := b.light.near.lerp(b.light.lit(Color("6b5140")), 0.7)
	for root: int in 9:
		var foot := (root - 4) * 6.4 * size
		b.poly(PackedVector2Array([Vector2(x + foot * 0.4 - 3.0, y - 74 * size), Vector2(x + foot * 0.4 + 3.0, y - 74 * size), Vector2(x + foot + 2.6, y + 1), Vector2(x + foot - 2.6, y + 1)]), bark.darkened(0.08 * (root % 3)))
	for limb: float in [-1.0, 1.0]:
		b.poly(PackedVector2Array([Vector2(x + limb * 4.0, y - 46 * size), Vector2(x + limb * 48.0 * size, y - 92 * size), Vector2(x + limb * 44.0 * size, y - 97 * size), Vector2(x, y - 66 * size)]), bark)
	for index: int in 13:
		var angle := PI + PI * index / 12.0
		StageWoods.paint_crown(b, Vector2(x, y - 92 * size) + Vector2(cos(angle) * 54.0, sin(angle) * 30.0) * size, 21.0 * size, 0.06 * (index % 2))
	StageWoods.paint_crown(b, Vector2(x, y - 104 * size), 36.0 * size, -0.04)
	# Roots that hang from the boughs.
	for index: int in 12:
		var at := Vector2(x + (index - 5.5) * 8.0 * size, y - 86 * size)
		b.line(at, at + Vector2(0, b.dice.randf_range(14, 40) * size), bark, 0.7)


static func _paint_gate_pillar(b: StageBrush, x: float, y: float) -> void:
	var plaster := b.light.lit(Color("d8c9a4"))
	b.quad(x - 6, y - 58, 12, 58, plaster)
	b.quad(x + 2, y - 58, 4, 58, plaster.darkened(0.14))
	b.quad(x - 8, y - 6, 16, 6, plaster.darkened(0.1))
	b.quad(x - 2.6, y - 50, 5.2, 34, b.light.lit(_LACQUER))
	for mark: int in 4:
		b.quad(x - 1.4, y - 47 + mark * 8.0, 2.8, 4.0, b.light.lit(Palette.GOLD))
	b.quad(x - 8.5, y - 61, 17, 3.4, plaster.lightened(0.08))
	b.poly(PackedVector2Array([Vector2(x - 6, y - 61), Vector2(x - 3, y - 70), Vector2(x, y - 76), Vector2(x + 3, y - 70), Vector2(x + 6, y - 61)]), b.light.lit(_TILE))
