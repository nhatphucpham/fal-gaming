class_name SideFlame
extends RefCounted
## What burns or shines at the end of a torch, wand or staff goes after the
## hand: it leans back from where it is carried. Its step writes the frame's
## `light`, which SideLight paints.

const _FOLLOW_SEC: float = 0.11
## Of a unit a second.
const _LEAN: float = -0.06
const _RISE: float = -0.05
const _LIMIT := Vector2(17.0, 9.0)

var _is_new: bool = true
var _place := Vector2.ZERO
var _speed := Vector2.ZERO
var _clock: float = 0.0


## The figure was put somewhere else: the flame does not lean from that.
func forget_travel() -> void:
	_is_new = true


## `power`: how much light the magic around it has gathered, 0..1.
func step(frame: SideFrame, travel: float, power: float, delta: float) -> void:
	_clock += delta
	var place := frame.at[SideShaft.get_head(frame.pose.v)] + Vector2(travel, 0.0)
	var speed := Vector2.ZERO if _is_new or delta <= 0.0 else (place - _place) / delta
	_is_new = false
	_place = place
	_speed += (speed - _speed) * minf(1.0, delta / _FOLLOW_SEC)
	frame.light.drift = Vector2(_speed.x * _LEAN, _speed.y * _RISE).clamp(-_LIMIT, _LIMIT)
	frame.light.age = _clock * SideMotion.CLIP_FPS
	frame.light.power = maxf(power, 0.4 * frame.pose.v[SidePose.WARD])
