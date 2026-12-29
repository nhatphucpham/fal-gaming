class_name SideStaff
extends SideCane
## A mage's staff, taller than its owner, a light on top. It is planted and
## carried like a cane, but both hands hold it, the far one above the near;
## only to slam it down, to let a light fly or to make a gesture one hand is
## enough. Its moves are SideStaffClips.

const LENGTH: float = 100.0
## From its top to the near hand: with both hands, alone, and carried off
## the ground.
const GRIP: float = 48.0
const GRIP_ALONE: float = 41.3
const _GRIP_CARRIED: float = 57.0
## The far hand is so far towards the light.
const SPAN: float = -13.5
## How far the near arm goes out to its own side for a planted staff, in
## degrees: standing, and to slam it down.
const ASIDE: float = 6.7
const ASIDE_ALONE: float = 9.3
const ASIDE_WALKING: float = 7.8
const PLANTED: Dictionary = {
	"hold": SideShaft.STAFF, "two": 1, "span": SPAN, "gF": GRIP, "plant": 1, "kx": 15.4, "ky": 0, "sa": 0, "open": 0, "oF": ASIDE, "qF": ASIDE,
}
## Bent by a blow it leans on it: carried, so long a shaft would cross its
## face and go into the ground.
const _LEANING_CLIPS: Array[StringName] = [&"clip.hit_belly", &"clip.hit_back"]
const _LEANT_ON: Dictionary = {"plant": 1, "kx": 30, "ky": 0}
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
	if _LEANING_CLIPS.has(clip_id):
		(out[0][2] as Dictionary).merge(_LEANT_ON, true)
	var is_held := false
	for key: Array in out:
		var fields: Dictionary = key[2]
		if fields.has("hold"):
			is_held = fields["hold"] == SideShaft.CANE
			fields["hold"] = SideShaft.STAFF if is_held else fields["hold"]
		if not is_held or not (fields.has("gF") or fields.get("sa") == SideFrailClips.DROPPED["sa"]):
			continue
		var is_standing: bool = fields.get("plant", 0) == 1 or fields.get("loose", 0) == 1
		if is_standing and (SideRestClips.is_lying_down(clip_id) or fields["sa"] == SideFrailClips.DROPPED["sa"]):
			fields["ky"] = 3.0
			continue
		fields["gF"] = GRIP_ALONE if is_standing else _GRIP_CARRIED
		fields["sa"] = 2.0 if is_standing else (LEVEL if LEVEL_CLIPS.has(clip_id) else CARRIED)
	return out


func get_gait(body: SideBody) -> SideGait:
	return SideLightGait.get_shared() if body.gait is SideScholarGait else body.gait


# Both hands on it in any gait. Walking, its foot stands where it was put
# down for most of a step and is then lifted ahead; the hands move far less.
func carry(pose: SidePose, body: SideBody, phase: float, is_running: bool, low: float) -> void:
	const DOWN: float = 0.62
	const REACH: float = 0.44
	const AHEAD: float = 8.7
	const LIFT: float = 5.8
	const HAND_X: float = 16.3
	const HAND_FOLLOWS: float = 0.42
	const FOOT_X: float = 17.3 ## Where the hand is right over the foot.
	super(pose, body, phase, is_running, low)
	var v := pose.v
	v[SidePose.HOLD] = SideShaft.STAFF
	v[SidePose.TWO] = 1.0
	v[SidePose.SPAN] = SPAN
	v[SidePose.O] = 0.0 if is_running else ASIDE_WALKING
	v[SidePose.Q] = v[SidePose.O]
	if is_running:
		SideRod.lean_ahead(pose)
		_carry_across(pose, body, phase)
		return
	var stride := get_gait(body).walk_stride
	var turn := fposmod(phase + 0.5, 1.0)
	var swing := maxf(0.0, turn - DOWN) / (1.0 - DOWN)
	v[SidePose.KX] = stride * (REACH - minf(turn, DOWN) + DOWN * SideKeys.ease_value("io", swing)) + AHEAD
	v[SidePose.KY] = LIFT * sin(PI * swing)
	v[SidePose.GF] = GRIP
	var hand_x := HAND_X + HAND_FOLLOWS * (v[SidePose.KX] - FOOT_X)
	v[SidePose.SA] = rad_to_deg(asin((v[SidePose.KX] - hand_x) / (LENGTH - GRIP)))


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


## Puts the far hand on the shaft above the near one; returns how far apart
## they are, closer where it would be out of reach.
static func hold_above(pose: SidePose, trunk: SideRig.Trunk, body: SideBody) -> float:
	const CLOSEST: float = 5.0
	const LOOSE: float = 0.1 ## A hand may be this far off the shaft.
	var v := pose.v
	v[SidePose.W] = 0.0
	v[SidePose.OPEN] = 0.0
	var two := v[SidePose.TWO]
	var span := v[SidePose.SPAN]
	if two < 0.01:
		return span
	var fore := body.forearm + SideRig.HAND
	var out := deg_to_rad(v[SidePose.O])
	var low := deg_to_rad(v[SidePose.Q])
	var hand := trunk.shoulders[SideRig.NEAR] + SideRig.dir(v[SidePose.U], body.upper_arm * cos(out)) + SideRig.dir(v[SidePose.L], fore * cos(low))
	# How far the hand is out to the far side of its shoulder: below 0, across.
	var aside := -2.0 * absf(body.depth[SideRig.SH]) - body.upper_arm * sin(out) - fore * sin(low)
	aside = maxf(aside, -0.9 * body.get_reach())
	var way := hand + SideRig.dir(v[SidePose.SA], span) - trunk.shoulders[SideRig.FAR]
	var arm := _reach_across(way.length(), aside, body)
	while arm.z > LOOSE and absf(span) > CLOSEST:
		span -= 0.5 * signf(span)
		way = hand + SideRig.dir(v[SidePose.SA], span) - trunk.shoulders[SideRig.FAR]
		arm = _reach_across(way.length(), aside, body)
	var bones := SideRig.two_bone(Vector2.ZERO, way, body.upper_arm * cos(arm.x), fore * cos(arm.y), 1.0)
	var upper := SideKeys.get_natural(bones.x, trunk.lean)
	v[SidePose.U_B] = lerpf(v[SidePose.U_B], upper, two)
	v[SidePose.L_B] = lerpf(v[SidePose.L_B], upper + bones.y - bones.x, two)
	v[SidePose.O_B] = lerpf(v[SidePose.O_B], rad_to_deg(arm.x), two)
	v[SidePose.Q_B] = lerpf(v[SidePose.Q_B], rad_to_deg(arm.y), two)
	v[SidePose.W_B] *= 1.0 - two
	v[SidePose.OPEN_B] *= 1.0 - two
	return span


# How far out upper arm (x) and forearm (y) of the far side go, in radians,
# to a hand `length` away and `aside`, and what it falls short of it (z). The
# elbow points out to the far side rather than down, so from the side that
# arm is almost straight and goes the same way as the near one.
static func _reach_across(length: float, aside: float, body: SideBody) -> Vector3:
	const STEPS: int = 28
	const MOST_IN: float = 0.8
	const MOST_ACROSS: float = 0.85
	const EASY: float = 1.05 ## The arm may be this much longer than the way.
	var fore := body.forearm + SideRig.HAND
	# Reaching far across, the upper arm lies close instead of pointing out.
	var least := minf(0.0, (aside + 0.8 * fore) / body.upper_arm)
	var best := Vector3(0.0, 0.0, INF)
	for step: int in STEPS:
		var share := minf(maxf(-MOST_IN, least) + step * 0.03, MOST_ACROSS)
		var across := clampf((aside - body.upper_arm * share) / fore, -MOST_ACROSS, MOST_ACROSS)
		var upper := body.upper_arm * sqrt(1.0 - share * share)
		var lower := fore * sqrt(1.0 - across * across)
		var short := maxf(0.0, maxf(length - upper - lower, absf(upper - lower) - length))
		if short < best.z or short <= 0.0:
			best = Vector3(asin(share), asin(across), short)
		if short <= 0.0 and (least < 0.0 or upper + lower <= length * EASY):
			break
	return best


# Slanting before the body, its light ahead.
func _carry_across(pose: SidePose, body: SideBody, phase: float) -> void:
	var v := pose.v
	var turn := TAU * phase
	var hand := _RUN_HAND + Vector2(1.4 * sin(turn - 1.0), 0.9 * cos((turn - 0.5) * 2.0))
	var level := (absf(body.depth[SideRig.HA]) - absf(body.depth[SideRig.SH])) / body.arm_scale
	SideKeys.reach_out(pose, body, SideRig.trunk(pose, body), SideRig.NEAR, Vector3(hand.x, hand.y, level))
	v[SidePose.GF] = _RUN_GRIP
	v[SidePose.SA] = _RUN_ANGLE + 2.0 * sin(turn * 2.0)
