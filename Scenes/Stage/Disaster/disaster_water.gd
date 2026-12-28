class_name DisasterWater
extends DisasterPainter
## Water where people live: a tide that creeps in and rises, a flood that
## rushes through from one side, a wave from the horizon that breaks over
## everything and leaves a sea behind. The surface is one plane seen from a
## little above; each layer paints the part of it that lies before what
## stands on that layer.

const TIDE: StringName = &"fx.tide"
const FLOOD: StringName = &"fx.flood"
const TSUNAMI: StringName = &"fx.tsunami"
## How high the water gets, in stage units; a grown figure is 60 tall.
const LEVELS: Dictionary[StringName, float] = {TIDE: 15.0, FLOOD: 24.0, TSUNAMI: 27.0}
## Surface, deep water and what of the sky it gives back.
const COLORS: Dictionary[StringName, Array] = {
	TIDE: [Color("4f94a6"), Color("1f4f63"), 0.5], FLOOD: [Color("93714a"), Color("553c28"), 0.28], TSUNAMI: [Color("47808a"), Color("173a46"), 0.35],
}
## Stage units a second along the ground.
const FLOWS: Dictionary[StringName, float] = {TIDE: 3.0, FLOOD: 72.0, TSUNAMI: 34.0}
## The great wave: seen on the horizon until here, at the houses, over
## everything, and gone down again. Parts of its time.
const WAVE_NEAR: float = 0.5
const WAVE_OVER: float = 0.62
const WAVE_FULL: float = 0.7
const WAVE_DOWN: float = 0.96
const _BOTTOM: float = 150.0
const _STEP: float = 6.0
const _FOAM := Color("eef6f4")


func get_layers() -> Array[Layer]:
	return [Layer.FAR, Layer.MID, Layer.NEAR, Layer.GROUND, Layer.ROW_BACK, Layer.ROW_MIDDLE, Layer.ROW_FRONT, Layer.FRONT, Layer.OVER]


func change_houses(d: StageDisaster, houses: Array[StageHouses.House]) -> void:
	if d.id == TIDE:
		return
	for house: StageHouses.House in houses:
		if d.id == FLOOD:
			# Tugged at, never quite still.
			house.lean += -d.side * d.part(0.3, 1.0) * (3.0 + 5.0 * FxPen.rnd(house.index + d.seed)) + d.part(0.2, 0.5) * (1.0 - d.get_calm()) * 0.8 * sin(d.time * 2.1 + house.index * 2.0)
		elif d.time / d.seconds >= WAVE_FULL:
			house.is_gone = house.is_gone or house.index % 2 == 0
			house.fallen = maxf(house.fallen, 0.75)
			house.lean += 9.0
		else:
			house.lean += 6.0 * d.part(WAVE_NEAR, WAVE_OVER)


func get_sway(d: StageDisaster) -> Vector2:
	if d.id != TSUNAMI or not d.has_begun():
		return Vector2.ZERO
	return rumble(d.time * 0.8, 0.0036 * (0.35 * d.part(0.25, WAVE_NEAR) + 0.65 * d.part(WAVE_NEAR, WAVE_OVER)) * (1.0 - d.part(WAVE_FULL + 0.06, 0.95)))


func paint(pen: FxPen, d: StageDisaster, layer: Layer) -> void:
	if not d.has_begun():
		return
	match layer:
		Layer.FAR, Layer.MID:
			if d.id == TSUNAMI:
				_paint_coming_wave(pen, d, layer)
		Layer.NEAR:
			_paint_sheet(pen, d, -6.0, 0.9, 1.0, 0)
			if d.id == TSUNAMI:
				_paint_wave_at_houses(pen, d)
		Layer.GROUND:
			_paint_sheet(pen, d, HORIZON, 0.95, 1.0, 26)
		Layer.ROW_BACK, Layer.ROW_MIDDLE, Layer.ROW_FRONT:
			var row := StageCrowd.ROWS[layer - Layer.ROW_BACK]
			_paint_sheet(pen, d, row.y, row.z, 1.0, 40 if layer == Layer.ROW_FRONT else 0)
			if layer == Layer.ROW_FRONT:
				_paint_debris(pen, d, true)
		Layer.FRONT:
			_paint_sheet(pen, d, 0.0, 1.0, 0.8, 46)
			_paint_bodies(pen, d)
			_paint_debris(pen, d, false)
			if d.id == TSUNAMI:
				_paint_breaking(pen, d)
		Layer.OVER:
			_paint_air(pen, d)


# --- How high ---

## The water above the ground at `x`.
func get_level(d: StageDisaster, x: float) -> float:
	if not d.has_begun():
		return 0.0
	var level := minf(LEVELS[d.id], d.deepest) * (1.0 - smoothstep(0.0, 1.0, d.get_calm()))
	match d.id:
		FLOOD:
			# A step of water first, then it swells.
			var edge := lerpf(-d.reach * 1.5, d.reach * 2.2, d.part(0.0, 0.3)) * -d.side
			var behind := smoothstep(0.0, 46.0, (edge - x) * -d.side)
			return level * behind * (0.3 + 0.7 * smoothstep(0.12, 1.0, d.time / d.seconds))
		TSUNAMI:
			return level * smoothstep(WAVE_OVER, WAVE_FULL, d.time / d.seconds)
	return level * smoothstep(0.28, 1.0, d.time / d.seconds)


# How far down the picture the tide has come: its edge on the sand.
func _get_shore(d: StageDisaster) -> float:
	if d.id != TIDE:
		return _BOTTOM
	var come := FxPen.part(d.time / d.seconds, 0.0, 0.42)
	var gone := FxPen.part(d.get_calm(), 0.55, 1.0)
	return lerpf(HORIZON, _BOTTOM, pow(come, 1.5) * (1.0 - gone))


# How much of it there is to see: thin water shows the ground.
func _get_density(d: StageDisaster) -> float:
	if d.id == TIDE:
		return minf(1.0, d.time) * (1.0 - FxPen.part(d.get_calm(), 0.92, 1.0))
	return 1.0 - FxPen.part(d.get_calm(), 0.8, 1.0)


static func _get_wave(d: StageDisaster, x: float, y: float) -> float:
	var t := d.time
	if d.id == TIDE:
		return 0.5 * sin(x * 0.07 + t * 1.1 + y) + 0.3 * sin(x * 0.16 - t * 0.8)
	var way := -d.side
	return 0.9 * sin(x * 0.09 - way * t * 4.2 + y) + 0.6 * sin(x * 0.21 - way * t * 6.4) + 0.35 * sin(x * 0.47 - way * t * 8.0 + y)


# --- The surface ---

func _get_colors(d: StageDisaster) -> PackedColorArray:
	var set: Array = COLORS[d.id]
	var surface := d.light.lit(set[0])
	var deep := d.light.lit(set[1])
	return PackedColorArray([surface.lerp(d.light.sky_low, set[2]), surface, surface.lerp(deep, 0.55), deep])


# From the water behind `base_y`, `share` as high as at the cast's feet,
# down past the frame; `streaks` of light and shade on it.
func _paint_sheet(pen: FxPen, d: StageDisaster, base_y: float, share: float, alpha: float, streaks: int) -> void:
	var density := _get_density(d) * alpha
	var shore := _get_shore(d)
	if density <= 0.01 or shore <= base_y + 0.5:
		return
	var top := PackedVector2Array()
	var bottom := PackedVector2Array()
	var is_there := false
	var x := -StageBrush.REACH
	while x <= StageBrush.REACH:
		var level := get_level(d, x)
		var low := shore + 2.2 * sin(x * 0.06 + d.time * 0.9) + 1.3 * sin(x * 0.17 - d.time * 0.6) if shore < _BOTTOM else _BOTTOM
		if d.id != TIDE and level < 0.05:
			top.append(Vector2(x, _BOTTOM))
			bottom.append(Vector2(x, _BOTTOM))
		else:
			is_there = true
			var y := base_y - level * share + _get_wave(d, x, base_y) * minf(1.0, level / 5.0) * share
			# The step of a flood: its edge runs down across the ground.
			y = lerpf(_BOTTOM, y, smoothstep(0.0, 0.22, level / LEVELS[d.id])) if d.id == FLOOD and d.part(0.0, 0.3) < 1.0 else y
			top.append(Vector2(x, y))
			bottom.append(Vector2(x, maxf(low, y)))
		x += _STEP
	if not is_there:
		return
	var colors := _get_colors(d)
	for index: int in colors.size():
		colors[index].a = density
	# Thin at the edge of the tide.
	var points := top.duplicate()
	for index: int in range(bottom.size() - 1, -1, -1):
		points.append(bottom[index])
	pen.canvas.fill_gradient(points, Vector2(0, HORIZON - 24.0), Vector2(0, 95), PackedFloat32Array([0.0, 0.24, 0.55, 1.0]), colors)
	if (base_y >= 0.0 or base_y == HORIZON) and not (d.id == FLOOD and d.part(0.0, 0.3) < 1.0):
		pen.line(top, Color(_get_foam(d), 0.4 * density), 0.6)
	if shore < _BOTTOM:
		_paint_lace(pen, d, bottom)
	if d.id == FLOOD and d.part(0.0, 0.3) < 1.0:
		_paint_bore(pen, d, top, base_y)
	_paint_streaks(pen, d, streaks, top, base_y, shore, density)


func _get_foam(d: StageDisaster) -> Color:
	return d.light.lit(_FOAM if d.id != FLOOD else Color("e4d3b4"))


# The foam a wave leaves on the sand.
func _paint_lace(pen: FxPen, d: StageDisaster, edge: PackedVector2Array) -> void:
	var foam := _get_foam(d)
	pen.line(edge, Color(foam, 0.85), 1.5)
	pen.line(Transform2D(0.0, Vector2(3.0, -3.4 - sin(d.time * 0.9))) * edge, Color(foam, 0.4), 0.9)
	for index: int in edge.size():
		pen.dot(edge[index] + Vector2(3.0 * sin(index * 3.0), -1.0), 0.7 + 1.1 * FxPen.rnd(index), Color(foam, 0.6))


# The head of a flood, churning: foam all down its edge, which is larger
# the nearer it is.
func _paint_bore(pen: FxPen, d: StageDisaster, top: PackedVector2Array, base_y: float) -> void:
	const LUMP: float = 3.2
	var foam := _get_foam(d)
	var shade := foam.lerp(_get_colors(d)[1], 0.45)
	for index: int in range(1, top.size() - 1):
		var level := get_level(d, top[index].x) / LEVELS[d.id]
		if level <= 0.0 or level > 0.29 or top[index].y > 125.0 and top[index + 1].y > 125.0:
			continue
		var count := 3 + int(absf(top[index + 1].y - top[index].y) / LUMP)
		for layer: int in 2:
			for lump: int in count:
				var n := index * 61.0 + lump * 2.0 + layer + floorf(d.time * 8.0 + FxPen.rnd(lump)) * 3.0
				var at := top[index].lerp(top[index + 1], (lump + FxPen.rnd(n)) / count)
				var near := 0.55 + maxf(at.y - base_y, 0.0) / 48.0
				at += Vector2((FxPen.rnd(n + 1.0) - 0.4) * 11.0 * d.side, (FxPen.rnd(n + 2.0) - 0.7) * 5.0) * near
				at.x += 5.0 * near * sin(at.y * 0.13 + d.time * 5.0)
				pen.dot(at, (1.3 + 2.3 * FxPen.rnd(n + 3.0)) * near * (1.0 if layer else 1.25), foam if layer else shade)


# Long thin lights and shadows, longer the nearer they are.
func _paint_streaks(pen: FxPen, d: StageDisaster, count: int, top: PackedVector2Array, base_y: float, shore: float, density: float) -> void:
	var colors := _get_colors(d)
	var light := colors[0].lightened(0.28)
	var shade := colors[3]
	var foam := _get_foam(d)
	var flow := FLOWS[d.id] * -d.side
	var width := StageBrush.REACH * 1.2
	for index: int in count:
		var n := index + base_y * 7.0
		var near := pow(FxPen.rnd(n + 0.5), 1.4)
		var x := fposmod(FxPen.rnd(n + 11.0) * width + flow * d.time * (0.45 + 0.8 * near), width) - width / 2.0
		var surface := _get_y(top, x)
		var y := lerpf(surface + 1.5, 92.0, near)
		if y > shore - 4.0 or surface > 90.0:
			continue
		var life := 0.5 + 0.5 * sin(d.time * (0.7 + FxPen.rnd(n + 3.0)) + n)
		var half := lerpf(5.0, 26.0, near) * (0.6 + 0.6 * FxPen.rnd(n + 5.0))
		var thick := lerpf(0.22, 1.1, near)
		if index % 5 == 0 and d.id != TIDE:
			# A raft of foam.
			for bubble: int in 6:
				pen.oval(Vector2(x + (FxPen.rnd(n + bubble) - 0.5) * half * 1.3, y + (FxPen.rnd(n + bubble + 9.0) - 0.5) * thick * 4.0), Vector2(half * 0.16, thick * 0.8) * (0.6 + FxPen.rnd(n + bubble + 4.0)), Color(foam, 0.5 * density))
		else:
			var color := light if index % 3 else shade
			pen.oval(Vector2(x, y), Vector2(half, thick), Color(color, (0.42 if index % 3 else 0.3) * life * density))


static func _get_y(top: PackedVector2Array, x: float) -> float:
	var at := clampf((x + StageBrush.REACH) / _STEP, 0.0, top.size() - 1.001)
	return lerpf(top[int(at)].y, top[int(at) + 1].y, at - int(at))


# Rings round whoever stands in it, and the wake the flow draws.
func _paint_bodies(pen: FxPen, d: StageDisaster) -> void:
	var foam := _get_foam(d)
	for spot: float in d.spots:
		var level := get_level(d, spot)
		if level < 1.0 or _get_shore(d) < 4.0:
			continue
		var y := -level + _get_wave(d, spot, 0.0) * minf(1.0, level / 5.0)
		pen.hoop(Vector2(spot, y), Vector2(9.0, 1.9), 0.9, Color(foam, 0.75), 0.0, 0.5)
		for ring: int in 2:
			var s := fposmod(d.time * 0.45 + ring * 0.5 + spot * 0.01, 1.0)
			pen.hoop(Vector2(spot, y + 0.5), Vector2(9.0 + 13.0 * s, 1.9 + 2.9 * s), 0.6, Color(foam, 0.42 * (1.0 - s)), 0.0, 0.5)
		if d.id == TIDE:
			continue
		for index: int in 9:
			var s := fposmod(d.time * 1.1 + FxPen.rnd(index + spot), 1.0)
			var along := -d.side * (6.0 + 34.0 * s)
			pen.oval(Vector2(spot + along, y + 1.0 + (0.6 + 3.2 * s) * (0.5 + FxPen.rnd(index + 5.0))), Vector2(3.4 + 3.0 * s, 0.55), Color(foam, 0.6 * (1.0 - s)))


# --- What it carries ---

func _paint_debris(pen: FxPen, d: StageDisaster, is_behind: bool) -> void:
	const COUNT: int = 10
	if d.id == TIDE:
		return
	var seen := d.part(0.3, 0.4) if d.id == FLOOD else d.part(WAVE_FULL + 0.05, WAVE_DOWN - 0.1)
	if seen <= 0.0 or d.get_calm() > 0.75:
		return
	var width := d.reach * 2.0 + 150.0
	# The flow slows down as it calms.
	var way := FLOWS[d.id] * 0.8 * -d.side * (d.time if d.get_calm() <= 0.0 else d.calm_start - d.start + 0.5 * (d.time + d.start - d.calm_start))
	for index: int in COUNT:
		if (index % 2 == 0) != is_behind:
			continue
		var near := FxPen.rnd(index + 30.0)
		var y_ground := lerpf(-3.5, -1.0, near) if is_behind else lerpf(14.0, 40.0, near)
		# Never two in one heap for long.
		var x := fposmod(index * 0.618 * width + way * (0.8 + 0.35 * near), width) - width / 2.0
		var level := get_level(d, x)
		if level < 3.0:
			continue
		var share := 0.62 if is_behind else 1.0
		var bob := _get_wave(d, x, near)
		var spot := Vector2(x, y_ground - level * share + bob)
		var size := 0.65 if is_behind else 1.0 + 0.35 * near
		pen.at(spot, 0.09 * sin(d.time * 1.9 + index * 2.0) + (0.12 if index % 3 else -0.1), Vector2(size, size))
		_paint_thing(pen, d, index)
		pen.home()
		# The water it lies in.
		var colors := _get_colors(d)
		pen.oval(spot + Vector2(0, 2.6 * size), Vector2(17.0, 1.9) * size, colors[1])
		pen.oval(spot + Vector2(0, 1.6 * size), Vector2(15.0, 0.5) * size, Color(_get_foam(d), 0.7))


func _paint_thing(pen: FxPen, d: StageDisaster, index: int) -> void:
	var wood := d.light.lit(Color("7d5637"))
	var dark := wood.darkened(0.55)
	match index % 4:
		0:
			# A trunk with the stub of a branch.
			pen.inked(PackedVector2Array([Vector2(3, -2), Vector2(8, -10), Vector2(10, -9), Vector2(7, -1)]), wood.darkened(0.12), 1.0, dark)
			pen.inked(PackedVector2Array([Vector2(-19, -2.6), Vector2(17, -3.4), Vector2(18, 2.4), Vector2(-18, 2.8)]), wood, 1.0, dark)
			pen.oval(Vector2(-18.5, 0.1), Vector2(1.6, 2.7), wood.lightened(0.25))
			pen.line(PackedVector2Array([Vector2(-12, -0.6), Vector2(9, -1.2)]), dark, 0.4)
		1:
			# Planks of a wall.
			for plank: int in 3:
				pen.inked(PackedVector2Array([Vector2(-14 + plank * 3, -4.5 + plank * 2.4), Vector2(11 + plank * 2, -5.5 + plank * 2.4), Vector2(11 + plank * 2, -3.3 + plank * 2.4), Vector2(-14 + plank * 3, -2.3 + plank * 2.4)]), wood.lightened(0.08 * plank), 0.8, dark)
		2:
			# A jar, neck up.
			var clay := d.light.lit(Color("a65f3c"))
			pen.inked(PackedVector2Array([Vector2(-3, -10), Vector2(3, -10), Vector2(3, -8), Vector2(7, -4), Vector2(6, 3), Vector2(-6, 3), Vector2(-7, -4), Vector2(-3, -8)]), clay, 1.0, clay.darkened(0.55))
			pen.line(PackedVector2Array([Vector2(-6.4, -3.6), Vector2(6.4, -3.6)]), clay.lightened(0.2), 0.7)
		_:
			# A leafy branch.
			var leaf := d.light.lit(Color("55793f"))
			pen.line(PackedVector2Array([Vector2(-15, 1), Vector2(-3, -2), Vector2(14, -4)]), dark, 1.4)
			for side: int in 7:
				pen.oval(Vector2(-11.0 + side * 4.0, -3.4 - 2.6 * FxPen.rnd(side + 2.0)), Vector2(3.6, 1.9), leaf.darkened(0.16 * (side % 3)))


# --- The great wave ---

# On the horizon a line, then a wall that comes nearer.
func _paint_coming_wave(pen: FxPen, d: StageDisaster, layer: Layer) -> void:
	var g := d.time / d.seconds
	if g > WAVE_FULL:
		return
	# The sea behind it, before the hills.
	if layer == Layer.FAR:
		var sea := smoothstep(0.0, 0.12, g)
		pen.rect(Rect2(-StageBrush.REACH, -24, StageBrush.REACH * 2.0, 80), Color(_get_colors(d)[0], sea))
		return
	var tall := 1.0 + 92.0 * pow(d.part(0.02, WAVE_OVER), 2.1)
	# Its foam gives way to that of the one breaking over the houses.
	_paint_wall(pen, d, -12.0, tall, d.part(0.0, 0.1), 0.0, 1.0 - d.part(WAVE_NEAR + 0.02, WAVE_OVER - 0.03))


func _paint_wave_at_houses(pen: FxPen, d: StageDisaster) -> void:
	var g := d.time / d.seconds
	if g < WAVE_NEAR or g > WAVE_FULL:
		return
	_paint_wall(pen, d, -4.0, 128.0 * FxPen.ease_in(d.part(WAVE_NEAR, WAVE_OVER + 0.02)), 1.0, 40.0)


# A wall of water from `base_y` up, its crest curling over in foam.
func _paint_wall(pen: FxPen, d: StageDisaster, base_y: float, tall: float, alpha: float, seed: float, foaming: float = 1.0) -> void:
	const WIDE: float = 250.0
	const SPAN: float = 5.0
	if tall < 0.5 or alpha <= 0.0:
		return
	var t := d.time
	var colors := _get_colors(d)
	var foam := _get_foam(d)
	var size := minf(tall / 70.0, 1.3)
	var crest := PackedVector2Array()
	var foot := PackedVector2Array()
	var x := -WIDE
	while x <= WIDE:
		var swell := 0.9 + 0.09 * sin(x * 0.021 + t * 0.35 + seed) + 0.045 * sin(x * 0.067 - t * 0.8) + 0.02 * sin(x * 0.19 + t * 1.6)
		crest.append(Vector2(x, base_y - tall * swell))
		foot.append(Vector2(x, _BOTTOM))
		x += SPAN
	var body := crest.duplicate()
	for index: int in range(foot.size() - 1, -1, -1):
		body.append(foot[index])
	var bright := colors[1].lerp(d.light.lit(Color("8fd0c8")), 0.45)
	var faded := PackedColorArray([bright, colors[1], colors[2], colors[3]])
	for index: int in faded.size():
		faded[index].a = alpha
	pen.canvas.fill_gradient(body, Vector2(0, base_y - tall), Vector2(0, base_y + 4.0), PackedFloat32Array([0.0, 0.22, 0.6, 1.0]), faded)
	# Water drawn up the face, bending over with it.
	for index: int in 56:
		var n := index + seed
		var at := fposmod(FxPen.rnd(n) * 2.0 * WIDE + t * 6.0, 2.0 * WIDE) - WIDE
		var s := fposmod(t * (0.35 + 0.25 * FxPen.rnd(n + 1.0)) + FxPen.rnd(n + 2.0), 1.0)
		var from := Vector2(at, base_y - tall * 0.32 * s)
		var way := Vector2(5.0 * size * (FxPen.rnd(n + 3.0) - 0.5), -tall * (0.2 + 0.22 * FxPen.rnd(n + 4.0)))
		pen.streak(from, way, (0.7 + 1.3 * FxPen.rnd(n + 5.0)) * size, Color(bright.lightened(0.2) if index % 3 else colors[3], 0.34 * alpha * sin(PI * s)))
	if tall < 6.0:
		pen.line(crest, Color(foam, 0.8 * alpha), 0.9)
		return
	if foaming <= 0.0:
		return
	foam.a = foaming
	# The shadow under the lip.
	pen.strip(Transform2D(0.0, Vector2(0, 5.0 * size)) * crest, Transform2D(0.0, Vector2(0, 15.0 * size)) * crest, Color(colors[3], 0.42 * alpha * foaming))
	for index: int in 120:
		var n := index + seed * 3.0
		var at := -WIDE + 2.0 * WIDE * (index + FxPen.rnd(n)) / 120.0
		var y := _get_crest_y(crest, at, SPAN, WIDE)
		var beat := 0.8 + 0.2 * sin(t * (3.0 + 2.0 * FxPen.rnd(n + 1.0)) + n)
		# Foam comes off the lip in clots and trails down the face.
		if index % 3 == 0:
			var long := (6.0 + 20.0 * FxPen.rnd(n + 6.0)) * size * beat
			for clot: int in 5:
				var down := (clot + 0.6 * FxPen.rnd(n + clot)) / 4.0
				var aside := 3.5 * size * sin(n + down * 2.4 + t)
				pen.dot(Vector2(at + aside * down, y + 2.0 * size + long * down), (2.4 - 1.7 * down) * size * (0.7 + 0.5 * FxPen.rnd(n + clot + 9.0)), Color(foam, (0.85 - 0.45 * down) * alpha * foaming))
		pen.dot(Vector2(at, y + 1.6 * size), (3.0 + 2.6 * FxPen.rnd(n + 2.0)) * size * beat, Color(foam.lerp(colors[0], 0.35), alpha * foaming))
	for index: int in 120:
		var n := index + seed * 3.0 + 200.0
		var at := -WIDE + 2.0 * WIDE * (index + FxPen.rnd(n)) / 120.0
		var y := _get_crest_y(crest, at, SPAN, WIDE)
		pen.dot(Vector2(at, y - 0.6 * size), (1.8 + 2.4 * FxPen.rnd(n + 2.0)) * size, Color(foam, alpha * foaming))
		var s := fposmod(t * 0.9 + FxPen.rnd(n + 4.0), 1.0)
		pen.dot(Vector2(at + 9.0 * s * size, y - (3.0 + 15.0 * sin(PI * s) * FxPen.rnd(n + 5.0)) * size), 0.9 * size * (1.0 - s), Color(foam, 0.8 * alpha * foaming))
	if base_y >= 0.0:
		return
	for index: int in 30:
		var n := index + seed + 500.0
		pen.haze(Vector2(-WIDE + 2.0 * WIDE * (index + FxPen.rnd(n + floorf(t * 6.0))) / 30.0, base_y - 2.0), (9.0 + 11.0 * FxPen.rnd(n)) * size, foam, 0.55 * alpha * smoothstep(20.0, 60.0, tall), 0.6)


static func _get_crest_y(crest: PackedVector2Array, x: float, span: float, wide: float) -> float:
	var at := clampf((x + wide) / span, 0.0, crest.size() - 1.001)
	return lerpf(crest[int(at)].y, crest[int(at) + 1].y, at - int(at))


# It falls over the people: white water to the top of the frame, then the
# sea sinks to where it stays.
func _paint_breaking(pen: FxPen, d: StageDisaster) -> void:
	const TALLEST: float = 330.0
	# As tall as the wave behind it when it takes over.
	const FIRST: float = 95.0
	var up := FxPen.ease_in(d.part(WAVE_OVER - 0.02, WAVE_FULL))
	var down := d.part(WAVE_FULL + 0.03, WAVE_DOWN)
	if up <= 0.0 or down >= 1.0:
		return
	var level := get_level(d, 0.0)
	var tall := lerpf(lerpf(FIRST, TALLEST, up), level, FxPen.out(down))
	var thick := smoothstep(0.0, 0.22, d.part(WAVE_OVER - 0.02, WAVE_FULL)) * (1.0 - smoothstep(0.35, 1.0, down))
	var foam := _get_foam(d)
	var colors := _get_colors(d)
	_paint_wall(pen, d, 0.0, tall, thick, 90.0)
	_paint_churn(pen, d, tall, thick, -1.0 if down <= 0.0 else 1.0)


# Inside the wave: white water boiling, and what is drawn along with it,
# upwards (`way` -1) as it rears and down as it falls.
func _paint_churn(pen: FxPen, d: StageDisaster, tall: float, thick: float, way: float) -> void:
	const FOOT: float = 95.0
	var foam := _get_foam(d)
	var colors := _get_colors(d)
	for index: int in 90:
		var n := index + 700.0
		var turn := d.time * (0.7 + 0.5 * FxPen.rnd(n)) + FxPen.rnd(n + 1.0)
		var s := fposmod(turn, 1.0)
		var m := n + floorf(turn) * 13.0
		var at := Vector2((FxPen.rnd(m) - 0.5) * 2.5 * d.reach, lerpf(FOOT, -tall, FxPen.rnd(m + 2.0)) + way * 50.0 * s)
		if at.y < -tall + 8.0:
			continue
		var radius := (14.0 + 26.0 * FxPen.rnd(m + 4.0)) * (0.6 + 0.6 * s)
		pen.haze(at, radius, foam.lerp(colors[0], 0.35 * FxPen.rnd(m + 5.0)), 0.75 * thick * sin(PI * s), 0.75)
	for index: int in 40:
		var n := index + 900.0
		var turn := d.time * (1.0 + 0.6 * FxPen.rnd(n)) + FxPen.rnd(n + 1.0)
		var s := fposmod(turn, 1.0)
		var m := n + floorf(turn) * 17.0
		var at := Vector2((FxPen.rnd(m) - 0.5) * 2.5 * d.reach, lerpf(FOOT, -tall, FxPen.rnd(m + 2.0)) + way * 80.0 * s)
		var long := 26.0 + 40.0 * FxPen.rnd(m + 3.0)
		if at.y - long < -tall:
			continue
		# A swirl, thin at its ends.
		var left := PackedVector2Array()
		var right := PackedVector2Array()
		var half := 1.5 + 4.0 * FxPen.rnd(m + 6.0)
		for step: int in 10:
			var part := step / 9.0
			var spot := at + Vector2(d.side * (12.0 + 10.0 * FxPen.rnd(m + 7.0)) * sin(part * 3.6 + m), -long * part)
			left.append(spot - Vector2(half * sin(PI * part), 0))
			right.append(spot + Vector2(half * sin(PI * part), 0))
		pen.strip(left, right, Color(foam if index % 4 else colors[3], 0.15 * thick * sin(PI * s)))


func _paint_air(pen: FxPen, d: StageDisaster) -> void:
	if d.id != TSUNAMI:
		return
	var g := d.time / d.seconds
	var dark := smoothstep(0.1, 0.55, g) * (1.0 - 0.7 * d.part(0.8, 1.2)) * (1.0 - d.get_calm())
	veil(pen, d.frame, Color(0.1, 0.16, 0.22, 0.36 * dark), Color(0.1, 0.16, 0.22, 0.1 * dark))
	var wet := d.part(WAVE_OVER, WAVE_FULL) * (1.0 - d.part(0.8, 1.0))
	for index: int in 50:
		var s := fposmod(d.time * (0.9 + FxPen.rnd(index)) + FxPen.rnd(index + 2.0), 1.0)
		pen.dot(d.frame.position + d.frame.size * Vector2(FxPen.rnd(index + 5.0), s), 0.6 + 0.8 * FxPen.rnd(index + 3.0), Color(_get_foam(d), 0.6 * wet))
