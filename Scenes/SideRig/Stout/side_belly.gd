class_name SideBelly
extends RefCounted
## The heavy belly of a stout body hangs on springs: it goes on when the
## body stops, bounces after each step and breathes. The coat's hem lies
## over the thigh that reaches farthest and follows it late. Its step
## writes the frame's `belly` and `hem`, which SideStoutShape reads.

const _SPRING: float = 330.0
const _DAMP: float = 11.0
const _WEIGHT: float = 0.75
const _HARDEST: float = 2600.0
## How far it goes: ahead, down and sideways.
const _LIMIT := Vector3(2.6, 3.4, 2.6)
const _BREATH: float = 0.55
const _BREATH_RATE: float = 1.9

var _is_new: bool = true
var _place := Vector3.ZERO
var _velocity := Vector3.ZERO
var _sag := Vector3.ZERO
var _speed := Vector3.ZERO
var _hem := Vector3.ZERO ## Degrees ahead and behind, units sideways.
var _clock: float = 0.0


## The figure was put somewhere else: nothing swings from that.
func forget_travel() -> void:
	_is_new = true


func step(frame: SideFrame, travel: float, delta: float) -> void:
	_clock += delta
	var v := frame.pose.v
	var waist := frame.local[SideRig.WAIST]
	var place := Vector3(waist.x + v[SidePose.X] + travel, waist.y - v[SidePose.Y], v[SidePose.HZ] + v[SidePose.YAW] * 0.22)
	if _is_new:
		_is_new = false
		_place = place
		_velocity = Vector3.ZERO
	var velocity := (place - _place) / delta if delta > 0.0 else Vector3.ZERO
	var push := ((velocity - _velocity) / maxf(delta, 0.001)).clampf(-_HARDEST, _HARDEST)
	_speed += (-push * _WEIGHT - _sag * _SPRING - _speed * _DAMP) * delta
	_sag += _speed * delta
	for axis: int in 3:
		if absf(_sag[axis]) > _LIMIT[axis]:
			_sag[axis] = signf(_sag[axis]) * _LIMIT[axis]
			_speed[axis] *= 0.6
	_place = place
	_velocity = velocity
	_follow_legs(frame, delta)
	frame.belly = _sag + Vector3(_BREATH * sin(_clock * _BREATH_RATE), 0.0, 0.0)
	frame.hem = _hem


func _follow_legs(frame: SideFrame, delta: float) -> void:
	var near := SideRig.angle_of(frame.local[SideRig.KN] - frame.local[SideRig.HIP])
	var far := SideRig.angle_of(frame.local[SideRig.KN_B] - frame.local[SideRig.HIP_B])
	var wave := sin(_clock * _BREATH_RATE + 1.0) * 0.8
	_hem.x += (clampf(maxf(near, far) * 0.92 - 9.0, 0.0, 84.0) + wave - _hem.x) * minf(1.0, delta / 0.075)
	_hem.y += (clampf(-minf(near, far) * 0.9 - 6.0, 0.0, 50.0) - wave - _hem.y) * minf(1.0, delta / 0.09)
	var stride := frame.local[SideRig.KN].x - frame.local[SideRig.KN_B].x
	_hem.z += (stride * -0.06 - frame.pose.v[SidePose.HZ] * 0.4 - _hem.z) * minf(1.0, delta / 0.1)
