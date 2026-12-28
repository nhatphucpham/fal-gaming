class_name StudioForm
extends StudioSheet
## A sheet with fields and, above them, a small stage that shows at once
## what they say. Subclasses fill `_add_fields`, `_write` and
## `_get_preview`; the form hands the written line to `done`, and only when
## the parser has nothing against it.

signal done(line: String)

const PREVIEW_HEIGHT: float = 400.0
const END_MARGIN_SEC: float = 0.15
const LABEL_WIDTH: float = 210.0
const SECONDS: Array[float] = [0.5, 1.0, 1.5, 2.0, 3.0, 4.0, 5.0, 8.0]

var words := ScreenplayVocabulary.load_default()
var stage := StageView.new()

var _picture := StagePicture.new(stage)
var _stage_box := Control.new()
var _notice := StudioKit.make_label("", &"DimLabel", true)
var _done_button: PressButton
var _seconds: Dictionary[String, Variant] = {}


func _init(title: String) -> void:
	super(title)
	for seconds: float in SECONDS:
		_seconds["%s giây" % String.num(seconds, 1)] = seconds
	_stage_box.custom_minimum_size.y = PREVIEW_HEIGHT
	_stage_box.clip_contents = true
	stage.theme = StudioTheme.make_film_theme()
	_stage_box.add_child(_picture)
	_stage_box.resized.connect(func() -> void: _picture.size = _stage_box.size)
	_stage_box.gui_input.connect(_on_stage_input)
	head.add_child(_stage_box)
	head.add_child(_notice)
	_done_button = StudioKit.make_button("STUDIO_DONE", _finish)
	_done_button.theme_type_variation = &"PrimaryButton"
	foot.add_child(_done_button)


func _ready() -> void:
	refresh()


func _exit_tree() -> void:
	AppLifecycleService.hold_full_frame_rate(self, false)


## Shows the fields again and plays what they say.
func refresh() -> void:
	StudioKit.empty(body)
	_add_fields()
	var line := _write()
	var preview := ScreenplayParser.parse(_get_preview(line))
	_done_button.disabled = not preview.is_valid()
	_notice.text = line if preview.is_valid() else preview.problems[0].get_slice(": ", 1) if preview.problems.size() > 0 else ""
	_notice.theme_type_variation = &"DimLabel" if preview.is_valid() else &"ProblemLabel"
	if not preview.is_valid():
		# Not said yet: the place and those in it, without what is wrong.
		preview = ScreenplayParser.parse(_get_preview("Chờ: 1"))
	if preview.is_valid():
		stage.open(preview)
		stage.play()
		AppLifecycleService.hold_full_frame_rate(self, true)
	_picture.visible = stage.timeline != null


func _add_fields() -> void:
	pass


## The line the fields make.
func _write() -> String:
	return ""


## A little script that shows `line`.
func _get_preview(line: String) -> String:
	return line


func _finish() -> void:
	done.emit(_write())
	close()


# Stops on the last picture, before the stage would fade to black.
func _process(_delta: float) -> void:
	if stage.is_playing and stage.time >= stage.timeline.total_seconds - StageView.END_FADE_SEC - END_MARGIN_SEC:
		stage.pause()
		AppLifecycleService.hold_full_frame_rate(self, false)


func _on_stage_input(event: InputEvent) -> void:
	var tap := event as InputEventMouseButton
	if tap != null and tap.pressed and tap.button_index == MOUSE_BUTTON_LEFT and stage.timeline != null:
		stage.rewind()
		stage.play()
		AppLifecycleService.hold_full_frame_rate(self, true)


# --- Fields ---

## A field that opens a sheet of choices; `apply` gets the value.
func add_choice(label: String, groups: Array[ChoiceSheet.Group], value: Variant, apply: Callable) -> PressButton:
	var shown := StudioChoices.find_phrase(groups, value)
	var button := StudioKit.make_field_button(shown if shown != "" else str(value), func() -> void:
		var sheet := ChoiceSheet.new(label, groups, value)
		sheet.chosen.connect(func(picked: Variant) -> void:
			apply.call(picked)
			refresh())
		add_child(sheet))
	_add_field(label, button)
	return button


## A field written with the keyboard.
func add_text(label: String, value: String, apply: Callable) -> void:
	var button := StudioKit.make_field_button(value if value != "" else tr("STUDIO_TAP_TO_WRITE"), func() -> void:
		var editor := ScreenplayEditor.new()
		editor.text = value
		editor.heading = tr(label)
		editor.closed.connect(func(text: String) -> void:
			apply.call(ScreenplayWriter.clean_text(text))
			refresh())
		add_child(editor))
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
	body.add_child(StudioKit.make_switch(label, is_on, func(is_now_on: bool) -> void:
		apply.call(is_now_on)
		refresh.call_deferred()))


func _add_field(label: String, field: Control) -> void:
	var name_label := StudioKit.make_label(label)
	name_label.size_flags_horizontal = Control.SIZE_FILL
	name_label.custom_minimum_size.x = LABEL_WIDTH
	name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	name_label.size_flags_vertical = Control.SIZE_FILL
	body.add_child(StudioKit.make_row([name_label, field]))
