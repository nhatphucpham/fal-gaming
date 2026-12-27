class_name SideFlight
extends RefCounted
## A thrown weapon between leaving the hand and being taken up again: it
## flies to where the clip holds it next, then sticks there. SideMotion
## makes one when HOLD ends; it writes the weapon's joints into the frame.

var _from: PackedVector2Array ## Butt and tip as it leaves the hand.
var _to: PackedVector2Array
var _frames: float
var _arc: float
var _passed: float = 0.0


## `held` and `caught`: the last frame before the throw and the next with
## the weapon in hand. `options`: a key's "throw", see SideSpearClips.
func _init(held: SideFrame, caught: SideFrame, options: Dictionary) -> void:
	_from = _get_ends(held)
	_to = _get_ends(caught)
	_frames = options["n"]
	_arc = options["arc"]


func step(frame: SideFrame, frames: float) -> void:
	_passed += frames
	var share := clampf(_passed / _frames, 0.0, 1.0)
	var middle := _get_middle(_from).lerp(_get_middle(_to), share) - Vector2(0.0, _arc * sin(PI * share))
	var start := _from[1] - _from[0]
	var end := _to[1] - _to[0]
	var half := Vector2.from_angle(lerp_angle(start.angle(), end.angle(), share)) * lerpf(start.length(), end.length(), share) / 2.0
	frame.is_weapon_free = true
	frame.at[SideRig.BUTT] = middle - half
	frame.at[SideRig.TIP] = middle + half
	frame.at[SideRig.MID] = frame.at[SideRig.TIP].lerp(frame.at[SideRig.BUTT], 0.3)


static func _get_ends(frame: SideFrame) -> PackedVector2Array:
	return PackedVector2Array([frame.at[SideRig.BUTT], frame.at[SideRig.TIP]])


static func _get_middle(ends: PackedVector2Array) -> Vector2:
	return (ends[0] + ends[1]) / 2.0
