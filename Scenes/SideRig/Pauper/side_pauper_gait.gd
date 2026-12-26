class_name SidePauperGait
extends SideGait
## How a starved man goes: feet hardly leave the ground, short steps with a
## limp on the near side, the body sinking and stooping over it while the
## standing leg stays almost straight; arms hang loose. His run is out of
## breath: stooped, dragging, arms swinging slackly.

const _WALK_DOWN: float = 0.66
const _RUN_DOWN: float = 0.4
const _WALK_BEAT: float = 1.65
const _RUN_BEAT: float = 1.3
const _WALK_AHEAD: float = 15.0
const _RUN_AHEAD: float = 13.0
const _RUN_STRIDE: float = 64.0
const _SPRINT_STRIDE: float = 88.0
const _TOE: float = 6.4
## The swinging foot, as fields of SideGait's tables; x for a whole step of
## the walk, and of the easy run.
const _SHUFFLE: Array[Vector4] = [Vector4(0.75, -13.0, 4.1, 40), Vector4(0.86, 1.5, 2.0, 9), Vector4(0.94, 13.0, 1.4, -7)]
const _DRAG: Array[Vector4] = [Vector4(0.52, -20.4, 11.6, 66), Vector4(0.65, -8.7, 13.5, 48), Vector4(0.78, 6.8, 8.7, 14), Vector4(0.9, 15.5, 3.5, -5)]
## Hip joint above the pelvis' foot line, and the longest a leg gets, at the
## clips' size.
const _HIP: float = 1.45
const _LONGEST: float = 45.2


func _init() -> void:
	walk_stride = 44.0


func get_run_stride(effort: float) -> float:
	return lerpf(_RUN_STRIDE, _SPRINT_STRIDE, effort)


func make_walk(phase: float) -> SidePose:
	var pose := SidePose.new()
	var v := pose.v
	var at := TAU * phase
	var limp := maxf(0.0, sin(at - 0.3))
	v[SidePose.SP] = 7.0 + 2.0 * limp
	v[SidePose.BD] = 4.0 + 1.4 * cos(at * 2.0)
	v[SidePose.HD] = 5.0 + 2.0 * cos(at * 2.0 + 0.6) + 2.0 * limp
	v[SidePose.TW] = 0.4 * sin(at - _WALK_BEAT)
	v[SidePose.HY] = 49.1 - 0.8 * cos((at - 0.1) * 2.0) - 0.7 * limp
	for side: int in 2:
		_place_foot(pose, side, fposmod(phase + 0.5 * side, 1.0), true, 0.0)
		_swing_arm(pose, side, at - _WALK_BEAT + PI * side, Vector2(-1.0, 19.0), Vector2(8.0, 5.0))
	_reach_ground(pose)
	return pose


func make_walk_facing(phase: float, aim: float) -> SidePose:
	return _turn(make_walk(phase), phase, aim, 0.9)


func make_run(phase: float, effort: float, low: float) -> SidePose:
	var pose := SidePose.new()
	var v := pose.v
	var at := TAU * phase
	v[SidePose.SP] = lerpf(13.0, 20.0, effort) + 9.0 * low
	v[SidePose.BD] = 4.0 + 3.0 * low
	v[SidePose.HD] = -11.0 + 3.0 * cos(at * 2.0) - 5.0 * effort - 5.0 * low
	v[SidePose.TW] = 0.8 * sin(at - _RUN_BEAT)
	v[SidePose.HX] = 3.0 * effort + 2.0 * low
	v[SidePose.HY] = 44.6 + 1.5 - 1.5 * cos((at - TAU * _RUN_DOWN / 2.0) * 2.0) - 3.0 * low
	v[SidePose.RUSH] = effort
	for side: int in 2:
		_place_foot(pose, side, fposmod(phase + 0.5 * side, 1.0), false, effort)
		_swing_arm(pose, side, at - _RUN_BEAT + PI * side, Vector2(-7.0, 29.0 + 8.0 * effort), Vector2(32.0 + 8.0 * effort, 10.0))
	_reach_ground(pose)
	return pose


func make_run_facing(phase: float, aim: float) -> SidePose:
	return _turn(make_run(phase, 0.0, 0.0), phase, aim, 0.6)


func _turn(pose: SidePose, phase: float, aim: float, hip: float) -> SidePose:
	_face(pose, aim)
	pose.v[SidePose.HZ] = hip * sin(TAU * (phase - 0.05))
	return pose


# `upper` and `bend`: middle and swing of the upper arm and of the elbow.
func _swing_arm(pose: SidePose, side: int, at: float, upper: Vector2, bend: Vector2) -> void:
	pose.v[SidePose.U + side] = upper.x + upper.y * sin(at)
	pose.v[SidePose.L + side] = pose.v[SidePose.U + side] + bend.x + bend.y * sin(at - 0.15)
	pose.v[SidePose.W + side] = -3.0 * cos(at - 0.15)
	pose.v[SidePose.OPEN + side] = 0.9


func _place_foot(pose: SidePose, side: int, u: float, is_walk: bool, effort: float) -> void:
	const NEXT: float = 0.03
	var down := _WALK_DOWN if is_walk else _RUN_DOWN
	var foot := _stand(u, is_walk, effort)
	if u > down:
		# One curve through the swing, joined to the standing foot at both
		# ends so nothing jolts.
		var wide := 1.0 if is_walk else get_run_stride(effort) / _RUN_STRIDE
		var path: Array[Vector4] = [_mark(down - NEXT, _stand(down - NEXT, is_walk, effort)), _mark(down, _stand(down, is_walk, effort))]
		for point: Vector4 in (_SHUFFLE if is_walk else _DRAG):
			path.append(Vector4(point.x, point.y * wide, point.z, point.w))
		path.append(_mark(1.0, _stand(0.0, is_walk, effort)))
		path.append(_mark(1.0 + NEXT, _stand(NEXT, is_walk, effort)))
		foot = _glide(path, u, Vector3.INF, Vector3.INF)
	pose.v[SidePose.FOOT_X + side] = foot.x
	pose.v[SidePose.FOOT_Y + side] = foot.y
	pose.v[SidePose.FOOT_A + side] = foot.z


# On the ground: back exactly as fast as the body goes ahead, over the heel
# at first, over the toes at last.
func _stand(u: float, is_walk: bool, effort: float) -> Vector3:
	var x := _WALK_AHEAD - walk_stride * u if is_walk else (_RUN_AHEAD + 4.0 * effort) - get_run_stride(effort) * u
	var toe := 0.0
	if not is_walk:
		toe = 44.0 * pow((u - 0.22) / 0.18, 1.6) if u > 0.22 else 0.0
	elif u < 0.08:
		toe = -9.0 * pow(1.0 - u / 0.08, 1.5)
	elif u > 0.44:
		toe = 40.0 * pow((u - 0.44) / 0.22, 2.0)
	var turned := deg_to_rad(toe)
	var pivot := -1.8 if toe < 0.0 else _TOE
	const HEEL: float = 2.9
	return Vector3(x + pivot - (pivot * cos(turned) - HEEL * sin(turned)), pivot * sin(turned) + HEEL * cos(turned) - HEEL, toe)


# The hip sinks just as far as the standing leg needs.
func _reach_ground(pose: SidePose) -> void:
	var v := pose.v
	for side: int in 2:
		if v[SidePose.FOOT_Y + side] > 3.0:
			continue
		var apart := v[SidePose.FOOT_X + side] - v[SidePose.HX]
		v[SidePose.HY] = minf(v[SidePose.HY], v[SidePose.FOOT_Y + side] + 2.9 + _HIP + sqrt(maxf(0.0, _LONGEST * _LONGEST - apart * apart)))


static func _mark(at: float, foot: Vector3) -> Vector4:
	return Vector4(at, foot.x, foot.y, foot.z)
