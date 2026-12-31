class_name SidePiggyback
extends RefCounted
## Somebody carried on somebody else's back: the hips behind the bearer's
## waist, knees round it, hands crossed before the bearer's chest. It is a
## SideSeat, so whoever is carried can go on talking and gesturing, and both
## are of any body.
## [codeblock]
## motion.seat = SideSeat.new()
## SidePiggyback.lay(motion, bearer_motion, bearer_size / own_size)
## [/codeblock]

## Of a standing body's hips, in the clips' units.
const STANDING_HIPS: float = 50.0
const _REFERENCE_LEG: float = 45.5


## Takes the present place on the back of `bearer`, whose rig units are
## `ratio` of those of `motion`; call it before that steps.
static func lay(motion: SideMotion, bearer: SideMotion, ratio: float) -> void:
	# Along the bearer's back from the waist, and behind it.
	const HIPS := Vector2(-8.0, 17.0)
	const OWN_DEPTH: float = 5.5
	const HANDS := Vector2(-3.5, -8.0)
	const FEET := Vector2(18.0, 26.0)
	var trunk := bearer.frame.trunk
	var up := (trunk.nape - trunk.waist).normalized()
	var ahead := up.orthogonal()
	if ahead.x < 0.0:
		ahead = -ahead
	var seat := motion.seat
	var body := motion.body
	var leg := (body.thigh + body.shin) / _REFERENCE_LEG
	seat.hips = (trunk.waist + up * HIPS.x - ahead * HIPS.y * bearer.body.figure_scale) * ratio - ahead * OWN_DEPTH
	seat.ankle = seat.hips + FEET * leg
	seat.foot_deg = 24.0
	seat.hands = (trunk.nape + up * HANDS.x - ahead * HANDS.y) * ratio
	var lean := trunk.lean
	# Close to the back, the head up beside the bearer's.
	seat.lean = Vector3(lean * 0.8, lean * 0.3, -lean * 0.5 - 2.0)
	var is_free := not motion.is_acting() or SideGestures.RESTS.has(motion.clip_id)
	seat.holds_reins = [is_free, true]
