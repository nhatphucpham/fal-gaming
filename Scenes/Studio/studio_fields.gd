class_name StudioFields
extends VBoxContainer
## Rows to choose or write one thing each, for the studio's forms and, laid
## out narrow, for the panel beside the picture: there the name stands above
## the field and the choices open below it instead of on a page.
## Subclasses fill `_add_fields`.
## [codeblock]
## var fields := StudioFields.new()
## fields.page_requested.connect(add_child)
## fields.add_text("STUDIO_NAME", actor.name, func(text: String) -> void: actor.name = text)
## [/codeblock]

## Something was chosen or written; the fields want to be filled again.
signal changed()
## A page to be laid over everything.
signal page_requested(page: Control)

const LABEL_WIDTH: float = 210.0
const SECONDS: Array[float] = [0.5, 1.0, 1.5, 2.0, 3.0, 4.0, 5.0, 8.0]
const CHIP_HEIGHT: float = 52.0
## So few choices are all shown at once in a narrow panel.
const FEW: int = 6
const TEXT_MIN_HEIGHT: float = 56.0

var words := ScreenplayVocabulary.load_default()
var is_narrow: bool = false

## The field whose choices are open in a narrow panel.
var _open_label: String = ""
var _seconds: Dictionary[String, Variant] = {}


func _init() -> void:
	add_theme_constant_override(&"separation", StudioKit.GAP)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for seconds: float in SECONDS:
		_seconds["%s giây" % String.num(seconds, 1)] = seconds


## Builds the fields anew.
func fill() -> void:
	StudioKit.empty(self)
	_add_fields()


func _add_fields() -> void:
	pass


# A form fills its fields itself. They go first: what no longer fits the
# choice is let go of while they are built.
func _fill_changed() -> void:
	fill()
	changed.emit()


## A field that opens the choices; `apply` gets the value.
func add_choice(label: String, groups: Array[ChoiceSheet.Group], value: Variant, apply: Callable) -> void:
	var choose := func(picked: Variant) -> void:
		_open_label = ""
		apply.call(picked)
		if is_narrow:
			# Once the choice has finished its own press.
			_fill_changed.call_deferred()
		else:
			changed.emit()
	if is_narrow and _count(groups) <= FEW:
		add_child(StudioKit.make_label(label))
		_add_chips(groups, value, choose)
		return
	var shown := StudioChoices.find_phrase(groups, value)
	var button := StudioKit.make_field_button(shown if shown != "" else str(value), func() -> void:
		if is_narrow:
			_open_label = label if _open_label != label else ""
			# Once the button has finished its own press.
			fill.call_deferred()
			return
		var sheet := ChoiceSheet.new(label, groups, value)
		sheet.chosen.connect(choose)
		page_requested.emit(sheet))
	_add_field(label, button)
	if is_narrow:
		StudioKit.set_icon(button, &"up" if _open_label == label else &"down", true)
		if _open_label == label:
			_add_chips(groups, value, choose)


## A field written with the keyboard.
func add_text(label: String, value: String, apply: Callable) -> void:
	# A phone's keyboard does not reach a text box of the browser's canvas.
	if is_narrow and not OS.has_feature("web"):
		add_child(StudioKit.make_label(label))
		add_child(_make_text_box(value, apply))
		return
	var button := StudioKit.make_field_button(value if value != "" else tr("STUDIO_TAP_TO_WRITE"), func() -> void:
		var editor := ScreenplayEditor.new()
		editor.text = value
		editor.heading = tr(label)
		editor.closed.connect(func(text: String) -> void:
			apply.call(ScreenplayWriter.clean_text(text))
			changed.emit())
		page_requested.emit(editor))
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_add_field(label, button)


## A colour of the vocabulary, or the usual one.
func add_color(label: String, value: Color, apply: Callable) -> void:
	var choices: Dictionary[String, Variant] = {tr("STUDIO_USUAL"): ScreenplayActor.NO_COLOR}
	choices.merge(StudioChoices.name_ids(words.colors))
	if value.a > 0.0 and not choices.values().has(value):
		choices["#" + value.to_html(false)] = value
	add_choice(label, [ChoiceSheet.Group.new("", choices)], value, apply)


## Seconds, or the thing's own length.
func add_seconds(value: float, is_optional: bool, apply: Callable) -> void:
	var choices: Dictionary[String, Variant] = {}
	if is_optional:
		choices[tr("STUDIO_USUAL")] = -1.0
	choices.merge(_seconds)
	if value > 0.0 and not choices.values().has(value):
		choices["%s giây" % String.num(value, 1)] = value
	add_choice("STUDIO_SECONDS", [ChoiceSheet.Group.new("", choices)], value, apply)


## Yes or no.
func add_switch(label: String, is_on: bool, apply: Callable) -> void:
	# The page is built anew once the switch has finished its own press.
	add_child(StudioKit.make_switch(label, is_on, func(is_now_on: bool) -> void:
		apply.call(is_now_on)
		changed.emit.call_deferred()))


# Written is written: handed over once the box is left.
func _make_text_box(value: String, apply: Callable) -> TextEdit:
	var box := TextEdit.new()
	box.text = value
	box.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	box.custom_minimum_size.y = TEXT_MIN_HEIGHT
	box.scroll_fit_content_height = true
	box.placeholder_text = tr("STUDIO_TAP_TO_WRITE")
	box.add_theme_stylebox_override(&"normal", StudioTheme.make_box(StudioTheme.GROUND, 10, 14, 10))
	var last := [value]
	box.focus_exited.connect(func() -> void:
		var text := ScreenplayWriter.clean_text(box.text)
		if text != last[0]:
			last[0] = text
			apply.call(text)
			changed.emit())
	box.gui_input.connect(func(event: InputEvent) -> void:
		var key := event as InputEventKey
		if key != null and key.pressed and (key.keycode == KEY_ESCAPE or key.keycode == KEY_ENTER and not key.shift_pressed):
			box.accept_event()
			box.release_focus())
	return box


static func _count(groups: Array[ChoiceSheet.Group]) -> int:
	var count := 0
	for group: ChoiceSheet.Group in groups:
		count += group.choices.size()
	return count


func _add_chips(groups: Array[ChoiceSheet.Group], value: Variant, choose: Callable) -> void:
	for group: ChoiceSheet.Group in groups:
		if group.choices.is_empty():
			continue
		if group.title != "":
			add_child(StudioKit.make_label(group.title))
		var flow := StudioKit.make_flow(6)
		add_child(flow)
		for phrase: String in group.choices:
			var chip := ChoiceSheet.make_choice(phrase, group.choices[phrase], value, choose)
			chip.custom_minimum_size = Vector2(0.0, CHIP_HEIGHT)
			chip.size_flags_horizontal = Control.SIZE_FILL
			flow.add_child(chip)


func _add_field(label: String, field: Control) -> void:
	var name_label := StudioKit.make_label(label)
	if is_narrow:
		add_child(name_label)
		add_child(field)
		return
	name_label.size_flags_horizontal = Control.SIZE_FILL
	name_label.custom_minimum_size.x = LABEL_WIDTH
	name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	name_label.size_flags_vertical = Control.SIZE_FILL
	add_child(StudioKit.make_row([name_label, field]))
