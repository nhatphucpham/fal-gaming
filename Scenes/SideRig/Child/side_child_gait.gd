class_name SideChildGait
extends SideGait
## How a child goes: short bouncy steps with wide loose arms; it trots with
## a laugh, and it skips. Numbers are a child's own size, `_finish` brings
## them to the clips'.

const _WALK_STRIDE: float = 34.0
const _RUN_STRIDE: float = 62.0
const _SPRINT_STRIDE: float = 76.0
const _SKIP_STRIDE: float = 60.0
const _SKIP_DOWN: float = 0.54
const _ANKLE: float = 2.6
const _TOE: float = 5.0
const _LEG: float = 24.3
const _WALK: Array[Vector4] = [Vector4(0.7, -7.4, 4.6, 54), Vector4(0.82, 1.6, 3.2, 16), Vector4(0.92, 7.6, 1.8, -10)]
const _RUN: Array[Vector4] = [Vector4(0.46, -14.5, 11, 78), Vector4(0.6, -8, 14.5, 62), Vector4(0.74, 4, 11, 20), Vector4(0.88, 12, 5, -4)]
const _SKIP: Array[Vector4] = [Vector4(0.62, -9.6, 6.5, 52), Vector4(0.75, 1.4, 11.6, 32), Vector4(0.87, 8.4, 9.4, 6)]


## Both arms on one beat against the legs: phase, middle and swing of the
## upper arm, bend of the elbow and how much it changes, spread.
class Swing:
	extends RefCounted
	var phase: float
	var middle: float
	var swing: float
	var bend: float
	var more: float
	var spread: float

	func _init(numbers: Array[float]) -> void:
		phase = numbers[0]
		middle = numbers[1]
		swing = numbers[2]
		bend = numbers[3]
		more = numbers[4]
		spread = numbers[5]


func _init() -> void:
	walk_stride = _WALK_STRIDE / SideChild.LEG_SCALE


func get_run_stride(effort: float) -> float:
	return lerpf(_RUN_STRIDE, _SPRINT_STRIDE, effort) / SideChild.LEG_SCALE


func get_skip_stride() -> float:
	return _SKIP_STRIDE / SideChild.LEG_SCALE


func make_walk(phase: float) -> SidePose:
	var pose := SidePose.new()
	var v := pose.v
	var turn := TAU * phase
	for side: int in 2:
		_place_foot(pose, side, _step(_walk_down, WALK_DOWN, _WALK, fposmod(phase + 0.5 * side, 1.0)))
	v[SidePose.SP] = 2.0
	v[SidePose.HD] = -2.0 + cos(turn * 2.0)
	v[SidePose.HY] = 27.5 - 0.75 * cos((turn - 0.12) * 2.0)
	v[SidePose.TW] = 0.4 * sin(turn - 1.75)
	_swing_arms(pose, Swing.new([turn - 1.75, -1.0, 30.0, 8.0, 5.0, 4.5]))
	return _finish(pose, phase, WALK_DOWN)


func make_walk_facing(phase: float, aim: float) -> SidePose:
	return _turn_to(make_walk(phase), phase, aim, 0.9)


func make_run(phase: float, effort: float, low: float) -> SidePose:
	var pose := SidePose.new()
	var v := pose.v
	var turn := TAU * phase
	var stride := lerpf(_RUN_STRIDE, _SPRINT_STRIDE, effort)
	for side: int in 2:
		_place_foot(pose, side, _step(_run_down.bind(stride), RUN_DOWN, _RUN, fposmod(phase + 0.5 * side, 1.0)))
	v[SidePose.LIPS] = SideChildFace.LAUGH
	v[SidePose.SP] = lerpf(10.0, 19.0, effort) + 6.0 * low
	v[SidePose.BD] = 3.0
	v[SidePose.HD] = lerpf(-9.0, -17.0, effort)
	v[SidePose.HY] = 25.4 + 1.35 * (1.0 - cos((turn - TAU * 0.17) * 2.0)) - 1.6 * low
	v[SidePose.TW] = 0.7 * sin(turn - 0.95)
	v[SidePose.RUSH] = 0.0
	_swing_arms(pose, Swing.new([turn - 0.95, -4.0, lerpf(45.0, 52.0, effort), lerpf(25.0, 34.0, effort), 11.0, 10.5]))
	return _finish(pose, phase, RUN_DOWN)


func make_run_facing(phase: float, aim: float) -> SidePose:
	return _turn_to(make_run(phase, 0.0, 0.0), phase, aim, 0.6)


func make_skip(phase: float) -> SidePose:
	var pose := SidePose.new()
	var v := pose.v
	var turn := TAU * phase
	var half := fposmod(phase * 2.0, 1.0)
	var hop := sin(PI * (half - 0.4) / 0.32) if half > 0.4 and half < 0.72 else 0.0
	for side: int in 2:
		_place_foot(pose, side, _step(_skip_down, _SKIP_DOWN, _SKIP, fposmod(phase + 0.5 * side, 1.0)))
	v[SidePose.LIPS] = SideChildFace.LAUGH
	v[SidePose.EYES] = SideChildFace.SMILING
	v[SidePose.SP] = 3.0
	v[SidePose.HD] = -5.0 - 3.0 * hop
	v[SidePose.HY] = 26.6 + 6.0 * hop - 0.7 * sin(PI * clampf(half / 0.4, 0.0, 1.0))
	v[SidePose.TW] = 0.6 * sin(turn - 1.3)
	_swing_arms(pose, Swing.new([turn - 1.9, 4.0, 46.0, 14.0, 9.0, 17.0]))
	return _finish(pose, phase, _SKIP_DOWN)


func _swing_arms(pose: SidePose, arms: Swing) -> void:
	var v := pose.v
	for side: int in 2:
		var at := arms.phase + PI * side
		v[SidePose.U + side] = arms.middle + arms.swing * sin(at)
		v[SidePose.L + side] = v[SidePose.U + side] + arms.bend + arms.more * sin(at - 0.5)
		v[SidePose.W + side] = -7.0 * cos(at - 0.8)
		v[SidePose.O + side] = arms.spread
		v[SidePose.Q + side] = arms.spread * 0.7
		v[SidePose.OPEN + side] = 1.0


func _turn_to(pose: SidePose, phase: float, aim: float, hip: float) -> SidePose:
	_face(pose, aim)
	pose.v[SidePose.HZ] = hip * sin(TAU * (phase - 0.05)) / SideChild.LEG_SCALE
	return pose


func _place_foot(pose: SidePose, side: int, foot: Vector3) -> void:
	pose.v[SidePose.FOOT_X + side] = foot.x
	pose.v[SidePose.FOOT_Y + side] = foot.y
	pose.v[SidePose.FOOT_A + side] = foot.z


# The hips come down just enough for the standing leg to reach, then
# everything is brought to the clips' size.
func _finish(pose: SidePose, phase: float, down: float) -> SidePose:
	var v := pose.v
	for side: int in 2:
		if fposmod(phase + 0.5 * side, 1.0) >= down:
			continue
		var ahead := v[SidePose.FOOT_X + side] + 1.0 - 2.0 * side
		v[SidePose.HY] = minf(v[SidePose.HY], v[SidePose.FOOT_Y + side] + _ANKLE + 1.5 + sqrt(maxf(0.0, _LEG * _LEG - ahead * ahead)))
	for field: int in [SidePose.HY, SidePose.FOOT_X, SidePose.FOOT_X_B, SidePose.FOOT_Y, SidePose.FOOT_Y_B]:
		v[field] /= SideChild.LEG_SCALE
	return pose


# `on_ground` is func(u: float) -> Vector3: x, lift and toe drop of a foot
# that stands until `down`; `swing` is what it does in the air.
func _step(on_ground: Callable, down: float, swing: Array[Vector4], u: float) -> Vector3:
	const EDGE: float = 0.03
	if u <= down:
		return on_ground.call(u)
	var path: Array[Vector4] = [_stop(down - EDGE, on_ground.call(down - EDGE)), _stop(down, on_ground.call(down))]
	path.append_array(swing)
	path.append(_stop(1.0, on_ground.call(0.0)))
	path.append(_stop(1.0 + EDGE, on_ground.call(EDGE)))
	return _glide(path, u, Vector3.INF, Vector3.INF)


static func _stop(at: float, foot: Vector3) -> Vector4:
	return Vector4(at, foot.x, foot.y, foot.z)


func _walk_down(u: float) -> Vector3:
	var toe := 0.0
	if u < 0.09:
		toe = -15.0 * pow(1.0 - u / 0.09, 1.5)
	elif u > 0.36:
		toe = 48.0 * pow((u - 0.36) / 0.24, 2.0)
	return _roll_over(8.0 - _WALK_STRIDE * u, toe)


func _run_down(u: float, stride: float) -> Vector3:
	return _roll_over(8.0 - stride * u, 44.0 * pow((u - 0.17) / 0.17, 1.6) if u > 0.17 else 0.0)


# A step, then a hop on the same foot.
func _skip_down(u: float) -> Vector3:
	const OFF: float = 0.2
	const ON: float = 0.36
	if u < OFF:
		return _roll_over(7.0 - _SKIP_STRIDE * u, 34.0 * pow(clampf((u - 0.08) / 0.12, 0.0, 1.0), 1.6))
	if u > ON:
		var toe := 14.0 * (1.0 - (u - ON) / 0.06) if u < 0.42 else 40.0 * pow(clampf((u - 0.44) / 0.1, 0.0, 1.0), 1.6)
		return _roll_over(3.4 - _SKIP_STRIDE * (u - ON), toe)
	var t := (u - OFF) / (ON - OFF)
	return _roll_over(7.0 - _SKIP_STRIDE * OFF, 34.0).lerp(_roll_over(3.4, 14.0), t) + Vector3(0.0, 5.4, 14.0) * sin(PI * t)


# Turned over heel or toes, which stay where they are.
static func _roll_over(x: float, toe: float) -> Vector3:
	var pivot := -1.8 if toe < 0.0 else _TOE
	var turned := deg_to_rad(toe)
	return Vector3(x + pivot - (pivot * cos(turned) - _ANKLE * sin(turned)), pivot * sin(turned) + _ANKLE * cos(turned) - _ANKLE, toe)
