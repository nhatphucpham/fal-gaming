class_name SideScholarGait
extends SideGait
## How a slender man goes: upright, unhurried, arms swinging easily from the
## shoulder; he runs lightly, and a sprint bends him ahead.

const _RUN: Array[Vector4] = [Vector4(RUN_DOWN, -20, 3.6, 42), Vector4(0.46, -24, 17.3, 78), Vector4(0.6, -13.5, 21, 60), Vector4(0.74, 5.8, 14.4, 16), Vector4(0.88, 18.3, 5.8, -6), Vector4(1, 14, 0, 0)]
const _WALK_BEAT: float = 1.6
const _RUN_BEAT: float = 1.05
const _HIP_WALK: float = 1.4
const _HIP_RUN: float = 1.0
## The walking foot at the design's own size, which the clips' is smaller
## than by `_SIZE`: how far ahead it lands, and on the ground its height and
## how far heel and toe reach from the ankle.
const _SIZE: float = 1.04
const _STRIDE: float = 60.0
const _LANDS: float = 0.27
const _SOLE: float = 3.2
const _HEEL: float = -2.6
const _TOE: float = 6.6
const _STEP: float = 0.03
const _WALK: Array[Vector4] = [Vector4(0.7, -10, 6, 48), Vector4(0.82, 3, 3.4, 12), Vector4(0.92, 13, 2, -11)]


func _init() -> void:
	walk_stride = _STRIDE / _SIZE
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


# A longer step than a woman's, the heel lifting less.
func _walk_foot(u: float) -> Vector3:
	var foot := _stand_on(u)
	if u > WALK_DOWN:
		var path: Array[Vector4] = [_key(WALK_DOWN - _STEP, 0.0), _key(WALK_DOWN, 0.0)]
		path.append_array(_WALK)
		path.append_array([_key(0.0, 1.0), _key(_STEP, 1.0)])
		var i := 2
		while path[i].x < u:
			i += 1
		var span := path[i].x - path[i - 1].x
		foot = _hermite(_point(path[i - 1]), _point(path[i]), _slope(path[i - 2], path[i]) * span, _slope(path[i - 1], path[i + 1]) * span, (u - path[i - 1].x) / span)
	return Vector3(foot.x / _SIZE, foot.y / _SIZE, foot.z)


func _key(u: float, later: float) -> Vector4:
	var foot := _stand_on(u)
	return Vector4(u + later, foot.x, foot.y, foot.z)


func _stand_on(u: float) -> Vector3:
	var toe := 0.0
	if u < 0.09:
		toe = -15.0 * pow(1.0 - u / 0.09, 1.5)
	elif u > 0.38:
		toe = 42.0 * pow((u - 0.38) / 0.22, 2.0)
	var turned := deg_to_rad(toe)
	var pivot := _HEEL if toe < 0.0 else _TOE
	return Vector3(_STRIDE * (_LANDS - u) + pivot - (pivot * cos(turned) - _SOLE * sin(turned)), pivot * sin(turned) + _SOLE * cos(turned) - _SOLE, toe)
