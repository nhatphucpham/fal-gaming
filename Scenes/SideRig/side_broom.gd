class_name SideBroom
extends SideCane
## A bamboo broom. It is swung with the cane's moves, held by the end of its
## handle; it rests on its bristles before the figure and sweeps with both
## hands (clip.sweep).

const _RESTING: Dictionary = {"hold": SideShaft.BROOM, "two": 0, "plant": 1, "kx": 21, "ky": 0, "sa": 6, "gF": 24}
const _STOOD_AWAY: Dictionary = {"hold": SideShaft.BROOM, "two": 0, "loose": 1, "kx": -17, "ky": 0, "sa": 4, "gF": 24}
const _HANGING: Dictionary = {"hold": SideShaft.BROOM, "two": 0, "sa": 2, "gF": 27}
const _LIFTED: Dictionary = {"hold": SideShaft.BROOM, "two": 0, "sa": 64, "gF": 24}
## From the end of the handle to the near hand in a blow.
const _GRIP: float = 14.0
## The cane's clips that a broom swings through; in the rest it stands there.
const _SWINGS: Array[StringName] = [
	&"clip.cane_tap", &"clip.cane_beat", &"clip.cane_critical", &"clip.cane_guard", &"clip.cane_slip", &"clip.cane_stagger", &"clip.cane_raise", &"clip.cane_scold", &"clip.cane_point",
]
const _LEANING_BROOM: Dictionary = {"hold": SideShaft.BROOM, "two": 0, "loose": 1, "kx": -17, "ky": 62, "sa": 172, "gF": 27}


func _init() -> void:
	super()
	gap = 88.0
	clips[&"clip.stand"] = &"clip.broom_stand"


func adapt(clip_id: StringName, keys: Array) -> Array:
	if clip_id == &"clip.broom_stand" or clip_id == &"clip.sweep" or keys.is_empty():
		return keys
	if _SWINGS.has(clip_id):
		return _swing(keys)
	if SideLifeClips.SEATED.has(clip_id) or clip_id == &"clip.get_up":
		return _hold_through(keys, _LEANING_BROOM)
	if _WITHOUT_CLIPS.has(clip_id):
		return keys
	if _ALONE_CLIPS.has(clip_id) or SideRestClips.needs_hands(clip_id):
		return _hold_through(keys, SideRestClips.lay_beside(clip_id, _STOOD_AWAY))
	if _TURNING_CLIPS.has(clip_id):
		return _hold_through(keys, _HANGING)
	return SideFrailClips.drop_shaft(clip_id, _hold_through(keys, _LIFTED if _CARRYING_CLIPS.has(clip_id) else _RESTING), keys)


func carry(pose: SidePose, _body: SideBody, _phase: float, is_running: bool, _low: float) -> void:
	var v := pose.v
	v[SidePose.HOLD] = SideShaft.BROOM
	v[SidePose.GF] = _GRIP if is_running else 27.0
	v[SidePose.OPEN] = 0.0
	v[SidePose.U] = 10.0 + 0.3 * v[SidePose.U]
	v[SidePose.L] = v[SidePose.U] + (30.0 if is_running else 22.0)
	v[SidePose.SA] = 110.0 if is_running else 54.0


static func _swing(keys: Array) -> Array:
	var out := keys.duplicate(true)
	for key: Array in out:
		var fields: Dictionary = key[2]
		if fields.has("hold"):
			fields["hold"] = SideShaft.BROOM
			fields["gF"] = _GRIP
	return out
