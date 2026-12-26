class_name SideKeys
extends RefCounted
## Turns a clip's key list into poses and plays them. A key is
## [frames at 60 a second, easing, changed fields, options]; fields are
## SidePose.NAMES, kept from key to key, plus hand places:
## "hF"/"hB": where the near/far hand goes, a Vector2 from its shoulder or
## the name of a place (HAND_*), and "aF": near arm angles [upper, lower,
## shortening] for an elbow that points at us.
## Options: "aim" blade direction, "up"/"down" which way the near arm turns,
## "e" easing by field, "from" starting values, "cut" jump to the key.
## [codeblock]
## var keys := SideKeys.new(SideClips.get_keys(&"clip.guard"), pose)
## keys.get_pose(12.5, out_free)
## [/codeblock]

## Hand on the hilt in the scabbard, on the scabbard's mouth, and the draw's
## full pull along the scabbard.
const HAND_HILT: String = "hilt"
const HAND_SCABBARD: String = "scab"
const HAND_DRAWN: String = "draw"
## Instead of hilt and scabbard when there is nothing there to hold.
const FREE_PLACES: Dictionary[String, Vector2] = {HAND_HILT: Vector2(8.0, 24.0), HAND_SCABBARD: Vector2(2.6, 30.8), HAND_DRAWN: Vector2(8.0, 24.0)}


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


var total_frames: float = 0.0

var _keys: Array[KeyPose] = []
var _first: SidePose
var _is_bare: bool
var _hands: Array = [HAND_HILT, HAND_SCABBARD]


## `first`: the pose to start from; null starts at the first key itself.
## `keeps_facing`: turned to or from us it stays so, else it turns sideways.
func _init(clip: Array, first: SidePose = null, is_bare: bool = false, keeps_facing: bool = true) -> void:
	_first = first
	_is_bare = is_bare
	var raw := SidePose.new()
	raw.v[SidePose.BARE] = 1.0 if is_bare else 0.0
	if first != null and keeps_facing:
		raw.v[SidePose.AIM] = first.v[SidePose.AIM]
		raw.v[SidePose.TURNS] = first.v[SidePose.TURNS]
	var last := first
	for entry: Array in clip:
		last = _add_key(entry, raw, last)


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
	var eases: Dictionary = key.options.get("e", {})
	var starts: Dictionary = key.options.get("from", {})
	for field: String in eases:
		var id: int = SidePose.NAMES[field]
		pose.v[id] = lerpf(before.v[id], key.pose.v[id], ease_value(eases[field], t))
	for field: String in starts:
		var id: int = SidePose.NAMES[field]
		pose.v[id] = lerpf(starts[field], key.pose.v[id], ease_value(eases.get(field, key.ease_id), t))
	return pose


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
	if fields.has("aF"):
		_hands[0] = fields["aF"]
	for field: String in ["hF", "hB", "aF"]:
		fields.erase(field)


func _place_arms(key: KeyPose, raw: SidePose, last: SidePose) -> void:
	var pose := key.pose
	if _is_bare:
		pose.v[SidePose.DUO] = 0.0
	var trunk := SideRig.trunk(pose)
	for side: int in 2:
		_place_arm(key, raw, last, trunk, side)
	if key.options.has("aim"):
		raw.v[SidePose.GRIP] = SideRig.wrap(float(key.options["aim"]) - pose.v[SidePose.L])
		pose.v[SidePose.GRIP] = raw.v[SidePose.GRIP]
	var is_shooting := pose.v[SidePose.BOW] > 0.0
	key.free = Vector2.ONE if _is_bare else Vector2(1.0 if _hands[0] is Vector2 else 0.0, 1.0 if _hands[1] is Vector2 and not is_shooting else 0.0)
	pose.v[SidePose.OPEN] = 1.0 if key.free.x > 0.0 and pose.v[SidePose.SHEATHED] > 0.0 and not is_shooting else 0.0
	pose.v[SidePose.OPEN_B] = key.free.y * (1.0 - pose.v[SidePose.DUO])


func _place_arm(key: KeyPose, raw: SidePose, last: SidePose, trunk: SideRig.Trunk, side: int) -> void:
	var pose := key.pose
	var hand: Variant = _hands[side]
	if hand is String and _is_bare:
		hand = FREE_PLACES[hand]
	if side == SideRig.NEAR:
		pose.v[SidePose.KF] = hand[2] if hand is Array else 1.0
	if hand is Array:
		var turn := 0.0 if last == null else 360.0 * roundf((last.v[SidePose.U] - float(hand[0])) / 360.0)
		pose.v[SidePose.U] = hand[0] + turn
		pose.v[SidePose.L] = hand[1] + turn
		return
	var shoulder := trunk.shoulders[side]
	var bones := SideRig.two_bone(shoulder, SideRig.wrist_for(shoulder, _hand_point(hand, trunk, shoulder)), SideRig.UPPER_ARM, SideRig.FOREARM, 1.0)
	var upper := bones.x
	if last != null and not key.options.has("cut"):
		upper += 360.0 * _turns(last.v[SidePose.U + side] - upper, key.options if side == SideRig.NEAR else {})
	pose.v[SidePose.U + side] = upper
	pose.v[SidePose.L + side] = upper + bones.y - bones.x
	if side == SideRig.NEAR and hand is String and hand == HAND_DRAWN:
		# The blade in line with the scabbard.
		raw.v[SidePose.GRIP] = SideRig.wrap(trunk.scabbard_angle - pose.v[SidePose.L])
		pose.v[SidePose.GRIP] = raw.v[SidePose.GRIP]


func _hand_point(hand: Variant, trunk: SideRig.Trunk, shoulder: Vector2) -> Vector2:
	if hand is Vector2:
		return shoulder + hand
	match hand as String:
		HAND_HILT:
			return trunk.hilt
		HAND_DRAWN:
			return trunk.mouth + SideRig.dir(trunk.scabbard_angle + 180.0, 33.0)
	return trunk.mouth + SideRig.dir(trunk.scabbard_angle, 2.0)


# Whole turns to add so the arm goes the short way, or the way asked for.
static func _turns(difference: float, options: Dictionary) -> float:
	var turns := difference / 360.0
	if options.has("up"):
		return ceilf(turns)
	# A half turn goes round the front, the way an arm is raised.
	return floorf(turns) if options.has("down") else floorf(turns + 0.5001)
