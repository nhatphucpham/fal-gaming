class_name StageShots
extends RefCounted
## The director's eye: which characters the camera frames and how close.
## On its own it follows whoever speaks or acts; a camera cue of the script
## holds a shot until "tự động" gives it back. Recomputed every frame, so
## shots follow characters that move.

enum Kind { WIDE, GROUP, CLOSE }

const TIGHT_MOODS: Array[StringName] = [&"mood.sad", &"mood.hurt", &"mood.fear", &"mood.whisper", &"mood.surprise"]
const FIGURE_TALL: float = 60.0

var camera: StageCamera

var _kind: Kind = Kind.WIDE
var _cast: Array[StageActor] = []
var _is_held: bool = false


func _init(stage_camera: StageCamera) -> void:
	camera = stage_camera


func reset() -> void:
	_kind = Kind.WIDE
	_cast.clear()
	_is_held = false


## A camera cue of the script.
func direct(shot_id: StringName, target: StageActor, everyone: Array[StageActor]) -> void:
	match shot_id:
		&"shot.auto":
			_is_held = false
			_frame(Kind.GROUP, everyone)
			return
		&"shot.push":
			camera.push_in()
			return
		&"shot.shake":
			camera.shake(1.0)
			return
	_is_held = true
	if shot_id == &"shot.wide":
		_frame(Kind.WIDE, everyone)
	elif shot_id == &"shot.close" and target != null:
		_frame(Kind.CLOSE, [target])
	elif target != null:
		_frame(Kind.GROUP, [target])
	else:
		_frame(Kind.GROUP, everyone)


## Someone speaks: the camera goes to them, closer when it hurts.
func follow_line(speaker: StageActor, mood_id: StringName) -> void:
	if not _is_held:
		_frame(Kind.CLOSE if TIGHT_MOODS.has(mood_id) else Kind.GROUP, [speaker])


func follow_action(involved: Array[StageActor]) -> void:
	if not _is_held:
		_frame(Kind.GROUP, involved)


func show_everyone(everyone: Array[StageActor]) -> void:
	if not _is_held:
		_frame(Kind.GROUP if everyone.size() > 0 else Kind.WIDE, everyone)


## Points the camera at the current shot.
func aim() -> void:
	var spots: Array[float] = []
	var tall := FIGURE_TALL
	for actor: StageActor in _cast:
		if is_instance_valid(actor) and actor.visible and not actor.is_queued_for_deletion():
			spots.append(actor.get_mark_x())
			tall = maxf(tall, FIGURE_TALL * actor.get_scale_factor())
	if spots.is_empty() or _kind == Kind.WIDE:
		var middle := 0.0 if spots.is_empty() else (float(spots.min()) + float(spots.max())) / 2.0
		camera.show_wide(middle)
	elif _kind == Kind.CLOSE:
		camera.show_close(spots[0], _cast[0].get_head_y(), _cast[0].get_scale_factor())
	else:
		camera.show_group(spots, tall)


func _frame(kind: Kind, cast: Array[StageActor]) -> void:
	_kind = kind
	_cast = cast.duplicate()
