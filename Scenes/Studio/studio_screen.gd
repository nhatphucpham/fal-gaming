class_name StudioScreen
extends Control
## The studio, the first screen: a film on the picture, its scenes and
## tracks on a timeline below, and the commands of the studio. On a tall
## window the commands are a bar at the bottom, on a wide one a rail on the
## left with the list of scenes on the right, until the writer drags them
## elsewhere (StudioDesk). Characters are dragged on the picture
## (StageHands). The games built on this engine are behind the gamepad.

signal games_requested()

const MARGIN: int = 16
const MAX_PROBLEMS: int = 4
## The frames a film can have, in the order the header's button goes through.
const RATIO_ICONS: Dictionary[StringName, StringName] = {&"ratio.tall": &"tall", &"ratio.wide": &"wide", &"ratio.square": &"square"}
## How far into a scene a jump goes: out of the fade it opens with, but short
## of its first step, whose sound would be heard while stopped.
const SCENE_LOOK_SEC: float = StageView.SCENE_FADE_SEC - 0.02
const SCENE_END_MARGIN_SEC: float = 0.01
## Of each frame, for performing a scene up to the moment looked at.
const LOOK_BUDGET_MSEC: float = 10.0

var stage := StageView.new()
var file_name: String = ""
## The script as written, and as read.
var source: String = ""
var screenplay: Screenplay
## While a script is read and its voices are gathered.
var is_opening: bool = false

var _title_button: PressButton
var _ratio_button: PressButton
var _undo_button: PressButton
var _status := Label.new()
var _transport := StudioTransport.new()
var _timeline := FilmTimeline.new()
## Only on a wide window.
var _scene_list: SceneList
var _stage_box := Control.new()
var _picture := StagePicture.new(stage)
var _hands := StageHands.new(_picture)
var _tray := CastTray.new()
var _desk := StudioDesk.new()
var _commands := BoxContainer.new()
var _outline: FilmOutline
var _voice: VoiceService
var _voices := FilmVoices.new()
## The status says why lines are silent; a tap on it leads on.
var _can_mend_voice: bool = false
## The script before each change made here, the latest last.
var _undo: Array[String] = []
var _is_ready_to_play: bool = false
var _is_expanded: bool = false
## Raised with every script opened, so late voices of an old one are dropped.
var _opening: int = 0
## Where the script being opened goes once it is ready.
var _next_scene: int = -1
var _plays_next: bool = false
## Whether the film goes on when the hand lets go of the ruler.
var _plays_after_look: bool = false
## Where the hand on the ruler is, looked at as soon as there is time; NAN
## for nowhere new.
var _look_at: float = NAN
var _is_hand_on_ruler: bool = false
## The step held over the timeline from elsewhere, and what it was made from.
var _new_step: ScreenplayCue
var _new_text: String = ""
var _new_source: String = ""


func _ready() -> void:
	theme = StudioTheme.create()
	_voice = get_node_or_null(^"/root/Voice")
	var ground := ColorRect.new()
	ground.color = StudioTheme.GROUND
	ground.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(ground)
	_desk.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, MARGIN)
	add_child(_desk)
	_set_up_picture()
	_add_commands()
	_timeline.add_grip(_desk.make_grip(DeskLayout.TIMELINE))
	_desk.set_up(_make_header(), _stage_box, [_status, _tray], _transport)
	_desk.commands = _commands
	_desk.timeline = _timeline
	_connect_controls()
	resized.connect(_arrange)
	_arrange()
	var files := ScreenplayShelf.list_files()
	if not files.is_empty():
		open_file(files[0])


func _exit_tree() -> void:
	AppLifecycleService.hold_full_frame_rate(self, false)


func _process(_delta: float) -> void:
	if stage.is_seeking() or not is_nan(_look_at):
		_go_on_looking(LOOK_BUDGET_MSEC)
	elif stage.is_playing:
		_show_time()
	_wake()


# Only while something moves.
func _wake() -> void:
	set_process(stage.is_playing or stage.is_seeking() or not is_nan(_look_at))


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
		KEY_Z when key.is_command_or_control_pressed() and not key.shift_pressed:
			undo()
		KEY_SPACE:
			toggle_play()
		KEY_LEFT:
			step_scene(-1)
		KEY_RIGHT:
			step_scene(1)
		KEY_DELETE, KEY_BACKSPACE when _timeline.get_chosen() != null:
			remove_step(_timeline.get_chosen())
		KEY_ESCAPE when _is_expanded:
			_toggle_expanded()
		_:
			return
	get_viewport().set_input_as_handled()


func open_file(new_name: String) -> void:
	file_name = new_name
	_forget_changes()
	_open_source(ScreenplayShelf.read(new_name))


## Saves `text` as a new script on this device and opens it.
func add_script(text: String) -> void:
	file_name = ScreenplayShelf.make_new_name()
	ScreenplayShelf.save(file_name, text)
	_forget_changes()
	_open_source(text)


## Starts, pauses or replays the performance.
func toggle_play() -> void:
	if not _is_ready_to_play:
		return
	_settle()
	_hands.cancel()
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
	_settle()
	_hands.cancel()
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
	_settle()
	var index := maxi(0, _outline.find_at(stage.time) + by)
	if index < _outline.scenes.size():
		go_to_scene(_outline.scenes[index].line)


## Gives the film the next frame, tall, wide or square: writes it into the
## script and shows the same scene in it.
func change_ratio() -> void:
	if screenplay == null:
		return
	_settle()
	var ids := RATIO_ICONS.keys()
	var draft := ScreenplayDraft.new(source)
	_set_ratio(draft, ids[(ids.find(screenplay.ratio_id) + 1) % ids.size()])
	_keep_change(draft.get_text())
	# Pressed again while voices load, it is still the scene of before.
	if _outline != null:
		_open_source(draft.get_text(), _outline.find_at(stage.time) if stage.time > 0.0 else -1, stage.is_playing)
	else:
		_open_source(draft.get_text(), _next_scene, _plays_next)


func _set_ratio(draft: ScreenplayDraft, ratio_id: StringName) -> void:
	var phrase: String = ScreenplayVocabulary.load_default().ratios.find_key(ratio_id)
	draft.set_setting(&"command.ratio", "Khung: %s" % phrase)


## Makes a character stand at `x` of the stage from the moment shown on, by
## writing it into the script.
func put_actor(actor_name: String, x: float) -> void:
	if not _is_ready_to_play or not screenplay.cast.has(actor_name):
		return
	_settle()
	var draft := ScreenplayDraft.new(source)
	# From the poster it is where they first stand in the film.
	var time := stage.time if stage.time > 0.0 else StageBlocking.find_first_time(stage.timeline, actor_name)
	var moment := StageMoment.new(source, stage.timeline, time if stage.time > 0.0 else time + SCENE_LOOK_SEC)
	var line := StageBlocking.put(draft, stage.timeline, actor_name, x, time, stage.time <= 0.0)
	_keep_change(draft.get_text())
	_restage(draft.get_text())
	stage.seek(moment.find_in(source, stage.timeline, StageBlocking.find_arrival(stage.timeline, line)))
	_update_playing()
	_show_time()
	_say(tr("STUDIO_PUT_FORMAT") % [actor_name, ScreenplayParser.strip_mark(draft.lines[line])])


## Takes back the last change of the script, at the same moment of the film.
func undo() -> void:
	if _undo.is_empty():
		return
	_settle()
	var text: String = _undo.pop_back()
	ScreenplayShelf.save(file_name, text)
	_undo_button.visible = not _undo.is_empty()
	var time := stage.time
	if not _is_ready_to_play or not _voices.know(text, ScreenplayParser.parse(text)):
		_open_source(text, _outline.find_at(time) if _outline != null and time > 0.0 else -1)
		return
	var moment := StageMoment.new(source, stage.timeline, time)
	_restage(text)
	if time > 0.0:
		stage.seek(moment.find_in(source, stage.timeline))
	else:
		stage.show_poster()
	_update_playing()
	_show_time(false)
	_say("")


# Saves a changed script and keeps the one before for undo().
func _keep_change(text: String) -> void:
	if text == source:
		return
	_undo.append(source)
	if _undo.size() > ScreenplayDraft.MAX_UNDO:
		_undo.pop_front()
	_undo_button.visible = true
	ScreenplayShelf.save(file_name, text)


func _forget_changes() -> void:
	_undo.clear()
	_undo_button.visible = false


# Shows a script at once, in the voices it has.
func _restage(text: String) -> void:
	source = text
	screenplay = ScreenplayParser.parse(text)
	_show_title()
	StudioKit.set_icon(_ratio_button, RATIO_ICONS[screenplay.ratio_id])
	_fit_stage()
	stage.open(screenplay, _voices.pick(text, screenplay))
	_show_film(stage.timeline, true)


# --- By the timeline ---

## Shows the film at `time`: the clock and the playhead at once, the picture
## as soon as the scene is performed that far. `is_final` is false while the
## hand is down; then the film goes on if it was playing.
func look_at_time(time: float, is_final: bool = true) -> void:
	if not _is_ready_to_play:
		return
	_hands.cancel()
	if stage.is_playing:
		stage.pause()
		_update_playing()
		_plays_after_look = true
	_look_at = time
	# At once: a change of its size would empty the picture.
	_picture.hold(true)
	_is_hand_on_ruler = not is_final
	_transport.show_time(time)
	_timeline.show_time(time)
	_wake()


# A picture on its way is finished before one of an earlier moment is begun,
# so that a hand that goes on moving sees something.
func _go_on_looking(budget_msec: float) -> void:
	if not is_nan(_look_at) and (not stage.is_seeking() or _look_at >= stage.time):
		stage.start_seek(_look_at, true)
		_look_at = NAN
	_picture.hold(not stage.go_on_seeking(budget_msec))
	if stage.is_seeking() or not is_nan(_look_at) or _is_hand_on_ruler:
		return
	_show_time(false)
	if _plays_after_look:
		_plays_after_look = false
		toggle_play()


# Before anything that begins with the moment shown.
func _settle() -> void:
	_is_hand_on_ruler = false
	_plays_after_look = false
	while stage.is_seeking() or not is_nan(_look_at):
		_go_on_looking(INF)


func _show_step(cue: ScreenplayCue) -> void:
	if cue == null:
		_say("")
		return
	var scene := _outline.scenes[_outline.find_at(cue.start)]
	# Out of the dark a scene begins with.
	look_at_time(maxf(cue.start, minf(scene.start + SCENE_LOOK_SEC, scene.end - SCENE_END_MARGIN_SEC)))
	var said := ScreenplayParser.strip_mark(source.split("\n")[cue.line_number - 1])
	# Whoever has changed something knows how.
	_say(said if not _undo.is_empty() else "%s\n%s" % [said, tr("STUDIO_STEP_HANDS")])


## Puts a step where it was let go on the timeline.
func move_step(cue: ScreenplayCue, drop: FilmCutter.Drop) -> void:
	_cut(func(draft: ScreenplayDraft) -> int: return FilmCutter.move(draft, stage.timeline, cue, drop))


## Shows on the timeline where a new step, a line of a script, would go while
## it is held at `at`, a global point. Returns whether it can go there.
func hold_step(text: String, at: Vector2) -> bool:
	if not _is_ready_to_play:
		return false
	if text != _new_text or source != _new_source:
		_new_text = text
		_new_source = source
		_new_step = FilmCutter.plan_new(source, text)
	return _new_step != null and _timeline.hold_new(_new_step, at)


## Writes the step held by hold_step() where it is let go. Returns whether
## the film has it now.
func drop_step(text: String, at: Vector2) -> bool:
	if not hold_step(text, at):
		cancel_step()
		return false
	var drop := _timeline.drop_new(_new_step, at)
	return drop != null and _cut(func(draft: ScreenplayDraft) -> int: return FilmCutter.insert(draft, text, _new_step, drop))


## Forgets the step held by hold_step().
func cancel_step() -> void:
	_timeline.cancel_drag()


## Makes a step last until `end`.
func resize_step(cue: ScreenplayCue, end: float) -> void:
	_cut(func(draft: ScreenplayDraft) -> int:
		if cue.kind == ScreenplayCue.MUSIC:
			return FilmCutter.end_music(draft, stage.timeline, cue, end)
		return FilmCutter.resize(draft, cue, end - cue.start))


func remove_step(cue: ScreenplayCue) -> void:
	var line := source.split("\n")[cue.line_number - 1]
	if _cut(func(draft: ScreenplayDraft) -> int: return FilmCutter.remove(draft, stage.timeline, cue)):
		_say(tr("STUDIO_REMOVED_FORMAT") % ScreenplayParser.strip_mark(line))


## Puts the scene with the heading `line_number` before another one's, or
## last when `before` is 0.
func move_scene(line_number: int, before: int) -> void:
	_cut(func(draft: ScreenplayDraft) -> int:
		draft.move_scene_to(_find_scene(draft, line_number), _find_scene(draft, before) if before > 0 else draft.scenes.size())
		return -1)


func remove_scene(line_number: int) -> void:
	var scene := _outline.scenes[_outline.scenes.find_custom(func(each: FilmOutline.Scene) -> bool: return each.line == line_number)].name
	if _cut(func(draft: ScreenplayDraft) -> int:
		draft.remove_scene(_find_scene(draft, line_number))
		return -1):
		_say(tr("STUDIO_REMOVED_FORMAT") % scene)


static func _find_scene(draft: ScreenplayDraft, line_number: int) -> int:
	return draft.scenes.find_custom(func(scene: ScreenplayDraft.Scene) -> bool: return scene.heading == line_number - 1)


# Changes the script by `change`, which returns the line (from 0) of the step
# to be chosen, and shows the film at the time it was at. Returns whether
# anything changed.
func _cut(change: Callable) -> bool:
	if not _is_ready_to_play:
		return false
	_settle()
	var draft := ScreenplayDraft.new(source)
	var line: int = change.call(draft)
	var text := draft.get_text()
	if text == source:
		return false
	if not draft.play.is_valid():
		_say(tr("STUDIO_CANNOT_CUT"), true)
		return false
	var time := stage.time
	_pause()
	_keep_change(text)
	if not _voices.know(text, draft.play):
		_open_source(text, _outline.find_at(time) if time > 0.0 else -1)
		return true
	_restage(text)
	if time > 0.0:
		stage.seek(time)
	else:
		stage.show_poster()
	_timeline.choose_line(line + 1)
	_update_playing()
	_show_time(false)
	_say("")
	return true


# --- Pages ---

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


## Opens the page where characters are looked at, changed and made, at one of
## the film's own. What is changed in the film is one step to undo.
func open_viewer(actor_name: String = "") -> CharacterViewer:
	_pause()
	var draft := ScreenplayDraft.new(source) if screenplay != null else null
	var viewer := CharacterViewer.new(draft)
	add_child(viewer)
	if draft != null:
		draft.changed.connect(func() -> void: ScreenplayShelf.save(file_name, draft.get_text()))
		viewer.closed.connect(func() -> void: _on_edited(draft.get_text(), 0))
		if draft.play.cast.has(actor_name):
			viewer.show_actor(draft.play.cast[actor_name], CharacterSamples.Home.FILM)
	return viewer


# Shows the poster, or the scene `next_scene` when it is not below 0.
func _open_source(text: String, next_scene: int = -1, plays_next: bool = false) -> void:
	source = text
	_next_scene = next_scene
	_plays_next = plays_next
	screenplay = ScreenplayParser.parse(text)
	_opening += 1
	_is_ready_to_play = false
	_look_at = NAN
	is_opening = true
	stage.pause()
	_show_title()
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
	_voices.keep(text, screenplay, voices)
	stage.open(screenplay, voices)
	_is_ready_to_play = true
	is_opening = false
	stage.show_poster()
	var line_count := screenplay.get_spoken_cues().size()
	if voices.size() == line_count:
		_say("")
	else:
		_say("%s. %s" % [tr("STUDIO_VOICED_FORMAT") % [voices.size(), line_count], VoiceSheet.invite(_voice)])
		_can_mend_voice = _voice != null
	_show_film(stage.timeline)
	if next_scene >= 0 and next_scene < _outline.scenes.size():
		go_to_scene(_outline.scenes[next_scene].line)
		if _plays_next:
			toggle_play()


func _show_film(plan: StageTimeline, is_changed: bool = false) -> void:
	_outline = FilmOutline.new(plan) if plan != null else null
	# Not the film before, under the problems of this one.
	_picture.visible = plan != null
	_hands.let_go()
	_hands.is_enabled = plan != null
	var names: Array[String] = []
	if plan != null:
		names.assign(screenplay.cast.keys())
	_tray.show_cast(names)
	_tray.visible = not names.is_empty() and not _is_expanded
	_timeline.show_film(plan, _outline, source, is_changed)
	if _scene_list != null:
		_scene_list.show_film(_outline)
	_transport.set_length(plan.total_seconds if plan != null else 0.0)
	_update_playing()


func _show_title() -> void:
	_title_button.text = screenplay.title if screenplay.title != "" else file_name


# With a voice at last, the film is opened again to get the missing ones.
func _on_status_input(event: InputEvent) -> void:
	if not _can_mend_voice or not StudioKit.is_tap(event):
		return
	_pause()
	var sheet := VoiceSheet.new()
	sheet.closed.connect(func() -> void:
		if sheet.has_spoken:
			_open_source(source))
	add_child(sheet)


func _say(text: String, is_problem: bool = false) -> void:
	_can_mend_voice = false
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
		_keep_change(text)
		var opening := _opening + 1
		await _open_source(text)
		# Another film or page may have been opened while voices loaded.
		if opening != _opening or not is_inside_tree() or _has_open_page():
			return
	if scene_line > 0 and _is_ready_to_play:
		stage.seek_scene(scene_line)
		stage.play()
		_update_playing()


func _update_playing() -> void:
	_transport.show_state(_is_ready_to_play, stage.is_playing)
	if not stage.is_seeking() and is_nan(_look_at):
		_picture.hold(false)
	_wake()
	# Film motion needs every frame; a paused stage needs none.
	AppLifecycleService.hold_full_frame_rate(self, stage.is_playing)


func _show_time(follows: bool = true) -> void:
	# The stage keeps the time of the film before until the next one opens.
	var time := stage.time if _outline != null else 0.0
	_transport.show_time(time)
	_timeline.show_time(time, follows)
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
	_settle()
	stage.pause()
	_update_playing()


func _has_open_page() -> bool:
	return get_children().any(func(child: Node) -> bool:
		return child is StudioSheet and not child.is_queued_for_deletion())


# --- Layout ---

func _make_header() -> HBoxContainer:
	_title_button = StudioKit.make_field_button("", _open_library)
	_title_button.clip_text = true
	_title_button.add_theme_font_override(&"font", StudioTheme.BOLD)
	_title_button.tooltip_text = "STUDIO_LIBRARY"
	_title_button.tooltip_auto_translate_mode = Node.AUTO_TRANSLATE_MODE_ALWAYS
	StudioKit.set_icon(_title_button, &"down", true)
	_ratio_button = StudioKit.make_icon_button(&"tall", "STUDIO_CHANGE_RATIO", change_ratio)
	_undo_button = StudioKit.make_icon_button(&"undo", "STUDIO_UNDO", undo)
	_undo_button.visible = false
	return StudioKit.make_row([
		_title_button, _undo_button, _ratio_button, StudioKit.make_icon_button(&"add", "STUDIO_NEW", _create_new), StudioKit.make_icon_button(&"games", "STUDIO_GAMES", _open_games),
	])


func _set_up_picture() -> void:
	stage.theme = StudioTheme.make_film_theme()
	_stage_box.add_child(_picture)
	_stage_box.add_child(_hands)
	_status.mouse_filter = Control.MOUSE_FILTER_STOP
	_status.gui_input.connect(_on_status_input)
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER


func _add_commands() -> void:
	_commands.add_theme_constant_override(&"separation", 4)
	_commands.add_child(_desk.make_grip(DeskLayout.COMMANDS))
	for command: Array in [
		[&"script", "STUDIO_EDIT", edit], [&"person", "STUDIO_VIEWER", open_viewer], [&"template", "STUDIO_TEMPLATES", _open_templates], [&"import", "STUDIO_IMPORT", _open_import],
		[&"agent", "STUDIO_AGENT", _open_agent_export], [&"film", "STUDIO_EXPORT", _open_export],
	]:
		_commands.add_child(StudioKit.make_icon_button(command[0], command[1], command[2], 0.0))
	# The one red light of the studio: this films.
	for state: StringName in [&"icon_normal_color", &"icon_hover_color", &"icon_pressed_color", &"icon_hover_pressed_color"]:
		(_commands.get_child(-1) as Button).add_theme_color_override(state, StudioTheme.TALLY)


func _connect_controls() -> void:
	_stage_box.resized.connect(_fit_stage)
	_hands.tapped.connect(toggle_play)
	_hands.drag_begun.connect(_pause)
	_hands.actor_put.connect(put_actor)
	_tray.actor_moved.connect(func(_actor_name: String, at: Vector2) -> void: _hands.hover(at))
	_tray.actor_dropped.connect(_hands.drop)
	_tray.drag_cancelled.connect(_hands.cancel)
	_tray.name_pressed.connect(open_viewer)
	stage.finished.connect(_update_playing)
	_transport.play_pressed.connect(toggle_play)
	_transport.replay_pressed.connect(_replay)
	_transport.scene_step_pressed.connect(step_scene)
	_transport.expand_pressed.connect(_toggle_expanded)
	_timeline.scene_picked.connect(go_to_scene)
	_timeline.time_picked.connect(look_at_time)
	_timeline.cue_picked.connect(_show_step)
	_timeline.cue_moved.connect(move_step)
	_timeline.cue_resized.connect(resize_step)
	_timeline.cue_removed.connect(remove_step)
	_timeline.scene_moved.connect(move_scene)
	_timeline.scene_removed.connect(remove_scene)


# The list of scenes is there only where the window has room for it.
func _arrange() -> void:
	var is_wide := size.x > size.y
	if is_wide and _scene_list == null:
		_scene_list = SceneList.new()
		_scene_list.scene_picked.connect(go_to_scene)
		_scene_list.add_grip(_desk.make_grip(DeskLayout.SCENES))
		_scene_list.show_film(_outline)
	_desk.scenes = _scene_list if is_wide else null
	_desk.arrange(is_wide, _is_expanded)
	if not is_wide and _scene_list != null:
		_scene_list.queue_free()
		_scene_list = null
	_status.visible = _status.text != "" and not _is_expanded
	_tray.visible = _tray.has_names() and not _is_expanded
	_show_time()


func _toggle_expanded() -> void:
	_is_expanded = not _is_expanded
	_transport.show_expanded(_is_expanded)
	_arrange()


# The largest stage of the script's shape that fits the box.
func _fit_stage() -> void:
	var frame := Vector2(screenplay.get_frame_size() if screenplay != null else Screenplay.FRAME_SIZES[&"ratio.tall"])
	var fit := minf(_stage_box.size.x / frame.x, _stage_box.size.y / frame.y)
	_picture.size = (frame * fit).floor()
	_picture.position = ((_stage_box.size - _picture.size) / 2.0).floor()
