class_name StudioTheme
extends RefCounted
## The look of the studio: a bright room, pale cool grounds with white
## things to press and petrol ink, one tungsten-yellow lamp for what to press
## next, and a tally red for filming only. Tracks of the timeline have a
## colour each. Flat shapes, no outlines.
## Buttons: the default, `PrimaryButton`, `QuietButton` (no ground until
## touched), `PlayButton`, `ChipButton`, `ChosenChip`, `PartButton` and
## `ChosenPart` (a few in one row), `FieldButton` and `StepButton`;
## labels: `TitleLabel`, `DimLabel`, `ProblemLabel`.

const GROUND := Color("e8eff0")
const PANEL := Color("ffffff")
const RAISED := Color("d0dfe2")
const LINE := Color("a9bfc4")
const TEXT := Color("16252a")
const TEXT_DIM := Color("4f676d")
const LAMP := Color("ffc857")
const ON_LAMP := Color("2b2107")
const TALLY := Color("dc3d2a")
## Words about what is wrong: the lamp is too pale to read.
const ALERT := Color("ad3418")
## Lines to compare a moment with the ruler, unlike any block they cross.
const GUIDE := Color("6a3fc0")

const VOICE := Color("f2ac1e")
const ACTING := Color("2bab88")
const PICTURE := Color("4a8de0")
const SOUND := Color("dc5f8b")

const MEDIUM: Font = preload("res://Assets/Fonts/be_vietnam_pro_medium.ttf")
const BOLD: Font = preload("res://Assets/Fonts/be_vietnam_pro_bold.ttf")

const FONT_SIZE: int = 21
const SMALL_FONT_SIZE: int = 18
const TITLE_FONT_SIZE: int = 26
const RADIUS: int = 12

static var _theme: Theme


## The one Theme every page of the studio shares.
static func create() -> Theme:
	if _theme != null:
		return _theme
	_theme = Theme.new()
	_theme.default_font = MEDIUM
	_theme.default_font_size = FONT_SIZE
	_theme.set_color(&"font_color", &"Label", TEXT)
	_add_label(&"TitleLabel", TEXT, TITLE_FONT_SIZE, BOLD)
	_add_label(&"DimLabel", TEXT_DIM, SMALL_FONT_SIZE, MEDIUM)
	_add_label(&"ProblemLabel", ALERT, SMALL_FONT_SIZE, MEDIUM)
	_add_button(&"Button", RAISED, TEXT)
	_add_button(&"PrimaryButton", LAMP, ON_LAMP)
	_theme.set_font(&"font", &"PrimaryButton", BOLD)
	_add_button(&"PlayButton", LAMP, ON_LAMP, 40)
	_add_button(&"QuietButton", Color(RAISED, 0.0), TEXT)
	_add_button(&"FieldButton", PANEL, TEXT)
	_add_button(&"StepButton", PANEL, TEXT)
	_theme.set_font_size(&"font_size", &"StepButton", 20)
	_add_button(&"ChipButton", RAISED, TEXT, 38, 24)
	_add_button(&"ChosenChip", LAMP, ON_LAMP, 38, 24)
	_theme.set_font(&"font", &"ChosenChip", BOLD)
	_add_button(&"PartButton", RAISED, TEXT, RADIUS, 6)
	_add_button(&"ChosenPart", LAMP, ON_LAMP, RADIUS, 6)
	_add_switch()
	_add_scroll_bars()
	_add_text_box()
	_add_slider()
	_theme.set_stylebox(&"panel", &"TooltipPanel", make_box(TEXT, 8, 12, 6))
	_theme.set_color(&"font_color", &"TooltipLabel", PANEL)
	_theme.set_font_size(&"font_size", &"TooltipLabel", SMALL_FONT_SIZE)
	return _theme


## A flat rounded box.
static func make_box(fill: Color, radius: int = RADIUS, side_margin: int = 18, end_margin: int = 10) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.set_corner_radius_all(radius)
	box.content_margin_left = side_margin
	box.content_margin_right = side_margin
	box.content_margin_top = end_margin
	box.content_margin_bottom = end_margin
	return box


## For what must look the same as in the finished film: the engine's font.
static func make_film_theme() -> Theme:
	var theme := Theme.new()
	theme.default_font = ThemeDB.fallback_font
	return theme


static func _add_label(type: StringName, color: Color, font_size: int, font: Font) -> void:
	_theme.set_type_variation(type, &"Label")
	_theme.set_color(&"font_color", type, color)
	_theme.set_font_size(&"font_size", type, font_size)
	_theme.set_font(&"font", type, font)


static func _add_button(type: StringName, fill: Color, text: Color, radius: int = RADIUS, side_margin: int = 18) -> void:
	if type != &"Button":
		_theme.set_type_variation(type, &"Button")
	var is_bare := fill.a == 0.0
	var boxes: Dictionary[StringName, StyleBox] = {
		&"normal": _make_bare_box(side_margin) if is_bare else make_box(fill, radius, side_margin), &"focus": StyleBoxEmpty.new(),
		&"disabled": _make_bare_box(side_margin) if is_bare else make_box(fill.lerp(GROUND, 0.6), radius, side_margin),
		&"hover": make_box(PANEL if is_bare else fill.darkened(0.05), radius, side_margin),
	}
	var pressed := make_box(RAISED if is_bare else fill.darkened(0.14), radius, side_margin)
	boxes[&"pressed"] = pressed
	boxes[&"hover_pressed"] = pressed
	for state: StringName in boxes:
		_theme.set_stylebox(state, type, boxes[state])
	for state: String in ["normal", "hover", "pressed", "hover_pressed", "focus"]:
		_theme.set_color("font_color" if state == "normal" else "font_%s_color" % state, type, text)
		_theme.set_color("icon_%s_color" % state, type, text)
	var faded := Color(TEXT_DIM, 0.45)
	_theme.set_color(&"font_disabled_color", type, faded)
	_theme.set_color(&"icon_disabled_color", type, faded)
	_theme.set_constant(&"h_separation", type, 12)


# Nothing to draw, not a clear box: each box is a draw call.
static func _make_bare_box(side_margin: int) -> StyleBoxEmpty:
	var box := StyleBoxEmpty.new()
	box.content_margin_left = side_margin
	box.content_margin_right = side_margin
	box.content_margin_top = 10
	box.content_margin_bottom = 10
	return box


static func _add_switch() -> void:
	var on := StudioIcons.make_switch(LAMP, ON_LAMP, true)
	var off := StudioIcons.make_switch(RAISED, TEXT_DIM, false)
	for state: StringName in [&"checked", &"checked_disabled"]:
		_theme.set_icon(state, &"CheckButton", on)
	for state: StringName in [&"unchecked", &"unchecked_disabled"]:
		_theme.set_icon(state, &"CheckButton", off)
	for state: StringName in [&"normal", &"hover", &"pressed", &"hover_pressed", &"disabled"]:
		_theme.set_stylebox(state, &"CheckButton", make_box(PANEL))
	_theme.set_stylebox(&"focus", &"CheckButton", StyleBoxEmpty.new())
	for state: StringName in [&"font_color", &"font_hover_color", &"font_pressed_color", &"font_hover_pressed_color"]:
		_theme.set_color(state, &"CheckButton", TEXT)


static func _add_scroll_bars() -> void:
	for type: StringName in [&"VScrollBar", &"HScrollBar"]:
		_theme.set_stylebox(&"scroll", type, make_box(Color(PANEL, 0.0), 4, 4, 4))
		_theme.set_stylebox(&"grabber", type, make_box(LINE, 4, 4, 4))
		_theme.set_stylebox(&"grabber_highlight", type, make_box(LINE.darkened(0.15), 4, 4, 4))
		_theme.set_stylebox(&"grabber_pressed", type, make_box(TEXT_DIM, 4, 4, 4))


static func _add_text_box() -> void:
	_theme.set_stylebox(&"normal", &"TextEdit", make_box(PANEL))
	_theme.set_stylebox(&"focus", &"TextEdit", StyleBoxEmpty.new())
	_theme.set_color(&"font_color", &"TextEdit", TEXT)
	_theme.set_color(&"caret_color", &"TextEdit", TEXT)
	_theme.set_color(&"selection_color", &"TextEdit", LINE)
	_theme.set_color(&"font_placeholder_color", &"TextEdit", TEXT_DIM)
	for state: StringName in [&"normal", &"read_only"]:
		_theme.set_stylebox(state, &"LineEdit", make_box(GROUND, RADIUS, 14, 6))
	_theme.set_stylebox(&"focus", &"LineEdit", StyleBoxEmpty.new())
	# On a page, which has the colour a field has on a panel.
	_theme.set_type_variation(&"SheetField", &"LineEdit")
	_theme.set_stylebox(&"normal", &"SheetField", make_box(PANEL, RADIUS, 14, 6))
	_theme.set_color(&"font_color", &"LineEdit", TEXT)
	_theme.set_color(&"font_placeholder_color", &"LineEdit", TEXT_DIM)
	_theme.set_color(&"caret_color", &"LineEdit", TEXT)
	_theme.set_color(&"selection_color", &"LineEdit", LINE)
	_theme.set_color(&"clear_button_color", &"LineEdit", TEXT_DIM)


static func _add_slider() -> void:
	_theme.set_stylebox(&"slider", &"HSlider", make_box(RAISED, 4, 0, 4))
	_theme.set_stylebox(&"grabber_area", &"HSlider", make_box(LAMP, 4, 0, 4))
	_theme.set_stylebox(&"grabber_area_highlight", &"HSlider", make_box(LAMP, 4, 0, 4))
	for state: StringName in [&"grabber", &"grabber_highlight", &"grabber_disabled"]:
		_theme.set_icon(state, &"HSlider", StudioIcons.make_knob(LAMP, ON_LAMP))
