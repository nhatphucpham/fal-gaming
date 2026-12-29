class_name CrowdPersonReel
extends CrowdReel
## Films a person of a crowd.

## Hair and cloth find their swing before the first frame.
const WARM_UP_FRAMES: int = 10

var _figure: SideFigure
## Moved, and passed, from one frame to the next.
var _way: float = 0.0
var _step_sec: float = 1.0 / CLIP_RATE
## How far into a turn of the feet they are closest, by body and gait: a walk
## sets off from there and stops there, so it is the first frame.
static var _calm_frames: Dictionary[String, int] = {}


## `clip_id` empty: `gait` instead. `pixels`: how many a rig unit will have.
func _init(look: SideLook, clip_id: StringName, gait: SideMotion.Gait, pixels: float, mood_id: StringName = &"mood.neutral") -> void:
	_figure = SideFigure.new(look)
	_figure.face.mood_id = mood_id
	_pixels = pixels
	var motion := _figure.motion
	if clip_id == &"":
		motion.go(gait)
		stride = motion.get_stride()
		speed = (StageActions.SPEEDS.y if gait == SideMotion.Gait.RUN else StageActions.SPEEDS.x) / SidePuppet.UNIT * motion.body.pace.x
		_count = RUN_FRAMES if gait == SideMotion.Gait.RUN else WALK_FRAMES
		_way = stride / _count
		_step_sec = stride / speed / _count
		var key := "%d:%d:%d" % [look.body, look.weapon, gait]
		if not _calm_frames.has(key):
			_calm_frames[key] = _find_calm_frame()
		motion.forget_travel((ceilf(motion.travel / stride) * _count + _calm_frames[key] + _count - WARM_UP_FRAMES) * _way)
		for frame: int in WARM_UP_FRAMES:
			_move_on()
		return
	var frames := SideClips.get_loop_frames(clip_id)
	seconds = (frames if frames > 0.0 else SideClips.get_frames(clip_id)) / SideMotion.CLIP_FPS
	_count = maxi(roundi(seconds * CLIP_RATE), 1)
	motion.play(clip_id, SideMoves.keeps_facing(clip_id, motion.get_own_aim()))


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE and _figure != null:
		_figure.free()


func _film() -> ArrayMesh:
	return _figure.make_mesh(_pixels)


func _move_on() -> void:
	_figure.motion.travel += _way
	_figure.motion.step(_step_sec)


func _find_calm_frame() -> int:
	var nearest := INF
	var calm := 0
	for frame: int in range(1, _count + 1):
		_move_on()
		var at := _figure.motion.frame.at
		var apart := absf(at[SideRig.AN].x - at[SideRig.AN_B].x) + absf(at[SideRig.AN].y - at[SideRig.AN_B].y)
		if apart < nearest:
			nearest = apart
			calm = frame
	return calm
