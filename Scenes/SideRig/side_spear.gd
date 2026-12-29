class_name SideSpear
extends SideWeapon
## A spear is one stiff thing in the near hand: it holds the shaft `gF` from
## the butt, and the spear points along `sa`. With `two` the far hand is on
## the shaft too, `span` further on; when that is out of reach it slides
## closer and never lets go; below 0 it is on the other side of the near
## hand. HOLD 0 is a spear that was thrown.

const LENGTH: float = 120.0
## Of one that goes with a shield.
const SHORT_LENGTH: float = 108.0
## How far before the figure the shaft passes.
const _NEAR_DEPTH: float = 12.0
## Upright beside the figure, held in the near hand.
const _BESIDE: Dictionary = {"hold": 1, "two": 0, "sa": 180, "gF": 69}
const _BESIDE_HAND := Vector2(22, 11)
## Common clips in which the whole body leaves the ground or turns over: the
## spear lies along the way instead.
const LEVEL_CLIPS: Array[StringName] = [&"clip.roll", &"clip.jump", &"clip.child_trip", &"clip.knocked_back"]
const _LEVEL: Dictionary = {"hold": 1, "two": 0, "sa": 94, "gF": 52}
const _LEVEL_HAND := Vector2(-7, 29)
## Stood up behind its owner, whose hands are busy.
const STOOD_AWAY: Dictionary = {"hold": 1, "two": 0, "loose": 1, "kx": -19, "ky": 0, "sa": 180}
## On the ground beside who lies there, the point past the head.
const LAID: Dictionary = {"sa": 180}
## Slipped out of the hand it lies along its owner, the butt at the feet.
const _DROPPED_ANGLE: float = SideRestClips.LAID_BACK


func _init() -> void:
	clips = {
		&"act.attack": &"clip.spear_thrust", &"act.combo": &"clip.spear_thrusts", &"act.critical": &"clip.spear_critical",
		&"act.block": &"clip.spear_guard", &"act.dodge": &"clip.spear_slip", &"act.shoot": &"clip.spear_throw", &"act.raise": &"clip.spear_raise",
		&"clip.stand": &"clip.spear_stand", &"clip.stagger": &"clip.spear_stagger",
	}
	gap = SideClips.TARGET_X


## Common clips know nothing of a spear: the near hand keeps it.
func adapt(clip_id: StringName, keys: Array) -> Array:
	if SideSpearClips.CLIPS.has(clip_id) or keys.is_empty():
		return keys
	if SideRestClips.needs_hands(clip_id):
		var free := keys.duplicate(true)
		(free[0][2] as Dictionary).merge(SideRestClips.lay_beside(clip_id, STOOD_AWAY), true)
		return free
	var is_level := LEVEL_CLIPS.has(clip_id)
	var held: Array = []
	var own := keys.duplicate(true)
	SidePainClips.change_hands(clip_id, own)
	SidePainClips.lay_down(clip_id, own, LAID)
	for changed: Array in own:
		var fields: Dictionary = changed[2]
		for field: String in SideShaft.FREE_HAND:
			fields.erase(field)
		for field: String in ["aF", "inF", "prop"]:
			fields.erase(field)
		fields["hF"] = _LEVEL_HAND if is_level else _BESIDE_HAND
		held.append(changed)
	(held[0][2] as Dictionary).merge(_LEVEL if is_level else _BESIDE, true)
	return SideFrailClips.drop_shaft(clip_id, held, keys, _DROPPED_ANGLE)


func carry(pose: SidePose, _body: SideBody, phase: float, is_running: bool, _low: float) -> void:
	var v := pose.v
	var beat := sin(TAU * phase - 1.2)
	v[SidePose.HOLD] = 1.0
	v[SidePose.TWO] = 0.0
	v[SidePose.OPEN] = 0.0
	v[SidePose.W] = 0.0
	if is_running:
		v[SidePose.U] = -22.0 + 17.0 * beat
		v[SidePose.L] = v[SidePose.U] + 42.0 + 8.0 * beat
		v[SidePose.SA] = 94.0 + 3.0 * sin(2.0 * TAU * phase)
		v[SidePose.GF] = 50.0
	else:
		v[SidePose.U] = 24.0 + 5.0 * beat
		v[SidePose.L] = v[SidePose.U] + 84.0 - 3.0 * beat
		v[SidePose.SA] = 173.0 + 1.6 * beat
		v[SidePose.GF] = 52.0


## Puts the far hand on the shaft; returns how far apart the hands are.
static func hold(pose: SidePose, trunk: SideRig.Trunk, body: SideBody) -> float:
	var v := pose.v
	v[SidePose.W] = 0.0
	v[SidePose.OPEN] = 0.0
	var two := v[SidePose.TWO]
	if two < 0.01:
		return v[SidePose.SPAN]
	var hand := trunk.shoulders[SideRig.NEAR] + SideRig.dir(v[SidePose.U], body.upper_arm) + SideRig.dir(v[SidePose.L], body.forearm + SideRig.HAND)
	var shoulder := trunk.shoulders[SideRig.FAR]
	var span := v[SidePose.SPAN]
	while absf(span) > 5.0 and (hand + SideRig.dir(v[SidePose.SA], span)).distance_to(shoulder) > body.get_reach() - 0.4:
		span -= 0.5 * signf(span)
	var bones := SideRig.two_bone(shoulder, hand + SideRig.dir(v[SidePose.SA], span), body.upper_arm, body.forearm + SideRig.HAND, 1.0)
	var upper := SideKeys.get_natural(bones.x, trunk.lean)
	v[SidePose.U_B] = lerpf(v[SidePose.U_B], upper, two)
	v[SidePose.L_B] = lerpf(v[SidePose.L_B], upper + bones.y - bones.x, two)
	v[SidePose.W_B] *= 1.0 - two
	v[SidePose.OPEN_B] *= 1.0 - two
	return span


## Writes butt, middle and tip of the spear into the frame. The butt never
## goes into the ground: the shaft slides up through the hand.
static func place(frame: SideFrame) -> void:
	const NEARER: float = 8.0
	const LAID_NEARER: float = 11.0
	const LEVEL := Vector2(0.94, 0.97)
	var v := frame.pose.v
	if v[SidePose.LOOSE] > 0.0:
		_stand_alone(frame)
		return
	var hand := frame.local[SideRig.HA]
	var lean := clampf(-24.0 / maxf(12.0, frame.spear_gap), -0.5, 0.5) if v[SidePose.TWO] > 0.5 else 0.0
	var at := func(along: float) -> Vector2:
		if v[SidePose.SHIELD] > 0.0:
			return frame.project(hand + SideRig.dir(v[SidePose.SA], along), frame.aside[SideRig.HA] + along * sin(deg_to_rad(v[SidePose.FAN])) * absf(frame.sine))
		return frame.project(hand + SideRig.dir(v[SidePose.SA], along), clampf(_NEAR_DEPTH + lean * along, -16.0, 16.0))
	# Turned to or from us the arm opens: the shaft goes with the hand.
	var open: Vector2 = (frame.at[SideRig.HA] - at.call(0.0)) * absf(frame.sine) * (1.0 - minf(1.0, v[SidePose.TWO] * 2.0))
	var held := v[SidePose.GF]
	var butt: Vector2 = at.call(-held)
	var hand_y := frame.at[SideRig.HA].y
	# Half turned, beside a shield it stands nearer to us than the feet.
	var ground := NEARER * absf(2.0 * frame.sine * frame.cosine) if v[SidePose.SHIELD] > 0.0 else 0.0
	# Laid down in the hand it is on the ground before its owner.
	ground = maxf(ground, LAID_NEARER * smoothstep(LEVEL.x, LEVEL.y, absf(sin(deg_to_rad(v[SidePose.SA])))))
	if butt.y > ground and hand_y < 0.0:
		held *= (hand_y - ground) / (hand_y - butt.y)
	frame.at[SideRig.BUTT] = at.call(-held) + open
	frame.at[SideRig.TIP] = at.call((SHORT_LENGTH if v[SidePose.SHIELD] > 0.0 else LENGTH) - held) + open
	frame.at[SideRig.MID] = frame.at[SideRig.TIP].lerp(frame.at[SideRig.BUTT], 0.3)


# Beside an elbow when it is seen from the front or from behind, the one that
# is farther from us, or it would stand across the body.
static func _stand_alone(frame: SideFrame) -> void:
	const BESIDE: float = 9.0
	var v := frame.pose.v
	var aside := (maxf(frame.body.wide[SideRig.EL], frame.body.depth[SideRig.EL]) + BESIDE) * frame.sine
	var foot := Vector2(v[SidePose.KX], -v[SidePose.KY]) * frame.body.leg_scale
	var length := SHORT_LENGTH if v[SidePose.SHIELD] > 0.0 else LENGTH
	SideShaft.set_ends(frame, foot, foot + SideRig.dir(v[SidePose.SA], length), aside)
	frame.at[SideRig.MID] = frame.at[SideRig.TIP].lerp(frame.at[SideRig.BUTT], 0.3)
