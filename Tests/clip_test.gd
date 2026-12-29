extends SceneTree

# Headless test of a film's intro and outro: said in text and in JSON,
# planned before and after the story, shown and heard at the right moment,
# reached by a jump, and left alone by the studio's changes.

const CLIP: String = "Người Nhà Thứ Mười chương 1"
const STORY: String = "Tên: Thử\nKhung: ngang\nNhân vật Lan: nữ\n\nCảnh: rừng trúc\nNhạc: yên bình\nLan vào từ trái\nLan: Chào.\n"
const INTRO: StringName = &"intro.tenth_house_1"
const OUTRO: StringName = &"outro.tenth_house_1"
## The videos of the clips made for every shape of film.
const SHAPES: Dictionary[String, Vector2i] = {"ngang": Vector2i(1920, 1080), "dọc": Vector2i(1080, 1920), "vuông": Vector2i(1080, 1080)}

var _failed: bool = false


func _initialize() -> void:
	await process_frame
	_check_words()
	_check_json()
	_check_plan()
	_check_draft()
	await _check_stage()
	await _check_shapes()
	if not _failed:
		print("Clip test passed")
	quit(1 if _failed else 0)


func _check_words() -> void:
	var play := ScreenplayParser.parse("Mở đầu: %s\nKết: bình lưu ly vỡ\n%s" % [CLIP, STORY])
	_check(play.is_valid() and play.intro_id == INTRO and play.outro_id == OUTRO, "both are read: %s" % [play.problems])
	_check(play.cues.size() == ScreenplayParser.parse(STORY).cues.size(), "they are no steps")
	var none := ScreenplayParser.parse("Mở đầu: không\nKết: tắt\n" + STORY)
	_check(none.is_valid() and none.intro_id == &"" and none.outro_id == &"", "none of them")
	var wrong := ScreenplayParser.parse("Mở đầu: gì đó\n" + STORY)
	_check(wrong.problem_lines == PackedInt32Array([1]) and wrong.problems[0].contains("chương 1"), "an unknown one is a problem that names those there are: %s" % [wrong.problems])
	_check(not ScreenplayParser.parse("Mở đầu: " + CLIP).is_valid(), "an intro alone is no film")
	var words := ScreenplayVocabulary.load_default()
	for id: StringName in words.intros.values() + words.outros.values():
		for ratio_id: StringName in words.ratios.values():
			_check(StageClip.get_seconds(id) > 1.0 and ResourceLoader.exists(StageClip.find_video(id, ratio_id)), "%s has its files for %s" % [id, ratio_id])


func _check_json() -> void:
	var source := "Mở đầu: %s\nKết: %s\n%s" % [CLIP, CLIP, STORY]
	for uses_ids: bool in [false, true]:
		var film := ScreenplayJsonWriter.write_data(source, uses_ids)
		_check(film.get("intro") == (String(INTRO) if uses_ids else CLIP.to_lower()) and film.has("outro"), "written: %s" % film.get("intro"))
		var again := ScreenplayJsonReader.read_data(film)
		_check(again.problems.is_empty() and again.screenplay.intro_id == INTRO and again.screenplay.outro_id == OUTRO, "and read back: %s" % [again.problems])
	var film := ScreenplayJsonWriter.write_data(STORY)
	_check(not film.has("intro") and not film.has("outro"), "nothing is said of what is not there")
	film.merge({"intro": true, "outro": false})
	var short := ScreenplayJsonReader.read_data(film)
	_check(short.problems.is_empty() and short.screenplay.intro_id == &"intro.falevon" and short.screenplay.outro_id == &"", "true is the one for every film, false none")
	film["intro"] = "gì đó"
	film["outro"] = 3
	var wrong := ScreenplayJsonReader.read_data(film).problems
	_check(wrong.size() == 2 and wrong.any(func(problem: String) -> bool: return problem.begins_with("intro:")) and wrong.any(func(problem: String) -> bool: return problem.begins_with("outro:")), "mistakes are told by their key: %s" % [wrong])
	_check((ScreenplayCatalog.make_schema()["properties"] as Dictionary).has("intro"), "agents are told")


func _check_plan() -> void:
	var bare := _plan(STORY)
	var full := _plan("Mở đầu: %s\nKết: %s\n%s" % [CLIP, CLIP, STORY])
	var intro := StageClip.get_seconds(INTRO)
	var outro := StageClip.get_seconds(OUTRO)
	_check(absf(intro - 20.0) < 0.1 and absf(outro - 19.4) < 0.1, "their lengths: %f %f" % [intro, outro])
	_check(is_equal_approx(full.total_seconds, bare.total_seconds + intro + outro) and bare.total_seconds == bare.story_end, "the film is that much longer")
	for index: int in bare.cues.size():
		_check(is_equal_approx(full.cues[index].start, bare.cues[index].start + intro), "the story is the same, later")
	_check(full.find_clip(0.0) == INTRO and full.find_clip(intro) == &"" and full.find_clip(full.story_end) == OUTRO and full.find_clip(full.total_seconds) == OUTRO, "which is shown when")
	_check(bare.find_clip(0.0) == &"" and bare.find_clip(bare.total_seconds) == &"", "none without them")
	var outline := FilmOutline.new(full)
	_check(outline.scenes[0].start == intro and outline.scenes[-1].end == full.story_end, "they are in no scene")


func _check_draft() -> void:
	var draft := ScreenplayDraft.new(STORY)
	draft.set_setting(&"command.intro", "Mở đầu: " + CLIP)
	_check(draft.play.intro_id == INTRO and draft.scenes.size() == 1, "a setting, not a step: %s" % draft.get_text())
	draft.set_setting(&"command.intro", "Mở đầu: không")
	_check(draft.play.intro_id == &"" and draft.get_text().count("Mở đầu") == 1, "set again in its place")


func _check_stage() -> void:
	var stage := StageView.new()
	stage.size = Vector2(640, 360)
	root.add_child(stage)
	stage.set_process(false)
	stage.open(ScreenplayParser.parse("Mở đầu: %s\nKết: %s\n%s" % [CLIP, CLIP, STORY]))
	var ends: Array[bool] = [false]
	stage.finished.connect(func() -> void: ends[0] = true)
	var plan := stage.timeline
	var sound := FilmSound.new()
	stage.play()
	var heard: Dictionary[StringName, bool] = {}
	var is_right := true
	var is_in_time := true
	while stage.is_playing and stage.time < plan.total_seconds + 1.0:
		await process_frame
		Sound.set_film(sound)
		stage.advance(1.0 / 30.0)
		Sound.set_film(null)
		var id := plan.find_clip(stage.time)
		is_right = is_right and stage._clip.id == id and stage._clip.visible == (id != &"")
		if id != &"":
			heard[id] = heard.get(id, false) or sound.is_speaking()
			var at := stage.time - plan.get_clip_start(stage.time)
			# It rewinds itself once its last picture is shown.
			if at < StageClip.get_seconds(id) - 0.1:
				is_in_time = is_in_time and absf(stage._clip._player.stream_position - (at - StageClip.HALF_PICTURE_SEC)) < 0.004
		sound.take(1600)
	_check(ends[0], "the film ends after the outro")
	_check(is_right, "each clip is seen in its time only")
	_check(is_in_time, "on the picture of that moment, however long the app's frames are")
	_check(heard.get(INTRO, false) and heard.get(OUTRO, false), "and heard")
	for at: float in [3.0, plan.intro_seconds + 1.5, plan.story_end + 5.0, 12.0, plan.intro_seconds + 0.5]:
		stage.seek(at)
		_check(is_equal_approx(stage.time, at) and stage._clip.id == plan.find_clip(at) and not stage.is_playing, "a jump to %.1f" % at)
		stage.play()
		stage.advance(0.05)
		_check(stage._clip.id == plan.find_clip(at) and stage.is_playing, "and on from there")
	stage.seek(plan.story_end + 5.0)
	_check(absf(stage._audio._voice_from - 5.0) < 0.01, "a jump into a clip finds its sound: %f" % stage._audio._voice_from)
	_check(not stage.has_actor("Lan"), "nobody of the story can be taken hold of under it")
	stage.seek_scene(7)
	_check(is_equal_approx(stage.time, plan.intro_seconds) and stage._clip.id == &"", "the first scene begins after the intro")
	stage.rewind()
	_check(stage.time == 0.0 and stage._clip.id == &"", "back at the beginning")
	stage.queue_free()
	await process_frame


# A clip for every film fills the frame of each, for as long as its sound.
func _check_shapes() -> void:
	var stage := StageView.new()
	root.add_child(stage)
	stage.set_process(false)
	for shape: String in SHAPES:
		stage.size = Vector2(SHAPES[shape]) / 4.0
		stage.open(ScreenplayParser.parse("Mở đầu: chung\nKết: chung\n" + STORY.replace("Khung: ngang", "Khung: " + shape)))
		for at: float in [1.0, stage.timeline.story_end + 1.0]:
			stage.seek(at)
			await process_frame
			_check(String(stage._clip.id).ends_with(".falevon") and Vector2i(stage._clip._picture.texture.get_size()) == SHAPES[shape], "%s at %.1f is %s" % [shape, at, stage._clip._picture.texture.get_size()])
			_check(absf(stage._clip._player.get_stream_length() - StageClip.get_seconds(stage._clip.id)) < 0.1, "the picture is as long as the sound: %f" % stage._clip._player.get_stream_length())
	stage.queue_free()
	await process_frame


func _plan(source: String) -> StageTimeline:
	return StageTimeline.new(ScreenplayParser.parse(source), func(_cue: ScreenplayCue) -> float: return 0.0)


func _check(condition: bool, message: String) -> void:
	if not condition:
		push_error("Clip test: " + message)
		_failed = true
