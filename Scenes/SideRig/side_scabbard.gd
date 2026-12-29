class_name SideScabbard
extends RefCounted
## The scabbard seen from the front or back hangs at the hip like a
## pendulum: the bobbing body makes its end bounce, hips and turns make it
## swing out late. Hilt, mouth and end stay on one line, and a hand that
## holds it almost stops it. Its step writes the frame's hilt and end.

var _is_new: bool = true
var _place := Vector3.ZERO ## Mouth height, hip shift, turn (radians).
var _velocity := Vector3.ZERO
var _swing := Vector2.ZERO ## Degrees along the walk, units sideways.
var _speed := Vector2.ZERO


func step(frame: SideFrame, delta: float) -> void:
	if not frame.is_flat:
		_is_new = true
		return
	var mouth := frame.local[SideRig.MOUTH]
	var place := Vector3(mouth.y - frame.pose.v[SidePose.Y], frame.pose.v[SidePose.HZ], deg_to_rad(frame.turn_deg))
	if _is_new:
		_is_new = false
		_place = place
		_velocity = Vector3.ZERO
		_swing = Vector2.ZERO
		_speed = Vector2.ZERO
	var velocity := (place - _place) / delta
	var spring := 110.0 + 500.0 * frame.grab
	var damp := 8.0 + 26.0 * frame.grab
	var free := 1.0 - 0.7 * frame.grab
	var kick := velocity - _velocity
	_speed.x += -kick.x * 2.6 * free - (_swing.x * spring + _speed.x * damp) * delta
	_speed.y += (-kick.y * 4.0 + kick.z * 9.0) * free - (_swing.y * spring + _speed.y * damp) * delta
	_swing.x = clampf(_swing.x + _speed.x * delta, -14.0, 14.0)
	_swing.y = clampf(_swing.y + _speed.y * delta, -7.0, 7.0)
	_place = place
	_velocity = velocity
	frame.at[SideRig.HILT] = _along(frame, -5.5, frame.body.wide[SideRig.HILT], -6.0)
	frame.at[SideRig.SCABBARD_END] = _along(frame, SideRig.SCABBARD * frame.get_blade_scale(), frame.body.wide[SideRig.SCABBARD_END], -8.0)


func _along(frame: SideFrame, length: float, wide: float, deep: float) -> Vector2:
	var point := frame.local[SideRig.MOUTH] + SideRig.dir(frame.trunk.scabbard_angle + _swing.x, length)
	return frame.project(point, lerpf(deep, wide, absf(frame.sine)) + _swing.y * length / SideRig.SCABBARD)
