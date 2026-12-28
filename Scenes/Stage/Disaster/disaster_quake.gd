class_name DisasterQuake
extends DisasterPainter
## An earthquake: the picture trembles, the ground opens, houses lean and
## some fall, and dust hangs in the air afterwards. It ends by itself; what
## it broke stays broken.

const _DUST := Color("b9a58c")
const _DEEP := Color("1a1214")


func get_layers() -> Array[Layer]:
	return [Layer.NEAR, Layer.GROUND, Layer.ROW_FRONT, Layer.OVER]


func get_sway(d: StageDisaster) -> Vector2:
	const STRENGTH: float = 0.0042
	return rumble(d.time, STRENGTH * _get_force(d))


func needs_houses() -> bool:
	return true


func change_houses(d: StageDisaster, houses: Array[StageHouses.House]) -> void:
	for house: StageHouses.House in houses:
		var force := _get_force(d)
		var rest := (FxPen.rnd(house.index + 21.0 + d.seed) - 0.5) * 11.0 * d.part(0.1, 0.9)
		house.lean += rest + force * 1.3 * sin(d.time * 13.0 + house.index * 2.0)
		if _falls(d, house.index):
			house.fallen = maxf(house.fallen, FxPen.ease_in(_get_fall(d, house.index)))


func paint(pen: FxPen, d: StageDisaster, layer: Layer) -> void:
	if not d.has_begun():
		return
	match layer:
		Layer.NEAR:
			_paint_house_dust(pen, d)
		Layer.GROUND:
			_paint_cracks(pen, d)
		Layer.ROW_FRONT:
			_paint_pebbles(pen, d)
		Layer.OVER:
			_paint_air(pen, d)


func _get_force(d: StageDisaster) -> float:
	if not d.has_begun():
		return 0.0
	# A first tremor, the great shake, and away.
	return (0.3 * d.part(0.0, 0.04) + 0.7 * d.part(0.1, 0.25)) * (1.0 - smoothstep(0.72, 1.0, d.time / d.seconds)) * (1.0 - d.get_calm())


func _falls(d: StageDisaster, index: int) -> bool:
	return index == StageHouses.MIDDLE_INDEX or posmod(index + int(d.seed), 4) in [0, 2]


func _get_fall(d: StageDisaster, index: int) -> float:
	var at := 0.34 + 0.24 * FxPen.rnd(index + 5.0)
	return d.part(at, at + 0.09)


func _paint_house_dust(pen: FxPen, d: StageDisaster) -> void:
	var color := d.light.lit(_DUST)
	for house: StageHouses.House in d.houses:
		if not _falls(d, house.index):
			continue
		var age := (d.time / d.seconds - 0.34 - 0.24 * FxPen.rnd(house.index + 5.0)) * d.seconds
		if age <= 0.3 or age > 9.0:
			continue
		for index: int in 14:
			var n := index + house.index * 40.0
			var way := Vector2((FxPen.rnd(n) - 0.5) * 96.0, -FxPen.rnd(n + 7.0) * 46.0) * FxPen.out((age - 0.3) / 2.4)
			billow(pen, Vector2(house.x, -6) + way + Vector2(age * 2.0, -age * 1.5), 9.0 + 17.0 * FxPen.out(age / 3.0), color, 0.75 * minf(1.0, (age - 0.3) * 4.0) * (1.0 - smoothstep(2.0, 9.0, age)))


# The ground is seen from above: what is nearer is wider.
func _paint_cracks(pen: FxPen, d: StageDisaster) -> void:
	var open := smoothstep(0.15, 0.7, d.time / d.seconds)
	if open <= 0.0:
		return
	var wide := d.reach * 1.25
	_paint_crack(pen, d, Vector2(-wide * d.side, 15), Vector2(wide * d.side, 47), 4.6, open, 3.0)
	_paint_crack(pen, d, Vector2(wide * 0.1 * d.side, 30), Vector2(-wide * 0.55 * d.side, 86), 3.4, clampf(open * 1.6 - 0.6, 0.0, 1.0), 11.0)
	_paint_crack(pen, d, Vector2(wide * 0.15 * d.side, -21), Vector2(wide * 0.9 * d.side, -8), 1.2, open, 19.0)
	_paint_crack(pen, d, Vector2(wide * 0.42 * d.side, 37), Vector2(wide * 0.75 * d.side, 78), 2.4, clampf(open * 1.8 - 0.8, 0.0, 1.0), 27.0)


func _paint_crack(pen: FxPen, d: StageDisaster, from: Vector2, to: Vector2, widest: float, open: float, seed: float) -> void:
	if open <= 0.01:
		return
	var points := FxPen.jagged(from, to, seed + d.seed * 5.0, 15.0, 4)
	var shown := maxi(ceili((points.size() - 1) * open), 1)
	var top := PackedVector2Array()
	var bottom := PackedVector2Array()
	for index: int in shown + 1:
		var s := float(index) / shown
		var half := widest * open * (0.35 + 0.65 * FxPen.rnd(seed + index)) * minf(1.0, minf(s, 1.0 - s) * 5.0) / 2.0
		top.append(points[index] - Vector2(0, half))
		bottom.append(points[index] + Vector2(0, half))
	var ground := d.light.ground
	# The lip that has sunk, its wall, and the dark below.
	pen.strip(_moved(top, -0.7), _moved(bottom, 0.9), ground.darkened(0.3))
	pen.strip(top, bottom, d.light.lit(Color("5b4133")).darkened(0.2))
	pen.strip(_between(top, bottom, 0.38), bottom, d.light.lit(_DEEP))


static func _moved(points: PackedVector2Array, by: float) -> PackedVector2Array:
	return Transform2D(0.0, Vector2(0, by)) * points


static func _between(one: PackedVector2Array, other: PackedVector2Array, share: float) -> PackedVector2Array:
	var middle := PackedVector2Array()
	for index: int in one.size():
		middle.append(one[index].lerp(other[index], share))
	return middle


# Small stones hop on the ground.
func _paint_pebbles(pen: FxPen, d: StageDisaster) -> void:
	var force := _get_force(d)
	var color := d.light.ground.darkened(0.35)
	for index: int in 30:
		var hop := absf(sin(d.time * (8.0 + 5.0 * FxPen.rnd(index)) + index)) * force * (2.0 + 4.0 * FxPen.rnd(index + 3.0))
		var y := lerpf(-8.0, 60.0, pow(FxPen.rnd(index + 50.0), 1.5))
		var spot := Vector2((FxPen.rnd(index + 9.0) - 0.5) * 2.4 * d.reach, y)
		var half := (0.5 + 0.9 * FxPen.rnd(index + 13.0)) * (1.0 + y / 40.0) * d.part(0.05, 0.3)
		pen.oval(spot + Vector2(0, half * 0.5), Vector2(half, half * 0.35), Color(0, 0, 0.05, 0.2))
		pen.oval(spot - Vector2(0, hop), Vector2(half, half * 0.72), color)


func _paint_air(pen: FxPen, d: StageDisaster) -> void:
	var dust := d.light.lit(_DUST)
	var thick := d.part(0.25, 0.75) * (1.0 - 0.6 * FxPen.part(d.time - d.seconds, 0.0, 8.0))
	veil(pen, d.frame, Color(dust, 0.05 * thick), Color(dust, 0.3 * thick))
