class_name SideScholarGait
extends SideGait
## How a slender man goes: upright, unhurried, arms swinging easily from the
## shoulder; he runs lightly, and a sprint bends him ahead.

const _RUN: Array[Vector4] = [Vector4(RUN_DOWN, -20, 3.6, 42), Vector4(0.46, -24, 17.3, 78), Vector4(0.6, -13.5, 21, 60), Vector4(0.74, 5.8, 14.4, 16), Vector4(0.88, 18.3, 5.8, -6), Vector4(1, 14, 0, 0)]
const _WALK_BEAT: float = 1.6
const _RUN_BEAT: float = 1.05
const _HIP_WALK: float = 1.4
const _HIP_RUN: float = 1.0


func _init() -> void:
	glide = _RUN
	run_ahead = Vector2(14.0, 18.0)
	run_back = Vector2(34.0, 44.0)
	run_heel = Vector2(0.0, 9.0)


func make_walk(phase: float) -> SidePose:
	var pose := SidePose.new()
	var v := pose.v
	_place_walk_feet(pose, phase)
	var turn := TAU * phase
	v[SidePose.HY] = 49.5 - 0.87 * cos((turn - 0.12) * 2.0)
	v[SidePose.SP] = 1.0
	v[SidePose.HD] = -1.0 + 0.8 * cos(turn * 2.0)
	v[SidePose.TW] = 0.3 * sin(turn - 1.75)
	for side: int in 2:
		var at := turn - _WALK_BEAT + PI * side
		v[SidePose.U + side] = -1.0 + 24.0 * sin(at)
		v[SidePose.L + side] = v[SidePose.U + side] + 5.0 + 4.0 * sin(at - 0.6)
		v[SidePose.W + side] = -8.0 * cos(at - 0.6)
		v[SidePose.OPEN + side] = 1.0
	return pose


func make_walk_facing(phase: float, aim: float) -> SidePose:
	return _turn(make_walk(phase), phase, aim, _HIP_WALK)


func make_run(phase: float, effort: float, low: float) -> SidePose:
	var pose := SidePose.new()
	var v := pose.v
	var turn := TAU * phase
	for side: int in 2:
		_place_run_foot(pose, side, fposmod(phase + 0.5 * side, 1.0), effort)
		var at := turn - _RUN_BEAT + PI * side
		v[SidePose.U + side] = lerpf(-4.0, -12.0, effort) + (40.0 + 12.0 * effort) * sin(at)
		v[SidePose.L + side] = v[SidePose.U + side] + lerpf(40.0, 54.0, effort) + 16.0 * sin(at - 0.6)
		v[SidePose.W + side] = -8.0 * cos(at - 0.6)
	v[SidePose.MOOD] = 1.0 if effort > 0.25 or low > 0.5 else 0.0
	v[SidePose.TW] = lerpf(0.6, 0.8, effort) * sin(turn - 0.95)
	v[SidePose.HX] = 4.0 * effort + 2.5 * low
	v[SidePose.HY] = lerpf(46.7, 45.6, effort) - 4.4 * low - 1.9 * cos((turn - TAU * 0.17) * 2.0)
	v[SidePose.SP] = lerpf(9.0, 25.0, effort) + 10.0 * low
	v[SidePose.BD] = lerpf(4.0, 7.0, effort) + 3.0 * low
	v[SidePose.HD] = lerpf(-8.0, -19.0, effort) - 6.0 * low
	v[SidePose.GHOST] = 1.0 if effort > 0.85 else 0.0
	v[SidePose.RUSH] = effort
	return pose


func make_run_facing(phase: float, aim: float) -> SidePose:
	return _turn(make_run(phase, 0.0, 0.0), phase, aim, _HIP_RUN)
