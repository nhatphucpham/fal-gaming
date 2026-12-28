class_name CrowdReel
extends RefCounted
## One look doing one thing (walking, running, standing, a gesture), filmed
## frame by frame into meshes the first time each is shown: a crowd of
## forty then costs forty meshes put in place, not forty figures painted.
## Frames follow one another, so the same frame always looks the same.
## [codeblock]
## var reel := CrowdReel.new(look, &"", SideMotion.Gait.WALK, 3.0)
## draw_mesh(reel.get_mesh(reel.get_step_frame(distance)), null)
## [/codeblock]

## Frames of a whole turn of the feet, a walker's and a runner's, which takes
## half as long, and those a second of a clip.
const WALK_FRAMES: int = 24
const RUN_FRAMES: int = 16
const CLIP_RATE: float = 12.0
## Hair and cloth find their swing before the first frame.
const WARM_UP_FRAMES: int = 10

## How far one turn of the feet goes, in rig units.
var stride: float = 0.0
## Of a clip.
var seconds: float = 0.0

var _figure: SideFigure
var _pixels: float
var _meshes: Array[ArrayMesh] = []
var _count: int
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
		_count = RUN_FRAMES if gait == SideMotion.Gait.RUN else WALK_FRAMES
		_way = stride / _count
		_step_sec = stride / get_speed(gait, motion.body) / _count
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
	motion.play(clip_id, SideMoves.FACING_CLIPS.has(clip_id))


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE and _figure != null:
		_figure.free()


## Rig units a second.
static func get_speed(gait: SideMotion.Gait, body: SideBody) -> float:
	return (StageActions.SPEEDS.y if gait == SideMotion.Gait.RUN else StageActions.SPEEDS.x) / SidePuppet.UNIT * body.pace.x


## The frame `distance` rig units after setting off.
func get_step_frame(distance: float) -> int:
	return posmod(floori(distance / stride * _count), _count)


## The frame of a clip `time` seconds in; a clip starts over at its end.
func get_clip_frame(time: float) -> int:
	return posmod(floori(time * CLIP_RATE), _count)


func get_mesh(frame: int) -> ArrayMesh:
	while _meshes.size() <= frame:
		_meshes.append(_figure.make_mesh(_pixels))
		_move_on()
	return _meshes[frame]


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
