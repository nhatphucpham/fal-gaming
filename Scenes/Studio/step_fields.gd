class_name StepFields
extends StudioFields
## Everything a step of a scene, or a scene's heading, can say, as fields.
## They write into `cue`; ScreenplayWriter makes the line of it.
## [codeblock]
## var fields := StepFields.new(cue, play.cast)
## fields.changed.connect(func() -> void: print(ScreenplayWriter.write_cue(cue)))
## fields.fill()
## [/codeblock]

## Stands for the exact place a character was dragged to.
const EXACT: StringName = &"exact"
## Offered for how much closer, and how far beside, a shot is.
const ZOOMS: Array[float] = [0.6, 0.8, 1.0, 1.2, 1.5, 2.0]
const SHIFTS: Array[float] = [-30.0, -20.0, -10.0, 0.0, 10.0, 20.0, 30.0]
## What is done with a prop only by somebody who has it.
const IN_HAND: Array[StringName] = [ScreenplayCue.USE_PROP, ScreenplayCue.REST_PROP]
## Given to who cannot do what the one before did: people the first, animals
## the second.
const ANYBODY_DOES: Array[StringName] = [&"act.look", &"act.voice", &"act.stand"]

var cue: ScreenplayCue
## False where the actions are shown as pictures instead.
var has_action_field: bool = true
## Who and which prop a step is most likely about, where it needs one and none
## is chosen yet; empty when that is not known.
var likely_actor: String = ""
var likely_prop: StringName = &""

var _cast: Dictionary[String, ScreenplayActor]


func _init(edited: ScreenplayCue, cast: Dictionary[String, ScreenplayActor]) -> void:
	super()
	cue = edited
	_cast = cast


func _add_fields() -> void:
	_complete()
	match cue.kind:
		ScreenplayCue.SAY:
			_add_actor_field()
			_add_mood_field()
			add_text("STUDIO_WORDS", cue.text, func(text: String) -> void: cue.text = text)
		ScreenplayCue.NARRATE:
			_add_mood_field()
			add_text("STUDIO_WORDS", cue.text, func(text: String) -> void: cue.text = text)
		ScreenplayCue.CARD:
			add_text("STUDIO_WORDS", cue.text, func(text: String) -> void: cue.text = text)
		ScreenplayCue.ACT:
			_add_action_fields()
		ScreenplayCue.SCENE:
			_add_scene_fields()
		ScreenplayCue.MUSIC:
			_add_id_field("STUDIO_STEP_MUSIC", StudioChoices.from_table(words.musics))
			_add_level_field()
		ScreenplayCue.AMBIENCE:
			_add_id_field("STUDIO_STEP_AMBIENCE", StudioChoices.from_table(words.ambiences))
			_add_level_field()
		ScreenplayCue.SOUND:
			_add_id_field("STUDIO_STEP_SOUND", StudioChoices.from_table(words.sounds))
			_add_level_field()
		ScreenplayCue.CAMERA:
			_add_camera_fields()
		ScreenplayCue.EFFECT:
			_add_id_field("STUDIO_STEP_EFFECT", StudioChoices.get_effects(words))
			_add_target_field("STUDIO_AT_WHOM")
			if cue.target == "":
				_add_spot_field()
			add_color("STUDIO_COLOR", cue.color, func(color: Color) -> void: cue.color = color)
			add_seconds(cue.asked_seconds, true, _set_seconds)
		ScreenplayCue.CROWD:
			_add_crowd_fields()
		ScreenplayCue.PROP:
			_add_prop_fields()
		ScreenplayCue.WAIT:
			add_seconds(cue.asked_seconds, false, _set_seconds)
	if cue.kind != ScreenplayCue.SCENE:
		add_switch("STUDIO_TOGETHER", cue.is_with_previous, func(is_on: bool) -> void: cue.is_with_previous = is_on)


# A choice may need a second one, or not go with an earlier one: that is
# settled here, so no step is refused before its writer gets to the rest.
func _complete() -> void:
	match cue.kind:
		ScreenplayCue.ACT:
			if _cast.has(cue.actor) and not StudioChoices.can_do(_cast[cue.actor], cue.id):
				for action_id: StringName in ANYBODY_DOES:
					if StudioChoices.can_do(_cast[cue.actor], action_id):
						cue.id = action_id
						break
			if cue.id == &"act.mount" and _cast.has(cue.target) and not ScreenplayMounts.is_horse(_cast[cue.target]):
				cue.target = ""
		ScreenplayCue.EFFECT:
			var is_for_people := cue.id.begins_with("fx.eyes_")
			if ScreenplayParser.PERSONAL_EFFECTS.has(cue.id) and cue.target == "" or is_for_people and _cast.has(cue.target) and _cast[cue.target].is_beast():
				cue.target = _suggest(_list_people() if is_for_people else _cast.keys())
		ScreenplayCue.CAMERA:
			if cue.id == StageShots.PROP_SHOT and cue.prop_id == &"":
				cue.prop_id = likely_prop if likely_prop != &"" else words.props.values()[0]
			if ScreenplayCameraWords.PLAIN_SHOTS.has(cue.id):
				cue.move_id = &""


func _suggest(names: Array) -> String:
	if names.has(likely_actor):
		return likely_actor
	return names[0] if not names.is_empty() else ""


func _add_camera_fields() -> void:
	_add_id_field("STUDIO_STEP_CAMERA", StudioChoices.from_table(words.shots))
	if cue.id == StageShots.PROP_SHOT:
		cue.target = ""
		add_choice("STUDIO_STEP_PROP", StudioChoices.from_table(words.props), cue.prop_id, func(id: StringName) -> void: cue.prop_id = id)
	else:
		cue.prop_id = &""
		_add_target_field("STUDIO_AT_WHOM")
	if cue.id == &"shot.auto":
		cue.angle_id = &""
		cue.move_id = &""
		cue.is_cut = false
		cue.zoom = 1.0
		cue.shift = Vector2.ZERO
		return
	var angles: Dictionary[String, Variant] = {tr("STUDIO_USUAL"): &""}
	angles.merge(StudioChoices.name_ids(words.angles))
	add_choice("STUDIO_ANGLE", [ChoiceSheet.Group.new("", angles)], cue.angle_id, func(id: StringName) -> void: cue.angle_id = id)
	if not ScreenplayCameraWords.PLAIN_SHOTS.has(cue.id):
		add_choice("STUDIO_CAMERA_MOVE", StudioChoices.from_optional(words.camera_moves, &""), cue.move_id, func(id: StringName) -> void: cue.move_id = id)
	add_seconds(cue.asked_seconds, true, _set_seconds)
	add_choice("STUDIO_ZOOM", _name_numbers(ZOOMS, cue.zoom, "%s lần"), cue.zoom, func(zoom: float) -> void: cue.zoom = zoom)
	add_choice("STUDIO_SHIFT_ACROSS", _name_numbers(SHIFTS, cue.shift.x, "%s%%"), cue.shift.x, func(shift: float) -> void: cue.shift.x = shift)
	add_choice("STUDIO_SHIFT_DOWN", _name_numbers(SHIFTS, cue.shift.y, "%s%%"), cue.shift.y, func(shift: float) -> void: cue.shift.y = shift)
	add_switch("STUDIO_CUT", cue.is_cut, func(is_on: bool) -> void: cue.is_cut = is_on)


# The usual sizes, and the one a script has asked for.
static func _name_numbers(usual: Array[float], own: float, form: String) -> Array[ChoiceSheet.Group]:
	var numbers := usual.duplicate()
	if not numbers.has(own):
		numbers.append(own)
		numbers.sort()
	var choices: Dictionary[String, Variant] = {}
	for number: float in numbers:
		choices[form % String.num(number, 2)] = number
	return [ChoiceSheet.Group.new("", choices)]


func _add_action_fields() -> void:
	_add_actor_field()
	if has_action_field:
		_add_id_field("STUDIO_STEP_ACT", StudioChoices.get_actions(words, _cast.get(cue.actor)))
	if cue.id == &"act.skill":
		if cue.skill_id == &"":
			cue.skill_id = words.skills.values()[0]
		add_choice("STUDIO_SKILL", StudioChoices.from_table(words.skills), cue.skill_id, func(id: StringName) -> void: cue.skill_id = id)
	elif cue.id == &"act.chant":
		add_choice("STUDIO_SKILL", StudioChoices.from_optional(words.skills, &""), cue.skill_id, func(id: StringName) -> void: cue.skill_id = id)
	else:
		cue.skill_id = &""
	if cue.id == &"act.palm" or (cue.id == &"act.chant" and cue.skill_id == &""):
		add_choice("STUDIO_ELEMENT", StudioChoices.from_optional(words.elements, &""), cue.element_id, func(id: StringName) -> void: cue.element_id = id)
	else:
		cue.element_id = &""
	var climb := StageClimbs.find(cue.id)
	if climb == null:
		cue.prop_id = &""
	else:
		add_choice("STUDIO_STEP_PROP", StudioChoices.from_optional(_list_climbed(climb), &""), cue.prop_id, func(id: StringName) -> void: cue.prop_id = id)
	if cue.id == &"act.stand":
		cue.mood_id = &"mood.neutral"
	else:
		_add_mood_field()
	if cue.id == &"act.stand" or cue.id == &"act.dismount" or climb != null:
		cue.target = ""
	else:
		_add_target_field("STUDIO_WITH_WHOM")
	var moves := StageActions.get_move(cue.id)
	if moves in [StageActions.Move.EXIT, StageActions.Move.TRAVEL]:
		cue.asked_x = NAN
	if cue.id == &"act.stand" or climb != null or moves == StageActions.Move.TRAVEL or (moves in [StageActions.Move.ENTER, StageActions.Move.EXIT, StageActions.Move.GO] and cue.target == ""):
		_add_spot_field()
	else:
		cue.spot_id = &""
		if cue.id == &"act.appear" or moves in [StageActions.Move.ENTER, StageActions.Move.GO]:
			if not is_nan(cue.asked_x):
				_add_spot_field(true)
		else:
			cue.asked_x = NAN
	if cue.id != &"act.stand":
		add_seconds(cue.asked_seconds, true, _set_seconds)


func _list_climbed(climb: StageClimbs.Climb) -> Dictionary[String, StringName]:
	var things: Dictionary[String, StringName] = {}
	for phrase: String in words.props:
		if PropCatalog.get_row(words.props[phrase]).climb_id == climb.climb_id:
			things[phrase] = words.props[phrase]
	return things


func _add_crowd_fields() -> void:
	const COUNTS: Array[int] = [6, 10, 14, 20, 30, 40]
	_add_id_field("STUDIO_STEP_CROWD", StudioChoices.from_table(words.crowd_moves))
	add_choice("STUDIO_WHO", StudioChoices.from_optional(words.get_crowds(), &""), cue.crowd_id, func(id: StringName) -> void: cue.crowd_id = id)
	var counts: Dictionary[String, Variant] = {tr("STUDIO_USUAL"): 0}
	for count: int in COUNTS + ([cue.count] if cue.count > 0 and not COUNTS.has(cue.count) else []):
		counts[str(count)] = count
	add_choice("STUDIO_HOW_MANY", [ChoiceSheet.Group.new("", counts)], cue.count, func(count: int) -> void: cue.count = count)


func _add_prop_fields() -> void:
	_add_id_field("STUDIO_STEP_PROP", StudioChoices.from_table(words.props))
	var row := PropCatalog.get_row(cue.id)
	var holders: Array[String] = []
	if row.hold_id != &"":
		holders = _list_people()
	var impossible: Array[StringName] = []
	if row.open_seconds <= 0.0:
		impossible.append_array([PropKeeper.OPEN, PropKeeper.SHUT])
	if holders.is_empty():
		impossible.append_array(IN_HAND)
	if impossible.has(cue.way_id) or (cue.target == "" and IN_HAND.has(cue.way_id)):
		cue.way_id = &""
	var ways: Dictionary[String, Variant] = {tr("STUDIO_PROP_PUT"): &""}
	ways.merge(StudioChoices.name_ids(words.prop_ways))
	for way: String in ways.keys():
		if impossible.has(ways[way]):
			ways.erase(way)
	add_choice("STUDIO_PROP_WAY", [ChoiceSheet.Group.new("", ways)], cue.way_id, func(id: StringName) -> void:
		cue.way_id = id
		if IN_HAND.has(id) and cue.target == "":
			cue.target = _suggest(holders))
	if row.hold_id == &"":
		cue.target = ""
	else:
		_add_holder_field(holders)
	if cue.target != "":
		cue.spot_id = &""
		cue.asked_x = NAN
		cue.prop_id = &""
		var holds: Dictionary[String, Variant] = {tr("STUDIO_USUAL"): &""}
		holds.merge(StudioChoices.name_ids(words.prop_holds))
		add_choice("STUDIO_PROP_HOLD", [ChoiceSheet.Group.new("", holds)], cue.hold_id, func(id: StringName) -> void: cue.hold_id = id)
	else:
		cue.hold_id = &""
		_add_spot_field()
		add_choice("STUDIO_PROP_ON", StudioChoices.from_optional(words.props, &""), cue.prop_id, func(id: StringName) -> void: cue.prop_id = id)
	add_color("STUDIO_COLOR", cue.color, func(color: Color) -> void: cue.color = color)


func _add_holder_field(holders: Array[String]) -> void:
	var choices: Dictionary[String, Variant] = {StudioChoices.NONE: ""}
	for holder: String in holders:
		choices[holder] = holder
	add_choice("STUDIO_PROP_HOLDER", [ChoiceSheet.Group.new("", choices)], cue.target, func(target: String) -> void:
		if target != cue.target:
			cue.asked_x = NAN
		cue.target = target)


# Neither animals nor who rides one all through the film.
func _list_people() -> Array[String]:
	var people: Array[String] = []
	for actor_name: String in _cast:
		if not _cast[actor_name].is_beast() and not _cast[actor_name].is_mounted():
			people.append(actor_name)
	return people


func _add_scene_fields() -> void:
	add_text("STUDIO_SCENE_NAME", cue.text, func(text: String) -> void: cue.text = text)
	_add_id_field("STUDIO_PLACE", StudioChoices.from_table(words.places))
	add_choice("STUDIO_TIME", StudioChoices.from_table(words.times), cue.time_id, func(id: StringName) -> void: cue.time_id = id)
	add_choice("STUDIO_WEATHER", StudioChoices.from_table(words.weathers), cue.weather_id, func(id: StringName) -> void: cue.weather_id = id)
	add_choice("STUDIO_TRANSITION", StudioChoices.from_table(words.transitions), cue.transition_id, func(id: StringName) -> void: cue.transition_id = id)


func _add_actor_field() -> void:
	add_choice("STUDIO_WHO", [ChoiceSheet.Group.new("", _name_cast(""))], cue.actor, func(actor: String) -> void:
		cue.actor = actor
		if cue.target == actor:
			cue.target = "")


func _add_target_field(label: String) -> void:
	var choices: Dictionary[String, Variant] = {StudioChoices.NONE: ""}
	choices.merge(_name_cast(cue.actor))
	add_choice(label, [ChoiceSheet.Group.new("", choices)], cue.target, func(target: String) -> void:
		if target != cue.target:
			cue.asked_x = NAN
		cue.target = target)


func _add_mood_field() -> void:
	add_choice("STUDIO_MOOD", StudioChoices.from_table(words.moods), cue.mood_id, func(id: StringName) -> void: cue.mood_id = id)


# Beside a target there is only the usual place or an exact one.
func _add_spot_field(is_beside: bool = false) -> void:
	var choices: Dictionary[String, Variant] = {tr("STUDIO_USUAL"): &""}
	if not is_beside:
		for phrase: String in ["sát trái", "bên trái", "giữa", "bên phải", "sát phải"]:
			choices[phrase] = words.spots[phrase]
	var is_exact := not is_nan(cue.asked_x)
	if is_exact:
		choices["chỗ %d" % roundi(cue.asked_x)] = EXACT
	add_choice("STUDIO_WHERE", [ChoiceSheet.Group.new("", choices)], EXACT if is_exact else cue.spot_id, func(id: StringName) -> void:
		if id != EXACT:
			cue.spot_id = id
			cue.asked_x = NAN)


func _add_level_field() -> void:
	add_choice("STUDIO_LEVEL", StudioChoices.from_table(words.levels), cue.level_id, func(id: StringName) -> void: cue.level_id = id)


func _add_id_field(label: String, groups: Array[ChoiceSheet.Group]) -> void:
	add_choice(label, groups, cue.id, func(id: StringName) -> void: cue.id = id)


func _set_seconds(seconds: float) -> void:
	cue.asked_seconds = seconds


func _name_cast(except: String) -> Dictionary[String, Variant]:
	var names: Dictionary[String, Variant] = {}
	for actor_name: String in _cast:
		if actor_name != except:
			names[actor_name] = actor_name
	return names
