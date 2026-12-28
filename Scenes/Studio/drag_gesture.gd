class_name DragGesture
extends RefCounted
## Tells a drag from a tap in the pointer events of one control, which gets
## them all until release. Used instead of Godot's own drag and drop, which
## asks the window for the mouse and is lost when a finger drags.
## [codeblock]
## func _gui_input(event: InputEvent) -> void:
##     _gesture.feed(event)
## [/codeblock]

signal begun()
## Positions are global, those of the window.
signal moved(to: Vector2)
signal dropped(at: Vector2)
## The release was never seen, or the system took the finger away.
signal cancelled()

const SLOP_PX: float = 8.0
const HOLD_SEC: float = 0.26

## In a list that scrolls: a finger must rest on the thing before it moves,
## else it scrolls. A mouse drags at once.
var needs_hold: bool = false

var _is_waiting: bool = false
## Raised with every press, so that an old timer does nothing.
var _press: int = 0
var _pressed_at := Vector2.INF
var _is_dragging: bool = false


## Forgets the press, as when its control is taken away.
func forget() -> void:
	_pressed_at = Vector2.INF
	_is_dragging = false
	_is_waiting = false
	_press += 1


func is_dragging() -> bool:
	return _is_dragging


func feed(event: InputEvent) -> void:
	var button := event as InputEventMouseButton
	if button != null and button.button_index == MOUSE_BUTTON_LEFT:
		var was_dragging := _is_dragging
		_pressed_at = button.global_position if button.pressed else Vector2.INF
		_is_dragging = false
		_press += 1
		_is_waiting = false
		if button.pressed and needs_hold and button.device == InputEvent.DEVICE_ID_EMULATION:
			_wait_for_hold(button.global_position)
		if was_dragging and button.canceled:
			cancelled.emit()
		elif was_dragging:
			dropped.emit(button.global_position)
		return
	var motion := event as InputEventMouseMotion
	if motion == null or _pressed_at == Vector2.INF:
		return
	if not motion.button_mask & MOUSE_BUTTON_MASK_LEFT:
		_pressed_at = Vector2.INF
		if _is_dragging:
			_is_dragging = false
			cancelled.emit()
		return
	if _is_waiting:
		if _pressed_at.distance_to(motion.global_position) > SLOP_PX:
			forget()
		return
	if not _is_dragging and _pressed_at.distance_to(motion.global_position) > SLOP_PX:
		_is_dragging = true
		begun.emit()
	if _is_dragging:
		moved.emit(motion.global_position)


func _wait_for_hold(at: Vector2) -> void:
	_is_waiting = true
	var press := _press
	await (Engine.get_main_loop() as SceneTree).create_timer(HOLD_SEC).timeout
	if press != _press or not _is_waiting:
		return
	_is_waiting = false
	_is_dragging = true
	begun.emit()
	moved.emit(at)
