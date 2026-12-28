class_name DisasterFire
extends DisasterPainter
## Houses on fire: one catches from the next, flames climb from doors and
## windows to the roof, the smoke darkens the sky and in the end the roofs
## come down. Where a place has no houses, its background burns.

## Of its growth: how long after its neighbour a house catches, and how
## long it then takes.
const CATCHES: float = 0.14
const TAKES: float = 0.45
const _GLOW := Color("ff8a35")
const _SMOKE := Color("4a4148")


func get_layers() -> Array[Layer]:
	return [Layer.MID, Layer.NEAR, Layer.GROUND, Layer.FRONT, Layer.OVER]


func needs_houses() -> bool:
	return true


func change_houses(d: StageDisaster, houses: Array[StageHouses.House]) -> void:
	for house: StageHouses.House in houses:
		var age := _get_age(d, house.index)
		house.burnt = maxf(house.burnt, smoothstep(0.3, 2.6, age))
		house.fallen = maxf(house.fallen, FxPen.ease_in(FxPen.part(age, 2.5 + 0.7 * FxPen.rnd(house.index + 3), 2.8 + 0.7 * FxPen.rnd(house.index + 3))))


func get_tint(d: StageDisaster) -> Color:
	var warm := _get_heat(d) * (0.85 + 0.15 * sin(d.time * 9.0) * sin(d.time * 5.3))
	return Color.WHITE.lerp(Color(1.04, 0.9, 0.78), warm * 0.8)


func paint(pen: FxPen, d: StageDisaster, layer: Layer) -> void:
	if not d.has_begun():
		return
	match layer:
		Layer.MID:
			_paint_smoke(pen, d)
		Layer.NEAR:
			_paint_flames(pen, d)
		Layer.GROUND:
			for spot: Vector2 in _get_spots(d):
				pen.glow(Vector2(spot.x, HORIZON + 9.0), 95.0, _GLOW, 0.4 * _get_burning(d, int(spot.y)), 0.2)
		Layer.FRONT:
			pen.embers(Vector2(0, 10), int(26 * _get_heat(d)), Vector2(d.reach * 2.2, 150), d.time * 0.45, FxPalette.get_set(&"fire"), 1.1)
		Layer.OVER:
			var heat := _get_heat(d) * (0.9 + 0.1 * sin(d.time * 7.0))
			veil(pen, d.frame, Color(_SMOKE, 0.42 * _get_smoke(d)), Color(_GLOW, 0.13 * heat))


# How far each house is: 0 as it catches, 1 all ablaze, then on.
func _get_age(d: StageDisaster, index: int) -> float:
	# When each catches: the one in plain sight first, then towards the side
	# it comes from, or from that side if the script names it.
	const FROM_MIDDLE: Array[int] = [4, 2, 1, 3, 0]
	const FROM_SIDE: Array[int] = [4, 3, 0, 1, 2]
	const MIRRORED: Array[int] = [3, 2, 1, 0, 4]
	var turn := (FROM_SIDE if d.is_side_asked else FROM_MIDDLE)[index if d.side > 0.0 else MIRRORED[index]]
	return (d.time / d.seconds - turn * CATCHES) / TAKES


func _get_burning(d: StageDisaster, index: int) -> float:
	var age := _get_age(d, index)
	# Little is left to burn once the roof is down.
	return smoothstep(0.0, 1.0, age) * (1.0 - 0.45 * smoothstep(3.2, 4.5, age)) * (1.0 - smoothstep(0.0, 0.8, d.get_calm()))


func _get_heat(d: StageDisaster) -> float:
	return d.get_grown() * (1.0 - d.get_calm())


func _get_smoke(d: StageDisaster) -> float:
	return smoothstep(0.1, 1.0, d.get_grown()) * (1.0 - 0.7 * d.get_calm())


# x and index of what burns.
func _get_spots(d: StageDisaster) -> PackedVector2Array:
	var spots := PackedVector2Array()
	for house: StageHouses.House in d.houses:
		spots.append(Vector2(house.x, house.index))
	if d.houses.is_empty():
		for index: int in 4:
			spots.append(Vector2([-128.0, -72.0, 74.0, 134.0][index], index))
	return spots


func _paint_smoke(pen: FxPen, d: StageDisaster) -> void:
	const PUFFS: int = 15
	const TALL: float = 210.0
	var color := d.light.lit(_SMOKE)
	for spot: Vector2 in _get_spots(d):
		var age := _get_age(d, int(spot.y))
		var strength := smoothstep(0.0, 0.7, age) * (1.0 - 0.65 * d.get_calm())
		if strength <= 0.0:
			continue
		for index: int in PUFFS:
			var turn := d.time * 0.085 + float(index) / PUFFS
			var s := fposmod(turn, 1.0)
			# The column is only as tall as it has had time to climb.
			if s > age * TAKES * d.seconds * 0.085 + 0.08:
				continue
			var n := index + int(spot.y) * 31 + floorf(turn) * 7.0
			var center := Vector2(spot.x * 0.9 + (FxPen.rnd(n) - 0.5) * (22.0 + 40.0 * s) + 46.0 * s * s, -40.0 - TALL * s)
			var radius := (12.0 + 34.0 * sqrt(s)) * (0.75 + 0.5 * FxPen.rnd(n + 9.0))
			# Lit from below by the fire.
			billow(pen, center, radius, color.lerp(_GLOW, 0.4 * (1.0 - smoothstep(0.0, 0.3, s)) * _get_burning(d, int(spot.y))), strength * 0.85 * minf(1.0, s * 9.0) * (1.0 - smoothstep(0.55, 1.0, s)))


func _paint_flames(pen: FxPen, d: StageDisaster) -> void:
	var colors := FxPalette.get_set(&"fire")
	var t := d.time
	for spot: Vector2 in _get_spots(d):
		var index := int(spot.y)
		var burning := _get_burning(d, index)
		if burning <= 0.01:
			continue
		var age := _get_age(d, index)
		pen.glow(Vector2(spot.x, -34), 78.0 * (0.94 + 0.06 * sin(t * 8.0 + index)), _GLOW, 0.5 * burning)
		if d.houses.is_empty():
			_paint_row(pen, t, Vector2(spot.x - 22.0, 0), Vector2(spot.x + 22.0, 0), 7, 46.0 * burning, colors, index * 17.0)
			continue
		var house := d.houses[index]
		# The door and the window first, then the roof from end to end.
		var opening := smoothstep(0.0, 0.35, age) * burning * (1.0 - house.fallen)
		_paint_row(pen, t, StageHouses.place(house, -5, -9), StageHouses.place(house, 5, -9), 3, 26.0 * opening, colors, index * 17.0 + 5.0)
		_paint_row(pen, t, StageHouses.place(house, 13, -20), StageHouses.place(house, 19, -20), 2, 18.0 * opening, colors, index * 17.0 + 9.0)
		_paint_roof_fire(pen, t, house, smoothstep(0.25, 1.0, age), 40.0 * burning * (1.0 - 0.25 * house.fallen), colors)
		pen.embers(Vector2(spot.x, -46), int(14 * burning), Vector2(66, 110), t * 0.8 + index, colors, 0.9)
		var crash := FxPen.part(house.fallen, 0.5, 1.0)
		if crash > 0.0 and age < 4.2:
			_paint_sparks(pen, Vector2(spot.x, -18), FxPen.part(age, 2.7, 4.2), index, colors)


# It breaks out of the thatch here and there, spreading from the ridge, and
# stands highest in the middle.
func _paint_roof_fire(pen: FxPen, t: float, house: StageHouses.House, wide: float, tall: float, colors: PackedColorArray) -> void:
	const SEATS: int = 9
	for index: int in SEATS:
		var n := index + house.index * 17.0
		# Up the slope first, for the nearer ones to stand before them.
		var low := float(index) / (SEATS - 1)
		var x := (fposmod(index * 0.618 + 0.2 * FxPen.rnd(n), 1.0) - 0.5) * 2.0 * lerpf(15.0, 31.0, low)
		var seat := StageHouses.place(house, x * wide, lerpf(-55.0, -36.0, low), true)
		var own := smoothstep(0.0, 0.35, wide - 0.6 * low) * (0.45 + 0.6 * FxPen.rnd(n + 4.0)) * (1.25 - 0.55 * low - absf(x) / 90.0)
		_paint_row(pen, t, seat - Vector2(4, 0), seat + Vector2(4, 0), 2 + index % 2, tall * own, colors, n)


# A row of tongues between two points, never two alike.
func _paint_row(pen: FxPen, t: float, from: Vector2, to: Vector2, count: int, tall: float, colors: PackedColorArray, seed: float) -> void:
	if tall < 1.5:
		return
	var tongues: Array[PackedFloat32Array] = []
	var y := (from.y + to.y) / 2.0
	for index: int in count:
		var s := (index + 0.5 + 0.5 * (FxPen.rnd(seed + index) - 0.5)) / count
		var own := 0.55 + 0.75 * FxPen.rnd(seed + index * 3.0 + 1.0)
		var beat := 1.0 + 0.2 * sin(t * (5.0 + 2.0 * FxPen.rnd(seed + index)) + index * 2.1 + seed) + 0.1 * sin(t * 12.0 + index * 5.0)
		tongues.append(PackedFloat32Array([lerpf(from.x, to.x, s), tall * own * beat, clampf(absf(to.x - from.x) / count * 0.85, 1.8, 6.5) * minf(1.0, tall / 14.0), t * 7.5 + index * 1.9 + seed, 0.18 + 0.12 * sin(t * 1.7 + index + seed)]))
	tongues.sort_custom(func(a: PackedFloat32Array, b: PackedFloat32Array) -> bool: return a[1] > b[1])
	pen.blaze(tongues, y, colors, 0.35)


# As the roof comes down.
func _paint_sparks(pen: FxPen, from: Vector2, s: float, seed: int, colors: PackedColorArray) -> void:
	for index: int in 34:
		var angle := -PI * (0.12 + 0.76 * FxPen.rnd(index + seed * 50.0))
		var way := Vector2.from_angle(angle) * (30.0 + 70.0 * FxPen.rnd(index + 11.0)) * FxPen.out(s)
		pen.dot(from + way + Vector2(8.0 * sin(s * 5.0 + index), -18.0 * s), 1.1 * (1.0 - s), Color(colors[2 + index % 3], 1.0 - s))
