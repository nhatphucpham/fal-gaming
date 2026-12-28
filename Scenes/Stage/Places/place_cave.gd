extends StagePlace
## Inside a mountain: dripping stone above and below, crystals that glow and
## one shaft of light from outside.

const _ROCK := Color("5a5a6c")
const _CRYSTALS: Array[Color] = [Color("63d2d6"), Color("9a86ec"), Color("6fb6ee")]


func paint_far(b: StageBrush) -> void:
	var rock := _get_rock(b)
	_fill(b, rock.darkened(0.55))
	# A farther chamber, a little lighter.
	b.poly(ShapeCanvas.smooth(PackedVector2Array([Vector2(-140, 20), Vector2(-128, -60), Vector2(-76, -112), Vector2(0, -128), Vector2(78, -108), Vector2(126, -58), Vector2(142, 20)]), 6), rock.darkened(0.42))
	b.poly(ShapeCanvas.smooth(PackedVector2Array([Vector2(-80, 20), Vector2(-66, -48), Vector2(-28, -84), Vector2(26, -86), Vector2(62, -50), Vector2(76, 20)]), 6), rock.darkened(0.28))
	PlaceParts.glow(b, Vector2(0, -24), 92, Color("7fd0dc"), 0.028)
	for index: int in 30:
		var x := b.dice.randf_range(-120, 120)
		_paint_spike(b, Vector2(x, -126.0 + absf(x) * 0.45), b.dice.randf_range(10, 34), 3.6, rock.darkened(0.46))


func paint_middle(b: StageBrush) -> void:
	var rock := _get_rock(b).darkened(0.34)
	for index: int in 44:
		var x := -300.0 + index * 14.0 + b.dice.randf_range(-4, 4)
		_paint_spike(b, Vector2(x, -330), 196.0 + 60.0 * smoothstep(20.0, 160.0, absf(x)) + b.dice.randf_range(-16, 26), 13.0, rock)
	for x: float in [-176.0, -104.0, 98.0, 182.0]:
		_paint_column(b, x, b.dice.randf_range(9, 14), rock.lightened(0.03))
	for index: int in 22:
		var x := -270.0 + index * 25.0 + b.dice.randf_range(-7, 7)
		_paint_spike(b, Vector2(x, 0), -b.dice.randf_range(20, 32) - 20.0 * smoothstep(30.0, 100.0, absf(x)), 8.0, rock.lightened(0.02 * (index % 3)))
	_paint_crystals(b, Vector2(-62, -12), 15, 1)
	_paint_crystals(b, Vector2(58, -12), 12, 0)
	b.mist(-14, 8, 0.12)


func paint_near(b: StageBrush) -> void:
	var rock := _get_rock(b).darkened(0.16)
	if b.light.stars < 0.5:
		for ring: int in 3:
			var half := 20.0 - ring * 6.0
			b.wash(PackedVector2Array([Vector2(26 - half * 0.5, -330), Vector2(26 + half * 0.5, -330), Vector2(-14 + half * 1.5, 0), Vector2(-14 - half * 1.5, 0)]), Color(b.light.disc, 0.06))
	for index: int in 30:
		var x := -300.0 + index * 20.6 + b.dice.randf_range(-6, 6)
		_paint_spike(b, Vector2(x, -330), 150.0 + 100.0 * smoothstep(40.0, 190.0, absf(x)) + b.dice.randf_range(-12, 40), 17.0, rock)
	for x: float in [-146.0, 148.0, -224.0, 230.0]:
		_paint_column(b, x, 19, rock)
	for spot: Vector3 in [Vector3(-100, 17, 21), Vector3(-76, 11, 11), Vector3(84, 14, 15), Vector3(108, 20, 27), Vector3(-182, 22, 30), Vector3(188, 24, 26)]:
		PlaceParts.boulder(b, spot.x, FOOT + 1, spot.y, spot.z, rock.lightened(0.04))
	_paint_crystals(b, Vector2(-90, FOOT), 25, 0)
	_paint_crystals(b, Vector2(96, FOOT - 3), 21, 1)
	_paint_crystals(b, Vector2(44, FOOT), 10, 2)


func paint_ground(b: StageBrush) -> void:
	var rock := _get_rock(b)
	b.floor_plane(rock)
	for index: int in 90:
		var at := pick_spot(b)
		b.oval(at, Vector2(b.dice.randf_range(6, 15), 2.0) * StageBrush.get_size_at(at.y), Color(rock.darkened(0.16) if index % 2 else rock.lightened(0.07), 0.6))
	for spot: Vector4 in [Vector4(-58, -15, 20, 0), Vector4(70, -19, 17, 1), Vector4(24, 20, 27, 2), Vector4(-112, 14, 22, 0), Vector4(136, 8, 20, 1)]:
		var pool := Vector2(spot.x, spot.y)
		b.oval(pool, Vector2(spot.z, spot.z * 0.13), rock.darkened(0.4))
		b.oval(pool + Vector2(0, 0.3), Vector2(spot.z * 0.86, spot.z * 0.09), _CRYSTALS[int(spot.w)].lerp(rock, 0.6))
	b.stones(18, rock.lightened(0.05))


func paint_roadside(b: StageBrush, half: float, side: float, turn: int) -> void:
	var rock := _get_rock(b).darkened(0.12)
	if turn % 2 == 0:
		_paint_column(b, side * (half + 46.0), 18, rock)
	else:
		_paint_spike(b, Vector2(side * (half + 26.0), 1), -b.dice.randf_range(22, 44), 11, rock)
	if turn == 1:
		_paint_crystals(b, Vector2(side * (half + 14.0), 0), 20, 0 if side > 0.0 else 1)
	for index: int in 3:
		_paint_spike(b, Vector2(side * (12.0 + index * 34.0), -300), 130.0 + 24.0 * index + b.dice.randf_range(0, 26), 13, rock.darkened(0.12))


func paint_from_above(b: StageBrush, aerial: StageAerial, at: Vector2, turn: int, _row: float) -> void:
	if turn == 1:
		_paint_crystals(b, at, 19, posmod(roundi(at.x), 3))
	elif turn == 3:
		aerial.paint_column(b, at, 58.0, _get_rock(b))
	else:
		PlaceParts.boulder(b, at.x, at.y, b.dice.randf_range(12, 20), 14, _get_rock(b))


func get_end_scale() -> float:
	return 0.7


static func _get_rock(b: StageBrush) -> Color:
	return b.light.lit(_ROCK)


# Tapers to a point `tall` below its foot, or above it when below 0.
static func _paint_spike(b: StageBrush, foot: Vector2, tall: float, half: float, color: Color) -> void:
	b.poly(PackedVector2Array([foot + Vector2(-half, 0), foot + Vector2(-half * 0.42, tall * 0.62), foot + Vector2(0, tall), foot + Vector2(half * 0.36, tall * 0.6), foot + Vector2(half, 0)]), color)
	b.poly(PackedVector2Array([foot + Vector2(half * 0.2, 0), foot + Vector2(0, tall), foot + Vector2(half * 0.36, tall * 0.6), foot + Vector2(half, 0)]), color.darkened(0.12))


# Where stone from above has met stone from below.
static func _paint_column(b: StageBrush, x: float, half: float, color: Color) -> void:
	const STEPS: int = 16
	var left := PackedVector2Array()
	var right := PackedVector2Array()
	var shade := PackedVector2Array()
	for step: int in STEPS + 1:
		var s := step / float(STEPS)
		var wide := half * (0.62 + 1.5 * pow(absf(s - 0.4), 1.7) + 0.08 * sin(step * 2.4 + x))
		var y := lerpf(2, -330, s)
		left.append(Vector2(x - wide, y))
		right.append(Vector2(x + wide, y))
		shade.append(Vector2(x + wide * 0.3, y))
	right.reverse()
	b.poly(left + right, color)
	b.poly(shade + right, color.darkened(0.13))


static func _paint_crystals(b: StageBrush, at: Vector2, size: float, kind: int) -> void:
	var color := _CRYSTALS[kind]
	PlaceParts.glow(b, at - Vector2(0, size * 0.6), size * 2.6, color, 0.03)
	for index: int in 5:
		var way := Vector2.from_angle(-PI / 2.0 + (index - 2) * 0.36)
		var tall: float = size * [0.62, 0.95, 1.3, 0.86, 0.55][index]
		var out := way.orthogonal() * size * 0.15
		var foot := at + Vector2((index - 2) * size * 0.17, 1)
		var tip := foot + way * tall
		b.poly(PackedVector2Array([foot - out, foot + out, tip - way * tall * 0.2 + out, tip, tip - way * tall * 0.2 - out]), color.darkened(0.22))
		b.poly(PackedVector2Array([foot - out, foot, tip, tip - way * tall * 0.2 - out]), color.lightened(0.22))
