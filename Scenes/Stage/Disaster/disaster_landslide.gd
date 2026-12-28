class_name DisasterLandslide
extends DisasterPainter
## A mountain comes down: stones run first, then the whole top slides into
## the valley in a cloud of dust, boulders roll as far as the people and
## stay there.

## The mountain before and after, left to right from its middle, when it
## falls to the right.
const BEFORE: PackedVector2Array = [
	Vector2(-92, 0), Vector2(-70, -28), Vector2(-54, -41), Vector2(-41, -67), Vector2(-25, -82), Vector2(-10, -112), Vector2(3, -118), Vector2(14, -98), Vector2(27, -84),
	Vector2(41, -54), Vector2(60, -31), Vector2(94, 0),
]
const AFTER: PackedVector2Array = [
	Vector2(-92, 0), Vector2(-70, -28), Vector2(-54, -41), Vector2(-42, -63), Vector2(-33, -69), Vector2(-20, -57), Vector2(-6, -47), Vector2(12, -39), Vector2(32, -31),
	Vector2(56, -21), Vector2(86, -10), Vector2(128, 0),
]
const BASE_Y: float = -3.0
const SLIDE_FROM: float = 0.2
const SLIDE_TO: float = 0.66
const _DUST := Color("b3a08a")
const _EARTH := Color("8a6a50")
const _BOULDERS: int = 9


func get_layers() -> Array[Layer]:
	return [Layer.FAR, Layer.NEAR, Layer.GROUND, Layer.ROW_FRONT, Layer.OVER]


func get_sway(d: StageDisaster) -> Vector2:
	const STRENGTH: float = 0.0034
	if not d.has_begun():
		return Vector2.ZERO
	return rumble(d.time, STRENGTH * (0.25 + 0.75 * d.part(SLIDE_FROM, SLIDE_FROM + 0.12)) * (1.0 - d.part(SLIDE_TO, 1.0)))


func paint(pen: FxPen, d: StageDisaster, layer: Layer) -> void:
	match layer:
		Layer.FAR:
			_paint_mountain(pen, d)
			if d.has_begun():
				_paint_stones(pen, d)
				_paint_cloud(pen, d, 34, 0.0, 1.0)
		Layer.NEAR:
			if d.has_begun():
				_paint_cloud(pen, d, 18, 0.3, 0.8)
		Layer.GROUND, Layer.ROW_FRONT:
			if d.has_begun():
				_paint_boulders(pen, d, layer == Layer.GROUND)
		Layer.OVER:
			if d.has_begun():
				var thick := smoothstep(0.4, 0.85, d.time / d.seconds) * (1.0 - 0.65 * FxPen.part(d.time - d.seconds, 0.0, 9.0)) * (1.0 - 0.5 * d.get_calm())
				var dust := d.light.lit(_DUST)
				veil(pen, d.frame, Color(dust, 0.1 * thick), Color(dust, 0.4 * thick))


static func _get_middle(d: StageDisaster) -> float:
	return -d.side * d.reach * 0.28


# From the painter's units, falling to the right, to the layer's.
static func _place(d: StageDisaster, point: Vector2) -> Vector2:
	return Vector2(_get_middle(d) + point.x * d.side, BASE_Y + point.y)


func _get_slide(d: StageDisaster) -> float:
	var s := d.part(SLIDE_FROM, SLIDE_TO)
	return s * s * (3.0 - 2.0 * s)


func _paint_mountain(pen: FxPen, d: StageDisaster) -> void:
	var slide := _get_slide(d)
	var light := d.light
	var rock := light.far.lerp(light.mid, 0.55)
	var outline := PackedVector2Array()
	var stump := PackedVector2Array()
	for index: int in BEFORE.size():
		stump.append(_place(d, AFTER[index]))
		# What lies higher starts later and goes farther.
		var s := clampf(slide * 1.5 - 0.5 * absf(BEFORE[index].y) / 118.0, 0.0, 1.0)
		outline.append(_place(d, BEFORE[index].lerp(AFTER[index], s) + Vector2(16.0 * sin(PI * s) * minf(1.0, BEFORE[index].distance_to(AFTER[index]) / 24.0), 0)))
	pen.fill(_with_foot(outline), rock)
	# Bare earth where it broke off.
	if slide > 0.0:
		var scar := light.lit(_EARTH).lerp(rock, 0.35)
		var bare := PackedVector2Array()
		for index: int in range(3, stump.size()):
			bare.append(stump[index])
		bare.append(_place(d, Vector2(70, 3)))
		bare.append(_place(d, Vector2(-4, -20)))
		bare.append(_place(d, Vector2(-28, -40)))
		pen.fill(bare, Color(scar, smoothstep(0.15, 0.7, slide)))
	# Its lit side, sliding along.
	var whole := 1.0 - smoothstep(0.0, 0.45, slide)
	for facet: PackedVector2Array in [
		PackedVector2Array([Vector2(3, -118), Vector2(-10, -112), Vector2(-25, -82), Vector2(-14, -70), Vector2(-20, -44), Vector2(-2, -66)]),
		PackedVector2Array([Vector2(-41, -67), Vector2(-54, -41), Vector2(-50, -22), Vector2(-38, -36)]),
		PackedVector2Array([Vector2(27, -84), Vector2(18, -60), Vector2(26, -34), Vector2(33, -56)]),
	]:
		var placed := PackedVector2Array()
		for point: Vector2 in facet:
			placed.append(_place(d, point + Vector2(18, 30) * slide))
		pen.fill(placed, Color(rock.lightened(0.13), 0.8 * whole))
	# It cracks before it goes.
	var crack := d.part(0.04, SLIDE_FROM) * whole
	if crack > 0.0:
		var way := FxPen.jagged(Vector2(-33, -72), Vector2(38, -58), 5.0 + d.seed, 13.0, 4)
		var line := PackedVector2Array()
		for index: int in maxi(int(way.size() * d.part(0.04, SLIDE_FROM)), 2):
			line.append(_place(d, way[index]))
		pen.line(line, Color(rock.darkened(0.45), crack), 1.5)


static func _with_foot(outline: PackedVector2Array) -> PackedVector2Array:
	const DEEP: float = 60.0
	var closed := outline.duplicate()
	closed.append(outline[-1] + Vector2(0, DEEP))
	closed.append(outline[0] + Vector2(0, DEEP))
	return closed


# Down the broken slope, faster and faster, hopping.
func _paint_stones(pen: FxPen, d: StageDisaster) -> void:
	var rock := d.light.far.lerp(d.light.mid, 0.75)
	var earth := d.light.lit(_EARTH)
	for index: int in 110:
		var first := 0.05 + 0.6 * pow(FxPen.rnd(index + 3.0), 0.7)
		var s := d.part(first, first + 0.2 + 0.1 * FxPen.rnd(index + 8.0))
		if s <= 0.0:
			continue
		var from := Vector2(lerpf(-30, 34, FxPen.rnd(index)), 0)
		# As high as the mountain still is when it breaks loose.
		var gone := smoothstep(SLIDE_FROM, SLIDE_TO, first)
		from.y = lerpf(_get_height(BEFORE, from.x), _get_height(AFTER, from.x), gone) * (0.75 + 0.25 * FxPen.rnd(index + 17.0))
		var to := Vector2(lerpf(30, 150, FxPen.rnd(index + 40.0)), -2.0 + 5.0 * FxPen.rnd(index + 23.0))
		var fall := s * s
		var at := Vector2(lerpf(from.x, to.x, fall), lerpf(from.y, to.y, pow(fall, 0.85)))
		at.y -= absf(sin(s * PI * 4.0)) * 5.0 * (1.0 - s)
		var radius := 0.9 + 4.2 * pow(FxPen.rnd(index + 31.0), 2.5)
		var tone := rock.lerp(earth, FxPen.rnd(index + 60.0) * 0.7)
		pen.stone(_place(d, at), radius, s * 9.0 * d.side + index, index * 9.0, PackedColorArray([tone.darkened(0.25), tone, tone.lightened(0.16)]))


static func _get_height(outline: PackedVector2Array, x: float) -> float:
	for index: int in range(1, outline.size()):
		if outline[index].x >= x:
			return lerpf(outline[index - 1].y, outline[index].y, inverse_lerp(outline[index - 1].x, outline[index].x, x))
	return 0.0


# Dust boils up where the mass goes and rolls out over the valley.
func _paint_cloud(pen: FxPen, d: StageDisaster, count: int, later: float, thick: float) -> void:
	var color := d.light.lit(_DUST)
	for index: int in count:
		var n := index + later * 100.0
		var first := (SLIDE_FROM + 0.05 + 0.34 * FxPen.rnd(n) + later * 0.4) * d.seconds
		var age := d.time - first
		if age <= 0.0:
			continue
		var grow := FxPen.out(age / (0.4 * d.seconds))
		var from := Vector2(lerpf(-14, 60, FxPen.rnd(n + 5.0)), lerpf(-46, -4, FxPen.rnd(n + 6.0)))
		var way := Vector2(lerpf(-40, 120, FxPen.rnd(n + 7.0)), lerpf(-46, 2, FxPen.rnd(n + 8.0))) * grow
		var strength := thick * minf(1.0, age * 2.5) * (1.0 - smoothstep(0.5, 1.0, age / (d.seconds * 0.7 + 6.0)))
		billow(pen, _place(d, from + way) + Vector2(age * 1.4, -age * 0.6), (12.0 + 26.0 * grow) * (0.7 + 0.6 * FxPen.rnd(n + 9.0)), color, strength)


# Some behind the crowd, some before; none where somebody stands.
func _paint_boulders(pen: FxPen, d: StageDisaster, is_behind: bool) -> void:
	var tone := d.light.lit(Color("7c7068"))
	var colors := PackedColorArray([tone.darkened(0.4), tone.darkened(0.12), tone.lightened(0.14)])
	for index: int in _BOULDERS:
		if (index % 2 == 0) != is_behind:
			continue
		var first := 0.5 + 0.3 * FxPen.rnd(index + 70.0)
		var s := d.part(first, first + 0.26)
		if s <= 0.0:
			continue
		var goal := _keep_off(d, (FxPen.rnd(index + 71.0) - 0.5) * 2.1 * d.reach)
		var ground := (HORIZON + 4.0 if is_behind else -2.5) + FxPen.rnd(index + 73.0)
		var radius := (3.0 + 5.5 * FxPen.rnd(index + 72.0)) * (1.4 * StageBrush.get_size_at(ground) if is_behind else 1.0)
		var from_x := -d.side * (d.reach + 40.0)
		var x := lerpf(from_x, goal, FxPen.out(s))
		var hop := absf(sin(FxPen.out(s) * PI * 5.0)) * 13.0 * pow(1.0 - s, 1.6)
		pen.oval(Vector2(x, ground + 0.4), Vector2(radius * 1.15, radius * 0.24), Color(0, 0, 0.05, 0.28))
		pen.stone(Vector2(x, ground - radius * 0.72 - hop), radius, (x - goal) / radius + index, index * 13.0, colors)


static func _keep_off(d: StageDisaster, x: float) -> float:
	const ROOM: float = 20.0
	for spot: float in d.spots:
		if absf(x - spot) < ROOM:
			x = spot + (ROOM if x >= spot else -ROOM)
	return x
