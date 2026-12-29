extends SceneTree

# Headless test of the panels around the picture: what is tapped in or
# dragged from the library, set in the inspector, picked over the picture and
# tapped in the script ends up as lines of the script, each one step to undo,
# and the home page begins films.

const TEST_DIR: String = "user://screenplays_studio_layout_test"
const LAYOUT_PATH: String = "user://studio_layout_panels_test.json"
const CAST: String = "Nhân vật Lan: nữ, kiếm\nNhân vật Hùng: nam, kiếm\n"
const FILM: String = CAST + """Cảnh: rừng trúc
+ Lan đứng sẵn chỗ -40
+ Hùng đứng sẵn chỗ 40
Lan: Ai đứng đó vậy hả?
Hùng cúi chào
Cảnh: làng quê
Lan đứng sẵn bên trái
Chờ: 2
"""

var _failures: int = 0


# The choices instead of buttons for them.
class EveryChoice extends StepFields:
	var choices: Array[Callable] = []

	func add_choice(_label: String, groups: Array[ChoiceSheet.Group], _value: Variant, apply: Callable) -> void:
		for group: ChoiceSheet.Group in groups:
			for phrase: String in group.choices:
				choices.append(apply.bind(group.choices[phrase]))


func _initialize() -> void:
	await process_frame
	(root.get_node(^"Voice") as VoiceService).enabled = false
	ScreenplayShelf.user_dir = TEST_DIR
	DeskLayout.path = LAYOUT_PATH
	DirAccess.remove_absolute(LAYOUT_PATH)
	_test_shelves()
	_test_props()
	var studio := await _open(Vector2i(2275, 1280))
	await _test_library(studio)
	await _test_actor(studio)
	await _test_step(studio)
	await _test_choices(studio)
	await _test_script(studio)
	await _test_scene(studio)
	await _test_home(studio)
	studio.queue_free()
	await process_frame
	await _test_tall()
	DirAccess.remove_absolute(LAYOUT_PATH)
	for file_name: String in DirAccess.get_files_at(TEST_DIR):
		DirAccess.remove_absolute(TEST_DIR.path_join(file_name))
	DirAccess.remove_absolute(TEST_DIR)
	print("studio_layout_test: %s" % ("OK" if _failures == 0 else "%d failures" % _failures))
	quit(1 if _failures > 0 else 0)


func _check(condition: bool, what: String) -> void:
	if not condition:
		_failures += 1
		printerr("FAIL: %s" % what)


func _open(window: Vector2i) -> StudioScreen:
	root.size = window
	root.content_scale_size = window
	var studio := StudioScreen.new()
	studio.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(studio)
	await _show(studio, FILM)
	return studio


func _show(studio: StudioScreen, text: String) -> void:
	studio.add_script(text)
	await create_timer(0.1).timeout


# Everything on every shelf can be performed as it is written.
func _test_shelves() -> void:
	var film := ScreenplayParser.parse(FILM)
	for tab: StringName in LibraryShelves.TABS:
		for shelf: LibraryShelves.Shelf in LibraryShelves.list(tab, film):
			for item: LibraryItem in shelf.items:
				var line := item.line % "Lan" if item.line.contains("%s") else item.line
				var text := line if item.kind == LibraryItem.Kind.SCENE else FILM + ("Cảnh: %s" % line if item.kind == LibraryItem.Kind.PLACE else line)
				if item.kind == LibraryItem.Kind.ACTOR:
					text = line + "\nCảnh: làng quê"
				_check(ScreenplayParser.parse(text).is_valid(), "%s can be performed: %s" % [item.title, line])
				if item.still != null:
					_check(ScreenplayParser.parse(item.still.film_text).is_valid(), "%s has a picture" % item.title)


# Every prop is on the tab of props once.
func _test_props() -> void:
	var titles: Array[String] = []
	for shelf: LibraryShelves.Shelf in LibraryShelves.list(LibraryShelves.PROPS, null):
		for item: LibraryItem in shelf.items:
			titles.append(item.title)
	_check(titles.size() == PropCatalog.list_ids().size(), "every prop has a card: %d of %d" % [titles.size(), PropCatalog.list_ids().size()])


func _test_library(studio: StudioScreen) -> void:
	_check(studio._library.is_visible_in_tree() and studio._inspector.is_visible_in_tree(), "on a wide window both panels are open")
	_check(studio._library.global_position.x < studio._board.global_position.x and studio._inspector.global_position.x > studio._board.global_position.x, "at either side of the picture")
	studio.look_at_time(1.0)
	studio.add_item(LibraryItem.make_step("", "Âm thanh: gió", &"sound", Color.WHITE))
	_check(studio._undo.size() == 1 and studio.source != FILM, "a step tapped is in the film")
	studio.undo()
	_check(studio.source == FILM and not studio._redo_button.disabled, "undone, it can be done again")
	studio.redo()
	_check(studio.source != FILM and studio._redo_button.disabled, "and is")
	studio.undo()
	for item: LibraryItem in LibraryShelves.list(LibraryShelves.PLACES, studio.screenplay)[0].items.slice(0, 3):
		studio.add_item(item)
		_check(studio.source.count("Cảnh:") == 2 and studio.source.split("\n")[2].to_lower().contains(item.line), "the scene shown is elsewhere: %s" % studio.source.split("\n")[2])
	var scenes := LibraryShelves.list(LibraryShelves.SCENES, studio.screenplay)[0].items
	studio.add_item(scenes[0])
	_check(studio._outline.scenes.size() == 3 and studio._outline.find_at(studio.stage.time) == 1, "a ready scene goes after the one shown and is shown")
	await _show(studio, FILM)
	studio.look_at_time(1.0)
	var newcomer := LibraryShelves.list(LibraryShelves.PEOPLE, studio.screenplay)[1].items[2]
	studio.add_item(newcomer)
	_check(studio.screenplay.cast.size() == 3 and studio._undo.size() == 1 and studio._actor == studio.screenplay.cast.keys()[-1], "somebody new comes in, in one step, and is chosen")
	_check(studio.stage.has_actor(studio._actor) and absf(studio.stage.get_actor_x(studio._actor)) < 1.0, "between the two others")
	studio.undo()
	_check(studio.source == FILM, "and goes again")


func _test_actor(studio: StudioScreen) -> void:
	studio.look_at_time(1.0)
	studio._choose_actor("Hùng")
	_check(studio._inspector._actor_rows.visible and studio._inspector._title.text == "Hùng", "whoever is chosen is in the inspector")
	_check(studio._board._tools.visible, "with their tools over the picture")
	var laugh := ScreenplayParser.parse(CAST + "Hùng cười").cues[0]
	studio._inspector.action_picked.emit(laugh)
	_check(studio.source.contains("Hùng cười") and studio._actor == "Hùng" and studio._undo.size() == 1, "an action picked is written, they stay chosen: %s" % studio.source)
	var strike := ScreenplayParser.parse(CAST + "Hùng chém Lan").cues[0]
	studio._inspector.action_picked.emit(strike)
	_check(not studio.source.contains("Hùng cười") and studio.source.contains("Hùng chém Lan"), "another one takes its place, with somebody to strike: %s" % studio.source)
	studio._inspector.place_moved.emit(70.0)
	_check(studio.stage.get_actor_x("Hùng") == 70.0, "the slider moves them")
	studio._inspector.place_set.emit(70.0)
	_check(studio.source.contains("chỗ 70"), "and writes where: %s" % studio.source)
	await _show(studio, FILM)
	studio.look_at_time(1.0)
	studio._choose_actor("Lan")
	studio._turn_actor()
	_check(studio.source != FILM and studio.screenplay.is_valid() and studio._actor == "Lan", "turned: %s" % studio.source)
	await _show(studio, FILM)
	studio.look_at_time(1.0)
	studio._choose_actor("Lan")
	studio._settle()
	_check(studio.stage.get_actor_turn("Lan") == &"act.turn_right" and studio._inspector._turns[&"act.turn_right"].theme_type_variation == &"ChosenPart", "the way she looks is lit")
	studio._inspector.turn_picked.emit(&"act.turn_left")
	studio._settle()
	_check(studio.source.contains("Lan quay sang trái") and studio._actor == "Lan" and studio.stage.get_actor_turn("Lan") == &"act.turn_left", "she looks the other way: %s" % studio.source)
	_check(studio._inspector._turns[&"act.turn_left"].theme_type_variation == &"ChosenPart", "which is lit now")
	var turned := studio.source
	studio._inspector.turn_picked.emit(&"act.turn_left")
	_check(studio.source == turned, "looking there already, nothing is written")
	studio._flip_actor()
	_check(studio.source.contains("Lan quay sang phải") and not studio.source.contains("Lan quay sang trái"), "and back, in the same step: %s" % studio.source)
	studio._add_line()
	_check(studio.source.contains("Lan: %s" % tr("STUDIO_NEW_LINE")) and studio._timeline.get_chosen() != null and studio._timeline.get_chosen().actor == "Lan", "a line to say is added and chosen")
	studio._choose_actor("Lan")
	studio._remove_chosen()
	_check(studio._outline.find_at(studio.stage.time) == 0 and not studio.stage.has_actor("Lan") and studio.source.contains("Lan đứng sẵn bên trái"), "gone from this scene only: %s" % studio.source)


func _test_step(studio: StudioScreen) -> void:
	await _show(studio, FILM)
	var say := _find_cue(studio, ScreenplayCue.SAY)
	studio._timeline.choose_line(say.line_number)
	studio._show_step(say)
	var box: TextEdit = studio._inspector.find_children("*", "TextEdit", true, false)[0]
	box.grab_focus()
	box.text = "Ai đứng đó vậy hả anh?"
	var press := InputEventMouseButton.new()
	press.button_index = MOUSE_BUTTON_LEFT
	press.pressed = true
	press.position = studio._transport.get_global_rect().position + Vector2.ONE
	root.push_input(press)
	_check(studio.source.contains("Lan: Ai đứng đó vậy hả anh?") and is_instance_valid(box) and box.is_visible_in_tree(), "what was being written is kept, and so are the fields: %s" % studio.source)
	studio._inspector.line_written.emit(say.line_number - 1, "Lan (buồn): Ai đứng đó vậy hả?")
	_check(studio.source.contains("Lan (buồn): Ai") and studio._timeline.get_chosen().line_number == say.line_number, "a field changes its line")
	say = studio._timeline.get_chosen()
	studio.look_at_time(say.start + say.seconds * 0.5)
	studio._split_step(say)
	_check(studio.source.count("Lan (buồn): ") == 2 and studio.screenplay.is_valid(), "split between two words: %s" % studio.source)
	studio._copy_step(studio._timeline.get_chosen())
	_check(studio.source.count("Lan (buồn): ") == 3, "copied")
	studio._remove_chosen()
	_check(studio.source.count("Lan (buồn): ") == 2, "removed")


# Real taps on the choices of a step: each is written and lit.
func _test_choices(studio: StudioScreen) -> void:
	await _show(studio, CAST + "Cảnh: làng quê\nLan đứng sẵn bên trái\nHùng đứng sẵn bên phải\nĐạo cụ: bát lá giã\nChờ: 2")
	studio._show_step(_find_cue(studio, ScreenplayCue.PROP))
	studio._timeline.choose_line(6)
	studio._show_chosen()
	await process_frame
	await process_frame
	for step: Array in [
		["cất", "cất bát lá giã", ["cất", StudioChoices.NONE]],
		["dùng", "dùng bát lá giã ở Hùng", ["dùng", "Hùng"]],
		["Lan", "dùng bát lá giã ở Lan", ["dùng", "Lan"]],
		["thôi dùng", "thôi dùng bát lá giã ở Lan", ["thôi dùng", "Lan"]],
		[StudioChoices.NONE, "bát lá giã", [tr("STUDIO_PROP_PUT"), StudioChoices.NONE]],
	]:
		await _tap_choice(studio, step[0])
		_check(studio.source.split("\n")[5] == "Đạo cụ: %s" % step[1], "%s is written: %s" % [step[0], studio.source.split("\n")[5]])
		var lit := _list_chips(studio).filter(func(chip: PressButton) -> bool: return chip.theme_type_variation == &"ChosenChip").map(func(chip: PressButton) -> String: return chip.text)
		_check(lit.slice(0, 2) == step[2], "and lit: %s" % [lit])
	studio._write_line(5, "Đạo cụ: cây đại")
	await process_frame
	await process_frame
	_check(not _list_chips(studio).any(func(chip: PressButton) -> bool: return chip.text == "dùng"), "what nobody can carry is not used")
	_test_every_choice()


# Whatever is chosen first, the step can be performed.
func _test_every_choice() -> void:
	const PEOPLE: String = "Nhân vật Lan: nữ, kiếm\nNhân vật Bé: bé trai\nNhân vật Vện: chó\nCảnh: làng quê\nLan đứng sẵn\nBé đứng sẵn\nVện đứng sẵn\nĐạo cụ: bát lá giã\n"
	for line: String in ["Lan: Chào", "Lan chém Bé", "Lan cười Vện", "Vện chạy", "Máy quay: cận Lan", "Máy quay: cận Lan, lướt tới", "Hiệu ứng: sét", "Hiệu ứng: sét ở Vện", "Đám đông: đi lại", "Đạo cụ: bát lá giã", "Âm thanh: gió", "Nhạc: nhẹ nhàng", "Chờ: 2"]:
		var number := (PEOPLE + line).count("\n")
		var index := 0
		while true:
			var draft := ScreenplayDraft.new(PEOPLE + line)
			var fields := EveryChoice.new(draft.get_cue(number), draft.play.cast)
			fields.fill()
			if index >= fields.choices.size():
				_check(index > 0, "%s has choices" % line)
				fields.free()
				break
			fields.choices[index].call()
			fields.fill()
			var written := ScreenplayWriter.write_cue(fields.cue, line)
			var play := ScreenplayParser.parse(PEOPLE + written)
			_check(play.is_valid(), "%s became %s: %s" % [line, written, play.problems])
			fields.free()
			index += 1


func _list_chips(studio: StudioScreen) -> Array[Node]:
	return studio._inspector._rows.find_children("*", "PressButton", true, false)


func _tap_choice(studio: StudioScreen, text: String) -> void:
	var chip: PressButton = _list_chips(studio).filter(func(each: PressButton) -> bool: return each.text == text)[0]
	studio._inspector._scroll.ensure_control_visible(chip)
	await process_frame
	for is_down: bool in [true, false]:
		var press := InputEventMouseButton.new()
		press.button_index = MOUSE_BUTTON_LEFT
		press.pressed = is_down
		press.position = chip.get_global_rect().get_center()
		root.push_input(press)
	await process_frame
	await process_frame


func _test_script(studio: StudioScreen) -> void:
	await _show(studio, FILM)
	studio._open_tab(LibraryShelves.SCRIPT)
	await process_frame
	await process_frame
	var script_panel := studio._library.script_panel
	_check(script_panel._rows.size() == 10, "every line is there: %d" % script_panel._rows.size())
	var bow := _find_cue(studio, ScreenplayCue.ACT, &"act.bow")
	script_panel.line_picked.emit(bow.line_number)
	studio._settle()
	_check(studio._timeline.get_chosen() != null and studio._timeline.get_chosen().line_number == bow.line_number and studio.stage.time >= bow.start - 0.01, "a line tapped is chosen and shown")
	_check(script_panel._present.any(func(row: ScriptPanel.Row) -> bool: return row.number == bow.line_number), "and lit as going on")
	script_panel.line_picked.emit(studio._outline.scenes[1].line)
	_check(studio._outline.find_at(studio.stage.time) == 1, "a heading goes to its scene")
	studio._write_line(bow.line_number - 1, "Hùng cười")
	_check(script_panel._rows.filter(func(row: ScriptPanel.Row) -> bool: return row.is_changed).size() == 1, "what was changed is marked")
	studio.add_script(FILM + "Lan bay lên trời xanh")
	await process_frame
	_check(script_panel._rows[-1].problem != null, "a wrong line says why")
	script_panel.line_picked.emit(script_panel._rows[-1].number)
	var editor: ScreenplayEditor = studio.find_children("*", "ScreenplayEditor", true, false)[0]
	editor.closed.emit("Lan cười")
	editor.queue_free()
	await create_timer(0.1).timeout
	_check(studio.screenplay.is_valid(), "and is mended there")


func _test_scene(studio: StudioScreen) -> void:
	await _show(studio, FILM)
	studio.go_to_scene(studio._outline.scenes[1].line)
	_check(studio._inspector._title.text == "2. làng quê", "with nothing chosen it is the scene: %s" % studio._inspector._title.text)
	studio._inspector.ratio_picked.emit(&"ratio.wide")
	await process_frame
	_check(studio.screenplay.ratio_id == &"ratio.wide", "with the film's frame")
	studio.add_scene()
	_check(studio._outline.scenes.size() == 3 and studio._outline.find_at(studio.stage.time) == 2 and studio.stage.has_actor("Lan"), "a new scene begins with who is there")
	studio._open_inspector(false)
	await process_frame
	_check(not studio._inspector.is_inside_tree(), "closed")
	studio._open_inspector(true)


func _test_home(studio: StudioScreen) -> void:
	var count := ScreenplayShelf.list_files().size()
	studio.add_script(ScreenplayTemplates.find("short_dialogue").text)
	_check(ScreenplayShelf.list_recent().size() == count + 1 and FileAccess.file_exists(TEST_DIR.path_join(ScreenplayShelf.list_recent()[0])), "one's own films come first")
	var last := studio.file_name
	var home := studio.open_home()
	_check((home.find_child(last.validate_node_name(), true, false) as LibraryCard).is_chosen, "the open film is marked")
	home.new_requested.emit(&"ratio.wide")
	home.close()
	_check(studio.screenplay.ratio_id == &"ratio.wide" and studio.screenplay.is_valid(), "a new film has its frame")
	await _test_deleting(studio)


func _test_deleting(studio: StudioScreen) -> void:
	var own := studio.file_name
	var text := studio.source
	var sample: String = ScreenplayShelf._files_in(ScreenplayShelf.SAMPLES_DIR)[0]
	var home := studio.open_home()
	for file_name: String in [own, sample]:
		var button: PressButton = home.find_child(file_name.validate_node_name(), true, false).get_node(HomePage.DELETE_BUTTON)
		button.pressed.emit()
		_check(not ScreenplayShelf.list_files().has(file_name), "%s is deleted" % file_name)
		button.pressed.emit()
		_check(ScreenplayShelf.list_files().has(file_name) and ScreenplayShelf.read(file_name) != "", "%s is brought back" % file_name)
		button.pressed.emit()
	_check(not FileAccess.file_exists(TEST_DIR.path_join(own)), "nothing is left of one's own")
	home.close()
	await process_frame
	_check(studio.file_name != own and studio.file_name != sample and studio.source != "", "another film is opened: %s" % studio.file_name)
	_check(ScreenplayShelf.make_new_name() != sample, "a deleted sample keeps its name")
	ScreenplayShelf.save(own, text)
	DirAccess.remove_absolute(TEST_DIR.path_join(sample))
	for file_name: String in ScreenplayShelf.list_files():
		ScreenplayShelf.delete(file_name)
	home = studio.open_home()
	home.close()
	_check(ScreenplayShelf.list_files().size() == 1 and studio.screenplay.is_valid(), "with nothing left there is a new film")


func _test_tall() -> void:
	var studio := await _open(Vector2i(720, 1558))
	await process_frame
	_check(not studio._library.is_inside_tree() and not studio._inspector.is_inside_tree() and studio._timeline.is_visible_in_tree(), "a phone shows picture and timeline")
	_check(studio._rail.global_position.y > studio._timeline.global_position.y, "with the tabs at the bottom")
	studio._rail._buttons[LibraryShelves.PLACES].pressed.emit()
	await process_frame
	_check(studio._library.is_visible_in_tree() and not studio._timeline.is_inside_tree(), "the library takes the timeline's place")
	await _test_finger(studio)
	studio._open_inspector(true)
	await process_frame
	_check(studio._inspector.is_visible_in_tree() and not studio._library.is_inside_tree() and studio._rail.tab == &"", "the inspector the library's")
	studio._toggle_inspector()
	await process_frame
	_check(studio._timeline.is_visible_in_tree(), "closed, the timeline is back")
	for panel: Control in [studio._desk._rows, studio._board]:
		_check(panel.get_combined_minimum_size().x <= 720.0 - StudioScreen.MARGIN * 2.0, "nothing runs off")
	studio.queue_free()
	await process_frame


# A finger scrolls the library; after a short rest it drags out of it.
func _test_finger(studio: StudioScreen) -> void:
	studio._open_tab(LibraryShelves.PEOPLE)
	await create_timer(0.1).timeout
	var card: LibraryCard = studio._library.find_children("*", "LibraryCard", true, false)[4]
	var from := card.get_global_rect().get_center()
	var to := studio._picture.global_position + studio.stage.size * Vector2(0.7, 0.6)
	for rests: bool in [false, true]:
		_send_finger(from, true)
		if rests:
			await create_timer(DragGesture.HOLD_SEC + 0.1).timeout
		for step: int in range(1, 6):
			_send_finger_motion(from.lerp(to, step / 5.0))
		_send_finger(to, false)
		await process_frame
		_check((studio.screenplay.cast.size() == 3) == rests, "a finger %s: %s" % ["that rested drags" if rests else "scrolls", studio.screenplay.cast.keys()])
	_check(studio._library._ghost == null, "nothing hangs on the finger")


func _send_finger(at: Vector2, is_pressed: bool) -> void:
	var button := InputEventMouseButton.new()
	button.device = InputEvent.DEVICE_ID_EMULATION
	button.button_index = MOUSE_BUTTON_LEFT
	button.pressed = is_pressed
	button.button_mask = MOUSE_BUTTON_MASK_LEFT if is_pressed else 0
	button.position = at
	button.global_position = at
	root.push_input(button)


func _send_finger_motion(at: Vector2) -> void:
	var motion := InputEventMouseMotion.new()
	motion.device = InputEvent.DEVICE_ID_EMULATION
	motion.button_mask = MOUSE_BUTTON_MASK_LEFT
	motion.position = at
	motion.global_position = at
	root.push_input(motion)


func _find_cue(studio: StudioScreen, kind: StringName, id: StringName = &"") -> ScreenplayCue:
	for cue: ScreenplayCue in studio.stage.timeline.cues:
		if cue.kind == kind and (id == &"" or cue.id == id):
			return cue
	return null
