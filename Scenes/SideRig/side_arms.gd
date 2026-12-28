class_name SideArms
extends RefCounted
## Makes arms supple: the upper arm leads, the forearm comes late and
## overshoots a little, the wrist gives. A hand that holds hilt, scabbard
## or string follows its key pose exactly, and a blow tightens the arm.

## Steps shorter than this keep the stiff blow springs stable.
const MAX_STEP_SEC: float = 1.0 / 240.0
const TENSE_SEC: float = 0.12

var _angles := PackedFloat32Array([0, 0, 0, 0, 0, 0]) ## Upper, lower, wrist of near then far.
var _speeds := PackedFloat32Array([0, 0, 0, 0, 0, 0])
## Where the pose had the arms on the last step.
var _goals := PackedFloat32Array([0, 0, 0, 0])
## Fists and spears are held firm: the wrist gives only as the hand opens.
var is_firm: bool = false

var _tense: float = 0.0
var _is_new: bool = true


## The next pose has nothing to do with the last one.
func reset() -> void:
	_is_new = true


## A move that starts with the arm of `side` at `upper` drops the whole turns
## of the last one; the springs drop them too instead of unwinding.
func drop_turns(side: int, upper: float) -> void:
	var turns := roundf((_goals[side * 2] - upper) / 360.0) * 360.0
	for angle: int in 2:
		_goals[side * 2 + angle] -= turns
		_angles[side * 3 + angle] -= turns


## Changes the pose's arm angles; `free` as SideKeys.get_pose gives it.
func step(pose: SidePose, free: PackedFloat32Array, delta: float) -> void:
	_tense = TENSE_SEC if pose.v[SidePose.GHOST] > 0.0 and pose.v[SidePose.SHEATHED] <= 0.0 else maxf(0.0, _tense - delta)
	if is_firm and (pose.v[SidePose.GHOST] > 0.0 or pose.v[SidePose.JET] > 0.0):
		_tense = TENSE_SEC
	var steps := ceili(delta / MAX_STEP_SEC - 0.001)
	for side: int in 2:
		var upper := pose.v[SidePose.U + side]
		var lower := pose.v[SidePose.L + side]
		# The striking hand is where it should be on the very frame.
		var is_striking := pose.v[SidePose.JET] == side + 1.0
		if _is_new or free[side] < 0.02 or is_striking:
			_angles[side * 3] = upper
			_angles[side * 3 + 1] = lower
			_speeds[side * 3] = 0.0
			_speeds[side * 3 + 1] = 0.0
			if _is_new or is_striking:
				_angles[side * 3 + 2] = 0.0
				_speeds[side * 3 + 2] = 0.0
			_goals[side * 2] = upper
			_goals[side * 2 + 1] = lower
		for index: int in steps:
			var share := float(index + 1) / steps
			_follow(side * 3, lerpf(_goals[side * 2], upper, share), lerpf(_goals[side * 2 + 1], lower, share), delta / steps)
		_goals[side * 2] = upper
		_goals[side * 2 + 1] = lower
		pose.v[SidePose.U + side] = lerpf(upper, _angles[side * 3], free[side])
		pose.v[SidePose.L + side] = lerpf(lower, _angles[side * 3 + 1], free[side])
		pose.v[SidePose.W + side] = _angles[side * 3 + 2] * free[side] * _get_give(pose, side)
	_is_new = false


## The whole body of `pose` shivers, `at` frames into it: two waves that
## never quite meet, so it does not look like a machine.
static func shiver(pose: SidePose, at: float) -> void:
	const FIELDS: Dictionary[int, float] = {SidePose.HX: 0.22, SidePose.BD: 0.7, SidePose.HD: -0.9, SidePose.L: 1.4, SidePose.L_B: -1.2}
	var wave := (sin(at * 0.95) + 0.5 * sin(at * 1.63 + 1.0)) * pose.v[SidePose.SHAKE]
	for field: int in FIELDS:
		pose.v[field] += wave * FIELDS[field]


func _get_give(pose: SidePose, side: int) -> float:
	if not is_firm:
		return 1.0
	return 0.1 if _tense > 0.0 else 0.25 + 0.75 * pose.v[SidePose.OPEN + side]


func _follow(at: int, upper: float, lower: float, delta: float) -> void:
	var stiff := 9.0 if _tense > 0.0 else 1.0
	var damp := sqrt(stiff)
	_speeds[at] += ((upper - _angles[at]) * 3000.0 * stiff - _speeds[at] * 80.0 * damp) * delta
	_angles[at] += _speeds[at] * delta
	_speeds[at + 1] += ((lower + (_angles[at] - upper) * 0.5 - _angles[at + 1]) * 1150.0 * stiff - _speeds[at + 1] * 36.0 * damp) * delta
	_angles[at + 1] += _speeds[at + 1] * delta
	if _angles[at + 1] < _angles[at] + 3.0:
		# An elbow does not bend backwards.
		_angles[at + 1] = _angles[at] + 3.0
		_speeds[at + 1] = maxf(_speeds[at + 1], _speeds[at])
	_speeds[at + 2] += ((clampf(-_speeds[at + 1] * 0.05, -38.0, 38.0) - _angles[at + 2]) * 900.0 - _speeds[at + 2] * 34.0) * delta
	_angles[at + 2] += _speeds[at + 2] * delta
