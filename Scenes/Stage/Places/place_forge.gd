extends StagePlace
## A smithy: the furnace and its bellows, an anvil on its block, blades and
## tools on the wall.

const _BRICK := Color("8a5a48")
const _TIMBER := Color("5f4030")
const _IRON := Color("5b626c")


func paint_far(b: StageBrush) -> void:
	var brick := b.light.lit(_BRICK).darkened(0.34)
	var timber := b.light.lit(_TIMBER)
	_fill(b, brick)
	for row: int in 17:
		var y := -4.0 - row * 7.0
		_band(b, y, 0.6, brick.darkened(0.22))
		for column: int in 44:
			b.quad(-StageBrush.REACH + (column + 0.5 * (row % 2)) * 15.4, y - 6.6, 0.6, 6.8, brick.darkened(0.22))
	_band(b, -330, 212, timber.darkened(0.5))
	_band(b, -120, 6, timber)
	for x: float in [-104.0, 156.0]:
		PlaceParts.lattice(b, Rect2(x - 17, -92, 34, 30), 4, 3, timber, PlaceParts.get_window_light(b))
	_paint_wares(b, 74)


func paint_middle(b: StageBrush) -> void:
	_paint_furnace(b, -26, -7)
	var timber := b.light.lit(_TIMBER)
	for x: float in [-142.0, 38.0, 118.0, 212.0, -226.0]:
		b.quad(x - 4, -330, 8, 340, timber.lightened(0.04))
		b.quad(x + 1, -330, 3, 340, timber.darkened(0.14))


func paint_near(b: StageBrush) -> void:
	_paint_bellows(b, -92, FOOT + 1)
	_paint_anvil(b, 76, FOOT + 1)
	_paint_barrel(b, 116, FOOT + 1)
	_paint_barrel(b, -134, FOOT + 1)
	# Logs for the fire.
	for log: Vector2 in [Vector2(144, 5), Vector2(155, 5), Vector2(166, 5), Vector2(149.5, 14), Vector2(160.5, 14), Vector2(155, 23)]:
		b.disc(Vector2(log.x, FOOT + 1 - log.y), 5.4, b.light.lit(_TIMBER))
		b.disc(Vector2(log.x, FOOT + 1 - log.y), 4.2, b.light.lit(Color("c79b68")))
		b.disc(Vector2(log.x, FOOT + 1 - log.y), 2.0, b.light.lit(Color("b08352")))
	for index: int in 26:
		var at := Vector2(-26, -40) + Vector2(b.dice.randf_range(-46, 46), b.dice.randf_range(-62, 24))
		PlaceParts.ember(b, at, b.dice.randf_range(0.4, 0.9), Color("ffc45e") if index % 2 else Color("ff8a3a"))


func paint_ground(b: StageBrush) -> void:
	var earth := b.light.lit(Color("6f5647"))
	b.floor_plane(earth)
	for index: int in 90:
		var at := pick_spot(b)
		b.oval(at, Vector2(b.dice.randf_range(6, 15), 2.0) * StageBrush.get_size_at(at.y), Color(earth.darkened(0.2) if index % 2 else earth.lightened(0.06), 0.5))
	# The fire on the floor.
	b.blot(Vector2(-22, -14), Vector2(82, 14), Color(1.0, 0.5, 0.16, 0.34), true)
	for index: int in 34:
		var at := pick_spot(b)
		b.oval(at, Vector2(1.5, 0.9) * StageBrush.get_size_at(at.y), earth.darkened(0.42) if index % 4 else Color("ff8a3a"))


func paint_roadside(b: StageBrush, half: float, side: float, turn: int) -> void:
	match turn:
		0:
			_paint_barrel(b, side * (half + 16.0), 0.0)
		1:
			b.quad(side * (half + 40.0) - 4, -330, 8, 331, b.light.lit(_TIMBER))
		2:
			_paint_anvil(b, side * (half + 34.0), 0.0)


func paint_from_above(b: StageBrush, aerial: StageAerial, at: Vector2, turn: int, row: float) -> void:
	if turn == 0 and row < 0.0:
		aerial.paint_box(b, at, Vector2(23, 15), 25.0, b.light.lit(_BRICK))
		b.blot(at - Vector2(0, 25.0 * aerial.upright), Vector2(32, 24), Color(1.0, 0.5, 0.16, 0.5), true)
		b.oval(at - Vector2(0, 25.0 * aerial.upright), Vector2(14, 8), Color("ffb347"))
	elif turn == 1:
		aerial.paint_column(b, at, 22.0, b.light.lit(_TIMBER).lightened(0.12))
	elif turn == 2:
		aerial.paint_box(b, at, Vector2(12, 5), 17.0, b.light.lit(_IRON))


func get_end_scale() -> float:
	return 0.55


static func _paint_furnace(b: StageBrush, x: float, y: float) -> void:
	var brick := b.light.lit(_BRICK)
	PlaceParts.glow(b, Vector2(x, y - 26), 96, Color("ff8a3a"), 0.04)
	b.quad(x - 17, -330, 34, 262, brick.darkened(0.24))
	b.poly(PackedVector2Array([Vector2(x - 38, y - 58), Vector2(x - 17, y - 90), Vector2(x + 17, y - 90), Vector2(x + 38, y - 58)]), brick.darkened(0.12))
	b.quad(x - 41, y - 60, 82, 62, brick)
	for row: int in 8:
		b.quad(x - 41, y - 8.0 - row * 7.4, 82, 0.7, brick.darkened(0.22))
		for column: int in 6:
			b.quad(x - 41.0 + (column + 0.5 * (row % 2)) * 14.8, y - 8.0 - row * 7.4, 0.7, 7.4, brick.darkened(0.22))
	b.quad(x - 44, y - 63, 88, 5, brick.lightened(0.1))
	var mouth := PackedVector2Array([Vector2(x - 23, y - 7)])
	for step: int in 11:
		var angle := PI + PI * step / 10.0
		mouth.append(Vector2(x + cos(angle) * 23.0, y - 27.0 + sin(angle) * 20.0))
	mouth.append(Vector2(x + 23, y - 7))
	b.poly(mouth, Color("b8431c"))
	b.oval(Vector2(x, y - 15), Vector2(18, 11), Color("f47a2a"))
	for tongue: Vector2 in [Vector2(-12, 9), Vector2(-4, 14), Vector2(5, 12), Vector2(13, 8)]:
		b.poly(ShapeCanvas.smooth(PackedVector2Array([Vector2(x + tongue.x - 5, y - 9), Vector2(x + tongue.x - 3, y - 9 - tongue.y * 0.9), Vector2(x + tongue.x + 1, y - 9 - tongue.y * 1.9), Vector2(x + tongue.x + 4, y - 9 - tongue.y * 0.8), Vector2(x + tongue.x + 5, y - 9)]), 4), Color("ffc857"))
	for coal: int in 11:
		b.disc(Vector2(x - 20.0 + coal * 4.0, y - 8.0 - (coal % 2)), 2.7, Color("5a2418") if coal % 3 else Color("ff9a3e"))


static func _paint_bellows(b: StageBrush, x: float, y: float) -> void:
	var wood := b.light.lit(_TIMBER).lightened(0.14)
	b.quad(x - 24, y - 26, 44, 24, wood)
	for board: int in 4:
		b.quad(x - 24, y - 20.0 + board * 5.4, 44, 0.8, wood.darkened(0.25))
	for strap: float in [-18.0, 12.0]:
		b.quad(x + strap, y - 26, 3, 24, b.light.lit(_IRON).darkened(0.2))
	b.quad(x - 40, y - 16, 17, 2.2, wood.lightened(0.15))
	b.quad(x - 42, y - 20, 3.4, 10, wood.darkened(0.1))
	b.quad(x + 20, y - 13, 17, 5, b.light.lit(_IRON).darkened(0.25))
	b.quad(x - 22, y - 2, 6, 3, wood.darkened(0.3))
	b.quad(x + 12, y - 2, 6, 3, wood.darkened(0.3))


static func _paint_anvil(b: StageBrush, x: float, y: float) -> void:
	var iron := b.light.lit(_IRON)
	b.poly(PackedVector2Array([Vector2(x - 12, y - 14), Vector2(x + 12, y - 14), Vector2(x + 14, y + 1), Vector2(x - 14, y + 1)]), b.light.lit(_TIMBER).lightened(0.08))
	b.quad(x - 13, y - 9, 26, 2.0, iron.darkened(0.3))
	b.poly(PackedVector2Array([Vector2(x - 9, y - 14), Vector2(x - 5, y - 19), Vector2(x - 6, y - 23), Vector2(x - 22, y - 27), Vector2(x - 12, y - 30), Vector2(x + 14, y - 30), Vector2(x + 14, y - 24), Vector2(x + 6, y - 22), Vector2(x + 5, y - 19), Vector2(x + 9, y - 14)]), iron)
	b.quad(x - 12, y - 30, 26, 2, iron.lightened(0.25))
	# A blade still hot, and the hammer beside it.
	b.poly(PackedVector2Array([Vector2(x - 9, y - 32), Vector2(x + 28, y - 33), Vector2(x + 33, y - 31.8), Vector2(x + 28, y - 30.6), Vector2(x - 9, y - 30.6)]), Color("ff9a3e"))
	b.poly(PackedVector2Array([Vector2(x + 8, y - 32.2), Vector2(x + 28, y - 32.6), Vector2(x + 32, y - 31.8), Vector2(x + 8, y - 31)]), Color("ffe08a"))


static func _paint_barrel(b: StageBrush, x: float, y: float) -> void:
	var wood := b.light.lit(_TIMBER).lightened(0.12)
	b.poly(ShapeCanvas.smooth(PackedVector2Array([Vector2(x - 10, y + 1), Vector2(x - 12.6, y - 13), Vector2(x - 10, y - 27), Vector2(x + 10, y - 27), Vector2(x + 12.6, y - 13), Vector2(x + 10, y + 1)]), 4), wood)
	for hoop: float in [-5.0, -21.0]:
		b.quad(x - 12, y + hoop, 24, 2.2, b.light.lit(_IRON).darkened(0.2))
	b.oval(Vector2(x, y - 27), Vector2(10, 2.4), b.light.sky_low.lerp(b.light.lit(_IRON), 0.6))


# Swords, spears and tools on their pegs.
static func _paint_wares(b: StageBrush, x: float) -> void:
	var steel := b.light.lit(Color("aab2b8"))
	var wood := b.light.lit(_TIMBER)
	b.quad(x - 32, -98, 64, 3, wood.lightened(0.1))
	b.quad(x - 32, -52, 64, 3, wood.lightened(0.1))
	for index: int in 6:
		var at := x - 26.0 + index * 10.4
		if index % 3 == 2:
			b.quad(at - 0.8, -108, 1.6, 74, wood.lightened(0.2))
			b.poly(PackedVector2Array([Vector2(at - 2.6, -108), Vector2(at, -120), Vector2(at + 2.6, -108)]), steel)
		else:
			b.poly(PackedVector2Array([Vector2(at - 1.7, -92), Vector2(at + 1.7, -92), Vector2(at + 1.5, -48), Vector2(at, -42), Vector2(at - 1.5, -48)]), steel.darkened(0.06 * (index % 2)))
			b.quad(at - 4, -94, 8, 2, b.light.lit(Palette.GOLD).darkened(0.15))
			b.quad(at - 1.1, -104, 2.2, 10, b.light.lit(Color("7d2f26")))
