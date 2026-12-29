class_name ScreenplayWriter
extends RefCounted
## Writes a cue or a character back as a line ScreenplayParser reads the
## same way: the other half of the parser, for forms that change one thing
## of a line. `original` is the line as it was; its own words are kept
## where they still mean the same ("kiên định" stays "kiên định").
## [codeblock]
## cue.target = "Hùng"
## lines[index] = ScreenplayWriter.write_cue(cue, lines[index])
## [/codeblock]

const LEADS: Dictionary[StringName, String] = {
	ScreenplayCue.SCENE: "Cảnh", ScreenplayCue.MUSIC: "Nhạc", ScreenplayCue.AMBIENCE: "Âm thanh nền", ScreenplayCue.SOUND: "Âm thanh", ScreenplayCue.CAMERA: "Máy quay",
	ScreenplayCue.EFFECT: "Hiệu ứng", ScreenplayCue.CROWD: "Đám đông", ScreenplayCue.PROP: "Đạo cụ", ScreenplayCue.WAIT: "Chờ", ScreenplayCue.CARD: "Chữ", ScreenplayCue.NARRATE: "Lời dẫn",
}
## Moves that come from a place rather than go to one.
const ENTRANCES: Array[StringName] = [&"act.enter", &"act.run_in"]
const EXITS: Array[StringName] = [&"act.exit", &"act.run_out"]

var _words := ScreenplayVocabulary.load_default()
var _original: String = ""


static func write_cue(cue: ScreenplayCue, original: String = "") -> String:
	var writer := ScreenplayWriter.new()
	writer._original = original
	return (ScreenplayParser.make_mark(cue.delay) if cue.is_with_previous else "") + writer._write_cue(cue)


static func write_actor(actor: ScreenplayActor, original: String = "") -> String:
	var writer := ScreenplayWriter.new()
	writer._original = original
	return "Nhân vật %s: %s" % [clean_name(actor.name), ", ".join(writer._list_traits(actor))]


## One line without line breaks: what a line of the script can hold.
static func clean_text(text: String) -> String:
	return " ".join(text.replace("\n", " ").split(" ", false))


## A name the grammar cannot take for something else.
static func clean_name(text: String) -> String:
	for mark: String in [":", "(", ")", ","]:
		text = text.replace(mark, " ")
	return clean_text(text)


## The word for `id`: the one `original` has, else the first of `table`.
static func find_word(table: Dictionary, id: Variant, original: String) -> String:
	var writer := ScreenplayWriter.new()
	writer._original = original
	return writer._say(table, id)


## What a line's brackets say of the voice, without "giọng": "(giận, giọng
## Mai Anh chậm)" gives "Mai Anh chậm".
static func get_voice_words(line: String) -> String:
	var writer := ScreenplayWriter.new()
	writer._original = line
	return " ".join(writer._list_voice_parts().map(func(part: String) -> String: return part.substr(6).strip_edges() if part.to_lower().begins_with("giọng ") else part))


func _write_cue(cue: ScreenplayCue) -> String:
	var lead: String = LEADS.get(cue.kind, "")
	match cue.kind:
		ScreenplayCue.SAY:
			return "%s%s: %s" % [cue.actor, _get_manner(cue), clean_text(cue.text)]
		ScreenplayCue.NARRATE:
			return "%s%s: %s" % [lead, _get_manner(cue), clean_text(cue.text)]
		ScreenplayCue.CARD:
			return "%s: %s" % [lead, clean_text(cue.text)]
		ScreenplayCue.WAIT:
			return "%s: %s" % [lead, String.num(cue.asked_seconds, 1)]
		ScreenplayCue.ACT:
			return _write_action(cue)
		ScreenplayCue.CROWD:
			return "%s: %s" % [lead, _write_crowd(cue)]
		ScreenplayCue.PROP:
			return "%s: %s" % [lead, _write_prop(cue)]
		ScreenplayCue.SCENE:
			return _write_scene(cue)
	return "%s: %s" % [lead, _write_thing(cue)]


func _write_action(cue: ScreenplayCue) -> String:
	var parts: Array[String] = [cue.actor, _say(_words.actions, cue.id)]
	if cue.id == &"act.skill" or (cue.id == &"act.chant" and cue.skill_id != &""):
		parts.append(_say(_words.skills, cue.skill_id))
		if cue.target != "":
			parts.append("vào")
	elif cue.element_id != &"":
		parts.append(_say(_words.elements, cue.element_id))
		if cue.target != "":
			parts.append("vào")
	elif cue.id == &"act.face":
		parts.append(_say(_words.moods, cue.mood_id))
	elif cue.prop_id != &"":
		parts.append(_say(_words.props, cue.prop_id))
	if cue.target != "":
		parts.append(cue.target)
	if cue.spot_id != &"":
		if cue.id in ENTRANCES:
			parts.append("từ")
		elif cue.id in EXITS:
			parts.append("về")
		parts.append(_say(_words.spots, cue.spot_id))
	if not is_nan(cue.asked_x):
		if cue.id in ENTRANCES and cue.spot_id != &"":
			parts.append("tới")
		parts.append("chỗ %d" % roundi(cue.asked_x))
	var face := " (%s)" % _say(_words.moods, cue.mood_id) if cue.id != &"act.face" and cue.mood_id != &"mood.neutral" else ""
	return " ".join(parts) + _get_seconds(cue) + face


func _write_crowd(cue: ScreenplayCue) -> String:
	var parts: Array[String] = []
	if cue.count > 0:
		parts.append(str(cue.count))
	if cue.crowd_id != &"":
		parts.append(_say(_words.get_crowds(), cue.crowd_id))
	elif cue.count > 0:
		parts.append("người")
	parts.append(_say(_words.crowd_moves, cue.id))
	return " ".join(parts)


func _write_prop(cue: ScreenplayCue) -> String:
	var parts: Array[String] = [_say(_words.props, cue.id)]
	if cue.way_id != &"":
		parts.push_front(_say(_words.prop_ways, cue.way_id))
	if cue.color.a > 0.0:
		parts.append("màu" + _get_color(cue.color))
	if cue.prop_id != &"":
		parts.append("trên " + _say(_words.props, cue.prop_id))
	if cue.hold_id != &"":
		parts.append(_say(_words.prop_holds, cue.hold_id))
	elif cue.target != "" or cue.spot_id != &"":
		parts.append("ở")
	if cue.target != "":
		parts.append(cue.target)
	if cue.spot_id != &"":
		parts.append(_say(_words.spots, cue.spot_id))
	if not is_nan(cue.asked_x):
		parts.append("chỗ %d" % roundi(cue.asked_x))
	return " ".join(parts)


func _write_scene(cue: ScreenplayCue) -> String:
	var parts: Array[String] = [_say(_words.places, cue.id), _say(_words.times, cue.time_id)]
	if cue.weather_id != &"weather.clear":
		parts.append(_say(_words.weathers, cue.weather_id))
	if cue.transition_id != &"transition.fade":
		parts.append(_say(_words.transitions, cue.transition_id))
	var title := clean_name(cue.text)
	return "%s%s: %s" % [LEADS[cue.kind], " (%s)" % title if title != "" else "", ", ".join(parts)]


func _write_thing(cue: ScreenplayCue) -> String:
	var table: Dictionary[String, StringName] = {
		ScreenplayCue.MUSIC: _words.musics, ScreenplayCue.AMBIENCE: _words.ambiences, ScreenplayCue.SOUND: _words.sounds, ScreenplayCue.CAMERA: _words.shots, ScreenplayCue.EFFECT: _words.get_effects(),
	}[cue.kind]
	var text := _say(table, cue.id)
	if cue.kind == ScreenplayCue.CAMERA and cue.prop_id != &"":
		text += " " + _say(_words.props, cue.prop_id)
	if cue.color.a > 0.0:
		text += " màu" + _get_color(cue.color)
	if cue.target != "":
		text += (" ở " if cue.kind == ScreenplayCue.EFFECT else " ") + cue.target
	elif cue.spot_id != &"":
		text += " ở " + _say(_words.spots, cue.spot_id)
	if cue.kind == ScreenplayCue.CAMERA:
		text += ScreenplayCameraWords.write(cue, _words, _say)
	text += _get_seconds(cue)
	if cue.level_id != &"level.normal":
		text += ", " + _say(_words.levels, cue.level_id)
	return text


# "(giận)", with what the original brackets say of the voice.
func _get_manner(cue: ScreenplayCue) -> String:
	var parts: Array[String] = []
	if cue.mood_id != &"mood.neutral":
		parts.append(_say(_words.moods, cue.mood_id))
	parts.append_array(_list_voice_parts())
	return " (%s)" % ", ".join(parts) if not parts.is_empty() else ""


# The parts of the original brackets that are not a mood.
func _list_voice_parts() -> Array[String]:
	var parts: Array[String] = []
	var head := _original.left(_original.find(":", maxi(_original.find(")"), 0)))
	for part: String in ScreenplayParser.bracket_of(head).split(",", false):
		if _words.find(_words.moods, part) == null:
			parts.append(part.strip_edges())
	return parts


func _get_seconds(cue: ScreenplayCue) -> String:
	return " trong %s giây" % String.num(cue.asked_seconds, 1) if cue.asked_seconds > 0.0 else ""


func _list_traits(actor: ScreenplayActor) -> Array[String]:
	var traits: Array[String] = [_say(_words.genders, actor.gender)]
	if actor.is_beast():
		traits.append(_say(_words.beasts, actor.beast_id))
	if actor.is_mounted():
		traits.append(_say(_words.mounts, actor.mount_id))
	if actor.race_id != &"race.human":
		traits.append(_say(_words.races, actor.race_id))
	if actor.body_id != &"":
		traits.append(_say(_words.builds, actor.body_id))
	if actor.is_armed_by_script:
		traits.append(_say(_words.weapons, actor.class_id))
	if actor.is_big:
		traits.append(_say(_words.builds, &"build.big"))
	if actor.is_small and actor.body_id != &"body.child":
		traits.append(_say(_words.builds, &"build.small"))
	if actor.hair_id != &"" or actor.hair_color.a > 0.0:
		var hair := "tóc"
		if actor.hair_id != &"":
			hair += " " + _say(_words.hairs, actor.hair_id)
		traits.append(hair + _get_color(actor.hair_color))
	if actor.hat_id != &"":
		traits.append("mũ " + _say(_words.hats, actor.hat_id))
	if actor.visage_id != &"":
		traits.append(_say(_words.visages, actor.visage_id))
	for slot: StringName in actor.accessories:
		traits.append(_say(_words.accessories, actor.accessories[slot]) + _get_color(actor.accessory_colors.get(slot, ScreenplayActor.NO_COLOR)))
	for mark_id: StringName in actor.marks:
		traits.append(_say(_words.marks, mark_id))
	if actor.has_beard:
		traits.append(_say(_words.builds, &"build.long_beard" if actor.has_long_beard else &"build.beard"))
	if actor.has_beads:
		traits.append(_say(_words.builds, &"build.beads"))
	if actor.dress_id != &"":
		traits.append(_say(_words.builds, actor.dress_id))
	for worn: Array in [["áo", actor.coat_color], ["da", actor.skin_color], ["mắt", actor.eye_color]]:
		if (worn[1] as Color).a > 0.0:
			traits.append(worn[0] + _get_color(worn[1]))
	var voice: Array[String] = ["giọng"]
	if actor.voice != "":
		voice.append(actor.voice)
	for tone_id: StringName in actor.voice_tones:
		voice.append(_say(_words.voice_tones, tone_id))
	if voice.size() > 1:
		traits.append(" ".join(voice))
	return traits


func _get_color(color: Color) -> String:
	if color.a <= 0.0:
		return ""
	var phrase := _say(_words.colors, color)
	return " " + (phrase if phrase != "" else "#" + color.to_html(false))


# The word for `id`: the longest the original line has, else the first of
# the table.
func _say(table: Dictionary, id: Variant) -> String:
	var first := ""
	var kept := ""
	var line := " " + _original.to_lower().replace("(", " ")
	for phrase: String in table:
		if table[phrase] != id:
			continue
		if first == "":
			first = phrase
		var at := line.find(" " + phrase)
		if at >= 0 and phrase.length() > kept.length() and ScreenplayVocabulary.starts_with_words(line.substr(at + 1), phrase):
			kept = phrase
	return kept if kept != "" else first
