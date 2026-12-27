class_name StageClips
extends RefCounted
## The gestures of stage characters as key poses: [seconds, easing, pose
## fields] laid over the character's idle pose, so every class keeps its
## own hold on its weapon. Fields are UnitPose's; a positive torso or head
## angle leans forward (the way the figure faces).
## [codeblock]
## animator.play_keys(StageClips.get_keys(&"act.bow", animator.get_stance()))
## [/codeblock]

const OUT: int = RigClips.Easing.OUT
const IN: int = RigClips.Easing.IN
const MIX: int = RigClips.Easing.IN_OUT
const KNEEL: Dictionary = {"hip": 14.5, "torso": 9, "head": 10, "stF": 5, "stB": -6, "heB": 1}
const WIPE: Dictionary = {"torso": 10, "head": 15, "hip": 25}

const CLIPS: Dictionary[StringName, Array] = {
	&"act.bow": [[0.4, MIX, {"torso": 34, "head": 22, "hip": 25}], [0.6, MIX, {"torso": 36, "head": 24, "hip": 25}], [0.45, MIX, {}]],
	&"act.nod": [[0.16, OUT, {"head": 15, "torso": 3}], [0.16, MIX, {"head": -3}], [0.16, OUT, {"head": 13, "torso": 2}], [0.24, MIX, {}]],
	&"act.shake_head": [[0.16, OUT, {"head": -9, "torso": -2}], [0.2, MIX, {"head": 9, "torso": 1}], [0.2, MIX, {"head": -8, "torso": -1}], [0.18, MIX, {"head": 6}], [0.2, MIX, {}]],
	&"act.kneel": [[0.35, IN, {"hip": 20, "torso": 12, "head": 14}], [0.2, OUT, KNEEL]],
	&"act.point": [[0.16, OUT, {"uaF": -30, "laF": -90, "torso": -5, "blade": -60}], [0.12, IN, {"uaF": -84, "laF": -6, "blade": -4, "torso": 8, "head": 3, "dx": 1.5}], [0.5, MIX, {"uaF": -86, "laF": -5, "blade": -6, "torso": 8, "head": 3, "dx": 1.5}], [0.3, MIX, {}]],
	&"act.raise": [[0.28, OUT, {"uaF": -168, "laF": -6, "blade": -90, "torso": -4, "head": -7, "glow": 0.7}], [0.6, MIX, {"uaF": -170, "laF": -5, "blade": -91, "torso": -5, "head": -8, "glow": 1}], [0.3, MIX, {}]],
	&"act.laugh": [[0.18, OUT, {"torso": -8, "head": -14, "eyes": 2}], [0.12, MIX, {"torso": -5, "head": -10, "hip": 25.6, "eyes": 2}], [0.12, MIX, {"torso": -9, "head": -15, "eyes": 2}], [0.12, MIX, {"torso": -5, "head": -10, "hip": 25.6, "eyes": 2}],
		[0.12, MIX, {"torso": -9, "head": -15, "eyes": 2}], [0.12, MIX, {"torso": -5, "head": -10, "hip": 25.6, "eyes": 2}], [0.12, MIX, {"torso": -9, "head": -15, "eyes": 2}], [0.12, MIX, {"torso": -5, "head": -11, "hip": 25.6, "eyes": 2}], [0.3, MIX, {}]],
	&"act.cry": [[0.35, MIX, WIPE], [0.2, MIX, {"torso": 12, "head": 18, "hip": 24.5}], [0.2, MIX, WIPE], [0.2, MIX, {"torso": 12, "head": 18, "hip": 24.5}], [0.2, MIX, WIPE], [0.3, MIX, {"torso": 7, "head": 12}]],
	&"act.rage": [[0.3, OUT, {"hip": 23, "torso": 10, "head": 12, "uaF": -20, "laF": -70, "eyes": 1}], [0.14, IN, {"hip": 26.5, "torso": -9, "head": -14, "uaF": -64, "laF": -30, "blade": -40, "uaB": 62, "laB": 24, "glow": 1}],
		[0.6, MIX, {"hip": 26, "torso": -10, "head": -15, "uaF": -66, "laF": -30, "blade": -42, "uaB": 64, "laB": 24, "glow": 1}], [0.3, MIX, {}]],
	&"act.tremble": [[0.07, MIX, {"torso": 6, "head": 8, "hip": 24.6}], [0.07, MIX, {"torso": 4, "head": 5, "hip": 24.6}], [0.07, MIX, {"torso": 7, "head": 9, "hip": 24.4}], [0.07, MIX, {"torso": 4, "head": 5, "hip": 24.6}],
		[0.07, MIX, {"torso": 6, "head": 8, "hip": 24.6}], [0.07, MIX, {"torso": 4, "head": 5, "hip": 24.6}], [0.07, MIX, {"torso": 7, "head": 9, "hip": 24.4}], [0.07, MIX, {"torso": 4, "head": 5, "hip": 24.6}],
		[0.07, MIX, {"torso": 7, "head": 9, "hip": 24.4}], [0.07, MIX, {"torso": 4, "head": 5, "hip": 24.6}], [0.3, MIX, {}]],
	&"act.think": [[0.35, MIX, {"head": 9, "torso": 3}], [0.8, MIX, {"head": 11, "torso": 3, "eyes": 1}], [0.25, MIX, {}]],
	&"act.jump": [[0.14, OUT, {"hip": 21.5, "torso": 8}], [0.2, OUT, {"jump": 20, "hip": 27, "torso": -4}], [0.18, IN, {"jump": 0, "hip": 26}], [0.08, OUT, {"hip": 22}], [0.2, MIX, {}]],
	&"act.dodge": [[0.1, OUT, {"hip": 22.5, "torso": -12, "head": -4}], [0.2, OUT, {"jump": 7, "torso": -16, "head": 2}], [0.14, IN, {"hip": 23, "torso": -4}], [0.2, MIX, {}]],
	&"act.look": [[0.18, OUT, {"head": -4, "torso": -2}], [0.22, MIX, {}]],
	&"act.rise": [[0.45, MIX, KNEEL], [0.15, MIX, KNEEL], [0.35, MIX, {}]],
	&"act.stagger": [[0.08, OUT, {"torso": -6, "head": -3, "hip": 24.6, "dx": -2}], [0.25, MIX, {}]],
}
## What the figure rests in after the gesture, instead of standing.
const RESTS: Dictionary[StringName, Dictionary] = {&"act.kneel": KNEEL}


static func has_clip(action_id: StringName) -> bool:
	return CLIPS.has(action_id)


## The keys of a gesture over the `base` pose. `is_seated`: riders bend and
## turn, but their legs stay on the horse.
static func get_keys(action_id: StringName, base: UnitPose, is_seated: bool) -> Array[RigClips.ClipKey]:
	var keys: Array[RigClips.ClipKey] = []
	for entry: Array in CLIPS[action_id]:
		keys.append(RigClips.ClipKey.new(entry[0], entry[1], _over(base, entry[2], is_seated)))
	return keys


## The rest pose a gesture leaves the figure in; null for its usual one.
static func get_rest(action_id: StringName, base: UnitPose, is_seated: bool) -> UnitPose:
	return _over(base, RESTS[action_id], is_seated) if RESTS.has(action_id) else null


static func _over(base: UnitPose, fields: Dictionary, is_seated: bool) -> UnitPose:
	if not is_seated:
		return base.merged(fields)
	var seated := fields.duplicate()
	for leg_field: String in ["hip", "jump", "stF", "stB", "heB"]:
		seated.erase(leg_field)
	return base.merged(seated)
