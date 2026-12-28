class_name BeastRig
extends CreatureRig
## A four-legged animal behind CreatureRig: BeastGait and BeastClips for its
## moves, BeastPainter for its looks.
## [codeblock]
## var rig := CreatureRig.make(&"buffalo") as BeastRig
## [/codeblock]

const _GAITS: Array[StringName] = [CreatureMoves.WALK, CreatureMoves.TROT, CreatureMoves.GALLOP, CreatureMoves.CREEP]
const _CLOCK_FRAMES: float = 80.0

var coat: BeastCoat
var kind: BeastKind
var frame: BeastFrame
## Paints what the animal wears, under its near legs.
var paint_tack := Callable()

var _painter := BeastPainter.new()
var _tail := BeastTail.new()


static func has_coat(id: StringName) -> bool:
	return BeastCoats.COATS.has(id)


func _init(id: StringName) -> void:
	animal_id = id
	coat = BeastCoats.get_coat(id)
	kind = BeastKinds.get_kind(coat.kind_id)
	pen = _painter.pen


func can_play(clip_id: StringName) -> bool:
	return BeastClips.can_play(clip_id, kind)


func has_gait(gait_id: StringName) -> bool:
	return _GAITS.has(gait_id) and (gait_id != CreatureMoves.CREEP or not kind.is_hoofed)


func make_keys(clip_id: StringName) -> CreatureKeys:
	return BeastClips.make_keys(clip_id, coat.kind_id, kind)


func make_gait_pose(gait_id: StringName, phase: float) -> CreaturePose:
	return BeastGait.make_pose(kind, gait_id, phase)


func get_stride(gait_id: StringName) -> float:
	return BeastGait.get_stride(kind, gait_id)


func get_stride_frames(gait_id: StringName) -> float:
	return BeastGait.get_frames(kind, gait_id)


func get_fade_sec(clip_id: StringName) -> float:
	return BeastClips.FADE_SEC.get(clip_id, super(clip_id))


func get_clock_step() -> float:
	return TAU / _CLOCK_FRAMES


func enliven(pose: CreaturePose, breath: float, eye: float, jaw: float) -> void:
	pose.v[BeastPose.BREATH] = breath
	pose.v[BeastPose.EYE] = minf(pose.v[BeastPose.EYE], eye)
	pose.v[BeastPose.JAW] = maxf(pose.v[BeastPose.JAW], jaw)


func get_x(pose: CreaturePose) -> float:
	return pose.v[BeastPose.X] * kind.unit


func shift(pose: CreaturePose, by: float) -> void:
	pose.v[BeastPose.X] += by / kind.unit
	for leg: int in BeastFrame.LEGS:
		pose.v[BeastPose.FOOT_X + leg] += by / kind.unit


func follow(pose: CreaturePose, clock: float) -> void:
	_tail.step(kind, pose, clock)


func solve(pose: CreaturePose) -> void:
	frame = BeastFrame.new(kind, pose)


func paint(clock: float) -> void:
	_painter.paint(frame, coat, _tail, clock, paint_tack)


func get_tail() -> BeastTail:
	return _tail


func get_mouth() -> Transform2D:
	return Transform2D(frame.head_turn, frame.head.origin + Vector2(kind.head_length * kind.head_size * 1.12, 2.0).rotated(frame.head_turn))


func get_fx_place(fx_kind: StringName) -> Vector2:
	var near := frame.legs[BeastFrame.FORE].toe
	match fx_kind:
		&"dust_fore", &"claw":
			return near
		&"dust_hind":
			return frame.legs[BeastFrame.HIND].toe
		&"magic":
			return frame.tail_root
	return near.lerp(frame.legs[BeastFrame.FORE + 1].toe, 0.5)


func get_head() -> Vector2:
	return frame.head.origin


func get_chest() -> Vector2:
	return frame.on(0.62, 0.5)


func get_front_x() -> float:
	return maxf(get_mouth().origin.x, maxf(frame.legs[BeastFrame.FORE].toe.x, frame.legs[BeastFrame.FORE + 1].toe.x))


func get_fx_scale() -> float:
	return kind.unit


func get_shade() -> Vector3:
	const THICK: float = 0.055
	var v := frame.pose.v
	var half := kind.get_body_length() * 0.62
	var near := clampf(1.0 - maxf(0.0, v[BeastPose.Y] * kind.unit) / 80.0, 0.45, 1.0)
	var length := half * near * lerpf(1.0, 0.7, clampf(-v[BeastPose.PITCH], 0.0, 1.0))
	return Vector3((frame.get_axis(0.0).x + frame.get_axis(1.0).x) / 2.0, length, (THICK * half + 1.4) * near)


func get_stature() -> float:
	const PERSON: float = 100.0
	return maxf(kind.get_height(), kind.get_body_length() * 0.9) / PERSON


func get_color() -> Color:
	return coat.base
