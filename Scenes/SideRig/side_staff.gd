class_name SideStaff
extends SideCane
## A mage's staff, taller than its owner, a light on top. It is planted and
## carried like a cane, but both hands hold it, the far one above the near;
## only to slam it down, to let a light fly or to make a gesture one hand is
## enough. Its moves are SideStaffClips.

## From its top to the near hand: with both hands, alone, and carried off
## the ground.
const GRIP: float = 48.0
const GRIP_ALONE: float = 41.3
const _GRIP_CARRIED: float = 57.0
## The far hand is so far towards the light.
const SPAN: float = -13.5
const PLANTED: Dictionary = {
	"hold": SideShaft.STAFF, "two": 1, "span": SPAN, "gF": GRIP, "plant": 1, "kx": 15.4, "ky": 0, "sa": 0, "open": 0,
}
const _RUN_HAND := Vector2(4.8, 20.0)
const _RUN_GRIP: float = 57.7
const _RUN_ANGLE: float = -62.0


func _init() -> void:
	super()
	is_ranged = true
	clips = {
		&"act.shoot": &"clip.staff_bolt",
		&"act.attack": &"clip.staff_bolt", &"act.combo": &"clip.staff_bolts", &"act.critical": &"clip.staff_critical",
		&"act.block": &"clip.staff_guard", &"act.dodge": &"clip.staff_slip", &"act.raise": &"clip.staff_raise",
		&"act.slam": &"clip.staff_slam", &"act.sweep_staff": &"clip.staff_sweep", &"act.rune": &"clip.staff_point", &"act.point": &"clip.staff_point", &"act.scold": &"clip.staff_point",
		&"clip.stand": &"clip.staff_stand", &"clip.stagger": &"clip.hit",
	}


func adapt(clip_id: StringName, keys: Array) -> Array:
	const LEVEL_CLIPS: Array[StringName] = [&"clip.roll", &"clip.jump", &"clip.child_trip"]
	const LEVEL: float = -84.0
	const CARRIED: float = -24.0
	if SideStaffClips.clips.has(clip_id) or keys.is_empty():
		return keys
	if _TURNING_CLIPS.has(clip_id):
		return _hold_through(keys, PLANTED)
	var out := super(clip_id, keys).duplicate(true)
	var is_held := false
	for key: Array in out:
		var fields: Dictionary = key[2]
		if fields.has("hold"):
			is_held = fields["hold"] == SideShaft.CANE
			fields["hold"] = SideShaft.STAFF if is_held else fields["hold"]
		if not is_held or not fields.has("gF"):
			continue
		var is_standing: bool = fields.get("plant", 0) == 1 or fields.get("loose", 0) == 1
		fields["gF"] = GRIP_ALONE if is_standing else _GRIP_CARRIED
		fields["sa"] = 2.0 if is_standing else (LEVEL if LEVEL_CLIPS.has(clip_id) else CARRIED)
	return out


func carry(pose: SidePose, body: SideBody, phase: float, is_running: bool, low: float) -> void:
	const BACK: float = 0.16 ## The foot of a staff comes down nearer than a cane's.
	const HAND_AT := Vector2(8.0, 47.0) ## Of a hand that hardly moves while the foot stands.
	super(pose, body, phase, is_running, low)
	var v := pose.v
	v[SidePose.HOLD] = SideShaft.STAFF
	v[SidePose.TWO] = 1.0
	v[SidePose.SPAN] = SPAN
	if is_running:
		_carry_across(pose, body, phase)
		return
	v[SidePose.GF] = GRIP
	v[SidePose.KX] -= BACK * body.gait.walk_stride
	v[SidePose.SA] = rad_to_deg(atan2(0.58 * v[SidePose.KX] - HAND_AT.x, HAND_AT.y))


## Half turned towards us one hand holds it well out on the near side, or it
## would stand before the face.
static func open_out(pose: SidePose) -> void:
	const OUT := Vector2(36.0, 52.0)
	var v := pose.v
	var angle := deg_to_rad(v[SidePose.YAW] + v[SidePose.AIM])
	if sin(angle) <= 0.0 or cos(angle) <= 0.0:
		return
	var out := OUT * (1.0 - v[SidePose.TWO]) * SideShaft.get_turned(v).x
	v[SidePose.O] += out.x
	v[SidePose.Q] += out.y


# Slanting before the body, its light ahead.
func _carry_across(pose: SidePose, body: SideBody, phase: float) -> void:
	var v := pose.v
	var turn := TAU * phase
	var hand := (_RUN_HAND + Vector2(1.4 * sin(turn - 1.0), 0.9 * cos((turn - 0.5) * 2.0))) * body.arm_scale
	var bones := SideRig.two_bone(Vector2.ZERO, hand, body.upper_arm, body.forearm + SideRig.HAND, 1.0)
	v[SidePose.U] = bones.x
	v[SidePose.L] = bones.y
	v[SidePose.GF] = _RUN_GRIP
	v[SidePose.SA] = _RUN_ANGLE + 2.0 * sin(turn * 2.0)
