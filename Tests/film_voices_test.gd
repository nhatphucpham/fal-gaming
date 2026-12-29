extends SceneTree
# The voices of a film are made line by line from its first one and join it as
# they come: in order, a few at a time, also while it plays, without moving
# what has begun, and shown on the timeline and in the script.

const TEST_DIR: String = "user://film_voices_test"
const FILM: String = """Nhân vật Lan: nữ, kiếm
Nhân vật Hùng: nam, kiếm
Cảnh: làng quê
Lan: Câu một.
Lan chém Hùng
Hùng đỡ
Lan: Câu hai.
Cảnh: rừng trúc
Hùng: Câu ba.
Hùng: Câu bốn.
Lan: Câu năm."""

var _failures: int = 0


# Answers when told to.
class FakeVoice extends VoiceService:
	var asked: Array[String] = []
	var lines: Dictionary[String, VoiceLine] = {}
	var problem: String = ""

	func get_line(text: String, _voice := "", _style: VoiceStyle = null) -> VoiceLine:
		asked.append(text)
		var line := VoiceLine.new()
		lines[text] = line
		if problem != "":
			line._resolve(null, problem)
		return line

	func answer(text: String, seconds: float) -> void:
		var data := PackedByteArray()
		data.resize(int(8000 * 2 * seconds))
		lines[text]._resolve(VoiceWav.pcm_stream(data, 8000), "")


func _initialize() -> void:
	await process_frame
	TranslationServer.set_locale("vi")
	(root.get_node(^"Voice") as VoiceService).enabled = false
	ScreenplayShelf.user_dir = TEST_DIR
	_test_order()
	_test_failures()
	_test_plan_again()
	_test_playing_on()
	_test_stand_ins()
	await _test_studio()
	for file_name: String in DirAccess.get_files_at(TEST_DIR):
		DirAccess.remove_absolute(TEST_DIR.path_join(file_name))
	DirAccess.remove_absolute(TEST_DIR)
	print("film_voices_test: %s" % ("OK" if _failures == 0 else "%d failures" % _failures))
	quit(mini(_failures, 1))


func _test_order() -> void:
	var service := FakeVoice.new()
	var voices := FilmVoices.new()
	var play := ScreenplayParser.parse(FILM)
	var said := play.get_spoken_cues()
	voices.follow(play, service)
	_check(service.asked == (["Câu một.", "Câu hai."] as Array[String]), "only the first lines are asked for: %s" % [service.asked])
	_check(voices.get_state(said[1]) == FilmVoices.State.MAKING and voices.get_state(said[2]) == FilmVoices.State.WAITING and voices.get_state(play.cues[0]) == FilmVoices.State.NONE, "each line knows how far it is")
	var told := [0]
	voices.changed.connect(func() -> void: told[0] += 1)
	service.answer("Câu một.", 1.0)
	_check(service.asked.back() == "Câu ba." and voices.count_ready() == 1 and voices.pick().keys() == [said[0]] and told[0] == 1, "one done, the next is asked for")
	# The script is changed: a line less, a new one, one said twice.
	var changed := ScreenplayParser.parse(FILM.replace("Hùng: Câu ba.\n", "").replace("Lan: Câu năm.", "Lan: Câu mới.\nLan: Câu mới."))
	voices.follow(changed, service)
	_check(voices.count_ready() == 1 and voices.count_lines() == 5 and service.asked.size() == 3, "the voices so far are kept, and no more asked for than before")
	service.answer("Câu ba.", 1.0)
	_check(voices.count_ready() == 1 and service.asked.back() == "Câu bốn.", "a line that is gone makes room")
	service.answer("Câu hai.", 1.0)
	service.answer("Câu bốn.", 1.0)
	service.answer("Câu mới.", 1.0)
	_check(voices.count_ready() == 5 and not voices.is_making() and service.asked.count("Câu mới.") == 1, "the same line is made once")
	voices.follow(play, null)
	_check(voices.get_state(said[0]) == FilmVoices.State.SILENT and not voices.is_making(), "without a service all are silent")
	service.free()


func _test_failures() -> void:
	var service := FakeVoice.new()
	var voices := FilmVoices.new()
	var play := ScreenplayParser.parse(FILM)
	voices.follow(play, service)
	service.lines["Câu một."]._resolve(null, "timeout")
	service.lines["Câu hai."]._resolve(null, "http_400")
	for text: String in ["Câu ba.", "Câu bốn.", "Câu năm."]:
		service.answer(text, 1.0)
	_check(service.asked.back() == "Câu một." and voices.is_making(), "a busy service is asked once more, last: %s" % [service.asked])
	service.lines["Câu một."]._resolve(null, "timeout")
	_check(not voices.is_making() and voices.count_ready() == 3 and service.asked.size() == 6, "and not a third time")
	service.problem = "offline"
	voices.follow(ScreenplayParser.parse(FILM.replace("Câu", "Lời")), service)
	_check(not voices.is_making() and voices.count_ready() == 0, "nobody waits for a service that is gone")
	service.free()


# ElevenLabs lines cost credits: a stand-in reads them until they are bought.
func _test_stand_ins() -> void:
	for voice: String in ScreenplayVocabulary.load_default().voices:
		_check(VoiceTags.is_studio_voice(voice) == ScreenplayVoices.STAND_INS.has(voice), "%s has a stand-in if it costs credits" % voice)
	var service := VoiceService.new()
	root.add_child(service)
	service.enabled = false
	service.cache_dir = TEST_DIR
	var play := ScreenplayParser.parse("""Nhân vật Bà: bà lão, giọng Bà Thơm-emotions chậm
Lời dẫn: Đêm ba mươi.
Bà (thì thầm): Ai đấy?
Bà (thì thầm): Ai đấy?
Bà (hét): Đi đi!
Bà (sợ): [crying] Con ơi.""")
	var cues := play.get_spoken_cues()
	var said := cues.map(func(cue: ScreenplayCue) -> String: return ScreenplayCasting.pick_request(cue, service, true).text)
	_check(said == ["Đêm ba mươi.", "[whispers] Ai đấy?", "[whispers] Ai đấy?", "Đi đi!", "[crying] Con ơi."], "a mood is told by a tag, unless the line has one: %s" % [said])
	var shout := ScreenplayCasting.pick_request(cues[3], service, true)
	_check(shout.style.request_fields() == ({"speed": 0.85, "effort": 2.0} as Dictionary[String, float]), "a shout by its effort: %s" % [shout.style.request_fields()])
	var draft := ScreenplayCasting.pick_request(cues[4], service)
	_check(draft.voice == "Bà Cụ" and draft.text.strip_edges() == "Con ơi." and draft.style == cues[4].voice_style, "a stand-in reads it as any other voice")
	var unbought := ScreenplayCasting.list_unbought(play, service)
	_check(unbought.size() == 3 and ScreenplayCasting.count_characters(unbought) == "[whispers] Ai đấy?Đi đi![crying] Con ơi.".length(), "the same line costs once")
	service._save(service.cache_key(unbought[0].text, unbought[0].voice, unbought[0].style), PackedByteArray([0, 0]))
	_check(ScreenplayCasting.pick_request(cues[1], service).is_studio() and not ScreenplayCasting.pick_request(cues[3], service).is_studio(), "bought, it is used everywhere")
	_check(ScreenplayCasting.list_requests(play, service).filter(func(request: Dictionary) -> bool: return request["is_studio"]).size() == 2, "and listed so")
	# The page asks before anything is bought.
	var own: VoiceService = root.get_node(^"Voice")
	own.studio_key = ""
	var sheet := ExportSheet.new(play)
	root.add_child(sheet)
	sheet.buys_voices = true
	sheet._show_choices()
	_check(not sheet.buys_voices and not sheet._unbought.is_empty(), "without the key nothing can be bought")
	own.studio_key = "x"
	sheet._show_choices()
	_check(not sheet.buys_voices, "a draft unless the person chooses")
	sheet._usage = {"characters": 39990, "limit": 40000}
	sheet._choose(720, 30, true)
	_check(sheet.buys_voices and not sheet.has_bought, "chosen, not bought yet")
	own.studio_key = ""
	sheet.free()
	service.clear_cache()
	service.free()


# The same cues planned twice are planned the same.
func _test_plan_again() -> void:
	var play := ScreenplayParser.parse(FILM)
	var plan := StageTimeline.new(play, func(_cue: ScreenplayCue) -> float: return 2.0)
	var before := play.cues.map(_describe)
	var again := StageTimeline.new(play, func(_cue: ScreenplayCue) -> float: return 2.0)
	_check(before == play.cues.map(_describe) and plan.total_seconds == again.total_seconds, "a film planned again is the same, its blows land once")


# Voices come in any order while every sample film plays.
func _test_playing_on() -> void:
	var random := RandomNumberGenerator.new()
	random.seed = 7
	for file_name: String in DirAccess.get_files_at("res://Screenplays"):
		if file_name.get_extension() == "txt":
			_play_with_late_voices(file_name, FileAccess.get_file_as_string("res://Screenplays".path_join(file_name)), random)
	_play_with_late_voices("FILM", FILM, random)


func _play_with_late_voices(film: String, text: String, random: RandomNumberGenerator) -> void:
	var play := ScreenplayParser.parse(text)
	var stage := StageView.new()
	stage.size = Vector2(320, 180)
	root.add_child(stage)
	stage.open(play)
	stage.play()
	var voices: Dictionary[ScreenplayCue, AudioStream] = {}
	var missing := play.get_spoken_cues()
	var is_still := true
	while stage.time < stage.timeline.total_seconds - 0.5 and stage.time < 40.0:
		stage.advance(0.1)
		if missing.is_empty() or random.randf() > 0.15:
			continue
		var cue: ScreenplayCue = missing.pop_at(random.randi() % missing.size())
		var data := PackedByteArray()
		data.resize(16000 * random.randi_range(1, 6))
		voices[cue] = VoiceWav.pcm_stream(data, 8000)
		var before := play.cues.slice(0, stage._next_cue).map(_describe)
		stage.take_voices(voices)
		is_still = is_still and before == play.cues.slice(0, stage._next_cue).map(_describe)
	_check(is_still, "%s: what has begun stays as it was" % film)
	stage.rewind()
	_check(stage.take_voices(voices), "%s: from the beginning every voice is taken" % film)
	var fresh := ScreenplayParser.parse(text)
	var lengths: Array = play.cues.map(func(cue: ScreenplayCue) -> float: return voices[cue].get_length() if voices.has(cue) else 0.0)
	var wanted := StageTimeline.new(fresh, func(cue: ScreenplayCue) -> float: return lengths[fresh.cues.find(cue)])
	_check(is_equal_approx(wanted.total_seconds, stage.timeline.total_seconds) and fresh.cues.map(_describe) == play.cues.map(_describe), "%s: and the film is as if they had been there" % film)
	stage.free()


func _test_studio() -> void:
	root.size = Vector2i(1280, 720)
	var studio := StudioScreen.new()
	root.add_child(studio)
	var service := FakeVoice.new()
	root.add_child(service)
	studio._voice = service
	studio.add_script(FILM)
	studio._open_tab(LibraryShelves.SCRIPT)
	await process_frame
	await process_frame
	var panel := studio._library.script_panel
	var cues := studio.stage.timeline.cues
	_check(studio._status.text.contains("0/5") and panel._voiced.visible and panel._voiced.text.contains("0/5"), "the script and the status say how far the voices are")
	service.answer("Câu một.", 6.0)
	_check(panel._voiced.text.contains("1/5") and is_equal_approx(cues[1].seconds, 6.0 + StageTimeline.LINE_PAUSE_SEC) and studio._timeline._plan == studio.stage.timeline, "the first voice is in the film before the others")
	_check(studio._outline.scenes[1].start == cues[5].start and studio._transport._length == FilmOutline.as_clock(studio.stage.timeline.total_seconds), "and what follows has moved")
	studio.toggle_play()
	studio.stage.advance(1.0)
	_check(studio.stage._audio._voice.stream != null, "it is heard at once")
	service.answer("Câu hai.", 5.0)
	_check(studio.stage.is_playing and is_equal_approx(cues[4].seconds, 5.0 + StageTimeline.LINE_PAUSE_SEC) and not studio._has_late_voices, "the next joins while the film plays")
	# In the second scene, past a line still silent.
	studio.go_to_scene(studio._outline.scenes[1].line)
	studio.toggle_play()
	studio.look_at_time(cues[7].start + 0.2)
	studio._settle()
	service.answer("Câu ba.", 9.0)
	_check(studio._has_late_voices and cues[6].seconds < 5.0, "a line before the moment shown waits")
	studio.toggle_play()
	while studio.is_looking():
		await process_frame
	_check(not studio._has_late_voices and studio.stage.is_playing and cues[6].seconds > 9.0 and absf(studio.stage.time - cues[7].start - 0.2) < 0.2, "until the film goes on, from the same moment: %f" % (studio.stage.time - cues[7].start))
	studio.toggle_play()
	# Nothing moves under a hand.
	var plan := studio.stage.timeline
	studio._timeline._press(Vector2(cues[8].start * studio._timeline._px_per_sec + 4.0, studio._timeline._get_track_y(0) + 6.0))
	service.answer("Câu năm.", 4.0)
	_check(studio.stage.timeline == plan and studio._voices.count_ready() == 4, "a voice waits while a step is held")
	studio._timeline.cancel_drag()
	service.answer("Câu bốn.", 4.0)
	_check(cues[8].seconds > 4.0 and studio._status.text == "" and not panel._voiced.visible, "when all are there nothing is said any more")
	studio.free()
	service.free()


static func _describe(cue: ScreenplayCue) -> Array:
	return [cue.start, cue.seconds, cue.impacts.duplicate(), cue.from_x, cue.to_x, cue.rest_x, cue.move_seconds, cue.guard_sec, cue.missed_until, cue.answer_id, cue.is_blocked]


func _check(is_right: bool, what: String) -> void:
	if not is_right:
		_failures += 1
		push_error("film_voices_test: " + what)
