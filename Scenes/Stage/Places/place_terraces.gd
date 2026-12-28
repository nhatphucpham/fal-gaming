extends StagePlace
## Rice terraces: steps of water and young rice down the hills, a hut on
## stilts.

const _RICE: Array[Color] = [Color("9bb850"), Color("7fa748"), Color("b7c05a")]


func paint_far(b: StageBrush) -> void:
	b.sky_disc()
	b.ridge(-22, 78, 40, 0.9, true, b.light.far.lerp(b.light.sky_low, 0.5))
	b.mist(-40, 14, 0.35)
	b.ridge(-14, 56, 34, 2.2, false, b.light.far)


func paint_middle(b: StageBrush) -> void:
	_paint_steps(b, 7, -62.0, -14.0, 54.0, 0.62, 1.4)
	b.mist(-34, 8, 0.25)


func paint_near(b: StageBrush) -> void:
	_paint_steps(b, 5, -36.0, -8.0, 74.0, 0.14, 3.7)
	_paint_hut(b, 74, -24)
	for spot: Vector2 in [Vector2(-104, -26), Vector2(-88, -20), Vector2(122, -22), Vector2(-168, -28), Vector2(180, -26)]:
		PlaceParts.palm(b, spot.x, spot.y, 42, 5, b.light.lit(Palette.WOOD), b.light.near.lerp(b.light.lit(Color("6f9a45")), 0.45))
	_paint_scarecrow(b, -44, -12)


func paint_ground(b: StageBrush) -> void:
	var grass := b.light.ground.lerp(b.light.lit(Color("93a552")), 0.55)
	b.floor_plane(grass)
	for index: int in 70:
		var at := pick_spot(b)
		b.oval(at, Vector2(12, 1.6) * StageBrush.get_size_at(at.y), Color(b.light.lit(Color("b59a62")), 0.35))
	b.stones(8, grass.darkened(0.2))
	b.grass(60, grass.lerp(b.light.near, 0.35))


func paint_roadside(b: StageBrush, half: float, side: float, turn: int) -> void:
	# Rice in rows up to the road.
	var color := b.light.lit(_RICE[turn % _RICE.size()]).lerp(b.light.near, 0.12)
	for index: int in 12:
		_paint_rice(b, Vector2(side * (half + 8.0 + index * 12.0 + b.dice.randf_range(-2, 2)), 0), 8.0, color)
	if turn == 0:
		_paint_scarecrow(b, side * (half + 46.0), 0.0)
	elif turn == 2:
		PlaceParts.palm(b, side * (half + 96.0), 0.0, 76, 10.0 * side, b.light.lit(Palette.WOOD), b.light.near.lerp(b.light.lit(Color("6f9a45")), 0.45))


func paint_from_above(b: StageBrush, aerial: StageAerial, at: Vector2, turn: int, _row: float) -> void:
	if turn == 3:
		aerial.paint_tree(b, at, b.dice.randf_range(26, 40))
	else:
		aerial.paint_field(b, at)


# Terraces from `top` down to `low`, each a rim of rice over water that
# mirrors the sky; `haze` as pale as the hills behind.
static func _paint_steps(b: StageBrush, count: int, top: float, low: float, stride: float, haze: float, phase: float) -> void:
	const STEP: float = 4.0
	for index: int in count:
		var s := index / float(count - 1)
		var base := lerpf(top, low, s)
		var rice := b.light.lit(_RICE[index % _RICE.size()]).lerp(b.light.mid, haze)
		var water := b.light.sky_low.lerp(rice, 0.35)
		var edge := PackedVector2Array()
		var x := -StageBrush.REACH
		while x <= StageBrush.REACH:
			edge.append(Vector2(x, base - 11.0 * (1.0 - s * 0.6) * sin(x / stride + phase + index * 0.35) - 3.0 * sin(x / stride * 2.7 + index)))
			x += STEP
		var close := PackedVector2Array([Vector2(StageBrush.REACH, 90), Vector2(-StageBrush.REACH, 90)])
		b.poly(edge + close, rice.lightened(0.12))
		b.poly(_move(edge, 1.6) + close, water if index % 2 == 0 else rice)
		b.poly(_move(edge, 5.0) + close, rice.darkened(0.12))


static func _move(points: PackedVector2Array, down: float) -> PackedVector2Array:
	return Transform2D(0.0, Vector2(0, down)) * points


static func _paint_rice(b: StageBrush, root: Vector2, size: float, color: Color) -> void:
	for blade: int in 5:
		var tip := root + Vector2((blade - 2) * 0.34, -1.0 + 0.12 * absf(blade - 2)) * size
		b.poly(PackedVector2Array([root + Vector2(-0.5, 0), root + Vector2(0.5, 0), tip]), color.lightened(0.05 * (blade % 3)))


static func _paint_hut(b: StageBrush, x: float, y: float) -> void:
	var wood := b.light.lit(Palette.WOOD)
	var straw := b.light.lit(Color("b7965a"))
	for post: float in [-15.0, -5.0, 5.0, 15.0]:
		b.quad(x + post - 0.9, y - 14, 1.8, 16, wood.darkened(0.2))
	b.quad(x - 18, y - 15, 36, 2.4, wood)
	b.quad(x - 16, y - 31, 32, 16, straw.darkened(0.18))
	b.quad(x - 4, y - 28, 8, 13, b.light.near.darkened(0.3))
	b.quad(x + 7, y - 26, 6, 6, Color("ffcf7a") if b.light.stars > 0.2 else b.light.near.darkened(0.1))
	b.poly(PackedVector2Array([Vector2(x - 23, y - 28), Vector2(x - 12, y - 49), Vector2(x + 12, y - 49), Vector2(x + 23, y - 28)]), straw)
	for index: int in 9:
		b.line(Vector2(x - 10.0 + index * 2.5, y - 48), Vector2(x - 19.0 + index * 4.8, y - 29), straw.darkened(0.14), 0.6)
	b.line(Vector2(x - 20, y + 2), Vector2(x - 13, y - 14), wood, 1.2)


static func _paint_scarecrow(b: StageBrush, x: float, y: float) -> void:
	var wood := b.light.lit(Palette.WOOD)
	b.quad(x - 0.8, y - 30, 1.6, 34, wood)
	b.line(Vector2(x - 12, y - 21), Vector2(x + 12, y - 23), wood, 1.2)
	b.poly(PackedVector2Array([Vector2(x - 11, y - 23), Vector2(x + 11, y - 25), Vector2(x + 10, y - 17), Vector2(x + 5, y - 17), Vector2(x + 6, y - 8), Vector2(x - 6, y - 8), Vector2(x - 5, y - 16), Vector2(x - 11, y - 15)]), b.light.lit(Color("7f6a72")))
	b.disc(Vector2(x, y - 28), 3.2, b.light.lit(Color("d3b271")))
	b.poly(PackedVector2Array([Vector2(x - 8, y - 29), Vector2(x, y - 37), Vector2(x + 8, y - 29)]), b.light.lit(Color("cbb07a")))
