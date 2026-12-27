class_name StudioScreen
extends Control
## The studio, the first screen: pick a screenplay, watch it performed,
## edit it, and see at once what the engine did not understand. Films are
## made from the same scripts with Tools/render_screenplay.py. The games
## built on this engine are behind "Trò chơi".

signal games_requested()

const MARGIN: int = 16
const BUTTON_HEIGHT: float = 84.0
const MAX_PROBLEMS: int = 4

var stage := StageView.new()
var file_name: String = ""
## The script as written, and as read.
var source: String = ""
var screenplay: Screenplay

var _picker := OptionButton.new()
var _status := Label.new()
var _play_button := PressButton.new()
var _stage_box := Control.new()
var _voice: VoiceService
var _is_ready_to_play: bool = false
## Raised with every script opened, so late voices of an old one are dropped.
var _opening: int = 0


func _ready() -> void:
	theme = GameTheme.create()
	_voice = get_node_or_null(^"/root/Voice")
	var backdrop := Backdrop.new()
	backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(backdrop)
	var rows := VBoxContainer.new()
	rows.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, MARGIN)
	rows.add_theme_constant_override(&"separation", 12)
	add_child(rows)
	_add_header(rows)
	_stage_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_stage_box.resized.connect(_fit_stage)
	_stage_box.gui_input.connect(_on_stage_input)
	_stage_box.add_child(stage)
	rows.add_child(_stage_box)
	stage.finished.connect(_on_finished)
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status.theme_type_variation = &"DimLabel"
	_status.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	rows.add_child(_status)
	_add_buttons(rows)
	_fill_picker()
	if _picker.item_count > 0:
		open_file(_picker.get_item_metadata(0))


func _exit_tree() -> void:
	AppLifecycleService.hold_full_frame_rate(self, false)
	StageLook.forget_all()


func _input(event: InputEvent) -> void:
	# The browser allows sound only after a gesture: the first one is it.
	if not Sound.is_unlocked() and (event is InputEventMouseButton or event is InputEventScreenTouch):
		Sound.unlock()


func open_file(new_name: String) -> void:
	file_name = new_name
	_open_source(ScreenplayShelf.read(new_name))


## Starts, pauses or replays the performance.
func toggle_play() -> void:
	if not _is_ready_to_play:
		return
	if stage.is_playing:
		stage.pause()
	else:
		if stage.time <= 0.0 or stage.time >= stage.timeline.total_seconds:
			stage.rewind()
		stage.play()
	_update_playing()


## Opens the script to be written; every change is saved at once.
func edit() -> ScreenplayBuilder:
	stage.pause()
	_update_playing()
	var builder := ScreenplayBuilder.new(source)
	var scene := [0]
	builder.changed.connect(func(text: String) -> void: ScreenplayShelf.save(file_name, text))
	builder.scene_requested.connect(func(line_number: int) -> void: scene[0] = line_number)
	builder.closed.connect(func() -> void: _on_edited(builder.draft.get_text(), scene[0]))
	add_child(builder)
	return builder


func _open_source(text: String) -> void:
	source = text
	screenplay = ScreenplayParser.parse(text)
	_opening += 1
	_is_ready_to_play = false
	stage.pause()
	_fit_stage()
	if not screenplay.is_valid():
		_update_playing()
		_show_problems()
		return
	_status.text = tr("STUDIO_LOADING")
	_update_playing()
	var opening := _opening
	var voices: Dictionary[ScreenplayCue, AudioStream] = {}
	if _voice != null:
		voices = await ScreenplayCasting.gather(screenplay, _voice)
	if opening != _opening or not is_inside_tree():
		return
	stage.open(screenplay, voices)
	_is_ready_to_play = true
	stage.show_poster()
	_status.text = tr("STUDIO_READY_FORMAT") % [_as_clock(stage.timeline.total_seconds), voices.size(), screenplay.get_spoken_cues().size()]
	_update_playing()


func _show_problems() -> void:
	var lines := screenplay.problems.slice(0, MAX_PROBLEMS)
	if screenplay.problems.size() > MAX_PROBLEMS:
		lines.append(tr("STUDIO_MORE_FORMAT") % (screenplay.problems.size() - MAX_PROBLEMS))
	_status.text = "\n".join(lines) if not lines.is_empty() else tr("STUDIO_EMPTY")


# `scene_line` is the heading of the scene the writer asked to see, or 0.
func _on_edited(text: String, scene_line: int) -> void:
	if text != source:
		ScreenplayShelf.save(file_name, text)
		await _open_source(text)
		if not is_inside_tree():
			return
		_fill_picker()
	if scene_line > 0 and _is_ready_to_play:
		stage.seek_scene(scene_line)
		stage.play()
		_update_playing()


func _create_new() -> void:
	file_name = ScreenplayShelf.make_new_name()
	ScreenplayShelf.save(file_name, ScreenplayShelf.TEMPLATE)
	_open_source(ScreenplayShelf.TEMPLATE)
	_fill_picker()
	edit()


func _on_finished() -> void:
	_update_playing()


func _on_stage_input(event: InputEvent) -> void:
	var tap := event as InputEventMouseButton
	if tap != null and tap.pressed and tap.button_index == MOUSE_BUTTON_LEFT:
		toggle_play()


func _update_playing() -> void:
	_play_button.disabled = not _is_ready_to_play
	_play_button.text = "STUDIO_PAUSE" if stage.is_playing else "STUDIO_PLAY"
	# Film motion needs every frame; a paused stage needs none.
	AppLifecycleService.hold_full_frame_rate(self, stage.is_playing)


# The largest stage of the script's shape that fits the box.
func _fit_stage() -> void:
	var frame := Vector2(screenplay.get_frame_size() if screenplay != null else Screenplay.FRAME_SIZES[&"ratio.tall"])
	var fit := minf(_stage_box.size.x / frame.x, _stage_box.size.y / frame.y)
	stage.size = (frame * fit).floor()
	stage.position = ((_stage_box.size - stage.size) / 2.0).floor()


func _fill_picker() -> void:
	_picker.clear()
	for listed: String in ScreenplayShelf.list_files():
		_picker.add_item(ScreenplayParser.parse(ScreenplayShelf.read(listed)).title if listed != file_name else screenplay.title)
		var index := _picker.item_count - 1
		if _picker.get_item_text(index) == "":
			_picker.set_item_text(index, listed)
		_picker.set_item_metadata(index, listed)
		if listed == file_name:
			_picker.select(index)


func _add_header(rows: VBoxContainer) -> void:
	var header := HBoxContainer.new()
	header.add_theme_constant_override(&"separation", 12)
	_picker.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	_picker.custom_minimum_size.y = BUTTON_HEIGHT
	_picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_picker.clip_text = true
	_picker.focus_mode = Control.FOCUS_NONE
	_picker.item_selected.connect(func(index: int) -> void: open_file(_picker.get_item_metadata(index)))
	header.add_child(_picker)
	header.add_child(_button("STUDIO_NEW", _create_new, 120.0))
	header.add_child(_button("STUDIO_GAMES", _open_games, 170.0))
	rows.add_child(header)


func _add_buttons(rows: VBoxContainer) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 12)
	_set_up_button(_play_button, "STUDIO_PLAY", toggle_play, 0.0)
	_play_button.theme_type_variation = &"PrimaryButton"
	_play_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(_play_button)
	row.add_child(_button("STUDIO_REWIND", _replay, 170.0))
	row.add_child(_button("STUDIO_EDIT", edit, 220.0))
	rows.add_child(row)


func _replay() -> void:
	if _is_ready_to_play:
		stage.rewind()
		toggle_play()


func _open_games() -> void:
	# Its music ends here, not after the next screen has begun its own.
	stage.rewind()
	games_requested.emit()


func _button(text_key: String, action: Callable, width: float) -> PressButton:
	var button := PressButton.new()
	_set_up_button(button, text_key, action, width)
	return button


func _set_up_button(button: PressButton, text_key: String, action: Callable, width: float) -> void:
	button.text = text_key
	button.focus_mode = Control.FOCUS_NONE
	button.custom_minimum_size = Vector2(width, BUTTON_HEIGHT)
	button.pressed.connect(func() -> void: action.call())


static func _as_clock(seconds: float) -> String:
	return "%d:%02d" % [int(seconds) / 60, int(seconds) % 60]
