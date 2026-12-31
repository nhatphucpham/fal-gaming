class_name StudioScreen
extends StudioFilm
## The studio, the app's only screen: the open film (StudioFilm) on the
## picture, its scenes and tracks on a timeline below, the library of what
## can be put into it on the left and, on the right, everything about what is
## chosen. On a tall window the library's tabs lie at the bottom, and
## library and inspector open over the timeline. The writer may drag the
## panels elsewhere (StudioDesk).

const MARGIN: int = 16
const MAX_PROBLEMS: int = 4
## The frames a film can have, in the order the header's button goes through.
const RATIO_ICONS: Dictionary[StringName, StringName] = {&"ratio.tall": &"tall", &"ratio.wide": &"wide", &"ratio.square": &"square"}
const RATIO_HINTS: Dictionary[StringName, String] = {&"ratio.tall": "STUDIO_RATIO_TALL", &"ratio.wide": "STUDIO_RATIO_WIDE", &"ratio.square": "STUDIO_RATIO_SQUARE"}
## Beside each other, those who come into a scene one after another.
const FREE_PLACES: Array[float] = [0.0, -60.0, 60.0, -30.0, 30.0, -90.0, 90.0]
const NEIGHBOUR_ROOM: float = 22.0

var _title_button: PressButton
var _ratio_button: PressButton
var _undo_button: PressButton
var _redo_button: PressButton
var _tune_button: PressButton
## Seen only while there is a newer version.
var _update_button: PressButton
var _status := Label.new()
var _transport := StudioTransport.new()
var _timeline := FilmTimeline.new()
var _board := StudioBoard.new(_picture)
var _hands := _board.hands
var _rail := ToolRail.new()
var _library := LibraryPanel.new()
var _inspector := Inspector.new()
var _desk := StudioDesk.new()
var _stills := StillPainter.new()
var _updater := AppUpdater.new()
var _packs := PackDesk.new(_lay_over)
var _is_expanded: bool = false
## The status says why lines are silent; a tap on it leads on.
var _can_mend_voice: bool = false
## The status says how far the voices are.
var _is_telling_progress: bool = false
## The character that is chosen, "" for none; a chosen step is the
## timeline's.
var _actor: String = ""
## The step held over the timeline from elsewhere, and what it was made from.
var _new_step: ScreenplayCue
var _new_text: String = ""
var _new_source: String = ""


func _ready() -> void:
	theme = StudioTheme.create()
	_voice = get_node_or_null(^"/root/Voice")
	_timeline.voices = _voices
	_library.script_panel.voices = _voices
	var ground := ColorRect.new()
	ground.color = StudioTheme.GROUND
	ground.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(ground)
	add_child(_stills)
	_updater.changed.connect(_on_update_changed)
	add_child(_updater)
	AssetFiles.clear_unpacked()
	get_window().files_dropped.connect(take_files)
	_desk.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, MARGIN)
	add_child(_desk)
	_set_up_panels()
	_connect_playing()
	_connect_changing()
	_open_tab(LibraryShelves.PEOPLE if size.x > size.y else &"")
	_desk.is_inspector_open = size.x > size.y
	resized.connect(_arrange)
	_arrange()
	_open_latest()


func _input(event: InputEvent) -> void:
	# The browser allows sound only after a gesture: the first one is it.
	if not Sound.is_unlocked() and (event is InputEventMouseButton or event is InputEventScreenTouch or event is InputEventKey):
		Sound.unlock()
	# What is being written is written once something else is pressed: the
	# buttons do not take the focus from it.
	var press := event as InputEventMouseButton
	var writing := get_viewport().gui_get_focus_owner()
	if press != null and press.pressed and (writing is TextEdit or writing is LineEdit) and not writing.get_global_rect().has_point(press.position):
		writing.release_focus()


# Space plays, the arrows change scene; not while a page lies on top.
func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key == null or not key.pressed or key.echo or _has_open_page():
		return
	match key.keycode:
		KEY_Z when key.is_command_or_control_pressed():
			if key.shift_pressed:
				redo()
			else:
				undo()
		KEY_Y when key.is_command_or_control_pressed():
			redo()
		KEY_SPACE:
			toggle_play()
		KEY_LEFT:
			step_scene(-1)
		KEY_RIGHT:
			step_scene(1)
		KEY_DELETE, KEY_BACKSPACE when _timeline.get_chosen() != null or _actor != "":
			_remove_chosen()
		KEY_ESCAPE when _is_expanded:
			_toggle_expanded()
		KEY_ESCAPE:
			_choose_actor("")
		_:
			return
	get_viewport().set_input_as_handled()


# --- The film's frame and characters ---

## Gives the film the next frame, tall, wide or square: writes it into the
## script and shows the same scene in it.
func change_ratio() -> void:
	if screenplay != null:
		var ids := RATIO_ICONS.keys()
		set_ratio(ids[(ids.find(screenplay.ratio_id) + 1) % ids.size()])


func set_ratio(ratio_id: StringName) -> void:
	if screenplay == null or ratio_id == screenplay.ratio_id:
		return
	var draft := ScreenplayDraft.new(source)
	_write_ratio(draft, ratio_id)
	_keep_change(draft.get_text())
	# Pressed again while voices load, it is still the scene of before.
	if _outline != null:
		_open_source(draft.get_text(), _outline.find_at(get_moment()) if get_moment() > 0.0 else -1, stage.is_playing or _plays_after_look)
	else:
		_open_source(draft.get_text(), _next_scene, _plays_next)


static func _write_ratio(draft: ScreenplayDraft, ratio_id: StringName) -> void:
	var phrase: String = ScreenplayVocabulary.load_default().ratios.find_key(ratio_id)
	draft.set_setting(&"command.ratio", "Khung: %s" % phrase)


## Makes a character stand at `x` of the stage from the moment shown on, by
## writing it into the script.
func put_actor(actor_name: String, x: float) -> void:
	if not _is_ready_to_play or not screenplay.cast.has(actor_name):
		return
	var draft := ScreenplayDraft.new(source)
	var shown := get_moment()
	# From the poster it is where they first stand in the film.
	var time := shown if shown > 0.0 else StageBlocking.find_first_time(stage.timeline, actor_name)
	var moment := StageMoment.new(source, stage.timeline, time if shown > 0.0 else time + SCENE_LOOK_SEC)
	var line := StageBlocking.put(draft, stage.timeline, actor_name, x, time, shown <= 0.0)
	_pause()
	_keep_change(draft.get_text())
	_restage(draft.get_text(), draft.play)
	_return_to(moment.find_in(source, stage.timeline, StageBlocking.find_arrival(stage.timeline, line)))
	_say(tr("STUDIO_PUT_FORMAT") % [actor_name, ScreenplayParser.strip_mark(draft.lines[line])])


# --- By the timeline ---

func _show_step(cue: ScreenplayCue) -> void:
	_actor = ""
	if cue == null:
		_say("")
		_show_chosen()
		return
	look_at_time(_find_seen(cue))
	# The inspector says what it is, and whoever has changed something knows
	# how that is done.
	var lines: PackedStringArray = []
	if not _desk.is_inspector_open:
		lines.append(ScreenplayParser.strip_mark(source.split("\n")[cue.line_number - 1]))
	if _undo.is_empty():
		lines.append(tr("STUDIO_STEP_HANDS"))
	_say("\n".join(lines))
	_show_chosen()


# When a step is seen: out of the dark a scene begins with.
func _find_seen(cue: ScreenplayCue) -> float:
	var scene := _outline.scenes[_outline.find_at(cue.start)]
	return maxf(cue.start, minf(scene.start + SCENE_LOOK_SEC, scene.end - SCENE_END_MARGIN_SEC))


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
		if cue.is_loop():
			return FilmCutter.end_loop(draft, stage.timeline, cue, end)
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


# --- From the library ---

## Puts something of the library into the film at the moment shown; `at`, a
## global point, is where it was let go, INF when it was only tapped.
func add_item(item: LibraryItem, at: Vector2 = Vector2.INF) -> void:
	if not _is_ready_to_play:
		return
	if at != Vector2.INF:
		_settle()
	match item.kind:
		LibraryItem.Kind.ACTOR:
			_add_actor(item.line, _hands.drop(at) if at != Vector2.INF else NAN)
		LibraryItem.Kind.PLACE:
			_cut(func(draft: ScreenplayDraft) -> int:
				FilmAdder.set_place(draft, _find_shown_scene(draft), item.line)
				return -1)
		LibraryItem.Kind.SCENE:
			_add_scene(func(draft: ScreenplayDraft) -> int: return FilmAdder.add_scene(draft, item.line, _find_shown_scene(draft)))
		LibraryItem.Kind.STEP:
			var text := _fill_in(item, _hands.find_actor(at) if at != Vector2.INF else "")
			if text != "" and _cut(func(draft: ScreenplayDraft) -> int: return FilmAdder.add_step(draft, stage.timeline, text, get_moment())):
				_look_at_chosen()


## A scene like the last one after it, to be filled.
func add_scene() -> void:
	if not _is_ready_to_play:
		return
	var places: Dictionary[String, float] = {}
	for actor_name: String in _list_present():
		places[actor_name] = stage.get_actor_x(actor_name)
	_add_scene(func(draft: ScreenplayDraft) -> int: return FilmAdder.add_empty_scene(draft, places))


# Goes to the scene whose heading `add` returns.
func _add_scene(add: Callable) -> void:
	var line := [0]
	if _cut(func(draft: ScreenplayDraft) -> int:
		line[0] = add.call(draft)
		return -1):
		go_to_scene(line[0] + 1)


func _add_actor(line: String, x: float) -> void:
	_settle()
	var added := [""]
	var draft := ScreenplayDraft.new(source)
	added[0] = FilmAdder.add_actor(draft, line)
	if is_nan(x) and stage.has_actor(added[0]) and stage.time > 0.0:
		_choose_actor(added[0])
		return
	if is_nan(x):
		x = _find_free_place()
	_change_at_once(func() -> void:
		if draft.get_text() != source:
			var time := stage.time
			_keep_change(draft.get_text())
			_restage(draft.get_text(), draft.play)
			_return_to(time)
		put_actor(added[0], x))
	_choose_actor(added[0])


func _find_free_place() -> float:
	var present := _list_present()
	for x: float in FREE_PLACES:
		if present.all(func(actor_name: String) -> bool: return absf(stage.get_actor_x(actor_name) - x) > NEIGHBOUR_ROOM):
			return x
	return 0.0


# Those to be seen in the scene shown.
func _list_present() -> Array[String]:
	_settle()
	var present: Array[String] = []
	for actor_name: String in screenplay.cast:
		if stage.time > 0.0 and stage.get_actor_rect(actor_name).has_area():
			present.append(actor_name)
	return present


# The line of a step with whoever it is about: the one it was dropped on,
# the chosen one, or somebody who is there. "" without anybody.
func _fill_in(item: LibraryItem, dropped_on: String) -> String:
	if not item.line.contains("%s"):
		return item.line
	var who := dropped_on if dropped_on != "" else _actor
	if who == "":
		var present := _list_present()
		present.append_array(screenplay.cast.keys())
		who = present[0] if not present.is_empty() else ""
	if who == "":
		_say(tr("STUDIO_NEEDS_CAST"), true)
		return ""
	return item.line % who


func _find_shown_scene(draft: ScreenplayDraft) -> int:
	var index := _outline.find_at(get_moment())
	return _find_scene(draft, _outline.scenes[index].line) if index >= 0 else -1


func _hold_item(item: LibraryItem, at: Vector2) -> void:
	if item.kind == LibraryItem.Kind.ACTOR:
		_settle()
		_hands.hover(at)
	elif item.kind == LibraryItem.Kind.STEP and _timeline.is_visible_in_tree():
		if _timeline.get_global_rect().has_point(at):
			hold_step(_fill_in(item, ""), at)
		else:
			cancel_step()


func _drop_item(item: LibraryItem, at: Vector2) -> void:
	if item.kind == LibraryItem.Kind.STEP and _timeline.is_visible_in_tree() and _timeline.get_global_rect().has_point(at):
		if drop_step(_fill_in(item, ""), at):
			_look_at_chosen()
		return
	cancel_step()
	if _board.get_global_rect().has_point(at):
		add_item(item, at)


# --- What is chosen ---

func _choose_actor(actor_name: String) -> void:
	_actor = actor_name
	_timeline.choose_line(0)
	_show_chosen()


func _look_at_chosen() -> void:
	var cue := _timeline.get_chosen()
	if cue != null:
		look_at_time(minf(_find_seen(cue) + minf(cue.seconds * 0.5, 0.5), cue.get_end()))


# The frame and the tools on the picture, and the inspector.
func _show_chosen() -> void:
	if _is_cutting:
		return
	if not _is_ready_to_play or stage.is_playing:
		_board.choose("")
		_board.show_tools("", [])
		if not _is_ready_to_play:
			_inspector.show_nothing()
		return
	var is_there := not is_looking()
	if _actor != "" and not (screenplay.cast.has(_actor) and (stage.has_actor(_actor) or not is_there)):
		_actor = ""
	var cue := _timeline.get_chosen()
	# Until the new picture is there, what lies over the old one stays.
	if is_there or _actor == "":
		_board.choose(_actor)
	if _actor != "":
		_board.show_tools(_actor, _list_actor_tools())
	elif cue != null:
		_board.show_tools(tr(StepForm.TITLES[cue.kind]), _list_step_tools(cue))
	else:
		_board.show_tools("", [])
	if _desk.is_inspector_open and (is_there or _actor != "" or cue != null):
		_fill_inspector(cue)


func _fill_inspector(cue: ScreenplayCue) -> void:
	if _actor != "":
		var present := FilmAdder.find_action(stage.timeline, _actor, get_moment())
		if is_looking():
			_inspector.show_actor(screenplay.cast[_actor], present, NAN, &"")
		else:
			_inspector.show_actor(screenplay.cast[_actor], present, stage.get_actor_x(_actor), stage.get_actor_turn(_actor))
		return
	if cue != null:
		_inspector.show_step(source, cue.line_number - 1)
		return
	var index := maxi(0, _outline.find_at(stage.time))
	var scene := _outline.scenes[index]
	var cast: Array[ScreenplayActor] = []
	for actor_name: String in _list_present():
		cast.append(screenplay.cast[actor_name])
	var is_scene := stage.timeline.cues.any(func(each: ScreenplayCue) -> bool: return each.line_number == scene.line and each.kind == ScreenplayCue.SCENE)
	_inspector.show_scene(source, scene.line - 1 if is_scene else -1, "%d. %s" % [index + 1, scene.name], cast, screenplay.ratio_id)


func _list_actor_tools() -> Array[Array]:
	var actor := screenplay.cast[_actor]
	var tools: Array[Array] = [[&"turn", "STUDIO_FLIP", _flip_actor, StudioChoices.can_do(actor, &"act.turn_left")]]
	if not _desk.is_inspector_open:
		# It has every way to turn; the picture beside it is narrow.
		tools.append([&"turn_round", "STUDIO_TURN", _turn_actor, StudioChoices.can_do(actor, &"act.turn_back")])
	tools.append_array([
		[&"talk", "STUDIO_ADD_LINE", _add_line, true], [&"person", "STUDIO_CHANGE_LOOK", func() -> void: open_viewer(_actor), true],
		[&"remove", "STUDIO_REMOVE_FROM_SCENE", _remove_chosen, true],
	])
	return tools + _list_tune()


func _list_step_tools(cue: ScreenplayCue) -> Array[Array]:
	var tools: Array[Array] = [
		[&"split", "STUDIO_SPLIT", _split_step.bind(cue), FilmAdder.can_split(cue, get_moment())], [&"copy", "STUDIO_COPY", _copy_step.bind(cue), true],
		[&"remove", "STUDIO_REMOVE", _remove_chosen, true],
	]
	return tools + _list_tune()


# The way to the inspector where it is not open.
func _list_tune() -> Array[Array]:
	if _desk.is_inspector_open:
		return []
	return [[&"tune", "STUDIO_PROPERTIES", _toggle_inspector, true]]


func _turn_actor() -> void:
	_cut_for_actor(func(draft: ScreenplayDraft) -> int: return FilmAdder.turn_actor(draft, stage.timeline, _actor, get_moment()))


# To the other side of the picture.
func _flip_actor() -> void:
	_settle()
	_turn_actor_to(&"act.turn_left" if stage.get_actor_turn(_actor) == &"act.turn_right" else &"act.turn_right")


func _turn_actor_to(turn_id: StringName) -> void:
	if is_looking() or turn_id != stage.get_actor_turn(_actor):
		_cut_for_actor(func(draft: ScreenplayDraft) -> int: return FilmAdder.turn_actor_to(draft, stage.timeline, _actor, turn_id, get_moment()))


func _set_action(action: ScreenplayCue) -> void:
	_settle()
	# Its own object is the picture's.
	var wanted := ScreenplayCue.new()
	for told: String in ["kind", "id", "mood_id", "skill_id", "element_id"]:
		wanted.set(told, action.get(told))
	wanted.actor = _actor
	var others := _list_present()
	others.erase(_actor)
	_cut_for_actor(func(draft: ScreenplayDraft) -> int: return FilmAdder.set_action(draft, stage.timeline, wanted, get_moment(), others))


# A change of the script after which the character stays chosen and is seen
# in the middle of what they do now.
func _cut_for_actor(change: Callable) -> void:
	var actor_name := _actor
	if not _cut(change):
		return
	var cue := _timeline.get_chosen()
	_actor = actor_name
	_timeline.choose_line(0)
	if cue != null:
		look_at_time(clampf(get_moment(), minf(cue.start + cue.seconds * 0.4, cue.start + 0.6), cue.get_end() - SCENE_END_MARGIN_SEC))
	_show_chosen()


func _add_line() -> void:
	var text := "%s: %s" % [_actor, tr("STUDIO_NEW_LINE")]
	if _cut(func(draft: ScreenplayDraft) -> int: return FilmAdder.add_step(draft, stage.timeline, text, get_moment())):
		_look_at_chosen()
		_open_inspector(true)


func _split_step(cue: ScreenplayCue) -> void:
	_cut(func(draft: ScreenplayDraft) -> int: return FilmAdder.split_step(draft, stage.timeline, cue, get_moment()))


func _copy_step(cue: ScreenplayCue) -> void:
	if _cut(func(draft: ScreenplayDraft) -> int: return FilmAdder.copy_step(draft, stage.timeline, cue)):
		_look_at_chosen()


func _remove_chosen() -> void:
	if _actor == "":
		remove_step(_timeline.get_chosen())
		return
	var actor_name := _actor
	if _cut(func(draft: ScreenplayDraft) -> int:
		FilmAdder.remove_actor(draft, _find_shown_scene(draft), actor_name)
		return -1):
		_say(tr("STUDIO_REMOVED_FORMAT") % actor_name)


func _write_line(line: int, text: String) -> void:
	_cut(func(draft: ScreenplayDraft) -> int:
		draft.set_line(line, text)
		return line)


# A line of the script was tapped.
func _go_to_line(line_number: int) -> void:
	if not _is_ready_to_play:
		_mend_line(line_number)
		return
	for cue: ScreenplayCue in stage.timeline.cues:
		if cue.line_number != line_number:
			continue
		if cue.kind == ScreenplayCue.SCENE:
			_choose_actor("")
			go_to_scene(line_number)
		else:
			_timeline.choose_line(line_number)
			_show_step(cue)
		return
	for actor: ScreenplayActor in screenplay.cast.values():
		if actor.line_number == line_number:
			open_viewer(actor.name)
			return


# While the script cannot be performed its lines are mended by hand.
func _mend_line(line_number: int) -> void:
	var draft := ScreenplayDraft.new(source)
	var editor := ScreenplayEditor.new()
	editor.text = draft.lines[line_number - 1]
	editor.heading = draft.problems.get(line_number - 1, tr("STUDIO_EDIT"))
	editor.closed.connect(func(text: String) -> void:
		draft.set_line(line_number - 1, ScreenplayWriter.clean_text(text))
		_on_edited(draft.get_text(), 0))
	add_child(editor)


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


# `scene_line` is the heading of the scene the writer asked to see, or 0.
func _on_edited(text: String, scene_line: int) -> void:
	# The writer's own characters may be others now.
	_fill_library()
	if text != source:
		_keep_change(text)
		_open_source(text)
	if scene_line > 0 and _is_ready_to_play:
		stage.seek_scene(scene_line)
		stage.play()
		_update_playing()


func open_home() -> HomePage:
	var home := HomePage.new(file_name)
	home.film_picked.connect(open_file)
	home.new_requested.connect(_create_new)
	home.closed.connect(_leave_deleted)
	home.import_requested.connect(_open_import)
	_lay_over(home)
	return home


# The open film may have been deleted on the first page.
func _leave_deleted() -> void:
	if not ScreenplayShelf.list_files().has(file_name):
		_open_latest()


func _open_latest() -> void:
	var files := ScreenplayShelf.list_recent()
	if files.is_empty():
		add_script(ScreenplayShelf.TEMPLATE)
	else:
		open_file(files[0])


func _create_new(ratio_id: StringName) -> void:
	var draft := ScreenplayDraft.new(ScreenplayShelf.TEMPLATE)
	_write_ratio(draft, ratio_id)
	add_script(draft.get_text())


# What is said once for the whole film.
func _open_film_form() -> void:
	if screenplay == null:
		return
	var draft := ScreenplayDraft.new(source)
	var form := FilmForm.new(draft)
	form.closed.connect(func() -> void: _on_edited(draft.get_text(), 0))
	_lay_over(form)


func _open_import() -> void:
	var sheet := ImportSheet.new()
	sheet.chosen.connect(add_script)
	_lay_over(sheet)


# The open film may use the prop or sound that came or went. It is shown where
# it now is, also when its file was dropped while another tab was open.
func _on_own_changed(tab: StringName) -> void:
	if size.x > size.y:
		_open_tab(tab)
	else:
		_fill_library()
	_open_source(source)


func _open_agent_export() -> void:
	_lay_over(AgentSheet.new(source, file_name.get_basename()))


func _open_export() -> void:
	# Else the page already says what is wrong, or that it is loading.
	if _is_ready_to_play:
		# Not while the stage here is still at work.
		_settle()
		# Read anew: the stage here goes on planning its own as voices come.
		var sheet := ExportSheet.new(ScreenplayParser.parse(source))
		sheet.closed.connect(func() -> void:
			if sheet.has_bought:
				_open_source(source))
		_lay_over(sheet)


func _lay_over(sheet: StudioSheet) -> void:
	_pause()
	add_child(sheet)


func _open_sounds(paths: PackedStringArray = []) -> void:
	var sheet := SoundSheet.new(paths)
	sheet.changed.connect(_on_own_changed.bind(LibraryShelves.SOUNDS))
	sheet.files_brought.connect(take_files)
	sheet.closed.connect(AssetFiles.clear_unpacked)
	_lay_over(sheet)


## Props and sounds of the user's own, dropped onto the window or chosen, as
## files or in zip files.
func take_files(paths: PackedStringArray) -> void:
	var found := AssetFiles.gather(paths)
	_packs.take(found.props, found.problems)
	_take_sounds(found.sounds)


func _take_sounds(sounds: PackedStringArray) -> void:
	if sounds.is_empty():
		return
	for child: Node in get_children():
		if child is SoundSheet and not child.is_queued_for_deletion():
			(child as SoundSheet).take(sounds)
			return
	_open_sounds(sounds)


func _has_open_page() -> bool:
	return get_children().any(func(child: Node) -> bool:
		return child is StudioSheet and not child.is_queued_for_deletion())


# --- What the film tells ---

func _on_film_shown(plan: StageTimeline, is_changed: bool) -> void:
	_title_button.text = screenplay.title if screenplay.title != "" else file_name
	StudioKit.set_icon(_ratio_button, RATIO_ICONS[screenplay.ratio_id])
	_board.fit(screenplay.get_frame_size())
	_hands.let_go()
	_hands.is_enabled = plan != null
	if not is_changed:
		_actor = ""
	_timeline.show_film(plan, _outline, source, is_changed)
	_library.script_panel.show_script(source, plan, is_changed)
	_fill_library()
	_transport.set_length(plan.total_seconds if plan != null else 0.0)


func _on_voices_shown(plan: StageTimeline) -> void:
	_timeline.show_voices(plan, _outline)
	_library.script_panel.show_voices()
	_transport.set_length(plan.total_seconds)


func _is_timeline_held() -> bool:
	return _timeline.is_held()


func _on_time_shown(time: float, follows: bool) -> void:
	_transport.show_time(time)
	_timeline.show_time(time, follows)
	_library.script_panel.show_time(time)
	if not stage.is_playing and not is_looking():
		_show_chosen()


func _on_playing_changed() -> void:
	_transport.show_state(_is_ready_to_play, stage.is_playing or _plays_after_look)
	_stills.is_held = stage.is_playing
	_show_chosen()


func _on_changes_counted() -> void:
	_undo_button.disabled = _undo.is_empty()
	_redo_button.disabled = _redo.is_empty()


func _let_go() -> void:
	_hands.cancel()


func _choose_line(line_number: int) -> void:
	_timeline.choose_line(line_number)
	if line_number > 0:
		_actor = ""


func _say(text: String, is_problem: bool = false) -> void:
	_can_mend_voice = false
	_is_telling_progress = false
	_status.text = text
	_status.theme_type_variation = &"ProblemLabel" if is_problem else &"DimLabel"
	_status.visible = text != "" and not _is_expanded


func _say_progress(text: String) -> void:
	if _status.text == "" or _is_telling_progress:
		_say(text)
		_is_telling_progress = true


func _say_silent(text: String) -> void:
	_say(text)
	_can_mend_voice = _voice != null


# A line that says why voices are missing leads to where that is mended.
func _on_status_input(event: InputEvent) -> void:
	if _can_mend_voice and StudioKit.is_tap(event):
		open_settings()


## Opens the settings; the film is read again when they gave it voices.
func open_settings() -> void:
	var sheet := SettingsSheet.new(_updater.installed_version if _updater.is_supported else "")
	sheet.update_requested.connect(open_update)
	sheet.closed.connect(func() -> void:
		if sheet.has_spoken:
			_open_source(source))
	_lay_over(sheet)


## Opens the page of the newer version, which asks for one if none is known.
func open_update() -> void:
	_lay_over(UpdateSheet.new(_updater))


func _on_update_changed() -> void:
	_update_button.visible = _updater.has_update()
	_update_button.text = tr("STUDIO_UPDATE_FOUND_FORMAT") % _updater.version


func _show_problems() -> void:
	var lines := screenplay.problems.slice(0, MAX_PROBLEMS)
	if screenplay.problems.size() > MAX_PROBLEMS:
		lines.append(tr("STUDIO_MORE_FORMAT") % (screenplay.problems.size() - MAX_PROBLEMS))
	_say("\n".join(lines) if not lines.is_empty() else tr("STUDIO_EMPTY"), true)


# --- Layout ---

func _set_up_panels() -> void:
	stage.theme = StudioTheme.make_film_theme()
	_status.mouse_filter = Control.MOUSE_FILTER_STOP
	_status.gui_input.connect(_on_status_input)
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_rail.add_child(_desk.make_grip(DeskLayout.COMMANDS))
	_timeline.add_grip(_desk.make_grip(DeskLayout.TIMELINE))
	_inspector.add_grip(_desk.make_grip(DeskLayout.INSPECTOR))
	_desk.set_up(_make_header(), _board, [_status], _transport)
	_desk.commands = _rail
	_desk.library = _library
	_desk.inspector = _inspector
	_desk.timeline = _timeline


func _make_header() -> HBoxContainer:
	_title_button = StudioKit.make_field_button("", _open_film_form)
	_title_button.clip_text = true
	_title_button.theme_type_variation = &"QuietButton"
	_title_button.add_theme_font_override(&"font", StudioTheme.BOLD)
	_title_button.tooltip_text = "STUDIO_FILM"
	_title_button.tooltip_auto_translate_mode = Node.AUTO_TRANSLATE_MODE_ALWAYS
	StudioKit.set_icon(_title_button, &"edit")
	_title_button.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_undo_button = StudioKit.make_icon_button(&"undo", "STUDIO_UNDO", undo)
	_redo_button = StudioKit.make_icon_button(&"redo", "STUDIO_REDO", redo)
	_ratio_button = StudioKit.make_icon_button(&"tall", "STUDIO_CHANGE_RATIO", change_ratio)
	_tune_button = StudioKit.make_icon_button(&"tune", "STUDIO_PROPERTIES", _toggle_inspector)
	_update_button = StudioKit.make_icon_text_button(&"import", "STUDIO_UPDATE", open_update)
	_update_button.theme_type_variation = &"PrimaryButton"
	_update_button.size_flags_horizontal = Control.SIZE_FILL
	_update_button.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	_update_button.visible = false
	var film := StudioKit.make_icon_button(&"film", "STUDIO_EXPORT", _open_export)
	# The one red light of the studio: this films.
	for state: StringName in [&"icon_normal_color", &"icon_hover_color", &"icon_pressed_color", &"icon_hover_pressed_color"]:
		film.add_theme_color_override(state, StudioTheme.TALLY)
	var header := StudioKit.make_row([
		StudioKit.make_icon_button(&"home", "STUDIO_HOME", open_home), _title_button, _update_button, _undo_button, _redo_button, _ratio_button, _tune_button,
		StudioKit.make_icon_button(&"settings", "STUDIO_SETTINGS", open_settings), film,
	])
	header.add_theme_constant_override(&"separation", 2)
	return header


func _connect_playing() -> void:
	_hands.touched.connect(_settle)
	_hands.tapped.connect(_on_picture_tapped)
	_hands.drag_begun.connect(func(actor_name: String) -> void:
		_pause()
		_choose_actor(actor_name))
	_hands.actor_moved.connect(func(x: float) -> void:
		_board.redraw_mark()
		_inspector.show_place(x))
	_hands.actor_put.connect(put_actor)
	stage.finished.connect(_update_playing)
	_transport.play_pressed.connect(toggle_play)
	_transport.replay_pressed.connect(_replay)
	_transport.scene_step_pressed.connect(step_scene)
	_transport.expand_pressed.connect(_toggle_expanded)
	_timeline.scene_picked.connect(func(line_number: int) -> void:
		_choose_actor("")
		go_to_scene(line_number))
	_timeline.time_picked.connect(look_at_time)
	_timeline.cue_picked.connect(_show_step)
	_timeline.cue_moved.connect(move_step)
	_timeline.cue_resized.connect(resize_step)
	_timeline.cue_removed.connect(remove_step)
	_timeline.scene_moved.connect(move_scene)
	_timeline.scene_removed.connect(remove_scene)


func _connect_changing() -> void:
	_rail.tab_changed.connect(_open_tab)
	_library.close_pressed.connect(_open_tab.bind(&""))
	_library.item_tapped.connect(add_item)
	_library.item_moved.connect(_hold_item)
	_library.item_dropped.connect(_drop_item)
	_library.drag_cancelled.connect(func() -> void:
		cancel_step()
		_hands.cancel())
	_packs.changed.connect(_on_own_changed.bind(LibraryShelves.PROPS))
	_packs.said.connect(_say)
	_packs.files_brought.connect(take_files)
	_library.script_panel.line_picked.connect(_go_to_line)
	_inspector.close_pressed.connect(_toggle_inspector)
	_inspector.line_written.connect(_write_line)
	_inspector.action_picked.connect(_set_action)
	_inspector.turn_picked.connect(_turn_actor_to)
	_inspector.place_moved.connect(func(x: float) -> void:
		_settle()
		stage.hold_actor(_actor, x)
		_board.redraw_mark())
	_inspector.place_set.connect(func(x: float) -> void: put_actor(_actor, x))
	_inspector.look_requested.connect(open_viewer)
	_inspector.actor_picked.connect(_choose_actor)
	_inspector.ratio_picked.connect(set_ratio)
	_inspector.page_requested.connect(add_child)


func _on_picture_tapped(actor_name: String) -> void:
	if stage.is_playing or actor_name == "" and _actor == "" and _timeline.get_chosen() == null:
		toggle_play()
	else:
		_choose_actor(actor_name)


# "" closes the library.
func _open_tab(tab: StringName) -> void:
	_rail.tab = tab
	_desk.is_library_open = tab != &""
	StudioKit.empty(_library.tools)
	StudioKit.empty(_library.lead)
	var tools: Array[Array] = []
	match tab:
		LibraryShelves.PEOPLE:
			tools = [[&"add_person", "STUDIO_NEW_CHARACTER", open_viewer]]
		LibraryShelves.SCENES:
			tools = [[&"add_scene", "STUDIO_ADD_SCENE", add_scene]]
		LibraryShelves.SCRIPT:
			tools = [[&"edit", "STUDIO_WRITE_SCRIPT", edit], [&"import", "STUDIO_IMPORT", _open_import], [&"agent", "STUDIO_AGENT", _open_agent_export]]
	for tool: Array in tools:
		_library.tools.add_child(StudioKit.make_icon_button(tool[0], tool[1], tool[2], 52.0))
	# A browser keeps nothing from files.
	var ways_in: Dictionary[StringName, Array] = {LibraryShelves.PROPS: ["STUDIO_PACKS", _packs.open_list], LibraryShelves.SOUNDS: ["STUDIO_SOUNDS", _open_sounds]}
	if ways_in.has(tab) and not OS.has_feature("web"):
		var add_button := StudioKit.make_icon_text_button(&"add", ways_in[tab][0], ways_in[tab][1])
		add_button.theme_type_variation = &"PrimaryButton"
		_library.lead.add_child(add_button)
	_library.lead.visible = _library.lead.get_child_count() > 0
	_arrange()
	_fill_library()


func _fill_library() -> void:
	if _rail.tab != &"":
		_library.show_tab(_rail.tab, screenplay)


func _toggle_inspector() -> void:
	_open_inspector(not _desk.is_inspector_open)


# On a tall window there is room for one of the two panels.
func _open_inspector(is_open: bool) -> void:
	_desk.is_inspector_open = is_open
	if is_open and size.x <= size.y:
		# What was said about the timeline is not of use without it.
		_say("")
		_open_tab(&"")
	_arrange()
	_show_chosen()


func _arrange() -> void:
	var is_wide := size.x > size.y
	if not is_wide and _desk.is_library_open:
		_desk.is_inspector_open = false
	for button: Control in [_ratio_button, _tune_button]:
		button.visible = is_wide
	_tune_button.theme_type_variation = &"PrimaryButton" if _desk.is_inspector_open else &"QuietButton"
	_inspector.set_over_timeline(not is_wide)
	_board.has_room = is_wide and not _is_expanded
	_desk.arrange(is_wide, _is_expanded)
	_status.visible = _status.text != "" and not _is_expanded
	_show_time()


func _toggle_expanded() -> void:
	_is_expanded = not _is_expanded
	_transport.show_expanded(_is_expanded)
	_arrange()
