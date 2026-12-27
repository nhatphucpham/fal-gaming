class_name StudioScreen
extends Control
## The studio, the first screen: a film on the picture, its scenes and
## tracks on a timeline below, and the commands of the studio. On a tall
## window the commands are a bar at the bottom, on a wide one a rail on the
## left with the list of scenes on the right. The games built on this
## engine are behind the gamepad.

signal games_requested()

const MARGIN: int = 16
const GAP: int = 12
const RAIL_WIDTH: float = 64.0
const MAX_PROBLEMS: int = 4
## The frames a film can have, in the order the header's button goes through.
const RATIO_ICONS: Dictionary[StringName, StringName] = {&"ratio.tall": &"tall", &"ratio.wide": &"wide", &"ratio.square": &"square"}
## How far into a scene a jump goes: out of the fade it opens with, but short
## of its first step, whose sound would be heard while stopped.
const SCENE_LOOK_SEC: float = StageView.SCENE_FADE_SEC - 0.02
const SCENE_END_MARGIN_SEC: float = 0.01

var stage := StageView.new()
var file_name: String = ""
## The script as written, and as read.
var source: String = ""
var screenplay: Screenplay
## While a script is read and its voices are gathered.
var is_opening: bool = false

var _title_button: PressButton
var _ratio_button: PressButton
var _status := Label.new()
var _transport := StudioTransport.new()
var _timeline := FilmTimeline.new()
## Only on a wide window.
var _scene_list: SceneList
var _stage_box := Control.new()
var _rows := VBoxContainer.new()
var _header: HBoxContainer
var _middle := HBoxContainer.new()
var _commands := BoxContainer.new()
var _outline: FilmOutline
var _voice: VoiceService
var _is_ready_to_play: bool = false
var _is_expanded: bool = false
## Raised with every script opened, so late voices of an old one are dropped.
var _opening: int = 0
## Where the script being opened goes once it is ready.
var _next_scene: int = -1
var _plays_next: bool = false


func _ready() -> void:
	theme = StudioTheme.create()
	_voice = get_node_or_null(^"/root/Voice")
	var ground := ColorRect.new()
	ground.color = StudioTheme.GROUND
	ground.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(ground)
	_rows.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, MARGIN)
	_rows.add_theme_constant_override(&"separation", GAP)
	add_child(_rows)
	_add_header()
	_add_middle()
	_add_status()
	_rows.add_child(_transport)
	_rows.add_child(_timeline)
	_add_commands()
	_connect_controls()
	resized.connect(_arrange)
	_arrange()
	var files := ScreenplayShelf.list_files()
	if not files.is_empty():
		open_file(files[0])


func _exit_tree() -> void:
	AppLifecycleService.hold_full_frame_rate(self, false)
	StageLook.forget_all()


func _process(_delta: float) -> void:
	_show_time()


func _input(event: InputEvent) -> void:
	# The browser allows sound only after a gesture: the first one is it.
	if not Sound.is_unlocked() and (event is InputEventMouseButton or event is InputEventScreenTouch or event is InputEventKey):
		Sound.unlock()


# Space plays, the arrows change scene; not while a page lies on top.
func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key == null or not key.pressed or key.echo or _has_open_page():
		return
	match key.keycode:
		KEY_SPACE:
			toggle_play()
		KEY_LEFT:
			step_scene(-1)
		KEY_RIGHT:
			step_scene(1)
		KEY_ESCAPE when _is_expanded:
			_toggle_expanded()
		_:
			return
	get_viewport().set_input_as_handled()


func open_file(new_name: String) -> void:
	file_name = new_name
	_open_source(ScreenplayShelf.read(new_name))


## Saves `text` as a new script on this device and opens it.
func add_script(text: String) -> void:
	file_name = ScreenplayShelf.make_new_name()
	ScreenplayShelf.save(file_name, text)
	_open_source(text)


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


## Goes to the start of the scene a line of the script is in, and goes on
## playing if it was.
func go_to_scene(line_number: int) -> void:
	if not _is_ready_to_play:
		return
	var was_playing := stage.is_playing
	stage.seek_scene(line_number)
	# One moment of the scene, so that it is seen while stopped.
	stage.play()
	var scene := _outline.scenes[_outline.find_at(stage.time)]
	stage.advance(minf(SCENE_LOOK_SEC, scene.end - scene.start - SCENE_END_MARGIN_SEC))
	if not was_playing:
		stage.pause()
	_update_playing()
	_show_time()


## The scene before (-1) or after (1) the one shown. Before the first is its
## own beginning; after the last there is nothing.
func step_scene(by: int) -> void:
	if not _is_ready_to_play:
		return
	var index := maxi(0, _outline.find_at(stage.time) + by)
	if index < _outline.scenes.size():
		go_to_scene(_outline.scenes[index].line)


## Gives the film the next frame, tall, wide or square: writes it into the
## script and shows the same scene in it.
func change_ratio() -> void:
	if screenplay == null:
		return
	var ids := RATIO_ICONS.keys()
	var draft := ScreenplayDraft.new(source)
	_set_ratio(draft, ids[(ids.find(screenplay.ratio_id) + 1) % ids.size()])
	ScreenplayShelf.save(file_name, draft.get_text())
	# Pressed again while voices load, it is still the scene of before.
	if _outline != null:
		_open_source(draft.get_text(), _outline.find_at(stage.time) if stage.time > 0.0 else -1, stage.is_playing)
	else:
		_open_source(draft.get_text(), _next_scene, _plays_next)


func _set_ratio(draft: ScreenplayDraft, ratio_id: StringName) -> void:
	var phrase: String = ScreenplayVocabulary.load_default().ratios.find_key(ratio_id)
	draft.set_setting(&"command.ratio", "Khung: %s" % phrase)


## Opens the script to be written; every change is saved at once.
func edit() -> ScreenplayBuilder:
	_pause()
	var builder := ScreenplayBuilder.new(source)
	var scene := [0]
	builder.changed.connect(func(text: String) -> void: ScreenplayShelf.save(file_name, text))
	builder.scene_requested.connect(func(line_number: int) -> void: scene[0] = line_number)
	builder.closed.connect(func() -> void: _on_edited(builder.draft.get_text(), scene[0]))
	add_child(builder)
	return builder


# Shows the poster, or the scene `next_scene` when it is not below 0.
func _open_source(text: String, next_scene: int = -1, plays_next: bool = false) -> void:
	source = text
	_next_scene = next_scene
	_plays_next = plays_next
	screenplay = ScreenplayParser.parse(text)
	_opening += 1
	_is_ready_to_play = false
	is_opening = true
	stage.pause()
	_title_button.text = screenplay.title if screenplay.title != "" else file_name
	StudioKit.set_icon(_ratio_button, RATIO_ICONS[screenplay.ratio_id])
	_fit_stage()
	_show_film(null)
	if not screenplay.is_valid():
		is_opening = false
		_show_problems()
		return
	_say(tr("STUDIO_LOADING"))
	var opening := _opening
	var voices: Dictionary[ScreenplayCue, AudioStream] = {}
	if _voice != null:
		voices = await ScreenplayCasting.gather(screenplay, _voice)
	if opening != _opening or not is_inside_tree():
		return
	stage.open(screenplay, voices)
	_is_ready_to_play = true
	is_opening = false
	stage.show_poster()
	var line_count := screenplay.get_spoken_cues().size()
	_say("" if voices.size() == line_count else tr("STUDIO_VOICED_FORMAT") % [voices.size(), line_count])
	_show_film(stage.timeline)
	if next_scene >= 0 and next_scene < _outline.scenes.size():
		go_to_scene(_outline.scenes[next_scene].line)
		if _plays_next:
			toggle_play()


func _show_film(plan: StageTimeline) -> void:
	_outline = FilmOutline.new(plan) if plan != null else null
	# Not the film before, under the problems of this one.
	stage.visible = plan != null
	_timeline.show_film(plan, _outline)
	if _scene_list != null:
		_scene_list.show_film(_outline)
	_transport.set_length(plan.total_seconds if plan != null else 0.0)
	_update_playing()


func _say(text: String, is_problem: bool = false) -> void:
	_status.text = text
	_status.theme_type_variation = &"ProblemLabel" if is_problem else &"DimLabel"
	_status.visible = text != "" and not _is_expanded


func _show_problems() -> void:
	var lines := screenplay.problems.slice(0, MAX_PROBLEMS)
	if screenplay.problems.size() > MAX_PROBLEMS:
		lines.append(tr("STUDIO_MORE_FORMAT") % (screenplay.problems.size() - MAX_PROBLEMS))
	_say("\n".join(lines) if not lines.is_empty() else tr("STUDIO_EMPTY"), true)


# `scene_line` is the heading of the scene the writer asked to see, or 0.
func _on_edited(text: String, scene_line: int) -> void:
	if text != source:
		ScreenplayShelf.save(file_name, text)
		var opening := _opening + 1
		await _open_source(text)
		# Another film or page may have been opened while voices loaded.
		if opening != _opening or not is_inside_tree() or _has_open_page():
			return
	if scene_line > 0 and _is_ready_to_play:
		stage.seek_scene(scene_line)
		stage.play()
		_update_playing()


func _on_stage_input(event: InputEvent) -> void:
	var tap := event as InputEventMouseButton
	if tap != null and tap.pressed and tap.button_index == MOUSE_BUTTON_LEFT:
		toggle_play()


func _update_playing() -> void:
	_transport.show_state(_is_ready_to_play, stage.is_playing)
	set_process(stage.is_playing)
	# Film motion needs every frame; a paused stage needs none.
	AppLifecycleService.hold_full_frame_rate(self, stage.is_playing)


func _show_time() -> void:
	# The stage keeps the time of the film before until the next one opens.
	var time := stage.time if _outline != null else 0.0
	_transport.show_time(time)
	_timeline.show_time(time)
	if _scene_list != null:
		_scene_list.show_time(time)


func _replay() -> void:
	if _is_ready_to_play:
		stage.rewind()
		toggle_play()


# --- Commands ---

func _open_library() -> void:
	_pause()
	var library := FilmLibrary.new(file_name)
	library.film_picked.connect(open_file)
	library.new_requested.connect(_create_new)
	library.template_requested.connect(_open_templates)
	library.import_requested.connect(_open_import)
	add_child(library)


func _create_new() -> void:
	# In the frame of the film before: most writers keep to one.
	var draft := ScreenplayDraft.new(ScreenplayShelf.TEMPLATE)
	if screenplay != null:
		_set_ratio(draft, screenplay.ratio_id)
	add_script(draft.get_text())
	edit()


func _open_templates() -> void:
	var sheet := TemplateSheet.new()
	sheet.chosen.connect(add_script)
	_lay_over(sheet)


func _open_import() -> void:
	var sheet := ImportSheet.new()
	sheet.chosen.connect(add_script)
	_lay_over(sheet)


func _open_agent_export() -> void:
	_lay_over(AgentSheet.new(source, file_name.get_basename()))


func _lay_over(sheet: StudioSheet) -> void:
	_pause()
	add_child(sheet)


func _open_export() -> void:
	if not _is_ready_to_play:
		# The page already says what is wrong, or that it is loading.
		return
	_pause()
	add_child(ExportSheet.new(screenplay))


func _say_coming() -> void:
	# What is wrong with the script matters more.
	if screenplay != null and screenplay.is_valid():
		_say(tr("STUDIO_COMING"))


func _open_games() -> void:
	# Its music ends here, not after the next screen has begun its own.
	stage.rewind()
	games_requested.emit()


func _pause() -> void:
	_plays_next = false
	stage.pause()
	_update_playing()


func _has_open_page() -> bool:
	return get_children().any(func(child: Node) -> bool:
		return child is StudioSheet and not child.is_queued_for_deletion())


# --- Layout ---

func _add_header() -> void:
	_title_button = StudioKit.make_field_button("", _open_library)
	_title_button.clip_text = true
	_title_button.add_theme_font_override(&"font", StudioTheme.BOLD)
	_title_button.tooltip_text = "STUDIO_LIBRARY"
	_title_button.tooltip_auto_translate_mode = Node.AUTO_TRANSLATE_MODE_ALWAYS
	StudioKit.set_icon(_title_button, &"down", true)
	_ratio_button = StudioKit.make_icon_button(&"tall", "STUDIO_CHANGE_RATIO", change_ratio)
	_header = StudioKit.make_row([
		_title_button, _ratio_button, StudioKit.make_icon_button(&"add", "STUDIO_NEW", _create_new), StudioKit.make_icon_button(&"games", "STUDIO_GAMES", _open_games),
	])
	_rows.add_child(_header)


func _add_middle() -> void:
	_middle.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_middle.add_theme_constant_override(&"separation", GAP)
	_stage_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stage.theme = StudioTheme.make_film_theme()
	_stage_box.add_child(stage)
	_middle.add_child(_stage_box)
	_rows.add_child(_middle)


func _add_status() -> void:
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_rows.add_child(_status)


func _add_commands() -> void:
	_commands.add_theme_constant_override(&"separation", 4)
	for command: Array in [
		[&"script", "STUDIO_EDIT", edit], [&"template", "STUDIO_TEMPLATES", _open_templates], [&"import", "STUDIO_IMPORT", _open_import],
		[&"agent", "STUDIO_AGENT", _open_agent_export], [&"film", "STUDIO_EXPORT", _open_export],
	]:
		_commands.add_child(StudioKit.make_icon_button(command[0], command[1], command[2], 0.0))
	# The one red light of the studio: this films.
	for state: StringName in [&"icon_normal_color", &"icon_hover_color", &"icon_pressed_color", &"icon_hover_pressed_color"]:
		(_commands.get_child(-1) as Button).add_theme_color_override(state, StudioTheme.TALLY)


func _connect_controls() -> void:
	_stage_box.resized.connect(_fit_stage)
	_stage_box.gui_input.connect(_on_stage_input)
	stage.finished.connect(_update_playing)
	_transport.play_pressed.connect(toggle_play)
	_transport.replay_pressed.connect(_replay)
	_transport.scene_step_pressed.connect(step_scene)
	_transport.expand_pressed.connect(_toggle_expanded)
	_timeline.scene_picked.connect(go_to_scene)


# Puts the commands and the list where the window has room for them.
func _arrange() -> void:
	var is_wide := size.x > size.y
	var home: Container = _middle if is_wide else _rows
	if _commands.get_parent() != home:
		if _commands.get_parent() != null:
			_commands.get_parent().remove_child(_commands)
		_commands.vertical = is_wide
		_commands.custom_minimum_size.x = RAIL_WIDTH if is_wide else 0.0
		home.add_child(_commands)
		if is_wide:
			_middle.move_child(_commands, 0)
		_set_up_scene_list(is_wide)
	_header.visible = not _is_expanded
	_commands.visible = not _is_expanded
	_timeline.visible = not _is_expanded
	_status.visible = _status.text != "" and not _is_expanded
	if _scene_list != null:
		_scene_list.visible = not _is_expanded
	_show_time()


func _set_up_scene_list(is_wanted: bool) -> void:
	if is_wanted:
		_scene_list = SceneList.new()
		_scene_list.scene_picked.connect(go_to_scene)
		_middle.add_child(_scene_list)
		_scene_list.show_film(_outline)
	elif _scene_list != null:
		_scene_list.queue_free()
		_scene_list = null


func _toggle_expanded() -> void:
	_is_expanded = not _is_expanded
	_transport.show_expanded(_is_expanded)
	_arrange()


# The largest stage of the script's shape that fits the box.
func _fit_stage() -> void:
	var frame := Vector2(screenplay.get_frame_size() if screenplay != null else Screenplay.FRAME_SIZES[&"ratio.tall"])
	var fit := minf(_stage_box.size.x / frame.x, _stage_box.size.y / frame.y)
	stage.size = (frame * fit).floor()
	stage.position = ((_stage_box.size - stage.size) / 2.0).floor()
