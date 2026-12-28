extends StagePlace
## An old burial ground: mounds and stones with incense before them, bare
## trees and crows, mist along the ground.

const _STONE := Color("8d8c86")
const _EARTH := Color("7a6a4e")


func paint_far(b: StageBrush) -> void:
	b.sky_disc()
	b.ridge(-14, 48, 38, 0.8, false, b.light.far.lerp(b.light.sky_low, 0.35))
	b.ridge(-8, 28, 26, 2.9, false, b.light.far.lerp(b.light.mid, 0.3))


func paint_middle(b: StageBrush) -> void:
	b.ridge(-8, 14, 40, 1.2, false, b.light.mid)
	for x: float in [-172.0, -96.0, -40.0, 58.0, 118.0, 190.0]:
		PlaceParts.bare_tree(b, x, -10, b.dice.randf_range(52, 84), b.light.mid.darkened(0.12))
	for index: int in 20:
		var x := -250.0 + index * 26.0
		_paint_stone(b, x + b.dice.randf_range(-6, 6), -12, 0.5, b.light.mid.lerp(b.light.lit(_STONE), 0.35), index % 3)
	b.mist(-14, 11, 0.45)


func paint_near(b: StageBrush) -> void:
	var stone := b.light.lit(_STONE)
	_paint_mound(b, -72, FOOT + 1, 27)
	_paint_stone(b, -72, FOOT + 1, 1.05, stone, 0)
	_paint_mound(b, 84, FOOT + 1, 25)
	_paint_stone(b, 82, FOOT + 1, 0.95, stone.darkened(0.06), 1)
	_paint_stone(b, -26, FOOT + 1, 0.7, stone.darkened(0.1), 2)
	_paint_stone(b, 34, FOOT + 1, 0.62, stone.darkened(0.04), 1)
	for x: float in [-190.0, -154.0, 138.0, 176.0]:
		_paint_mound(b, x, FOOT + 1, 22)
		_paint_stone(b, x, FOOT + 1, 0.9, stone.darkened(0.08), int(absf(x)) % 3)
	PlaceParts.bare_tree(b, -120, FOOT + 1, 124, b.light.near.darkened(0.2))
	PlaceParts.bare_tree(b, 208, FOOT + 1, 110, b.light.near.darkened(0.2))
	for crow: Vector2 in [Vector2(-79, -36), Vector2(37, -25), Vector2(90, -33)]:
		_paint_crow(b, crow)
	b.mist(-9, 6, 0.3)


func paint_ground(b: StageBrush) -> void:
	var earth := b.light.ground.lerp(b.light.lit(_EARTH), 0.6)
	b.floor_plane(earth)
	for index: int in 70:
		var at := pick_spot(b)
		b.oval(at, Vector2(b.dice.randf_range(6, 15), 1.7) * StageBrush.get_size_at(at.y), Color(earth.darkened(0.14), 0.55))
	# Fallen leaves, and paper money for the dead.
	for index: int in 60:
		var at := pick_spot(b)
		var size := StageBrush.get_size_at(at.y)
		b.oval(at, Vector2(1.9, 0.8) * size, b.light.lit([Color("9c7440"), Color("77592f"), Color("dcc98c")][index % 3]))
	b.stones(14, b.light.lit(_STONE).darkened(0.15))
	b.grass(40, earth.lerp(b.light.near, 0.55))


func paint_roadside(b: StageBrush, half: float, side: float, turn: int) -> void:
	if turn == 1:
		PlaceParts.bare_tree(b, side * (half + 64.0), 0.0, b.dice.randf_range(76, 110), b.light.near.darkened(0.2))
	else:
		var x := side * (half + 24.0 + b.dice.randf_range(0, 14))
		_paint_mound(b, x, 0.0, 21)
		_paint_stone(b, x, 0.0, 0.9, b.light.lit(_STONE), turn % 3)


func paint_from_above(b: StageBrush, aerial: StageAerial, at: Vector2, turn: int, _row: float) -> void:
	if turn == 3:
		PlaceParts.bare_tree(b, at.x, at.y, 44, b.light.near.darkened(0.15))
		return
	aerial.shade(b, at, 19)
	b.oval(at - Vector2(0, 4), Vector2(19, 15 * aerial.lying + 3), b.light.ground.lerp(b.light.lit(_EARTH), 0.6).darkened(0.1))
	b.oval(at - Vector2(2, 7), Vector2(12, 8 * aerial.lying + 2), b.light.ground.lerp(b.light.lit(Color("7f8a52")), 0.6))
	aerial.paint_box(b, at + Vector2(0, 15), Vector2(6, 2), 20.0, b.light.lit(_STONE))


static func _paint_mound(b: StageBrush, x: float, y: float, half: float) -> void:
	var earth := b.light.ground.lerp(b.light.lit(_EARTH), 0.6).darkened(0.1)
	b.poly(ShapeCanvas.smooth(PackedVector2Array([Vector2(x - half, y + 2), Vector2(x - half * 0.7, y - half * 0.42), Vector2(x, y - half * 0.66), Vector2(x + half * 0.7, y - half * 0.42), Vector2(x + half, y + 2)]), 5), earth)
	for index: int in 12:
		var part := (index + 0.5) / 12.0 * 2.0 - 1.0
		var foot := Vector2(x + part * half * 0.9, y - half * 0.62 * (1.0 - part * part) + 1.5)
		b.poly(PackedVector2Array([foot + Vector2(-0.8, 0), foot + Vector2(0.8, 0), foot + Vector2(part * 2.0, -b.dice.randf_range(3, 6))]), b.light.near.lerp(b.light.lit(Color("8a9150")), 0.5))


# A stele: 0 round, 1 with a tiled cap, 2 leaning and broken.
static func _paint_stone(b: StageBrush, x: float, y: float, size: float, color: Color, kind: int) -> void:
	var at := Vector2(x, y)
	if kind == 2:
		b.poly(PackedVector2Array([at + Vector2(-9, 0) * size, at + Vector2(-5, -24) * size, at + Vector2(0, -21) * size, at + Vector2(3, -27) * size, at + Vector2(11, -24) * size, at + Vector2(8, 0) * size]), color)
		b.line(at + Vector2(2, -20) * size, at + Vector2(-2, -8) * size, color.darkened(0.3), 0.6 * size)
		return
	b.quad(x - 13 * size, y - 4 * size, 26 * size, 5 * size, color.darkened(0.12))
	b.quad(x - 9 * size, y - 27 * size, 18 * size, 24 * size, color)
	b.quad(x + 5 * size, y - 27 * size, 4 * size, 24 * size, color.darkened(0.12))
	if kind == 0:
		b.oval(at + Vector2(0, -27) * size, Vector2(9, 6) * size, color)
	else:
		b.roof(x, y - 26 * size, 14 * size, 7 * size, color.darkened(0.24))
	for row: int in 4:
		b.quad(x - 3 * size, y - (23 - row * 4.6) * size, 5 * size, 1.1 * size, color.darkened(0.34))
	if size < 0.6:
		return
	# Incense in its bowl.
	b.poly(PackedVector2Array([at + Vector2(-3, -4) * size, at + Vector2(3, -4) * size, at + Vector2(2, 0) * size, at + Vector2(-2, 0) * size]), b.light.lit(Color("8a4a34")))
	for stick: float in [-1.4, 0.0, 1.4]:
		PlaceParts.sliver(b, at + Vector2(stick, -4) * size, at + Vector2(stick * 1.7, -11) * size, 0.5 * size, b.light.lit(Color("a8452f")))
		PlaceParts.ember(b, at + Vector2(stick * 1.7, -11) * size, 0.45 * size, Color("ff9a4a"))


static func _paint_crow(b: StageBrush, at: Vector2) -> void:
	const SIZE: float = 0.7
	var black := Palette.INK.lerp(b.light.near, 0.2)
	b.poly(ShapeCanvas.smooth(PackedVector2Array([at + Vector2(-7, 1) * SIZE, at + Vector2(-3, -3.4) * SIZE, at + Vector2(1.6, -5) * SIZE, at + Vector2(3.6, -2.4) * SIZE, at + Vector2(1, 0.8) * SIZE, at + Vector2(-3, 1.2) * SIZE, at + Vector2(-7, 1) * SIZE]), 4), black)
	b.disc(at + Vector2(3, -5.4) * SIZE, 2.0 * SIZE, black)
	b.poly(PackedVector2Array([at + Vector2(4.4, -6.2) * SIZE, at + Vector2(8, -5) * SIZE, at + Vector2(4.4, -4.4) * SIZE]), black.lightened(0.15))
	b.line(at + Vector2(0, 0.6) * SIZE, at + Vector2(0, 3) * SIZE, black, 0.5)
