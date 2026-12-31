class_name SideKeys
extends RefCounted
## Turns a clip's key list into poses and plays them. A key is
## [frames at 60 a second, easing, changed fields, options]; fields are
## SidePose.NAMES, kept from key to key, plus hand places:
## "held": how closely arms keep to their keys, 0..1; "hF"/"hB": where the
## near/far hand goes, a Vector2 from its shoulder, a Vector3 (the third number
## away to its own side), a place on the body or
## the ground ({"hip": Vector2}, see _get_anchored) or the name of a place
## (HAND_*), and "aF"/"aB": arm angles [upper, lower, shortening of the near
## one] for an elbow that points at us.
## Options: "jet" the hand that strikes ("F" or "B"), "line" its way is
## straight, "aim" blade direction, "up"/"down" which way the near arm turns,
## "blade" the same on a scale that does not wrap ("sweep": which way and
## about how far it turns, if more than half a turn), "lead" the body goes
## first and the sword arm whips after, "e" easing by field, "from" starting values, "cut" jump to the key.
## [codeblock]
## var keys := SideKeys.new(SideClips.get_keys(&"clip.guard"), body, weapon, pose)
## keys.get_pose(12.5, out_free)
## [/codeblock]

## A hand in the small of the back: how short the upper arm looks, and the
## wrist folded onto the body.
const _ELBOW_OUT: float = 0.62
const _WRIST_BACK: float = 50.0
## Of the arm's length, from shoulder to a hand at the lips.
const _FOLDED: float = 0.7
const _GIVES: float = 0.35 ## How far it goes on towards a place beyond that.
## Hand on the hilt in the scabbard, on the scabbard's mouth, and the draw's
## full pull along the scabbard.
const HAND_HILT: String = "hilt"
const HAND_SCABBARD: String = "scab"
const HAND_DRAWN: String = "draw"
## Instead of hilt and scabbard when there is nothing there to hold.
const FREE_PLACES: Dictionary[String, Vector2] = {HAND_HILT: Vector2(8.0, 24.0), HAND_SCABBARD: Vector2(2.6, 30.8), HAND_DRAWN: Vector2(8.0, 24.0)}

## Easing by field for "lead": hips, shoulders and far hand, then the sword.
const LEAD: Dictionary[String, String] = {
	"sp": "lead", "bd": "lead", "hd": "lead", "hx": "lead", "hy": "lead", "tw": "lead", "fx": "lead", "gx": "lead", "fa": "lead", "uB": "lead", "lB": "lead",
	"uF": "lash", "lF": "lash", "grip": "lash",
}

## Effects that start with their key instead of at its end.
const EARLY_FX: Array[String] = ["swing", "gravity"]

## A hand place above this and not further ahead is over the head.
const _OVERHEAD := Vector2(15.0, -24.0)


class KeyPose:
	extends RefCounted
	var start: float
	var frames: float
	var ease_id: String
	var pose: SidePose
	var options: Dictionary
	## How freely each arm trails behind its key pose: 0 while it holds
	## hilt, scabbard or bowstring.
	var free := Vector2.ZERO


## An effect one of the keys asks for: see SideFx.
class Cue:
	extends RefCounted
	var frame: float
	var kind: StringName
	## The body's own way ahead by then, before reach.
	var body_x: float
	var offset: Vector2
	var towards: float = 0.0
	var size: float = 1.0
	## Where the thrown weapon comes down, not beside the body.
	var is_thrown: bool = false
	## The arm of a blow.
	var side: int = SideRig.NEAR


var total_frames: float = 0.0
## Its spin only turns the figure to us, as a child does to wave.
var is_turn_to_us: bool = false
## It folds up near the ground: bows down to it on its knees, or crouches.
var folds_up: bool = false

var _keys: Array[KeyPose] = []
var _cues: Array[Cue] = []
var _first: SidePose
var _weapon: SideWeapon
## Arms keep within what a shoulder can do: raised past the front, never
## round the back. The sword's cuts whirl on purpose.
var _is_natural: bool
var _body: SideBody
var _hands: Array = [HAND_HILT, HAND_SCABBARD]
## How far each hand opens where the clip says so itself; -1 while it does not.
var _open := Vector2(-1.0, -1.0)
var _held: float = 0.0
## The blade's direction is kept from key to key instead of the short way.
var _keeps_blade: bool = false


## `first`: the pose to start from; null starts at the first key itself.
## `keeps_facing`: turned to or from us it stays so, else it turns sideways.
## `is_natural`: see `_is_natural`.
func _init(clip: Array, body: SideBody, weapon: SideWeapon, first: SidePose = null, keeps_facing: bool = true, is_natural: bool = false) -> void:
	_first = _with_natural_arms(first) if is_natural and first != null else first
	_body = body
	_weapon = weapon
	_is_natural = is_natural
	var raw := SidePose.new()
	weapon.mark(raw)
	if first != null and keeps_facing:
		raw.v[SidePose.AIM] = first.v[SidePose.AIM]
		raw.v[SidePose.TURNS] = first.v[SidePose.TURNS]
	var last := _first
	var most_yaw: float = 0.0
	for entry: Array in clip:
		last = _add_key(entry, raw, last)
		most_yaw = maxf(most_yaw, absf(raw.v[SidePose.YAW]))
		folds_up = folds_up or _is_folded(raw.v)
		_add_cues(_keys[-1])
	is_turn_to_us = is_equal_approx(most_yaw, 90.0)


static func _is_folded(v: PackedFloat32Array) -> bool:
	const CROUCHING: float = 8.0
	const KNEELING: float = 20.0
	const BENT_DEG: float = 36.0
	return v[SidePose.HY] <= CROUCHING or (v[SidePose.HY] < KNEELING and v[SidePose.SP] > BENT_DEG)


## The frame on which the key at `index` begins.
func get_start(index: int) -> float:
	return _keys[index].start


## How far at `frame` the end of a loop has gone over into the round before,
## 0..1, so the next one begins without a jump. The way into the first key is
## no part of a round.
func get_seam_share(frame: float, loop_frames: float) -> float:
	const SEAM: float = 14.0
	if loop_frames <= 0.0 or _keys.is_empty():
		return 0.0
	var seam := minf(SEAM, total_frames - loop_frames - _keys[0].frames)
	return smoothstep(total_frames - seam, total_frames, frame) if seam > 0.0 else 0.0


## The pose at `frame`, and in `free` how freely the arms trail.
func get_pose(frame: float, free: PackedFloat32Array) -> SidePose:
	var index := _keys.size() - 1
	while index > 0 and _keys[index].start > frame:
		index -= 1
	var key := _keys[index]
	var before := _first if index == 0 else _keys[index - 1].pose
	var free_before := key.free if index == 0 else _keys[index - 1].free
	var t := clampf((frame - key.start) / key.frames, 0.0, 1.0)
	var free_now := free_before.lerp(key.free, t)
	free[0] = free_now.x
	free[1] = free_now.y
	if before == null or key.options.has("cut"):
		return key.pose.copy()
	var pose := before.blended(key.pose, ease_value(key.ease_id, t))
	var eases := _get_eases(key.options)
	var starts: Dictionary = key.options.get("from", {})
	for field: String in eases:
		var id: int = SidePose.NAMES[field]
		pose.v[id] = lerpf(before.v[id], key.pose.v[id], ease_value(eases[field], t))
	for field: String in starts:
		var id: int = SidePose.NAMES[field]
		pose.v[id] = lerpf(starts[field], key.pose.v[id], ease_value(eases.get(field, key.ease_id), t))
	if key.options.has("jet"):
		var side := SideRig.NEAR if key.options["jet"] == "F" else SideRig.FAR
		pose.v[SidePose.JET] = side + 1
		if key.options.has("line"):
			_strike_straight(pose, before, key, side, ease_value(key.ease_id, t))
	return pose


static func _get_eases(options: Dictionary) -> Dictionary:
	var own: Dictionary = options.get("e", {})
	return LEAD.merged(own, true) if options.has("lead") else own


## What starts after `from` and not later than `to`.
func get_cues(from: float, to: float) -> Array[Cue]:
	return _cues.filter(func(cue: Cue) -> bool: return cue.frame > from and cue.frame <= to)


# Effects come with a key's end, but those that go with the way there. In
# a clip that gathers strength, blows break stone too.
func _add_cues(key: KeyPose) -> void:
	var is_early := key.options.has("late")
	for entry: Array in key.options.get("fx", []):
		var at_start: bool = is_early or EARLY_FX.has(entry[0])
		_add_cue(key, entry, 1.0 if at_start else key.frames - 1.0)
	var throw: Dictionary = key.options.get("throw", {})
	for entry: Array in throw.get("fx", []):
		_add_cue(key, entry, throw["n"])
		_cues[-1].is_thrown = true
	if not _cues.any(func(cue: Cue) -> bool: return cue.kind == SideFxPlayer.GATHER):
		return
	if throw.has("pow"):
		_add_cue(key, [SideFxPlayer.BLOW, 0.0, 0.0, 0.0, throw["pow"]], throw["n"])
	if key.options.has("pow"):
		_add_cue(key, [SideFxPlayer.BLOW, 0.0, 0.0, 0.0, key.options["pow"]], key.options.get("on", key.frames))
		_cues[-1].side = SideRig.FAR if key.options.get("jet", "F") == "B" else SideRig.NEAR


func _add_cue(key: KeyPose, entry: Array, after: float) -> void:
	var cue := Cue.new()
	cue.frame = key.start + maxf(after, 0.5)
	cue.kind = entry[0]
	cue.body_x = key.pose.v[SidePose.X]
	cue.offset = Vector2(entry[1], entry[2])
	cue.towards = entry[3] if entry.size() > 3 else 0.0
	cue.size = entry[4] if entry.size() > 4 else 1.0
	_cues.append(cue)


## What is in the air at `frame`: the "throw" of the key that let go, with
## "caught", the frame on which it is held again. Empty: nothing.
func get_throw(frame: float) -> Dictionary:
	var throw := {}
	for key: KeyPose in _keys:
		var is_caught := not throw.is_empty() and key.pose.v[SidePose.HOLD] > 0.0
		if is_caught and frame < key.start:
			throw["caught"] = key.start
			return throw
		if is_caught or key.start > frame:
			throw = {} if is_caught or throw.is_empty() else throw
		elif key.options.has("throw"):
			throw = (key.options["throw"] as Dictionary).duplicate()
	return {}


# The fist goes straight to its goal and the elbow gives way.
func _strike_straight(pose: SidePose, before: SidePose, key: KeyPose, side: int, share: float) -> void:
	var fist := _get_wrist(before, side).lerp(_get_wrist(key.pose, side), share)
	var bones := SideRig.two_bone(Vector2.ZERO, fist, _body.upper_arm, _body.forearm, 1.0)
	var turns := 360.0 * roundf((key.pose.v[SidePose.U + side] - bones.x) / 360.0)
	pose.v[SidePose.U + side] = bones.x + turns
	pose.v[SidePose.L + side] = bones.y + turns


func _get_wrist(pose: SidePose, side: int) -> Vector2:
	return SideRig.dir(pose.v[SidePose.U + side], _body.upper_arm) + SideRig.dir(pose.v[SidePose.L + side], _body.forearm)


static func ease_value(ease_id: String, t: float) -> float:
	match ease_id:
		"o":
			return 1.0 - pow(1.0 - t, 3.0)
		"i":
			return t * t * t
		"q":
			return 1.0 - (1.0 - t) * (1.0 - t)
		"j":
			return t * t
		"lead":
			return 1.0 - pow(1.0 - minf(1.0, t * 1.4), 2.0)
		"lash":
			return pow(t, 1.5)
		"s":
			return smoothstep(0.0, 1.0, t)
		"io":
			return 4.0 * t * t * t if t < 0.5 else 1.0 - pow(2.0 - 2.0 * t, 3.0) / 2.0
	return t


func _add_key(entry: Array, raw: SidePose, last: SidePose) -> SidePose:
	var key := KeyPose.new()
	key.start = total_frames
	key.frames = entry[0]
	key.ease_id = entry[1]
	key.options = entry[3] if entry.size() > 3 else {}
	var fields: Dictionary = (entry[2] as Dictionary).duplicate()
	_take_hands(fields)
	raw.apply(fields)
	key.pose = raw.copy()
	_place_arms(key, raw, last)
	_keys.append(key)
	total_frames += key.frames
	return key.pose


func _take_hands(fields: Dictionary) -> void:
	_hands[0] = fields.get("hF", _hands[0])
	_hands[1] = fields.get("hB", _hands[1])
	_hands[0] = fields.get("aF", _hands[0])
	_hands[1] = fields.get("aB", _hands[1])
	if fields.has("open"):
		_open = Vector2.ONE * float(fields["open"])
	_open.y = fields.get("openB", _open.y)
	_held = fields.get("held", _held)
	for field: String in ["hF", "hB", "aF", "aB", "open", "openB", "held"]:
		fields.erase(field)


func _place_arms(key: KeyPose, raw: SidePose, last: SidePose) -> void:
	var pose := key.pose
	if not _weapon.is_worn:
		pose.v[SidePose.DUO] = 0.0
	var trunk := SideRig.trunk(pose, _body)
	for side: int in 2:
		_place_arm(key, raw, last, trunk, side)
	if key.options.has("aim"):
		raw.v[SidePose.GRIP] = SideRig.wrap(float(key.options["aim"]) - pose.v[SidePose.L])
		pose.v[SidePose.GRIP] = raw.v[SidePose.GRIP]
	if key.options.has("blade"):
		_keeps_blade = true
		_turn_blade(key.options["blade"], key.options.get("sweep", 0.0), pose, raw, last)
	var is_shooting := pose.v[SidePose.BOW] > 0.0
	key.free = Vector2.ONE
	if _weapon.is_worn:
		key.free = Vector2(0.0 if _hands[0] is String or _hands[0] is Array else 1.0, 0.0 if _hands[1] is String or _hands[1] is Array or is_shooting else 1.0)
	var has_free := key.free
	key.free *= 1.0 - _held
	pose.v[SidePose.OPEN] = 1.0 if has_free.x > 0.0 and pose.v[SidePose.SHEATHED] > 0.0 and not is_shooting else 0.0
	pose.v[SidePose.OPEN_B] = has_free.y * (1.0 - pose.v[SidePose.DUO])
	for side: int in 2:
		if _open[side] >= 0.0:
			pose.v[SidePose.OPEN + side] = _open[side]
	if pose.v[SidePose.PROP] > 0.0:
		pose.v[SidePose.OPEN] = 0.0


func _place_arm(key: KeyPose, raw: SidePose, last: SidePose, trunk: SideRig.Trunk, side: int) -> void:
	var pose := key.pose
	var hand: Variant = _hands[side]
	if hand is String and not _weapon.is_worn:
		hand = FREE_PLACES[hand]
	if side == SideRig.NEAR:
		pose.v[SidePose.KF] = hand[2] if hand is Array else 1.0
		pose.v[SidePose.ACROSS] = 1.0 if hand is String else 0.0
	if hand is Array:
		var turn := 0.0 if last == null else 360.0 * roundf((last.v[SidePose.U + side] - float(hand[0])) / 360.0)
		pose.v[SidePose.U + side] = hand[0] + turn
		pose.v[SidePose.L + side] = hand[1] + turn
		return
	if hand is Vector3:
		reach_out(pose, _body, trunk, side, hand)
		return
	var shoulder := trunk.shoulders[side]
	var upper_arm := _body.upper_arm
	if side == SideRig.NEAR and hand is Dictionary and hand.has("hip") and hand["hip"].x < 0.0:
		# In the small of the back: the elbow comes out towards us.
		pose.v[SidePose.KF] = _ELBOW_OUT
		pose.v[SidePose.W] = _WRIST_BACK
		upper_arm *= _ELBOW_OUT
	var forearm := _body.forearm
	var wrist := SideRig.wrist_for(shoulder, _hand_point(hand, trunk, side, pose))
	if hand is Dictionary and hand.has("lips"):
		# Folded, however short it is, and as long as it looks with the elbow
		# out to the side.
		var way := wrist - shoulder
		var folded := (upper_arm + forearm) * _FOLDED
		wrist = shoulder + way.limit_length(folded + maxf(way.length() - folded, 0.0) * _GIVES)
		upper_arm *= cos(deg_to_rad(pose.v[SidePose.O + side]))
		forearm *= cos(deg_to_rad(pose.v[SidePose.Q + side]))
	var bones := SideRig.two_bone(shoulder, wrist, upper_arm, forearm, 1.0)
	var upper := bones.x
	if _is_natural:
		upper = get_natural(upper, trunk.lean)
	elif last != null and not key.options.has("cut"):
		upper += 360.0 * _turns(last.v[SidePose.U + side] - upper, key.options if side == SideRig.NEAR else {})
	pose.v[SidePose.U + side] = upper
	pose.v[SidePose.L + side] = upper + bones.y - bones.x
	if side == SideRig.NEAR and hand is String and hand == HAND_DRAWN:
		# The blade in line with the scabbard.
		if _keeps_blade:
			_turn_blade(trunk.scabbard_angle, 0.0, pose, raw, last)
			return
		raw.v[SidePose.GRIP] = SideRig.wrap(trunk.scabbard_angle - pose.v[SidePose.L])
		pose.v[SidePose.GRIP] = raw.v[SidePose.GRIP]


## Bends the arm of `side` so its hand is at `place` from the shoulder, at the
## clips' size; `z` away to its own side.
static func reach_out(pose: SidePose, body: SideBody, trunk: SideRig.Trunk, side: int, place: Vector3) -> void:
	const FURTHEST: float = 0.9
	var hand := SideRig.HAND * body.hand_scale
	var out := absf(body.depth[SideRig.SH + side]) + place.z * body.arm_scale - absf(body.depth[SideRig.HA + side])
	var angle := asin(clampf(out / body.get_reach(), -FURTHEST, FURTHEST))
	var way := Vector2(place.x, place.y) * body.arm_scale
	var wrist := way.normalized() * (way.length() / cos(angle) - hand)
	var bones := SideRig.two_bone(Vector2.ZERO, wrist, body.upper_arm, body.forearm, 1.0)
	var upper := get_natural(bones.x, trunk.lean)
	pose.v[SidePose.U + side] = upper
	pose.v[SidePose.L + side] = upper + bones.y - bones.x
	pose.v[SidePose.O + side] = rad_to_deg(angle)
	pose.v[SidePose.Q + side] = rad_to_deg(angle)


# The blade points at `angle`, reached from the last key by about `sweep`.
func _turn_blade(angle: float, sweep: float, pose: SidePose, raw: SidePose, last: SidePose) -> void:
	if last != null:
		var goal := last.v[SidePose.L] + last.v[SidePose.GRIP] + sweep
		angle += 360.0 * roundf((goal - angle) / 360.0)
	raw.v[SidePose.GRIP] = angle - pose.v[SidePose.L]
	pose.v[SidePose.GRIP] = raw.v[SidePose.GRIP]


func _hand_point(hand: Variant, trunk: SideRig.Trunk, side: int, pose: SidePose) -> Vector2:
	if hand is Vector2:
		var is_overhead: bool = hand.y < _OVERHEAD.y and hand.x > 0.0 and hand.x < _OVERHEAD.x and _body.overhead != Vector2.ZERO
		return trunk.shoulders[side] + (_body.overhead if is_overhead else hand) * _body.arm_scale
	if hand is Dictionary:
		return _get_anchored(hand, trunk, side, pose)
	match hand as String:
		HAND_HILT:
			return trunk.hilt
		HAND_DRAWN:
			return trunk.mouth + SideRig.dir(trunk.scabbard_angle + 180.0, 33.0)
	return trunk.mouth + SideRig.dir(trunk.scabbard_angle, 2.0)


# "at": from between the feet, on the ground or furniture. "head": from the top of the neck, turned
# with the head. "lips": from between them, turned alike, as far as the arm is
# long. "hip": from the pelvis, further out on a thick body. "knee":
# from the knee of the same side.
func _get_anchored(place: Dictionary, trunk: SideRig.Trunk, side: int, pose: SidePose) -> Vector2:
	var name: String = place.keys()[0]
	var at: Vector2 = place[name]
	match name:
		"at":
			return at * _body.leg_scale
		"head":
			return trunk.neck + at.rotated(deg_to_rad(trunk.head_lean))
		"lips":
			return trunk.neck + (_body.lips + at * _body.arm_scale).rotated(deg_to_rad(trunk.head_lean))
		"hip":
			return trunk.pelvis + Vector2(at.x * _body.girth, at.y).rotated(deg_to_rad(pose.v[SidePose.SP]))
		"knee":
			var knee := SideRig.leg(pose, _body, trunk.pelvis, side)[1]
			if _body.build != Vector3.ONE:
				# Seated, a leading part rests the hands on the thighs with loose elbows.
				knee = knee.lerp(trunk.pelvis, 0.42 * smoothstep(42.0, 30.0, pose.v[SidePose.HY]))
			return knee + at
	assert(false, "SideRig: no place for a hand is called %s" % name)
	return trunk.shoulders[side]


# A shoulder turns from 135 degrees behind the body, down, ahead and up.
static func get_natural(upper: float, lean: float) -> float:
	return fposmod(upper + lean + 135.0, 360.0) - 135.0 - lean


static func _with_natural_arms(pose: SidePose) -> SidePose:
	var out := pose.copy()
	for side: int in 2:
		var upper := get_natural(out.v[SidePose.U + side], out.v[SidePose.SP] + out.v[SidePose.BD])
		out.v[SidePose.L + side] += upper - out.v[SidePose.U + side]
		out.v[SidePose.U + side] = upper
	return out


# Whole turns to add so the arm goes the short way, or the way asked for.
static func _turns(difference: float, options: Dictionary) -> float:
	var turns := difference / 360.0
	if options.has("up"):
		return ceilf(turns)
	# A half turn goes round the front, the way an arm is raised.
	return floorf(turns) if options.has("down") else floorf(turns + 0.5001)
