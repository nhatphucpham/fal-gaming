class_name SideElderGait
extends SideGait
## How old people go: short slow steps with nearly straight legs and a gentle
## swing from the shoulder. They do not run but hurry, bent ahead, with quick
## small steps; a sprint only makes it quicker.

const _HURRY_DOWN: float = 0.56
const _WALK_GROUND: float = 0.64
const _WALK_STEP: float = 39.4
const _HURRY_STEP: float = 50.3
const _WALK_BEAT: float = 1.75
const _HURRY_BEAT: float = 1.65
const _TOE: float = 7.0
const _HEEL: float = -2.2
## Swinging feet: [phase, x, lift, toe drop]; the ends join the ground.
const _WALK_SWING: Array[Vector4] = [Vector4(_WALK_GROUND, 0, 0, 0), Vector4(0.74, -10.3, 3.7, 34), Vector4(0.86, 2.8, 2.4, 8), Vector4(0.95, 9.8, 1.1, -8), Vector4(1, 0, 0, 0)]
const _HURRY_SWING: Array[Vector4] = [Vector4(_HURRY_DOWN, 0, 0, 0), Vector4(0.67, -14.2, 6.6, 46), Vector4(0.8, 0, 5.5, 16), Vector4(0.92, 10.3, 2, -4), Vector4(1, 0, 0, 0)]
const _HIP_SWAY: float = 1.0


func _init() -> void:
	walk_stride = _WALK_STEP


func get_run_stride(_effort: float) -> float:
	return _HURRY_STEP


func make_walk(phase: float) -> SidePose:
	var pose := SidePose.new()
	var v := pose.v
	var at := TAU * phase
	_place_feet(pose, phase, false)
	v[SidePose.SP] = 6.0 + 0.8 * cos(at * 2.0 - 0.6)
	v[SidePose.BD] = 1.0
	v[SidePose.HD] = -3.0 + 1.4 * cos(at * 2.0 + 0.6)
	v[SidePose.HY] = 49.55 - 0.77 * cos((at - 0.12) * 2.0)
	v[SidePose.TW] = 0.4 * sin(at - _WALK_BEAT)
	_swing_arms(pose, at - _WALK_BEAT, Vector4(20.0, 8.0, 5.0, 1.0))
	_stay_in_reach(pose, phase, _WALK_GROUND)
	return pose


func make_walk_facing(phase: float, aim: float) -> SidePose:
	return _turn(make_walk(phase), phase, aim, _HIP_SWAY)


func make_run(phase: float, effort: float, low: float) -> SidePose:
	var pose := SidePose.new()
	var v := pose.v
	var at := TAU * phase
	_place_feet(pose, phase, true)
	v[SidePose.SP] = 13.0 + 5.0 * effort + 5.0 * low
	v[SidePose.BD] = 4.0
	v[SidePose.HD] = -12.0 - 3.0 * effort + 1.5 * cos(at * 2.0)
	v[SidePose.HY] = 47.9 - 0.87 * cos((at - 0.2) * 2.0) - 2.0 * low
	v[SidePose.TW] = 0.7 * sin(at - 1.4)
	v[SidePose.LIPS] = SideElderFace.Lips.OPEN
	v[SidePose.BROW] = SideElderFace.Brow.SAD
	_swing_arms(pose, at - _HURRY_BEAT, Vector4(26.0, 15.0, 9.0, 0.3))
	_stay_in_reach(pose, phase, _HURRY_DOWN)
	return pose


func make_run_facing(phase: float, aim: float) -> SidePose:
	return _turn(make_run(phase, 0.0, 0.0), phase, aim, _HIP_SWAY)


# `swing`: how far from the shoulder, the elbow's bend, how much more of it
# ahead, and how open the hand is.
func _swing_arms(pose: SidePose, beat: float, swing: Vector4) -> void:
	var v := pose.v
	for side: int in 2:
		var at := beat + PI * side
		v[SidePose.U + side] = side - 1.0 + swing.x * sin(at)
		v[SidePose.L + side] = v[SidePose.U + side] + swing.y + swing.z * sin(at - 0.6)
		v[SidePose.W + side] = -7.0 * cos(at - 0.6)
		v[SidePose.OPEN + side] = swing.w


func _place_feet(pose: SidePose, phase: float, is_hurrying: bool) -> void:
	for side: int in 2:
		var foot := _step_foot(fposmod(phase + 0.5 * side, 1.0), is_hurrying)
		pose.v[SidePose.FOOT_X + side] = foot.x
		pose.v[SidePose.FOOT_Y + side] = foot.y
		pose.v[SidePose.FOOT_A + side] = foot.z


func _step_foot(u: float, is_hurrying: bool) -> Vector3:
	const STEP: float = 0.002
	var ground := _hurry_ground if is_hurrying else _walk_ground
	var down := _HURRY_DOWN if is_hurrying else _WALK_GROUND
	if u <= down:
		return ground.call(u)
	var lift: Vector3 = ground.call(down)
	var land: Vector3 = ground.call(0.0)
	var before: Vector3 = ground.call(down - STEP)
	var after: Vector3 = ground.call(STEP)
	var path := (_HURRY_SWING if is_hurrying else _WALK_SWING).duplicate()
	path[0] = Vector4(down, lift.x, lift.y, lift.z)
	path[-1] = Vector4(1.0, land.x, land.y, land.z)
	return _glide(path, u, (lift - before) / STEP, (after - land) / STEP)


func _walk_ground(u: float) -> Vector3:
	var toe := 0.0
	if u < 0.08:
		toe = -9.0 * pow(1.0 - u / 0.08, 1.5)
	elif u > 0.44:
		toe = 32.0 * pow((u - 0.44) / 0.2, 2.0)
	return _roll_over(10.9 - _WALK_STEP * u, toe)


func _hurry_ground(u: float) -> Vector3:
	var toe := 0.0
	if u < 0.06:
		toe = -6.0 * (1.0 - u / 0.06)
	elif u > 0.32:
		toe = 42.0 * pow((u - 0.32) / 0.24, 1.8)
	return _roll_over(10.9 - _HURRY_STEP * u, toe)


# On heel or toe, whichever carries: that point never moves.
func _roll_over(x: float, toe: float) -> Vector3:
	var pivot := _HEEL if toe < 0.0 else _TOE
	var turned := deg_to_rad(toe)
	return Vector3(x + pivot - (pivot * cos(turned) - 3.5 * sin(turned)), pivot * sin(turned) + 3.5 * cos(turned) - 3.5, toe)


# The hip sinks just enough for a standing leg to reach its foot.
func _stay_in_reach(pose: SidePose, phase: float, down: float) -> void:
	const LEG: float = 45.12
	const HIP_LOW: float = 5.14
	const APART: float = 1.094
	var v := pose.v
	for side: int in 2:
		if fposmod(phase + 0.5 * side, 1.0) < down:
			var off := v[SidePose.FOOT_X + side] - (APART if side == SideRig.FAR else -APART)
			v[SidePose.HY] = minf(v[SidePose.HY], v[SidePose.FOOT_Y + side] + HIP_LOW + sqrt(LEG * LEG - off * off))
