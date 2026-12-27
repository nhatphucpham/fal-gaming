class_name BirdFrame
extends RefCounted
## Where every joint of a bird is for one pose, in rig units.
## [codeblock]
## var frame := BirdFrame.new(kind, pose)
## var beak := frame.get_beak()
## [/codeblock]


class Leg:
	extends RefCounted
	var is_far: bool
	var hip: Vector2
	var knee: Vector2
	var toe: Vector2
	var turn: float


const _LONG_NECK_JOINTS: int = 12
## How a long neck turns from body to head: one unbroken S.
const _LONG_NECK_BEND: PackedVector2Array = [
	Vector2(0.0, -0.95), Vector2(0.2, -0.3), Vector2(0.36, 0.2), Vector2(0.54, 0.46), Vector2(0.74, 0.2), Vector2(0.9, -0.28), Vector2(1.0, -0.62),
]

var kind: BirdKind
var pose: BirdPose
## Turns the egg's own space into the rig's.
var body: Transform2D
var tilt: float
var neck: PackedVector2Array
var head: Transform2D
## Near, far.
var legs: Array[Leg] = []


func _init(bird_kind: BirdKind, bird_pose: BirdPose) -> void:
	kind = bird_kind
	pose = bird_pose
	_solve()
	if pose.v[BirdPose.PECK] > 0.01:
		_lower_beak()
	for side: int in 2:
		legs.append(_solve_leg(side))


## A point of the egg; 1 is its rim.
func on(along: float, down: float) -> Vector2:
	return body * (Vector2(along, down) * kind.half)


func get_beak() -> Vector2:
	return neck[-1] + Vector2.from_angle(pose.v[BirdPose.HEAD]) * kind.get_beak_length()


func _solve() -> void:
	var v := pose.v
	tilt = kind.tilt + v[BirdPose.PITCH]
	body = Transform2D(tilt, kind.middle + Vector2(v[BirdPose.X], v[BirdPose.SINK] - v[BirdPose.Y]) * kind.unit)
	neck = _get_long_neck() if kind.is_wader else _get_neck()
	head = Transform2D(v[BirdPose.HEAD], Vector2.ONE * kind.get_head_scale(), 0.0, neck[-1])


func _get_neck() -> PackedVector2Array:
	const PARTS: PackedFloat32Array = [0.36, 0.36, 0.28]
	const BENDS: PackedFloat32Array = [-1.0, 0.55, -0.2]
	var v := pose.v
	var angle := v[BirdPose.PITCH] * 0.5 - kind.neck_angle - v[BirdPose.NECK]
	var bend := kind.neck_curve + v[BirdPose.NECK_CURVE]
	var points := PackedVector2Array([body * kind.neck_at])
	for index: int in PARTS.size():
		var next := points[-1] + Vector2.from_angle(angle + BENDS[index] * bend) * kind.neck_length * v[BirdPose.NECK_STRETCH] * PARTS[index]
		next.x += v[BirdPose.HEAD_AHEAD] * (0.5 if index > 0 else 0.0)
		points.append(next)
	return points


func _get_long_neck() -> PackedVector2Array:
	var v := pose.v
	var angle := v[BirdPose.PITCH] * 0.5 - kind.neck_angle - v[BirdPose.NECK]
	var bend := clampf((kind.neck_curve + v[BirdPose.NECK_CURVE]) / kind.neck_curve, -0.4, 1.8)
	var step := kind.neck_length * v[BirdPose.NECK_STRETCH] / _LONG_NECK_JOINTS
	var points := PackedVector2Array([body * kind.neck_at])
	for index: int in _LONG_NECK_JOINTS:
		var turn := angle - bend * BeastCurve.profile(_LONG_NECK_BEND, (index + 0.5) / _LONG_NECK_JOINTS)
		points.append(points[-1] + Vector2.from_angle(turn) * step + Vector2(v[BirdPose.HEAD_AHEAD] / _LONG_NECK_JOINTS, 0.0))
	return points


# Body and neck go down together until the beak is where PECK wants it.
func _lower_beak() -> void:
	const STEPS: int = 6
	const RAISED: float = 11.0
	const BY_BODY: float = 0.3
	const BY_NECK: float = 0.8
	var peck := pose.v[BirdPose.PECK]
	var weight := smoothstep(0.0, 0.55, peck)
	var goal := -0.5 - (1.0 - peck) * RAISED * kind.unit
	pose = pose.copy()
	for _step: int in STEPS:
		var missing := (goal - get_beak().y) * weight
		pose.v[BirdPose.SINK] += missing / kind.unit * BY_BODY
		pose.v[BirdPose.NECK_STRETCH] += missing / kind.neck_length * BY_NECK
		_solve()
		if weight < 0.99:
			break


func _solve_leg(side: int) -> Leg:
	const FAR_UP: float = 0.7
	const WEB_UP: float = 0.4
	const TUCKED_TURN: float = 2.9
	var v := pose.v
	var leg := Leg.new()
	leg.is_far = side == 1
	var tuck := v[BirdPose.TUCK]
	var turn := tilt - kind.tilt
	var apart := kind.gap if leg.is_far else 0.0
	leg.hip = body.origin + (kind.hip - kind.middle).rotated(turn) + Vector2(apart - 2.0 * tuck, -kind.half.y * 0.5 * tuck)
	var standing := Vector2(kind.hip.x + 1.0 + apart, 0.0) + Vector2(v[BirdPose.FOOT_X + side], -v[BirdPose.FOOT_Y + side]) * kind.unit
	standing.y -= (FAR_UP if leg.is_far else 0.0) + (WEB_UP if kind.is_webbed else kind.shank_radius)
	var behind := leg.hip + Vector2(-(kind.thigh + kind.shank) * 0.93, 1.4).rotated(turn + 0.1)
	leg.toe = standing.lerp(behind, tuck)
	leg.knee = BeastCurve.joint(leg.hip, leg.toe, kind.thigh, kind.shank, -1.0)
	leg.turn = lerpf(v[BirdPose.FOOT_TURN + side], TUCKED_TURN, tuck)
	return leg
