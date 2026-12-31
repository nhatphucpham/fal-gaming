class_name SidePiggyback
extends RefCounted
## Somebody carried on somebody else's back: the chest against it, the thighs
## round the bearer's waist, hands crossed before the bearer's chest, and the
## bearer's arms round the thighs. It is a
## SideSeat, so whoever is carried can go on talking and gesturing, and both
## are of any body.
## [codeblock]
## motion.seat = SideSeat.new()
## SidePiggyback.lay(motion, bearer_motion, bearer_size / own_size)
## [/codeblock]

## Of a standing body's hips, in the clips' units.
const STANDING_HIPS: float = 50.0
const _REFERENCE_LEG: float = 45.5


## Where the bearer's hands hold the thighs, from the shoulder.
const HOLD := Vector2(4.0, 23.5)
## The clips of who carries.
const CLIPS: Array[StringName] = [&"clip.carry_up", &"clip.carry", &"clip.carry_down"]


## Those clips for `body`: a back that is bent already bends less for it, or
## one would lie on it as on a table.
static func straighten(clip_id: StringName, keys: Array, body: SideBody) -> Array:
	var bent := get_bent(body)
	if bent <= 0.0 or not CLIPS.has(clip_id):
		return keys
	var out := []
	for key: Array in keys:
		var own := key.duplicate()
		if own[2].has("sp"):
			own[2] = own[2].merged({"sp": own[2].sp - minf(bent, own[2].sp)}, true)
		out.append(own)
	return out


## How many degrees of the bend a body has by itself.
static func get_bent(body: SideBody) -> float:
	const SHARE: float = 0.9
	return (body.stoop + body.hump) * SHARE


## Puts the arms of a step round the thighs of who is carried.
static func clasp(pose: SidePose, body: SideBody) -> void:
	var v := pose.v
	v[SidePose.SP] -= minf(get_bent(body), v[SidePose.SP])
	var trunk := SideRig.trunk(pose, body)
	for side: int in 2:
		var shoulder := trunk.shoulders[side]
		var grip := shoulder + (HOLD + Vector2(side, 0.0)) * body.arm_scale
		var bones := SideRig.two_bone(shoulder, SideRig.wrist_for(shoulder, grip), body.upper_arm, body.forearm, 1.0)
		v[SidePose.U + side] = bones.x
		v[SidePose.L + side] = bones.y


## Takes the present place on the back of `bearer`, whose rig units are
## `ratio` of those of `motion`; call it before that steps.
static func lay(motion: SideMotion, bearer: SideMotion, ratio: float) -> void:
	# Along the bearer's back from the waist, and behind it.
	const HIPS := Vector2(-5.0, 9.0)
	const OWN_DEPTH: float = 6.0
	const HANDS := Vector2(-3.5, -8.0)
	const FEET := Vector2(20.0, 28.0)
	var trunk := bearer.frame.trunk
	var up := (trunk.nape - trunk.waist).normalized()
	var ahead := up.orthogonal()
	if ahead.x < 0.0:
		ahead = -ahead
	var seat := motion.seat
	var body := motion.body
	var leg := (body.thigh + body.shin) / _REFERENCE_LEG
	seat.hips = (trunk.waist + up * HIPS.x - ahead * HIPS.y * bearer.body.figure_scale) * ratio - ahead * OWN_DEPTH * minf(leg, 1.0)
	seat.ankle = seat.hips + FEET * leg
	seat.foot_deg = 24.0
	seat.hands = (trunk.nape + up * HANDS.x - ahead * HANDS.y) * ratio
	var lean := trunk.lean
	# Close to the back, the head up beside the bearer's.
	seat.lean = Vector3(lean * 0.45, lean * 0.45, -lean * 0.5)
	var is_free := not motion.is_acting() or SideGestures.RESTS.has(motion.clip_id)
	seat.holds_reins = [is_free, true]
