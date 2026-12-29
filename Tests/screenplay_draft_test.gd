extends SceneTree

# Headless test of writing a script by parts: every line the writer makes
# is read back as the same cue or character, and ScreenplayDraft adds,
# moves, copies, removes and renames without touching the other lines.

const SCRIPT_TEXT: String = """Tên: Thử
Nhân vật Lan: nữ, kiếm, tóc dài đen, áo đỏ, giọng Mai Anh
Nhân vật Hùng: sói, khiên, to lớn, giọng Thái Sơn trầm

# Gặp nhau
Cảnh (Gặp nhau): đèo núi, đêm, mưa, cắt thẳng
Nhạc: căng thẳng, nhỏ
Lan đứng sẵn bên phải
+ Hùng vào từ trái
Hùng (kiên định, giọng Quang Sơn chậm): Đường này không đi được.
Lan chém Hùng

# Chia tay
Cảnh: rừng trúc
Lan bay lên trời
Lan (buồn): Tạm biệt.
"""

var _failures: int = 0


func _initialize() -> void:
	await process_frame
	_test_new_words()
	_test_writer()
	_test_actors()
	_test_steps()
	_test_scenes()
	_test_cast()
	_test_odd_settings()
	_test_stage()
	_test_forms()
	await _test_builder()
	print("screenplay_draft_test: %s" % ("OK" if _failures == 0 else "%d failures" % _failures))
	quit(1 if _failures > 0 else 0)


func _check(condition: bool, what: String) -> void:
	if not condition:
		_failures += 1
		printerr("FAIL: %s" % what)


func _test_new_words() -> void:
	var play := ScreenplayParser.parse(SCRIPT_TEXT)
	_check(play.problems.size() == 1 and play.problem_lines == PackedInt32Array([15]), "one problem, on its line: %s" % [play.problems])
	_check(play.cues[0].text == "Gặp nhau" and play.cues[0].transition_id == &"transition.cut", "a scene has a name and a way in")
	_check(play.cues[1].id == &"music_tense" and play.cues[1].level_id == &"level.soft", "music has a loudness")
	var plan := StageTimeline.new(play, func(_cue: ScreenplayCue) -> float: return 0.0)
	_check(plan.placements[0].actor == "Lan" and plan.placements[0].x > 0.0 and plan.placements[0].time == 0.0 and play.cues[2].seconds == 0.0, "who stands ready does so from the start, on the side asked for")


func _describe(cue: ScreenplayCue) -> Array:
	var style := cue.voice_style
	return [cue.kind, cue.actor, cue.target, cue.id, cue.time_id, cue.weather_id, cue.skill_id, cue.element_id, cue.spot_id, cue.text, cue.mood_id, cue.voice,
		cue.asked_seconds, cue.level_id, cue.transition_id, cue.is_with_previous, cue.count, cue.crowd_id, cue.angle_id, cue.move_id, cue.is_cut, cue.zoom, cue.shift, cue.way_id, cue.hold_id, cue.prop_id, cue.color if cue.kind == ScreenplayCue.PROP else ScreenplayActor.NO_COLOR, str(cue.asked_x), [style.speed, style.pitch, style.volume, style.effort] if style != null else []]


# Reads `line`, writes it from scratch and over itself, reads that.
func _check_line(line: String, lan: String = "nữ, kiếm") -> void:
	var head := "Nhân vật Lan: " + lan + "\nNhân vật Hùng Anh: nam, thương\nNhân vật Ngựa: con ngựa\nNhân vật Hổ: con hổ\nNhân vật Vịt: con vịt\n"
	var read := ScreenplayParser.parse(head + line)
	if not read.is_valid():
		_check(false, "\"%s\" reads: %s" % [line, read.problems])
		return
	for original: String in ["", line]:
		var written := ScreenplayWriter.write_cue(read.cues[0], original)
		var again := ScreenplayParser.parse(head + written)
		_check(again.is_valid() and _describe(again.cues[0]) == _describe(read.cues[0]), "\"%s\" -> \"%s\" says the same: %s" % [line, written, again.problems])


func _test_writer() -> void:
	var words := ScreenplayVocabulary.load_default()
	for phrase: String in words.actions:
		if not words.actions[phrase] in [&"act.skill", &"act.face"]:
			var doer := "Lan"
			for animal: Array in [["Ngựa", &"horse"], ["Hổ", &"tiger"], ["Vịt", &"duck"]]:
				if ScreenplayBeasts.ANIMAL_ONLY.has(words.actions[phrase]) and ScreenplayBeasts.can_do(animal[1], words.actions[phrase]):
					doer = animal[0]
			# Only a horse is got on, and only by who sits on none.
			var whom := "Ngựa" if words.actions[phrase] == &"act.mount" else "Hùng Anh"
			var lan := "nữ, kiếm, cưỡi ngựa" if words.actions[phrase] == &"act.dismount" else "nữ, kiếm"
			_check_line("+ %s %s" % [doer, phrase], lan)
			_check_line("%s %s %s" % [doer, phrase, whom], lan)
			_check_line("%s %s bên trái trong 2.5 giây" % [doer, phrase], lan)
	_check_line("Lan leo lên dê đá chỗ 30")
	_check_line("Lan leo qua bức tường bên phải (vui)")
	for phrase: String in words.skills:
		_check_line("Lan tung %s vào Hùng Anh" % phrase)
	for phrase: String in words.moods:
		_check_line("Lan (%s): Dừng lại: ngay!" % phrase)
		_check_line("Lời dẫn (%s): Hết." % phrase)
		_check_line("Lan tỏ vẻ %s Hùng Anh trong 2 giây" % phrase)
		_check_line("Lan ngồi xuống bên trái trong 2.5 giây (%s)" % phrase)
	for table: Array in [["Nhạc", words.musics], ["Âm thanh", words.sounds], ["Âm thanh nền", words.ambiences]]:
		for phrase: String in table[1]:
			_check_line("%s: %s" % [table[0], phrase])
			_check_line("%s: %s, to" % [table[0], phrase])
	for phrase: String in words.get_effects():
		_check_line("Hiệu ứng: %s ở Lan" % phrase)
		_check_line("Hiệu ứng: %s màu đỏ ở Lan" % phrase)
		if not ScreenplayParser.needs_actor(words.get_effects()[phrase]):
			_check_line("Hiệu ứng: %s ở góc phải trong 3 giây" % phrase)
	for phrase: String in words.props:
		_check_line("Đạo cụ: %s" % phrase)
		_check_line("+ Đạo cụ: thêm %s màu đỏ chỗ -20" % phrase)
		_check_line("Đạo cụ: cất %s bên trái" % phrase)
		_check_line("Đạo cụ: %s trên ban thờ" % phrase)
		_check_line("Máy quay: cận đạo cụ %s" % phrase)
		if PropCatalog.get_row(words.props[phrase]).hold_id != &"":
			_check_line("Đạo cụ: %s ở Hùng Anh" % phrase)
			for hold: String in words.prop_holds:
				_check_line("Đạo cụ: %s %s ở Lan" % [phrase, hold])
	for phrase: String in words.shots:
		if words.shots[phrase] == StageShots.PROP_SHOT:
			_check_line("Máy quay: %s cây đàn, từ trên cao, trong 3 giây, cắt thẳng, phóng 1.3" % phrase)
			continue
		_check_line("Máy quay: %s Hùng Anh" % phrase)
		if words.shots[phrase] != &"shot.auto":
			_check_line("Máy quay: %s Hùng Anh, từ trên cao, trong 3 giây, cắt thẳng, phóng 1.3, lệch 10 -5" % phrase)
	for phrase: String in words.angles:
		_check_line("Máy quay: từ %s" % phrase)
		_check_line("Máy quay: cận mặt Lan, từ %s, đẩy vào" % phrase)
	for phrase: String in words.camera_moves:
		_check_line("Máy quay: %s" % phrase)
		_check_line("Máy quay: trung cảnh Lan từ sau lưng %s trong 2 giây" % phrase)
	for phrase: String in words.places:
		_check_line("Cảnh: %s" % phrase)
	for phrase: String in words.times:
		_check_line("Cảnh (Mở đầu): rừng trúc, %s, mưa" % phrase)
	for phrase: String in words.weathers.keys() + words.transitions.keys():
		_check_line("Cảnh: rừng trúc, %s" % phrase)
	for phrase: String in words.crowd_moves:
		_check_line("+ Đám đông: 12 người %s" % phrase)
	for phrase: String in words.crowds:
		_check_line("Đám đông: 20 %s chạy trốn" % phrase)
		_check_line("Đám đông: %s đi lại" % phrase)
	for line: String in ["Chờ: 1.5", "Chữ: Hết", "Đám đông: tản đi"]:
		_check_line(line)
	var firm := ScreenplayParser.parse(SCRIPT_TEXT).cues[4]
	firm.text = "Khác."
	_check(ScreenplayWriter.write_cue(firm, "Hùng (kiên định, giọng Quang Sơn chậm): Cũ.") == "Hùng (kiên định, giọng Quang Sơn chậm): Khác.", "the writer's own words are kept")


func _test_actors() -> void:
	var words := ScreenplayVocabulary.load_default()
	var traits: Array[String] = ["nữ, tóc dài đen, áo dài, áo đỏ, da ngăm, mắt xanh, mũ không, giọng Mai Anh cao nhanh", "nam, áo #12ab34, tóc trắng", "nữ, đồ hiện đại, tay không", "nam, mập, áo gấm, râu dài, chuỗi hạt", "nam, giọng trầm"]
	for table: Dictionary in [words.races, words.weapons, words.genders]:
		for phrase: String in table:
			traits.append(phrase)
	for phrase: String in words.hats:
		traits.append("mũ " + phrase)
	for phrase: String in words.builds:
		if not words.builds[phrase] in [&"build.modern", &"build.apron", &"build.silk", &"build.monk"]:
			traits.append("nữ, " + phrase if words.builds[phrase] in ScreenplayDresses.WOMENS else phrase)
	for phrase: String in words.accessories:
		traits.append_array([phrase, "%s đỏ" % phrase])
	for phrase: String in words.visages:
		traits.append(phrase)
	traits.append("nam, sẹo, bầm mắt, tóc trắng, mắt xanh")
	for phrase: String in words.marks:
		if not words.marks[phrase] in ScreenplayVocabulary.MARK_CHANGES:
			traits.append(phrase)
	for phrase: String in words.hairs:
		traits.append("tóc " + phrase)
	for voice: String in words.voices:
		traits.append("giọng %s trầm" % voice)
		var spoken := ScreenplayParser.parse("Nhân vật Lan: giọng %s trầm\nChờ: 1" % voice).cast["Lan"]
		_check(spoken.voice == voice and spoken.voice_tones == [&"tone.low"], "\"%s\" is a voice" % voice)
	for line: String in traits:
		var read := ScreenplayParser.parse("Nhân vật Lan: %s\nChờ: 1" % line)
		_check(read.is_valid(), "\"%s\" reads: %s" % [line, read.problems])
		for original: String in ["", line]:
			var written := ScreenplayWriter.write_actor(read.cast["Lan"], original)
			var again := ScreenplayParser.parse(written + "\nChờ: 1")
			var is_same := again.is_valid() and _describe_actor(again.cast["Lan"]) == _describe_actor(read.cast["Lan"])
			_check(is_same, "\"%s\" -> \"%s\" is the same person: %s" % [line, written, again.problems])


func _describe_actor(actor: ScreenplayActor) -> Array:
	return [actor.get_look_key(), actor.is_big, actor.is_small, actor.voice, actor.voice_tones]


func _test_steps() -> void:
	var draft := ScreenplayDraft.new(SCRIPT_TEXT)
	_check(draft.scenes.size() == 2 and draft.scenes[0].steps.size() == 5 and draft.scenes[1].steps.size() == 2, "two scenes with their steps")
	_check(draft.problems.size() == 1 and draft.problems.has(14) and not draft.problems[14].begins_with("Dòng"), "the problem is on its step")
	var line := draft.add_line(draft.scenes[0], "Chờ: 1")
	_check(draft.lines[line] == "Chờ: 1" and draft.scenes[0].steps[-1] == line, "a step is added at the scene's end")
	line = draft.move_step(draft.scenes[0], line, -1)
	_check(draft.scenes[0].steps[-2] == line and draft.get_cue(line).kind == ScreenplayCue.WAIT, "and moved up")
	_check(not draft.can_move_step(draft.scenes[0], draft.scenes[0].steps[0], -1), "the first step stays in its scene")
	draft.remove_line(line)
	_check(draft.get_text() == SCRIPT_TEXT, "removed, all is as before")
	for time: int in 3:
		draft.undo()
	_check(draft.get_text() == SCRIPT_TEXT and not draft.can_undo(), "undone to the beginning")


func _test_scenes() -> void:
	var draft := ScreenplayDraft.new(SCRIPT_TEXT)
	draft.move_scene(1, -1)
	_check(draft.scenes[0].cue.id == &"place.bamboo" and draft.scenes[1].cue.id == &"place.mountain" and draft.scenes[1].steps.size() == 5, "scenes change places with their steps")
	_check(draft.get_text().find("# Chia tay") < draft.get_text().find("# Gặp nhau"), "and what is noted above them")
	draft.undo()
	draft.copy_scene(0)
	_check(draft.scenes.size() == 3 and draft.scenes[1].cue.text == "Gặp nhau" and draft.scenes[1].steps.size() == 5, "a scene is copied below itself")
	draft.remove_scene(1)
	_check(draft.scenes.size() == 2 and draft.scenes[1].cue.id == &"place.bamboo", "and removed")
	var index := draft.add_scene("Cảnh: cổng thành, ngày", draft.scenes[0])
	_check(index == 1 and draft.scenes[1].cue.id == &"place.gate" and draft.scenes[1].steps.is_empty() and draft.scenes.size() == 3, "a scene is added after another")
	draft.add_line(draft.scenes[1], "Lan cúi chào")
	_check(draft.scenes[1].steps.size() == 1 and draft.scenes[2].cue.id == &"place.bamboo", "and filled")
	var empty := ScreenplayDraft.new("")
	_check(empty.scenes.is_empty() and empty.add_scene("Cảnh: làng quê") == 0 and empty.scenes.size() == 1, "the first scene of an empty script")
	var inside := ScreenplayDraft.new("Cảnh: làng quê\nNhân vật Lan: nữ\nLan cười")
	inside.remove_scene(0)
	_check(inside.play.cast.has("Lan") and inside.scenes.is_empty(), "a character introduced inside a scene outlives it")


func _test_cast() -> void:
	var draft := ScreenplayDraft.new(SCRIPT_TEXT)
	draft.add_actor("Nhân vật Bé Đậu: bé gái")
	_check(draft.play.cast.keys() == ["Lan", "Hùng", "Bé Đậu"], "a character is added after the others")
	var lan := draft.play.cast["Lan"]
	lan.name = "Liễu Mi"
	draft.set_actor(lan, "Lan")
	_check(draft.problems.size() == 1, "only the old mistake is left")
	_check(draft.find_lines_with("Liễu Mi").size() == 3 and draft.find_lines_with("Lan").is_empty(), "a new name is used everywhere")
	draft.set_setting(&"command.title", "Tên: Khác")
	draft.set_setting(&"command.ratio", "Khung: ngang")
	draft.set_setting(&"command.pace", "Nhịp: nhanh")
	_check(draft.play.pace_id == &"pace.fast", "and its pace")
	_check(draft.play.title == "Khác" and draft.play.ratio_id == &"ratio.wide", "the film's settings")


func _test_odd_settings() -> void:
	for odd: String in ["Khung：dọc", "+ Khung: dọc", "Khung\u00a0hình: dọc", "Khung: vuông\nKhung: dọc"]:
		var draft := ScreenplayDraft.new("%s\nNhân vật Lan: nữ\nCảnh: làng quê\nLan cười" % odd)
		draft.set_setting(&"command.ratio", "Khung: ngang")
		_check(ScreenplayParser.parse(draft.get_text()).ratio_id == &"ratio.wide", "a frame can be changed where it says %s" % odd)
	var bandit := ScreenplayDraft.new("Tên: Phim\nNhân vật Tên Cướp: nam\nCảnh: làng quê\nTên Cướp cười\nTên Cướp:")
	bandit.set_setting(&"command.title", "Tên: Khác")
	_check(bandit.lines[0] == "Tên: Khác" and bandit.lines[4] == "Tên Cướp:", "a character called like a command keeps their lines")


func _test_stage() -> void:
	var play := ScreenplayParser.parse(SCRIPT_TEXT.replace("Lan bay lên trời\n", ""))
	var stage := StageView.new()
	stage.size = Vector2(360, 640)
	root.add_child(stage)
	stage.set_process(false)
	stage.open(play)
	stage.seek_scene(16)
	_check(stage.time > 1.0 and not stage.is_playing, "the stage goes to a scene")
	stage.play()
	stage.advance(0.05)
	stage.advance(0.05)
	_check(stage._get_troupe().size() == 1 and stage._backdrop != null, "and plays from there with that scene's cast only")
	while stage.is_playing:
		stage.advance(0.05)
	# A scene that ends in something without length begins at the same moment.
	stage.open(ScreenplayParser.parse("Nhân vật Lan: nữ\nNhân vật Hùng: nam\nCảnh: làng quê\nLan cười\nNhạc: tắt\nCảnh: rừng trúc\nHùng cười\n"))
	stage.play()
	while stage.is_playing and stage.time < stage.timeline.cues[3].start + 0.2:
		stage.advance(0.05)
	_check(stage._get_troupe().map(func(actor: StageActor) -> String: return actor.actor.name) == ["Hùng"], "who stands in the next scene is there from its start")
	stage.queue_free()


# Every kind of step can be made in its form, and every action is offered.
func _test_forms() -> void:
	var words := ScreenplayVocabulary.load_default()
	var offered: Array = []
	for group: Array in StudioChoices.ACTION_GROUPS.values():
		offered.append_array(group)
	for action_id: StringName in words.actions.values():
		_check(offered.count(action_id) == 1, "action %s is offered once" % action_id)
	var play := ScreenplayParser.parse("Nhân vật Lan: nữ, kiếm\nNhân vật Bi: bé trai\nCảnh: làng quê")
	_check(StudioChoices.find_phrase(StudioChoices.get_actions(words, play.cast["Bi"]), &"act.attack") == "", "a child is not offered a fight")
	for kind: StringName in ScreenplayBuilder.STEP_KINDS + [ScreenplayCue.SCENE]:
		var form := StepForm.new(StepForm.make_cue(kind, "Lan"), "", play.cast, "Cảnh: làng quê")
		root.add_child(form)
		if kind in [ScreenplayCue.SAY, ScreenplayCue.NARRATE]:
			_check(kind == ScreenplayCue.NARRATE or form._done_button.disabled, "a line without words cannot be finished")
			form.cue.text = "Xin chào."
			form.refresh()
		_check(not form._done_button.disabled and form.stage.is_playing, "a new %s is right from the start" % kind)
		form.free()
	var actor := ScreenplayActor.new()
	actor.name = "Mới"
	var taken: Array[String] = ["Lan"]
	var actor_form := ActorForm.new(actor, "", taken)
	root.add_child(actor_form)
	for body_id: StringName in (actor_form.fields as ActorFields)._get_bodies().values():
		(actor_form.fields as ActorFields)._set_body(body_id)
		actor_form.refresh()
		_check(not actor_form._done_button.disabled, "a new character may be %s: %s" % [body_id, actor_form._notice.text])
	for mount_id: StringName in words.mounts.values():
		(actor_form.fields as ActorFields)._set_mount(mount_id)
		actor_form.refresh()
		_check(not actor_form._done_button.disabled, "a new character may ride %s: %s" % [mount_id, actor_form._notice.text])
	for beast_id: StringName in ScreenplayBeasts.OWN:
		(actor_form.fields as ActorFields)._set_beast(beast_id)
		actor_form.refresh()
		_check(not actor_form._done_button.disabled and actor_form.actor.beast_id == beast_id, "a new character may be a %s: %s" % [beast_id, actor_form._notice.text])
	_check(StudioChoices.find_phrase(StudioChoices.get_actions(words, actor_form.actor), &"act.bow") == "", "an animal is not offered a bow")
	actor_form.actor.name = "Lan"
	actor_form.refresh()
	_check(actor_form._done_button.disabled, "a name is given once")
	actor_form.free()


# Writes a film from nothing through the pages.
func _test_builder() -> void:
	var builder := ScreenplayBuilder.new("")
	var saved := [""]
	builder.changed.connect(func(text: String) -> void: saved[0] = text)
	root.add_child(builder)
	builder._add_new_actor()
	_finish_form(builder)
	builder._add_new_scene()
	_finish_form(builder)
	await process_frame
	for kind: StringName in [ScreenplayCue.MUSIC, ScreenplayCue.ACT]:
		builder._pick_step(builder.draft.scenes[0], -1)
		(builder.get_child(-1) as ChoiceSheet)._choose(kind)
		_finish_form(builder)
		await process_frame
	_check(builder.draft.play.is_valid() and builder.draft.scenes[0].steps.size() == 2 and saved[0] == builder.draft.get_text(), "a film from nothing: %s" % saved[0])
	var line := builder.draft.scenes[0].steps[1]
	builder._edit_line(builder.draft.scenes[0], line)
	(builder.get_child(-1) as StepForm).cue.id = &"act.bow"
	(builder.get_child(-1) as StepForm).close()
	_check(builder.draft.get_cue(line).id == &"act.enter", "a form given up changes nothing")
	builder.queue_free()
	await process_frame


func _finish_form(builder: ScreenplayBuilder) -> void:
	for index: int in range(builder.get_child_count() - 1, -1, -1):
		if builder.get_child(index) is StudioForm and not builder.get_child(index).is_queued_for_deletion():
			(builder.get_child(index) as StudioForm)._finish()
			return
	_check(false, "a form is open")
