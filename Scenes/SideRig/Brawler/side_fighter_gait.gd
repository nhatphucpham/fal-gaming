class_name SideFighterGait
extends SideGait
## How a strong man goes: long steps, arms swinging freely from the
## shoulder, elbows open. He runs bent ahead with high knees and fists.

const _RUN: Array[Vector4] = [Vector4(RUN_DOWN, -25, 5.5, 48), Vector4(0.46, -28, 16, 72), Vector4(0.6, -14, 20.5, 56), Vector4(0.74, 9, 16, 20), Vector4(0.87, 24, 9.5, -6), Vector4(1, 15.1, 0, -9)]
const _WALK_BEAT: float = 1.75
const _RUN_BEAT: float = 0.95
## How far hips move sideways on the spot, walking and running.
const _HIP_WALK: float = 1.5
const _HIP_RUN: float = 1.1


func _init() -> void:
	walk_stride = 66.0
	glide = _RUN
	run_ahead = Vector2(15.1, 18.0)
	run_back = Vector2(40.1, 46.0)
	run_heel = Vector2(9.0, 9.0)


func make_walk(phase: float) -> SidePose:
	var pose := SidePose.new()
	var v := pose.v
	_place_walk_feet(pose, phase)
	var dip := TAU * (phase - 0.02) * 2.0
	v[SidePose.HY] = 49.15 - 1.05 * cos(dip) - 0.2 * cos(dip * 2.0)
	v[SidePose.SP] = 2.0
	v[SidePose.BD] = 0.5
	v[SidePose.HD] = -1.5
	v[SidePose.TW] = 0.16 * sin(TAU * phase - _WALK_BEAT)
	for side: int in 2:
		var at := TAU * phase - _WALK_BEAT + PI * side
		v[SidePose.U + side] = (-4.0 if side == SideRig.NEAR else -2.0) + 27.0 * sin(at)
		v[SidePose.L + side] = v[SidePose.U + side] + 9.0 + 6.0 * sin(at - 0.45)
		v[SidePose.W + side] = -5.0 * cos(at - 0.5)
		v[SidePose.OPEN + side] = 0.6
	return pose


func make_walk_facing(phase: float, aim: float) -> SidePose:
	return _turn(make_walk(phase), phase, aim, _HIP_WALK)


func make_run(phase: float, effort: float, low: float) -> SidePose:
	var pose := SidePose.new()
	var v := pose.v
	for side: int in 2:
		_place_run_foot(pose, side, fposmod(phase + 0.5 * side, 1.0), effort)
		var at := TAU * phase + PI * side
		v[SidePose.U + side] = -14.0 + (41.0 + 12.0 * effort) * sin(at - _RUN_BEAT)
		v[SidePose.L + side] = v[SidePose.U + side] + 44.0 + 12.0 * effort + 17.0 * sin(at - 1.35)
		v[SidePose.W + side] = -9.0 * cos(at - 1.4)
	v[SidePose.MOOD] = 1.0
	v[SidePose.TW] = lerpf(0.55, 0.75, effort) * sin(TAU * phase - _RUN_BEAT)
	v[SidePose.HX] = 4.0 * effort + 2.5 * low
	v[SidePose.HY] = lerpf(47.2, 45.6, effort) - 4.4 * low
	v[SidePose.Y] = 1.6 * (1.0 - cos(TAU * (phase - RUN_DOWN / 2.0) * 2.0))
	v[SidePose.SP] = lerpf(15.0, 27.0, effort) + 9.0 * low
	v[SidePose.BD] = lerpf(5.0, 8.0, effort) + 3.0 * low
	v[SidePose.HD] = lerpf(-11.0, -20.0, effort) - 6.0 * low
	v[SidePose.GHOST] = 1.0 if effort > 0.85 else 0.0
	v[SidePose.RUSH] = effort
	return pose


func make_run_facing(phase: float, aim: float) -> SidePose:
	return _turn(make_run(phase, 0.0, 0.0), phase, aim, _HIP_RUN)


func _turn(pose: SidePose, phase: float, aim: float, hip: float) -> SidePose:
	_face(pose, aim)
	pose.v[SidePose.HZ] = hip * sin(TAU * (phase - 0.05))
	return pose
