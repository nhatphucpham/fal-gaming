class_name StudioKit
extends RefCounted
## The parts the studio's pages are built of: buttons that let a finger
## scroll past them, labels, rows and the colour of each kind of step.
## Texts that come from a script are never translated.

const ROW_HEIGHT: float = 64.0
const GAP: int = 10
const BAR_HEIGHT: float = 18.0
const KIND_COLORS: Dictionary[StringName, Color] = {
	ScreenplayCue.SAY: StudioTheme.VOICE, ScreenplayCue.NARRATE: StudioTheme.VOICE, ScreenplayCue.ACT: StudioTheme.ACTING, ScreenplayCue.CROWD: StudioTheme.ACTING, ScreenplayCue.PROP: StudioTheme.ACTING, ScreenplayCue.CAMERA: StudioTheme.PICTURE,
	ScreenplayCue.EFFECT: StudioTheme.PICTURE, ScreenplayCue.CARD: StudioTheme.PICTURE, ScreenplayCue.SOUND: StudioTheme.SOUND, ScreenplayCue.MUSIC: StudioTheme.SOUND, ScreenplayCue.AMBIENCE: StudioTheme.SOUND,
	ScreenplayCue.WAIT: StudioTheme.TEXT_DIM,
}
const STRIP_PX: int = 6

static var _step_boxes: Dictionary[Color, Dictionary] = {}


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


## Gives a button one of StudioIcons, before its text or, for a button that
## leads on, after it.
static func set_icon(button: Button, icon_id: StringName, is_after_text: bool = false) -> void:
	button.icon = StudioIcons.get_icon(icon_id)
	button.icon_alignment = HORIZONTAL_ALIGNMENT_RIGHT if is_after_text else (HORIZONTAL_ALIGNMENT_CENTER if button.text == "" else HORIZONTAL_ALIGNMENT_LEFT)


static func make_icon_text_button(icon_id: StringName, text: String, action: Callable, width: float = 0.0) -> PressButton:
	var button := make_button(text, action, width)
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	set_icon(button, icon_id)
	return button


## A tool: only an icon on a button's ground; `hint` says in words what it
## does, `width` 0 fills the row.
static func make_tool_button(icon_id: StringName, hint: String, action: Callable, width: float = 0.0) -> PressButton:
	var button := make_icon_button(icon_id, hint, action, width)
	button.theme_type_variation = &""
	return button


## A tool without a ground until touched; `hint` says in words what it does.
static func make_icon_button(icon_id: StringName, hint: String, action: Callable, width: float = ROW_HEIGHT) -> PressButton:
	var button := make_button("", action, width)
	button.theme_type_variation = &"QuietButton"
	button.tooltip_text = hint
	set_icon(button, icon_id)
	return button


## A field's value: written on the left, with a mark that it opens.
static func make_field_button(text: String, action: Callable) -> PressButton:
	var button := make_button(text, action, 0.0, true)
	button.theme_type_variation = &"FieldButton"
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	set_icon(button, &"more", true)
	return button


## One of a few choices, the present one lit.
static func make_chip(text: String, is_chosen: bool, action: Callable, width: float = 100.0) -> PressButton:
	var button := make_button(text, action, width, true)
	button.theme_type_variation = &"ChosenChip" if is_chosen else &"ChipButton"
	return button


## A step of a scene: its line, wrapped, with a strip in its kind's colour.
static func make_step_button(text: String, color: Color, action: Callable) -> PressButton:
	var button := make_button(text, action, 0.0, true)
	button.theme_type_variation = &"StepButton"
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	set_step_color(button, color)
	return button


static func set_step_color(button: Button, color: Color) -> void:
	if not _step_boxes.has(color):
		_step_boxes[color] = {
			&"normal": _make_step_box(StudioTheme.PANEL, color), &"hover": _make_step_box(StudioTheme.PANEL.darkened(0.04), color),
			&"pressed": _make_step_box(StudioTheme.RAISED, color), &"hover_pressed": _make_step_box(StudioTheme.RAISED, color),
		}
	for state: StringName in _step_boxes[color]:
		button.add_theme_stylebox_override(state, _step_boxes[color][state])


static func _make_step_box(fill: Color, strip: Color) -> StyleBoxFlat:
	var box := StudioTheme.make_box(fill, 8)
	box.border_width_left = STRIP_PX
	box.border_color = strip
	return box


## A narrow button that moves its row up (-1) or down (1).
static func make_arrow(direction: int, is_enabled: bool, action: Callable) -> PressButton:
	var button := make_icon_button(&"up" if direction < 0 else &"down", "STUDIO_MOVE_UP" if direction < 0 else "STUDIO_MOVE_DOWN", action, 52.0)
	button.disabled = not is_enabled
	return button


## Yes or no, as a sliding switch with its name.
static func make_switch(text: String, is_on: bool, action: Callable) -> CheckButton:
	var button := CheckButton.new()
	button.text = text
	button.button_pressed = is_on
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_filter = Control.MOUSE_FILTER_PASS
	button.custom_minimum_size.y = ROW_HEIGHT
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.toggled.connect(action)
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


## How far something is, from 0 to 1.
static func make_bar(color: Color) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.max_value = 1.0
	bar.step = 0.001
	bar.show_percentage = false
	bar.custom_minimum_size.y = BAR_HEIGHT
	bar.add_theme_stylebox_override(&"background", StudioTheme.make_box(StudioTheme.PANEL, 9))
	bar.add_theme_stylebox_override(&"fill", StudioTheme.make_box(color, 9))
	return bar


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


## Children beside each other, and below where the row is full.
static func make_flow(gap: int = GAP) -> HFlowContainer:
	var flow := HFlowContainer.new()
	flow.add_theme_constant_override(&"h_separation", gap)
	flow.add_theme_constant_override(&"v_separation", gap)
	return flow


## Shows a window that may be minimized or behind others.
static func bring_up(window: Window) -> void:
	if window.mode == Window.MODE_MINIMIZED:
		window.mode = Window.MODE_WINDOWED
	window.grab_focus()


static func is_tap(event: InputEvent) -> bool:
	var button := event as InputEventMouseButton
	return button != null and button.pressed and button.button_index == MOUSE_BUTTON_LEFT


## Takes every child out at once, so that what is put in its place is laid
## out in the same frame and the page does not jump.
static func empty(parent: Node) -> void:
	for child: Node in parent.get_children():
		parent.remove_child(child)
		child.queue_free()
