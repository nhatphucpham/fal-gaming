class_name SideRod
extends SideWeapon
## A torch or a wand: a short rod in the near hand, the whole fist round it,
## its flame or crystal up. The forearm rises slanting and the rod leans back
## from it, so the two make an angle well below SideHaft.STRAIGHTEST; to
## reach ahead or down the whole arm goes there, not only the rod. The far
## hand is free.

const GRIP: float = 7.7
## The elbow points a little at us, or the arm would look like a stick.
const ELBOW_OUT: float = 28.0
const WRIST_IN: float = -20.0
const _LENGTHS: Dictionary[int, float] = {SideShaft.TORCH: 37.0, SideShaft.WAND: 35.0}
## Common clips in which the body turns over or leaves the ground.
const _LEVEL_CLIPS: Array[StringName] = [&"clip.roll", &"clip.jump", &"clip.child_trip"]
const _LEVEL := Vector3(20.0, 70.0, 140.0)
## Both hands are needed: it is put away.
const _WITHOUT_CLIPS: Array[StringName] = [&"clip.shoot", &"clip.pray", &"clip.elder_cry", &"clip.sweep", &"clip.write", &"clip.fan", &"clip.drink", &"clip.eat", &"clip.thread"]

## How it is held at rest: upper arm, forearm (degrees) and where it points.
var rest := Vector3(72.0, 138.0, 194.0)
## The same in a run, and creeping.
var running := Vector3(74.0, 134.0, 190.0)
var creeping := Vector3(20.0, 76.0, 148.0)

## SideShaft's name for it.
var _kind: int


func _init(kind: int) -> void:
	_kind = kind
	is_firm = true


## Common clips know nothing of it: the near hand keeps it.
func adapt(clip_id: StringName, keys: Array) -> Array:
	if SideTorchClips.clips.has(clip_id) or SideWandClips.clips.has(clip_id) or _WITHOUT_CLIPS.has(clip_id) or SideRestClips.needs_hands(clip_id) or keys.is_empty():
		return keys
	var held: Array = []
	for key: Array in keys:
		var changed := key.duplicate(true)
		for field: String in SideShaft.FREE_HAND + ["hF", "aF", "inF", "open", "prop"]:
			(changed[2] as Dictionary).erase(field)
		held.append(changed)
	if clip_id == &"clip.stand" or String(clip_id).ends_with("_stand"):
		_let_far_hand_hang(held)
	var arm := _LEVEL if _LEVEL_CLIPS.has(clip_id) else rest
	(held[0][2] as Dictionary).merge({"hold": _kind, "two": 0, "open": 0, "gF": GRIP, "aF": [arm.x, arm.y, 1], "oF": ELBOW_OUT, "qF": WRIST_IN, "sa": arm.z}, true)
	SideFrailClips.lay_light(clip_id, held)
	return held


# Standing, that one is at ease too.
static func _let_far_hand_hang(keys: Array) -> void:
	for key: Array in keys:
		(key[2] as Dictionary).erase("hB")
		(key[2] as Dictionary).erase("aB")
	(keys[0][2] as Dictionary).merge({"aB": [2, 8, 1], "oB": 3, "qB": 3}, true)


func get_gait(body: SideBody) -> SideGait:
	return SideLightGait.get_shared() if body.gait is SideScholarGait else body.gait


# The hand stays where it is and only gives a little with each step.
func carry(pose: SidePose, _body: SideBody, phase: float, is_running: bool, low: float) -> void:
	var v := pose.v
	var arm := running if is_running else rest.lerp(creeping, low)
	var give := 1.1 * cos((TAU * phase - 0.5) * 2.0)
	if is_running:
		lean_ahead(pose)
	var aside := 10.0 if is_running else lerpf(5.0, 7.0, low)
	v[SidePose.O_B] = aside
	v[SidePose.Q_B] = 0.6 * aside
	v[SidePose.HOLD] = _kind
	v[SidePose.TWO] = 0.0
	v[SidePose.GF] = GRIP
	v[SidePose.OPEN] = 0.0
	v[SidePose.W] = 0.0
	v[SidePose.U] = arm.x - give
	v[SidePose.L] = arm.y - 1.5 * give
	v[SidePose.O] = ELBOW_OUT
	v[SidePose.Q] = WRIST_IN
	v[SidePose.SA] = arm.z + 2.0 * sin(TAU * phase * 2.0 - 1.0)


## Running with a light: the body follows the hand that is held out.
static func lean_ahead(pose: SidePose) -> void:
	var v := pose.v
	v[SidePose.SP] += 4.0
	v[SidePose.BD] += 1.0
	v[SidePose.HD] -= 3.0
	v[SidePose.TW] *= 0.75
	v[SidePose.MOOD] = maxf(v[SidePose.MOOD], 1.0)


## Turned to or from us the arm opens, so that neither hand nor light is
## before the face; half turned the arm rises and the rod leans back less.
static func open_out(pose: SidePose) -> void:
	const FULL_OUT := Vector2(16.0, 24.0)
	const HALF_OUT := Vector2(-14.0, -8.0)
	const HALF_RISE := Vector2(12.0, -14.0)
	const HALF_LEAN: float = -18.0
	var v := pose.v
	var turned := SideShaft.get_turned(v)
	var half := turned.x
	var full := turned.y
	var raised := half * clampf((v[SidePose.L] - 80.0) / 50.0, 0.0, 1.0)
	v[SidePose.O] += HALF_OUT.x * half + FULL_OUT.x * full
	v[SidePose.Q] += HALF_OUT.y * half + FULL_OUT.y * full
	v[SidePose.U] += HALF_RISE.x * raised
	v[SidePose.L] += HALF_RISE.y * raised
	v[SidePose.SA] += HALF_LEAN * half


## Writes butt, middle and tip into the frame: always through the hand,
## which never slides along it, also when it has just been taken up.
static func place(frame: SideFrame) -> void:
	var v := frame.pose.v
	var hand := frame.local[SideRig.HA]
	var way := SideRig.dir(v[SidePose.SA], 1.0)
	var seen := frame.project(hand)
	var by := frame.at[SideRig.HA] - seen
	var length: float = _LENGTHS[int(v[SidePose.HOLD])]
	frame.at[SideRig.BUTT] = frame.project(hand - way * GRIP) + by
	frame.at[SideRig.TIP] = frame.project(hand + way * (length - GRIP)) + by
	frame.at[SideRig.MID] = frame.at[SideRig.TIP].lerp(frame.at[SideRig.BUTT], 0.3)
