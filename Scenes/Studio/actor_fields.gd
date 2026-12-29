class_name ActorFields
extends StudioFields
## A character as fields: name, body, clothes, hair, weapon and voice. They
## write into `actor`, which becomes another one with another kind of body.
## [codeblock]
## var fields := ActorFields.new(actor, line)
## fields.fill()
## [/codeblock]

const SIZES: Dictionary[String, StringName] = {"thường": &"", "to lớn": &"build.big", "nhỏ bé": &"build.small"}
const BEARDS: Dictionary[String, StringName] = {"không": &"", "râu": &"build.beard", "râu dài": &"build.long_beard"}
## The label of each place that something is worn in.
const ACCESSORIES: Dictionary[StringName, String] = {&"face": "STUDIO_WORN_FACE", &"pin": "STUDIO_WORN_PIN", &"ear": "STUDIO_WORN_EAR", &"neck": "STUDIO_WORN_NECK", &"back": "STUDIO_WORN_BACK"}
const NO_ID: StringName = &""

var actor: ScreenplayActor

## The "Nhân vật" line it was read from, "" for a new one.
var _original: String


func _init(edited: ScreenplayActor, original: String) -> void:
	super()
	actor = edited
	_original = original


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
	add_choice("STUDIO_GENDER", StudioChoices.from_table(words.genders), actor.gender, _set_gender)
	add_choice("STUDIO_BODY", [ChoiceSheet.Group.new("", _get_bodies())], actor.body_id, _set_body)
	add_choice("STUDIO_WEAPON", StudioChoices.from_table(words.weapons), actor.class_id, func(id: StringName) -> void:
		actor.class_id = id
		actor.is_armed_by_script = true)
	add_choice("STUDIO_DRESS", _get_builds("build.", [&"build.big", &"build.small", &"build.beard", &"build.long_beard", &"build.beads"]), actor.dress_id, func(id: StringName) -> void: actor.dress_id = id)
	add_color("STUDIO_COAT", actor.coat_color, func(color: Color) -> void: actor.coat_color = color)
	add_choice("STUDIO_HAIR", _with_usual(words.hairs), actor.hair_id, func(id: StringName) -> void: actor.hair_id = id)
	add_color("STUDIO_HAIR_COLOR", actor.hair_color, func(color: Color) -> void: actor.hair_color = color)
	add_choice("STUDIO_HAT", _with_usual(words.hats), actor.hat_id, func(id: StringName) -> void: actor.hat_id = id)
	for slot: StringName in ACCESSORIES:
		_add_accessory(slot)
	add_choice("STUDIO_VISAGE", _with_usual(words.visages), actor.visage_id, func(id: StringName) -> void: actor.visage_id = id)
	_add_marks()
	add_choice("STUDIO_BEARD", [ChoiceSheet.Group.new("", BEARDS)], _get_beard(), _set_beard)
	add_switch("STUDIO_BEADS", actor.has_beads, func(is_on: bool) -> void: actor.has_beads = is_on)
	add_color("STUDIO_SKIN", actor.skin_color, func(color: Color) -> void: actor.skin_color = color)
	add_color("STUDIO_EYES", actor.eye_color, func(color: Color) -> void: actor.eye_color = color)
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


# Clothes that are only for the other gender are taken off.
func _set_gender(gender: StringName) -> void:
	actor.gender = gender
	if not ScreenplayDresses.can_wear(actor, actor.dress_id):
		actor.dress_id = &""


# What is worn in one place, and its colour once there is something.
func _add_accessory(slot: StringName) -> void:
	var choices: Dictionary[String, Variant] = {StudioChoices.NONE: NO_ID}
	for phrase: String in StudioChoices.name_ids(words.accessories):
		if words.accessories[phrase].begins_with(slot + "."):
			choices[phrase] = words.accessories[phrase]
	var worn: StringName = actor.accessories.get(slot, NO_ID)
	add_choice(ACCESSORIES[slot], [ChoiceSheet.Group.new("", choices)], worn, func(id: StringName) -> void:
		actor.accessories.erase(slot)
		actor.accessory_colors.erase(slot)
		if id != NO_ID:
			actor.wear(id))
	if worn != NO_ID:
		add_color("STUDIO_WORN_COLOR", actor.accessory_colors.get(slot, ScreenplayActor.NO_COLOR), func(color: Color) -> void: actor.wear(worn, color))


# One field for each mark on the face, and an empty one for another.
func _add_marks() -> void:
	var choices := words.marks.duplicate()
	for phrase: String in words.marks:
		if words.marks[phrase] in ScreenplayVocabulary.MARK_CHANGES:
			choices.erase(phrase)
	for index: int in actor.marks.size() + 1:
		add_choice("STUDIO_MARK" if index == 0 else "%s %d" % [tr("STUDIO_MARK"), index + 1], StudioChoices.from_optional(choices, NO_ID), actor.marks[index] if index < actor.marks.size() else NO_ID, _set_mark.bind(index))


func _set_mark(mark_id: StringName, index: int) -> void:
	if index < actor.marks.size():
		actor.marks.remove_at(index)
	if mark_id != NO_ID and not actor.marks.has(mark_id):
		actor.marks.insert(index, mark_id)


func _set_mount(mount_id: StringName) -> void:
	actor.mount_id = mount_id
	if not actor.is_armed_by_script:
		_find_usual_weapon()


# Read once, for what this figure carries when nobody says.
func _find_usual_weapon() -> void:
	var read := ScreenplayParser.parse(ScreenplayWriter.write_actor(actor, _original))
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
		if id.begins_with(prefix) and not except.has(id) and ScreenplayDresses.can_wear(actor, id):
			choices[phrase] = id
	return [ChoiceSheet.Group.new("", choices)]


func _with_usual(table: Dictionary) -> Array[ChoiceSheet.Group]:
	var choices: Dictionary[String, Variant] = {tr("STUDIO_USUAL"): NO_ID}
	choices.merge(StudioChoices.name_ids(table))
	return [ChoiceSheet.Group.new("", choices)]
