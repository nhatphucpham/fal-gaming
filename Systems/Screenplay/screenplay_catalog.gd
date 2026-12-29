class_name ScreenplayCatalog
extends RefCounted
## Everything a screenplay can ask for, as data for programs and AI agents:
## the words of every table of the vocabulary with their ids, and a JSON
## Schema of the JSON form. Both are made from the vocabulary each time, so
## a word added there is offered here without further work.
## [codeblock]
## var catalog := ScreenplayCatalog.describe()          # everything
## var some := ScreenplayCatalog.describe(["actions"])  # one table
## [/codeblock]

## Tables that are about writing the text form, not about what is in a film.
const HIDDEN_TABLES: Array[String] = ["commands"]
## What each table is for, in the words of the JSON form.
const USES: Dictionary[String, String] = {
	"actions": "steps[].act", "moods": "steps[].mood", "weapons": "cast[].traits", "races": "cast[].traits", "genders": "cast[].traits",
	"hairs": "cast[].traits; a word follows \"tóc\": \"tóc dài đen\"", "hats": "cast[].traits; a word follows \"mũ\": \"mũ nón lá\"", "builds": "cast[].traits",
	"accessories": "cast[].traits, a colour may follow: \"khăn quàng cổ xanh\"; one for each of face, hair (pin), ears, neck and back",
	"visages": "cast[].traits; a face of its own for a leading part",
	"marks": "steps[].effect with a target: a blow left it on the face, it stays for the rest of the film until \"mark.none\"; cast[].traits: there from the start",
	"voice_tones": "after a voice's name: \"Mai Anh trầm\"", "colors": "cast[].traits, after what has the colour: \"áo đỏ\" (clothes), \"da ngăm\" (skin), \"mắt xanh\" (eyes), \"tóc đen\" (hair); steps[].color of an effect", "spots": "steps[].spot",
	"places": "scenes[].place", "times": "scenes[].time", "weathers": "scenes[].weather", "shots": "steps[].camera", "angles": "steps[].angle of a camera step", "camera_moves": "steps[].move of a camera step", "effects": "steps[].effect",
	"crowds": "steps[].people, with a crowd; any word of beasts too", "crowd_moves": "steps[].crowd",
	"props": "steps[].prop, a thing put on the stage or carried; steps[].on, what it is put on; steps[].prop of a camera step with \"shot.prop\"",
	"prop_ways": "steps[].way of a prop step; none: the prop is put there, or moves there if it is on the stage; way.use and way.rest need a target", "prop_holds": "steps[].hold of a prop step with a target",
	"skills": "steps[].skill, with act \"act.skill\" or \"act.chant\"", "elements": "steps[].element, what the force of act \"act.palm\" or \"act.chant\" is made of; not together with a skill", "sounds": "steps[].sound", "musics": "steps[].music, plays until the next one", "ambiences": "steps[].ambience, the sound of a place, plays beside the music until the next one", "ratios": "frame", "paces": "pace", "intros": "intro", "outros": "outro", "levels": "steps[].level",
	"transitions": "scenes[].transition", "beasts": "cast[].traits, alone: the character is an animal", "mounts": "cast[].traits of a rider, by the Vietnamese word only", "voices": "cast[].voice, steps[].voice",
}


## The names of the tables, in the vocabulary's order.
static func list_tables() -> Array[String]:
	var names: Array[String] = []
	for property: Dictionary in ScreenplayVocabulary.load_default().get_property_list():
		var is_table: bool = property["type"] == TYPE_DICTIONARY and property["usage"] & PROPERTY_USAGE_EDITOR
		if is_table and not HIDDEN_TABLES.has(property["name"]):
			names.append(property["name"])
	return names


## {table: {"use", "words": [{"word", "also", "id"}]}} for `tables`, or all.
static func describe(tables: Array[String] = []) -> Dictionary:
	var catalog := {}
	for table: String in list_tables():
		if tables.is_empty() or tables.has(table):
			catalog[table] = {"use": USES.get(table, ""), "words": _describe_words(table)}
	return catalog


## The JSON Schema of the JSON form, with every word in its place.
static func make_schema() -> Dictionary:
	var words := ScreenplayVocabulary.load_default()
	var who := {"type": "string", "description": "The name of a character in cast"}
	var seconds := {"type": "number", "exclusiveMinimum": 0, "maximum": ScreenplayParser.MAX_WAIT_SEC}
	var values := {
		"who": who, "target": who, "act": _one_of(words.actions), "skill": _one_of(words.skills), "element": _one_of(words.elements), "spot": _one_of(words.spots), "mood": _one_of(words.moods),
		"music": _one_of(words.musics), "ambience": _one_of(words.ambiences), "sound": _one_of(words.sounds), "camera": _one_of(words.shots), "effect": _one_of(words.get_effects()), "level": _one_of(words.levels),
		"crowd": _one_of(words.crowd_moves), "people": _one_of(words.get_crowds()), "count": {"type": "integer", "minimum": 1, "maximum": ScreenplayParser.MAX_CROWD},
		"prop": _one_of(words.props), "on": _one_of(words.props), "way": _one_of(words.prop_ways), "hold": _one_of(words.prop_holds),
		"x": {"type": "number", "minimum": -ScreenplayParser.MAX_PLACE_X, "maximum": ScreenplayParser.MAX_PLACE_X, "description": "Where to stand, 0 is the middle"},
		"angle": _one_of(words.angles), "move": _one_of(words.camera_moves), "cut": {"type": "boolean", "description": "Jumps to the shot instead of gliding there"},
		"zoom": {"type": "number", "minimum": ScreenplayCameraWords.LEAST_ZOOM, "maximum": ScreenplayCameraWords.MOST_ZOOM, "description": "Times as close as the shot usually is, 1 by default"},
		"shift": {"type": "array", "items": {"type": "number", "minimum": -ScreenplayCameraWords.MOST_SHIFT, "maximum": ScreenplayCameraWords.MOST_SHIFT}, "minItems": 2, "maxItems": 2, "description": "How far beside the camera looks, in hundredths of the frame: [right, down]"},
		"seconds": seconds, "wait": seconds, "voice": _make_voice(), "color": {"type": "string", "description": "A word of colors, or #rrggbb"}, "together": {"type": "boolean", "description": "Happens at the same time as the step before"},
		"delay": {"type": "number", "minimum": 0, "maximum": ScreenplayParser.MAX_DELAY_SEC, "description": "With together: starts this many seconds after the step before does"},
	}
	var steps: Array[Dictionary] = []
	for kind: String in ScreenplayJsonReader.STEP_KEYS:
		var properties := {}
		for key: String in [kind] + ScreenplayJsonReader.STEP_KEYS[kind]:
			properties[key] = values.get(key, {"type": "string"})
		steps.append(_make_object(properties, [kind, "who"] if properties.has("who") else [kind]))
	var scene := {
		"name": {"type": "string"}, "place": _one_of(words.places), "time": _one_of(words.times), "weather": _one_of(words.weathers), "transition": _one_of(words.transitions),
		"note": {"type": "string"}, "steps": {"type": "array", "items": {"oneOf": steps}},
	}
	var actor := {"name": {"type": "string", "minLength": 1}, "traits": {"type": "array", "items": {"type": "string"}}, "voice": _make_voice()}
	var film := {
		"$schema": {"type": "string"}, "format": {"const": ScreenplayJsonReader.FORMAT}, "version": {"const": ScreenplayJsonReader.VERSION}, "title": {"type": "string"}, "frame": _one_of(words.ratios), "pace": _one_of(words.paces),
		"subtitles": {"type": "boolean"}, "mood_effects": {"type": "boolean"}, "intro": _make_clip(words.intros), "outro": _make_clip(words.outros), "note": {"type": "string"}, "cast": {"type": "array", "items": _make_object(actor, ["name", "traits"])},
		"scenes": {"type": "array", "minItems": 1, "items": _make_object(scene, ["steps"])},
	}
	var schema := _make_object(film, ["format", "version", "title", "cast", "scenes"])
	schema.merge({"$schema": "https://json-schema.org/draft/2020-12/schema", "title": "Falemag screenplay"})
	return schema


static func _describe_words(table: String) -> Array[Dictionary]:
	var phrases: Dictionary = ScreenplayVocabulary.load_default().get(table)
	var by_id: Dictionary[Variant, Dictionary] = {}
	for phrase: String in phrases:
		var id: Variant = phrases[phrase]
		if by_id.has(id):
			by_id[id]["also"].append(phrase)
			continue
		by_id[id] = {"word": phrase, "also": [], "id": "#" + (id as Color).to_html(false) if id is Color else String(id)}
		if table == "actions" and ScreenplayParser.VIOLENT_ACTIONS.has(id):
			by_id[id]["not_for_children"] = true
		if table in ["effects", "marks"] and ScreenplayParser.needs_actor(id):
			by_id[id]["needs_target"] = true
		if table == "actions" and ScreenplayBeasts.ANIMAL_ONLY.has(id):
			by_id[id]["animals_only"] = true
		if table == "beasts":
			by_id[id]["can_do"] = ScreenplayBeasts.COMMON + ScreenplayBeasts.OWN[id]
	# A voice is one of many with the same gender, not another word for it.
	if table == "voices":
		return _list_voices(phrases)
	var words: Array[Dictionary] = []
	words.assign(by_id.values())
	return words


static func _list_voices(voices: Dictionary) -> Array[Dictionary]:
	var words: Array[Dictionary] = []
	for voice: String in voices:
		words.append({"word": voice, "also": [], "id": voice, "gender": String(voices[voice])})
	return words


# Every phrase of a table, and its ids.
static func _one_of(table: Dictionary) -> Dictionary:
	var allowed: Array[String] = []
	allowed.assign(table.keys())
	for id: StringName in table.values():
		if id != &"" and not allowed.has(String(id)):
			allowed.append(String(id))
	return {"enum": allowed}


static func _make_clip(table: Dictionary) -> Dictionary:
	return {"anyOf": [_one_of(table), {"type": "boolean"}], "description": "A finished video that comes with the engine; true for the first of them, false for none"}


static func _make_voice() -> Dictionary:
	return {"type": "string", "description": "A voice's name; trầm (low), cao (high), chậm (slow), nhanh (fast) or già (old) may follow: \"Mai Anh trầm\"", "examples": ScreenplayVocabulary.load_default().voices.keys()}


static func _make_object(properties: Dictionary, required: Array) -> Dictionary:
	return {"type": "object", "properties": properties, "required": required, "additionalProperties": false}
