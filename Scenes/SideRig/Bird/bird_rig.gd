class_name BirdRig
extends CreatureRig
## A bird behind CreatureRig: BirdGait and BirdClips for its moves,
## BirdPainter for its looks.
## [codeblock]
## var rig := CreatureRig.make(&"heron") as BirdRig
## [/codeblock]

const _FX_SCALE: float = 0.34

var coat: BirdCoat
var kind: BirdKind
var frame: BirdFrame

var _painter := BirdPainter.new()


static func has_coat(id: StringName) -> bool:
	return BirdCoats.COATS.has(id)


func _init(id: StringName) -> void:
	animal_id = id
	coat = BirdCoats.get_coat(id)
	kind = BirdKinds.get_kind(coat.kind_id)
	pen = _painter.pen


func can_play(clip_id: StringName) -> bool:
	return BirdClips.can_play(clip_id)


func has_gait(gait_id: StringName) -> bool:
	return BirdGait.can_play(kind, gait_id)


func make_keys(clip_id: StringName) -> CreatureKeys:
	return BirdClips.make_keys(clip_id, coat.kind_id)


func make_gait_pose(gait_id: StringName, phase: float) -> CreaturePose:
	return BirdGait.make_pose(kind, gait_id, phase)


func get_stride(gait_id: StringName) -> float:
	return BirdGait.get_stride(kind, gait_id)


func get_stride_frames(gait_id: StringName) -> float:
	return BirdGait.get_frames(kind, gait_id)


func enliven(pose: CreaturePose, _breath: float, eye: float, jaw: float) -> void:
	pose.v[BirdPose.EYE] = minf(pose.v[BirdPose.EYE], eye)
	pose.v[BirdPose.JAW] = maxf(pose.v[BirdPose.JAW], jaw)


func get_x(pose: CreaturePose) -> float:
	return pose.v[BirdPose.X] * kind.unit


func shift(pose: CreaturePose, by: float) -> void:
	pose.v[BirdPose.X] += by / kind.unit
	for side: int in 2:
		pose.v[BirdPose.FOOT_X + side] += by / kind.unit


func solve(pose: CreaturePose) -> void:
	frame = BirdFrame.new(kind, pose)


func paint(clock: float) -> void:
	_painter.paint(frame, coat, clock)


func get_mouth() -> Transform2D:
	return Transform2D(frame.pose.v[BirdPose.HEAD], frame.get_beak())


func get_fx_place(_kind: StringName) -> Vector2:
	return frame.legs[0].toe.lerp(frame.legs[1].toe, 0.5)


func get_head() -> Vector2:
	return frame.head.origin


func get_chest() -> Vector2:
	return frame.body.origin


func get_front_x() -> float:
	return frame.get_beak().x


func get_fx_scale() -> float:
	return _FX_SCALE


func get_shade() -> Vector3:
	var v := frame.pose.v
	if v[BirdPose.AFLOAT] > 0.5:
		return Vector3.ZERO
	var up := v[BirdPose.Y] * kind.unit * (1.3 if v[BirdPose.TUCK] > 0.5 else 1.0)
	var near := clampf(1.0 - up / 90.0, 0.45, 1.0)
	return Vector3(frame.body.origin.x, kind.half.x * 1.05 * near, 1.6 * near)


func get_stature() -> float:
	const PERSON: float = 100.0
	return maxf(kind.get_height() * 1.2, 30.0) / PERSON


func get_color() -> Color:
	return coat.base
