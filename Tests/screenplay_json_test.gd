extends SceneTree

# Headless test of the ways in and out of the studio for other programs: a
# script goes to JSON and back unchanged, every word is taken in JSON by
# phrase and by id, mistakes name their place, templates are whole films,
# the catalog, schema and agent kit hold what the engine knows, and the
# studio's pages open what they are given. Scripts are saved to TEST_DIR.

const TEST_DIR: String = "user://screenplays_json_test"
const CAST: String = "\"cast\": [{\"name\": \"Lan\", \"traits\": [\"nữ\", \"kiếm\"]}, {\"name\": \"Hùng Anh\", \"traits\": [\"nam\"]}]"
const SCRIPT_TEXT: String = """# Về bộ phim
Tên: Thử "nháy" và \\ gạch
Khung: ngang
Phụ đề: tắt
Nhân vật Lan: nữ, kiếm, tóc dài đen, áo #12ab34, giọng Mai Anh chậm
Nhân vật Hùng: sói, khiên, to lớn

Hùng cười lớn
# Gặp nhau
Cảnh (Gặp nhau): đỉnh núi, đêm, mưa, cắt thẳng
Nhạc: căng thẳng, nhỏ
+ Hùng vào từ trái trong 2.5 giây
Hùng (kiên định, giọng Quang Sơn chậm): Đường này: không đi được.
Lan (hét, trầm): Tránh ra!
Lan tung mưa lửa vào Hùng
# Đòn cuối
Lan đâm Hùng
Hiệu ứng: sét ở Hùng trong 3 giây
Máy quay: cận Lan
Lan bay lên trời
Lời dẫn (buồn): Hết.
Chờ: 1.5
Chữ: Hết
# Cuối phim
"""

var _failures: int = 0
var _words := ScreenplayVocabulary.load_default()


func _initialize() -> void:
	await process_frame
	ScreenplayShelf.user_dir = TEST_DIR
	_test_round_trip()
	_test_camera()
	_test_every_word()
	_test_exact_places()
	_test_problems()
	_test_templates()
	_test_catalog()
	_test_kit()
	await _test_pages()
	for file_name: String in DirAccess.get_files_at(TEST_DIR):
		DirAccess.remove_absolute(TEST_DIR.path_join(file_name))
	print("screenplay_json_test: %s" % ("OK" if _failures == 0 else "%d failures" % _failures))
	quit(1 if _failures > 0 else 0)


func _check(condition: bool, what: String) -> void:
	if not condition:
		_failures += 1
		printerr("FAIL: %s" % what)


func _describe(source: String) -> Array:
	var play := ScreenplayParser.parse(source)
	var cues := play.cues.map(func(cue: ScreenplayCue) -> Array:
		var style := cue.voice_style
		return [cue.kind, cue.actor, cue.target, cue.id, cue.time_id, cue.weather_id, cue.skill_id, cue.element_id, cue.spot_id, cue.text, cue.mood_id, cue.voice, cue.asked_seconds,
			cue.level_id, cue.transition_id, cue.is_with_previous, cue.angle_id, cue.move_id, cue.is_cut, cue.zoom, cue.shift, [style.speed, style.pitch, style.volume, style.effort] if style != null else []])
	var cast := play.cast.values().map(func(actor: ScreenplayActor) -> Array: return [actor.name, actor.get_look_key(), actor.is_big, actor.is_small, actor.voice, actor.voice_tones])
	return [play.title, play.ratio_id, play.pace_id, play.has_subtitles, cast, cues, play.problems.size()]


func _count_remarks(source: String) -> int:
	return source.count("\n#") + (1 if source.begins_with("#") else 0)


func _test_round_trip() -> void:
	var json_text := ScreenplayJsonWriter.write(SCRIPT_TEXT)
	var data: Dictionary = JSON.parse_string(json_text)
	_check(data["cast"].size() == 2 and data["cast"][0]["voice"] == "Mai Anh chậm" and data["scenes"].size() == 2, "cast and scenes: %s" % json_text)
	_check(json_text.contains("\"act\": \"đâm\"") and json_text.contains("\"place\": \"đỉnh núi\""), "the writer's own words are kept")
	_check(json_text.contains("\"line\": \"Lan bay lên trời\""), "a line not understood is kept")
	var reading := ScreenplayJsonReader.read(json_text)
	_check(_describe(reading.text) == _describe(SCRIPT_TEXT), "there and back it is the same film:\n%s\n%s" % [_describe(reading.text), _describe(SCRIPT_TEXT)])
	_check(_count_remarks(reading.text) == _count_remarks(SCRIPT_TEXT), "with its remarks: %s" % reading.text)
	_check(reading.problems.size() == 1 and reading.problems[0].begins_with("scenes[1].steps["), "the mistake is on its step: %s" % [reading.problems])
	_check(ScreenplayJsonWriter.write(reading.text) == json_text, "and the same JSON again")
	var colorful := "Nhịp: chậm\nHiệu ứng cảm xúc: tắt\nNhân vật Lan: nữ, kiếm\nCảnh: làng quê\nHiệu ứng: lửa màu xanh ở Lan trong 3 giây\nHiệu ứng: hào quang màu #ff8800 ở Lan\nHiệu ứng: mắt quỷ ở Lan"
	for uses_ids: bool in [false, true]:
		var written := ScreenplayJsonWriter.write(colorful, uses_ids)
		var again := ScreenplayJsonReader.read(written)
		_check(again.problems.is_empty() and not again.screenplay.has_mood_effects and again.screenplay.pace_id == &"pace.slow" and written.count("\"color\"") == 2 and not written.contains("\"line\""), "effects with colours: %s %s" % [written, again.problems])
		_check(again.screenplay.cues[1].color == ScreenplayParser.parse(colorful).cues[1].color, "in the same colour")
	for sample: String in DirAccess.get_files_at(ScreenplayShelf.SAMPLES_DIR):
		var source := ScreenplayShelf.read(sample)
		if source != "":
			_check(_describe(ScreenplayJsonReader.read(ScreenplayJsonWriter.write(source)).text) == _describe(source), "%s is the same film as JSON" % sample)
	_check(ScreenplayJsonReader.read("```json\n%s```" % json_text).text == reading.text, "the marks a chat puts around JSON do not matter")


# A film of one step, which has to read well; its last cue.
func _read_step(step: Dictionary) -> ScreenplayCue:
	var reading := _read_film_of(step)
	_check(reading.problems.is_empty(), "%s reads: %s" % [step, reading.problems])
	return reading.screenplay.cues[-1]


func _read_film_of(step: Dictionary) -> ScreenplayJsonReader.Reading:
	var film: Dictionary = JSON.parse_string("{%s, \"scenes\": [{\"place\": \"làng quê\", \"steps\": []}]}" % CAST)
	film["scenes"][0]["steps"].append(step)
	return ScreenplayJsonReader.read_data(film)


# Where the studio put somebody by dragging outlives JSON.
func _test_exact_places() -> void:
	const CAST: String = "Nhân vật Lan: nữ, kiếm\nCảnh: làng quê\n"
	for line: String in ["Lan đứng sẵn chỗ -30", "Lan vào chỗ 25", "Lan vào từ trái tới chỗ 25", "Lan đi tới chỗ 0", "+ Lan chạy tới chỗ -12 trong 2 giây", "Lan hiện ra chỗ 60"]:
		var cue := ScreenplayParser.parse(CAST + line).cues[-1]
		for uses_ids: bool in [false, true]:
			var written := ScreenplayJsonWriter.write(CAST + line, uses_ids)
			var again := ScreenplayJsonReader.read(written)
			_check(again.problems.is_empty() and written.contains("\"x\"") and not written.contains("\"line\""), "\"%s\" in JSON: %s %s" % [line, written, again.problems])
			var other := again.screenplay.cues[-1]
			_check(other.asked_x == cue.asked_x and other.spot_id == cue.spot_id and other.asked_seconds == cue.asked_seconds and other.id == cue.id, "\"%s\" and back: %s" % [line, again.text])
	_check(not ScreenplayJsonWriter.write(CAST + "Lan vào từ trái\nLan: Chào anh.").contains("\"line\""), "a step without a place is no plain line")
	_check(_read_step({"who": "Lan", "act": "act.stand", "x": 900}).asked_x == ScreenplayParser.MAX_PLACE_X, "nobody is put out of sight")
	_check(not _read_film_of({"who": "Lan", "act": "act.stand", "x": "giữa"}).problems.is_empty(), "a place that is no number is a problem")


func _test_camera() -> void:
	var cue := _read_step({"camera": "shot.eyes", "target": "Lan", "angle": "angle.front", "move": "move.push", "seconds": 4, "cut": true, "zoom": 1.3, "shift": [10, -5]})
	_check(cue.id == &"shot.eyes" and cue.target == "Lan" and cue.angle_id == &"angle.front" and cue.move_id == &"move.push", "a shot, whom, from where and how")
	_check(cue.asked_seconds == 4.0 and cue.is_cut and is_equal_approx(cue.zoom, 1.3) and cue.shift.is_equal_approx(Vector2(10, -5)), "for how long, how close and how far beside")
	for wrong: Dictionary in [{"zoom": "gần"}, {"zoom": 0}, {"shift": 10}, {"shift": [1]}, {"shift": [1, "a"]}, {"cut": "có"}, {"angle": "angle.inside"}, {"move": "move.fly"}]:
		_check(not _read_film_of({"camera": "shot.close", "target": "Lan"}.merged(wrong)).problems.is_empty(), "%s is a problem" % wrong)
	var guide := FileAccess.get_file_as_string("res://Data/Screenplay/agent_guide.md")
	var steps := 0
	for line: String in guide.get_slice("## The camera", 1).get_slice("## Rules", 0).split("\n"):
		if line.begins_with("{"):
			steps += 1
			var reading := _read_film_of(JSON.parse_string(line.trim_suffix(",")))
			_check(reading.problems.is_empty() and ScreenplayParser.parse(reading.text).is_valid(), "the guide's step works: %s %s" % [line, reading.problems])
	_check(steps >= 8, "the guide shows how to film")


func _test_every_word() -> void:
	for entry: Array in [
		[_words.actions, {"who": "Lan", "target": "Hùng Anh", "spot": "spot.left", "seconds": 2}, "act"], [_words.musics, {"level": "nhỏ"}, "music"], [_words.sounds, {"level": "level.loud"}, "sound"],
		[_words.shots, {"target": "hùng anh"}, "camera"], [_words.angles, {"camera": "shot.close", "target": "Lan"}, "angle"], [_words.camera_moves, {"camera": "shot.close", "target": "Lan"}, "move"],
		[_words.effects, {"target": "Lan", "together": true}, "effect"],
	]:
		var table: Dictionary = entry[0]
		for word: String in table.keys() + table.values().map(func(id: StringName) -> String: return String(id)):
			if word == "" or table.get(word, StringName(word)) == &"act.skill":
				continue
			var step: Dictionary = entry[1].duplicate()
			if entry[2] == "act":
				step["mood"] = "nghi ngờ"
			step[entry[2]] = word
			var reading := _read_film_of(step)
			# Not everybody may do everything, but the text must be the same.
			if not table.has(word):
				step[entry[2]] = table.find_key(StringName(word))
				_check(reading.text == _read_film_of(step).text, "%s \"%s\" is its word" % [entry[2], word])
			else:
				_check(reading.text.contains(word), "%s \"%s\" is itself" % [entry[2], word])
	for word: String in _words.moods.keys() + _words.moods.values():
		_check(_read_step({"who": "Lan", "say": "Này: anh (ấy)!", "mood": word, "voice": "giọng Mai Anh trầm"}).mood_id == _words.moods.get(word, StringName(word)), "mood \"%s\"" % word)
	for word: String in _words.skills.keys() + _words.skills.values():
		_check(_read_step({"who": "Lan", "act": "act.skill", "skill": word, "target": "Hùng Anh"}).skill_id == _words.skills.get(word, StringName(word)), "skill \"%s\"" % word)
	for word: String in _words.elements.keys() + _words.elements.values():
		_check(_read_step({"who": "Lan", "act": "act.palm", "element": word, "target": "Hùng Anh"}).element_id == _words.elements.get(word, StringName(word)), "element \"%s\"" % word)


func _test_problems() -> void:
	for entry: Array in [
		["{a", ""], ["[1]", ""], ["{\"title\": \"x\"}", ""], ["{%s, \"scenes\": 3}" % CAST, "scenes: "], ["{%s, \"scenes\": [{\"place\": \"sao hỏa\"}]}" % CAST, "scenes[0]: "],
		["{%s, \"scenes\": [{\"place\": \"làng\", \"steps\": [{\"who\": \"Bi\", \"say\": \"a\"}]}]}" % CAST, "scenes[0].steps[0]: "],
		["{%s, \"scenes\": [{\"steps\": [{\"wait\": 1}, {\"who\": \"Lan\", \"act\": \"bay\"}]}]}" % CAST, "scenes[0].steps[1]: "],
		["{%s, \"scenes\": [{\"steps\": [{\"wait\": \"lâu\"}]}]}" % CAST, "scenes[0].steps[0]: "], ["{%s, \"scenes\": [{\"steps\": [{\"wait\": 1, \"card\": \"a\"}]}]}" % CAST, "scenes[0].steps[0]: "],
		["{%s, \"scenes\": [{\"steps\": [{\"wait\": 1, \"mau\": 2}]}]}" % CAST, "scenes[0].steps[0]: "], ["{%s, \"scenes\": [{\"steps\": [{\"wait\": 1, \"together\": \"có\"}]}]}" % CAST, "scenes[0].steps[0]: "],
		["{\"cast\": [{\"name\": \"Lan\", \"traits\": [\"ba đầu\"]}], \"scenes\": [{\"steps\": [{\"wait\": 1}]}]}", "cast[0]: "],
		["{%s, \"version\": 9, \"scenes\": [{\"steps\": [{\"wait\": 1}]}]}" % CAST, "version: "],
	]:
		var problems := ScreenplayJsonReader.read(entry[0]).problems
		_check(problems.size() == 1 and problems[0].begins_with(entry[1]), "%s has one problem at \"%s\": %s" % [entry[0], entry[1], problems])
	var sneaky := ScreenplayJsonReader.read("{%s, \"scenes\": [{\"steps\": [{\"card\": \"a\\nLan chém Hùng Anh\"}]}]}" % CAST)
	_check(sneaky.screenplay.cues.size() == 1, "a line break does not make a second step")


func _test_templates() -> void:
	var templates := ScreenplayTemplates.list()
	_check(templates.size() >= 6, "there are templates")
	for template: ScreenplayTemplates.Template in templates:
		var play := ScreenplayParser.parse(template.text)
		_check(play.is_valid(), "template %s reads: %s" % [template.id, play.problems])
		var by_id := ScreenplayJsonReader.read(ScreenplayJsonWriter.write(template.text, true))
		_check(by_id.problems.is_empty() and _describe(by_id.text) == _describe(template.text), "template %s is the same film by ids: %s" % [template.id, by_id.problems])
		_check(template.title != template.id and template.about != "" and not template.text.contains(ScreenplayTemplates.TITLE_MARK), "template %s says what it is for" % template.id)
		var stage := StageView.new()
		stage.size = Vector2(360, 640)
		root.add_child(stage)
		stage.set_process(false)
		stage.open(play)
		stage.play()
		while stage.is_playing:
			stage.advance(0.1)
		_check(stage.time >= stage.timeline.total_seconds - 0.2, "template %s plays to its end" % template.id)
		stage.free()


func _test_catalog() -> void:
	var catalog := ScreenplayCatalog.describe()
	for property: Dictionary in _words.get_property_list():
		if property["usage"] & PROPERTY_USAGE_SCRIPT_VARIABLE and property["usage"] & PROPERTY_USAGE_EDITOR and property["type"] == TYPE_DICTIONARY and property["name"] != "commands":
			_check(catalog.has(property["name"]) and catalog[property["name"]]["use"] != "", "table %s is in the catalog, with its use" % property["name"])
	var actions: Array = catalog["actions"]["words"]
	var listed := 0
	for word: Dictionary in actions:
		listed += 1 + word["also"].size()
	_check(listed == _words.actions.size(), "every way to say an action is listed")
	var tiger: Dictionary = catalog["beasts"]["words"].filter(func(word: Dictionary) -> bool: return word["id"] == "tiger")[0]
	_check(tiger["can_do"].has(&"act.pounce") and not tiger["can_do"].has(&"act.fly"), "the catalog says what an animal does")
	var animals := ScreenplayJsonReader.read("{\"cast\": [{\"name\": \"Mun\", \"traits\": [\"tiger\"]}, {\"name\": \"Lan\", \"traits\": [\"gender.female\", \"cưỡi ngựa\"]}], \"scenes\": [{\"steps\": [{\"who\": \"Mun\", \"act\": \"act.pounce\", \"target\": \"Lan\"}]}]}")
	_check(animals.problems.is_empty() and animals.screenplay.cast["Mun"].is_beast() and animals.screenplay.cast["Lan"].is_mounted(), "animals and riders read: %s" % [animals.problems])
	_check(ScreenplayCatalog.describe(["moods"]).keys() == ["moods"], "one table alone")
	var steps: Array = ScreenplayCatalog.make_schema()["properties"]["scenes"]["items"]["properties"]["steps"]["items"]["oneOf"]
	_check(steps.size() == ScreenplayJsonReader.STEP_KEYS.size() and steps[1]["properties"]["act"]["enum"].has("act.attack"), "the schema knows every step and its words")


func _test_kit() -> void:
	var files := ScreenplayAgentKit.make_files()
	var guide := files[ScreenplayAgentKit.GUIDE_FILE]
	_check(not guide.contains("{{") and guide.contains("`act.combo`: chém liên hoàn") and guide.contains(ScreenplayJsonReader.FORMAT), "the guide has the words and an example")
	var example := guide.get_slice("```json", 1).get_slice("```", 0)
	_check(ScreenplayJsonReader.read(example).problems.is_empty(), "the guide's example is right")
	for file_name: String in files:
		_check(not file_name.ends_with(".json") or JSON.parse_string(files[file_name]) is Dictionary, "%s is JSON" % file_name)
	var path := TEST_DIR.path_join("kit.zip")
	DirAccess.make_dir_recursive_absolute(TEST_DIR)
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_buffer(ScreenplayAgentKit.make_zip())
	file.close()
	var reader := ZIPReader.new()
	_check(reader.open(path) == OK and files.keys().all(func(file_name: String) -> bool: return reader.file_exists(file_name)) and reader.read_file(ScreenplayAgentKit.GUIDE_FILE).get_string_from_utf8() == guide, "and all is in the .zip")
	reader.close()


func _test_pages() -> void:
	var chosen := [""]
	var home := HomePage.new("")
	home.template_picked.connect(func(text: String) -> void: chosen[0] = text)
	root.add_child(home)
	(home.find_child("short_dialogue", true, false) as PressButton).pressed.emit()
	_check(chosen[0] == ScreenplayTemplates.find("short_dialogue").text and home.is_queued_for_deletion(), "a template is chosen")
	var page := ImportSheet.new()
	page.chosen.connect(func(text: String) -> void: chosen[0] = text)
	root.add_child(page)
	for entry: Array in [["", 0], ["{a", 0], ["xin chào", 0], [SCRIPT_TEXT, 1], [ScreenplayJsonWriter.write(SCRIPT_TEXT), 1], [ScreenplayJsonWriter.write(chosen[0]), 1]]:
		page.take(entry[0])
		var openers := page._result.get_children().filter(func(child: Node) -> bool: return child is PressButton and child.theme_type_variation == &"PrimaryButton")
		_check(openers.size() == entry[1], "\"%s\" can be opened: %s" % [(entry[0] as String).left(20), entry[1]])
	(page._result.get_child(-1) as PressButton).pressed.emit()
	_check(chosen[0] == ScreenplayJsonReader.read(ScreenplayJsonWriter.write(ScreenplayTemplates.find("short_dialogue").text)).text, "JSON is opened as text")
	var studio := StudioScreen.new()
	root.add_child(studio)
	studio.add_script(chosen[0])
	_check(ScreenplayShelf.read(studio.file_name) == chosen[0] and studio.source == chosen[0], "the studio keeps and opens it")
	studio._open_agent_export()
	_check(studio.get_child(-1) is AgentSheet, "and hands it out")
	studio.queue_free()
	await process_frame
