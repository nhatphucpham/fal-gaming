class_name SideInk
extends RefCounted
## A swordsman's great blow painted in ink: what the blade cuts stays in the
## air as brush strokes until the sword clicks home, then bursts into
## drops. SideFxPlayer starts it at "ink" and ends it at "burst".
## [codeblock]
## ink.follow(motion.trail)
## ink.paint(canvas)
## [/codeblock]

const _INK := Color("241c30")
const _LIGHT := Color("cfe2ff")
const _PAPER := Color("f6efdf")
const FADE_FRAMES: float = 16.0
const DROPS_FRAMES: float = 44.0
const _DROPS: int = 9


class Stroke:
	extends RefCounted
	var tips := PackedVector2Array()
	var middles := PackedVector2Array()
	## Frames since the blade left it.
	var age: float = 0.0


var travel: float
## Frames since it burst; below 0 it still hangs.
var burst_age: float = -1.0

var _strokes: Array[Stroke] = []
var _is_cutting: bool = false


func _init(at_travel: float) -> void:
	travel = at_travel


func burst() -> void:
	burst_age = 0.0


func is_over() -> bool:
	return burst_age >= DROPS_FRAMES


## Takes up where the blade went on the last step.
func follow(trail: Array[SideMotion.TrailPoint], frames: float) -> void:
	const SLOW: float = 0.8
	for stroke: Stroke in _strokes:
		stroke.age += frames
	if burst_age >= 0.0:
		burst_age += frames
		return
	if trail.size() < 2 or not trail[-1].is_cutting or trail[-1].tip.distance_to(trail[-2].tip) < SLOW:
		_is_cutting = false
		return
	if not _is_cutting:
		_is_cutting = true
		_strokes.append(Stroke.new())
		_extend(trail[-2])
	_extend(trail[-1])


func _extend(point: SideMotion.TrailPoint) -> void:
	_strokes[-1].tips.append(point.tip)
	_strokes[-1].middles.append(point.middle)
	_strokes[-1].age = 0.0


func paint_strokes(canvas: ShapeCanvas) -> void:
	var shown := 1.0 - clampf(burst_age / FADE_FRAMES, 0.0, 1.0)
	if shown <= 0.0:
		return
	for index: int in _strokes.size():
		var stroke := _strokes[index]
		if stroke.tips.size() < 3:
			continue
		var pale := 1.0 - 0.62 * clampf((stroke.age - 8.0) / 26.0, 0.0, 1.0) if burst_age < 0.0 else 1.0
		_paint_stroke(canvas, stroke, shown * pale, index * 17)


# Thick in the middle, streaked by dry hairs, with drops flung off its end.
func _paint_stroke(canvas: ShapeCanvas, stroke: Stroke, alpha: float, seed_number: int) -> void:
	var tips := ShapeCanvas.smooth(stroke.tips, 3)
	var middles := ShapeCanvas.smooth(stroke.middles, 3)
	var inner := PackedVector2Array()
	for index: int in tips.size():
		var along := minf(1.0, 0.01 + 0.95 * index / (tips.size() - 1))
		inner.append(tips[index].lerp(middles[index], 0.62 * pow(sin(PI * along), 0.7)))
	canvas.fill_strip(tips, inner, Color(_INK, 0.93 * alpha))
	var rim := PackedVector2Array()
	for index: int in tips.size():
		rim.append(tips[index].lerp(inner[index], 0.13))
	canvas.fill_strip(tips, rim, Color(_LIGHT, 0.95 * alpha))
	for hair: int in 4:
		var start := floori(tips.size() * (0.35 + 0.14 * hair))
		var line := PackedVector2Array()
		for index: int in range(start, tips.size()):
			line.append(tips[index].lerp(inner[index], 0.25 + 0.17 * hair))
		if line.size() > 3:
			canvas.stroke(line, false, Color(_PAPER, 0.75 * alpha), 0.5 + 0.25 * (hair % 2))
	var way := (stroke.tips[-1] - stroke.tips[-3]).normalized()
	for drop: int in 7:
		var away := 4.0 + SideFx.scatter(seed_number + drop) * 20.0
		var aside := (SideFx.scatter(seed_number * 3 + drop) - 0.5) * 12.0
		var at := stroke.tips[-1] + way * away + way.orthogonal() * aside
		canvas.fill(SideBrush.dot(Vector2(at.x, minf(-1.0, at.y)), 0.5 + SideFx.scatter(drop + seed_number + 5) * 1.5), Color(_INK, 0.9 * alpha))


func paint_drops(canvas: ShapeCanvas) -> void:
	if burst_age < 0.0:
		return
	var part := burst_age / DROPS_FRAMES
	var color := Color(_INK, clampf((1.0 - part) * 2.4, 0.0, 1.0))
	for index: int in _strokes.size() * _DROPS:
		var stroke := _strokes[index / _DROPS]
		var from := floori(SideFx.scatter(index + 1) * stroke.tips.size())
		var point := stroke.middles[from].lerp(stroke.tips[from], 0.6 + 0.4 * SideFx.scatter(index + 9))
		var away := 34.0 * SideKeys.ease_value("o", part) * (0.4 + SideFx.scatter(index + 7))
		point += Vector2.from_angle(SideFx.scatter(index + 4) * TAU) * away + Vector2(0.0, 38.0 * part * part)
		canvas.fill(SideBrush.dot(Vector2(point.x, minf(0.0, point.y)), (0.7 + SideFx.scatter(index) * 2.4) * (1.0 - 0.6 * part)), color)
