class_name SideClimb
extends RefCounted
## Takes a figure up something of any height: a statue, a wall, down into a
## cellar and out again. The clip says how the body bends; the way beside it
## (SideClimbClips.WAYS) says where the body is by then, and which hands and
## feet keep to the thing, so that they hold on to its very edge whoever
## climbs and however high that is.
## [codeblock]
## motion.climb = SideClimb.new(middle, half, height)
## motion.play(&"clip.climb_over")
## [/codeblock]
## Places are in the climber's own rig units, x ahead from where it began.

## Of the arms' length, when it hangs from them.
const _HANGING: float = 0.94
## The fingers bend this much for each degree of the wrist, see SideFrame.
const _FINGERS_BEND: float = 1.7
const _FINGERS_AHEAD: float = 70.0
const _WRIST_MOST: float = 62.0
const _LET_GO_SEC: float = 0.3
const _LIMBS: Array[String] = ["hF", "hB", "fF", "fB"]


## Where a key of a way has the body and its limbs.
class Hold:
	extends RefCounted
	var body: Vector2 ## Between the feet, y up from the ground.
	## By limb: near and far hand, near and far foot.
	var weights := PackedFloat32Array([0.0, 0.0, 0.0, 0.0])
	var places := PackedVector2Array([Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO])


## The middle of its top, half as wide as that is, and how high.
var middle: float
var half: float
var height: float
## The figure is moved by the pose itself, not by whoever shows it.
var moves_pose: bool = false
## Where the body is by now; y up from the ground.
var place := Vector2.ZERO

var _clip_id: StringName = &""
var _keys: Array[Hold] = []
var _ends := PackedFloat32Array()
var _eases: Array[String] = []
var _shown := Hold.new()
var _is_leaving: bool = false
var _left_from: float = 0.0
var _left_sec: float = 0.0


func _init(new_middle: float, new_half: float, new_height: float) -> void:
	middle = new_middle
	half = new_half
	height = new_height


## What a grown body's unit ahead is for `body`: it goes by the arms, that
## have to reach.
static func get_unit(body: SideBody) -> float:
	const GROWN: float = 31.0
	return body.get_reach() / GROWN


## Comes down by itself, whatever it does meanwhile.
func let_go() -> void:
	if not _is_leaving:
		_is_leaving = true
		_left_from = place.y


func is_over() -> bool:
	return _is_leaving and _left_sec >= _LET_GO_SEC


## Moves `shown` to where the way of `clip_id` has it at `frame`; a clip
## without a way leaves it where it is.
func lay(shown: SidePose, body: SideBody, clip_id: StringName, frame: float, delta: float) -> void:
	if _is_leaving:
		_left_sec += delta
		var part := minf(_left_sec / _LET_GO_SEC, 1.0)
		place.y = _left_from * (1.0 - part * part)
		shown.v[SidePose.Y] += place.y
		return
	if SideClimbClips.WAYS.has(clip_id):
		if clip_id != _clip_id:
			_start(clip_id, body)
		_find(frame)
	place = _shown.body
	shown.v[SidePose.Y] += place.y
	if moves_pose:
		shown.v[SidePose.X] += place.x
	_hold_feet(shown, body)
	_hold_hands(shown, body)


## How firmly it holds on with one limb: near and far hand, near and far foot.
func get_hold(limb: int) -> float:
	return _shown.weights[limb]


# How high the feet are when the body hangs from its arms.
func _get_hang(body: SideBody) -> float:
	var shoulder := body.chest_height + SideRig.HAND
	return maxf(0.0, height - shoulder - body.get_reach() * _HANGING)


func _start(clip_id: StringName, body: SideBody) -> void:
	_clip_id = clip_id
	var first := Hold.new()
	first.body = place
	first.weights = _shown.weights.duplicate()
	first.places = _shown.places.duplicate()
	_keys = [first]
	_ends = [0.0]
	_eases = [""]
	var size := body.leg_scale
	var ahead := get_unit(body)
	var fields := {}
	for entry: Array in SideClimbClips.WAYS[clip_id]:
		fields.merge(entry[2], true)
		var key := Hold.new()
		var x: Vector2 = fields["x"]
		var up := 0.0
		if fields.has("low") and fields["low"] is float:
			up = height - float(fields["low"]) * size
			up = up if fields.get("sinks", false) else maxf(up, 0.0)
		elif fields.get("low", "") == "hang":
			up = _get_hang(body)
		key.body = Vector2(middle + x.x * half + x.y * ahead, up)
		if fields.has("home"):
			key.body.x = 0.0
		for limb: int in _LIMBS.size():
			var hold: Variant = fields.get(_LIMBS[limb])
			if hold is Vector3:
				key.weights[limb] = 1.0
				key.places[limb] = Vector2(middle + hold.x * half + hold.y * ahead, maxf(height - hold.z * size, 0.0))
			else:
				key.places[limb] = _keys[-1].places[limb]
		_keys.append(key)
		_ends.append(_ends[-1] + float(entry[0]))
		_eases.append(entry[1])


func _find(frame: float) -> void:
	var index := 1
	while index < _keys.size() - 1 and _ends[index] < frame:
		index += 1
	var from := _keys[index - 1]
	var to := _keys[index]
	var t := clampf((frame - _ends[index - 1]) / (_ends[index] - _ends[index - 1]), 0.0, 1.0)
	var share := SideKeys.ease_value(_eases[index], t)
	_shown = Hold.new()
	_shown.body = from.body.lerp(to.body, share)
	for limb: int in _LIMBS.size():
		_shown.weights[limb] = lerpf(from.weights[limb], to.weights[limb], smoothstep(0.0, 1.0, t))
		# What takes hold only now goes straight there.
		_shown.places[limb] = to.places[limb] if from.weights[limb] <= 0.0 else from.places[limb].lerp(to.places[limb], share)


# From between the feet, y down.
func _get_local(limb: int) -> Vector2:
	var there := _shown.places[limb] - _shown.body
	return Vector2(there.x, -there.y)


func _hold_feet(shown: SidePose, body: SideBody) -> void:
	var v := shown.v
	for side: int in 2:
		var weight := _shown.weights[2 + side]
		if weight > 0.0:
			var there := _get_local(2 + side) / body.leg_scale
			v[SidePose.FOOT_X + side] = lerpf(v[SidePose.FOOT_X + side], there.x, weight)
			v[SidePose.FOOT_Y + side] = lerpf(v[SidePose.FOOT_Y + side], -there.y, weight)


# A hand that has something in it stays free.
func _hold_hands(shown: SidePose, body: SideBody) -> void:
	var v := shown.v
	var trunk := SideRig.trunk(shown, body)
	for side: int in 2:
		var weight := _shown.weights[side]
		var is_busy := v[SidePose.HOLD] > 0.0 if side == SideRig.NEAR else v[SidePose.SHIELD] > 0.0 and v[SidePose.SLUNG] < 1.0
		if weight <= 0.0 or is_busy:
			continue
		var grip := _get_local(side)
		var shoulder := trunk.shoulders[side]
		var bones := SideRig.two_bone(shoulder, SideRig.wrist_for(shoulder, grip), body.upper_arm, body.forearm, 1.0)
		# The palm lies on the top, the fingers go on ahead.
		var wrist := clampf((_FINGERS_AHEAD - SideRig.wrap(bones.y)) / _FINGERS_BEND, -_WRIST_MOST, _WRIST_MOST)
		var palm := grip - SideRig.dir(bones.y + wrist, SideRig.HAND * body.hand_scale)
		bones = SideRig.two_bone(shoulder, palm, body.upper_arm, body.forearm, 1.0)
		var upper := SideKeys.get_natural(bones.x, trunk.lean)
		var lower := upper + bones.y - bones.x
		v[SidePose.U + side] = lerpf(v[SidePose.U + side], v[SidePose.U + side] + SideRig.wrap(upper - v[SidePose.U + side]), weight)
		v[SidePose.L + side] = lerpf(v[SidePose.L + side], v[SidePose.L + side] + SideRig.wrap(lower - v[SidePose.L + side]), weight)
		v[SidePose.W + side] = lerpf(v[SidePose.W + side], wrist, weight)
		for field: int in [SidePose.OPEN, SidePose.O, SidePose.Q]:
			v[field + side] *= 1.0 - weight
		if side == SideRig.NEAR:
			v[SidePose.KF] = lerpf(v[SidePose.KF], 1.0, weight)
