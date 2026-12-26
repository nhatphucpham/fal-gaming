class_name SideStoutGait
extends SideGait
## How a stout man goes: leaning back against his belly, short steps with
## the feet apart, his weight rolling from leg to leg. He runs with low
## knees and lands heavily. Arms hang from the shoulder and swing wide of
## the belly, elbows almost straight.

const _RUN: Array[Vector4] = [Vector4(RUN_DOWN, -19, 4.4, 42), Vector4(0.47, -23, 12, 64), Vector4(0.61, -10, 14.5, 48), Vector4(0.76, 8, 9, 14), Vector4(0.89, 16.4, 3.8, -4), Vector4(1, 11, 0, -6)]
const _WALK_BEAT: float = 1.7
const _RUN_BEAT: float = 1.35
## How far hips go sideways on the spot, walking and running.
const _HIP_WALK: float = 2.2
const _HIP_RUN: float = 1.6


func _init() -> void:
	glide = _RUN
	run_ahead = Vector2(11.0, 15.0)
	run_back = Vector2(30.0, 39.0)


func make_walk(phase: float) -> SidePose:
	var pose := SidePose.new()
	var v := pose.v
	_place_walk_feet(pose, phase, -1.8)
	v[SidePose.HY] = 49.2 - 1.0 * cos(TAU * (phase - 0.02) * 2.0)
	v[SidePose.SP] = -4.0
	v[SidePose.BD] = 1.0
	v[SidePose.HD] = 1.0 + cos(TAU * phase * 2.0)
	v[SidePose.TW] = 0.4 * sin(TAU * phase - _WALK_BEAT)
	for side: int in 2:
		var at := TAU * phase - _WALK_BEAT + PI * side
		v[SidePose.U + side] = -3.0 + 27.0 * sin(at)
		v[SidePose.L + side] = v[SidePose.U + side] + 8.0 + 6.0 * sin(at - 0.45)
		v[SidePose.W + side] = -8.0 * cos(at - 0.7)
		v[SidePose.OPEN + side] = 1.0
	return pose


func make_walk_facing(phase: float, aim: float) -> SidePose:
	return _sway(make_walk(phase), phase, aim, _HIP_WALK, 0.04)


func make_run(phase: float, effort: float, low: float) -> SidePose:
	var pose := SidePose.new()
	var v := pose.v
	for side: int in 2:
		_place_run_foot(pose, side, fposmod(phase + 0.5 * side, 1.0), effort)
		var at := TAU * phase - _RUN_BEAT + PI * side
		v[SidePose.U + side] = -6.0 + (40.0 + 8.0 * effort) * sin(at)
		v[SidePose.L + side] = v[SidePose.U + side] + 27.0 + 14.0 * effort + 17.0 * sin(at - 0.45)
		v[SidePose.W + side] = -9.0 * cos(at - 0.7)
		v[SidePose.OPEN + side] = lerpf(1.0, 0.4, effort)
	v[SidePose.MOOD] = 1.0 if effort > 0.25 or low > 0.5 else 0.0
	v[SidePose.TW] = 0.6 * sin(TAU * phase - _RUN_BEAT)
	v[SidePose.HX] = 3.0 * effort + 2.0 * low
	v[SidePose.HY] = lerpf(47.6, 46.2, effort) - 4.0 * low
	v[SidePose.Y] = 1.5 * (1.0 - cos(TAU * (phase - RUN_DOWN / 2.0) * 2.0))
	v[SidePose.SP] = lerpf(3.0, 16.0, effort) + 9.0 * low
	v[SidePose.BD] = lerpf(3.0, 6.0, effort) + 3.0 * low
	v[SidePose.HD] = lerpf(-5.0, -13.0, effort) - 5.0 * low
	v[SidePose.GHOST] = 1.0 if effort > 0.85 else 0.0
	v[SidePose.RUSH] = effort
	return pose


func make_run_facing(phase: float, aim: float) -> SidePose:
	return _sway(make_run(phase, 0.0, 0.0), phase, aim, _HIP_RUN, 0.035)


func _sway(pose: SidePose, phase: float, aim: float, hip: float, roll: float) -> SidePose:
	_face(pose, aim)
	pose.v[SidePose.HZ] = hip * sin(TAU * phase - 0.3)
	pose.v[SidePose.ROLL] = roll * sin(TAU * phase - 0.5)
	return pose
