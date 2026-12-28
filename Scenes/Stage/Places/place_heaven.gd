extends StagePlace
## The land of the immortals: isles that float over a sea of clouds, their
## palaces, and a terrace of jade.

const _JADE := Color("a9d3c3")
const _ROCK := Color("7f8fa6")
const _ROOF := Color("3f8f8a")
const _BLOSSOM := Color("f0a8bd")


func paint_far(b: StageBrush) -> void:
	b.sky_disc()
	var cloud := _get_cloud(b)
	for index: int in 9:
		PlaceParts.cloud(b, Vector2(-280.0 + index * 70.0, -60.0 - 34.0 * (index % 3)), 13.0 + 3.0 * (index % 2), b.light.sky_top.lerp(cloud, 0.55))
	_paint_isle(b, Vector2(-92, -78), 24, 0.55, 1)
	_paint_isle(b, Vector2(102, -92), 20, 0.6, 2)
	_paint_isle(b, Vector2(-190, -100), 26, 0.55, 2)
	for index: int in 14:
		PlaceParts.cloud(b, Vector2(-290.0 + index * 46.0, -12.0 - 5.0 * (index % 2)), 20, cloud.lerp(b.light.sky_low, 0.5))


func paint_middle(b: StageBrush) -> void:
	_paint_isle(b, Vector2(34, -58), 42, 0.2, 3)
	_paint_isle(b, Vector2(-150, -66), 46, 0.2, 3)
	_paint_isle(b, Vector2(200, -60), 44, 0.2, 2)
	for index: int in 16:
		PlaceParts.cloud(b, Vector2(-290.0 + index * 40.0, -10.0 - 4.0 * (index % 3)), 17, _get_cloud(b).lerp(b.light.sky_low, 0.25))


func paint_near(b: StageBrush) -> void:
	for index: int in 18:
		PlaceParts.cloud(b, Vector2(-290.0 + index * 35.0, FOOT + 2.0 - 3.0 * (index % 2)), 11, _get_cloud(b))
	_paint_railing(b, FOOT)
	for x: float in [-158.0, -86.0, 86.0, 158.0]:
		_paint_pillar(b, x, FOOT, 150)
	_paint_blossom_tree(b, -118, FOOT, 82)
	_paint_blossom_tree(b, 124, FOOT, 70)


func paint_ground(b: StageBrush) -> void:
	var jade := b.light.lit(_JADE)
	b.floor_plane(jade)
	for index: int in 50:
		var at := pick_spot(b)
		b.oval(at, Vector2(14, 2.4) * StageBrush.get_size_at(at.y), Color(jade.lightened(0.3), 0.3))
	lay_slabs(b, jade.darkened(0.16), 0.25, 30.0)
	# Wisps over the stone, and petals.
	for index: int in 14:
		var at := pick_spot(b)
		b.blot(at, Vector2(36, 5) * StageBrush.get_size_at(at.y), Color(_get_cloud(b), 0.55), true)
	for index: int in 46:
		var at := pick_spot(b)
		b.oval(at, Vector2(1.5, 0.8) * StageBrush.get_size_at(at.y), b.light.lit(_BLOSSOM))


func paint_roadside(b: StageBrush, half: float, side: float, turn: int) -> void:
	PlaceParts.cloud(b, Vector2(side * (half + 70.0 + 20.0 * turn), 0), 24, _get_cloud(b))
	if turn == 0:
		_paint_pillar(b, side * (half + 12.0), 0.0, 130)
	elif turn == 2:
		_paint_blossom_tree(b, side * (half + 40.0), 0.0, 84)


func paint_from_above(b: StageBrush, aerial: StageAerial, at: Vector2, turn: int, row: float) -> void:
	if absf(row) < 100.0:
		if turn == 0:
			aerial.paint_column(b, at, 70.0, b.light.lit(Color("e9efe6")))
		elif turn == 2:
			aerial.paint_tree(b, at, 40.0, b.light.lit(_BLOSSOM))
	else:
		PlaceParts.cloud(b, at, b.dice.randf_range(16, 25), Color(_get_cloud(b), 0.9))


static func _get_cloud(b: StageBrush) -> Color:
	return b.light.lit(Color("fbf6ee")).lerp(b.light.sky_low, 0.16)


# Its top at `at`, rock that tapers away below; `kind` of house: 1 a tree, 2
# a pavilion, 3 a pagoda and a spring that falls into the clouds.
static func _paint_isle(b: StageBrush, at: Vector2, half: float, haze: float, kind: int) -> void:
	var rock := b.light.lit(_ROCK).lerp(b.light.sky_low, haze)
	var green := b.light.lit(Color("7fae7c")).lerp(b.light.sky_low, haze)
	var wall := b.light.lit(Color("f1e3cb")).lerp(b.light.sky_low, haze)
	var roof := b.light.lit(_ROOF).lerp(b.light.sky_low, haze)
	b.poly(PackedVector2Array([at + Vector2(-half, 0), at + Vector2(half, 0), at + Vector2(half * 0.62, half * 0.36), at + Vector2(half * 0.34, half * 0.5), at + Vector2(half * 0.1, half * 1.1), at + Vector2(-half * 0.16, half * 0.62), at + Vector2(-half * 0.6, half * 0.42)]), rock)
	b.poly(PackedVector2Array([at + Vector2(half * 0.2, 0), at + Vector2(half, 0), at + Vector2(half * 0.62, half * 0.36), at + Vector2(half * 0.34, half * 0.5), at + Vector2(half * 0.1, half * 1.1)]), rock.darkened(0.1))
	b.oval(at, Vector2(half * 1.04, half * 0.17), green)
	for bush: int in 5:
		b.disc(at + Vector2(-half * 0.86 + bush * half * 0.43, -half * 0.08), half * (0.12 + 0.05 * (bush % 2)), green.darkened(0.08 * (bush % 2)))
	match kind:
		1:
			b.disc(at + Vector2(0, -half * 0.5), half * 0.34, b.light.lit(_BLOSSOM).lerp(b.light.sky_low, haze))
			b.quad(at.x - half * 0.05, at.y - half * 0.3, half * 0.1, half * 0.3, rock.darkened(0.2))
		2:
			b.quad(at.x - half * 0.36, at.y - half * 0.42, half * 0.72, half * 0.42, wall)
			b.roof(at.x, at.y - half * 0.38, half * 0.6, half * 0.36, roof)
		3:
			PlaceParts.pagoda(b, at.x - half * 0.1, at.y, half * 0.5, 3, wall, roof)
			b.poly(PackedVector2Array([at + Vector2(half * 0.66, 0), at + Vector2(half * 0.8, 0), at + Vector2(half * 0.84, half * 1.2), at + Vector2(half * 0.64, half * 1.2)]), Color(_get_cloud(b), 0.75))


static func _paint_railing(b: StageBrush, y: float) -> void:
	var white := b.light.lit(Color("eef2e8"))
	_band(b, y - 16, 2.6, white)
	_band(b, y - 4, 6, white.darkened(0.08))
	for index: int in 48:
		var x := -StageBrush.REACH + index * 14.0
		b.quad(x - 1.6, y - 20, 3.2, 20, white)
		b.disc(Vector2(x, y - 21), 2.2, white.lightened(0.1))
		b.quad(x + 4, y - 14, 6.0, 9.4, Color(white.darkened(0.12), 0.7))


static func _paint_pillar(b: StageBrush, x: float, y: float, tall: float) -> void:
	var white := b.light.lit(Color("eef0e6"))
	var gold := b.light.lit(Palette.GOLD)
	b.quad(x - 6, y - tall, 12, tall, white)
	b.quad(x + 2, y - tall, 4, tall, white.darkened(0.1))
	b.quad(x - 8.5, y - 7, 17, 7, white.darkened(0.06))
	b.quad(x - 8.5, y - 8, 17, 1.6, gold)
	# A golden dragon wound round it.
	for turn: int in ceili(tall / 21.0) - 1:
		_paint_coil(b, Vector2(x, y - 13.0 - turn * 21.0), gold)
	b.quad(x - 9, y - tall, 18, 5, gold)
	b.quad(x - 11, y - tall - 5, 22, 5.4, white)


# The part of the dragon that passes in front of the pillar.
static func _paint_coil(b: StageBrush, at: Vector2, gold: Color) -> void:
	const STEPS: int = 12
	var back := PackedVector2Array()
	var belly := PackedVector2Array()
	for step: int in STEPS + 1:
		var s := step / float(STEPS)
		var middle := at + Vector2(-6.2 * cos(PI * s), -11.0 * s)
		var half := 0.9 + 1.2 * sin(PI * s)
		back.append(middle - Vector2(half * 0.4, half))
		belly.append(middle + Vector2(half * 0.4, half))
		if step > 1 and step < STEPS - 1:
			PlaceParts.sliver(b, middle, middle - Vector2(0.9, half + 1.8), 1.0, gold.darkened(0.25))
	var under := belly.duplicate()
	under.reverse()
	b.poly(back + under, gold.darkened(0.06))
	for step: int in range(1, STEPS):
		b.wash(PackedVector2Array([back[step], back[step] + Vector2(0.5, 0), belly[step] + Vector2(0.5, 0), belly[step]]), gold.darkened(0.2))


static func _paint_blossom_tree(b: StageBrush, x: float, y: float, tall: float) -> void:
	var bark := b.light.lit(Color("7a5a5a"))
	var pink := b.light.lit(_BLOSSOM)
	b.poly(ShapeCanvas.smooth(PackedVector2Array([Vector2(x - 5, y + 1), Vector2(x - 1, y - tall * 0.3), Vector2(x - 6, y - tall * 0.62), Vector2(x + 1, y - tall * 0.62), Vector2(x + 5, y - tall * 0.3), Vector2(x + 5, y + 1)]), 4), bark)
	for heap: Vector3 in [Vector3(-0.3, -0.66, 0.2), Vector3(0.28, -0.62, 0.2), Vector3(-0.1, -0.88, 0.23), Vector3(0.2, -0.86, 0.18), Vector3(-0.02, -0.68, 0.22)]:
		var at := Vector2(x, y) + Vector2(heap.x, heap.y) * tall
		b.disc(at, heap.z * tall, pink.darkened(0.04))
		b.disc(at + Vector2(-0.05, -0.06) * tall, heap.z * tall * 0.66, pink.lightened(0.16))
	for index: int in 26:
		var at := Vector2(x, y - tall * 0.74) + Vector2.from_angle(b.dice.randf() * TAU) * Vector2(0.44, 0.3) * tall * b.dice.randf()
		b.disc(at, 1.3, pink.lightened(0.45))
