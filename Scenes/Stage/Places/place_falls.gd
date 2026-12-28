extends StagePlace
## The foot of a waterfall: mossy cliffs, white water and spray over a pool.

const _ROCK := Color("6f7a78")
const _MOSS := Color("6d9150")
const HALF: float = 21.0


func paint_far(b: StageBrush) -> void:
	b.sky_disc()
	var rock := b.light.far.lerp(b.light.lit(_ROCK), 0.25)
	b.ridge(-30, 150, 46, 0.4, true, rock.lerp(b.light.sky_low, 0.45))
	b.ridge(-20, 96, 34, 2.6, true, rock.lerp(b.light.sky_low, 0.15))


func paint_middle(b: StageBrush) -> void:
	var rock := b.light.mid.lerp(b.light.lit(_ROCK), 0.5)
	for side: float in [-1.0, 1.0]:
		var wall := PackedVector2Array([Vector2(side * 14, 40), Vector2(side * 17, -60), Vector2(side * 14, -118), Vector2(side * 24, -150), Vector2(side * 60, -166), Vector2(side * 96, -190), Vector2(side * 150, -184), Vector2(side * 210, -214), Vector2(side * StageBrush.REACH, -200), Vector2(side * StageBrush.REACH, 40)])
		b.poly(wall, rock)
		for index: int in 26:
			var at := Vector2(side * b.dice.randf_range(26, 240), b.dice.randf_range(-150, -14))
			var half := b.dice.randf_range(6, 18)
			b.poly(PackedVector2Array([at + Vector2(-half, 0), at + Vector2(-half * 0.6, -half * 1.3), at + Vector2(half * 0.5, -half * 1.1), at + Vector2(half * 0.9, half * 0.3)]), rock.darkened(b.dice.randf_range(0.03, 0.14)) if index % 2 else rock.lightened(0.06))
		for index: int in 16:
			StageWoods.paint_crown(b, Vector2(side * (34.0 + index * 17.0), -160.0 - 1.6 * index + b.dice.randf_range(-12, 8)), b.dice.randf_range(10, 18), -0.05)
	_paint_water(b, 0.0, -152.0, 0.0, HALF)


func paint_near(b: StageBrush) -> void:
	var water := b.light.sky_low.lerp(b.light.lit(Color("4f98a0")), 0.55)
	_band(b, -24, 120, water)
	for index: int in 60:
		var at := Vector2(b.dice.randf_range(-240, 240), b.dice.randf_range(-22, -8))
		b.line(at, at + Vector2(b.dice.randf_range(5, 16), 0), Color(1, 1, 1, 0.35), 0.5)
	# Where the water comes down.
	for index: int in 26:
		var x := b.dice.randf_range(-34, 34)
		b.blot(Vector2(x, -23.0 - absf(b.dice.randf_range(0, 13)) * (1.0 - absf(x) / 40.0)), Vector2(b.dice.randf_range(7, 15), b.dice.randf_range(5, 10)), Color(b.light.sky_low.lightened(0.5), 0.34), true)
	var rock := b.light.near.lerp(b.light.lit(_ROCK), 0.6)
	for spot: Vector4 in [Vector4(-52, -18, 15, 17), Vector4(-84, -10, 24, 32), Vector4(-124, -8, 30, 58), Vector4(-178, -8, 40, 84), Vector4(49, -20, 11, 12), Vector4(77, -11, 21, 25), Vector4(116, -8, 28, 50), Vector4(170, -8, 38, 90), Vector4(232, -8, 36, 70), Vector4(-240, -8, 36, 60)]:
		_paint_mossy(b, spot.x, spot.y, spot.z, spot.w, rock)


func paint_ground(b: StageBrush) -> void:
	var stone := b.light.lit(Color("85897b")).lerp(b.light.ground, 0.35)
	b.floor_plane(stone)
	for index: int in 90:
		var at := pick_spot(b)
		var size := StageBrush.get_size_at(at.y)
		b.oval(at, Vector2(b.dice.randf_range(5, 13), b.dice.randf_range(1.2, 2.8)) * size, [Color(stone.darkened(0.12), 0.8), Color(stone.lightened(0.09), 0.8), Color(b.light.lit(_MOSS), 0.5)][index % 3])
	# Puddles from the spray.
	for spot: Vector3 in [Vector3(-46, -13, 15), Vector3(62, -18, 14), Vector3(30, 18, 24), Vector3(-96, 14, 22), Vector3(132, 9, 20)]:
		b.oval(Vector2(spot.x, spot.y), Vector2(spot.z, spot.z * 0.12), b.light.sky_top.lerp(stone, 0.5))
	b.grass(26, b.light.lit(_MOSS).lerp(b.light.near, 0.3))


func paint_roadside(b: StageBrush, half: float, side: float, turn: int) -> void:
	var rock := b.light.near.lerp(b.light.lit(_ROCK), 0.6)
	if side > 0.0:
		if turn == 0:
			PlaceParts.boulder(b, half + 72.0, 0.0, 12, 9, rock)
	elif turn % 2 == 0:
		_paint_mossy(b, -(half + 50.0), 0.0, 34, 56 + 14 * turn, rock)
	else:
		StageWoods.paint_roadside(b, side, half + 40.0, 3)


func paint_from_above(b: StageBrush, aerial: StageAerial, at: Vector2, turn: int, _row: float) -> void:
	if turn < 2:
		aerial.paint_tree(b, at, b.dice.randf_range(30, 56))
	else:
		PlaceParts.boulder(b, at.x, at.y, 16, 13, b.light.lit(_ROCK))


static func _paint_mossy(b: StageBrush, x: float, y: float, half: float, tall: float, rock: Color) -> void:
	PlaceParts.boulder(b, x, y, half, tall, rock)
	var moss := b.light.near.lerp(b.light.lit(_MOSS), 0.65)
	b.poly(ShapeCanvas.smooth(PackedVector2Array([Vector2(x - half * 0.84, y - tall * 0.52), Vector2(x - half * 0.4, y - tall * 0.98), Vector2(x + half * 0.18, y - tall * 1.04), Vector2(x + half * 0.72, y - tall * 0.68), Vector2(x + half * 0.44, y - tall * 0.72), Vector2(x + half * 0.2, y - tall * 0.8), Vector2(x - half * 0.1, y - tall * 0.72), Vector2(x - half * 0.36, y - tall * 0.76), Vector2(x - half * 0.6, y - tall * 0.5)]), 4), moss)


# A sheet from `top` to `low` with threads of light and shade in it.
static func _paint_water(b: StageBrush, x: float, top: float, low: float, half: float) -> void:
	var white := b.light.lit(Color("eef7f6"))
	b.poly(PackedVector2Array([Vector2(x - half * 0.8, top), Vector2(x + half * 0.8, top), Vector2(x + half * 1.12, low), Vector2(x - half * 1.12, low)]), white.lerp(b.light.sky_low, 0.25))
	for index: int in 64:
		var part := b.dice.randf_range(-0.92, 0.92)
		var from := lerpf(top, low, b.dice.randf_range(0.0, 0.75))
		var to := minf(low, from + b.dice.randf_range(20, 60))
		var thin := b.dice.randf_range(0.5, 1.5)
		var color := white.lightened(0.5) if index % 2 else white.lerp(b.light.lit(Color("6fa9b0")), 0.55)
		PlaceParts.sliver(b, Vector2(x + part * half * 0.86, from), Vector2(x + part * half * 1.02, to), thin * 1.7, color)
