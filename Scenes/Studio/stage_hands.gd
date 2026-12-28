class_name StageHands
extends Control
## What a hand does on the picture: a tap plays or pauses, a character is
## dragged along the ground, and one from the cast is dropped in. It lies
## over the stage, which it moves only while dragging; what comes of it is
## the studio's to write.

signal tapped()
signal drag_begun()
signal actor_put(actor_name: String, x: float)

const MARK_SIZE := Vector2(46, 9)

## False while there is no film to touch.
var is_enabled: bool = false

var _picture: StagePicture
var _stage: StageView
var _pressed_at := Vector2.INF
## Who is held, "" for nobody, and how far beside the finger they stand.
var _held: String = ""
var _grip_x: float = 0.0
var _from_x: float = 0.0
var _is_dragging: bool = false
## Where the mark on the ground is; NAN for none.
var _mark_x: float = NAN


func _init(picture: StagePicture) -> void:
	_picture = picture
	_stage = picture.stage
	set_anchors_preset(Control.PRESET_FULL_RECT)


func _gui_input(event: InputEvent) -> void:
	var button := event as InputEventMouseButton
	if button != null and button.button_index == MOUSE_BUTTON_LEFT:
		if button.canceled:
			cancel()
		elif button.pressed:
			_press(button.position)
		else:
			_release()
		accept_event()
	elif event is InputEventMouseMotion:
		_move((event as InputEventMouseMotion).position)


## Shows where one dragged from the cast would stand; `at` is global.
func hover(at: Vector2) -> void:
	if _is_on_picture(at):
		_stage.show_side()
	_show_mark(_get_x(at - global_position) if _is_on_picture(at) else NAN)


## Lets one dragged from the cast go; beside the picture nothing happens.
func drop(actor_name: String, at: Vector2) -> void:
	_show_mark(NAN)
	if _is_on_picture(at):
		actor_put.emit(actor_name, _get_x(at - global_position))


## Lets go of whoever is held, back where they were.
func cancel() -> void:
	if _is_dragging and _stage.has_actor(_held):
		_stage.hold_actor(_held, _from_x)
	let_go()


func _press(at: Vector2) -> void:
	_pressed_at = at
	_held = _stage.find_actor_at(at - _picture.position) if is_enabled else ""
	if _held != "":
		_from_x = _stage.get_actor_x(_held)
		_grip_x = _from_x - _get_x(at)


func _move(at: Vector2) -> void:
	if _pressed_at == Vector2.INF:
		var is_over := is_enabled and not _stage.is_playing and _stage.find_actor_at(at - _picture.position) != ""
		mouse_default_cursor_shape = Control.CURSOR_DRAG if is_over else Control.CURSOR_ARROW
		return
	if _held == "":
		return
	if not _stage.has_actor(_held):
		# The scene changed under the finger.
		let_go()
		return
	if not _is_dragging and _pressed_at.distance_to(at) > DragGesture.SLOP_PX:
		_is_dragging = true
		drag_begun.emit()
		# They walked on between the press and now.
		_from_x = _stage.get_actor_x(_held)
	if _is_dragging:
		# Not out of the picture, where they could not be taken hold of again.
		at.x = clampf(at.x, _picture.position.x, _picture.position.x + _picture.size.x)
		var middle := _stage.timeline.get_origin(_stage.time)
		var x := clampf(_get_x(at) + _grip_x, middle - ScreenplayParser.MAX_PLACE_X, middle + ScreenplayParser.MAX_PLACE_X)
		_stage.hold_actor(_held, x)
		_show_mark(x)


func _release() -> void:
	var was_pressed := _pressed_at != Vector2.INF
	var actor_name := _held
	var was_dragging := _is_dragging
	let_go()
	if was_dragging and _stage.has_actor(actor_name):
		actor_put.emit(actor_name, _stage.get_actor_x(actor_name))
	elif was_pressed and not was_dragging:
		tapped.emit()


## Forgets who is held, as when another film comes under the hand.
func let_go() -> void:
	_pressed_at = Vector2.INF
	_held = ""
	_is_dragging = false
	_show_mark(NAN)


func _is_on_picture(at: Vector2) -> bool:
	return is_enabled and _picture.get_global_rect().has_point(at)


func _get_x(at: Vector2) -> float:
	return _stage.get_ground_x(at - _picture.position)


func _show_mark(x: float) -> void:
	if x != _mark_x and not (is_nan(x) and is_nan(_mark_x)):
		_mark_x = x
		queue_redraw()


func _draw() -> void:
	if is_nan(_mark_x):
		return
	var feet := _picture.position + _stage.get_ground_point(_mark_x)
	draw_set_transform(feet, 0.0, Vector2(1.0, MARK_SIZE.y / MARK_SIZE.x))
	draw_arc(Vector2.ZERO, MARK_SIZE.x, 0.0, TAU, 40, StudioTheme.LAMP, 5.0)
	draw_set_transform(Vector2.ZERO)
	draw_line(feet + Vector2(0, MARK_SIZE.y), feet + Vector2(0, MARK_SIZE.y + 22.0), StudioTheme.LAMP, 3.0)
