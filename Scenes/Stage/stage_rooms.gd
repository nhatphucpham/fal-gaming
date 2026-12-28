class_name StageRooms
extends RefCounted
## Paints the insides of small buildings for StagePlaces, StageAvenue and
## StageAerial: the main hall of a village temple and a tent of cloth on
## bamboo poles.

const _TIMBER := Color("6e3f2a")
const _PLASTER := Color("b79a6c")
const _LACQUER := Color("a23a2a")
const _GILT := Color("d8ab52")
const _BRICK := Color("a5613f")
const _CANVAS := Color("c9ab78")
const _BAMBOO := Color("a88a4e")


# --- Temple ---

## A plastered wall with lattice doors that let the day in, and beams above.
static func paint_temple_far(b: StageBrush) -> void:
	var wall := b.light.lit(_PLASTER).darkened(0.28)
	var timber := b.light.lit(_TIMBER)
	b.quad(-StageBrush.REACH, -330, StageBrush.REACH * 2, 640, wall)
	b.quad(-StageBrush.REACH, -330, StageBrush.REACH * 2, 216, timber.darkened(0.42))
	for index: int in 12:
		b.quad(-StageBrush.REACH, -322 + index * 17.0, StageBrush.REACH * 2, 3.0, timber.darkened(0.55))
	b.quad(-StageBrush.REACH, -118, StageBrush.REACH * 2, 9, timber.darkened(0.12))
	b.quad(-StageBrush.REACH, -106, StageBrush.REACH * 2, 1.6, b.light.lit(_GILT).darkened(0.2))
	for x: float in [-150.0, -96.0, 96.0, 150.0]:
		_paint_lattice(b, x)
	_paint_shrine(b)


static func paint_temple_middle(b: StageBrush) -> void:
	for x: float in [-128.0, -68.0, 68.0, 128.0]:
		_paint_pillar(b, x, 7.0, 0.22)
	# Long banners of cloth beside the shrine.
	for side: float in [-1.0, 1.0]:
		var x := side * 48.0
		var cloth := b.light.lit(Color("b5402c")).darkened(0.12)
		b.poly(PackedVector2Array([Vector2(x - 6, -112), Vector2(x + 6, -112), Vector2(x + 6, -46), Vector2(x, -39), Vector2(x - 6, -46)]), cloth)
		b.quad(x - 6, -112, 12, 5, b.light.lit(_GILT))
		for row: int in 4:
			b.disc(Vector2(x, -98 + row * 13.0), 2.7, b.light.lit(_GILT).darkened(0.1))


static func paint_temple_near(b: StageBrush) -> void:
	for x: float in [-172.0, 172.0]:
		_paint_pillar(b, x, 10.0, 0.0)
	for x: float in [-108.0, 108.0]:
		b.lantern(x, -92)
	# Light that falls through the doors on the left.
	if b.light.stars < 0.5:
		b.wash(PackedVector2Array([Vector2(-150, -104), Vector2(-122, -104), Vector2(-46, 40), Vector2(-112, 40)]), Color(b.light.disc, 0.1))
		b.wash(PackedVector2Array([Vector2(-104, -104), Vector2(-84, -104), Vector2(6, 40), Vector2(-38, 40)]), Color(b.light.disc, 0.08))


static func paint_temple_ground(b: StageBrush) -> void:
	var brick := b.light.lit(_BRICK)
	b.floor_plane(brick)
	b.quad(-StageBrush.REACH, -10.5, StageBrush.REACH * 2, 2.4, b.light.lit(_TIMBER).darkened(0.25))
	var y := -8.0
	var deep := 4.6
	for row: int in 9:
		b.line(Vector2(-StageBrush.REACH, y), Vector2(StageBrush.REACH, y), brick.darkened(0.24), 0.45)
		for index: int in 34:
			# The joints spread towards us.
			var x := (index - 17 + 0.5 * (row % 2)) * 18.0
			b.line(Vector2(x * (1.0 + y * 0.004), y), Vector2(x * (1.0 + (y + deep) * 0.004), y + deep), brick.darkened(0.2), 0.4)
			if (index * 7 + row * 5) % 9 == 0:
				b.quad(x * (1.0 + y * 0.004) + 0.4, y + 0.4, 17.0, deep - 0.8, Color(brick.darkened(0.16), 0.5))
		y += deep
		deep *= 1.28


static func paint_pillar(b: StageBrush, x: float) -> void:
	_paint_pillar(b, x, 9.0, 0.0)


# Panels of crossed bars, bright from outside.
static func _paint_lattice(b: StageBrush, x: float) -> void:
	const HALF: float = 21.0
	const HIGH: float = 96.0
	const LOW: float = 34.0
	var timber := b.light.lit(_TIMBER)
	b.quad(x - HALF - 3, -HIGH - 3, HALF * 2 + 6, HIGH + 3, timber.darkened(0.1))
	b.quad(x - HALF, -HIGH, HALF * 2, HIGH - LOW, b.light.sky_low.lerp(Color("fff1c9"), 0.4) if b.light.stars < 0.5 else b.light.sky_low.darkened(0.2))
	for bar: int in 8:
		var at := x - HALF + bar * HALF * 2.0 / 7.0
		b.line(Vector2(at, -HIGH), Vector2(at, -LOW), timber, 1.1)
	for bar: int in 11:
		var y := lerpf(-HIGH, -LOW, bar / 10.0)
		b.line(Vector2(x - HALF, y), Vector2(x + HALF, y), timber, 1.0)
	b.quad(x - 1.6, -HIGH, 3.2, HIGH, timber.darkened(0.18))
	for side: float in [-1.0, 1.0]:
		b.quad(x + side * HALF * 0.52 - 7.6, -LOW + 5, 15.2, LOW - 13, timber.darkened(0.24))


# The back of the hall: a gilt niche with whoever is worshipped there in its
# shadow.
static func _paint_shrine(b: StageBrush) -> void:
	var gilt := b.light.lit(_GILT)
	var lacquer := b.light.lit(_LACQUER)
	b.quad(-54, -110, 108, 112, lacquer.darkened(0.35))
	b.quad(-46, -104, 92, 104, lacquer.darkened(0.66))
	for ring: int in 6:
		b.oval(Vector2(0, -66), Vector2(34, 40) * (1.0 - ring * 0.13), Color(1.0, 0.72, 0.34, 0.045))
	b.disc(Vector2(0, -76), 19, gilt.darkened(0.42))
	b.disc(Vector2(0, -76), 16.4, lacquer.darkened(0.5))
	# A seated king in armour, dark against it.
	var figure := gilt.darkened(0.3)
	b.poly(PackedVector2Array([Vector2(-21, -30), Vector2(-18, -52), Vector2(-9, -62), Vector2(9, -62), Vector2(18, -52), Vector2(21, -30)]), figure)
	b.poly(PackedVector2Array([Vector2(-25, -22), Vector2(-20, -38), Vector2(20, -38), Vector2(25, -22)]), figure.darkened(0.14))
	b.oval(Vector2(0, -70), Vector2(6.4, 8.2), figure.lightened(0.08))
	b.poly(PackedVector2Array([Vector2(-8, -75), Vector2(-10, -83), Vector2(-4, -80), Vector2(0, -88), Vector2(4, -80), Vector2(10, -83), Vector2(8, -75)]), gilt.darkened(0.1))
	b.poly(PackedVector2Array([Vector2(-3, -63), Vector2(3, -63), Vector2(0, -52)]), figure.darkened(0.5))
	b.quad(-12, -46, 24, 2.4, gilt.darkened(0.12))
	b.quad(-34, -23, 68, 7, gilt.darkened(0.28))
	b.quad(-40, -16, 80, 18, lacquer.darkened(0.44))
	# Carved frame and a cloth over the top.
	for side: float in [-1.0, 1.0]:
		b.quad(side * 50.0 - 4, -112, 8, 114, gilt.darkened(0.2))
		for bead: int in 9:
			b.disc(Vector2(side * 50.0, -104 + bead * 12.0), 2.2, gilt.lightened(0.1))
	b.quad(-60, -118, 120, 10, gilt.darkened(0.12))
	for fold: int in 9:
		b.disc(Vector2(-44 + fold * 11.0, -107), 6.2, b.light.lit(Color("c0482f")).darkened(0.08 * (fold % 2)))
	b.quad(-52, -112, 104, 5, b.light.lit(Color("c0482f")))


static func _paint_pillar(b: StageBrush, x: float, half: float, haze: float) -> void:
	var wood := b.light.lit(_LACQUER).darkened(haze)
	b.quad(x - half, -330, half * 2.0, 332, wood)
	b.quad(x + half * 0.3, -330, half * 0.7, 332, wood.darkened(0.2))
	b.quad(x - half * 0.7, -330, half * 0.35, 326, wood.lightened(0.08))
	b.quad(x - half * 1.3, -7, half * 2.6, 9, b.light.lit(StageProps.STONE).darkened(haze))
	b.quad(x - half, -106, half * 2.0, 3.0, b.light.lit(_GILT).darkened(haze))


# --- Tent ---

## Inside: cloth that comes down from the ridge to both sides, and a flap
## through which the night is seen.
static func paint_tent_far(b: StageBrush) -> void:
	const RIDGE: float = -128.0
	var cloth := b.light.lit(_CANVAS)
	b.quad(-StageBrush.REACH, -330, StageBrush.REACH * 2, 640, cloth.darkened(0.42))
	# The back wall under the slope of the roof.
	b.poly(PackedVector2Array([Vector2(0, RIDGE), Vector2(190, 6), Vector2(-190, 6)]), cloth.darkened(0.2))
	for ring: int in 7:
		b.oval(Vector2(-14, -8), Vector2(118, 74) * (1.0 - ring * 0.12), Color(1.0, 0.68, 0.32, 0.034))
	for seam: int in 9:
		var x := -152.0 + seam * 38.0
		b.line(Vector2(x * 0.08, RIDGE + absf(x) * 0.02), Vector2(x, 6), cloth.darkened(0.32), 0.7)
	for seam: int in 11:
		for side: float in [-1.0, 1.0]:
			b.line(Vector2(side * seam * 3.0, RIDGE - seam * 9.0), Vector2(side * (196.0 + seam * 22.0), 6.0 - seam * 9.0), cloth.darkened(0.52), 0.8)
	# Patches, a rope to dry things on and what hangs there.
	b.poly(PackedVector2Array([Vector2(-74, -44), Vector2(-56, -46), Vector2(-55, -29), Vector2(-73, -28)]), cloth.darkened(0.06))
	for stitch: int in 6:
		b.line(Vector2(-73 + stitch * 3.2, -45), Vector2(-71.4 + stitch * 3.2, -45.2), cloth.darkened(0.45), 0.5)


static func paint_tent_middle(b: StageBrush) -> void:
	var pole := b.light.lit(_BAMBOO)
	_paint_flap(b)
	b.line(Vector2(-104, -62), Vector2(52, -70), pole.darkened(0.3), 0.6)
	var rag := b.light.lit(Color("7f8fa0"))
	b.poly(PackedVector2Array([Vector2(-66, -64), Vector2(-42, -65), Vector2(-43, -41), Vector2(-54, -38), Vector2(-65, -42)]), rag)
	b.poly(PackedVector2Array([Vector2(-54, -64.6), Vector2(-42, -65), Vector2(-43, -41), Vector2(-54, -38)]), rag.darkened(0.12))
	for x: float in [-22.0, -14.0, -6.0]:
		for leaf: int in 4:
			b.oval(Vector2(x + (leaf - 1.5) * 1.8, -59 + leaf % 2 * 3.0), Vector2(1.4, 5.0), b.light.lit(Color("7e8c58")).darkened(0.05 * leaf))


static func paint_tent_near(b: StageBrush) -> void:
	for pole: Array in [[Vector2(-132, 4), Vector2(-14, -150)], [Vector2(-108, 6), Vector2(14, -156)]]:
		_paint_pole(b, pole[0], pole[1], 2.0)
	_paint_pole(b, Vector2(-160, -118), Vector2(170, -128), 2.4)
	# A pack and a water gourd against the cloth.
	var cloth := b.light.lit(Color("8a7a58"))
	b.oval(Vector2(-92, -9), Vector2(15, 12), cloth)
	b.oval(Vector2(-95, -12), Vector2(9, 7), cloth.lightened(0.07))
	b.line(Vector2(-105, -13), Vector2(-79, -14), cloth.darkened(0.35), 1.2)
	var gourd := b.light.lit(Color("b8863e"))
	b.oval(Vector2(-71, -5), Vector2(6, 6.6), gourd)
	b.oval(Vector2(-71, -13.6), Vector2(3.4, 4), gourd.lightened(0.05))
	b.quad(-72, -19.4, 2, 3, b.light.lit(_TIMBER))


static func paint_tent_ground(b: StageBrush) -> void:
	var soil := b.light.ground.lerp(b.light.lit(Color("9a7650")), 0.6)
	b.floor_plane(soil, -7.0)
	for index: int in 120:
		var at := Vector2(b.dice.randf_range(-190, 190), b.dice.randf_range(-5, 46))
		b.line(at, at + Vector2.from_angle(b.dice.randf_range(-0.5, 0.5)) * b.dice.randf_range(4, 10), b.light.lit(Color("c4a662")).darkened(b.dice.randf() * 0.25), 0.55)
	b.stones(9, soil.darkened(0.14))


# Tied back on one side: sky, moon and a hill outside.
static func _paint_flap(b: StageBrush) -> void:
	var cloth := b.light.lit(_CANVAS)
	var opening := PackedVector2Array([Vector2(86, -84), Vector2(118, -62), Vector2(134, 8), Vector2(70, 8), Vector2(74, -40)])
	b.poly(opening, b.light.sky_low.lerp(b.light.sky_top, 0.45))
	b.disc(Vector2(101, -50), 6.4, b.light.disc)
	b.poly(PackedVector2Array([Vector2(71.6, -14), Vector2(92, -25), Vector2(112, -15), Vector2(129, -20), Vector2(134, 8), Vector2(70, 8)]), b.light.mid)
	b.poly(PackedVector2Array([Vector2(70, -4), Vector2(132, -6), Vector2(134, 8), Vector2(70, 8)]), b.light.near)
	b.poly(PackedVector2Array([Vector2(84, -88), Vector2(91, -84), Vector2(82, -48), Vector2(73, -24), Vector2(66, 8), Vector2(58, 8), Vector2(66, -36)]), cloth.darkened(0.08))
	b.poly(PackedVector2Array([Vector2(116, -66), Vector2(124, -62), Vector2(142, 8), Vector2(131, 8)]), cloth.darkened(0.3))
	b.line(Vector2(70, -26), Vector2(78, -30), b.light.lit(Color("8c5a3a")), 1.4)


static func _paint_pole(b: StageBrush, from: Vector2, to: Vector2, width: float) -> void:
	var pole := b.light.lit(_BAMBOO)
	b.line(from, to, pole.darkened(0.16), width * 1.5)
	b.line(from + Vector2(-width * 0.25, 0), to + Vector2(-width * 0.25, 0), pole, width * 0.7)
	for joint: int in 9:
		var at := from.lerp(to, (joint + 0.5) / 9.0)
		var aside := (to - from).normalized().orthogonal() * width * 0.95
		b.line(at - aside, at + aside, pole.darkened(0.4), 0.8)


## The posts of a tent, for a road that leads through it.
static func paint_tent_post(b: StageBrush, x: float) -> void:
	_paint_pole(b, Vector2(x, 0), Vector2(x * 0.72, -140), 2.0)
