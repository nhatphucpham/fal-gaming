extends StagePlace
## Under a volcano, or in hell: black rock, rivers of fire and a sky full of
## ash.

const _ROCK := Color("41333a")
const _FIRE := Color("ff7a2a")
const _HOT := Color("ffd05e")


func paint_far(b: StageBrush) -> void:
	# Ash hangs over every hour of the day.
	b.fade(-330, -110, Color(0.13, 0.05, 0.07, 0.9), Color(0.17, 0.07, 0.08, 0.72))
	b.fade(-110, -10, Color(0.17, 0.07, 0.08, 0.72), Color(0.42, 0.13, 0.08, 0.6))
	b.fade(-70, -14, Color(_FIRE, 0), Color(_FIRE, 0.45))
	var rock := b.light.lit(_ROCK).lerp(Color("7a3a32"), 0.45)
	b.ridge(-14, 48, 28, 1.9, true, rock.lightened(0.05))
	PlaceParts.glow(b, Vector2(10, -104), 66, _FIRE, 0.045)
	for index: int in 9:
		b.disc(Vector2(12.0 + index * 8.0 + 4.0 * sin(index * 2.0), -114.0 - index * 15.0), 13.0 + index * 3.4, Color("4a3034").lerp(b.light.sky_top, 0.2))
	b.poly(PackedVector2Array([Vector2(-128, 0), Vector2(-56, -52), Vector2(-14, -103), Vector2(-4, -99), Vector2(12, -101), Vector2(28, -105), Vector2(72, -50), Vector2(150, 0)]), rock)
	b.poly(PackedVector2Array([Vector2(-13, -103.5), Vector2(-4, -99), Vector2(12, -101), Vector2(28, -105), Vector2(18, -95), Vector2(6, -92), Vector2(-7, -95)]), _FIRE)
	b.poly(PackedVector2Array([Vector2(-8, -101), Vector2(-3, -97.5), Vector2(12, -99.5), Vector2(23, -103), Vector2(14, -96), Vector2(3, -94.5), Vector2(-5, -96)]), _HOT)
	for stream: PackedVector2Array in [
		PackedVector2Array([Vector2(-6, -102), Vector2(-9, -84), Vector2(-17, -70), Vector2(-15, -56), Vector2(-26, -38), Vector2(-24, -14)]),
		PackedVector2Array([Vector2(4, -100), Vector2(7, -82), Vector2(2, -66), Vector2(8, -50)]),
		PackedVector2Array([Vector2(17, -103), Vector2(19, -86), Vector2(28, -74), Vector2(27, -60), Vector2(41, -40), Vector2(44, -12)]),
	]:
		PlaceParts.ribbon(b, stream, 7.0, _FIRE)
		PlaceParts.ribbon(b, stream, 2.8, _HOT)


func paint_middle(b: StageBrush) -> void:
	var rock := b.light.lit(_ROCK).lerp(Color("5a2a2a"), 0.3)
	for index: int in 26:
		var x := -300.0 + index * 24.0 + b.dice.randf_range(-6, 6)
		var tall := b.dice.randf_range(14, 26) + 34.0 * smoothstep(24.0, 110.0, absf(x))
		_paint_shard(b, x, 0, tall, 13, rock.darkened(0.03 * (index % 3)))
	# A river of fire between them and us.
	_band(b, -19, 60, _FIRE)
	for index: int in 40:
		var at := Vector2(b.dice.randf_range(-260, 260), b.dice.randf_range(-18, -9))
		b.oval(at, Vector2(b.dice.randf_range(5, 16), 0.9), _HOT if index % 3 else rock)


func paint_near(b: StageBrush) -> void:
	var rock := b.light.lit(_ROCK).darkened(0.1)
	b.fade(-52, -12, Color(_FIRE, 0), Color(_FIRE, 0.22))
	_band(b, -12, 60, rock)
	for spot: Vector3 in [Vector3(-206, 90, 22), Vector3(-168, 62, 17), Vector3(-126, 104, 21), Vector3(-98, 50, 14), Vector3(-74, 24, 10), Vector3(66, 20, 9), Vector3(92, 60, 16), Vector3(122, 96, 21), Vector3(160, 54, 16), Vector3(200, 84, 22)]:
		_paint_shard(b, spot.x, FOOT + 1, spot.y, spot.z, rock)
		if spot.y > 58.0:
			_paint_crack(b, Vector2(spot.x - 2.0, FOOT), Vector2(spot.x + 1.0, FOOT - spot.y * 0.6))
	for index: int in 40:
		PlaceParts.ember(b, Vector2(b.dice.randf_range(-200, 200), b.dice.randf_range(-130, -20)), b.dice.randf_range(0.4, 0.9), _HOT if index % 2 else _FIRE)


func paint_ground(b: StageBrush) -> void:
	var rock := b.light.lit(_ROCK).lightened(0.05)
	b.floor_plane(rock)
	for index: int in 80:
		var at := pick_spot(b)
		b.oval(at, Vector2(b.dice.randf_range(6, 15), 2.0) * StageBrush.get_size_at(at.y), Color(rock.darkened(0.22) if index % 2 else rock.lightened(0.06), 0.6))
	for index: int in 18:
		var at := Vector2(-200.0 + 400.0 * fposmod(index * 0.618, 1.0), _get_y(0.6 + 1.9 * index / 18.0))
		_paint_seam(b, at, b.dice.randf_range(40, 70) * StageBrush.get_size_at(at.y))
	b.stones(18, rock.darkened(0.2))


func paint_roadside(b: StageBrush, half: float, side: float, turn: int) -> void:
	var rock := b.light.lit(_ROCK)
	_paint_shard(b, side * (half + b.dice.randf_range(30, 100)), 0.0, b.dice.randf_range(36, 100), 18, rock)
	if turn % 2 == 0:
		b.oval(Vector2(side * (half + 32.0), 0), Vector2(24, 1.6), _FIRE)
		b.oval(Vector2(side * (half + 32.0), 0), Vector2(16, 0.8), _HOT)


func paint_from_above(b: StageBrush, _aerial: StageAerial, at: Vector2, turn: int, _row: float) -> void:
	if turn < 2:
		b.blot(at, Vector2(34, 18), Color(_FIRE, 0.4), true)
		b.oval(at, Vector2(25, 11), _FIRE)
		b.oval(at + Vector2(2, 1), Vector2(16, 6), _HOT)
	else:
		_paint_shard(b, at.x, at.y, b.dice.randf_range(20, 38), 14, b.light.lit(_ROCK).darkened(0.1))


static func _paint_shard(b: StageBrush, x: float, y: float, tall: float, half: float, color: Color) -> void:
	var lean := half * 0.4 * sin(x)
	var top := Vector2(x + lean, y - tall)
	b.poly(PackedVector2Array([Vector2(x - half, y), Vector2(x - half * 0.62, y - tall * 0.5), top, Vector2(x + half * 0.5, y - tall * 0.62), Vector2(x + half, y)]), color)
	b.poly(PackedVector2Array([top, Vector2(x + half * 0.5, y - tall * 0.62), Vector2(x + half, y), Vector2(x + half * 0.16, y)]), color.darkened(0.2))
	PlaceParts.sliver(b, Vector2(x - half, y), Vector2(x - half * 0.62, y - tall * 0.5), 0.7, _FIRE.lerp(color, 0.5))
	PlaceParts.sliver(b, Vector2(x - half * 0.62, y - tall * 0.5), top, 0.7, _FIRE.lerp(color, 0.6))


# Fire that climbs a rock through its cracks.
static func _paint_crack(b: StageBrush, from: Vector2, to: Vector2) -> void:
	const JOINTS: int = 6
	var path := PackedVector2Array()
	for joint: int in JOINTS + 1:
		path.append(from.lerp(to, joint / float(JOINTS)) + Vector2(b.dice.randf_range(-2.4, 2.4), 0))
	PlaceParts.ribbon(b, path, 2.4, _FIRE)
	PlaceParts.ribbon(b, path, 1.0, _HOT)


# A crack in the ground that forks, with the light it throws. Everything is
# flat on the ground, so it rises and falls far less than it runs.
static func _paint_seam(b: StageBrush, at: Vector2, long: float) -> void:
	const JOINTS: int = 8
	b.blot(at + Vector2(long * 0.5, 0), Vector2(long * 0.62, long * 0.12), Color(_FIRE, 0.4), true)
	var path := PackedVector2Array()
	for joint: int in JOINTS + 1:
		path.append(at + Vector2(joint * long / JOINTS, long * b.dice.randf_range(-0.03, 0.03)))
	for fork: int in [2, 5]:
		var side := long * b.dice.randf_range(0.05, 0.09) * (1.0 if fork == 2 else -1.0)
		PlaceParts.ribbon(b, PackedVector2Array([path[fork], path[fork] + Vector2(long * 0.09, side * 0.4), path[fork] + Vector2(long * 0.13, side * 0.7), path[fork] + Vector2(long * 0.24, side)]), long * 0.018, _FIRE)
	PlaceParts.ribbon(b, path, long * 0.036, _FIRE)
	PlaceParts.ribbon(b, path, long * 0.014, _HOT)
