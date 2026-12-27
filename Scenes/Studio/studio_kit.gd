class_name StudioKit
extends RefCounted
## The parts the studio's pages are built of: buttons that let a finger
## scroll past them, labels, rows and the colour of each kind of step.
## Texts that come from a script are never translated.

const ROW_HEIGHT: float = 76.0
const GAP: int = 10
const KIND_COLORS: Dictionary[StringName, Color] = {
	ScreenplayCue.SAY: Palette.GOLD, ScreenplayCue.NARRATE: Palette.PAPER_DARK, ScreenplayCue.ACT: Palette.JADE_LIGHT, ScreenplayCue.CAMERA: Palette.STEEL,
	ScreenplayCue.EFFECT: Color("c78bff"), ScreenplayCue.SOUND: Palette.QI, ScreenplayCue.MUSIC: Palette.QI_GLOW, ScreenplayCue.CARD: Palette.CREAM, ScreenplayCue.WAIT: Palette.TEXT_DIM,
}

static var _step_boxes: Dictionary[Color, StyleBoxFlat] = {}


## A button; `width` 0 fills the row.
static func make_button(text: String, action: Callable, width: float = 0.0, is_script_text: bool = false) -> PressButton:
	var button := PressButton.new()
	button.text = text
	button.focus_mode = Control.FOCUS_NONE
	# So that a drag begun on the button scrolls the page.
	button.mouse_filter = Control.MOUSE_FILTER_PASS
	button.custom_minimum_size = Vector2(width, ROW_HEIGHT)
	if width <= 0.0:
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if is_script_text:
		button.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	button.pressed.connect(func() -> void: action.call())
	return button


## A step of a scene: its line, wrapped, with a strip in its kind's colour.
static func make_step_button(text: String, color: Color, action: Callable) -> PressButton:
	var button := make_button(text, action, 0.0, true)
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button.add_theme_font_size_override(&"font_size", 24)
	if not _step_boxes.has(color):
		var box := GameTheme.make_panel(Palette.PANEL, 12, 3)
		box.border_width_left = 10
		box.border_color = color.darkened(0.15)
		box.border_width_top = 0
		box.border_width_right = 0
		box.border_width_bottom = 0
		_step_boxes[color] = box
	for state: StringName in [&"normal", &"hover", &"pressed", &"hover_pressed"]:
		button.add_theme_stylebox_override(state, _step_boxes[color])
	return button


## A small button with a triangle, pointing up (-1) or down (1).
static func make_arrow(direction: int, is_enabled: bool, action: Callable) -> PressButton:
	var button := make_button("", action, 60.0)
	button.disabled = not is_enabled
	button.draw.connect(func() -> void:
		var middle := button.size / 2.0
		var tip := Vector2(0, 11.0 * direction)
		var color := Palette.TEXT if is_enabled else Color(Palette.TEXT_DIM, 0.25)
		button.draw_colored_polygon(PackedVector2Array([middle + tip, middle + Vector2(13, 0) - tip * 0.7, middle - Vector2(13, 0) - tip * 0.7]), color))
	return button


static func make_label(text: String, style: StringName = &"DimLabel", is_script_text: bool = false) -> Label:
	var label := Label.new()
	label.text = text
	label.theme_type_variation = style
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if is_script_text:
		label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	return label


static func make_row(children: Array[Control]) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", GAP)
	for child: Control in children:
		row.add_child(child)
	return row


static func make_rows() -> VBoxContainer:
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override(&"separation", GAP)
	rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return rows


## Takes every child out at once, so that what is put in its place is laid
## out in the same frame and the page does not jump.
static func empty(parent: Node) -> void:
	for child: Node in parent.get_children():
		parent.remove_child(child)
		child.queue_free()
