class_name CharacterCard
extends PressButton
## A character to pick: its figure, painted once, over its name.

const CARD_SIZE := Vector2(156, 196)
const WIDE_SIZE := Vector2(212, 196)
const NAME_HEIGHT: float = 50.0
const FIGURE_SCALE: float = 1.85
## Bigger ones are shown smaller, to fit.
const TALL_SCALE: float = 1.05
const WIDE_FIGURE_SCALE: float = 1.4
## Small animals are shown up to this much larger than beside a person.
const WIDE_STATURES := Vector2(0.5, 1.4)


func _init(actor: ScreenplayActor, is_chosen: bool, action: Callable, is_wide: bool = false) -> void:
	custom_minimum_size = WIDE_SIZE if is_wide else CARD_SIZE
	focus_mode = Control.FOCUS_NONE
	# So that a drag begun on the card scrolls the page.
	mouse_filter = Control.MOUSE_FILTER_PASS
	clip_contents = true
	theme_type_variation = &"PrimaryButton" if is_chosen else &"FieldButton"
	auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	tooltip_text = actor.name
	pressed.connect(func() -> void: action.call())
	_add_figure(actor, is_wide)
	_add_name(actor.name)


func _add_figure(actor: ScreenplayActor, is_wide: bool) -> void:
	var figure := StageActor.new(actor, func() -> float: return 0.0)
	figure.place(0.0, 1.0)
	var stature := figure.get_scale_factor()
	figure.scale = Vector2.ONE * (WIDE_FIGURE_SCALE / clampf(stature, WIDE_STATURES.x, WIDE_STATURES.y) if is_wide else FIGURE_SCALE / maxf(stature / TALL_SCALE, 1.0))
	figure.position = Vector2(custom_minimum_size.x / 2.0, custom_minimum_size.y - NAME_HEIGHT)
	add_child(figure)
	figure.puppet.advance(0.0, 0.0)
	# Stands still from here on.
	figure.process_mode = Node.PROCESS_MODE_DISABLED


func _add_name(text: String) -> void:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override(&"font_size", StudioTheme.SMALL_FONT_SIZE)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	label.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	label.offset_top = -NAME_HEIGHT + 10.0
	label.offset_left = 6.0
	label.offset_right = -6.0
	add_child(label)
