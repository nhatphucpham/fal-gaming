class_name SideCane
extends SideWeapon
## A walking cane in the near hand, knob up. Planted ("plant") its tip stands
## on the ground and the arm is solved onto it on every frame, so it neither
## slides nor slips out of the hand; "loose" it leans there alone while the
## hands do something else. Not planted it goes where the hand holds it. It
## is as long as its owner needs (SideBody.cane), unlike a spear.

## At the clips' size: a cane, and from its knob to the hand.
const _LENGTH: float = 50.9
const _KNOB: float = 7.66
## The other shafts that are held like one.
const _LENGTHS: Dictionary[int, float] = {SideShaft.BROOM: 64.6, SideShaft.STAFF: SideStaff.LENGTH}
## This much is always seen above the hand.
const _LEAST_ABOVE: float = 3.0
const _STANDING: Dictionary = {"hold": SideShaft.CANE, "two": 0, "plant": 1, "kx": 23, "ky": 0, "sa": 9, "gF": _KNOB}
## Beside the bench, and leaning on it.
const _SITTING: Dictionary = {"hold": SideShaft.CANE, "two": 0, "plant": 1, "kx": 34, "ky": 0, "sa": 8, "gF": _KNOB}
const _LEANING: Dictionary = {"hold": SideShaft.CANE, "two": 0, "loose": 1, "kx": -15.3, "ky": 0, "sa": 12, "gF": _KNOB}
## In the hand, off the ground: feet leave their place or the body turns over.
const _CARRIED: Dictionary = {"hold": SideShaft.CANE, "two": 0, "sa": 52, "gF": _KNOB}
## On the ground beside who lies there, the tip to the feet.
const _LAID: Dictionary = {"sa": 4}
const _CARRYING_CLIPS: Array[StringName] = [
	&"clip.roll", &"clip.jump", &"clip.fall", &"clip.rise", &"clip.hit", &"clip.cheer", &"clip.rage", &"clip.dodge", &"clip.gather", &"clip.release", &"clip.palm", &"clip.chant",
	&"clip.hit_belly", &"clip.hit_back", &"clip.knocked_back",
]
## Hanging straight down by the side.
const _TURNING: Dictionary = {"hold": SideShaft.CANE, "two": 0, "sa": 2, "gF": _KNOB}
const _TURNING_CLIPS: Array[StringName] = [&"clip.turn_back", &"clip.turn_us", &"clip.turn_side", &"clip.stand_facing"]
const _SITTING_CLIPS: Array[StringName] = [&"clip.sit", &"clip.seated", &"clip.get_up"]
## Both hands are needed: it is out of sight.
const _WITHOUT_CLIPS: Array[StringName] = [&"clip.shoot", &"clip.pray", &"clip.elder_cry", &"clip.sweep", &"clip.call"]
## Both hands are busy: it stands there alone.
const _ALONE: Dictionary = {"hold": SideShaft.CANE, "two": 0, "loose": 1, "kx": -15, "ky": 0, "sa": 6, "gF": _KNOB}
const _ALONE_CLIPS: Array[StringName] = [&"clip.shy", &"clip.read", &"clip.write", &"clip.fan", &"clip.recite", &"clip.drink"]


func _init() -> void:
	is_firm = true
	gap = 74.0
	clips = {
		&"act.attack": &"clip.cane_tap", &"act.combo": &"clip.cane_beat", &"act.critical": &"clip.cane_critical",
		&"act.block": &"clip.cane_guard", &"act.dodge": &"clip.cane_slip", &"act.raise": &"clip.cane_raise",
		&"act.scold": &"clip.cane_scold", &"act.point": &"clip.cane_point",
		&"clip.stand": &"clip.cane_stand", &"clip.stagger": &"clip.cane_stagger",
	}


func adapt(clip_id: StringName, keys: Array) -> Array:
	if SideCaneClips.CLIPS.has(clip_id) or _WITHOUT_CLIPS.has(clip_id) or keys.is_empty():
		return keys
	if _SITTING_CLIPS.has(clip_id):
		return _hold_through(keys, _SITTING)
	if SideLifeClips.SEATED.has(clip_id):
		return _hold_through(keys, _LEANING)
	if _ALONE_CLIPS.has(clip_id) or SideRestClips.needs_hands(clip_id):
		return _hold_through(keys, SideRestClips.lay_beside(clip_id, _ALONE))
	if _TURNING_CLIPS.has(clip_id):
		return _hold_through(keys, _TURNING)
	var own := keys.duplicate(true)
	SidePainClips.change_hands(clip_id, own)
	SidePainClips.lay_down(clip_id, own, _LAID)
	return SideFrailClips.drop_shaft(clip_id, _hold_through(own, _CARRIED if _CARRYING_CLIPS.has(clip_id) else _STANDING), keys)


# A foot walks and the cane steps with the far one; hurrying it is carried.
func carry(pose: SidePose, body: SideBody, phase: float, is_running: bool, _low: float) -> void:
	const REACH: float = 0.75
	const CARRIED_ANGLE: float = 22.0
	var v := pose.v
	v[SidePose.HOLD] = SideShaft.CANE
	v[SidePose.GF] = _KNOB
	v[SidePose.OPEN] = 0.0
	if is_running:
		v[SidePose.U] = 2.0 + 0.5 * (v[SidePose.U] + 1.0)
		v[SidePose.L] = v[SidePose.U] + 16.0
		v[SidePose.SA] = v[SidePose.L] + CARRIED_ANGLE
		return
	var stride := body.gait.walk_stride
	var tip := _step_ahead(fposmod(phase + 0.5, 1.0))
	v[SidePose.PLANT] = 1.0
	v[SidePose.KX] = tip.x * stride
	v[SidePose.KY] = tip.y * stride
	v[SidePose.SA] = 0.7 * rad_to_deg((tip.x - REACH * 0.62) * stride / _LENGTH)


# Where the tip is, as shares of a whole step.
func _step_ahead(u: float) -> Vector2:
	const DOWN: float = 0.62
	if u <= DOWN:
		return Vector2(0.75 - u, 0.0)
	var swing := (u - DOWN) / (1.0 - DOWN)
	return Vector2(lerpf(0.75 - DOWN, 0.75, smoothstep(0.0, 1.0, swing)) + 0.03 * sin(TAU * swing), 0.11 * sin(PI * swing))


static func _hold_through(keys: Array, held: Dictionary) -> Array:
	var out := keys.duplicate(true)
	(out[0][2] as Dictionary).merge(held, true)
	if not held.has("loose"):
		for key: Array in out:
			for field: String in SideShaft.FREE_HAND:
				(key[2] as Dictionary).erase(field)
	return out


## Puts the near hand on the planted shaft, at its place along it.
static func stand(pose: SidePose, trunk: SideRig.Trunk, body: SideBody) -> void:
	var v := pose.v
	var planted := v[SidePose.PLANT]
	if planted < 0.01 or v[SidePose.LOOSE] > 0.0:
		return
	var up := _get_length(v) - _get_held(v)
	var tip := Vector2(v[SidePose.KX], -v[SidePose.KY]) * body.leg_scale
	var shoulder := trunk.shoulders[SideRig.NEAR]
	var goal := tip - SideRig.dir(v[SidePose.SA], up * _get_size(v, body))
	# An arm that goes out to its own side looks shorter from there.
	var arm := body.upper_arm * cos(deg_to_rad(v[SidePose.O]))
	var fore := (body.forearm + SideRig.HAND) * cos(deg_to_rad(v[SidePose.Q]))
	if int(v[SidePose.HOLD]) == SideShaft.STAFF:
		# The fist is in line with the forearm, not with shoulder and goal.
		var palm := fore - body.forearm * cos(deg_to_rad(v[SidePose.Q]))
		goal -= (goal - shoulder).normalized() * palm
		fore -= palm
	var bones := SideRig.two_bone(shoulder, goal, arm, fore, 1.0)
	var upper := SideKeys.get_natural(bones.x, trunk.lean)
	v[SidePose.U] = lerpf(v[SidePose.U], upper, planted)
	v[SidePose.L] = lerpf(v[SidePose.L], upper + bones.y - bones.x, planted)
	v[SidePose.KF] = 1.0
	var hand := shoulder + SideRig.dir(v[SidePose.U], arm) + SideRig.dir(v[SidePose.L], (body.forearm + SideRig.HAND) * cos(deg_to_rad(v[SidePose.Q])))
	# It always goes through the hand, wherever the arm got to.
	v[SidePose.SA] += SideRig.wrap(SideRig.angle_of(tip - hand) - v[SidePose.SA]) * planted


## Writes knob, middle and tip into the frame.
static func place(frame: SideFrame) -> void:
	var v := frame.pose.v
	var size := frame.body.leg_scale
	var scale := _get_size(v, frame.body)
	var way := SideRig.dir(v[SidePose.SA], scale)
	var hand := frame.local[SideRig.HA]
	var length := _get_length(v)
	var tip := hand + way * (length - _get_held(v))
	var planted := v[SidePose.PLANT]
	if v[SidePose.LOOSE] > 0.0:
		planted = 1.0
	if planted > 0.0:
		tip = tip.lerp(Vector2(v[SidePose.KX], -v[SidePose.KY]) * size, planted)
		if v[SidePose.LOOSE] <= 0.0:
			# Out of the arm's reach it hangs by its knob, off the ground.
			var longest := (length - _LEAST_ABOVE) * scale
			tip = hand + (tip - hand).limit_length(longest)
			way = (tip - hand).normalized() * scale
	var depth := frame.body.depth[SideRig.HA]
	if frame.is_flat and frame.body.wide[SideRig.HA] != SideBody.NONE:
		depth = lerpf(depth, frame.body.wide[SideRig.HA], absf(frame.sine))
	SideShaft.set_ends(frame, tip - way * length, tip, depth)
	if v[SidePose.LOOSE] <= 0.0 and frame.is_flat and (v[SidePose.TWO] > 0.0 or int(v[SidePose.HOLD]) == SideShaft.STAFF):
		_bring_to_hand(frame, hand, frame.project(hand, depth).x, way)
	frame.at[SideRig.MID] = frame.at[SideRig.TIP].lerp(frame.at[SideRig.BUTT], 0.3)


# Turned to or from us both hands hold it at the near hand's side, so the
# far arm reaches across the body; half turned towards us they hold it out
# ahead, clear of the face. A staff goes with one hand as well. `straight`:
# where the hand would be seen without its arm's spread.
static func _bring_to_hand(frame: SideFrame, hand: Vector2, straight: float, way: Vector2) -> void:
	const ELBOW_SHARE: float = 0.4
	const CLEAR: float = 17.0
	const MOST: float = 24.0
	var v := frame.pose.v
	var aside := Vector2(frame.at[SideRig.HA].x - straight, 0.0)
	if int(v[SidePose.HOLD]) != SideShaft.STAFF:
		aside *= v[SidePose.TWO]
	if frame.sine > 0.0 and frame.cosine > 0.0:
		var ahead := clampf(frame.at[SideRig.NECK].x + CLEAR - frame.at[SideRig.BUTT].x, 0.0, MOST) * SideShaft.get_turned(v).x * v[SidePose.TWO]
		aside.x += ahead
		for joint: int in [SideRig.WR, SideRig.HA, SideRig.FI]:
			frame.at[joint].x += ahead
		frame.at[SideRig.EL].x += ahead * ELBOW_SHARE
	frame.at[SideRig.TIP] += aside
	frame.at[SideRig.BUTT] += aside
	var goal := frame.at[SideRig.HA] + frame.project(hand + way * v[SidePose.SPAN]) - frame.project(hand)
	var step := (goal - frame.at[SideRig.HA_B]) * v[SidePose.TWO]
	for joint: int in [SideRig.WR_B, SideRig.HA_B, SideRig.FI_B]:
		frame.at[joint] += step
	frame.at[SideRig.EL_B] += step * ELBOW_SHARE


## From the near hand back to the knob.
static func get_above(v: PackedFloat32Array, body: SideBody) -> float:
	return _get_held(v) * _get_size(v, body)


## From the near hand down to the tip.
static func get_below(v: PackedFloat32Array, body: SideBody) -> float:
	return (_get_length(v) - _get_held(v)) * _get_size(v, body)


# A staff is not leant on, so it is as long as its owner is tall.
static func _get_size(v: PackedFloat32Array, body: SideBody) -> float:
	return body.leg_scale * (1.0 if int(v[SidePose.HOLD]) == SideShaft.STAFF else body.cane)


# From the knob to the hand; one just taken up slides there.
static func _get_held(v: PackedFloat32Array) -> float:
	return minf(v[SidePose.GF], _get_length(v) - _LEAST_ABOVE)


static func _get_length(v: PackedFloat32Array) -> float:
	return _LENGTHS.get(int(v[SidePose.HOLD]), _LENGTH)
