class_name SideSeat
extends RefCounted
## Holds a figure in the saddle: whatever its clip does, the hips stay on
## the seat, both feet in the stirrups and idle hands on the reins. Spine,
## head and busy arms go on as the clip says, so any upper-body move works
## on horseback. Places are in the rider's own rig units.
## [codeblock]
## motion.seat = SideSeat.new()
## motion.seat.hips = Vector2(-10.0, -62.0)
## motion.step(delta)
## [/codeblock]

## Share of the way the body gives after the seat on one step.
const _FOLLOW: float = 0.33
const _HANDS_SEC: float = 0.25
const _FAR_HAND := Vector2(0.4, -0.8)

var hips: Vector2
var ankle: Vector2
var foot_deg: float = -8.0
## Lean of spine, chest and head, in degrees.
var lean := Vector3(3.0, 2.0, -5.0)
var hands: Vector2
## Whether each hand is free to hold the reins.
var holds_reins: Array[bool] = [true, true]
## 1 while the rider lies forward on the neck, hurt.
var slump: float = 0.0
## On something that is seen from every side; a horse is not.
var is_turning: bool = false
## 0 while it is still on its way into the saddle, or out of it.
var share: float = 1.0

var _place := PackedVector2Array()
var _lean := Vector3.ZERO
var _reins := PackedFloat32Array([1.0, 1.0])
var _slump: float = 0.0


## How much each hand is on the reins.
func get_reins(side: int) -> float:
	return smoothstep(0.0, 1.0, _reins[side])


## Set down somewhere at once, without giving.
func forget() -> void:
	_place.clear()


## Moves `shown` into the saddle.
func lay(shown: SidePose, body: SideBody, delta: float) -> void:
	_follow(delta)
	if share <= 0.0:
		return
	var v := shown.v
	var before := v.duplicate()
	for field: int in [SidePose.X, SidePose.Y, SidePose.ROT, SidePose.TURNS, SidePose.HZ, SidePose.SWAY, SidePose.ROLL]:
		v[field] = 0.0
	if not is_turning:
		v[SidePose.YAW] = 0.0
		v[SidePose.AIM] = 0.0
	v[SidePose.ASTRIDE] = 1.0
	v[SidePose.HX] = _place[0].x / body.leg_scale
	v[SidePose.HY] = -_place[0].y / body.leg_scale
	v[SidePose.SP] = clampf(v[SidePose.SP] * 0.6 + _lean.x, -14.0, 40.0)
	v[SidePose.BD] += _lean.y
	v[SidePose.HD] += _lean.z
	for side: int in 2:
		v[SidePose.FOOT_X + side] = _place[1].x / body.leg_scale
		# Down on the ground when the horse lies there.
		v[SidePose.FOOT_Y + side] = maxf(0.0, -(_place[1].y + body.ankle) / body.leg_scale)
		v[SidePose.FOOT_A + side] = foot_deg
	if v[SidePose.PLANT] > 0.0 or v[SidePose.LOOSE] > 0.0:
		_stand_staff(v, body)
	_lay_hands(shown, body)
	if share < 1.0:
		for field: int in v.size():
			v[field] = lerpf(before[field], v[field], share)


# What is leant on the ground on foot is stood in the stirrup.
func _stand_staff(v: PackedFloat32Array, body: SideBody) -> void:
	const AHEAD: float = 6.0
	const TILT_DEG: float = -13.0
	v[SidePose.PLANT] = 1.0
	v[SidePose.LOOSE] = 0.0
	v[SidePose.KX] = _place[1].x / body.leg_scale + AHEAD
	v[SidePose.KY] = -_place[1].y / body.leg_scale
	v[SidePose.SA] = TILT_DEG


func _follow(delta: float) -> void:
	const LEANS_PER_SEC: float = 6.0
	var goal := PackedVector2Array([hips, ankle, hands])
	if _place.is_empty():
		_place = goal
		_lean = lean
	for index: int in goal.size():
		_place[index] = _place[index].lerp(goal[index], _FOLLOW)
	_slump = move_toward(_slump, slump, delta * 1.6)
	_lean = _lean.lerp(lean + Vector3(26.0, 16.0, 26.0) * smoothstep(0.0, 1.0, _slump), minf(1.0, LEANS_PER_SEC * delta))
	for side: int in 2:
		_reins[side] = move_toward(_reins[side], 1.0 if holds_reins[side] else 0.0, delta / _HANDS_SEC)


func _lay_hands(shown: SidePose, body: SideBody) -> void:
	var trunk := SideRig.trunk(shown, body)
	for side: int in 2:
		var weight := get_reins(side)
		if weight <= 0.0:
			continue
		var grip := _place[2] + _FAR_HAND * side
		var shoulder := trunk.shoulders[side]
		var bones := SideRig.two_bone(shoulder, SideRig.wrist_for(shoulder, grip), body.upper_arm, body.forearm, 1.0)
		var v := shown.v
		v[SidePose.U + side] = lerpf(v[SidePose.U + side], v[SidePose.U + side] + SideRig.wrap(bones.x - v[SidePose.U + side]), weight)
		v[SidePose.L + side] = lerpf(v[SidePose.L + side], v[SidePose.L + side] + SideRig.wrap(bones.y - v[SidePose.L + side]), weight)
		for field: int in [SidePose.W, SidePose.OPEN, SidePose.O, SidePose.Q]:
			v[field + side] *= 1.0 - weight
