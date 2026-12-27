class_name DeskSplitter
extends Control
## The edge between a panel and the picture: dragged, it says how far.

signal pressed()
## `by`: pixels moved since it was pressed.
signal dragged(by: Vector2)
signal released()

const THICKNESS: float = 10.0
const MARK_LENGTH: float = 44.0
## Around the edge, for a finger.
const REACH: float = 12.0

## Lies between two things side by side, and moves left and right.
var _is_upright: bool
var _pressed_at := Vector2.INF


func _init(is_upright: bool) -> void:
	_is_upright = is_upright
	custom_minimum_size = Vector2(THICKNESS, 0) if is_upright else Vector2(0, THICKNESS)
	mouse_default_cursor_shape = Control.CURSOR_HSIZE if is_upright else Control.CURSOR_VSIZE
	tooltip_text = "STUDIO_RESIZE_PANEL"


func _has_point(point: Vector2) -> bool:
	return Rect2(Vector2.ZERO, size).grow(REACH).has_point(point)


func _gui_input(event: InputEvent) -> void:
	var motion := event as InputEventMouseMotion
	if motion != null and motion.button_mask & MOUSE_BUTTON_MASK_LEFT and _pressed_at != Vector2.INF:
		dragged.emit(motion.global_position - _pressed_at)
	var button := event as InputEventMouseButton
	if button != null and button.button_index == MOUSE_BUTTON_LEFT:
		_pressed_at = button.global_position if button.pressed else Vector2.INF
		if button.pressed:
			pressed.emit()
		else:
			released.emit()


func _draw() -> void:
	var long := Vector2(4, MARK_LENGTH) if _is_upright else Vector2(MARK_LENGTH, 4)
	draw_rect(Rect2((size - long) / 2.0, long), StudioTheme.LINE)
