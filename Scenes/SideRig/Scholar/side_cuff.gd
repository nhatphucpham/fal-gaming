class_name SideCuff
extends RefCounted
## The low corner of a wide sleeve: a pendulum at the wrist, in depth too,
## that never folds into the forearm. SideStrands keeps its state and calls
## `step`; the strand's second point is the corner.

const LENGTH: float = 13.6
## Radians between forearm and cloth at the least.
const _LEAST: float = 0.42
const _PULL: float = 210.0
const _DAMP: float = 19.0
const _DRAG: float = 0.55


## Moves `strand`'s corner on; returns wrist and corner as seen.
static func step(strand: SideStrands.Strand, frame: SideFrame, side: int, travel: float, delta: float) -> PackedVector2Array:
	var wrist := _get_place(frame, SideRig.WR + side)
	var arm := (wrist - _get_place(frame, SideRig.EL + side)).normalized()
	var length := LENGTH * (1.0 - 0.28 * maxf(0.0, arm.y) * absf(frame.cosine))
	var goal := _get_hanging(arm, frame) * length
	if strand.is_new:
		strand.corner = wrist + goal
		strand.corner_speed = Vector3.ZERO
		strand.wrist = wrist
	else:
		# The air keeps cloth back; the wrist drags it along.
		var carried := Vector3((travel - strand.side_x) * frame.cosine, 0.0, 0.0)
		strand.corner -= carried
		var drag := (wrist - strand.wrist + carried) / delta
		strand.corner_speed += ((wrist + goal - strand.corner) * _PULL - (strand.corner_speed - drag * _DRAG) * _DAMP) * delta
		strand.corner += strand.corner_speed * delta
	strand.side_x = travel
	strand.wrist = wrist
	strand.corner = wrist + _keep_off(strand.corner - wrist, arm) * length
	strand.corner.y = minf(strand.corner.y, -1.0)
	return PackedVector2Array([frame.at[SideRig.WR + side], Vector2(strand.corner.x, strand.corner.y)])


static func _get_place(frame: SideFrame, joint: int) -> Vector3:
	return Vector3(frame.at[joint].x, frame.at[joint].y, frame.depth[joint])


# Straight down and a little back, as far off the forearm as cloth allows.
static func _get_hanging(arm: Vector3, frame: SideFrame) -> Vector3:
	var down := Vector3(-frame.cosine * 0.42, 1.0, -frame.sine * 0.42)
	var off := (down - arm * down.dot(arm)).normalized()
	var angle := clampf(acos(clampf(arm.y, -1.0, 1.0)), 0.62, 2.5)
	return arm * cos(angle) + off * sin(angle)


static func _keep_off(step_out: Vector3, arm: Vector3) -> Vector3:
	var way := step_out.normalized()
	var along := way.dot(arm)
	var most := cos(_LEAST)
	return way if along <= most else (way - arm * (along - most)).normalized()
