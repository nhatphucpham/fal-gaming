class_name BeastTail
extends RefCounted
## The tail of a four-legged animal: a chain of angles that sways and
## follows the body, its tip later than its root. A tail that hangs to the
## ground lies along it.
## [codeblock]
## tail.step(kind, pose, clock)
## var points := tail.get_points(frame)
## [/codeblock]

const JOINTS: int = 12
## How much of the way to where it wants to be each joint goes in one step
## of 1/60 s, at root and tip.
const _FOLLOW := Vector2(0.4, 0.1)
const _SWAY_LAG: float = 2.4

var angles := PackedFloat32Array()


## `clock`: radians of the sway.
func step(kind: BeastKind, pose: BeastPose, clock: float) -> void:
	var is_new := angles.is_empty()
	if is_new:
		angles.resize(JOINTS + 1)
	for joint: int in JOINTS + 1:
		var along := float(joint) / JOINTS
		var aim := _get_aim(kind, pose.v, along, clock)
		angles[joint] = aim if is_new else lerpf(angles[joint], aim, lerpf(_FOLLOW.x, _FOLLOW.y, along))


func get_points(frame: BeastFrame) -> PackedVector2Array:
	var kind := frame.kind
	return hang(frame.tail_root, angles, kind.tail_length, -(kind.tail_width * 0.8 + 1.0))


## Joints from `root` on along `turns`, never lower than `ground`.
static func hang(root: Vector2, turns: PackedFloat32Array, length: float, ground: float) -> PackedVector2Array:
	var out := PackedVector2Array([root])
	for joint: int in range(1, turns.size()):
		var next := out[-1] + Vector2.from_angle(turns[joint]) * length / (turns.size() - 1)
		out.append(Vector2(next.x, minf(ground, next.y)))
	return out


static func _get_aim(kind: BeastKind, v: PackedFloat32Array, along: float, clock: float) -> float:
	var low := lerpf(kind.tail_low.x, kind.tail_low.y, along)
	var high := lerpf(kind.tail_high.x, kind.tail_high.y, along)
	var angle := lerpf(low, high, v[BeastPose.TAIL_UP]) + v[BeastPose.TAIL_TURN] * along + kind.tail_curl * along * along
	var sway := sin(clock - along * _SWAY_LAG) * kind.tail_sway * v[BeastPose.SWAY] * (0.25 + along)
	return angle + v[BeastPose.PITCH] * 0.8 * (1.0 - along * 0.6) + sway
