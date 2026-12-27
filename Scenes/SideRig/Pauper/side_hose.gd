class_name SideHose
extends RefCounted
## A limb as one hose through its middle joint, the corner there rounded off
## so that a bent elbow or knee never looks broken. Places along it run from
## 0 at the start over 1 at the joint to 2 at the end; widths are
## func(t: float) -> float, half the thickness at such a place.
## [codeblock]
## var tube := SideHose.new(hip, knee, ankle, 0.25)
## brush.draw(tube.get_outline(0.0, 1.4, width), color)
## [/codeblock]

const _STEPS: int = 12
const _CAP_STEPS: int = 4

var _start: Vector2
var _joint: Vector2
var _end: Vector2
var _bend: float


## `bend`: how much of each bone the rounded corner takes, 0..1.
func _init(start: Vector2, joint: Vector2, end: Vector2, bend: float) -> void:
	_start = start
	_joint = joint
	_end = end
	_bend = bend


func get_point(t: float) -> Vector2:
	if t <= 1.0 - _bend:
		return _start.lerp(_joint, t)
	if t >= 1.0 + _bend:
		return _joint.lerp(_end, t - 1.0)
	var share := (t - 1.0 + _bend) / (2.0 * _bend)
	return _start.lerp(_joint, 1.0 - _bend).lerp(_joint, share).lerp(_joint.lerp(_joint.lerp(_end, _bend), share), share)


## The way it runs at `t`, one long.
func get_way(t: float) -> Vector2:
	const NEAR: float = 0.04
	var step := get_point(minf(2.0, t + NEAR)) - get_point(maxf(0.0, t - NEAR))
	return step.normalized() if step.length_squared() > 0.000001 else Vector2.DOWN


## The hose between two places, both ends round.
func get_outline(from: float, to: float, width: Callable) -> PackedVector2Array:
	var left := PackedVector2Array()
	var right := PackedVector2Array()
	for index: int in _STEPS + 1:
		var t := lerpf(from, to, float(index) / _STEPS)
		var side := get_way(t).orthogonal() * float(width.call(t))
		left.append(get_point(t) + side)
		right.append(get_point(t) - side)
	right.reverse()
	return left + _get_cap(to, width, 1.0) + right + _get_cap(from, width, -1.0)


## One unbroken band of shade along the side away from the light, which
## stands above on the right. `lit` is the share of the half width it leaves.
func get_shade(from: float, to: float, width: Callable, lit: float) -> PackedVector2Array:
	const OUTSIDE: float = 1.1
	var whole := (_end - _start).normalized().orthogonal()
	var side := 1.0 if whole.x * 0.8 - whole.y * 0.6 < 0.0 else -1.0
	var inner := PackedVector2Array()
	var outer := PackedVector2Array()
	for index: int in _STEPS + 1:
		var t := lerpf(from, to, float(index) / _STEPS)
		# Grows out of the edge and back into it.
		var full := minf(1.0, minf(index / 3.0, (_STEPS - index) / 2.5))
		var across := get_way(t).orthogonal() * side * float(width.call(t))
		inner.append(get_point(t) + across * lerpf(OUTSIDE, lit, full))
		outer.append(get_point(t) + across * 2.0)
	outer.reverse()
	return inner + outer


func _get_cap(t: float, width: Callable, way: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	var along := get_way(t) * way * float(width.call(t))
	var side := along.orthogonal()
	for index: int in range(1, _CAP_STEPS):
		var angle := PI * index / _CAP_STEPS
		out.append(get_point(t) + side * cos(angle) + along * sin(angle))
	return out
