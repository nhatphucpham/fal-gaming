class_name ActorForm
extends StudioForm
## A character as fields: name, body, clothes, hair, weapon and voice, with
## the figure on the stage above.
## [codeblock]
## var form := ActorForm.new(actor, line, other_names)
## form.done.connect(func(_line: String) -> void: draft.set_actor(form.actor, old_name))
## [/codeblock]

const SIZES: Dictionary[String, StringName] = {"thường": &"", "to lớn": &"build.big", "nhỏ bé": &"build.small"}
const BEARDS: Dictionary[String, StringName] = {"không": &"", "râu": &"build.beard", "râu dài": &"build.long_beard"}
const NO_ID: StringName = &""

var actor: ScreenplayActor

var _original: String
var _taken: Array[String]


func _init(edited: ScreenplayActor, original: String, taken_names: Array[String]) -> void:
	actor = edited
	_original = original
	_taken = taken_names
	super("STUDIO_CHARACTER")


func _write() -> String:
	return ScreenplayWriter.write_actor(actor, _original)


func _get_preview(line: String) -> String:
	if _taken.has(actor.name) or ScreenplayWriter.clean_name(actor.name) == "":
		# The parser finds the same fault in the whole script; say it here.
		return "%s\n%s\nChờ: 1" % [line, line]
	return "%s\nCảnh: phông trắng\n%s đứng sẵn ở giữa\n%s nhìn\nChờ: 1.5\n%s %s" % [line, actor.name, actor.name, actor.name, "kêu" if actor.is_beast() else "cúi chào"]


func _add_fields() -> void:
	add_text("STUDIO_NAME", actor.name, func(text: String) -> void: actor.name = ScreenplayWriter.clean_name(text))
	add_choice("STUDIO_BEAST", StudioChoices.from_optional(words.beasts, NO_ID), actor.beast_id, _set_beast)
	if not actor.is_beast():
		_add_person_fields()
	add_choice("STUDIO_VOICE", StudioChoices.get_voices(words), actor.voice, func(voice: String) -> void: actor.voice = voice)
	for tone: Array in [["trầm", "cao"], ["chậm", "nhanh"]]:
		_add_tones(tone)
	if actor.body_id != &"body.child":
		add_choice("STUDIO_SIZE", [ChoiceSheet.Group.new("", SIZES)], &"build.big" if actor.is_big else (&"build.small" if actor.is_small else NO_ID), _set_stature)


# What an animal has none of.
func _add_person_fields() -> void:
	add_choice("STUDIO_GENDER", StudioChoices.from_table(words.genders), actor.gender, func(id: StringName) -> void: actor.gender = id)
	add_choice("STUDIO_BODY", [ChoiceSheet.Group.new("", _get_bodies())], actor.body_id, _set_body)
	add_choice("STUDIO_WEAPON", StudioChoices.from_table(words.weapons), actor.class_id, func(id: StringName) -> void:
		actor.class_id = id
		actor.is_armed_by_script = true)
	add_choice("STUDIO_DRESS", _get_builds("build.", [&"build.big", &"build.small", &"build.beard", &"build.long_beard", &"build.beads"]), actor.dress_id, func(id: StringName) -> void: actor.dress_id = id)
	_add_color("STUDIO_COAT", actor.coat_color, func(color: Color) -> void: actor.coat_color = color)
	add_choice("STUDIO_HAIR", _with_usual(words.hairs), actor.hair_id, func(id: StringName) -> void: actor.hair_id = id)
	_add_color("STUDIO_HAIR_COLOR", actor.hair_color, func(color: Color) -> void: actor.hair_color = color)
	add_choice("STUDIO_HAT", _with_usual(words.hats), actor.hat_id, func(id: StringName) -> void: actor.hat_id = id)
	add_choice("STUDIO_BEARD", [ChoiceSheet.Group.new("", BEARDS)], _get_beard(), _set_beard)
	add_switch("STUDIO_BEADS", actor.has_beads, func(is_on: bool) -> void: actor.has_beads = is_on)
	_add_color("STUDIO_SKIN", actor.skin_color, func(color: Color) -> void: actor.skin_color = color)
	_add_color("STUDIO_EYES", actor.eye_color, func(color: Color) -> void: actor.eye_color = color)
	add_choice("STUDIO_RACE", StudioChoices.from_table(words.races), actor.race_id, func(id: StringName) -> void: actor.race_id = id)
	add_choice("STUDIO_MOUNT", StudioChoices.from_optional(words.mounts, NO_ID), actor.mount_id, _set_mount)


# Only name, voice and size are left of who becomes an animal, or stops
# being one.
func _set_beast(beast_id: StringName) -> void:
	var fresh := ScreenplayActor.new()
	for kept: String in ["name", "voice", "voice_tones", "is_big", "line_number"]:
		fresh.set(kept, actor.get(kept))
	actor = fresh
	actor.beast_id = beast_id


# A child is never armed, and stops being small when it grows up.
func _set_body(body_id: StringName) -> void:
	actor.body_id = body_id
	actor.is_small = body_id == &"body.child"
	actor.is_armed_by_script = false
	actor.class_id = &"class.plain" if body_id == &"body.child" else &"class.sword"
	actor.dress_id = &""
	_find_usual_weapon()


func _set_mount(mount_id: StringName) -> void:
	actor.mount_id = mount_id
	if not actor.is_armed_by_script:
		_find_usual_weapon()


# Read once, for what this figure carries when nobody says.
func _find_usual_weapon() -> void:
	var read := ScreenplayParser.parse(_write())
	if read.cast.has(actor.name):
		actor.class_id = read.cast[actor.name].class_id


func _set_stature(size_id: StringName) -> void:
	actor.is_big = size_id == &"build.big"
	actor.is_small = size_id == &"build.small"


func _get_beard() -> StringName:
	return &"build.long_beard" if actor.has_long_beard else (&"build.beard" if actor.has_beard else NO_ID)


func _set_beard(beard_id: StringName) -> void:
	actor.has_beard = beard_id != &""
	actor.has_long_beard = beard_id == &"build.long_beard"


func _add_color(label: String, value: Color, apply: Callable) -> void:
	var choices: Dictionary[String, Variant] = {tr("STUDIO_USUAL"): ScreenplayActor.NO_COLOR}
	choices.merge(StudioChoices.name_ids(words.colors))
	if value.a > 0.0 and not choices.values().has(value):
		choices["#" + value.to_html(false)] = value
	add_choice(label, [ChoiceSheet.Group.new("", choices)], value, apply)


# Two tones that rule each other out, or neither.
func _add_tones(pair: Array) -> void:
	var choices: Dictionary[String, Variant] = {tr("STUDIO_USUAL"): NO_ID}
	var present := NO_ID
	for phrase: String in pair:
		choices[phrase] = words.voice_tones[phrase]
		if actor.voice_tones.has(words.voice_tones[phrase]):
			present = words.voice_tones[phrase]
	add_choice("STUDIO_TONE" if pair[0] == "trầm" else "STUDIO_PACE", [ChoiceSheet.Group.new("", choices)], present, func(id: StringName) -> void:
		for phrase: String in pair:
			actor.voice_tones.erase(words.voice_tones[phrase])
		if id != NO_ID:
			actor.voice_tones.append(id))


func _get_bodies() -> Dictionary[String, Variant]:
	var bodies: Dictionary[String, Variant] = {tr("STUDIO_USUAL"): NO_ID}
	for phrase: String in StudioChoices.name_ids(words.builds):
		var id: StringName = words.builds[phrase]
		# The parser knows a girl or an old man by gender and body.
		if id.begins_with("body.") and not id in [&"body.girl", &"body.boy", &"body.old_man", &"body.old_woman"]:
			bodies[phrase] = id
	return bodies


func _get_builds(prefix: String, except: Array[StringName]) -> Array[ChoiceSheet.Group]:
	var choices: Dictionary[String, Variant] = {tr("STUDIO_USUAL"): NO_ID}
	for phrase: String in StudioChoices.name_ids(words.builds):
		var id: StringName = words.builds[phrase]
		if id.begins_with(prefix) and not except.has(id):
			choices[phrase] = id
	return [ChoiceSheet.Group.new("", choices)]


func _with_usual(table: Dictionary) -> Array[ChoiceSheet.Group]:
	var choices: Dictionary[String, Variant] = {tr("STUDIO_USUAL"): NO_ID}
	choices.merge(StudioChoices.name_ids(table))
	return [ChoiceSheet.Group.new("", choices)]
