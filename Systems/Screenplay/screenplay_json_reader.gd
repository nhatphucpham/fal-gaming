class_name ScreenplayJsonReader
extends RefCounted
## Turns a screenplay written as JSON, the form other programs and AI
## agents write best, into the text the studio keeps. Words are those of
## the text form, or their ids. Every part becomes one line, so the parser
## judges it, and each problem names the part it is about. The shape is in
## Docs/systems/screenplay_agents.md.
## [codeblock]
## var reading := ScreenplayJsonReader.read(json_text)
## if reading.text != "": open_script(reading.text)
## [/codeblock]

const FORMAT: String = "falemag.screenplay"
const VERSION: int = 1
const FILM_KEYS: Array[String] = ["$schema", "format", "version", "title", "frame", "pace", "subtitles", "mood_effects", "intro", "outro", "note", "cast", "scenes"]
const ACTOR_KEYS: Array[String] = ["name", "traits", "voice"]
const SCENE_KEYS: Array[String] = ["name", "place", "time", "weather", "transition", "note", "steps"]
## What a step may be, by the key that says so, with its other keys.
const STEP_KEYS: Dictionary[String, Array] = {
	"say": ["who", "mood", "voice", "together", "delay"], "act": ["who", "mood", "skill", "element", "prop", "target", "spot", "x", "seconds", "together", "delay"], "narrate": ["mood", "voice", "together", "delay"],
	"music": ["level", "together", "delay"], "ambience": ["level", "together", "delay"], "sound": ["level", "together", "delay"], "camera": ["target", "prop", "spot", "angle", "move", "seconds", "cut", "zoom", "shift", "together", "delay"],
	"effect": ["target", "color", "spot", "seconds", "together", "delay"], "crowd": ["people", "count", "together", "delay"], "prop": ["way", "target", "hold", "on", "color", "spot", "x", "together", "delay"], "card": ["together", "delay"], "wait": ["together", "delay"], "note": [], "line": [],
}
## The tables a trait may name by id, with the word it then needs before it.
const TRAIT_TABLES: Dictionary[String, String] = {"genders": "", "races": "", "weapons": "", "builds": "", "accessories": "", "marks": "", "visages": "", "beasts": "", "hairs": "tóc ", "hats": "mũ "}


## What came of reading: the text, empty when there was nothing to make it
## of, how the parser understood it, and what is wrong.
class Reading:
	extends RefCounted
	var text: String = ""
	var screenplay: Screenplay
	## For people: "scenes[0].steps[2]: ...", the message in Vietnamese.
	var problems: Array[String] = []


var _words := ScreenplayVocabulary.load_default()
var _reading := Reading.new()
var _lines: PackedStringArray = []
## The part of the JSON each line comes from.
var _paths: PackedStringArray = []
var _names: Dictionary[String, bool] = {}
## Parts whose own problem is told already.
var _told: Dictionary[String, bool] = {}


static func read(json_text: String) -> Reading:
	return ScreenplayJsonReader.new()._read_text(json_text)


## The same from data already taken out of its JSON.
static func read_data(data: Variant) -> Reading:
	return ScreenplayJsonReader.new()._read_film(data)


## True when `text` looks like JSON rather than a script.
static func is_json(text: String) -> bool:
	return _strip(text).begins_with("{")


# Chat programs hand JSON over between ``` marks.
static func _strip(text: String) -> String:
	var bare := text.trim_prefix("\ufeff").strip_edges()
	if bare.begins_with("```"):
		bare = bare.substr(bare.find("\n") + 1).strip_edges().trim_suffix("```").strip_edges()
	return bare


func _read_text(json_text: String) -> Reading:
	var json := JSON.new()
	if json.parse(_strip(json_text)) != OK:
		_problem("", "JSON sai ở dòng %d: %s." % [json.get_error_line() + 1, json.get_error_message()])
		return _reading
	return _read_film(json.data)


func _read_film(data: Variant) -> Reading:
	if not data is Dictionary:
		_problem("", "kịch bản JSON phải là một đối tượng { ... } có \"cast\" và \"scenes\".")
		return _reading
	var film: Dictionary = data
	if not film.has("cast") and not film.has("scenes"):
		_problem("", "không thấy \"cast\" và \"scenes\", nên đây không phải kịch bản của Falemag.")
		return _reading
	if film.get("format", FORMAT) != FORMAT:
		_problem("format", "phải là \"%s\"." % FORMAT)
	if not _is_number(film.get("version", VERSION)) or float(film.get("version", VERSION)) > VERSION:
		_problem("version", "bản này đọc được phiên bản %d." % VERSION)
	_check_keys(film, FILM_KEYS, "")
	_add_note(film, "")
	_add("title", "Tên: " + _get_text(film, "title", ""))
	if film.has("frame"):
		_add("frame", "Khung: " + _say(_words.ratios, _get_text(film, "frame", "")))
	if film.has("pace"):
		_add("pace", "Nhịp: " + _say(_words.paces, _get_text(film, "pace", "")))
	_read_switch(film, "subtitles", "Phụ đề")
	_read_switch(film, "mood_effects", "Hiệu ứng cảm xúc")
	_read_clip(film, "intro", "Mở đầu", _words.intros)
	_read_clip(film, "outro", "Kết", _words.outros)
	_each(film, "cast", "", _read_actor)
	_each(film, "scenes", "", _read_scene)
	_reading.text = "\n".join(_lines) + "\n"
	_reading.screenplay = ScreenplayParser.parse(_reading.text)
	for index: int in _reading.screenplay.problems.size():
		var line := _reading.screenplay.problem_lines[index]
		var path := _paths[line - 1] if line > 0 else ""
		# That nothing is left to play is no news when the reasons are told.
		var is_told := _told.has(path) if line > 0 else not _reading.problems.is_empty()
		if not is_told:
			_reading.problems.append(_locate(path, _reading.screenplay.problems[index].trim_prefix("Dòng %d: " % line)))
	return _reading


# On unless the film says false.
func _read_switch(film: Dictionary, key: String, command: String) -> void:
	var is_on: Variant = film.get(key, true)
	if not is_on is bool:
		_problem(key, "phải là true hoặc false.")
	elif not is_on:
		_add(key, command + ": tắt")


# Its name; true for the first there is, false for none.
func _read_clip(film: Dictionary, key: String, command: String, table: Dictionary) -> void:
	var clip: Variant = film.get(key, false)
	if clip is bool:
		if clip:
			_add(key, "%s: %s" % [command, table.keys()[0]])
	elif clip is String:
		_add(key, "%s: %s" % [command, _say(table, _get_text(film, key, ""))])
	else:
		_problem(key, "phải là tên một đoạn phim có sẵn, hoặc true, false.")


# --- Parts ---

func _read_actor(actor: Dictionary, path: String) -> void:
	_check_keys(actor, ACTOR_KEYS, path)
	var actor_name := ScreenplayWriter.clean_name(_get_text(actor, "name", path))
	_names[actor_name.to_lower()] = true
	var traits: PackedStringArray = []
	var listed: Variant = actor.get("traits", [])
	for part: Variant in listed if listed is Array else [listed]:
		if part is String:
			traits.append(_say_trait(ScreenplayWriter.clean_text(part)))
		else:
			_problem(path + ".traits", "phải là các chữ, ví dụ [\"nữ\", \"kiếm\"].")
	if actor.has("voice"):
		traits.append(_get_voice(actor, path))
	_add(path, "Nhân vật %s: %s" % [actor_name, ", ".join(traits)])


func _read_scene(scene: Dictionary, path: String) -> void:
	_check_keys(scene, SCENE_KEYS, path)
	_lines.append("")
	_paths.append(path)
	_add_note(scene, path)
	# What comes before the first place needs no heading.
	if scene.has("place") or path != "scenes[0]":
		var parts: PackedStringArray = []
		for table: Array in [["place", _words.places], ["time", _words.times], ["weather", _words.weathers], ["transition", _words.transitions]]:
			if scene.has(table[0]):
				parts.append(_say(table[1], _get_text(scene, table[0], path)))
		var title := ScreenplayWriter.clean_name(_get_text(scene, "name", path))
		_add(path, "Cảnh%s: %s" % [" (%s)" % title if title != "" else "", ", ".join(parts)])
	_each(scene, "steps", path, _read_step)


func _read_step(step: Dictionary, path: String) -> void:
	var kinds := STEP_KEYS.keys().filter(func(key: String) -> bool: return step.has(key))
	if kinds.has("camera") or kinds.has("act"):
		# There it says what the camera looks at, or what is climbed.
		kinds.erase("prop")
	if kinds.size() != 1:
		_problem(path, "một bước cần đúng một trong các mục: %s." % ", ".join(STEP_KEYS.keys()))
		return
	var kind: String = kinds[0]
	_check_keys(step, [kind] + STEP_KEYS[kind], path)
	if kind == "note":
		_add_note(step, path)
		return
	var line := _write_step(kind, step, path)
	if line == "":
		_problem(path, "mục \"%s\" đang trống." % kind)
		return
	var together: Variant = step.get("together", false)
	if not together is bool:
		_problem(path, "\"together\" phải là true hoặc false.")
		together = false
	if step.has("delay") and not together:
		_problem(path, "\"delay\" chỉ dùng cùng \"together\": true.")
	var delay := _get_number(step, "delay", path).to_float() if step.has("delay") else 0.0
	_add(path, (ScreenplayParser.make_mark(delay) if together else "") + line)


func _write_step(kind: String, step: Dictionary, path: String) -> String:
	if kind == "wait":
		return "Chờ: " + _get_number(step, kind, path)
	var text := _get_text(step, kind, path)
	if text == "":
		return ""
	match kind:
		"say":
			return "%s%s: %s" % [_get_actor(step, "who", path), _get_manner(step, path), text]
		"narrate":
			return "Lời dẫn%s: %s" % [_get_manner(step, path), text]
		"act":
			return _write_action(step, text, path)
		"music":
			return "Nhạc: %s%s" % [_say(_words.musics, text), _get_level(step, path)]
		"ambience":
			return "Âm thanh nền: %s%s" % [_say(_words.ambiences, text), _get_level(step, path)]
		"sound":
			return "Âm thanh: %s%s" % [_say(_words.sounds, text), _get_level(step, path)]
		"camera":
			return "Máy quay: " + _say(_words.shots, text) + (" " + _say(_words.props, _get_text(step, "prop", path)) if step.has("prop") else "") + _get_aim(step, " ", path) + _get_filming(step, path)
		"effect":
			return "Hiệu ứng: " + _say(_words.get_effects(), text) + _get_color(step, path) + _get_aim(step, " ở ", path)
		"crowd":
			return "Đám đông: " + _get_crowd(step, path) + _say(_words.crowd_moves, text)
		"prop":
			return "Đạo cụ: " + _get_prop(step, text, path)
		"card":
			return "Chữ: " + text
	return text


func _write_action(step: Dictionary, text: String, path: String) -> String:
	var parts: Array[String] = [_get_actor(step, "who", path), _say(_words.actions, text)]
	if step.has("skill"):
		parts.append(_say(_words.skills, _get_text(step, "skill", path)))
	if step.has("element"):
		parts.append(_say(_words.elements, _get_text(step, "element", path)))
	if step.has("prop"):
		parts.append(_say(_words.props, _get_text(step, "prop", path)))
	var action: Variant = _words.find(_words.actions, parts[1])
	var face := ""
	if step.has("mood"):
		var mood := _say(_words.moods, _get_text(step, "mood", path).replace("(", " ").replace(")", " "))
		if action == &"act.face":
			parts.append(mood)
		else:
			face = " (%s)" % mood
	var is_entrance := action != null and ScreenplayWriter.ENTRANCES.has(action)
	var place := ""
	if step.has("x"):
		place = (" tới" if is_entrance and step.has("spot") else "") + " chỗ " + _get_x(step, path)
	return " ".join(parts) + _get_aim(step, " ", path, " từ " if is_entrance else " ", place) + face


# --- Details ---

# " Hùng bên trái trong 2 giây"; `spot_lead` where it differs from `lead`,
# `place` the words for an exact place.
func _get_aim(step: Dictionary, lead: String, path: String, spot_lead: String = "", place: String = "") -> String:
	var aim := ""
	if step.has("target"):
		aim += lead + _get_actor(step, "target", path)
	if step.has("spot"):
		aim += (spot_lead if spot_lead != "" else lead) + _say(_words.spots, _get_text(step, "spot", path))
	aim += place
	if step.has("seconds"):
		aim += " trong %s giây" % _get_number(step, "seconds", path)
	return aim


# ", từ trước mặt, đẩy vào, cắt thẳng, phóng 1.3, lệch 10 -5"
func _get_filming(step: Dictionary, path: String) -> String:
	var parts: PackedStringArray = [""]
	if step.has("angle"):
		parts.append("từ " + _say(_words.angles, _get_text(step, "angle", path)))
	if step.has("move"):
		parts.append(_say(_words.camera_moves, _get_text(step, "move", path)))
	var is_cut: Variant = step.get("cut", false)
	if not is_cut is bool:
		_problem(path, "\"cut\" phải là true hoặc false.")
	elif is_cut:
		parts.append(ScreenplayCameraWords.CUT)
	if step.has("zoom"):
		if _is_number(step["zoom"]) and step["zoom"] > 0:
			parts.append(ScreenplayCameraWords.write_zoom(step["zoom"]))
		else:
			_problem(path, "\"zoom\" phải là số lần gần hơn, ví dụ 1.3.")
	if step.has("shift"):
		var shift: Variant = step["shift"]
		if shift is Array and shift.size() == 2 and shift.all(_is_number):
			parts.append(ScreenplayCameraWords.write_shift(Vector2(shift[0], shift[1])))
		else:
			_problem(path, "\"shift\" phải là [phải, xuống] tính bằng phần trăm khung hình, ví dụ [10, -5].")
	return ", ".join(parts)


func _get_manner(step: Dictionary, path: String) -> String:
	var parts: PackedStringArray = []
	if step.has("mood"):
		parts.append(_say(_words.moods, _get_text(step, "mood", path).replace("(", " ").replace(")", " ")))
	if step.has("voice"):
		parts.append(_get_voice(step, path))
	return " (%s)" % ", ".join(parts) if not parts.is_empty() else ""


func _get_voice(part: Dictionary, path: String) -> String:
	return "giọng " + ScreenplayWriter.clean_name(_get_text(part, "voice", path)).trim_prefix("giọng ")


func _get_color(step: Dictionary, path: String) -> String:
	return " màu " + _get_text(step, "color", path).trim_prefix("màu ") if step.has("color") else ""


func _get_crowd(step: Dictionary, path: String) -> String:
	var who := ""
	if step.has("count"):
		if _is_number(step["count"]) and float(step["count"]) >= 1.0:
			who += "%d " % int(step["count"])
		else:
			_problem(path, "\"count\" phải là số người, từ 1 đến %d." % ScreenplayParser.MAX_CROWD)
	return who + (_say(_words.get_crowds(), _get_text(step, "people", path)) + " " if step.has("people") else "")


# "thêm bình lưu ly màu lục trên ban thờ ở Lan chỗ 12"
func _get_prop(step: Dictionary, text: String, path: String) -> String:
	var parts: PackedStringArray = [_say(_words.props, text)]
	if step.has("way"):
		parts.insert(0, _say(_words.prop_ways, _get_text(step, "way", path)))
	if step.has("on"):
		parts.append("trên " + _say(_words.props, _get_text(step, "on", path)))
	if step.has("hold"):
		parts.append(_say(_words.prop_holds, _get_text(step, "hold", path)))
	var place := " chỗ " + _get_x(step, path) if step.has("x") else ""
	return " ".join(parts) + _get_color(step, path) + _get_aim(step, " ", path, " ", place)


func _get_level(step: Dictionary, path: String) -> String:
	return ", " + _say(_words.levels, _get_text(step, "level", path)) if step.has("level") else ""


func _get_actor(step: Dictionary, key: String, path: String) -> String:
	var actor_name := ScreenplayWriter.clean_name(_get_text(step, key, path))
	if not _names.has(actor_name.to_lower()):
		_problem(path, "\"%s\" phải là tên một nhân vật trong \"cast\"%s." % [key, ", không có \"%s\"" % actor_name if actor_name != "" else ""])
	return actor_name


func _get_text(part: Dictionary, key: String, path: String) -> String:
	var value: Variant = part.get(key, "")
	if value is String:
		return ScreenplayWriter.clean_text(value)
	_problem(path, "\"%s\" phải là chữ." % key)
	return ""


func _get_number(part: Dictionary, key: String, path: String) -> String:
	var value: Variant = part.get(key)
	if not _is_number(value):
		_problem(path, "\"%s\" phải là số giây, ví dụ 1.5." % key)
		return "0"
	# Never "1e-05", which the grammar does not read.
	return String.num(maxf(float(value), 0.0), 2)


func _get_x(step: Dictionary, path: String) -> String:
	if not _is_number(step["x"]):
		_problem(path, "\"x\" phải là số từ %d đến %d, 0 là giữa." % [-ScreenplayParser.MAX_PLACE_X, ScreenplayParser.MAX_PLACE_X])
		return "0"
	return String.num(clampf(float(step["x"]), -ScreenplayParser.MAX_PLACE_X, ScreenplayParser.MAX_PLACE_X), 2)


# The word for a value that is an id; any other is kept as written.
func _say(table: Dictionary[String, StringName], value: String) -> String:
	if _words.find(table, value) != null:
		return value
	var phrase: Variant = table.find_key(StringName(value))
	return phrase if phrase != null and value != "" else value


func _say_trait(value: String) -> String:
	for table: String in TRAIT_TABLES:
		var phrase: Variant = (_words.get(table) as Dictionary).find_key(StringName(value))
		if phrase != null:
			return TRAIT_TABLES[table] + phrase
	return value


func _add_note(part: Dictionary, path: String) -> void:
	if not part.has("note"):
		return
	if not part["note"] is String:
		_problem(path, "\"note\" phải là chữ.")
		return
	for line: String in (part["note"] as String).split("\n"):
		_add(path, "%s %s" % [ScreenplayParser.COMMENT_MARK, ScreenplayWriter.clean_text(line)])


func _add(path: String, line: String) -> void:
	_lines.append(line)
	_paths.append(path)


# Hands every object of the list `key` to `read_one` with its path.
func _each(part: Dictionary, key: String, path: String, read_one: Callable) -> void:
	var list_path := key if path == "" else "%s.%s" % [path, key]
	var list: Variant = part.get(key, [])
	if not list is Array:
		_problem(list_path, "phải là một danh sách [ ... ].")
		return
	for index: int in (list as Array).size():
		var item_path := "%s[%d]" % [list_path, index]
		if list[index] is Dictionary:
			read_one.call(list[index], item_path)
		else:
			_problem(item_path, "phải là một đối tượng { ... }.")


func _check_keys(part: Dictionary, known: Array, path: String) -> void:
	for key: Variant in part:
		if not known.has(key):
			_reading.problems.append(_locate(path, "không có mục \"%s\" ở đây. Có: %s." % [key, ", ".join(known)]))


func _problem(path: String, message: String) -> void:
	_told[path] = true
	_reading.problems.append(_locate(path, message))


static func _locate(path: String, message: String) -> String:
	return "%s: %s" % [path, message] if path != "" else message.left(1).to_upper() + message.substr(1)


static func _is_number(value: Variant) -> bool:
	return value is float or value is int
