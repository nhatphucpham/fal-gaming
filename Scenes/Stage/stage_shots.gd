class_name StageShots
extends RefCounted
## The director's eye: which characters the camera frames and how close.
## On its own it follows whoever speaks or acts; a camera cue of the script
## holds a shot until "tự động" gives it back. Recomputed every frame, so
## shots follow characters that move. The cue may also move the camera round
## the stage (StageLens) and along it (StageCameraMove).

enum Kind { WIDE, GROUP, CLOSE, HEAD, FACE, PORTRAIT, EYES, PROP }

const KEEP: StringName = &"shot.keep"
const SKY: StringName = &"shot.sky"
const EYES_SHOT: StringName = &"shot.eyes"
const PROP_SHOT: StringName = &"shot.prop"
## Around a prop the frame has room for this many times its size; small ones
## are not shown larger than one of these stage units.
const PROP_ROOM: float = 1.7
const PROP_LEAST := Vector2(20.0, 14.0)
## What each shot of the script frames when it has a target.
const TARGET_KINDS: Dictionary[StringName, Kind] = {
	&"shot.close": Kind.CLOSE, &"shot.face": Kind.PORTRAIT, EYES_SHOT: Kind.EYES,
}
## Of a grown figure's head: width and height of the frame, stage units.
const PORTRAIT_FRAME := Vector2(24.0, 24.0)
## Closer than this and the eyes leave the frame.
const EYES_PUSH: float = 1.22
const EYES_FRAME := Vector2(9.5, 7.5)
## Nobody this much larger, being nearer, stands before whom a shot is about;
## only a wide one has room for a back at its edge.
const NEAREST_OTHER: float = 1.15
## Seen along the stage, those who stand in a line step this far aside.
const LANE: float = 25.0

## A head further from the feet than this has a place of its own in the shot.
const HEAD_BESIDE: float = 20.0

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
## func(prop_id: StringName) -> Rect2: where a prop is seen, in stage units.
var get_prop_view: Callable
var lens := StageLens.new()

var _kind: Kind = Kind.WIDE
## What a shot of a prop is about.
var _prop_id: StringName = &""
## Taken once, so that the shot does not breathe with the figure.
var _head: Vector2
var _cast: Array[StageActor] = []
## A place besides the cast to keep in the frame; NAN for none.
var _far_x: float = NAN
## Kept free beside everyone who is framed.
var _room: float = 0.0
var _is_held: bool = false
## A disaster of the scene can be seen from the side only.
var _is_side_only: bool = false
## The kind, the cast, the far x and the room of the shot `look_into` left.
var _before_face: Array = []
## Goes along with whoever it frames instead of waiting where they go.
var _is_following: bool = false
## Whom it went along with on the last frame, and where they were.
var _followed: StageActor
var _followed_x: float = 0.0
## Whom the lens looks at, and how far aside of them the others are.
var _subject: StageActor
var _lanes: Dictionary[StageActor, float] = {}


func _init(stage_camera: StageCamera) -> void:
	camera = stage_camera


func reset() -> void:
	_kind = Kind.WIDE
	_cast.clear()
	_is_held = false
	_is_side_only = false
	_subject = null
	_followed = null
	_go_plain()


## `new` stands for `old` from now on.
func replace(old: StageActor, new: StageActor) -> void:
	for cast: Array[StageActor] in [_cast] + ([_before_face[1]] if not _before_face.is_empty() else []):
		if cast.has(old):
			cast[cast.find(old)] = new
	if _subject == old:
		_subject = new
	if _followed == old:
		_followed = new
	if _lanes.has(old):
		_lanes[new] = _lanes[old]
		_lanes.erase(old)


## A camera cue of the script, with its angle and its move.
func film(cue: ScreenplayCue, target: StageActor, everyone: Array[StageActor]) -> void:
	if cue.id == &"shot.push" or cue.id == &"shot.shake":
		direct(cue.id, target, everyone)
		return
	var old_angle := lens.angle_id
	var old_way := lens.way
	var is_on_sky := camera.is_on_sky
	_go_plain()
	if cue.id == KEEP:
		_is_held = true
		if target != null:
			_frame(_kind, [target])
	else:
		direct(cue.id, target, everyone)
		if cue.id == PROP_SHOT:
			_frame(Kind.PROP, everyone)
			_prop_id = cue.prop_id
	if _cast.is_empty():
		_cast = everyone.duplicate()
	var angle_id := cue.angle_id
	if angle_id == &"":
		angle_id = &"angle.front" if cue.id == EYES_SHOT and target != null and not BeastCasting.fits(target.actor) else (old_angle if cue.id == KEEP else StageLens.SIDE_ANGLE)
	_subject = target if target != null else (_cast[0] if not _cast.is_empty() else null)
	if _is_side_only and StageLens.ANGLES.get(angle_id, {}).has("kind"):
		angle_id = StageLens.SIDE_ANGLE
	lens.look(angle_id, _subject.facing if _subject != null else 1.0)
	_share_lanes(target != null or _cast.size() == 1)
	camera.magnify = cue.zoom / lens.room
	camera.shift = cue.shift / 100.0
	camera.own_anchor = lens.anchor
	camera.is_on_sky = cue.id == SKY or (cue.id == KEEP and is_on_sky)
	_is_following = cue.move_id == StageCameraMove.FOLLOW or lens.is_along()
	_turn_cast()
	aim()
	if cue.is_cut or lens.angle_id != old_angle or (lens.is_along() and lens.way != old_way):
		camera.cut()
	var move := StageCameraMove.new(cue.move_id, cue.asked_seconds) if cue.move_id != &"" else null
	if move != null and _kind == Kind.EYES:
		move.stop_at(EYES_PUSH)
	camera.start_move(move)


## Back to the stage's side, for what can only be seen from there: a blow, a
## flying arrow. The shot was for the view that is gone, so it is let go.
func show_side() -> void:
	if lens.is_along():
		_return_to_side()


func _return_to_side() -> void:
	_go_plain()
	_is_held = false
	_turn_cast()
	aim()
	camera.cut()


# Before the camera looks for their eyes: those are elsewhere in a new view.
func _turn_cast() -> void:
	for actor: StageActor in _cast:
		if _is_there(actor):
			actor.puppet.view_aim = lens.get_aim(actor.facing)


## How far aside of the stage's line someone is seen.
func get_lane(actor: StageActor) -> float:
	# At a table they stay by it, looking past each other.
	const AT_TABLE: float = 0.7
	return _lanes.get(actor, 0.0) * lerpf(1.0, AT_TABLE, actor.puppet.get_share_at_table()) if lens.is_along() else 0.0


## Stands between the camera and whom a close shot is about, or behind it.
func is_in_the_way(actor: StageActor) -> bool:
	if not lens.is_along():
		return false
	var size := lens.get_size(actor.position.x)
	return size <= 0.0 or (_kind != Kind.WIDE and not _cast.has(actor) and size > NEAREST_OTHER)


## The same for a thing at `x`: a wide shot shows what is before them.
func hides(x: float) -> bool:
	return lens.is_along() and _kind != Kind.WIDE and _kind != Kind.PROP and lens.get_size(x) > NEAREST_OTHER


# From the side, without a move or anything else a cue has added.
func _go_plain() -> void:
	lens.look(StageLens.SIDE_ANGLE)
	camera.start_move(null)
	camera.magnify = 1.0
	camera.shift = Vector2.ZERO
	camera.own_anchor = -1.0
	camera.is_on_sky = false
	_is_following = false


# Whom it is about in the middle and the others beside, or all side by side.
func _share_lanes(has_middle: bool) -> void:
	_lanes.clear()
	if has_middle:
		if _subject != null:
			_lanes[_subject] = 0.0
		return
	for index: int in _cast.size():
		_lanes[_cast[index]] = (index - (_cast.size() - 1) / 2.0) * LANE * 1.2


# Whoever comes later gets the next free lane, by turns right and left.
func _give_lane(actor: StageActor) -> void:
	if _lanes.has(actor):
		return
	var taken := _lanes.values()
	var step := 1
	while true:
		for side: float in [1.0, -1.0]:
			var lane := side * step * LANE
			if not taken.any(func(other: float) -> bool: return absf(other - lane) < LANE * 0.8):
				_lanes[actor] = lane
				return
		step += 1


## A camera cue of the script, seen from the side and at rest.
func direct(shot_id: StringName, target: StageActor, everyone: Array[StageActor]) -> void:
	match shot_id:
		&"shot.auto":
			_go_plain()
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
	if shot_id == &"shot.wide" or shot_id == SKY:
		_frame(Kind.WIDE, everyone)
		if target != null:
			_cast = [target]
	elif TARGET_KINDS.has(shot_id) and target != null:
		_frame(TARGET_KINDS[shot_id], [target])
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
	if actor != _subject:
		show_side()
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


## Something happens to the whole place, which is painted from the side only:
## for the rest of the scene the camera stays there.
func show_place(everyone: Array[StageActor]) -> void:
	_is_side_only = true
	if not lens.is_flat():
		_return_to_side()
	if not _is_held:
		_frame(Kind.WIDE, everyone)


## Points the camera at the current shot. `everyone`: who is on stage, for
## the places they are seen at along it.
func aim(everyone: Array[StageActor] = []) -> void:
	if lens.is_along():
		_look_along(everyone)
	var spots: Array[float] = []
	var tall := FIGURE_TALL
	for actor: StageActor in _cast:
		if _is_there(actor):
			var size := lens.get_size(actor.position.x)
			var extra := (actor.puppet.get_extra_length() + _room) * size
			var x := _get_x(actor)
			spots.append_array([x - extra, x + extra] as Array[float])
			var head := actor.puppet.get_head_x()
			if absf(head) > extra + HEAD_BESIDE:
				spots.append(x + _get_ahead(actor) * head)
			tall = maxf(tall, FIGURE_TALL * actor.get_scale_factor() * size)
	if not spots.is_empty() and not is_nan(_far_x):
		spots.append(_far_x)
	_go_along()
	if _kind == Kind.PROP and _show_prop():
		return
	if spots.is_empty() or _kind == Kind.WIDE:
		var middle := 0.0 if spots.is_empty() else (float(spots.min()) + float(spots.max())) / 2.0
		camera.show_wide(middle, 0.0 if spots.is_empty() else tall * lens.figure_tall)
	elif _kind == Kind.HEAD:
		camera.show_close(_get_x(_cast[0]) + _get_ahead(_cast[0]) * _cast[0].puppet.get_head_x(), _head.x - _head.y * 0.5, _head.y / HEAD_TALL)
	elif _kind == Kind.CLOSE:
		camera.show_close(_get_x(_cast[0]) + _get_ahead(_cast[0]) * _cast[0].puppet.get_head_x(), _cast[0].get_head_y() * lens.figure_tall, _cast[0].get_frame_scale())
	elif _kind == Kind.FACE:
		var face := _cast[0]
		camera.show_close(_get_x(face) + _get_ahead(face) * FACE_AHEAD * face.get_scale_factor(), face.get_head_y() * lens.figure_tall, face.get_scale_factor() * FACE_SPAN)
	elif _kind == Kind.PORTRAIT or _kind == Kind.EYES:
		var head := _cast[0]
		var eyes := head.puppet.get_eyes()
		var frame := (PORTRAIT_FRAME if _kind == Kind.PORTRAIT else EYES_FRAME) * head.puppet.get_head_size()
		camera.show_spot(Vector2(_get_x(head) + eyes.x, eyes.y), frame)
	else:
		camera.show_group(spots, tall, tall * lens.figure_tall)


# False when it is not on the stage.
func _show_prop() -> bool:
	var view: Rect2 = get_prop_view.call(_prop_id)
	if not view.has_area():
		return false
	camera.show_spot(view.get_center(), (view.size * PROP_ROOM).max(PROP_LEAST))
	return true


# Everyone gets a place beside whom the lens looks at; of a row side by side
# the nearest one is looked at.
func _look_along(everyone: Array[StageActor]) -> void:
	for actor: StageActor in everyone:
		_give_lane(actor)
	if _lanes.get(_subject, 0.0) == 0.0 and _is_there(_subject):
		lens.eye_x = _subject.position.x
		return
	var nearest := INF
	for actor: StageActor in _cast:
		if _is_there(actor) and actor.position.x * lens.way < nearest:
			nearest = actor.position.x * lens.way
			lens.eye_x = actor.position.x


# Where in the picture someone stands, or will once they are there.
func _get_x(actor: StageActor) -> float:
	if lens.is_along():
		return get_lane(actor) * lens.get_size(actor.position.x)
	return actor.position.x if _goes_with(actor) else actor.get_mark_x()


func _get_ahead(actor: StageActor) -> float:
	return 0.0 if lens.is_along() else actor.facing


func _goes_with(actor: StageActor) -> bool:
	return (_is_following and not actor.is_walking_out()) or actor.is_travelling()


# The camera takes every step of whom it follows.
func _go_along() -> void:
	var follows: StageActor = null
	if not lens.is_along():
		for actor: StageActor in _cast:
			if _is_there(actor) and _goes_with(actor) and (follows == null or actor == _followed):
				follows = actor
	if follows != null and follows == _followed:
		camera.carry(follows.position.x - _followed_x)
	_followed = follows
	if follows != null:
		_followed_x = follows.position.x


static func _is_there(actor: StageActor) -> bool:
	return is_instance_valid(actor) and actor.visible and not actor.is_queued_for_deletion()


func _frame(kind: Kind, cast: Array[StageActor]) -> void:
	_kind = kind
	_far_x = NAN
	_room = 0.0
	_cast = cast.duplicate()
