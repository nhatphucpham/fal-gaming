class_name SideTigerFx
extends RefCounted
## The tiger of the spear's last blow: its eye and stripes glow behind the
## fighter while flames gather at the point, then it leaps out with the
## thrust, bites, and is gone in three marks of its claws.
## [codeblock]
## SideTigerFx.paint_strike(canvas, SideFx.new(&"tiger", Vector2(126.0, -74.0)), false)
## [/codeblock]

## Of the strike, in frames.
const BITE: float = 11.0
const GONE: float = 9.0
const ZOOM: float = 1.32
const _INK := SidePalette.INK
## Flames of its body: where one starts and ends, and how wide it is.
const _FLAMES: PackedVector3Array = [Vector3(-14, -5, 1), Vector3(2, 5, 0.86), Vector3(-26, -21, 0.5), Vector3(10, 17, 0.5)]
const _SPARKS: int = 26


static func paint_strike(canvas: ShapeCanvas, fx: SideFx, is_front: bool) -> void:
	var before := canvas.transform
	if is_front:
		_paint_bite(canvas, fx.age)
		_paint_claws(canvas, fx.age - BITE - 6.0)
		_paint_sparks(canvas, fx.age)
	else:
		_paint_leap(canvas, fx.age)
	canvas.transform = before


## Behind the fighter in the dark; `fx.size` frames long.
static func paint_shadow(canvas: ShapeCanvas, fx: SideFx, is_front: bool) -> void:
	const SHOWN: float = 0.9
	const SIZE: float = 1.15
	var seen := clampf((fx.age - 6.0) / 14.0, 0.0, 1.0) * clampf((fx.size + 2.0 - fx.age) / 4.0, 0.0, 1.0)
	if is_front or seen <= 0.0:
		return
	var before := canvas.transform
	var at := Vector2(sin(fx.age * 0.9) * 0.5, -3.0 * SideKeys.ease_value("o", clampf(fx.age / fx.size, 0.0, 1.0)))
	canvas.transform = before * Transform2D(0.0, Vector2(SIZE, SIZE), 0.0, at)
	SideTigerHead.paint_glow(canvas, 0.25 + 0.5 * clampf((fx.age - fx.size + 14.0) / 12.0, 0.0, 1.0), SHOWN * seen)
	canvas.transform = before


## Flames drawn to the blade over `frames`.
static func paint_gather(canvas: ShapeCanvas, blade: Vector2, age: float, frames: float) -> void:
	for index: int in _SPARKS:
		var part := (age - float(index) / _SPARKS * frames * 0.86) / 11.0
		if part <= 0.0 or part >= 1.0:
			continue
		var at := blade + (Vector2.from_angle(SideFx.scatter(index * 3.7) * TAU + part * 2.2) * Vector2(1.0, 0.8)) * (5.0 + 46.0 * (1.0 - part * part))
		_paint_spark(canvas, Vector2(at.x, minf(-2.0, at.y)), 2.6 * sin(part * PI), 1.6, index)
	var gathered := clampf(age / frames, 0.0, 1.0)
	if gathered <= 0.2:
		return
	var size := 0.4 + gathered + 0.1 * sin(age * 1.7)
	for layer: Array in [[8.0, SideTigerHead.DEEP], [5.6, SideTigerHead.FUR], [3.0, SideTigerHead.PALE]]:
		var wide: float = layer[0]
		var flame := PackedVector2Array()
		for index: int in 8:
			flame.append(blade + Vector2(9.0 - index * 4.6 * size * (wide / 8.0 + 0.3), sin(index * 0.9 - age * 0.8) * index * 0.4))
		var width := func(t: float) -> float: return wide * size * sin(PI * clampf(0.16 + t * 0.84, 0.0, 1.0))
		canvas.fill(SideBrush.band(flame, width, width).get_outline(), layer[1])


static func _paint_leap(canvas: ShapeCanvas, age: float) -> void:
	var out := clampf((age - BITE - 5.0) / GONE, 0.0, 1.0)
	if out >= 1.0:
		return
	var before := canvas.transform
	var ahead := 3.5 + 3.0 * SideKeys.ease_value("o", clampf((age - BITE) / 4.0, 0.0, 1.0))
	if age < 4.0:
		ahead = -92.0 * (1.0 - SideKeys.ease_value("o", (age + 1.0) / 5.0))
	elif age < BITE:
		ahead = (age - 4.0) * 0.5
	if out > 0.0:
		canvas.push_clip(_get_rest(out))
	canvas.transform = before * Transform2D(0.0, Vector2(ZOOM, ZOOM), 0.0, Vector2(ahead, sin(age * 3.0) * 1.6 if age > BITE and age < BITE + 5.0 else 0.0))
	_paint_body(canvas, age)
	SideTigerHead.paint(canvas, _get_gape(age))
	canvas.transform = before
	if out > 0.0:
		canvas.pop_clip(1)
	if age > 2.0 and age < BITE - 1.0:
		_paint_roar(canvas, (age - 2.0) / 7.0)


static func _get_gape(age: float) -> float:
	if age < 3.0:
		return 0.35 + 0.25 * age
	if age < BITE - 2.0:
		return 1.0 + 0.05 * sin(age * 2.6)
	return 0.45 if age < BITE else 0.06


# It goes from the tail to the head, with a ragged edge.
static func _get_rest(out: float) -> PackedVector2Array:
	const TEETH: int = 12
	var edge := -170.0 + 250.0 * out
	var area := PackedVector2Array()
	for index: int in TEETH + 1:
		area.append(Vector2(edge + (26.0 if index % 2 == 1 else 0.0) + 9.0 * sin(index * 2.3), -110.0 + index * 18.0))
	area.append_array([Vector2(240.0, 110.0), Vector2(240.0, -110.0)])
	return area


static func _paint_body(canvas: ShapeCanvas, age: float) -> void:
	var length := 92.0 + 20.0 * minf(1.0, age / 3.0)
	var layers: Array[Array] = [[17.0, SideTigerHead.DEEP, 0.0, 1.0], [12.4, SideTigerHead.FUR, 0.5, 0.92], [5.6, SideTigerHead.LIT, 1.0, 0.8]]
	for layer: Array in layers:
		for flame: Vector3 in _FLAMES:
			var line := PackedVector2Array()
			for index: int in 9:
				var t := index / 8.0
				line.append(Vector2(-20.0 - t * length * float(layer[3]) * (0.7 + 0.3 * flame.z), lerpf(flame.x, flame.y, t) + _get_wave(t, age, float(layer[2]) + flame.x)))
			var width := func(t: float) -> float: return layer[0] * flame.z * pow(1.0 - t, 0.8) + 0.1
			canvas.fill(SideBrush.band(line, width, width).get_outline(), layer[1])
	for index: int in 4:
		var x := -42.0 - index * 12.0
		var tall := 13.0 - index * 2.4
		var y := -6.0 + _get_wave((-x - 20.0) / length, age, 0.0)
		canvas.fill([Vector2(x, y - tall), Vector2(x + 5.0, y - tall - 0.6), Vector2(x - 3.0, y + 1.0)], _INK)
		canvas.fill([Vector2(x - 5.0, y + tall), Vector2(x, y + tall + 0.4), Vector2(x - 5.0, y + 3.0)], _INK)


static func _get_wave(t: float, age: float, shift: float) -> float:
	return sin(t * 5.0 - age * 0.7 + shift) * 3.4 * t


static func _paint_roar(canvas: ShapeCanvas, since: float) -> void:
	const ARCS: int = 3
	const STEPS: int = 10
	for index: int in ARCS:
		var t := fposmod(since + float(index) / ARCS, 1.0)
		var arc := PackedVector2Array()
		for step: int in STEPS + 1:
			arc.append(Vector2(26.0, 6.0) + Vector2.from_angle(lerpf(-0.62, 0.5, float(step) / STEPS)) * (40.0 + 46.0 * t))
		canvas.stroke(arc, false, SideTigerHead.PALE, 3.4 * (1.0 - t))


static func _paint_bite(canvas: ShapeCanvas, age: float) -> void:
	const RAYS: int = 10
	if age < BITE or age >= BITE + 5.0:
		return
	var t := (age - BITE) / 5.0
	for index: int in RAYS:
		var way := Vector2.from_angle(index * TAU / RAYS + 0.2)
		var side := way.orthogonal() * -5.0 * (1.0 - t)
		var start := Vector2(40.0, 0.0) + way * (14.0 + 26.0 * t)
		canvas.fill([start + side, start + way * (36.0 + 26.0 * SideFx.scatter(index + 3.0)) * (0.5 + 0.5 * t), start - side], Color.WHITE)


# Three marks torn aslant through the target.
static func _paint_claws(canvas: ShapeCanvas, age: float) -> void:
	const STEPS: int = 12
	if age < 0.0 or age >= 26.0:
		return
	for index: int in 3:
		var drawn := clampf((age - index * 1.5) / 4.0, 0.0, 1.0)
		var faded := clampf((age - 11.0 - index) / 13.0, 0.0, 1.0)
		if drawn <= 0.0 or faded >= 1.0:
			continue
		var from := SideKeys.ease_value("q", faded) * 0.5
		var mark := PackedVector2Array()
		for step: int in STEPS + 1:
			var t := lerpf(from, drawn, float(step) / STEPS)
			mark.append(Vector2(50.0 + index * 15.0 - 56.0 * t - 15.0 * sin(t * PI), -54.0 + index * 9.0 + 98.0 * t))
		for layer: Array in [[7.4, _INK], [5.6, SideTigerHead.FUR], [2.9, SideTigerHead.PALE]]:
			var width := func(t: float) -> float: return layer[0] * pow(sin(PI * clampf(t * 0.94 + 0.03, 0.0, 1.0)), 0.7) * (1.0 - faded)
			canvas.fill(SideBrush.band(mark, width, width).get_outline(), layer[1])


static func _paint_sparks(canvas: ShapeCanvas, age: float) -> void:
	for index: int in _SPARKS:
		var number := index * 4.3 + 7.0
		var t := (age - BITE - SideFx.scatter(number) * 12.0) / (20.0 + 18.0 * SideFx.scatter(number + 1.0))
		if t <= 0.0 or t >= 1.0:
			continue
		var away := 12.0 + 62.0 * SideKeys.ease_value("o", t) * (0.4 + SideFx.scatter(number + 3.0))
		var at := Vector2(34.0, -26.0 * t * t) + Vector2.from_angle(SideFx.scatter(number + 2.0) * TAU) * Vector2(1.0, 0.8) * away
		_paint_spark(canvas, at, (1.4 + 2.6 * SideFx.scatter(number + 4.0)) * (1.0 - t), 1.7, index)


static func _paint_spark(canvas: ShapeCanvas, at: Vector2, radius: float, tall: float, index: int) -> void:
	canvas.fill([at - Vector2(0.0, radius * tall), at + Vector2(radius, 0.0), at + Vector2(0.0, radius * tall), at - Vector2(radius, 0.0)], SideTigerHead.PALE if index % 3 == 0 else SideTigerHead.FUR)
