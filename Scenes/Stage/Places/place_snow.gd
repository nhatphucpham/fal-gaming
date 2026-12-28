extends StagePlace
## High mountains under snow: white peaks, laden pines and a drifted path.

const _SNOW := Color("e9f0f5")
const _ROCK := Color("66727f")


func paint_far(b: StageBrush) -> void:
	b.sky_disc()
	_paint_peaks(b, -18, 132, 52, 0.5, 0.42)
	b.mist(-30, 16, 0.4)
	_paint_peaks(b, -8, 82, 38, 2.4, 0.1)


func paint_middle(b: StageBrush) -> void:
	b.mist(-20, 12, 0.4)
	var snow := _get_snow(b).lerp(b.light.mid, 0.28)
	b.ridge(-8, 30, 34, 3.1, false, snow)
	for index: int in 22:
		var x := -290.0 + index * 27.0 + b.dice.randf_range(-8, 8)
		if absf(x) > 22.0:
			_paint_pine(b, x, -9, b.dice.randf_range(24, 38), b.light.mid, snow.lightened(0.1))


func paint_near(b: StageBrush) -> void:
	var snow := _get_snow(b).lerp(b.light.near, 0.12)
	b.ridge(-2, 14, 30, 0.8, false, snow)
	for spot: Vector2 in [Vector2(-208, 96), Vector2(-164, 82), Vector2(-122, 98), Vector2(-88, 66), Vector2(-62, 42), Vector2(70, 48), Vector2(96, 78), Vector2(132, 102), Vector2(176, 80), Vector2(214, 96)]:
		_paint_pine(b, spot.x, FOOT, spot.y, b.light.near.lightened(0.04), _get_snow(b))
	for spot: Vector3 in [Vector3(-34, 11, 8), Vector3(44, 14, 11), Vector3(-140, 18, 14), Vector3(152, 16, 13)]:
		PlaceParts.boulder(b, spot.x, FOOT + 1.0, spot.y, spot.z, b.light.lit(_ROCK))
		b.oval(Vector2(spot.x - spot.y * 0.1, FOOT + 1.0 - spot.z * 0.92), Vector2(spot.y * 0.72, spot.z * 0.24), _get_snow(b))


func paint_ground(b: StageBrush) -> void:
	var snow := _get_snow(b)
	b.floor_plane(snow)
	var shade := snow.lerp(b.light.lit(Color("8fa9c6")), 0.45)
	for index: int in 60:
		var at := pick_spot(b)
		b.oval(at, Vector2(b.dice.randf_range(12, 32), 1.5) * StageBrush.get_size_at(at.y), Color(shade, 0.3))
	# Footprints that cross it.
	for index: int in 30:
		var at := Vector2(-190.0 + index * 13.0, -17.0 + 2.6 * sin(index * 0.5) + (index % 2) * 1.3)
		b.oval(at, Vector2(1.5, 0.6), shade.darkened(0.1))
	for index: int in 9:
		var at := pick_spot(b)
		b.oval(at, Vector2(2.6, 1.3) * StageBrush.get_size_at(at.y), b.light.lit(_ROCK))
		b.oval(at + Vector2(-0.3, -0.7) * StageBrush.get_size_at(at.y), Vector2(2.2, 0.8) * StageBrush.get_size_at(at.y), snow.lightened(0.1))


func paint_roadside(b: StageBrush, half: float, side: float, turn: int) -> void:
	_paint_pine(b, side * (half + b.dice.randf_range(26, 90)), 0.0, b.dice.randf_range(56, 98), b.light.near.lightened(0.04), _get_snow(b))
	b.oval(Vector2(side * (half + 14.0 + turn * 9.0), 0), Vector2(17, 5), _get_snow(b).lightened(0.05))


func paint_from_above(b: StageBrush, aerial: StageAerial, at: Vector2, turn: int, _row: float) -> void:
	if turn == 3:
		PlaceParts.boulder(b, at.x, at.y, 12, 10, b.light.lit(_ROCK))
		b.oval(at - Vector2(1, 8), Vector2(9, 4), _get_snow(b))
		return
	aerial.paint_tree(b, at, b.dice.randf_range(30, 56), b.light.near.lerp(_get_snow(b), 0.6))


static func _get_snow(b: StageBrush) -> Color:
	return b.light.lit(_SNOW).lerp(b.light.sky_low, 0.14)


# Peaks of rock whose upper parts are white; `haze` as pale as the sky.
static func _paint_peaks(b: StageBrush, base_y: float, height: float, stride: float, phase: float, haze: float) -> void:
	var rock := b.light.far.lerp(b.light.lit(_ROCK), 0.3).lerp(b.light.sky_low, haze)
	var snow := _get_snow(b).lerp(b.light.sky_low, haze)
	var x := -StageBrush.REACH - stride
	var index := 0
	_band(b, base_y - 6, 300, rock)
	while x < StageBrush.REACH + stride:
		var tall := height * (0.62 + 0.38 * absf(sin(index * 2.1 + phase * 3.0)))
		var half := tall * 0.72
		var top := Vector2(x, base_y - tall)
		b.poly(PackedVector2Array([Vector2(x - half, base_y), top, Vector2(x + half, base_y)]), rock)
		b.poly(PackedVector2Array([top, Vector2(x + half, base_y), Vector2(x + half * 0.2, base_y), Vector2(x + half * 0.1, base_y - tall * 0.5)]), rock.darkened(0.08))
		b.poly(PackedVector2Array([top, top + Vector2(-half * 0.46, tall * 0.46), top + Vector2(-half * 0.3, tall * 0.4), top + Vector2(-half * 0.16, tall * 0.56), top + Vector2(0, tall * 0.4), top + Vector2(half * 0.16, tall * 0.6), top + Vector2(half * 0.28, tall * 0.42), top + Vector2(half * 0.46, tall * 0.46)]), snow)
		b.poly(PackedVector2Array([top, top + Vector2(half * 0.06, tall * 0.42), top + Vector2(half * 0.16, tall * 0.6), top + Vector2(half * 0.28, tall * 0.42), top + Vector2(half * 0.46, tall * 0.46)]), snow.lerp(rock, 0.3))
		x += stride * (1.1 + 0.4 * sin(index * 1.7))
		index += 1


static func _paint_pine(b: StageBrush, x: float, y: float, tall: float, color: Color, snow: Color) -> void:
	b.pine(x, y, tall, color)
	for tier: int in 4:
		var low := y - tall * (0.16 + tier * 0.2)
		var half := tall * (0.25 - tier * 0.045)
		var top := Vector2(x, low - tall * 0.31)
		b.poly(PackedVector2Array([Vector2(x - half, low), Vector2(x - half * 0.4, low - tall * 0.06), top, Vector2(x + half * 0.4, low - tall * 0.06), Vector2(x + half, low), Vector2(x + half * 0.5, low - tall * 0.025), Vector2(x + half * 0.2, low - tall * 0.11), Vector2(x - half * 0.12, low - tall * 0.055), Vector2(x - half * 0.42, low - tall * 0.02)]), snow.darkened(0.03 * (3 - tier)))
