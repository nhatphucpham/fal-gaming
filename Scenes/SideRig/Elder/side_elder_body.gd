class_name SideElderBody
extends SideBody
## An old body: a bent back in three parts, a neck that juts ahead, narrow
## sloping shoulders and thin limbs in wide cloth. Besides the bones it says
## how thick the body is under a coat, which SideElderDress paints. Made at
## the size of the reference's old man; the old woman is short, round and
## bent further.

## Of a clip's leg and arm, how much the old man's are.
const _LEG: float = 0.9143
const _ARM: float = 1.078

## Half depth of the trunk seen from the side, at hip, waist, chest and
## shoulders, ahead and behind; and its half width seen from the front.
var ahead := PackedFloat32Array([6.0, 5.9, 5.4, 3.6])
var behind := PackedFloat32Array([5.6, 5.4, 6.8, 5.0])
var across := PackedFloat32Array([8.6, 8.4, 10.0, 10.4])
## Half widths at the start and end of trouser legs, sleeve (shoulder,
## elbow, cuff) and wrist.
var thigh_width := Vector2(5.1, 4.1)
var shin_width := Vector2(4.1, 3.7)
var sleeve := Vector3(3.1, 2.8, 3.9)
var wrist := Vector2(2.0, 1.75)
var hand: float = 2.2
var sash_height: float = 4.0
## Link of the coat's flaps, six points each, on a short coat.
var flap: float = 4.3


static func make_man() -> SideBody:
	var body := SideElderBody.new()
	body.head = SideBody.Head.OLD_MAN
	body._set_bones(1.0, 1.0)
	body.abdomen = 14.0
	body.chest = 20.0
	body.neck_length = 5.5
	body.hump = 13.0
	body.neck_jut = 30.0
	body.belt = Vector2(5.4, -2.6)
	body.seat_size = 0.95
	body._set_depths(8.4, 4.3, 4.9, 5.1)
	return body


static func make_woman() -> SideBody:
	var body := SideElderBody.new()
	body.head = SideBody.Head.OLD_WOMAN
	body._set_bones(0.835, 0.84)
	body.abdomen = 12.0
	body.chest = 15.6
	body.neck_length = 4.6
	body.hump = 21.0
	body.neck_jut = 26.0
	body.girth = 1.25
	body.seat_size = 1.05
	body.belt = Vector2(7.2, -2.6)
	body.ahead = PackedFloat32Array([8.4, 8.9, 7.0, 3.6])
	body.behind = PackedFloat32Array([7.9, 6.4, 7.0, 4.8])
	body.across = PackedFloat32Array([11.0, 10.8, 10.0, 9.3])
	body.thigh_width = Vector2(5.5, 4.5)
	body.shin_width = Vector2(4.5, 4.2)
	body.sleeve = Vector3(3.0, 2.7, 3.3)
	body.wrist = Vector2(1.95, 1.75)
	body.hand = 2.05
	body.sash_height = 4.4
	body.flap = 3.0
	body._set_depths(7.4, 5.0, 5.2, 5.0)
	return body


func _init() -> void:
	super()
	shoulders = [Vector4(0.4, 4.0, -20.0, 20.0), Vector4(1.8, -4.0, -20.0, 20.0)]
	shoulder_drop = 4.4
	slope = Vector2.ZERO
	nape = Vector2(-9.0, -8.0)
	crown = Vector2(0.5, -13.0)
	has_natural_arms = true
	gait = SideElderGait.new()
	manners = {
		&"clip.stand": &"clip.elder_stand", &"clip.laugh": &"clip.elder_laugh", &"clip.cry": &"clip.elder_cry", &"clip.drink": &"clip.elder_drink", &"clip.cough": &"clip.elder_cough",
		&"clip.punch": &"clip.strike", &"clip.punches": &"clip.strikes", &"clip.fist_critical": &"clip.strikes",
	}
	walk.fill(SideBody.NONE)
	run.fill(SideBody.NONE)
	narrow.fill(SideBody.NONE)
	show_behind.fill(0.0)


func _set_bones(legs: float, arms: float) -> void:
	thigh = 21.0 * legs
	shin = 20.5 * legs
	ankle = 3.2 * legs
	foot = 6.4 * legs
	leg_scale = _LEG * legs
	upper_arm = 16.4 * arms
	forearm = 15.4 * arms
	arm_scale = _ARM * arms
	hips = Vector2(-legs, legs)


# Sideways place of the joints from the side; seen from the front, arms hang
# clear of the body and the feet stand apart.
func _set_depths(shoulder: float, hip: float, knee: float, foot_apart: float) -> void:
	depth = SideBody.make_joints({
		SideRig.SH: shoulder, SideRig.EL: shoulder + 1.4, SideRig.WR: shoulder + 2.4, SideRig.HA: shoulder + 2.6, SideRig.FI: shoulder + 2.8,
		SideRig.HIP: hip, SideRig.KN: knee, SideRig.AN: foot_apart, SideRig.TOE: foot_apart + 0.8, SideRig.SOLE: foot_apart,
	}, {SideRig.TIP: shoulder + 2.6, SideRig.MID: shoulder + 2.6, SideRig.BUTT: shoulder + 2.6, SideRig.MOUTH: -6.0, SideRig.HILT: -6.0, SideRig.SCABBARD_END: -8.0}, 0.0)
	wide = SideBody.make_joints({
		SideRig.SH: shoulder + 0.4, SideRig.EL: shoulder + 4.8, SideRig.WR: shoulder + 7.4, SideRig.HA: shoulder + 8.0, SideRig.FI: shoulder + 8.2,
		SideRig.HIP: hip + 0.4, SideRig.KN: knee + 0.8, SideRig.AN: foot_apart + 1.4, SideRig.TOE: foot_apart + 1.8, SideRig.SOLE: foot_apart + 1.4,
	}, {SideRig.MOUTH: -11.2, SideRig.HILT: -9.9, SideRig.SCABBARD_END: -22.0}, SideBody.NONE)
