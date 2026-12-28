extends StagePlace
## A beach: karst islands on the horizon, waves, fishing boats and palms.

const _SAND := Color("e2c794")
const _SEA := Color("3f8f9e")
const _WOOD := Color("7d5237")


func paint_far(b: StageBrush) -> void:
	b.sky_disc()
	var haze := b.light.far.lerp(b.light.sky_low, 0.3)
	for island: Vector3 in [Vector3(-118, 34, 44), Vector3(-84, 20, 26), Vector3(-52, 13, 15), Vector3(58, 24, 30), Vector3(92, 40, 52), Vector3(134, 30, 34), Vector3(-170, 40, 38), Vector3(190, 38, 42)]:
		_paint_island(b, island, haze.lerp(b.light.far, 0.5 if island.y > 28.0 else 0.0))
	b.mist(-18, 7, 0.4)
	_band(b, -14, 200, _get_sea(b).lerp(b.light.sky_low, 0.45))


func paint_middle(b: StageBrush) -> void:
	_band(b, -20, 200, _get_sea(b).lerp(b.light.sky_low, 0.22))
	_paint_waves(b, 60, -19.0, -8.0, 0.35)
	_paint_sail(b, -44, -17, 11)
	_paint_sail(b, 34, -18.5, 7)


func paint_near(b: StageBrush) -> void:
	_band(b, -16, 200, _get_sea(b))
	_paint_waves(b, 50, -15.4, -8.0, 0.6)
	# The wave that runs up the sand.
	for index: int in 50:
		b.oval(Vector2(-StageBrush.REACH + index * 13.4, FOOT + b.dice.randf_range(-0.8, 0.6)), Vector2(10, 1.7), b.light.lit(Color("f3f6ee")))
	_paint_fishing_boat(b, 82, FOOT + 1.0)
	_paint_fishing_boat(b, -190, FOOT + 1.0)
	var trunk := b.light.lit(Color("8b6a48"))
	var leaf := b.light.near.lerp(b.light.lit(Color("5f9147")), 0.55)
	PlaceParts.palm(b, -106, FOOT + 1.0, 98, 30, trunk, leaf)
	PlaceParts.palm(b, -128, FOOT + 1.0, 76, -16, trunk, leaf.darkened(0.08))
	PlaceParts.palm(b, 150, FOOT + 1.0, 104, -28, trunk, leaf)
	PlaceParts.boulder(b, -84, FOOT + 1.0, 13, 9, b.light.lit(StageProps.STONE).darkened(0.1))


func paint_ground(b: StageBrush) -> void:
	var sand := b.light.lit(_SAND)
	b.floor_plane(sand)
	b.quad(-StageBrush.REACH, StageBrush.GROUND_TOP, StageBrush.REACH * 2.0, 2.6, Color(sand.darkened(0.22), 0.8))
	for index: int in 70:
		var at := pick_spot(b)
		b.oval(at, Vector2(b.dice.randf_range(8, 20), 0.9) * StageBrush.get_size_at(at.y), Color(sand.darkened(0.1), 0.6))
	for index: int in 24:
		var at := pick_spot(b)
		var size := StageBrush.get_size_at(at.y)
		b.oval(at, Vector2(1.5, 0.9) * size, b.light.lit([Color("f6e9d6"), Color("e5a58c"), Color("c9b7a4")][index % 3]))


func paint_roadside(b: StageBrush, half: float, side: float, turn: int) -> void:
	if side > 0.0:
		if turn == 0:
			_paint_fishing_boat(b, half + 78.0, 0.0)
		return
	if turn % 2 == 0:
		PlaceParts.palm(b, -(half + 22.0 + 12.0 * turn), 0.0, 96, 24, b.light.lit(Color("8b6a48")), b.light.near.lerp(b.light.lit(Color("5f9147")), 0.55))
	elif turn == 1:
		PlaceParts.boulder(b, -(half + 60.0), 0.0, 14, 11, b.light.lit(StageProps.STONE))


func paint_from_above(b: StageBrush, aerial: StageAerial, at: Vector2, turn: int, _row: float) -> void:
	if turn == 0:
		PlaceParts.palm_from_above(b, aerial, at, 74.0, b.light.lit(Color("8b6a48")), b.light.near.lerp(b.light.lit(Color("5f9147")), 0.55))


static func _get_sea(b: StageBrush) -> Color:
	return b.light.lit(_SEA).lerp(b.light.mid, 0.3)


static func _paint_island(b: StageBrush, at: Vector3, color: Color) -> void:
	var points := PackedVector2Array()
	for step: int in 13:
		var part := step / 12.0 * 2.0 - 1.0
		var high := pow(1.0 - part * part, 0.36) * (0.82 + 0.18 * sin(part * 7.0 + at.x))
		points.append(Vector2(at.x + part * at.y * 0.5, -12.0 - at.z * high))
	b.poly(points, color)


static func _paint_waves(b: StageBrush, count: int, from_y: float, to_y: float, alpha: float) -> void:
	for index: int in count:
		var at := Vector2(b.dice.randf_range(-260, 260), b.dice.randf_range(from_y, to_y))
		b.line(at, at + Vector2(b.dice.randf_range(5, 20), 0), Color(b.light.sky_low.lightened(0.35), alpha), 0.5)


static func _paint_sail(b: StageBrush, x: float, y: float, size: float) -> void:
	var color := b.light.mid.lerp(b.light.lit(Color("a8583a")), 0.45)
	PlaceParts.boat(b, x, y, size, b.light.mid.darkened(0.2))
	b.poly(ShapeCanvas.smooth(PackedVector2Array([Vector2(x + size * 0.1, y - size * 0.5), Vector2(x + size * 0.1, y - size * 2.6), Vector2(x - size * 0.9, y - size * 1.6), Vector2(x - size * 0.7, y - size * 0.5)]), 4), color)
	b.poly(ShapeCanvas.smooth(PackedVector2Array([Vector2(x + size * 0.2, y - size * 0.5), Vector2(x + size * 0.25, y - size * 2.0), Vector2(x + size * 0.8, y - size * 0.6)]), 4), color.lightened(0.08))


static func _paint_fishing_boat(b: StageBrush, x: float, y: float) -> void:
	var wood := b.light.lit(_WOOD)
	b.line(Vector2(x + 4, y - 8), Vector2(x + 9, y - 60), wood.darkened(0.2), 1.6)
	PlaceParts.sliver(b, Vector2(x + 9, y - 58), Vector2(x - 32, y - 13), 0.6, wood.darkened(0.3))
	PlaceParts.sliver(b, Vector2(x + 9, y - 58), Vector2(x + 33, y - 14), 0.6, wood.darkened(0.3))
	# A net hung out to dry.
	var net := Color(b.light.lit(Color("d8c9a4")), 0.5)
	for index: int in 9:
		var s := index / 8.0
		PlaceParts.sliver(b, Vector2(x + 8.0 - 5.0 * s, y - 52.0 + 40.0 * s), Vector2(x + 26.0 - 6.0 * absf(s - 0.4), y - 28.0 + 15.0 * s), 0.3, net)
		PlaceParts.sliver(b, Vector2(x + 7.6 + 17.0 * s, y - 50.0 + 29.0 * s), Vector2(x + 4.0 + 17.0 * s, y - 12), 0.3, net)
	b.poly(ShapeCanvas.smooth(PackedVector2Array([Vector2(x - 17, y - 11), Vector2(x - 13, y - 23), Vector2(x - 2, y - 23), Vector2(x + 1, y - 11)]), 4), b.light.lit(Color("b28d55")))
	PlaceParts.boat(b, x, y, 36, wood)
	# Painted eyes, so that it finds its way.
	for side: float in [-1.0, 1.0]:
		b.oval(Vector2(x + side * 25.0, y - 8), Vector2(2.6, 1.7), b.light.lit(Color("f3efe2")))
		b.disc(Vector2(x + side * 25.4, y - 8), 1.0, Palette.INK)
