class_name SideChild
extends RefCounted
## The measures of a child: about 60 tall beside a grown woman's 100, a head
## smaller than hers, narrow sloping shoulders, a round belly, short arms and
## legs. No weapon and no blow is ever theirs.

const HIP_HEIGHT: float = 28.0
## A child's legs beside those the clips are written for.
const LEG_SCALE: float = HIP_HEIGHT / 50.1
const HAND_SCALE: float = 0.66
## Of the head's anchor points as they were drawn first.
const HEAD_SIZE: float = 0.86
## The head is held up this far, or the shoulders would hide the neck.
const NECK_UP: float = 3.8
## All of the figure beside grown ones.
const FIGURE_SIZE: float = 0.86

const _UPPER_ARM: float = 10.0
const _FOREARM: float = 9.0
const _GROWN_ARM: float = 29.5


static func make_body() -> SideBody:
	var body := SideBody.new()
	body.head = SideBody.Head.CHILD
	body.seat_size = 0.72
	body.abdomen = 8.0
	body.chest = 9.5
	body.upper_arm = _UPPER_ARM
	body.forearm = _FOREARM
	body.thigh = 12.5
	body.shin = 12.0
	body.ankle = 2.6
	body.foot = 5.0
	body.leg_scale = LEG_SCALE
	body.way_scale = LEG_SCALE
	body.arm_scale = (_UPPER_ARM + _FOREARM) / _GROWN_ARM
	body.hand_scale = HAND_SCALE
	body.stature = 0.69
	body.figure_scale = FIGURE_SIZE
	body.chest_height = 41.0
	body.head_depth = 10.0
	body.pace = Vector3(0.7, 0.45, 0.47)
	body.shoulders = [Vector4(-0.4, 3.0, -20.0, 20.0), Vector4(0.6, -3.0, -20.0, 20.0)]
	body.shoulder_drop = 2.6
	body.slope = Vector2.ZERO
	body.hips = Vector2(-1.0, 1.0)
	body.belt = Vector2(4.4, -2.6)
	body.nape = _on_head(Vector2(-9.4, -5.4))
	body.knot = _on_head(Vector2(-8.0, -23.6))
	# The other bun's knot: a child has no lock before the ear.
	body.temple = _on_head(Vector2(-1.0, -24.0))
	body.crown = _on_head(Vector2(0.5, -13.0))
	body.has_natural_arms = true
	body.is_harmless = true
	body.gait = SideChildGait.new()
	body.manners = {
		&"clip.stand": &"clip.child_stand", &"clip.stand_facing": &"clip.child_stand_facing", &"clip.cheer": &"clip.child_cheer",
		&"clip.jump": &"clip.child_jump", &"clip.bow": &"clip.child_bow", &"clip.laugh": &"clip.child_laugh",
		&"clip.cry": &"clip.child_cry", &"clip.rage": &"clip.child_sulk", &"clip.read": &"clip.child_read", &"clip.fan": &"clip.child_fan",
	}
	body.depth = SideBody.make_joints({SideRig.SH: 3.9, SideRig.EL: 4.8, SideRig.WR: 5.4, SideRig.HA: 5.5, SideRig.FI: 5.7, SideRig.HIP: 2.6, SideRig.KN: 3.2, SideRig.AN: 3.0, SideRig.TOE: 3.8, SideRig.SOLE: 3.0},
		{SideRig.KNOT: 3.8, SideRig.TEMPLE: -3.8}, 0.0)
	body.wide = SideBody.make_joints({SideRig.SH: 4.9, SideRig.EL: 7.7, SideRig.WR: 10.1, SideRig.HA: 10.5, SideRig.FI: 10.7, SideRig.HIP: 3.2, SideRig.KN: 4.4, SideRig.AN: 4.9, SideRig.TOE: 4.9, SideRig.SOLE: 4.9},
		{SideRig.KNOT: 11.2, SideRig.TEMPLE: -11.2}, SideBody.NONE)
	body.narrow = SideBody.make_joints({SideRig.EL: 7.4, SideRig.WR: 3.0, SideRig.HA: 1.4, SideRig.FI: 0.3}, {}, SideBody.NONE)
	body.walk.fill(SideBody.NONE)
	body.run.fill(SideBody.NONE)
	body.show_behind.fill(0.0)
	return body


static func _on_head(point: Vector2) -> Vector2:
	return point * HEAD_SIZE + Vector2(0.0, 1.0 - NECK_UP)
