class_name BeastFrame
extends RefCounted
## A solved pose of a four-legged animal: its back line, belly, neck and
## legs, in rig units with the ground at y 0. Painters read it.
## [codeblock]
## var frame := BeastFrame.new(kind, pose)
## var muzzle := frame.head * Vector2(kind.head_length, 0.0)
## [/codeblock]

## Legs in the order of BeastPose: near hind, far hind, near fore, far fore.
const HIND: int = 0
const FORE: int = 2
const LEGS: int = 4

## Back and belly are sampled this finely, from a little before the rump to
## a little past the chest.
const _STEP: float = 0.025
const _FIRST: float = -0.05
const _SAMPLES: int = 45
## Hips and chest bend round these places of the back.
const _LOIN: float = 0.42
const _RIBS: float = 0.58
const _BLADE_AT: float = 0.8
const _BLADE_WIDTH: float = 0.095

var kind: BeastKind
var pose: BeastPose
var hip: Vector2
var elbow: Vector2
var shoulder: Vector2
var blade: Vector2
## Root, middle and end, where the head sits.
var neck := PackedVector2Array()
## From the head's own space, whose origin is the end of the neck.
var head: Transform2D
var head_turn: float
var tail_root: Vector2
var legs: Array[BeastLeg] = []

var _axis := PackedVector2Array()
var _top := PackedVector2Array()
var _low := PackedVector2Array()
var _center: Vector2
var _shift: Vector2


func _init(of_kind: BeastKind, solved_pose: BeastPose) -> void:
	kind = of_kind
	pose = solved_pose
	var v := pose.v
	_center = Vector2(lerpf(kind.hip.x, kind.elbow.x, 0.5 + v[BeastPose.PIVOT] / 2.0), lerpf(kind.rump.y, kind.chest.y, 0.5))
	_shift = Vector2(v[BeastPose.X], -v[BeastPose.Y]) * kind.unit
	_place_back()
	var shoulder_share := _share_of(kind.shoulder)
	hip = _place(kind.hip, _share_of(kind.hip))
	elbow = _place(kind.elbow, _share_of(kind.elbow))
	shoulder = _place(kind.shoulder, shoulder_share)
	if kind.blade != Vector2.INF:
		blade = _place(kind.blade, shoulder_share)
	_place_neck()
	tail_root = _place(kind.tail_at, 0.0)
	for index: int in LEGS:
		legs.append(BeastLeg.new(self, index))


## The bone line of the back at `t`: 0 rump, 1 chest.
func get_axis(t: float) -> Vector2:
	var on := kind.rump.lerp(kind.chest, t)
	return _place(Vector2(on.x, on.y - pose.v[BeastPose.ARCH] * kind.unit * 4.0 * t * (1.0 - t)), t)


func get_top(t: float) -> Vector2:
	return _sample(_top, t)


func get_low(t: float) -> Vector2:
	return _sample(_low, t)


## On the flank: `down` 0 is the back, 1 the belly.
func on(t: float, down: float) -> Vector2:
	return _sample(_top, t).lerp(_sample(_low, t), down)


## The back with the far shoulder blade standing out of it instead.
func get_far_top(t: float) -> Vector2:
	var bulge := _bulge(t)
	var v := pose.v
	var up := (_sample(_top, t) - _sample(_axis, t)).normalized()
	return _sample(_top, t) + up * bulge * (v[BeastPose.BLADE_B] - v[BeastPose.BLADE])


## The way the back runs where a rider sits, in radians.
func get_seat_turn() -> float:
	return (get_top(0.6) - get_top(0.44)).angle()


func _share_of(point: Vector2) -> float:
	return (point.x - kind.rump.x) / kind.get_body_length()


func _bulge(t: float) -> float:
	return kind.unit * exp(-pow((t - _BLADE_AT) / _BLADE_WIDTH, 2.0))


func _place_back() -> void:
	var swell := 1.0 + 0.018 * sin(pose.v[BeastPose.BREATH])
	for index: int in _SAMPLES:
		_axis.append(get_axis(_FIRST + index * _STEP))
	# Within the back itself: the way it runs at its ends is that of the ends.
	var first := roundi(-_FIRST / _STEP)
	var last := _SAMPLES - 1 - first
	for index: int in _SAMPLES:
		var t := _FIRST + index * _STEP
		var along := (_axis[clampi(index + 1, first + 1, last)] - _axis[clampi(index - 1, first, last - 1)]).normalized()
		var up := Vector2(along.y, -along.x)
		_top.append(_axis[index] + up * (BeastCurve.profile(kind.top, t) + pose.v[BeastPose.BLADE] * _bulge(t)))
		var belly := _axis[index] - up * BeastCurve.profile(kind.low, t) * swell
		# Lying down, the belly rests on the ground.
		_low.append(Vector2(belly.x, minf(-0.6, belly.y)))


func _sample(line: PackedVector2Array, t: float) -> Vector2:
	var at := clampf((t - _FIRST) / _STEP, 0.0, _SAMPLES - 1.001)
	var index := int(at)
	return line[index].lerp(line[index + 1], at - index)


# A point of the standing body, `share` of the way from rump to chest.
func _place(point: Vector2, share: float) -> Vector2:
	var v := pose.v
	var bent := _flex(point, share)
	bent.y -= lerpf(v[BeastPose.HIP_UP], v[BeastPose.CHEST_UP], share) * kind.unit
	return (bent - _center).rotated(v[BeastPose.PITCH]) + _center + _shift


# A supple back: the pelvis turns round the loins, the chest round the ribs.
func _flex(point: Vector2, share: float) -> Vector2:
	var bend := pose.v[BeastPose.BEND]
	if bend == 0.0:
		return point
	var behind := smoothstep(0.0, 1.0, (0.5 - share) / 0.36)
	if behind > 0.0:
		var loin := kind.rump.lerp(kind.chest, _LOIN)
		return (point - loin).rotated(-bend * behind) + loin
	var ribs := kind.rump.lerp(kind.chest, _RIBS)
	return (point - ribs).rotated(bend * 0.45 * smoothstep(0.0, 1.0, (share - 0.5) / 0.36)) + ribs


func _place_neck() -> void:
	var v := pose.v
	var angle := -(kind.neck_angle + v[BeastPose.NECK]) + v[BeastPose.PITCH] * 0.55
	var curve := kind.neck_curve + v[BeastPose.NECK_CURVE]
	neck.append(_place(kind.neck_at, 1.0))
	neck.append(neck[0] + Vector2.from_angle(angle + curve) * kind.neck_length * 0.5)
	neck.append(neck[1] + Vector2.from_angle(angle - curve) * kind.neck_length * 0.5)
	head_turn = kind.head_angle + v[BeastPose.HEAD] + v[BeastPose.PITCH] * 0.35
	head = Transform2D(head_turn, Vector2.ONE * kind.head_size, 0.0, neck[2])
