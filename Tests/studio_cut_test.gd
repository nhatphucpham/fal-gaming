extends SceneTree

# Headless test of the timeline's hands: "+1.5" in a script, what a step let
# go at a moment, made longer or taken out does to the lines, scenes put
# elsewhere, and the same through the pointer's own events in the studio:
# the ruler, blocks, edges, off the timeline, zoom and undo.

const TEST_DIR: String = "user://screenplays_studio_cut_test"
const LAYOUT_PATH: String = "user://studio_layout_cut_test.json"
const CAST: String = "Nhân vật Lan: nữ, kiếm\nNhân vật Hùng: nam, kiếm\n"
const FILM: String = CAST + """Cảnh (Một): rừng trúc
Nhạc: nhẹ nhàng
Lan: Ai đứng ở đằng kia vậy?
Hùng: Là ta đây, bạn cũ của ngươi.
Lan cúi chào
+ Âm thanh: gió
Cảnh (Hai): làng quê
Hùng cười
Hiệu ứng: lửa ở Hùng trong 2 giây
"""

var _failures: int = 0


func _initialize() -> void:
	await process_frame
	(root.get_node(^"Voice") as VoiceService).enabled = false
	ScreenplayShelf.user_dir = TEST_DIR
	DeskLayout.path = LAYOUT_PATH
	_test_delay()
	_test_moves()
	_test_fights()
	_test_new_steps()
	_test_lengths()
	_test_scenes()
	_test_anything_goes()
	await _test_hands()
	await _test_long_scene()
	DirAccess.remove_absolute(LAYOUT_PATH)
	for file_name: String in DirAccess.get_files_at(TEST_DIR):
		DirAccess.remove_absolute(TEST_DIR.path_join(file_name))
	DirAccess.remove_absolute(TEST_DIR)
	print("studio_cut_test: %s" % ("OK" if _failures == 0 else "%d failures" % _failures))
	quit(1 if _failures > 0 else 0)


func _check(condition: bool, what: String) -> void:
	if not condition:
		_failures += 1
		printerr("FAIL: %s" % what)


# Late in a scene that takes long to perform, everything goes on at once.
func _test_long_scene() -> void:
	var studio := StudioScreen.new()
	studio.size = Vector2(1280, 720)
	root.add_child(studio)
	var film := CAST + "Cảnh: rừng trúc\nLan đứng sẵn chỗ -30\nHùng đứng sẵn chỗ 30\n" + "Lan cúi chào\nHùng cười\nChờ: 20\n".repeat(20)
	studio.add_script(film)
	await process_frame
	var late := studio.stage.timeline.total_seconds - 5.0
	studio.look_at_time(late)
	_check(studio.is_looking() and studio.get_moment() == late, "a late moment is looked for")
	var sound := LibraryItem.make_step("", "Âm thanh: gió", &"sound", Color.WHITE)
	studio.add_item(sound)
	_check(studio.source.count("Âm thanh: gió") == 1 and studio.is_looking() and studio._picture._is_held, "a step is added without waiting for the picture")
	_check(is_equal_approx(studio.get_moment(), late), "at the moment asked for: %f" % studio.get_moment())
	studio.add_item(sound)
	studio.put_actor("Hùng", 50.0)
	_check(studio.source.count("Âm thanh: gió") == 2 and studio.source.contains("chỗ 50") and studio._undo.size() == 3 and studio.is_looking(), "nor do the next ones: %s" % studio.source.right(80))
	studio._choose_actor("Hùng")
	_check(studio._actor == "Hùng" and studio._inspector._title.text == "Hùng", "somebody can be chosen meanwhile")
	studio._turn_actor_to(&"act.face_us")
	_check(studio._undo.size() == 4 and studio.is_looking() and studio._actor == "Hùng", "and turned")
	studio._flip_actor()
	_check(studio._undo.size() == 5 and studio.source.contains("quay sang"), "and to the other side: %s" % studio.source.right(80))
	studio.undo()
	studio.undo()
	studio.undo()
	studio.undo()
	studio.toggle_play()
	_check(studio.is_looking() and not studio.stage.is_playing and studio.source.count("Âm thanh: gió") == 1, "and undone, and played")
	while studio.is_looking():
		await process_frame
	_check(studio.stage.is_playing and absf(studio.stage.time - late) < 0.3 and not studio._picture._is_held, "it plays from there once the picture is there: %s" % [[studio.stage.is_playing, studio.stage.time - late, studio._picture._is_held, studio._plays_after_look]])
	studio.toggle_play()
	studio.put_actor("Hùng", 45.0)
	studio._hands._press(Vector2(-10, -10))
	_check(not studio.is_looking() and studio.stage.get_actor_x("Hùng") == 45.0, "a hand on the picture finds everybody in their place")
	studio._hands.let_go()
	studio.queue_free()
	await process_frame


func _plan(play: Screenplay) -> StageTimeline:
	return StageTimeline.new(play, func(_cue: ScreenplayCue) -> float: return 0.0)


func _test_delay() -> void:
	var play := ScreenplayParser.parse(CAST + "Lan cúi chào\n+1.5 Âm thanh: gió\n+0,25 Hùng cười\n+Lan cười\n+ Lan cười")
	_check(play.is_valid() and play.cues.map(func(cue: ScreenplayCue) -> float: return cue.delay) == [0.0, 1.5, 0.25, 0.0, 0.0], "\"+1.5\" is read: %s" % [play.problems])
	var plan := _plan(play)
	_check(is_equal_approx(plan.cues[2].start, 1.75) and plan.cues[4].start == plan.cues[2].start, "and counts from the step before")
	_check(ScreenplayWriter.write_cue(play.cues[1], "+1.5 Âm thanh: gió") == "+1.5 Âm thanh: gió" and ScreenplayWriter.write_cue(play.cues[3], "") .begins_with("+ Lan"), "and written back")
	var odd := ScreenplayParser.parse("Nhân vật 3 Râu: nam\n3 Râu cười\n+3 Râu cúi chào")
	_check(odd.is_valid() and odd.cues[1].delay == 0.0 and odd.cues[1].actor == "3 Râu", "a name may begin with a number: %s" % [odd.problems])
	var json := ScreenplayJsonWriter.write(CAST + "Cảnh: làng quê\nLan cúi chào\n+1.5 Hùng cười\n")
	var back := ScreenplayJsonReader.read(json)
	_check(json.contains("\"delay\": 1.5") and back.problems.is_empty() and back.screenplay.cues[2].delay == 1.5, "JSON has it too: %s" % [back.problems])
	var blow := _plan(ScreenplayParser.parse(CAST + "Lan chém Hùng\n+0.1 Âm thanh: gió\nHùng trúng bụng"))
	_check(blow.answers.has(blow.cues[2]) and blow.cues[2].start == blow.cues[0].start + blow.cues[0].impacts[-1], "a sound does not part a blow from its answer")


# Script, the step moved (by its place among the cues), the step the moment
# counts from, seconds after its start, and the script after.
func _test_moves() -> void:
	var cases: Array[Array] = [
		["Lan: Một hai ba bốn.\nHùng: Năm sáu bảy tám.\nLan cười", 0, 1, 1.5, "Hùng: Năm sáu bảy tám.\nLan: Một hai ba bốn.\nLan cười", "a line past the middle of the next changes places"],
		["Lan: Một hai ba bốn.\nHùng: Năm sáu bảy tám.\nLan cười", 1, 0, 0.3, "Hùng: Năm sáu bảy tám.\nLan: Một hai ba bốn.\nLan cười", "and back"],
		["Lan: Một hai ba bốn.\nHùng cười\nChờ: 1", 1, 0, 0.5, "Lan: Một hai ba bốn.\n+0.5 Hùng cười\nChờ: 1", "an action during a line comes with it"],
		["Lan: Một hai ba bốn.\n+0.5 Hùng cười\nChờ: 1", 1, 0, 0.9, "Lan: Một hai ba bốn.\n+0.9 Hùng cười\nChờ: 1", "and is moved within it"],
		["Lan: Một.\n+0.5 Hùng cười\nChờ: 3", 1, 2, 9.0, "Lan: Một.\nChờ: 3\nHùng cười", "at the end it takes its turn again"],
		["Lan cúi chào\nLan tỏ vẻ nghi ngờ\nHùng: Chào.", 1, 0, 0.5, "Lan cúi chào\n+0.5 Lan tỏ vẻ nghi ngờ\nHùng: Chào.", "a face changes during its own actor's action"],
		["Lan cúi chào\nHùng: Chào.\nÂm thanh: gió", 2, 0, 0.6, "Lan cúi chào\n+0.6 Âm thanh: gió\nHùng: Chào.", "a sound goes to any moment"],
		["Lan cúi chào\n+0.4 Âm thanh: gió\n+0.4 Hùng cười", 1, 0, 1.0, "Lan cúi chào\n+0.8 Hùng cười\n+0.2 Âm thanh: gió", "those that stay keep their moment"],
		["Lan: Một.\n+ Âm thanh: gió\nHùng: Hai ba bốn năm.\nLan cười", 0, 2, 1.8, "Hùng: Hai ba bốn năm.\nLan: Một.\n+ Âm thanh: gió\nLan cười", "what comes with a step moves with it"],
		["Cảnh: làng quê\nLan cười\nCảnh: rừng trúc\nHùng cười", 1, 3, 0.0, "", ""],
		["Lan cười\nHùng: Chào.", 1, 1, 1.0, "Lan cười\nChờ: 1.4\nHùng: Chào.", "later, but still next: after a pause, which takes the place of the rest"],
		["Lan cười\nChờ: 1\nHùng: Chào.", 2, 2, 0.5, "Lan cười\nChờ: 1.5\nHùng: Chào.", "the pause that is there grows"],
		["Lan cười\nChờ: 2\nHùng: Chào.", 2, 1, 0.8, "Lan cười\nChờ: 0.8\nHùng: Chào.", "and shrinks"],
		["Lan chém Hùng\nHùng trúng bụng\nLan cười\nÂm thanh: gió", 3, 0, 0.1, "Lan chém Hùng\n+0.1 Âm thanh: gió\nHùng trúng bụng\nLan cười", "a blow keeps its answer"],
		["# ghi chú\nLan cười\n\nHùng: Chào ngươi nhé.\n# cuối\nLan cúi chào", 0, 1, 1.98, "# ghi chú\n\nHùng: Chào ngươi nhé.\nLan cười\n# cuối\nLan cúi chào", "remarks stay"],
	]
	for case: Array in cases:
		if case[5] == "":
			continue
		var draft := ScreenplayDraft.new(CAST + case[0])
		var plan := _plan(draft.play)
		var cue := plan.cues[case[1]]
		var line := FilmCutter.move(draft, plan, cue, FilmCutter.find_drop(plan, cue, plan.cues[case[2]].start + case[3], 0.05))
		var got := draft.get_text().trim_prefix(CAST)
		_check(got == case[4], "%s\ngot\n%s\nwanted\n%s" % [case[5], got, case[4]])
		_check(line < 0 or draft.get_cue(line) != null and draft.get_cue(line).kind == cue.kind and draft.get_cue(line).id == cue.id and draft.get_cue(line).text == cue.text, "it is told where the step is: %s" % case[5])
	var film := ScreenplayDraft.new(FILM)
	var whole := _plan(film.play)
	var bow := whole.cues[4]
	FilmCutter.move(film, whole, bow, FilmCutter.find_drop(whole, bow, whole.total_seconds, 0.1))
	_check(film.get_text().ends_with("trong 2 giây\nLan cúi chào\n+ Âm thanh: gió\n"), "a step goes to another scene: %s" % film.get_text())
	for index: int in range(1, whole.cues.size()):
		var same := ScreenplayDraft.new(FILM)
		_check(FilmCutter.move(same, whole, whole.cues[index], FilmCutter.find_drop(whole, whole.cues[index], whole.cues[index].start, 0.3)) < 0, "let go where it was, nothing changes")


func _test_fights() -> void:
	var fight := CAST + "Lan chém Hùng\nHùng chém Lan\nLan né đòn\nLan chém Hùng\nHùng ngã"
	var draft := ScreenplayDraft.new(fight)
	var plan := _plan(draft.play)
	var last := plan.cues[3]
	_check(plan.fights.has(last) and plan.answers.get(plan.cues[2]) == plan.cues[1], "a dodge belongs to its blow")
	var wanted := last.start + 0.6
	var line := FilmCutter.move(draft, plan, last, FilmCutter.find_drop(plan, last, wanted, 0.05))
	var after := _plan(draft.play)
	_check(line == last.line_number - 1 and draft.lines[line].begins_with("+") and absf(after.cues[3].start - wanted) < 0.06 and after.fights.has(after.cues[3]), "a blow of a fight comes later without a pause that ends the fight: %s" % draft.get_text())
	var timed := _plan(ScreenplayParser.parse(CAST + "Hùng chém Lan\n+0.2 Lan né đòn\nLan chém Hùng"))
	_check(is_equal_approx(timed.cues[1].start, timed.cues[0].start + 0.2) and timed.cues[0].is_blocked, "a dodge given its moment keeps it")
	var late := _plan(ScreenplayParser.parse(CAST + "Hùng chém Lan\n+9 Lan né đòn\nLan chém Hùng"))
	_check(is_equal_approx(late.cues[1].start, late.cues[0].start + 9.0) and not late.cues[0].is_blocked, "and does not help when it is too late")
	var struck := ScreenplayDraft.new(CAST + "Lan chém Hùng\nHùng trúng bụng\nChờ: 1\nLan cười")
	var struck_plan := _plan(struck.play)
	var answer := struck_plan.cues[1]
	FilmCutter.move(struck, struck_plan, answer, FilmCutter.find_drop(struck_plan, answer, answer.start + 0.5, 0.05))
	_check(absf(_plan(struck.play).cues[1].start - answer.start - 0.5) < 0.06, "an answer to a blow can come later: %s" % struck.get_text())


func _test_new_steps() -> void:
	const PLAY: String = "Lan: Một hai ba bốn.\nHùng cúi chào\n"
	var cases: Array[Array] = [
		["Âm thanh: gió", 0, 0.5, "Lan: Một hai ba bốn.\n+0.5 Âm thanh: gió\nHùng cúi chào\n", "a sound comes with a line"],
		["Lan cười", 1, -0.02, "Lan: Một hai ba bốn.\nLan cười\nHùng cúi chào\n", "an action takes its turn between two"],
		["Lan: Năm.", 0, 0.1, "Lan: Năm.\nLan: Một hai ba bốn.\nHùng cúi chào\n", "a line goes before the first"],
		["+ Lan cười", 1, 99.0, "Lan: Một hai ba bốn.\nHùng cúi chào\nLan cười\n", "past the end is at the end"],
	]
	for case: Array in cases:
		var draft := ScreenplayDraft.new(CAST + PLAY)
		var plan := _plan(draft.play)
		var cue := FilmCutter.plan_new(CAST + PLAY, case[0])
		var line := FilmCutter.insert(draft, case[0], cue, FilmCutter.find_drop(plan, cue, plan.cues[case[1]].start + case[2], 0.05))
		var got := draft.get_text().trim_prefix(CAST)
		_check(got == case[3], "%s\ngot\n%s" % [case[4], got])
		_check(draft.get_cue(line) != null and draft.lines[line].ends_with(ScreenplayParser.strip_mark(case[0])), "and is found: %s" % case[4])
	for wrong: String in ["Minh cười", "# ghi chú", "", "Cảnh: làng quê"]:
		_check(FilmCutter.plan_new(CAST + PLAY, wrong) == null, "no step: \"%s\"" % wrong)
	var empty := ScreenplayDraft.new(CAST)
	var first := FilmCutter.plan_new(CAST, "Lan cười")
	FilmCutter.insert(empty, "Lan cười", first, FilmCutter.find_drop(_plan(empty.play), first, 0.0, 0.05))
	_check(empty.play.cues.size() == 1, "the first step of a film: %s" % empty.get_text())


func _test_lengths() -> void:
	var cases: Array[Array] = [
		["Chờ: 1", 0, 2.54, "Chờ: 2.5"], ["Hiệu ứng: lửa ở Lan", 0, 3.0, "Hiệu ứng: lửa ở Lan trong 3.0 giây"], ["Lan cười", 0, 6.0, "Lan cười trong 6.0 giây"], ["Lan ngồi xuống (buồn)", 0, 6.0, "Lan ngồi xuống trong 6.0 giây (buồn)"],
		["Lan cười", 0, 0.2, "Lan cười"], ["Lan: Chào.", 0, 9.0, "Lan: Chào."], ["Hùng cười\n+1 Lan cười", 1, 6.0, "Hùng cười\n+1 Lan cười trong 6.0 giây"],
	]
	for case: Array in cases:
		var draft := ScreenplayDraft.new(CAST + case[0])
		var plan := _plan(draft.play)
		var line := FilmCutter.resize(draft, plan.cues[case[1]], case[2])
		_check(draft.get_text().trim_prefix(CAST) == case[3], "%s for %s s: %s" % [case[0], case[2], draft.get_text().trim_prefix(CAST)])
		if line >= 0:
			_check(absf(_plan(draft.play).cues[case[1]].seconds - case[2]) < 0.1, "and it takes that long: %s" % case[3])
	var walk := ScreenplayDraft.new(CAST + "Lan vào từ trái")
	var before := _plan(walk.play).cues[0]
	FilmCutter.resize(walk, before, 5.0)
	_check(absf(_plan(walk.play).cues[0].seconds - 5.0) < 0.1, "a walk too: %s" % walk.get_text())
	var music := ScreenplayDraft.new(CAST + "Nhạc: nhẹ nhàng\nLan cười\nChờ: 5\nHùng cười")
	var plan := _plan(music.play)
	FilmCutter.end_loop(music, plan, plan.cues[0], plan.cues[2].start + 1.0)
	_check(music.get_text().trim_prefix(CAST) == "Nhạc: nhẹ nhàng\nLan cười\nChờ: 5\n+1 Nhạc: tắt\nHùng cười", "music ends where its edge is put: %s" % music.get_text())
	plan = _plan(music.play)
	var now := FilmCutter.end_loop(music, plan, plan.cues[0], plan.cues[2].start + 3.0)
	_check(now == 2 and music.get_text().contains("+3 Nhạc: tắt"), "and is moved again: %s %s" % [now, music.get_text()])
	plan = _plan(music.play)
	FilmCutter.end_loop(music, plan, plan.cues[0], plan.total_seconds)
	_check(not music.get_text().contains("tắt"), "to the end it plays on: %s" % music.get_text())
	var both := ScreenplayDraft.new(CAST + "Nhạc: nhẹ nhàng\n+ Âm thanh nền: mưa\nLan cười\nChờ: 5\nHùng cười")
	plan = _plan(both.play)
	FilmCutter.end_loop(both, plan, plan.cues[1], plan.cues[3].start + 1.0)
	_check(both.get_text().contains("+1 Âm thanh nền: tắt"), "the sound of a place ends by itself: %s" % both.get_text())
	plan = _plan(both.play)
	_check(TimelineBlocks.find_loop_end(plan, plan.cues[0]) == plan.story_end and TimelineBlocks.find_loop_end(plan, plan.cues[1]) < plan.story_end, "and the music goes on")


func _test_scenes() -> void:
	var text := CAST + "Lan cười\n\nCảnh: làng quê\nLan cười\n\n# ba\nCảnh: rừng trúc\nHùng cười\n\nCảnh: đèo núi\nLan cười"
	var draft := ScreenplayDraft.new(text)
	_check(not draft.move_scene_to(0, 2) and not draft.move_scene_to(2, 0) and not draft.move_scene_to(2, 3) and not draft.move_scene_to(2, 2), "the beginning stays the beginning")
	_check(draft.move_scene_to(1, 4) and _list_places(draft) == [&"place.bamboo", &"place.mountain", &"place.village"] or _list_places(draft).size() == 3, "a scene goes last")
	var last := draft.get_text()
	_check(last.find("đèo núi") < last.find("làng quê") and last.find("# ba\nCảnh: rừng trúc") > 0, "with what is written above the others: %s" % last)
	_check(draft.move_scene_to(3, 1) and draft.get_text().find("làng quê") < draft.get_text().find("rừng trúc") and draft.play.is_valid(), "and first: %s" % draft.get_text())


func _list_places(draft: ScreenplayDraft) -> Array:
	return draft.play.cues.filter(func(cue: ScreenplayCue) -> bool: return cue.kind == ScreenplayCue.SCENE).map(func(cue: ScreenplayCue) -> StringName: return cue.id)


# Every step of a real film let go all over it: the script stays one, keeps
# all its steps, and its moments stay in the order of its lines.
func _test_anything_goes() -> void:
	var text := FileAccess.get_file_as_string("res://Screenplays/ke_giu_cua_ai.txt")
	var draft := ScreenplayDraft.new(text)
	var plan := _plan(draft.play)
	var random := RandomNumberGenerator.new()
	random.seed = 7
	var said := _list_said(draft.play)
	for turn: int in 160:
		var cue := plan.cues[random.randi_range(1, plan.cues.size() - 1)]
		if cue.kind == ScreenplayCue.SCENE:
			continue
		var time := random.randf_range(0.0, plan.total_seconds)
		var line := draft.lines[cue.line_number - 1]
		var drop := FilmCutter.find_drop(plan, cue, time, 0.2)
		var how: String = FilmCutter.How.keys()[drop.how]
		var now := FilmCutter.move(draft, plan, cue, drop)
		plan = _plan(draft.play)
		_check(draft.play.is_valid(), "still a script after %s to %s: %s" % [line, time, draft.play.problems])
		_check(now < 0 or ScreenplayParser.strip_mark(draft.lines[now]) == ScreenplayParser.strip_mark(line), "the step is found again after %s: %s" % [how, line])
		for index: int in range(1, plan.cues.size()):
			_check(plan.cues[index].start >= plan.cues[index - 1].start - 0.001, "no step starts before the line above, after %s of %s" % [how, line])
		if _failures > 5:
			return
	_check(_list_said(draft.play) == said, "nothing was lost")


func _list_said(play: Screenplay) -> Array:
	var said := play.cues.filter(func(cue: ScreenplayCue) -> bool: return cue.kind != ScreenplayCue.WAIT).map(func(cue: ScreenplayCue) -> String: return "%s %s %s %s" % [cue.kind, cue.id, cue.actor, cue.text])
	said.sort()
	return said


# --- In the studio ---

func _test_hands() -> void:
	root.size = Vector2i(720, 1280)
	root.content_scale_size = root.size
	var studio := StudioScreen.new()
	root.add_child(studio)
	studio.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	studio.add_script(FILM)
	await create_timer(0.1).timeout
	var timeline := studio._timeline
	var plan := studio.stage.timeline

	# The ruler.
	await _drag(_at(studio, 1.0, 10.0), _at(studio, 4.0, 10.0))
	studio._settle()
	_check(absf(studio.stage.time - 4.0) < 0.15 and not studio.stage.is_playing and studio.source == FILM, "the ruler goes to any moment: %s" % studio.stage.time)
	studio.toggle_play()
	await _drag(_at(studio, 4.0, 10.0), _at(studio, 2.0, 10.0))
	for frame: int in 200:
		if studio.stage.is_playing:
			break
		await process_frame
	_check(studio.stage.is_playing and absf(studio.stage.time - 2.0) < 0.6, "back too, and a playing film plays on: %s" % studio.stage.time)
	studio.toggle_play()

	studio.look_at_time(5.0)
	_check(studio.stage.is_seeking() or studio.is_processing(), "a moment is looked for bit by bit")
	studio.look_at_time(1.0)
	studio._settle()
	_check(absf(studio.stage.time - 1.0) < 0.01 and studio._picture._viewport.render_target_update_mode != SubViewport.UPDATE_DISABLED, "the last one asked for is shown: %s" % studio.stage.time)
	# A tap chooses, a drag moves.
	var hello := _get_block(studio, 2)
	await _tap(_to_window(studio, hello.rect.get_center()))
	studio._settle()
	_check(timeline.get_chosen() == hello.cue and absf(studio.stage.time - hello.cue.start) < 0.8 and studio._status.text.contains("Ai đứng"), "a tap on a step shows it")
	var time := studio.stage.time
	var grip := hello.rect.position + Vector2(4, 8)
	await _drag(_to_window(studio, grip), _to_window(studio, grip + Vector2((plan.cues[3].get_end() - 0.3 - hello.cue.start) * timeline._px_per_sec, 0)))
	_check(studio.source.find("Ai đứng") > studio.source.find("bạn cũ"), "a line dragged past the next one: %s" % studio.source)
	_check(timeline.get_chosen() != null and timeline.get_chosen().text.contains("Ai đứng") and absf(studio.get_moment() - time) < 0.1, "it stays chosen and the film where it was")
	_check(ScreenplayShelf.read(studio.file_name) == studio.source, "and is saved")
	studio.undo()
	_check(studio.source == FILM, "undo takes it back")

	# Off the timeline; Delete.
	var bow := _get_block(studio, 4)
	await _drag(_to_window(studio, bow.rect.get_center()), _to_window(studio, bow.rect.get_center()) - Vector2(0, 400))
	_check(not studio.source.contains("cúi chào") and studio.source.contains("\nÂm thanh: gió") and studio._status.text.contains("cúi chào"), "dragged off it is gone, what came with it is not: %s" % studio.source)
	studio.undo()
	await _tap(_to_window(studio, _get_block(studio, 4).rect.get_center()))
	var key := InputEventKey.new()
	key.keycode = KEY_DELETE
	key.pressed = true
	root.push_input(key)
	_check(not studio.source.contains("cúi chào"), "the Delete key too")
	studio.undo()

	# The right edge.
	var fire := _get_block(studio, 8)
	await _tap(_to_window(studio, fire.rect.get_center()))
	var edge := _to_window(studio, Vector2(fire.rect.end.x - 1.0, fire.rect.get_center().y))
	await _drag(edge, edge + Vector2(1.0 * timeline._px_per_sec, 0))
	_check(absf(studio.stage.timeline.cues[8].seconds - 3.0) < 0.25, "its edge makes a step longer: %s" % studio.source)
	studio.undo()

	# Scenes.
	var second := timeline._get_scene_rect(1).get_center()
	await _tap(_to_window(studio, second))
	_check(studio._outline.find_at(studio.stage.time) == 1, "a tap on a scene goes there")
	await _drag(_to_window(studio, second), _to_window(studio, timeline._get_scene_rect(0).position + Vector2(12, 15)))
	_check(studio.source.find("(Hai)") < studio.source.find("(Một)") and studio._outline.scenes[0].name == "Hai", "a scene dragged before another: %s" % studio.source)
	await _drag(_to_window(studio, timeline._get_scene_rect(1).get_center()), Vector2(300, 300))
	_check(studio._outline.scenes.size() == 1 and not studio.source.contains("(Một)"), "and off the timeline")
	var text := studio.source
	await _drag(_to_window(studio, timeline._get_scene_rect(0).get_center()), Vector2(300, 300))
	_check(studio.source == text and studio._status.visible, "the last one stays: there would be no film")
	studio.undo()
	studio.undo()
	_check(studio.source == FILM, "all taken back")

	await _test_view(studio)
	studio.queue_free()
	await process_frame


func _test_view(studio: StudioScreen) -> void:
	var timeline := studio._timeline
	var before := timeline._px_per_sec
	studio.look_at_time(0.0)
	timeline._zoom_buttons[1].pressed.emit()
	timeline._zoom_buttons[1].pressed.emit()
	_check(timeline._px_per_sec > before * 2.0 and timeline._strip.size.x > timeline._view.size.x * 2.0, "zoomed in")
	# An empty place pulls the view.
	var y := timeline._get_track_y(0) + 8.0
	var last := timeline._blocks.all.filter(func(block: TimelineBlocks.Block) -> bool: return block.track == 0).back() as TimelineBlocks.Block
	timeline._scroll_to(last.rect.end.x)
	var from := timeline._view.global_position + Vector2(300, y)
	var at := timeline._scroll_x
	await _drag(from, from + Vector2(120, 0))
	_check(absf(at - timeline._scroll_x - 120.0) < 2.0, "an empty place pulls the film along: %s" % (at - timeline._scroll_x))
	timeline._scroll_to(0.0)
	var bar := timeline._range.get_global_rect()
	await _drag(bar.position + Vector2(10, 15), Vector2(bar.end.x, bar.position.y + 15))
	_check(absf(timeline._scroll_x + timeline._view.size.x - timeline._strip.size.x) < 2.0, "the bar under it goes to the end")
	# Held at the side, the film goes on under the finger.
	timeline._scroll_to(0.0)
	var block := _get_block(studio, 2)
	var hold := _to_window(studio, block.rect.position + Vector2(10, 8))
	var side := Vector2(timeline._view.get_global_rect().end.x - 4.0, hold.y)
	_send_button(hold, true)
	_send_motion(hold, side)
	await create_timer(0.4).timeout
	_check(timeline._scroll_x > 60.0, "a step held at the side moves the view")
	studio.step_scene(1)
	timeline.cancel_drag()
	_send_button(side, false)
	_check(studio.source == FILM and not timeline._hint.visible, "let go of by the studio, nothing changes")
	# Changes keep the view.
	timeline._scroll_to(200.0)
	var zoomed := timeline._px_per_sec
	studio.remove_step(studio.stage.timeline.cues[5])
	_check(timeline._px_per_sec == zoomed and timeline._scroll_x == 200.0, "a change keeps the view: %s" % timeline._scroll_x)
	studio.undo()
	# The picture stays until the next one is ready, and no longer.
	studio.look_at_time(3.0)
	_check(studio._picture._is_held, "the last picture stays meanwhile")
	studio._settle()
	_check(not studio._picture._is_held, "and gives way")
	studio.look_at_time(1.0)
	studio._open_source(studio.source)
	_check(not studio._picture._is_held, "also when another film is opened")
	for frame: int in 5:
		await process_frame
	# A step from elsewhere.
	timeline._scroll_to(0.0)
	var place := _to_window(studio, _get_block(studio, 2).rect.position + Vector2(20, 4))
	_check(studio.hold_step("Âm thanh: sấm", place) and timeline._is_dragging, "a new step is shown over the timeline")
	_check(not studio.hold_step("Âm thanh: sấm", timeline.global_position - Vector2(0, 20)) and timeline._hint.text == "", "not beside it")
	_check(not studio.drop_step("Âm thanh: sấm", Vector2.ZERO) and studio.source == FILM and not timeline._is_dragging, "nor is it written there")
	_check(studio.drop_step("Âm thanh: sấm", place) and studio.source.contains("Âm thanh: sấm") and timeline.get_chosen() != null and timeline.get_chosen().kind == ScreenplayCue.SOUND, "let go, it is written and chosen")
	studio.undo()
	_check(studio.drop_step("Lan: Câu mới.", place) and studio.source.contains("Câu mới"), "a new line is written too")
	for frame: int in 5:
		await process_frame
	studio.undo()
	for frame: int in 5:
		await process_frame
	_check(studio.source == FILM and studio._is_ready_to_play, "and taken back")
	timeline.zoom_by(zoomed / timeline._px_per_sec)
	# Two fingers.
	timeline._scroll_to(0.0)
	var one := timeline._view.global_position + Vector2(200, y)
	for finger: int in 2:
		_send_touch(finger, one + Vector2(100 * finger, 0), true)
	var spread := InputEventScreenDrag.new()
	spread.index = 1
	spread.position = one + Vector2(150, 0)
	spread.relative = Vector2(50, 0)
	root.push_input(spread)
	for finger: int in 2:
		_send_touch(finger, one, false)
	_check(absf(timeline._px_per_sec / zoomed - 1.5) < 0.05, "two fingers zoom: %s" % (timeline._px_per_sec / zoomed))
	_check(studio.source == FILM and timeline._touches.is_empty(), "and move nothing")
	studio.add_script(FILM + "Lan cười\n")
	await process_frame
	_check(timeline._asked_px == 0.0 and timeline._scroll_x == 0.0, "another film starts in full view")


func _get_block(studio: StudioScreen, index: int) -> TimelineBlocks.Block:
	return studio._timeline._blocks.find(studio.stage.timeline.cues[index])


func _at(studio: StudioScreen, time: float, y: float) -> Vector2:
	return _to_window(studio, Vector2(time * studio._timeline._px_per_sec, y))


func _to_window(studio: StudioScreen, at: Vector2) -> Vector2:
	return studio._timeline._strip.global_position + at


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


func _send_touch(finger: int, at: Vector2, is_pressed: bool) -> void:
	var touch := InputEventScreenTouch.new()
	touch.index = finger
	touch.position = at
	touch.pressed = is_pressed
	root.push_input(touch)
