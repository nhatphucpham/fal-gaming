class_name StageHands
extends Control
## What a hand does on the picture: a tap picks a character or plays, a
## character is dragged along the ground, and what comes from the library is
## dropped in. Beside a character the hand moves a picture larger than its
## place. It lies
## over the stage, which it moves only while dragging; what comes of it is
## the studio's to write.

## Before anything is made of a press: now it matters who stands where.
signal touched()
## `actor_name` is "" beside everybody.
signal tapped(actor_name: String)
signal drag_begun(actor_name: String)
## Where the one held is now.
signal actor_moved(x: float)
signal actor_put(actor_name: String, x: float)
signal picture_dragged(by: Vector2)
## A turn of the wheel, up is 1.
signal wheel_turned(by: int, at: Vector2)

const MARK_SIZE := Vector2(46, 9)

## False while there is no film to touch.
var is_enabled: bool = false

var _picture: StagePicture
var _stage: StageView
var _pressed_at := Vector2.INF
var _last_at := Vector2.ZERO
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
	elif button != null and button.pressed and button.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
		wheel_turned.emit(1 if button.button_index == MOUSE_BUTTON_WHEEL_UP else -1, button.position)
		accept_event()
	elif event is InputEventMouseMotion:
		_move((event as InputEventMouseMotion).position)


## Shows where one dragged from the library would stand; `at` is global.
func hover(at: Vector2) -> void:
	if _is_on_picture(at):
		_stage.show_side()
	_show_mark(_get_x(at - global_position) if _is_on_picture(at) else NAN)


## Takes the mark away again. Returns where on the ground one let go at `at`
## stands, NAN beside the picture.
func drop(at: Vector2) -> float:
	_show_mark(NAN)
	return _get_x(at - global_position) if _is_on_picture(at) else NAN


## Whoever stands at a global point; "" for nobody.
func find_actor(at: Vector2) -> String:
	return _stage.find_actor_at(at - global_position - _picture.position) if _is_on_picture(at) else ""


## Lets go of whoever is held, back where they were.
func cancel() -> void:
	if _is_dragging and _held != "" and _stage.has_actor(_held):
		_stage.hold_actor(_held, _from_x)
	let_go()


func _press(at: Vector2) -> void:
	_pressed_at = at
	_last_at = at
	if is_enabled:
		touched.emit()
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
		if _is_dragging or _pressed_at.distance_to(at) > DragGesture.SLOP_PX:
			_is_dragging = true
			picture_dragged.emit(at - _last_at)
			_last_at = at
		return
	if not _stage.has_actor(_held):
		# The scene changed under the finger.
		let_go()
		return
	if not _is_dragging and _pressed_at.distance_to(at) > DragGesture.SLOP_PX:
		_is_dragging = true
		drag_begun.emit(_held)
		# They walked on between the press and now.
		_from_x = _stage.get_actor_x(_held)
	if _is_dragging:
		# Not out of the picture, where they could not be taken hold of again.
		at.x = clampf(at.x, _picture.position.x, _picture.position.x + _picture.size.x)
		var middle := _stage.timeline.get_origin(_stage.time)
		var x := clampf(_get_x(at) + _grip_x, middle - ScreenplayParser.MAX_PLACE_X, middle + ScreenplayParser.MAX_PLACE_X)
		_stage.hold_actor(_held, x)
		_show_mark(x)
		actor_moved.emit(x)


func _release() -> void:
	var was_pressed := _pressed_at != Vector2.INF
	var actor_name := _held
	var was_dragging := _is_dragging
	let_go()
	if was_dragging and actor_name != "" and _stage.has_actor(actor_name):
		actor_put.emit(actor_name, _stage.get_actor_x(actor_name))
	elif was_pressed and not was_dragging:
		tapped.emit(actor_name)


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
