extends StagePlace
## A desert: dunes with sharp crests, rocks worn by the wind, a sunken tower
## and old bones.

const _SAND := Color("dfb271")
const _ROCK := Color("b0714a")


func paint_far(b: StageBrush) -> void:
	b.sky_disc()
	var haze := b.light.lit(_SAND).lerp(b.light.sky_low, 0.55)
	for mesa: Vector3 in [Vector3(-124, 60, 54), Vector3(-66, 24, 36), Vector3(104, 72, 46), Vector3(162, 34, 66), Vector3(-196, 50, 40)]:
		_paint_mesa(b, mesa, b.light.lit(_ROCK).lerp(b.light.sky_low, 0.5))
	b.ridge(-14, 20, 40, 0.3, false, haze)


func paint_middle(b: StageBrush) -> void:
	_paint_dune(b, -150, -8, 150, 46, 0.3)
	_paint_dune(b, 150, -8, 170, 56, 0.3)
	_paint_dune(b, 20, -8, 130, 26, 0.24)
	# The top of a tower that the sand has swallowed.
	PlaceParts.pagoda(b, 62, -20, 17, 3, b.light.lit(Color("b28a62")).lerp(b.light.sky_low, 0.2), b.light.lit(Color("8d5a40")).lerp(b.light.sky_low, 0.2))
	_paint_dune(b, 72, -7, 92, 17, 0.18)


func paint_near(b: StageBrush) -> void:
	_paint_dune(b, -140, -6, 120, 25, 0.05)
	_paint_dune(b, 160, -6, 130, 31, 0.05)
	_band(b, -11, 40, b.light.lit(_SAND).lerp(b.light.mid, 0.05))
	var rock := b.light.lit(_ROCK)
	_paint_arch(b, -112, FOOT, rock)
	PlaceParts.boulder(b, 118, FOOT + 1, 22, 40, rock)
	PlaceParts.boulder(b, 142, FOOT + 1, 26, 26, rock.darkened(0.06))
	PlaceParts.bare_tree(b, 82, FOOT + 1, 54, b.light.lit(Color("6d4a38")))
	_paint_bones(b, -46, FOOT)


func paint_ground(b: StageBrush) -> void:
	var sand := b.light.lit(_SAND)
	b.floor_plane(sand)
	# Ripples the wind has made.
	for index: int in 120:
		var at := pick_spot(b)
		var size := StageBrush.get_size_at(at.y)
		var half := b.dice.randf_range(10, 24) * size
		b.poly(PackedVector2Array([at + Vector2(-half, 0), at + Vector2(-half * 0.3, -1.1 * size), at + Vector2(half * 0.4, -0.7 * size), at + Vector2(half, 0.3 * size), at + Vector2(half * 0.2, 0.2 * size)]), Color(sand.darkened(0.13), 0.55) if index % 3 else Color(sand.lightened(0.16), 0.6))
	b.stones(9, b.light.lit(_ROCK))


func paint_roadside(b: StageBrush, half: float, side: float, turn: int) -> void:
	var rock := b.light.lit(_ROCK)
	match turn:
		0:
			PlaceParts.boulder(b, side * (half + 70.0), 0.0, 30, b.dice.randf_range(34, 62), rock)
		1:
			_paint_dune(b, side * (half + 150.0), 2, 110, 26, 0.08)
		2:
			PlaceParts.bare_tree(b, side * (half + 38.0), 0.0, 56, b.light.lit(Color("6d4a38")))
		3:
			PlaceParts.boulder(b, side * (half + 20.0), 0.0, 8, 6, rock)


func paint_from_above(b: StageBrush, _aerial: StageAerial, at: Vector2, turn: int, _row: float) -> void:
	if turn == 0:
		PlaceParts.boulder(b, at.x, at.y, 17, 15, b.light.lit(_ROCK))
		return
	# Crests of the dunes.
	var sand := b.light.lit(_SAND)
	b.poly(ShapeCanvas.smooth(PackedVector2Array([at + Vector2(-44, 3), at + Vector2(-16, -7), at + Vector2(18, -5), at + Vector2(46, 5), at + Vector2(18, 7), at + Vector2(-14, 4), at + Vector2(-44, 3)]), 4), sand.darkened(0.14))
	b.poly(ShapeCanvas.smooth(PackedVector2Array([at + Vector2(-44, 3), at + Vector2(-16, -7), at + Vector2(18, -5), at + Vector2(46, 5), at + Vector2(16, -1), at + Vector2(-16, -2), at + Vector2(-44, 3)]), 4), sand.lightened(0.12))


# Lit on the left of its crest, in shade on the right.
static func _paint_dune(b: StageBrush, x: float, y: float, half: float, tall: float, haze: float) -> void:
	var sand := b.light.lit(_SAND).lerp(b.light.sky_low, haze)
	var left := ShapeCanvas.smooth(PackedVector2Array([Vector2(x - half, y), Vector2(x - half * 0.5, y - tall * 0.36), Vector2(x, y - tall)]), 6)
	var right := ShapeCanvas.smooth(PackedVector2Array([Vector2(x, y - tall), Vector2(x + half * 0.36, y - tall * 0.5), Vector2(x + half, y)]), 6)
	b.poly(left + right + PackedVector2Array([Vector2(x + half, 60), Vector2(x - half, 60)]), sand)
	b.poly(right + ShapeCanvas.smooth(PackedVector2Array([Vector2(x + half * 0.3, y), Vector2(x - half * 0.04, y - tall * 0.4), Vector2(x, y - tall)]), 6), sand.darkened(0.12))


static func _paint_mesa(b: StageBrush, at: Vector3, color: Color) -> void:
	b.poly(PackedVector2Array([Vector2(at.x - at.y * 0.62, 0), Vector2(at.x - at.y * 0.46, -at.z * 0.5), Vector2(at.x - at.y * 0.4, -at.z), Vector2(at.x + at.y * 0.42, -at.z * 0.96), Vector2(at.x + at.y * 0.46, -at.z * 0.5), Vector2(at.x + at.y * 0.64, 0)]), color)
	for row: int in 3:
		b.quad(at.x - at.y * 0.42, -at.z * (0.86 - row * 0.16), at.y * 0.84, at.z * 0.05, color.darkened(0.06))


static func _paint_arch(b: StageBrush, x: float, y: float, rock: Color) -> void:
	b.poly(ShapeCanvas.smooth(PackedVector2Array([Vector2(x - 40, y + 2), Vector2(x - 37, y - 46), Vector2(x - 16, y - 78), Vector2(x + 18, y - 74), Vector2(x + 34, y - 44), Vector2(x + 33, y + 2), Vector2(x + 19, y + 2), Vector2(x + 17, y - 38), Vector2(x + 2, y - 54), Vector2(x - 14, y - 42), Vector2(x - 18, y + 2)]), 4), rock)
	for row: int in 4:
		var at := y - 10.0 - row * 9.0
		PlaceParts.sliver(b, Vector2(x - 33, at), Vector2(x - 23, at - 1.5), 1.4, rock.darkened(0.12))
		PlaceParts.sliver(b, Vector2(x + 21, at - 1.5), Vector2(x + 29, at), 1.4, rock.darkened(0.12))


static func _paint_bones(b: StageBrush, x: float, y: float) -> void:
	var bone := b.light.lit(Color("efe3c8"))
	for rib: int in 5:
		b.poly(ShapeCanvas.smooth(PackedVector2Array([Vector2(x + rib * 6.0, y + 1), Vector2(x + rib * 6.0 - 3.0, y - 9.0 + rib), Vector2(x + rib * 6.0 + 3.0, y - 15.0 + rib * 1.6), Vector2(x + rib * 6.0 - 1.4, y - 8.6 + rib), Vector2(x + rib * 6.0 + 1.4, y + 1)]), 4), bone)
	b.oval(Vector2(x - 11, y - 3.4), Vector2(6.0, 4.4), bone)
	b.disc(Vector2(x - 12.6, y - 4), 1.3, b.light.near.darkened(0.3))
	b.poly(ShapeCanvas.smooth(PackedVector2Array([Vector2(x - 9, y - 7), Vector2(x - 4, y - 13), Vector2(x - 6, y - 19), Vector2(x - 1.6, y - 12), Vector2(x - 6, y - 5)]), 4), bone.darkened(0.08))
