class_name ScreenplayJsonWriter
extends RefCounted
## Writes a script as the JSON that ScreenplayJsonReader reads. Nothing of
## the text is lost: remarks become notes and a line the parser does not
## understand is kept as it is, under "line". The words are the writer's own,
## or with `uses_ids` the ids of the vocabulary, which are in English.
## [codeblock]
## var json_text := ScreenplayJsonWriter.write(source)
## [/codeblock]

const WORDS_BY_KIND: Dictionary[StringName, String] = {
	ScreenplayCue.SAY: "say", ScreenplayCue.NARRATE: "narrate", ScreenplayCue.ACT: "act", ScreenplayCue.MUSIC: "music", ScreenplayCue.AMBIENCE: "ambience", ScreenplayCue.SOUND: "sound",
	ScreenplayCue.CAMERA: "camera", ScreenplayCue.EFFECT: "effect", ScreenplayCue.CROWD: "crowd", ScreenplayCue.PROP: "prop", ScreenplayCue.CARD: "card", ScreenplayCue.WAIT: "wait",
}

var _words := ScreenplayVocabulary.load_default()
var _uses_ids: bool = false
var _film: Dictionary = {}
var _scenes: Array[Dictionary] = []
## Every step or scene made from a cue, in order, with that cue and its line.
var _written: Array[Array] = []
## Remarks whose place is known once the next line is.
var _notes: PackedStringArray = []


static func write(source: String, uses_ids: bool = false) -> String:
	return format(write_data(source, uses_ids))


## JSON with a line for each character and step, short to read and to send.
static func format(film: Dictionary) -> String:
	return _format(film, "") + "\n"


static func write_data(source: String, uses_ids: bool = false) -> Dictionary:
	var writer := ScreenplayJsonWriter.new()
	writer._uses_ids = uses_ids
	return writer._write(source)


# Whatever holds objects is spread over lines, the rest stays on one.
static func _format(value: Variant, indent: String) -> String:
	if not value is Array and not value is Dictionary:
		return JSON.stringify(value, "", false)
	var is_list := value is Array
	var is_spread := _holds_objects(value)
	var inner := indent + "\t" if is_spread else ""
	var parts: PackedStringArray = []
	for key: Variant in value:
		var item: Variant = key if is_list else value[key]
		parts.append(inner + ("" if is_list else JSON.stringify(key) + ": ") + _format(item, inner))
	var brackets := "[]" if is_list else "{}"
	if is_spread:
		return "%s\n%s\n%s%s" % [brackets[0], ",\n".join(parts), indent, brackets[1]]
	return brackets[0] + ", ".join(parts) + brackets[1]


static func _holds_objects(value: Variant) -> bool:
	var items: Array = value if value is Array else (value as Dictionary).values()
	return items.any(func(item: Variant) -> bool: return item is Dictionary and value is Array or (item is Array or item is Dictionary) and _holds_objects(item))


func _write(source: String) -> Dictionary:
	var play := ScreenplayParser.parse(source)
	_film = {
		"format": ScreenplayJsonReader.FORMAT, "version": ScreenplayJsonReader.VERSION, "title": play.title,
		"frame": String(play.ratio_id) if _uses_ids else _words.ratios.find_key(play.ratio_id),
		"pace": String(play.pace_id) if _uses_ids else _words.paces.find_key(play.pace_id), "subtitles": play.has_subtitles, "mood_effects": play.has_mood_effects, "cast": [], "scenes": _scenes,
	}
	for clip: Array in [["intro", play.intro_id, _words.intros], ["outro", play.outro_id, _words.outros]]:
		if clip[1] != &"":
			_film[clip[0]] = String(clip[1]) if _uses_ids else clip[2].find_key(clip[1])
	var cues: Dictionary[int, ScreenplayCue] = {}
	for cue: ScreenplayCue in play.cues:
		cues[cue.line_number] = cue
	var lines := source.replace("\r", "").replace("：", ":").split("\n")
	for index: int in lines.size():
		var line := lines[index].replace("\u00a0", " ").strip_edges()
		if line.begins_with(ScreenplayParser.COMMENT_MARK):
			_notes.append(line.trim_prefix(ScreenplayParser.COMMENT_MARK).strip_edges())
		elif line != "":
			_write_line(line, cues.get(index + 1), play.problem_lines.has(index + 1))
	if not _notes.is_empty():
		_flush_notes()
	_keep_what_is_lost()
	return _film


# A cue may hold more than JSON has a part for, such as something new to the
# engine. Then its line is kept instead, so that nothing is lost unseen.
func _keep_what_is_lost() -> void:
	var again := ScreenplayJsonReader.read_data(_film).screenplay
	if again == null or again.cues.size() != _written.size():
		return
	for index: int in _written.size():
		var cue: ScreenplayCue = _written[index][1]
		if cue.kind != ScreenplayCue.SCENE and not _is_same(cue, again.cues[index]):
			var step: Dictionary = _written[index][0]
			step.clear()
			step["line"] = _written[index][2]


static func _is_same(one: ScreenplayCue, other: ScreenplayCue) -> bool:
	return one.get_property_list().all(func(property: Dictionary) -> bool:
		var is_told: bool = property["usage"] & PROPERTY_USAGE_SCRIPT_VARIABLE and property["type"] != TYPE_OBJECT and property["name"] != "line_number"
		if not is_told:
			return true
		var value: Variant = one.get(property["name"])
		var other_value: Variant = other.get(property["name"])
		# NAN, which stands for "not said", is not equal to itself.
		return value == other_value or value is float and is_nan(value) and is_nan(other_value))


func _write_line(line: String, cue: ScreenplayCue, has_problem: bool) -> void:
	if cue != null and cue.kind == ScreenplayCue.SCENE and not has_problem:
		_scenes.append(_write_scene(cue, line))
		_written.append([_scenes[-1], cue, line])
		return
	var command: StringName = _words.match_start(_words.commands, line).get("id", &"") if cue == null and line.contains(":") else &""
	if command == &"command.actor":
		_flush_notes()
		_film["cast"].append(_write_actor(line))
	elif command in ScreenplayDraft.SETTINGS and not has_problem:
		_flush_notes()
	else:
		_flush_notes()
		var step := _write_step(cue, line) if cue != null else {"line": line}
		_add_step(step)
		if cue != null:
			_written.append([step, cue, line])


func _write_actor(line: String) -> Dictionary:
	var parts := (_words.match_start(_words.commands, line)["rest"] as String).split(":", true, 1)
	var actor := {"name": parts[0].strip_edges(), "traits": []}
	for part: String in parts[1].split(",", false):
		var text := part.strip_edges()
		if text.to_lower().begins_with("giọng ") and not actor.has("voice"):
			actor["voice"] = text.substr(6).strip_edges()
		elif text != "":
			actor["traits"].append(_say_trait(text) if _uses_ids else text)
	return actor


func _write_scene(cue: ScreenplayCue, line: String) -> Dictionary:
	var scene := {}
	if cue.text != "":
		scene["name"] = cue.text
	scene["place"] = _say(_words.places, cue.id, line)
	scene["time"] = _say(_words.times, cue.time_id, line)
	if cue.weather_id != &"weather.clear":
		scene["weather"] = _say(_words.weathers, cue.weather_id, line)
	if cue.transition_id != &"transition.fade":
		scene["transition"] = _say(_words.transitions, cue.transition_id, line)
	if not _notes.is_empty():
		scene["note"] = "\n".join(_notes)
		_notes.clear()
	scene["steps"] = []
	return scene


func _write_step(cue: ScreenplayCue, line: String) -> Dictionary:
	var step := {}
	if cue.actor != "":
		step["who"] = cue.actor
	var tables: Dictionary[StringName, Dictionary] = {
		ScreenplayCue.ACT: _words.actions, ScreenplayCue.MUSIC: _words.musics, ScreenplayCue.AMBIENCE: _words.ambiences, ScreenplayCue.SOUND: _words.sounds, ScreenplayCue.CAMERA: _words.shots,
		ScreenplayCue.EFFECT: _words.get_effects(), ScreenplayCue.CROWD: _words.crowd_moves, ScreenplayCue.PROP: _words.props,
	}
	if cue.kind == ScreenplayCue.WAIT:
		step["wait"] = cue.asked_seconds
	elif tables.has(cue.kind):
		step[WORDS_BY_KIND[cue.kind]] = _say(tables[cue.kind], cue.id, line)
	else:
		step[WORDS_BY_KIND[cue.kind]] = cue.text
	if cue.kind in [ScreenplayCue.SAY, ScreenplayCue.NARRATE]:
		_add_manner(step, cue, line)
	elif cue.id == &"act.face" or (cue.kind == ScreenplayCue.ACT and cue.mood_id != &"mood.neutral"):
		step["mood"] = _say(_words.moods, cue.mood_id, line)
	if cue.way_id != &"":
		step["way"] = _say(_words.prop_ways, cue.way_id, line)
	if cue.hold_id != &"":
		step["hold"] = _say(_words.prop_holds, cue.hold_id, line)
	if cue.prop_id != &"":
		step["on" if cue.kind == ScreenplayCue.PROP else "prop"] = _say(_words.props, cue.prop_id, line)
	if cue.crowd_id != &"":
		step["people"] = _say(_words.get_crowds(), cue.crowd_id, line)
	if cue.count > 0:
		step["count"] = cue.count
	if cue.skill_id != &"":
		step["skill"] = _say(_words.skills, cue.skill_id, line)
	if cue.element_id != &"":
		step["element"] = _say(_words.elements, cue.element_id, line)
	if cue.target != "":
		step["target"] = cue.target
	if cue.color.a > 0.0:
		var word: Variant = _words.colors.find_key(cue.color)
		step["color"] = word if word != null else "#" + cue.color.to_html(false)
	if cue.spot_id != &"":
		step["spot"] = _say(_words.spots, cue.spot_id, line)
	if not is_nan(cue.asked_x):
		step["x"] = cue.asked_x
	if cue.angle_id != &"":
		step["angle"] = _say(_words.angles, cue.angle_id, line)
	if cue.move_id != &"":
		step["move"] = _say(_words.camera_moves, cue.move_id, line)
	if cue.asked_seconds > 0.0 and cue.kind != ScreenplayCue.WAIT:
		step["seconds"] = cue.asked_seconds
	if cue.is_cut:
		step["cut"] = true
	if cue.zoom != 1.0:
		step["zoom"] = cue.zoom
	if cue.shift != Vector2.ZERO:
		step["shift"] = [cue.shift.x, cue.shift.y]
	if cue.level_id != &"level.normal":
		step["level"] = _say(_words.levels, cue.level_id, line)
	if cue.is_with_previous:
		step["together"] = true
		if cue.delay > 0.0:
			step["delay"] = cue.delay
	return step


func _add_manner(step: Dictionary, cue: ScreenplayCue, line: String) -> void:
	if cue.mood_id != &"mood.neutral":
		step["mood"] = _say(_words.moods, cue.mood_id, line)
	var voice := ScreenplayWriter.get_voice_words(line)
	if voice != "":
		step["voice"] = voice


func _flush_notes() -> void:
	if _notes.is_empty():
		return
	if _scenes.is_empty():
		_film["note"] = (_film["note"] + "\n" if _film.has("note") else "") + "\n".join(_notes)
	else:
		_scenes[-1]["steps"].append({"note": "\n".join(_notes)})
	_notes.clear()


func _add_step(step: Dictionary) -> void:
	if _scenes.is_empty():
		_scenes.append({"steps": []})
	_scenes[-1]["steps"].append(step)


# The id of a trait when it stands for that very word and no other.
func _say_trait(trait_text: String) -> String:
	for table_name: String in ScreenplayJsonReader.TRAIT_TABLES:
		var table: Dictionary = _words.get(table_name)
		var lead := ScreenplayJsonReader.TRAIT_TABLES[table_name]
		var word := trait_text.to_lower().trim_prefix(lead)
		if trait_text.to_lower().begins_with(lead) and table.has(word) and table.find_key(table[word]) == word:
			return table[word]
	return trait_text


func _say(table: Dictionary, id: StringName, line: String) -> String:
	if _uses_ids and id != &"":
		return id
	return ScreenplayWriter.find_word(table, id, line)
