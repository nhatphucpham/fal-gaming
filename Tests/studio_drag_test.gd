extends SceneTree

# Headless test of what is dragged in the studio: a character on the
# picture or from the cast writes "chỗ N" into the right line of the script
# and stands there, undo takes it back, and panels moved or resized by hand
# stay so. The pointer's own events go through the window.

const TEST_DIR: String = "user://screenplays_studio_drag_test"
const LAYOUT_PATH: String = "user://studio_layout_test.json"
const CAST: String = "Nhân vật Lan: nữ, kiếm\nNhân vật Hùng: nam, kiếm\n"
const FILM: String = CAST + """Cảnh: rừng trúc
Lan vào từ trái
Hùng: Ai đó?
Lan đi tới giữa
Lan cúi chào
Cảnh: làng quê
Lan đứng sẵn bên trái
Lan (buồn): Tạm biệt.
"""

var _failures: int = 0


func _initialize() -> void:
	await process_frame
	(root.get_node(^"Voice") as VoiceService).enabled = false
	ScreenplayShelf.user_dir = TEST_DIR
	DeskLayout.path = LAYOUT_PATH
	DirAccess.remove_absolute(LAYOUT_PATH)
	_test_words()
	_test_blocking()
	_test_layout()
	await _test_hands()
	await _test_panels()
	DirAccess.remove_absolute(LAYOUT_PATH)
	for file_name: String in DirAccess.get_files_at(TEST_DIR):
		DirAccess.remove_absolute(TEST_DIR.path_join(file_name))
	DirAccess.remove_absolute(TEST_DIR)
	print("studio_drag_test: %s" % ("OK" if _failures == 0 else "%d failures" % _failures))
	quit(1 if _failures > 0 else 0)


func _check(condition: bool, what: String) -> void:
	if not condition:
		_failures += 1
		printerr("FAIL: %s" % what)


func _test_words() -> void:
	for line: String in ["Lan đứng sẵn chỗ -30", "Lan vào chỗ 25", "Lan vào từ bên trái tới chỗ 25", "Lan đi tới chỗ 0", "+ Lan chạy tới chỗ -12 trong 2 giây", "Lan hiện ra chỗ 60"]:
		var play := ScreenplayParser.parse(CAST + line)
		_check(play.is_valid() and play.cues.size() == 1 and not is_nan(play.cues[0].asked_x), "read: %s %s" % [line, play.problems])
		if not play.is_valid():
			continue
		var written := ScreenplayWriter.write_cue(play.cues[0], line)
		var again := ScreenplayParser.parse(CAST + written)
		_check(again.is_valid() and again.cues[0].asked_x == play.cues[0].asked_x and again.cues[0].spot_id == play.cues[0].spot_id and again.cues[0].asked_seconds == play.cues[0].asked_seconds, "written back: %s" % written)
		var plan := _plan(CAST + line)
		_check(_find_x(plan, "Lan", plan.total_seconds) == play.cues[0].asked_x, "stands there: %s" % line)
	_check(ScreenplayParser.parse(CAST + "Lan đứng sẵn chỗ 900").cues[0].asked_x == ScreenplayParser.MAX_PLACE_X, "nobody is put out of sight")
	_check(not ScreenplayParser.parse(CAST + "Lan đứng sẵn chỗ nào").is_valid(), "a place without a number is a mistake")
	_check(_plan(CAST + "Lan vào từ bên trái tới chỗ 25").cues[0].from_x < 0.0, "the side they come from is kept")


func _test_blocking() -> void:
	# Script after the cast, at which cue (from 0) somebody is moved, who, and the script after.
	var cases: Array[Array] = [
		["Cảnh: rừng trúc\nLan vào từ trái\nLan cúi chào", 2, "Lan", "Cảnh: rừng trúc\nLan vào từ trái tới chỗ 33\nLan cúi chào"],
		["Cảnh: rừng trúc\nLan vào\nLan đi tới bên phải\nLan cúi chào", 3, "Lan", "Cảnh: rừng trúc\nLan vào\nLan đi tới chỗ 33\nLan cúi chào"],
		["Cảnh: rừng trúc\nLan đứng sẵn giữa\nLan cúi chào", 2, "Lan", "Cảnh: rừng trúc\nLan đứng sẵn chỗ 33\nLan cúi chào"],
		["Cảnh: rừng trúc\nChờ: 1\nLan cúi chào", 2, "Lan", "Cảnh: rừng trúc\n+ Lan đứng sẵn chỗ 33\nChờ: 1\nLan cúi chào"],
		["Lan ra\nLan cười\nChờ: 1", 2, "Lan", "Lan ra\nLan đứng sẵn chỗ 33\nLan cười\nChờ: 1"],
		["Lan cúi chào", 0, "Lan", "Lan đứng sẵn chỗ 33\nLan cúi chào"],
		["Cảnh: rừng trúc\nLan cúi chào", 1, "Hùng", "Cảnh: rừng trúc\n+ Lan đứng sẵn chỗ -40\n+ Hùng đứng sẵn chỗ 33\nLan cúi chào"],
		["Cảnh: rừng trúc\nLan cúi chào\nHùng vào\nHùng cười", 1, "Hùng", "Cảnh: rừng trúc\nLan cúi chào\nHùng vào chỗ 33\nHùng cười"],
		["Cảnh: rừng trúc\nLan vào\nLan ra\nChờ: 2", 3, "Lan", "Cảnh: rừng trúc\nLan vào\nLan ra\nChờ: 2\nLan vào chỗ 33"],
		["Cảnh: rừng trúc\nLan vào\nLan ra\nHùng cười\nLan vào từ phải", 3, "Lan", "Cảnh: rừng trúc\nLan vào\nLan ra\nHùng cười\nLan vào từ phải tới chỗ 33"],
		["Cảnh: rừng trúc\nLan vào\nLan ra\nHùng cười", 2, "Lan", "Cảnh: rừng trúc\n+ Hùng đứng sẵn chỗ -40\nLan vào\nLan đi tới chỗ 33\nHùng cười"],
		["Cảnh: rừng trúc\nHùng: Ai đó?\nLan: Ta đây.", 2, "Lan", "Cảnh: rừng trúc\n+ Hùng đứng sẵn chỗ -40\n+ Lan đứng sẵn chỗ 33\nHùng: Ai đó?\nLan: Ta đây."],
		["Cảnh: rừng trúc\nHùng vào\nLan vào\nLan cười", 1, "Hùng", "Cảnh: rừng trúc\nHùng vào chỗ 33\nLan vào chỗ 40\nLan cười"],
		["Lan vào từ trái\nLan cúi chào\nCảnh: làng quê\nHùng: Chào.", 1, "Lan", "Lan vào từ trái tới chỗ 33\nLan cúi chào\nCảnh: làng quê\nHùng: Chào."],
		["Cảnh: rừng trúc\nHùng đứng sẵn bên phải\nLan đứng sẵn chỗ 0\nLan chém Hùng\nChờ: 2", 4, "Lan", "Cảnh: rừng trúc\nHùng đứng sẵn bên phải\nLan đứng sẵn chỗ 0\nLan chém Hùng\nLan đi tới chỗ 33\nChờ: 2"],
		["Cảnh: rừng trúc\nHùng đứng sẵn sát phải\nLan đứng sẵn bên trái\nLan chém Hùng\n+ Âm thanh: sấm\nChờ: 2", 5, "Lan", "Cảnh: rừng trúc\nHùng đứng sẵn sát phải\nLan đứng sẵn bên trái\nLan chém Hùng\n+ Âm thanh: sấm\nLan đi tới chỗ 33\nChờ: 2"],
		["Cảnh: rừng trúc\nHùng đứng sẵn bên phải\nLan đứng sẵn bên trái\nLan chém Hùng\nChờ: 2", 3, "Lan", "Cảnh: rừng trúc\nHùng đứng sẵn bên phải\nLan đứng sẵn bên trái\nLan chém Hùng chỗ 33\nChờ: 2"],
		["Cảnh: rừng trúc\nHùng đứng sẵn bên phải\nLan đứng sẵn bên trái\nLan chém Hùng\nHùng bị đánh văng", 4, "Hùng", "Cảnh: rừng trúc\nHùng đứng sẵn bên phải\nLan đứng sẵn bên trái\nLan chém Hùng\nHùng bị đánh văng chỗ 33"],
	]
	for case: Array in cases:
		var draft := ScreenplayDraft.new(CAST + case[0])
		_check(draft.play.is_valid(), "the case reads: %s" % [draft.play.problems])
		var plan := StageTimeline.new(draft.play, func(_cue: ScreenplayCue) -> float: return 0.0)
		var line := StageBlocking.put(draft, plan, case[2], 33.2, plan.cues[case[1]].start + 0.05)
		_check(draft.play.is_valid(), "still reads: %s" % [draft.play.problems])
		var got := draft.get_text().trim_prefix(CAST)
		_check(_simplify(got) == _simplify(case[3]), "moved in\n%s\nwanted\n%s" % [got, case[3]])
		var next := _plan(draft.get_text())
		_check(_find_x(next, case[2], StageBlocking.find_arrival(next, line) + 0.01) == 33.0, "stands where put: %s" % got)
		var other := "Hùng" if case[2] == "Lan" else "Lan"
		if not String(case[0]).contains("chém"):
			var old := _plan(CAST + case[0])
			var was := _find_x(old, other, old.total_seconds)
			_check(is_nan(was) or _find_x(next, other, next.total_seconds) == was, "nobody else moves: %s" % got)


# Words that mean the same are written as the vocabulary prefers.
func _simplify(text: String) -> String:
	var said: Array[String] = []
	for cue: ScreenplayCue in ScreenplayParser.parse(CAST + text).cues:
		said.append("%s %s %s %s %s %s" % [cue.is_with_previous, cue.kind, cue.id, cue.actor, cue.spot_id, cue.asked_x])
	return "\n".join(said)


func _plan(text: String) -> StageTimeline:
	return StageTimeline.new(ScreenplayParser.parse(text), func(_cue: ScreenplayCue) -> float: return 0.0)


func _find_x(plan: StageTimeline, actor_name: String, time: float) -> float:
	var x := NAN
	for placement: StageTimeline.Placement in plan.placements:
		if placement.actor == actor_name and placement.time <= time:
			x = placement.x
	for cue: ScreenplayCue in plan.cues:
		if cue.kind == ScreenplayCue.ACT and cue.id != &"act.stand" and cue.actor == actor_name and cue.start <= time:
			x = cue.rest_x
	return x


func _test_layout() -> void:
	var layout := DeskLayout.new()
	_check(layout.get_panels(true, SIDE_LEFT) == ["commands"] and layout.get_panels(true, SIDE_RIGHT) == ["inspector"], "the first layout")
	_check(not layout.move(true, DeskLayout.TIMELINE, SIDE_LEFT) and not layout.move(false, DeskLayout.INSPECTOR, SIDE_LEFT), "some places are not for some panels")
	layout.move(true, DeskLayout.COMMANDS, SIDE_RIGHT)
	layout.set_inspector_width(9000.0)
	layout.set_timeline_scale(2.0)
	layout.save()
	var again := DeskLayout.load_saved()
	_check(again.get_panels(true, SIDE_RIGHT) == ["inspector", "commands"] and again.get_side(false, DeskLayout.COMMANDS) == SIDE_BOTTOM, "a saved layout comes back, each window shape apart")
	_check(again.inspector_width == DeskLayout.WIDTHS.y and again.timeline_scale == 2.0, "with its sizes")
	for broken: String in ["", "[1]", "{\"wide\": [[\"tv\", \"left\"], [\"commands\"], 3, [\"commands\", \"up\"]], \"inspector_width\": \"x\", \"tall\": 4}"]:
		FileAccess.open(LAYOUT_PATH, FileAccess.WRITE).store_string(broken)
		var mended := DeskLayout.load_saved()
		_check(mended.get_panels(true, SIDE_LEFT) == ["commands"] and mended.inspector_width == DeskLayout.INSPECTOR_WIDTH, "a broken file is the first layout: %s" % broken)
	DirAccess.remove_absolute(LAYOUT_PATH)


func _open(window: Vector2i) -> StudioScreen:
	root.size = window
	root.content_scale_size = window
	var studio := StudioScreen.new()
	studio.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(studio)
	studio.add_script(FILM)
	await create_timer(0.1).timeout
	return studio


func _test_hands() -> void:
	var studio := await _open(Vector2i(720, 1280))
	var stage := studio.stage
	studio.go_to_scene(studio._outline.scenes[1].line)
	var from := _find_feet(studio, "Lan") - Vector2(0, 60)
	await _drag(from, from + Vector2(90, 10))
	var line := studio.source.split("\n")[8]
	var asked := ScreenplayParser.parse(studio.source).cues[-2].asked_x
	_check(line.contains("chỗ") and asked > -40.0, "the drag is written where they stand: %s" % line)
	_check(absf(stage.get_actor_x("Lan") - asked) < 0.01 and not stage.is_playing, "and they stand there")
	_check(absf(_find_feet(studio, "Lan").x - from.x - 90.0) < 40.0, "near the finger: %s %s" % [_find_feet(studio, "Lan"), from])
	_check(ScreenplayShelf.read(studio.file_name) == studio.source and not studio._undo_button.disabled, "saved, and it can be taken back")
	_check(studio._outline.find_at(stage.time) == 1, "in the same scene")
	_check(is_nan(studio._hands._mark_x), "the mark on the ground is gone")
	studio.undo()
	_check(studio.source == FILM and studio._undo_button.disabled and stage.get_actor_x("Lan") == -40.0, "undo puts them back")
	await process_frame
	from = _find_feet(studio, "Lan") - Vector2(0, 60)
	var beside := studio._picture.global_position + stage.size * Vector2(0.9, 0.1)
	await _tap(from)
	_check(studio._actor == "Lan" and not stage.is_playing, "a tap on a character chooses them")
	await _tap(beside)
	_check(studio._actor == "" and not stage.is_playing, "one beside them lets them go")
	await _tap(beside)
	_check(stage.is_playing, "the next one plays")
	await _tap(from)
	_check(not stage.is_playing and studio.source == FILM, "and pauses")

	studio.go_to_scene(studio._outline.scenes[1].line)
	studio._open_tab(LibraryShelves.PEOPLE)
	await create_timer(0.1).timeout
	var at := _find_card(studio, "Hùng").get_global_rect().get_center()
	await _drag(at, studio._picture.global_position + stage.size * Vector2(0.7, 0.6))
	_check(studio.source.contains("+ Hùng đứng sẵn chỗ") and stage.find_actor_at(_find_feet(studio, "Hùng") - studio._picture.global_position - Vector2(0, 40)) == "Hùng", "one from the library comes into the scene: %s" % studio.source)
	await _drag(at, studio._transport.get_global_rect().get_center())
	_check(studio._undo.size() == 1, "dropped beside the picture nothing happens")
	# A key under a held character lets them go.
	studio.go_to_scene(studio._outline.scenes[1].line)
	var text := studio.source
	from = _find_feet(studio, "Lan") - Vector2(0, 60)
	_send_button(from, true)
	_send_motion(from, from + Vector2(50, 0))
	studio.step_scene(-1)
	_send_motion(from, from + Vector2(80, 0))
	_send_button(from + Vector2(80, 0), false)
	_check(studio.source == text and not stage.is_playing, "a scene changed under the hand changes nothing in the script")
	studio.stage.seek(stage.timeline.total_seconds)
	studio.put_actor("Lan", 60.0)
	_check(stage.time < stage.timeline.total_seconds - StageView.END_FADE_SEC and stage.get_actor_x("Lan") == 60.0, "moved at the end, the film is not dark")
	studio.open_file(studio.file_name)
	await process_frame
	_check(studio._undo.is_empty() and stage.time == 0.0, "a film opened has nothing to take back")
	studio.put_actor("Hùng", -70.0)
	_check(studio._outline.find_at(stage.time) == 0 and stage.get_actor_x("Hùng") == -70.0, "from the poster it is their first scene")
	studio.change_ratio()
	await process_frame
	studio.undo()
	_check(studio.screenplay.ratio_id == &"ratio.tall" and stage.get_actor_x("Hùng") == -70.0, "undo gives the frame back too")
	await _test_moments(studio)
	studio.queue_free()
	await process_frame


func _test_moments(studio: StudioScreen) -> void:
	studio.add_script(CAST + "Nhạc: căng thẳng\nCảnh: rừng trúc\nLan vào từ trái tới chỗ 100\nLan cúi chào\nCảnh: làng quê\nHùng: Chào.\nCảnh: đèo núi\nHùng cười")
	await process_frame
	var bow := studio.stage.timeline.cues[3]
	studio.stage.seek(bow.get_end() - 0.1)
	studio.put_actor("Lan", -90.0)
	_check(studio._outline.find_at(studio.stage.time) == 0 and studio.stage.get_actor_x("Lan") == -90.0, "a shorter walk stays in its scene")
	_check(studio.stage._audio._music_id == &"music_tense", "with the music from before the first scene")
	studio.step_scene(1)
	studio.undo()
	_check(studio._outline.find_at(studio.stage.time) == 1, "undo stays in the scene shown, though the one before is longer again")
	studio.add_script(CAST + "Cảnh: rừng trúc\nHùng cười\nLan hiện ra\nChờ: 1")
	await process_frame
	studio.go_to_scene(studio._outline.scenes[0].line)
	studio.put_actor("Lan", 20.0)
	_check(studio.stage._cast["Lan"].puppet.modulate.a > 0.9 or studio.stage._cast["Lan"].modulate.a > 0.9, "one who appears later is seen where put")
	studio.add_script(CAST + "Lan đứng sẵn bên trái\nLan đi tới bên phải")
	await process_frame
	studio.put_actor("Lan", -70.0)
	_check(studio.source.contains("Lan đứng sẵn chỗ -70"), "from the poster without scenes it is the first place: %s" % studio.source)
	studio._keep_change(studio.source.replace("Lan đứng", "Tên: Khác\nLan đứng"))
	_check(_knows(studio, studio.source) and not _knows(studio, CAST + "Lan (giọng Mai Anh): Chào."), "other voices are gathered again")
	var crowd := ""
	for number: int in 14:
		crowd += "Nhân vật Trưởng Lão %s: nam\n" % ("Áo Xanh Núi Bắc Rất Xa Xôi Kia".left(6 + number * 2) + char(65 + number))
	studio.add_script(crowd + "Cảnh: làng quê")
	await process_frame
	await process_frame
	_check(studio._desk._rows.get_combined_minimum_size().x <= studio._desk.size.x, "no name is too long for the window")
	studio.add_script(CAST + "Lan cười")
	await process_frame
	var form := StepForm.new(ScreenplayParser.parse(CAST + "Lan đi tới Hùng chỗ 25").cues[0], "", studio.screenplay.cast, "")
	studio.add_child(form)
	_check(form._write().contains("chỗ 25"), "the form keeps an exact place: %s" % form._write())
	form.queue_free()


func _knows(studio: StudioScreen, text: String) -> bool:
	return studio._voices.know(text, ScreenplayParser.parse(text))


func _test_panels() -> void:
	var studio := await _open(Vector2i(2275, 1280))
	var desk := studio._desk
	await _drag(_find_grip(studio._rail).get_global_rect().get_center(), Vector2(1100, 1270))
	_check(desk.layout.get_side(true, DeskLayout.COMMANDS) == SIDE_BOTTOM and not studio._rail.vertical, "the commands dragged down lie at the bottom")
	_check(desk._zones == null and studio._rail.global_position.y > studio._timeline.global_position.y, "below the timeline")
	await _drag(_find_grip(studio._inspector).get_global_rect().get_center(), Vector2(10, 600))
	_check(studio._inspector.global_position.x < studio._board.global_position.x, "the inspector dragged to the left are there")
	var edge := desk._inspector_edge.get_global_rect().get_center()
	await _drag(edge, edge + Vector2(100, 0))
	_check(absf(studio._inspector.size.x - 520.0) < 2.0, "wider by as much as the edge was dragged: %s" % studio._inspector.size.x)
	edge = desk._timeline_edge.get_global_rect().get_center()
	var before := studio._timeline.size.y
	await _drag(edge, edge - Vector2(0, 80))
	_check(absf(studio._timeline.size.y - before - 80.0) < 1.0, "and the timeline taller: %s" % studio._timeline.size.y)
	_check(studio._desk._rows.get_combined_minimum_size().y <= desk.size.y, "with room for all")
	studio.queue_free()
	await process_frame
	studio = await _open(Vector2i(2275, 1280))
	_check(studio._inspector.global_position.x < studio._board.global_position.x and absf(studio._inspector.size.x - 520.0) < 2.0, "the next time it is as it was left")
	studio._toggle_expanded()
	_check(not studio._inspector.visible and not studio._rail.visible and not studio._desk._timeline_edge.visible, "the picture alone hides every panel")
	studio._toggle_expanded()
	studio._desk.reset()
	await process_frame
	_check(studio._inspector.global_position.x > studio._board.global_position.x and studio._rail.vertical, "a double click brings the first layout back")
	studio.queue_free()
	await process_frame


func _find_card(studio: StudioScreen, title: String) -> LibraryCard:
	return studio._library.find_children("*", "LibraryCard", true, false).filter(func(card: LibraryCard) -> bool: return card.tooltip_text == title)[0]


func _find_grip(panel: Node) -> PanelGrip:
	return panel.find_children("*", "PanelGrip", true, false)[0]


func _find_feet(studio: StudioScreen, actor_name: String) -> Vector2:
	return studio._picture.global_position + studio.stage.get_ground_point(studio.stage.get_actor_x(actor_name))


func _tap(at: Vector2) -> void:
	_send_button(at, true)
	_send_button(at, false)
	await process_frame


func _drag(from: Vector2, to: Vector2) -> void:
	_send_button(from, true)
	var before := from
	for step: int in range(1, 9):
		_send_motion(before, from.lerp(to, step / 8.0))
		before = from.lerp(to, step / 8.0)
		await process_frame
	_send_button(to, false)
	await process_frame
	await process_frame


func _send_motion(from: Vector2, to: Vector2) -> void:
	var motion := InputEventMouseMotion.new()
	motion.position = to
	motion.global_position = to
	motion.relative = to - from
	motion.button_mask = MOUSE_BUTTON_MASK_LEFT
	root.push_input(motion)


func _send_button(at: Vector2, is_pressed: bool) -> void:
	var button := InputEventMouseButton.new()
	button.button_index = MOUSE_BUTTON_LEFT
	button.pressed = is_pressed
	button.button_mask = MOUSE_BUTTON_MASK_LEFT if is_pressed else 0
	button.position = at
	button.global_position = at
	root.push_input(button)
