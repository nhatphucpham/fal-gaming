class_name SideStaff
extends SideCane
## A mage's staff, taller than its owner's shoulder with a light on top. It
## is leant on and carried like a cane, held lower down its length; its
## blows are SideRangedClips.

## From its top to the hand.
const GRIP: float = 39.0
## Degrees it leans back where a cane, being short, leans more.
const _LEAN: float = 1.0


func _init() -> void:
	super()
	is_ranged = true
	clips.merge({
		&"act.shoot": &"clip.staff_bolt",
		&"act.attack": &"clip.staff_bolt", &"act.combo": &"clip.staff_bolts", &"act.critical": &"clip.staff_critical",
	}, true)


func adapt(clip_id: StringName, keys: Array) -> Array:
	if SideRangedClips.CLIPS.has(clip_id):
		return keys
	var out := super(clip_id, keys).duplicate(true)
	var is_cane := false
	for key: Array in out:
		var fields: Dictionary = key[2]
		if fields.has("hold"):
			is_cane = fields["hold"] == SideShaft.CANE
			if is_cane:
				fields["hold"] = SideShaft.STAFF
		if is_cane and fields.has("gF"):
			fields["gF"] = GRIP
		if is_cane and fields.get("plant", 0) == 1:
			fields["sa"] = _LEAN
	return out


func carry(pose: SidePose, body: SideBody, phase: float, is_running: bool, low: float) -> void:
	super(pose, body, phase, is_running, low)
	pose.v[SidePose.HOLD] = SideShaft.STAFF
	pose.v[SidePose.GF] = GRIP
	if not is_running:
		pose.v[SidePose.SA] = _LEAN
