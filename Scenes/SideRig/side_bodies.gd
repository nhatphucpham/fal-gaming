class_name SideBodies
extends RefCounted
## The types of characters there are, each made once: a new type is one
## entry in `Kind`, one in `get_body` and its measures.
## [codeblock]
## look.body = SideBodies.Kind.FIGHTER
## [/codeblock]

enum Kind { WOMAN, FIGHTER, SCHOLAR, CHILD, STOUT, PAUPER, OLD_MAN, OLD_WOMAN, HERO, HEROINE }

static var _bodies: Dictionary[Kind, SideBody] = {}


static func get_body(kind: Kind) -> SideBody:
	if not _bodies.has(kind):
		var makers: Dictionary[Kind, Callable] = {
			Kind.WOMAN: _make_woman, Kind.FIGHTER: _make_fighter, Kind.SCHOLAR: _make_scholar,
			Kind.CHILD: SideChild.make_body, Kind.STOUT: _make_stout, Kind.PAUPER: _make_pauper,
			Kind.OLD_MAN: SideElderBody.make_man, Kind.OLD_WOMAN: SideElderBody.make_woman,
			Kind.HERO: _make_hero, Kind.HEROINE: _make_heroine,
		}
		_bodies[kind] = makers[kind].call()
	return _bodies[kind]


## The body of a leading part in place of the usual one; the same for others.
static func get_lead(kind: Kind) -> Kind:
	const LEADS: Dictionary[Kind, Kind] = {Kind.SCHOLAR: Kind.HERO, Kind.WOMAN: Kind.HEROINE}
	return LEADS.get(kind, kind)


static func _make_woman() -> SideBody:
	var body := SideBody.new()
	body.manners = {
		&"clip.punch": &"clip.strike", &"clip.punches": &"clip.strikes", &"clip.fist_critical": &"clip.strikes",
		&"clip.guard_fists": &"clip.guard_bare", &"clip.slip": &"clip.dodge",
	}
	return body


# A tall strong man: long legs and arms, a long broad chest, a head that
# looks small on it.
static func _make_fighter() -> SideBody:
	const SIZE: float = 1.13
	var body := SideBody.new()
	body.head = SideBody.Head.MAN
	body.abdomen = 14.0
	body.chest = 22.0
	body.cane = 1.2
	body.seat_size = 1.35
	body.upper_arm = 18.2
	body.forearm = 16.4
	body.thigh = 23.0 * SIZE
	body.shin = 22.5 * SIZE
	body.ankle = 3.4 * SIZE
	body.foot = 7.5 * SIZE
	body.leg_scale = SIZE
	body.arm_scale = SIZE
	body.shoulders = [Vector4(-4.2, 10.0, -9.5, 7.0), Vector4(4.2, -8.0, -5.0, 11.0)]
	body.shoulder_drop = 6.5
	body.slope = Vector2.ZERO
	body.hips = Vector2(-1.5, 1.7)
	body.scabbard_at = Vector2(8.5, -3.0)
	body.belt = Vector2(4.4, -3.6)
	body.hilt_length = 18.4
	body.haft_clearance = 6.6
	body.guard_at = Vector2(6.6, 6.6)
	body.knot = Vector2(-8.8, -13.0)
	body.crown = Vector2(0.0, -12.0)
	body.has_natural_arms = true
	body.gait = SideFighterGait.new()
	body.manners = {&"clip.stand": &"clip.fighter_stand", &"clip.roll": &"clip.fighter_roll", &"clip.guard_bare": &"clip.guard_fists"}
	body.depth = SideBody.make_joints({SideRig.SH: 15.5, SideRig.EL: 18.0, SideRig.WR: 13.5, SideRig.HA: 12.0, SideRig.FI: 11.8, SideRig.HIP: 5.0, SideRig.KN: 6.0, SideRig.AN: 5.4, SideRig.TOE: 5.0, SideRig.SOLE: 4.0},
		{SideRig.TIP: 12.0, SideRig.MID: 12.0, SideRig.BUTT: 12.0, SideRig.MOUTH: -7.0, SideRig.HILT: -7.0, SideRig.SCABBARD_END: -9.0}, 0.0)
	body.wide = SideBody.make_joints({SideRig.SH: 14.4, SideRig.EL: 19.4, SideRig.WR: 22.0, SideRig.HA: 22.4, SideRig.FI: 22.2, SideRig.HIP: 5.0, SideRig.KN: 7.2, SideRig.AN: 8.0, SideRig.TOE: 8.0, SideRig.SOLE: 8.0},
		{SideRig.MOUTH: -12.5, SideRig.HILT: -11.2, SideRig.SCABBARD_END: -24.0}, SideBody.NONE)
	body.tuck = SideBody.make_joints({SideRig.WR: 5.0, SideRig.HA: 7.0, SideRig.FI: 7.6}, {}, 0.0)
	body.walk.fill(SideBody.NONE)
	body.run.fill(SideBody.NONE)
	body.show_behind.fill(0.0)
	return body


# A slender man: long bones, narrow sloping shoulders, long neck. The
# swordsman is this body in other clothes.
static func _make_scholar() -> SideBody:
	const SIZE: float = 1.04
	var body := SideBody.new()
	body.head = SideBody.Head.SCHOLAR
	body.abdomen = 12.5
	body.chest = 19.5
	body.upper_arm = 16.0
	body.forearm = 14.8
	body.thigh = 24.0
	body.shin = 24.0
	body.ankle = 3.2
	body.foot = 6.6
	body.leg_scale = SIZE
	body.arm_scale = 1.044
	body.haft_clearance = 4.1
	body.blade_scale = 1.3
	body.shoulders = [Vector4(-0.8, 5.0, -20.0, 20.0), Vector4(1.2, -5.0, -20.0, 20.0)]
	body.shoulder_drop = 5.4
	body.slope = Vector2.ZERO
	body.hips = Vector2(-1.2, 1.2)
	body.scabbard_at = Vector2(7.0, -4.0)
	body.scabbard_rise = Vector2(-3.4, -5.6)
	body.belt = Vector2(5.0, -4.0)
	body.hilt_length = 17.1
	body.guard_at = Vector2(7.8, 4.6)
	body.nape = Vector2(-7.3, -10.3)
	body.knot = Vector2(-8.8, -16.5)
	body.crown = Vector2(0.6, -13.7)
	body.has_natural_arms = true
	body.gait = SideScholarGait.new()
	body.manners = {
		&"clip.stand": &"clip.scholar_stand", &"clip.bow": &"clip.scholar_bow", &"clip.laugh": &"clip.scholar_laugh",
		&"clip.cry": &"clip.scholar_cry", &"clip.think": &"clip.scholar_think", &"clip.rage": &"clip.scholar_rage",
		&"clip.guard": &"clip.blade_guard", &"clip.cut": &"clip.blade_cut", &"clip.combo": &"clip.blade_combo", &"clip.critical": &"clip.blade_critical",
	}
	body.depth = SideBody.make_joints({SideRig.SH: 7.6, SideRig.EL: 8.5, SideRig.WR: 9.0, SideRig.HA: 9.0, SideRig.FI: 9.0, SideRig.HIP: 3.6, SideRig.KN: 4.0, SideRig.AN: 3.8, SideRig.TOE: 3.8, SideRig.SOLE: 3.8},
		{SideRig.TIP: 9.0, SideRig.MID: 9.0, SideRig.BUTT: 9.0, SideRig.MOUTH: -8.6, SideRig.HILT: -8.6, SideRig.SCABBARD_END: -10.6}, 0.0)
	body.wide = SideBody.make_joints({SideRig.SH: 8.6, SideRig.EL: 12.8, SideRig.WR: 15.6, SideRig.HA: 16.2, SideRig.FI: 16.4, SideRig.HIP: 4.0, SideRig.KN: 5.0, SideRig.AN: 5.4, SideRig.TOE: 5.4, SideRig.SOLE: 5.4},
		{SideRig.MOUTH: -13.2, SideRig.HILT: -13.2, SideRig.SCABBARD_END: -15.6}, SideBody.NONE)
	body.walk.fill(SideBody.NONE)
	body.run.fill(SideBody.NONE)
	body.show_behind.fill(0.0)
	return body


# The scholar's bones as a grown fighter has them: six heads tall, wide in
# the shoulder, narrow in the hip.
static func _make_hero() -> SideBody:
	var body := _make_scholar()
	body.abdomen = 13.5
	body.chest = 21.5
	body.neck_length = 1.4
	body.upper_arm = 18.0
	body.forearm = 16.0
	body.thigh = 28.0
	body.shin = 27.6
	body.ankle = 3.4
	body.foot = 7.4
	body.leg_scale = 55.6 / 46.15
	body.arm_scale = 34.0 / 29.5
	body.cloth = 1.22
	body.seat_size = 1.08
	body.build = Vector3(1.12, 1.1, 0.96)
	body.blade_scale = 1.42
	body.manners[&"clip.stand"] = &"clip.lead_stand"
	body.manners[&"clip.critical"] = &"clip.lead_critical"
	body.shoulder_drop = 5.7
	body.figure_scale = 0.93
	_shrink_head(body, 0.86)
	body.depth = SideBody.make_joints({SideRig.SH: 9.4, SideRig.EL: 10.4, SideRig.WR: 10.2, SideRig.HA: 10.0, SideRig.FI: 10.0, SideRig.HIP: 3.8, SideRig.KN: 4.2, SideRig.AN: 4.0, SideRig.TOE: 4.0, SideRig.SOLE: 4.0},
		{SideRig.TIP: 10.0, SideRig.MID: 10.0, SideRig.BUTT: 10.0, SideRig.MOUTH: -8.6, SideRig.HILT: -8.6, SideRig.SCABBARD_END: -10.6}, 0.0)
	body.wide = SideBody.make_joints({SideRig.SH: 10.6, SideRig.EL: 12.7, SideRig.WR: 13.4, SideRig.HA: 13.5, SideRig.FI: 13.2, SideRig.HIP: 4.0, SideRig.KN: 5.0, SideRig.AN: 5.4, SideRig.TOE: 5.8, SideRig.SOLE: 5.4},
		{SideRig.MOUTH: -10.4, SideRig.HILT: -10.0, SideRig.SCABBARD_END: -13.8}, SideBody.NONE)
	return body


# The woman's bones, longer in the leg and slender.
static func _make_heroine() -> SideBody:
	var body := _make_woman()
	body.abdomen = 13.6
	body.chest = 16.4
	body.neck_length = 1.2
	body.upper_arm = 16.6
	body.forearm = 14.8
	body.thigh = 27.4
	body.shin = 26.6
	body.ankle = 3.4
	body.foot = 7.0
	body.leg_scale = 54.0 / 45.5
	body.arm_scale = 31.4 / 29.5
	body.cloth = 1.16
	body.build = Vector3(0.98, 1.08, 0.86)
	body.shoulder_drop = 3.9
	body.figure_scale = 0.93
	_shrink_head(body, 0.85)
	body.wide = SideBody.make_joints({SideRig.SH: 7.9, SideRig.EL: 11.6, SideRig.WR: 13.0, SideRig.HA: 13.2, SideRig.FI: 13.0, SideRig.HIP: 3.6, SideRig.KN: 4.2, SideRig.AN: 4.4, SideRig.TOE: 4.8, SideRig.SOLE: 4.4},
		{SideRig.MOUTH: -11.2, SideRig.HILT: -9.9, SideRig.SCABBARD_END: -22.0}, SideBody.NONE)
	return body


static func _shrink_head(body: SideBody, size: float) -> void:
	body.head_size = size
	for point: StringName in [&"nape", &"temple", &"knot", &"crown", &"chin", &"lips"]:
		body.set(point, (body.get(point) as Vector2) * size)


# A stout middle-aged man: short legs, the belly well ahead of him, arms
# that hang wide of it.
static func _make_stout() -> SideBody:
	const SIZE: float = 0.79
	var body := SideBody.new()
	body.head = SideBody.Head.STOUT
	body.has_belly = true
	body.abdomen = 13.0
	body.chest = 17.0
	body.upper_arm = 15.5
	body.forearm = 13.5
	body.thigh = 18.2
	body.shin = 17.3
	body.ankle = 3.2
	body.foot = 7.0
	body.leg_scale = SIZE
	body.overhead = Vector2(0.0, -31.5)
	body.haft_clearance = 5.2
	body.shoulders = [Vector4(-0.8, 4.0, -9.0, 9.0), Vector4(0.6, -4.0, -9.0, 9.0)]
	body.shoulder_drop = 6.0
	body.slope = Vector2.ZERO
	body.hips = Vector2(-1.0, 1.0)
	body.scabbard_at = Vector2(15.0, -1.0)
	body.crown = Vector2(-1.0, -16.0)
	body.has_natural_arms = true
	body.gait = SideStoutGait.new()
	body.manners = {
		&"clip.stand": &"clip.stout_stand", &"clip.stand_facing": &"clip.stout_stand_facing", &"clip.laugh": &"clip.stout_laugh", &"clip.rage": &"clip.stout_rage",
		&"clip.cheer": &"clip.stout_cheer", &"clip.guard_bare": &"clip.guard_fists",
	}
	var arms: Dictionary = {SideRig.SH: 13.2, SideRig.EL: 21.0, SideRig.WR: 23.4, SideRig.HA: 23.8, SideRig.FI: 23.8}
	var legs: Dictionary = {SideRig.HIP: 7.4, SideRig.KN: 8.6, SideRig.AN: 9.0, SideRig.TOE: 9.0, SideRig.SOLE: 9.0}
	body.depth = SideBody.make_joints(arms.merged(legs),
		{SideRig.TIP: 22.0, SideRig.MID: 22.0, SideRig.BUTT: 22.0, SideRig.MOUTH: -18.0, SideRig.HILT: -18.0, SideRig.SCABBARD_END: -20.0}, 0.0)
	body.wide = SideBody.make_joints(arms.merged(legs), {SideRig.MOUTH: -19.0, SideRig.HILT: -17.8, SideRig.SCABBARD_END: -29.0}, SideBody.NONE)
	body.narrow = SideBody.make_joints({SideRig.EL: 21.5, SideRig.WR: 14.0, SideRig.HA: 11.5, SideRig.FI: 9.0}, {}, SideBody.NONE)
	body.tuck = SideBody.make_joints({SideRig.WR: 5.0, SideRig.HA: 7.0, SideRig.FI: 7.6}, {}, 0.0)
	body.walk.fill(SideBody.NONE)
	body.run.fill(SideBody.NONE)
	body.show_behind.fill(0.0)
	return body


# A starved man of forty: long thin bones, narrow shoulders, a bent back and
# a head that looks big on its thin neck.
static func _make_pauper() -> SideBody:
	var body := SideBody.new()
	body.head = SideBody.Head.GAUNT
	body.seat_size = 0.76
	body.abdomen = 12.0
	body.chest = 17.5
	body.upper_arm = 16.5
	body.forearm = 15.5
	body.thigh = 23.5
	body.shin = 23.5
	body.ankle = 3.0
	body.foot = 6.6
	body.leg_scale = 47.0 / 45.5
	body.arm_scale = 32.0 / 29.5
	body.haft_clearance = 3.9
	body.shoulders = [Vector4(-0.4, 3.0, -20.0, 20.0), Vector4(0.6, -3.0, -20.0, 20.0)]
	body.slope = Vector2.ZERO
	body.hips = Vector2(-1.0, 1.0)
	body.stoop = 9.0
	body.pace = Vector3(0.65, 0.65, 0.65)
	body.scabbard_at = Vector2(7.0, -2.4)
	body.belt = Vector2(4.0, -2.0)
	body.nape = Vector2(-7.4, -6.8)
	body.temple = Vector2(-1.0, -12.4)
	body.knot = Vector2(-7.4, -13.4)
	body.crown = Vector2(2.2, -12.3)
	body.has_natural_arms = true
	body.gait = SidePauperGait.new()
	body.manners = {
		&"clip.stand": &"clip.pauper_stand", &"clip.tremble": &"clip.cower",
	}
	body.depth = SideBody.make_joints({SideRig.SH: 6.4, SideRig.EL: 7.9, SideRig.WR: 9.0, SideRig.HA: 9.2, SideRig.FI: 9.3, SideRig.HIP: 2.7, SideRig.KN: 3.3, SideRig.AN: 3.4, SideRig.TOE: 4.0, SideRig.SOLE: 3.4},
		{SideRig.TIP: 9.2, SideRig.MID: 9.2, SideRig.BUTT: 9.2, SideRig.MOUTH: -5.0, SideRig.HILT: -5.0, SideRig.SCABBARD_END: -7.0}, 0.0)
	body.wide = SideBody.make_joints({SideRig.SH: 7.0, SideRig.EL: 11.1, SideRig.WR: 13.6, SideRig.HA: 14.2, SideRig.FI: 14.3, SideRig.HIP: 3.1, SideRig.KN: 4.3, SideRig.AN: 4.8, SideRig.TOE: 4.8, SideRig.SOLE: 4.8},
		{SideRig.MOUTH: -9.6, SideRig.HILT: -8.4, SideRig.SCABBARD_END: -20.0}, SideBody.NONE)
	body.walk.fill(SideBody.NONE)
	body.run.fill(SideBody.NONE)
	body.show_behind.fill(0.0)
	return body
