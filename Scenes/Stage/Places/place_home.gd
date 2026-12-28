extends StagePlace
## The room of a poor family: walls of mud and bamboo, the ancestors' shelf,
## a bamboo bed and a hearth.

const _WALL := Color("c39c68")
const _BAMBOO := Color("a8874f")
const _TIMBER := Color("6f4a30")


func paint_far(b: StageBrush) -> void:
	var wall := b.light.lit(_WALL).darkened(0.16)
	var timber := b.light.lit(_TIMBER)
	_fill(b, wall)
	for index: int in 60:
		var at := Vector2(b.dice.randf_range(-240, 240), b.dice.randf_range(-108, -10))
		b.oval(at, Vector2(b.dice.randf_range(6, 16), b.dice.randf_range(2, 5)), Color(wall.darkened(0.12) if index % 2 else wall.lightened(0.08), 0.45))
	# Where the mud has come off, the wattle shows.
	for hole: Vector2 in [Vector2(-34, -34), Vector2(112, -88), Vector2(-150, -30)]:
		b.oval(hole, Vector2(11, 7), wall.darkened(0.3))
		for bar: int in 5:
			b.quad(hole.x - 8.0 + bar * 3.7, hole.y - 5, 1.2, 10, b.light.lit(_BAMBOO).darkened(0.1))
	# Thatch on its rafters.
	var thatch := b.light.lit(Color("9c7a45")).darkened(0.35)
	_band(b, -330, 214, thatch)
	for index: int in 90:
		var x := -StageBrush.REACH + index * 7.4
		b.line(Vector2(x, -330), Vector2(x + 2, -117), thatch.darkened(0.14 * (index % 3)), 1.2)
	for index: int in 14:
		b.quad(-StageBrush.REACH + index * 48.0, -330, 4.0, 216, timber.darkened(0.3))
	_band(b, -118, 6, timber.darkened(0.1))
	for x: float in [-162.0, 66.0, 172.0]:
		PlaceParts.lattice(b, Rect2(x - 17, -78, 34, 30), 7, 2, b.light.lit(_BAMBOO).darkened(0.18), PlaceParts.get_window_light(b))
	_paint_ancestors(b, -8)


func paint_middle(b: StageBrush) -> void:
	var timber := b.light.lit(_TIMBER)
	for x: float in [-104.0, 38.0, 134.0, -210.0, 220.0]:
		b.quad(x - 3, -330, 6, 340, timber.darkened(0.06))
		b.quad(x + 0.8, -330, 2.2, 340, timber.darkened(0.2))
	# Maize and garlic, dried under the beam; a hat and a basket on the post.
	b.line(Vector2(-104, -108), Vector2(38, -108), b.light.lit(_BAMBOO), 1.6)
	for index: int in 9:
		var x := -92.0 + index * 6.0
		var is_maize := index < 5
		for piece: int in 3:
			b.oval(Vector2(x + (piece - 1) * 1.6, -101.0 + (piece % 2) * 2.4), Vector2(1.6, 4.2) if is_maize else Vector2(2.0, 2.2), b.light.lit(Color("dba53c") if is_maize else Color("ebe0cc")))
	_paint_hat(b, Vector2(38, -70), 11)
	_paint_hat(b, Vector2(-104, -62), 9)


func paint_near(b: StageBrush) -> void:
	_paint_bed(b, 98, FOOT)
	_paint_hearth(b, -86, FOOT)
	PlaceParts.jar(b, -124, FOOT + 1, 25, b.light.lit(Color("8a5638")), b.light.lit(_BAMBOO))
	PlaceParts.jar(b, -146, FOOT + 1, 18, b.light.lit(Color("7a4a34")), b.light.lit(_BAMBOO))
	PlaceParts.paint_beam(b, Vector2(52, -76), 30, -72)
	for x: float in [-176.0, 176.0]:
		b.quad(x - 4, -330, 8, 332, b.light.lit(_TIMBER))


func paint_ground(b: StageBrush) -> void:
	var earth := b.light.lit(Color("a07a52"))
	b.floor_plane(earth)
	for index: int in 90:
		var at := pick_spot(b)
		b.oval(at, Vector2(b.dice.randf_range(7, 18), 2.0) * StageBrush.get_size_at(at.y), Color(earth.darkened(0.12) if index % 2 else earth.lightened(0.07), 0.45))
	for index: int in 30:
		var at := pick_spot(b)
		PlaceParts.sliver(b, at, at + Vector2.from_angle(b.dice.randf_range(-0.5, 0.5)) * 6.0 * StageBrush.get_size_at(at.y), 0.45, earth.lerp(b.light.lit(Color("d6b56e")), 0.6))


func paint_roadside(b: StageBrush, half: float, side: float, turn: int) -> void:
	if turn % 2 == 0:
		b.quad(side * (half + 30.0) - 3.5, -330, 7, 331, b.light.lit(_TIMBER))
	elif turn == 1:
		PlaceParts.jar(b, side * (half + 24.0), 0.0, 24, b.light.lit(Color("8a5638")), b.light.lit(_BAMBOO))


func paint_from_above(b: StageBrush, aerial: StageAerial, at: Vector2, turn: int, _row: float) -> void:
	if turn == 0:
		aerial.paint_box(b, at, Vector2(28, 17), 13.0, b.light.lit(_BAMBOO).lightened(0.1))
	elif turn == 2:
		PlaceParts.jar(b, at.x, at.y, 17, b.light.lit(Color("8a5638")), b.light.lit(_BAMBOO))


func get_end_scale() -> float:
	return 0.55


static func _paint_ancestors(b: StageBrush, x: float) -> void:
	var timber := b.light.lit(_TIMBER)
	var red := b.light.lit(Color("a8402c"))
	b.quad(x - 25, -95, 50, 43, timber.darkened(0.2))
	b.quad(x - 22, -92, 44, 38, red.darkened(0.35))
	b.quad(x - 8, -88, 16, 21, b.light.lit(Color("d9b46a")).darkened(0.1))
	b.quad(x - 4, -85, 8, 14, red.darkened(0.1))
	b.quad(x - 29, -54, 58, 3.4, timber)
	for side: float in [-1.0, 1.0]:
		b.quad(x + side * 24.0 - 1.2, -51, 2.4, 14, timber.darkened(0.1))
		b.quad(x + side * 15.0 - 0.9, -62, 1.8, 8, b.light.lit(Color("c8402c")))
		PlaceParts.flame(b, Vector2(x + side * 15.0, -62), 1.8)
	b.poly(PackedVector2Array([Vector2(x - 4, -60), Vector2(x + 4, -60), Vector2(x + 2.8, -54), Vector2(x - 2.8, -54)]), b.light.lit(Color("d8d2c0")))
	for stick: float in [-1.4, 0.0, 1.4]:
		b.line(Vector2(x + stick, -60), Vector2(x + stick * 1.6, -68), red, 0.4)


static func _paint_hat(b: StageBrush, at: Vector2, half: float) -> void:
	var straw := b.light.lit(Color("dcc084"))
	b.poly(PackedVector2Array([at + Vector2(-half, half * 0.5), at + Vector2(0, -half * 0.5), at + Vector2(half, half * 0.5)]), straw)
	for ring: int in 3:
		var s := 0.35 + ring * 0.25
		b.line(at + Vector2(-half * s, half * (s - 0.5)), at + Vector2(half * s, half * (s - 0.5)), straw.darkened(0.14), 0.5)


static func _paint_bed(b: StageBrush, x: float, y: float) -> void:
	var bamboo := b.light.lit(_BAMBOO)
	for leg: float in [-34.0, -4.0, 31.0]:
		b.quad(x + leg, y - 16, 3, 17, bamboo.darkened(0.22))
	b.quad(x - 38, y - 19, 76, 4.4, bamboo)
	for slat: int in 18:
		b.quad(x - 38 + slat * 4.2, y - 19, 0.6, 4.4, bamboo.darkened(0.25))
	b.quad(x - 36, y - 20.4, 72, 1.8, b.light.lit(Color("d9c48c")))
	# A folded quilt and a pillow.
	b.poly(ShapeCanvas.smooth(PackedVector2Array([Vector2(x + 10, y - 20), Vector2(x + 11, y - 30), Vector2(x + 30, y - 31), Vector2(x + 32, y - 20)]), 4), b.light.lit(Color("8c4a48")))
	b.quad(x + 10.6, y - 26, 21, 1.4, b.light.lit(Color("d6a27a")))
	b.oval(Vector2(x - 27, y - 23), Vector2(8, 3.2), b.light.lit(Color("cfc4a8")))


static func _paint_hearth(b: StageBrush, x: float, y: float) -> void:
	var clay := b.light.lit(Color("7a4f3a"))
	for stone: float in [-9.0, 9.0]:
		b.oval(Vector2(x + stone, y - 3), Vector2(4.4, 5.0), clay)
	for log: float in [-1.0, 1.0]:
		b.line(Vector2(x - log * 12.0, y + 0.5), Vector2(x + log * 5.0, y - 3), b.light.lit(_TIMBER).darkened(0.25), 2.4)
	PlaceParts.flame(b, Vector2(x, y), 5.6)
	b.poly(ShapeCanvas.smooth(PackedVector2Array([Vector2(x - 11, y - 18), Vector2(x - 12, y - 11), Vector2(x - 6, y - 7), Vector2(x + 6, y - 7), Vector2(x + 12, y - 11), Vector2(x + 11, y - 18)]), 4), Color("3c3533"))
	b.quad(x - 12, y - 19.4, 24, 2.2, Color("4a4240"))
	for index: int in 4:
		b.blot(Vector2(x + 3.0 * sin(index * 1.7), y - 26.0 - index * 11.0), Vector2(5.0 + index * 2.6, 6.0 + index), Color(1, 1, 1, 0.13), true)
