class_name PanelGrip
extends Control
## Six dots to take a panel of the studio by; StudioDesk moves the panel.
## A double click asks for the first layout again.

signal reset_requested()

const DOT_RADIUS: float = 2.2
const DOT_GAP: float = 8.0
const SIZE := Vector2(28, 28)

var panel: String
var gesture := DragGesture.new()


func _init(panel_id: String) -> void:
	panel = panel_id
	custom_minimum_size = SIZE
	size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	mouse_default_cursor_shape = Control.CURSOR_MOVE
	tooltip_text = "STUDIO_MOVE_PANEL"


func _gui_input(event: InputEvent) -> void:
	gesture.feed(event)
	var button := event as InputEventMouseButton
	if button != null and button.double_click and button.button_index == MOUSE_BUTTON_LEFT:
		reset_requested.emit()


func _draw() -> void:
	var mesh := MeshCanvas.new()
	for column: int in 2:
		for row: int in 3:
			mesh.draw_circle(size / 2.0 + Vector2((column - 0.5) * DOT_GAP, (row - 1.0) * DOT_GAP), DOT_RADIUS, StudioTheme.TEXT_DIM)
	mesh.commit(get_canvas_item())
