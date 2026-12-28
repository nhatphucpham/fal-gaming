class_name StudioForm
extends StudioSheet
## A sheet with fields and, above them, a small stage that shows at once
## what they say. Subclasses give it the fields and fill `_write` and
## `_get_preview`; the form hands the written line to `done`, and only when
## the parser has nothing against it.

signal done(line: String)

const PREVIEW_HEIGHT: float = 400.0
const END_MARGIN_SEC: float = 0.15

var fields: StudioFields
var stage := StageView.new()

var _picture := StagePicture.new(stage)
var _stage_box := Control.new()
var _notice := StudioKit.make_label("", &"DimLabel", true)
var _done_button: PressButton


func _init(title: String, form_fields: StudioFields) -> void:
	super(title)
	fields = form_fields
	fields.changed.connect(refresh)
	fields.page_requested.connect(add_child)
	body.add_child(fields)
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
	fields.fill()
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
