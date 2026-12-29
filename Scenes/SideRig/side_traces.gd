class_name SideTraces
extends RefCounted
## What a side-view figure leaves around itself: the shade under its feet,
## the crescent its sword sweeps and the lines of wind in a sprint.
## [codeblock]
## SideTraces.paint_trail(canvas, motion.trail, motion.weapon.trail_color)
## [/codeblock]

const _WIND := Color("dfe6ff")
const _WIND_LINES: int = 7
const _WIND_SEC: float = 0.217


## The body's shade; turned to or from us, each foot has its own, paler and
## smaller the higher it is lifted.
static func paint_shade(canvas: ShapeCanvas, frame: SideFrame, color: Color) -> void:
	var v := frame.pose.v
	var turned := absf(frame.sine) if frame.is_flat else 0.0
	var size := clampf(1.0 - v[SidePose.Y] / 110.0, 0.35, 1.0)
	var body := Vector2(frame.at[SideRig.PELVIS].x - 3.0 * turned, 1.6 + frame.ground_y)
	size *= frame.body.stature
	if frame.body.build != Vector3.ONE and turned < 0.75:
		# Whoever sits has it from the seat to the feet.
		var feet := (frame.at[SideRig.AN].x + frame.at[SideRig.AN_B].x) / 2.0
		body.x = lerpf(body.x, (body.x + feet * 2.0) / 3.0, minf(1.0, v[SidePose.SET]) * smoothstep(42.0, 30.0, v[SidePose.HY]))
	canvas.fill(SideBrush.ellipse(body, Vector2((21.0 - 4.0 * turned) * size, 3.8 * size)), color)
	if turned < 0.2:
		return
	for side: int in 2:
		var ankle := frame.local[SideRig.AN + side]
		var lift := maxf(0.0, -ankle.y - frame.body.ankle + v[SidePose.Y])
		var near := clampf(1.0 - lift / 34.0, 0.3, 1.0)
		var at := Vector2(frame.at[SideRig.AN + side].x - 1.6 - lift * 0.22, 0.6 + frame.ground_y)
		canvas.fill(SideBrush.ellipse(at, Vector2(6.6, 2.3) * near * frame.body.stature), Color(color, color.a * turned * near))


## From above the shade lies round the feet and under the body.
static func paint_shade_above(canvas: ShapeCanvas, frame: SideFrame, color: Color, view: AboveView) -> void:
	const HALF := Vector2(17.0, 12.0)
	var size := clampf(1.0 - frame.pose.v[SidePose.Y] / 110.0, 0.35, 1.0) * frame.body.stature
	var low := frame.stand(frame.local[SideRig.PELVIS], 0.0)
	var high := frame.stand(frame.local[SideRig.NECK], 0.0)
	var from := Vector3(low.x, 0.0, low.z)
	var to := Vector3(high.x, 0.0, high.z)
	var rings := PackedVector3Array()
	for at: Vector3 in [from, to]:
		rings.append_array(AboveView.ring(at, Vector3(HALF.x * size, 0.0, 0.0), Vector3(0.0, 0.0, HALF.y * size), 28))
	canvas.fill(AboveView.enclose(view.project_all(rings)), color)


## The same trail with every point moved to where it is seen from above,
## `aside` nearer to us than the figure's middle.
static func see_from_above(trail: Array[SideMotion.TrailPoint], view: AboveView, aside: float) -> Array[SideMotion.TrailPoint]:
	var seen: Array[SideMotion.TrailPoint] = []
	for point: SideMotion.TrailPoint in trail:
		var moved := SideMotion.TrailPoint.new()
		moved.tip = view.project(Vector3(point.tip.x, -point.tip.y, aside))
		moved.middle = view.project(Vector3(point.middle.x, -point.middle.y, aside))
		moved.is_cutting = point.is_cutting
		seen.append(moved)
	return seen


## A crescent along the way the tip just went: pointed at its tail, widest
## near the blade, white outside and `color` within.
static func paint_trail(canvas: ShapeCanvas, trail: Array[SideMotion.TrailPoint], color: Color) -> void:
	const SLOW: float = 3.6
	const STEPS: int = 3
	var tips := PackedVector2Array()
	var middles := PackedVector2Array()
	var newest := 0
	for index: int in trail.size():
		var point := trail[index]
		if not point.is_cutting:
			tips.clear()
			middles.clear()
		elif index > 0 and trail[index - 1].is_cutting and point.tip.distance_to(trail[index - 1].tip) > SLOW:
			if tips.is_empty():
				tips.append(trail[index - 1].tip)
				middles.append(trail[index - 1].middle)
			tips.append(point.tip)
			middles.append(point.middle)
			newest = index
	var age := (trail.size() - 1 - newest) / 2.0
	var fade := clampf(1.15 - age / 5.0, 0.0, 1.0)
	if tips.size() < 3 or fade <= 0.0:
		return
	tips = ShapeCanvas.smooth(tips, STEPS)
	middles = ShapeCanvas.smooth(middles, STEPS)
	var start := floori((1.0 - fade) * (tips.size() - 1) * 0.7)
	var outer := tips.slice(start)
	canvas.fill_strip(outer, _inner_edge(tips, middles, fade).slice(start), color)
	canvas.fill_strip(outer, _inner_edge(tips, middles, fade * 0.62).slice(start), Color.WHITE)


static func _inner_edge(tips: PackedVector2Array, middles: PackedVector2Array, width: float) -> PackedVector2Array:
	var edge := PackedVector2Array()
	for index: int in tips.size():
		var along := minf(1.0, float(index) / (tips.size() - 1) * 1.06)
		edge.append(tips[index].lerp(middles[index], pow(sin(along * PI * 0.62), 1.3) * width))
	return edge


## Thin lines of wind sliding back while it sprints.
static func paint_rush(canvas: ShapeCanvas, frame: SideFrame, seconds: float) -> void:
	var weight := clampf((frame.pose.v[SidePose.RUSH] - 0.3) / 0.5, 0.0, 1.0)
	if weight <= 0.0:
		return
	for line: int in _WIND_LINES:
		var along := fposmod(seconds / _WIND_SEC + _scatter(line), 1.0)
		var from := Vector2(frame.at[SideRig.PELVIS].x + 40.0 - 150.0 * along, -10.0 - 74.0 * _scatter(line + 20))
		var length := 16.0 + 22.0 * _scatter(line + 40)
		canvas.stroke(PackedVector2Array([from, from - Vector2(length, 0.0)]), false, Color(_WIND, 0.55 * weight * sin(PI * along)), 0.7 + 0.7 * _scatter(line + 60))


# The same number between 0 and 1 for the same line, always.
static func _scatter(seed_number: int) -> float:
	return fposmod(sin(seed_number * 12.9898) * 43758.5453, 1.0)
