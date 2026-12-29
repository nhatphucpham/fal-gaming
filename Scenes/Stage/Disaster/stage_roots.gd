class_name StageRoots
extends RefCounted
## Paints the hollow tree and its roots with a FxPen, y 0 on the ground:
## a root that breaks out of the earth and writhes, a grip of roots round
## somebody, and the tree itself. Everything is a pure function of what it is
## given, so a film repeats exactly.
## [codeblock]
## StageRoots.paint_root(pen, Bark.new(light), Vector2(20, 0), 60.0, 5.0, 1.0, 0.8, time, 3.0)
## [/codeblock]

const STEPS: int = 20
## Of a grip, in seconds after it began: the hold closes, the life goes out
## of who is held, and it lets go of the body.
const CLOSED_SEC: float = 0.75
const KILL_SEC: float = 1.7
const LOOSE_SEC: float = 2.3


## The colours of its wood under a light.
class Bark:
	extends RefCounted
	var ink := Color("120c10")
	var dark := Color("2b1f1e")
	var main := Color("4a3630")
	var pale := Color("7a6250")
	var hollow := Color("0a0609")
	var leaf := Color("2c3a2a")
	var cloth := Color("8f2b26")
	var earth := Color("3a2a20")
	var ember := Color("d8502a")

	func _init(light: StageLight = null) -> void:
		if light == null:
			return
		for part: String in ["ink", "dark", "main", "pale", "hollow", "leaf", "cloth", "earth"]:
			set(part, light.lit(get(part)))


## Comes up at `foot`, `tall` when all of it is out (`grown` 1), and leans
## over the way `bend` says (1: its tip points down again).
static func paint_root(pen: FxPen, bark: Bark, foot: Vector2, tall: float, half: float, grown: float, bend: float, time: float, seed: float) -> void:
	if grown <= 0.02:
		return
	var middle := PackedVector2Array()
	var widths := PackedFloat32Array()
	var at := foot + Vector2(0, half * 0.6)
	var step := tall * 1.25 * grown / STEPS
	for index: int in STEPS + 1:
		var s := float(index) / STEPS
		middle.append(at)
		widths.append(half * (pow(1.0 - s, 0.85) * (1.0 + 0.13 * sin(s * 23.0 + seed * 3.0) + 0.09 * sin(s * 41.0 + seed)) + 0.35 * maxf(0.0, 1.0 - s * 6.0)) * (0.55 + 0.45 * grown))
		var lean := bend * 2.7 * pow(s, 1.35) + 0.34 * sin(s * 8.0 + seed) + 0.13 * sin(s * 19.0 + seed * 2.0) + 0.2 * s * sin(time * 2.1 - s * 4.5 + seed)
		at += Vector2.UP.rotated(lean) * step
	_paint_mound(pen, bark, foot, half * (0.6 + 0.4 * grown), seed)
	# Thin ones that hang from it, behind.
	for index: int in 4:
		var joint := 4 + index * 4
		var out := 1.0 if index % 2 == 0 else -1.0
		_paint_fibre(pen, bark.dark, middle[joint], out, tall * (0.1 + 0.1 * FxPen.rnd(seed + index)) * grown, half * 0.2, time + index)
	# Side roots, so that it is wood and no tentacle.
	for index: int in 3:
		var joint := 7 + index * 4
		var way := (middle[joint] - middle[joint - 1]).angle() + (0.75 + 0.3 * FxPen.rnd(seed + index * 2.0)) * (1.0 if (index + int(seed)) % 2 == 0 else -1.0)
		var long := tall * (0.3 - 0.06 * index) * grown
		var curl := 0.5 * sin(seed + index * 2.0 + time * 1.4)
		var line := ShapeCanvas.smooth(PackedVector2Array([middle[joint], middle[joint] + Vector2.from_angle(way) * long * 0.5, middle[joint] + Vector2.from_angle(way + curl) * long]), 5)
		_paint_wood(pen, bark, line, _taper(line.size(), widths[joint] * 0.62, 0.0), clampf(half * 0.1, 0.2, 0.6))
	_paint_wood(pen, bark, middle, widths, clampf(half * 0.13, 0.25, 0.7))


## What of a grip is behind whoever stands at 0, in rig units (100 is a grown
## person's height). `age` in seconds; `stays`: how much of it is left when
## it has let go.
static func paint_grip_behind(pen: FxPen, bark: Bark, age: float, stays: float, seed: float) -> void:
	const ROOTS: Array[Vector3] = [Vector3(-23, 104, 0.5), Vector3(20, 90, -0.62), Vector3(4, 122, 0.36)]
	for index: int in ROOTS.size():
		var root := ROOTS[index]
		var grown := FxPen.spring((age - 0.07 * index) / 0.45) * lerpf(1.0, stays, smoothstep(LOOSE_SEC, LOOSE_SEC + 1.1, age))
		paint_root(pen, bark, Vector2(root.x, 0), root.y, 7.0 - index, grown, root.z, age, seed + index * 5.0)


## What of it is before them: coils that draw tight. `lifted`: how far off the
## ground the body is.
static func paint_grip(pen: FxPen, bark: Bark, age: float, seed: float, lifted: float = 0.0) -> void:
	const HEIGHTS: Array[float] = [17.0, 33.0, 48.0, 62.0]
	var hold := 1.0 - smoothstep(KILL_SEC + 0.1, LOOSE_SEC, age)
	_paint_clods(pen, bark, age, seed)
	if hold <= 0.0:
		return
	var tight := FxPen.part(age, CLOSED_SEC, KILL_SEC)
	for index: int in HEIGHTS.size():
		var shown := FxPen.part(age, 0.22 + 0.11 * index, 0.5 + 0.11 * index) * hold
		if shown <= 0.02:
			continue
		var side := 1.0 if index % 2 == 0 else -1.0
		var wide := lerpf(18.0, 13.0, tight)
		var y := -HEIGHTS[index] * hold - lifted
		var middle := PackedVector2Array()
		var widths := PackedFloat32Array()
		for step: int in 13:
			var s := float(step) / 12.0 * shown
			middle.append(Vector2(side * wide * cos(PI * s), y + 7.0 * sin(PI * s) - side * 5.0 * (s - 0.5) + 0.8 * sin(age * 9.0 + s * 5.0 + index)))
			widths.append((3.9 - 0.5 * index) * (0.55 + 0.45 * sin(PI * clampf(s, 0.0, 1.0))) * minf(1.0, (shown - s) * 5.0 + 0.12))
		_paint_wood(pen, bark, middle, widths, 0.8)
	# One climbs up along the body.
	paint_root(pen, bark, Vector2(-15, 4), 64.0 + lifted, 4.6, FxPen.out((age - 0.15) / 0.5) * hold, 0.34, age * 1.6, seed + 40.0)


## Old, dead at the top and hollow, with a red cloth tied round it: 170 tall
## at `size` 1. `wake` 1: something glows inside and its arms move.
static func paint_tree(pen: FxPen, bark: Bark, foot: Vector2, size: float, time: float, wake: float) -> void:
	var home := pen.canvas.transform
	pen.canvas.transform = home * Transform2D(0.0, Vector2(size, size), 0.0, foot)
	# [from, over, to, half width there and here]
	const ARMS: Array[Array] = [
		[Vector2(-14, -88), Vector2(-40, -112), Vector2(-84, -120), 8.5, 0.2], [Vector2(-10, -92), Vector2(-26, -134), Vector2(-48, -168), 8.0, 0.2],
		[Vector2(2, -94), Vector2(8, -138), Vector2(-4, -178), 8.5, 0.2], [Vector2(12, -90), Vector2(36, -124), Vector2(52, -170), 8.0, 0.2],
		[Vector2(15, -84), Vector2(48, -104), Vector2(88, -108), 8.0, 0.2],
	]
	var sway := 0.8 * sin(time * 0.7) + 2.2 * wake * sin(time * 2.6)
	var lines: Array[PackedVector2Array] = []
	var halves: Array[PackedFloat32Array] = []
	for index: int in ARMS.size():
		var arm := ARMS[index]
		var tip: Vector2 = arm[2] + Vector2(sway * (1.0 + 0.3 * index), sway * 0.6 * (index - 2))
		var line := ShapeCanvas.smooth(PackedVector2Array([arm[0] * Vector2(0.5, 0.62), arm[0], arm[1], tip]), 7)
		var widths := PackedFloat32Array()
		var bends := PackedFloat32Array()
		for step: int in line.size():
			var s := float(step) / (line.size() - 1)
			widths.append(lerpf(arm[3], arm[4], pow(s, 0.75)) * (1.0 + 0.12 * sin(s * 17.0 + index * 2.0)))
			bends.append(4.2 * smoothstep(0.3, 0.6, s) * sin(s * 15.0 + index * 1.7))
		line = ShapeCanvas.offset(line, bends)
		for twig: int in 7:
			var s := 0.42 + 0.09 * twig
			var from := line[roundi(s * (line.size() - 1))]
			var way: Vector2 = (tip - arm[1]).normalized().rotated((0.9 if twig % 2 == 0 else -0.8) + 0.2 * sin(twig * 3.0 + index)) * (25.0 - 2.0 * twig)
			var elbow: Vector2 = from + way * 0.55 + Vector2(0, 2)
			var branch := ShapeCanvas.smooth(PackedVector2Array([from, elbow, from + way + Vector2(0, -3)]), 4)
			_paint_wood(pen, bark, branch, _taper(branch.size(), 1.7, 0.1), 0.45)
			for leaf: int in 7:
				var own := leaf + twig * 7.0 + index * 35.0
				_paint_leaf(pen, branch[mini(leaf + 2, branch.size() - 1)], PI * (0.22 + 0.56 * FxPen.rnd(own)) + 0.1 * sin(time + own), 4.5 + 3.0 * FxPen.rnd(own + 0.5), bark.leaf.lerp(bark.dark, 0.6 * FxPen.rnd(own * 3.0)))
			# Beards of moss.
			if twig % 2 == 1:
				_paint_fibre(pen, bark.leaf.darkened(0.2), elbow, 0.3, 13.0 + 6.0 * FxPen.rnd(index * 7 + twig), 0.8, time * 0.6 + index)
		lines.append(line)
		halves.append(widths)
	# Its feet run out over the ground.
	for index: int in 6:
		var side := -1.0 if index < 3 else 1.0
		var far := 30.0 + 13.0 * (index % 3)
		var line := ShapeCanvas.smooth(PackedVector2Array([Vector2(side * 9, -22 + 4 * (index % 3)), Vector2(side * 22, -7), Vector2(side * far * 0.8, -1.5 + index % 3), Vector2(side * far, 2 + index % 3)]), 6)
		_paint_wood(pen, bark, line, _taper(line.size(), 7.5, 0.8), 0.7)
	var trunk := ShapeCanvas.smooth(PackedVector2Array([Vector2(-27, 2), Vector2(-20, -10), Vector2(-17, -34), Vector2(-19, -58), Vector2(-15, -76), Vector2(-17, -88), Vector2(-7, -92), Vector2(2, -93), Vector2(10, -91), Vector2(18, -86), Vector2(15, -74), Vector2(18, -54), Vector2(16, -30), Vector2(20, -9), Vector2(28, 2), Vector2(9, -1), Vector2(-9, 0)]), 5)
	# All the ink first, so that the arms grow out of the trunk with no line
	# between.
	for index: int in lines.size():
		_paint_ink(pen, bark, lines[index], halves[index], 0.8)
	pen.canvas.stroke_behind(trunk, bark.ink, 1.0)
	pen.fill(trunk, bark.main)
	pen.canvas.push_clip(trunk)
	pen.fill(PackedVector2Array([Vector2(-32, 4), Vector2(-26, -90), Vector2(-16, -91), Vector2(-11, -60), Vector2(-9, -28), Vector2(-15, 4)]), bark.dark)
	for index: int in 15:
		var x := -18.0 + 2.7 * index
		var top := -90.0 + 40.0 * FxPen.rnd(index + 70)
		var groove := ShapeCanvas.smooth(PackedVector2Array([Vector2(x * 1.3, 2), Vector2(x + 2.0 * sin(index * 2.0), lerpf(0.0, top, 0.45)), Vector2(x * 0.95, top)]), 5)
		var is_lit := index > 8 and index % 2 == 0
		pen.canvas.stroke(groove, false, Color(bark.pale if is_lit else bark.ink, 0.6 if is_lit else 0.55), 0.7 + 0.8 * FxPen.rnd(index))
	pen.canvas.pop_clip(1)
	# They run out to a point down the trunk, like strands of it.
	for index: int in lines.size():
		for step: int in 8:
			halves[index][step] *= sin(PI / 2.0 * step / 8.0)
		_paint_body(pen, bark, lines[index], halves[index])
	_paint_hollow(pen, bark, time, wake)
	_paint_cloth(pen, bark, time)
	pen.canvas.transform = home


static func _paint_hollow(pen: FxPen, bark: Bark, time: float, wake: float) -> void:
	var lip := ShapeCanvas.smooth(PackedVector2Array([Vector2(-1, -9), Vector2(-9, -15), Vector2(-10, -30), Vector2(-7, -45), Vector2(1, -53), Vector2(8, -44), Vector2(11, -29), Vector2(8, -14)]), 6)
	for index: int in lip.size():
		lip[index] += (lip[index] - Vector2(0.5, -31)).normalized() * (0.9 * sin(index * 0.9) + 0.6 * sin(index * 2.3))
	pen.canvas.stroke_behind(lip, bark.ink, 0.7)
	pen.fill(lip, bark.pale.lerp(bark.main, 0.45))
	var hole := ShapeCanvas.smooth(PackedVector2Array([Vector2(0, -12), Vector2(-6, -17), Vector2(-7, -30), Vector2(-4, -43), Vector2(1, -49), Vector2(6, -42), Vector2(8, -29), Vector2(6, -16)]), 6)
	pen.fill(hole, bark.hollow)
	pen.canvas.push_clip(hole)
	if wake > 0.0:
		# Embers deep inside: rows of ever smaller and brighter light.
		for index: int in 9:
			pen.oval(Vector2(0.5, -13), Vector2(11.0, 30.0) * (1.0 - index * 0.1), Color(bark.ember, wake * (0.075 + 0.02 * sin(time * 3.7))))
	# Splinters like teeth.
	for index: int in 7:
		var y := -17.0 - 4.4 * index
		var side := -1.0 if index % 2 == 0 else 1.0
		pen.fill(PackedVector2Array([Vector2(side * 9, y - 1.7), Vector2(side * (3.4 + 1.4 * FxPen.rnd(index)), y + 0.6), Vector2(side * 9, y + 1.9)]), bark.dark)
	pen.canvas.pop_clip(1)


# What people tie round a tree they are afraid of.
static func _paint_cloth(pen: FxPen, bark: Bark, time: float) -> void:
	var top := PackedVector2Array([Vector2(-18.2, -65), Vector2(-8, -61.5), Vector2(6, -61), Vector2(17.6, -64)])
	var bottom := PackedVector2Array([Vector2(-18.6, -60), Vector2(-8, -56), Vector2(6, -55.6), Vector2(18, -59.4)])
	pen.strip(ShapeCanvas.smooth(top, 4), ShapeCanvas.smooth(bottom, 4), bark.cloth)
	pen.canvas.stroke(ShapeCanvas.smooth(bottom, 4), false, bark.cloth.darkened(0.45), 0.6)
	for index: int in 2:
		var tip := Vector2(9.0 + 4.0 * index + 1.6 * sin(time * 1.3 + index), -40.0 + 5.0 * index)
		pen.fill(PackedVector2Array([Vector2(9, -60), Vector2(13, -60), tip + Vector2(2.4, 0), tip + Vector2(0.6, -2), tip + Vector2(-2, 0.6)]), bark.cloth.darkened(0.12 + 0.16 * index))


static func _paint_leaf(pen: FxPen, from: Vector2, angle: float, long: float, color: Color) -> void:
	var way := Vector2.from_angle(angle) * long
	var out := way.orthogonal() * 0.2
	pen.fill(PackedVector2Array([from, from + way * 0.35 + out, from + way, from + way * 0.4 - out]), color)


# A length of wood.
static func _paint_wood(pen: FxPen, bark: Bark, middle: PackedVector2Array, widths: PackedFloat32Array, line: float) -> void:
	_paint_ink(pen, bark, middle, widths, line)
	_paint_body(pen, bark, middle, widths)


static func _paint_ink(pen: FxPen, bark: Bark, middle: PackedVector2Array, widths: PackedFloat32Array, line: float) -> void:
	# The ink runs out with the wood, or the tip would be blunt.
	var around := PackedFloat32Array()
	for index: int in widths.size():
		around.append(widths[index] + line * minf(1.0, 4.0 * (1.0 - float(index) / (widths.size() - 1)) + 0.15))
	pen.strip(_beside(middle, around, 1.0), _beside(middle, around, -1.0), bark.ink)


# The side away from the light, a lit edge, and grooves.
static func _paint_body(pen: FxPen, bark: Bark, middle: PackedVector2Array, widths: PackedFloat32Array) -> void:
	pen.strip(_beside(middle, widths, 1.0), _beside(middle, widths, -1.0), bark.main)
	# Whichever edge is lower or on the left has the shade.
	var away := 1.0 if (middle[0] - middle[-1]).orthogonal().dot(Vector2(1, -1)) > 0.0 else -1.0
	pen.strip(_beside(middle, widths, away), _beside(middle, widths, away * 0.15), bark.dark)
	pen.strip(_beside(middle, widths, -away * 0.72), _beside(middle, widths, -away * 0.52), bark.pale)
	# Grooves that wander along it.
	for index: int in 2:
		var from := PackedFloat32Array()
		var to := PackedFloat32Array()
		for step: int in widths.size():
			var at := 0.45 * sin(step * 0.8 + index * 2.6) - away * 0.1
			from.append(widths[step] * (at - 0.05))
			to.append(widths[step] * (at + 0.05))
		pen.strip(ShapeCanvas.offset(middle, from), ShapeCanvas.offset(middle, to), bark.ink)


static func _beside(middle: PackedVector2Array, widths: PackedFloat32Array, part: float) -> PackedVector2Array:
	var offsets := PackedFloat32Array()
	for width: float in widths:
		offsets.append(width * part)
	return ShapeCanvas.offset(middle, offsets)


static func _taper(count: int, from: float, to: float) -> PackedFloat32Array:
	var widths := PackedFloat32Array()
	for index: int in count:
		widths.append(lerpf(from, to, pow(float(index) / (count - 1), 0.8)))
	return widths


static func _paint_fibre(pen: FxPen, color: Color, from: Vector2, out: float, long: float, half: float, time: float) -> void:
	var tip := from + Vector2(out * long * 0.7 + 0.12 * long * sin(time * 1.9), long)
	var line := ShapeCanvas.smooth(PackedVector2Array([from, from + Vector2(out * long * 0.65, long * 0.3), tip]), 4)
	var widths := _taper(line.size(), half, 0.08)
	pen.strip(_beside(line, widths, 1.0), _beside(line, widths, -1.0), color)


# Earth pushed up where it came out.
static func _paint_mound(pen: FxPen, bark: Bark, foot: Vector2, half: float, seed: float) -> void:
	pen.oval(foot + Vector2(0, half * 0.55), Vector2(half * 2.5, half * 0.75), Color(bark.ink, 0.55))
	for index: int in 7:
		var x := (index - 3) * half * 0.62
		var radius := half * (0.34 + 0.3 * FxPen.rnd(seed + index * 3.0))
		pen.oval(foot + Vector2(x, half * (0.42 + 0.2 * FxPen.rnd(seed + index))), Vector2(radius * 1.25, radius * 0.8), bark.earth.lerp(bark.pale, 0.22 * FxPen.rnd(seed + index * 7.0)))


# Thrown up as they break out, and gone again.
static func _paint_clods(pen: FxPen, bark: Bark, age: float, seed: float) -> void:
	const FALL: float = 330.0
	if age > 1.1:
		return
	for index: int in 14:
		var way := Vector2((FxPen.rnd(seed + index) - 0.5) * 120.0, -70.0 - 110.0 * FxPen.rnd(seed + index * 3.0))
		var spot := way * age + Vector2(0, FALL * age * age / 2.0)
		if spot.y < 4.0:
			pen.dot(spot, 1.2 + 2.0 * FxPen.rnd(seed + index * 5.0), bark.earth)
