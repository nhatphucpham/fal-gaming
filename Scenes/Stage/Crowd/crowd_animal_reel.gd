class_name CrowdAnimalReel
extends CrowdReel
## Films an animal of a herd.

## Head down, a few bites and up again: one whole action, so that it can be
## followed by any other.
const GRAZE_SEC: float = 5.0
const LOOK_UP_SEC: float = 1.0
const STAND_SEC: float = 3.0
## The first gait of these that it has.
const WALKS: Array[StringName] = [CreatureMoves.WALK]
const RUNS: Array[StringName] = [CreatureMoves.GALLOP, CreatureMoves.RUN, CreatureMoves.TROT]

var _figure: CreatureFigure
## Moved, and passed, from one frame to the next.
var _way: float = 0.0
var _step_sec: float = 1.0 / CLIP_RATE
var _passed: float = 0.0


func _init(animal_id: StringName, act: CrowdLook.Act, is_flying: bool, pixels: float) -> void:
	_pixels = pixels
	_figure = CreatureFigure.new(CreatureRig.make(animal_id))
	# Its shade would fly along with it.
	_figure.has_shade = not is_flying
	if is_flying:
		_go(CreatureMoves.FLY, WALK_FRAMES)
	elif act == CrowdLook.Act.WALK:
		_go(_find_gait(WALKS), WALK_FRAMES)
	elif act == CrowdLook.Act.RUN:
		_go(_find_gait(RUNS), RUN_FRAMES)
	else:
		var is_grazing := act == CrowdLook.Act.GESTURE and _figure.motion.rig.can_play(CreatureMoves.GRAZE)
		seconds = GRAZE_SEC if is_grazing else STAND_SEC
		_count = roundi(seconds * CLIP_RATE)
		if is_grazing:
			_figure.motion.play(CreatureMoves.GRAZE)


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE and _figure != null:
		_figure.free()


func _film() -> ArrayMesh:
	return _figure.make_mesh(_pixels)


func _move_on() -> void:
	var motion := _figure.motion
	motion.travel += _way
	motion.step(_step_sec)
	_passed += _step_sec
	if motion.clip_id == CreatureMoves.GRAZE and _passed >= GRAZE_SEC - LOOK_UP_SEC:
		motion.play(CreatureMoves.STAND)


func _find_gait(gait_ids: Array[StringName]) -> StringName:
	for gait_id: StringName in gait_ids:
		if _figure.motion.rig.has_gait(gait_id):
			return gait_id
	return CreatureMoves.WALK


# Whole turns first, for the tail to find its swing, then on to the moment it
# looks most like standing: a walk sets off from there and stops there.
func _go(gait_id: StringName, frames: int) -> void:
	var motion := _figure.motion
	var rig := motion.rig
	stride = rig.get_stride(gait_id)
	speed = stride / rig.get_stride_frames(gait_id) * CreatureRig.FPS
	_count = frames
	_way = stride / _count
	_step_sec = stride / speed / _count
	motion.go(gait_id)
	for frame: int in _count + _find_calm_frame(gait_id):
		_move_on()


func _find_calm_frame(gait_id: StringName) -> int:
	var rig := _figure.motion.rig
	var standing := rig.make_keys(CreatureMoves.STAND).get_pose(0.0).v
	var nearest := INF
	var calm := 0
	for frame: int in _count:
		var pose := rig.make_gait_pose(gait_id, float(frame) / _count).v
		var apart := 0.0
		for field: int in pose.size():
			apart += absf(pose[field] - standing[field])
		if apart < nearest:
			nearest = apart
			calm = frame
	return calm
