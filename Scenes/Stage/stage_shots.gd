class_name StageShots
extends RefCounted
## The director's eye: which characters the camera frames and how close.
## On its own it follows whoever speaks or acts; a camera cue of the script
## holds a shot until "tự động" gives it back. Recomputed every frame, so
## shots follow characters that move.

enum Kind { WIDE, GROUP, CLOSE, HEAD, FACE }

## In a shot of a head alone the frame is some four heads tall, room for
## hair and shoulders.
const HEAD_TALL: float = 12.0

const TIGHT_MOODS: Array[StringName] = [&"mood.sad", &"mood.hurt", &"mood.fear", &"mood.whisper", &"mood.surprise", &"mood.shock", &"mood.grief", &"mood.moved", &"mood.panic", &"mood.worry", &"mood.regret"]
const FIGURE_TALL: float = 60.0
## How much closer than CLOSE a face fills the frame, and how far before the
## feet it is.
const FACE_SPAN: float = 0.5
const FACE_AHEAD: float = 3.0

var camera: StageCamera

var _kind: Kind = Kind.WIDE
## Taken once, so that the shot does not breathe with the figure.
var _head: Vector2
var _cast: Array[StageActor] = []
## A place besides the cast to keep in the frame; NAN for none.
var _far_x: float = NAN
## Kept free beside everyone who is framed.
var _room: float = 0.0
var _is_held: bool = false
## The kind, the cast, the far x and the room of the shot `look_into` left.
var _before_face: Array = []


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


## Only a face changes, so the camera goes to it. From somebody else close
## up it cuts: a pan would show the empty ground between them.
func follow_face(actor: StageActor) -> void:
	if _is_held:
		return
	var is_cut := _kind in [Kind.CLOSE, Kind.HEAD] and not _cast.has(actor)
	_head = actor.puppet.get_head_span()
	_frame(Kind.HEAD, [actor])
	if is_cut:
		aim()
		camera.cut()


## `far_x`: how far the action carries someone, NAN when nowhere. `room`:
## to leave beside them, for those who leap out of the way.
func follow_action(involved: Array[StageActor], far_x: float = NAN, room: float = 0.0) -> void:
	if not _is_held:
		_frame(Kind.GROUP, involved)
		_far_x = far_x
		_room = room


## So close that only the face is left, whatever the script holds: for eyes
## that change.
func look_into(actor: StageActor) -> void:
	if _kind != Kind.FACE:
		_before_face = [_kind, _cast, _far_x, _room]
	_frame(Kind.FACE, [actor])


## Back from `look_into`, unless the camera has gone elsewhere since.
func leave_face() -> void:
	if _kind == Kind.FACE:
		_kind = _before_face[0]
		_cast = _before_face[1]
		_far_x = _before_face[2]
		_room = _before_face[3]


func show_everyone(everyone: Array[StageActor]) -> void:
	if not _is_held:
		_frame(Kind.GROUP if everyone.size() > 0 else Kind.WIDE, everyone)


## Something happens to the whole place.
func show_place(everyone: Array[StageActor]) -> void:
	if not _is_held:
		_frame(Kind.WIDE, everyone)


## Points the camera at the current shot.
func aim() -> void:
	var spots: Array[float] = []
	var tall := FIGURE_TALL
	for actor: StageActor in _cast:
		if is_instance_valid(actor) and actor.visible and not actor.is_queued_for_deletion():
			var extra := actor.puppet.get_extra_length() + _room
			spots.append_array([actor.get_mark_x() - extra, actor.get_mark_x() + extra] as Array[float])
			tall = maxf(tall, FIGURE_TALL * actor.get_scale_factor())
	if not spots.is_empty() and not is_nan(_far_x):
		spots.append(_far_x)
	if spots.is_empty() or _kind == Kind.WIDE:
		var middle := 0.0 if spots.is_empty() else (float(spots.min()) + float(spots.max())) / 2.0
		camera.show_wide(middle)
	elif _kind == Kind.HEAD:
		camera.show_close(_cast[0].get_mark_x() + _cast[0].facing * _cast[0].puppet.get_head_x(), _head.x - _head.y * 0.5, _head.y / HEAD_TALL)
	elif _kind == Kind.CLOSE:
		camera.show_close(_cast[0].get_mark_x() + _cast[0].facing * _cast[0].puppet.get_head_x(), _cast[0].get_head_y(), _cast[0].get_frame_scale())
	elif _kind == Kind.FACE:
		var face := _cast[0]
		camera.show_close(face.get_mark_x() + face.facing * FACE_AHEAD * face.get_scale_factor(), face.get_head_y(), face.get_scale_factor() * FACE_SPAN)
	else:
		camera.show_group(spots, tall)


func _frame(kind: Kind, cast: Array[StageActor]) -> void:
	_kind = kind
	_far_x = NAN
	_room = 0.0
	_cast = cast.duplicate()
