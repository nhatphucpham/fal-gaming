class_name SideShieldShape
extends RefCounted
## Where a round shield is at one moment: a shallow dish standing in the
## figure's space, in its far hand, on its back or on the way between them,
## so that it is right from every side.
## [codeblock]
## var shape := SideShieldShape.new(frame, frame.project)
## var rim := shape.get_ring(1.0, 0.0)
## [/codeblock]

const RADIUS: float = 15.0
const _SIDES: int = 32

## Its outside is towards us, not the straps.
var is_outside_seen: bool
## 1 facing us, 0 on its edge.
var width: float

var _frame: SideFrame
var _project: Callable
var _center: Vector3
## Down the shield, across it and out of its face; z is the near side.
var _basis: Basis


func _init(frame: SideFrame, project: Callable) -> void:
	_frame = frame
	_project = project
	var slung := frame.pose.v[SidePose.SLUNG]
	if slung <= 0.0:
		_hold()
	else:
		_hang()
		if slung < 1.0:
			_go_round(_center, _basis, smoothstep(0.0, 1.0, slung))
	# x is ahead and z to us in profile; a quarter turn later x is to us.
	var facing := _basis.z.x * frame.sine + _basis.z.z * frame.cosine
	_show(facing)


## Seen by an eye that way, in the figure's space before it turns; its hand
## is `aside` further out than from the side.
func turn_to(eye: Vector3, aside: float) -> void:
	_center.z += aside * (1.0 - _frame.pose.v[SidePose.SLUNG])
	_show(_basis.z.dot(eye))


func _show(facing: float) -> void:
	is_outside_seen = facing > 0.0
	width = absf(facing)


func _hold() -> void:
	const OUT: float = 2.4
	const ON_HAND: float = 0.4
	# Seen from front or back it turns less, or it would be a line.
	const KEPT: float = 0.62
	var v := _frame.pose.v
	var turned := deg_to_rad(v[SidePose.SK] * (1.0 - KEPT * _frame.sine * _frame.sine))
	var tilted := deg_to_rad(v[SidePose.ST])
	var out := Vector3(cos(turned) * cos(tilted), -sin(tilted), sin(turned) * cos(tilted))
	var down := Vector3(sin(tilted) * cos(turned), cos(tilted), sin(tilted) * sin(turned))
	_basis = Basis(down, out.cross(down), out)
	var grip := _frame.local[SideRig.WR_B].lerp(_frame.local[SideRig.HA_B], ON_HAND)
	var aside := lerpf(_frame.aside[SideRig.WR_B], _frame.aside[SideRig.HA_B], ON_HAND)
	_center = Vector3(grip.x, grip.y, aside) + out * OUT


# Along the spine and off it, a little of its face to us.
func _hang() -> void:
	const DOWN: float = 0.72
	const OFF: float = 13.4
	const TURNED: float = 5.0
	var trunk := _frame.trunk
	var down := (trunk.waist - trunk.neck).normalized()
	var ahead := Vector2(down.y, -down.x)
	var turned := deg_to_rad(TURNED) * _frame.cosine
	var out := Vector3(-ahead.x * cos(turned), -ahead.y * cos(turned), sin(turned))
	var along := Vector3(down.x, down.y, 0.0)
	_basis = Basis(along, out.cross(along), out)
	var at := trunk.neck.lerp(trunk.waist, DOWN) - ahead * OFF
	_center = Vector3(at.x, at.y, 0.0)


# From the hand out past the far shoulder to the back.
func _go_round(center: Vector3, basis: Basis, share: float) -> void:
	const ASIDE := Vector3(0.0, -5.0, -16.0)
	_hold()
	_center = _center.lerp(center, share) + ASIDE * sin(PI * share)
	_basis = Basis(_basis.get_rotation_quaternion().slerp(basis.get_rotation_quaternion(), share))


## `across` and `down` from its middle, `out` of its face, as seen.
func at(across: float, down: float, out: float) -> Vector2:
	var point := _center + _basis * Vector3(down, across, out)
	return _project.call(Vector2(point.x, point.y), point.z)


## A circle on it, `share` of its size.
func get_ring(share: float, out: float) -> PackedVector2Array:
	return get_disc(Vector2.ZERO, RADIUS * share, out, _SIDES)


func get_disc(middle: Vector2, radius: float, out: float, sides: int) -> PackedVector2Array:
	var points := PackedVector2Array()
	for index: int in sides:
		var way := Vector2.from_angle(TAU * index / sides) * radius
		points.append(at(middle.x + way.x, middle.y + way.y, out))
	return points


func get_outline() -> PackedVector2Array:
	return enclose(get_ring(1.0, 0.0) + get_ring(1.0, 1.5) + get_ring(0.6, 2.9))


## The outline of something round, from circles on it.
static func enclose(points: PackedVector2Array) -> PackedVector2Array:
	var hull := Geometry2D.convex_hull(points)
	hull.resize(hull.size() - 1)
	return hull
