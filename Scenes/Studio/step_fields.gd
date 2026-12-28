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

var cue: ScreenplayCue
## False where the actions are shown as pictures instead.
var has_action_field: bool = true

var _cast: Dictionary[String, ScreenplayActor]


func _init(edited: ScreenplayCue, cast: Dictionary[String, ScreenplayActor]) -> void:
	super()
	cue = edited
	_cast = cast


func _add_fields() -> void:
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
		ScreenplayCue.SOUND:
			_add_id_field("STUDIO_STEP_SOUND", StudioChoices.from_table(words.sounds))
			_add_level_field()
		ScreenplayCue.CAMERA:
			_add_id_field("STUDIO_STEP_CAMERA", StudioChoices.from_table(words.shots))
			_add_target_field("STUDIO_AT_WHOM")
		ScreenplayCue.EFFECT:
			_add_id_field("STUDIO_STEP_EFFECT", StudioChoices.get_effects(words))
			_add_target_field("STUDIO_AT_WHOM")
			if cue.target == "":
				_add_spot_field()
			add_color("STUDIO_COLOR", cue.color, func(color: Color) -> void: cue.color = color)
			add_seconds(cue.asked_seconds, true, _set_seconds)
		ScreenplayCue.CROWD:
			_add_crowd_fields()
		ScreenplayCue.WAIT:
			add_seconds(cue.asked_seconds, false, _set_seconds)
	if cue.kind != ScreenplayCue.SCENE:
		add_switch("STUDIO_TOGETHER", cue.is_with_previous, func(is_on: bool) -> void: cue.is_with_previous = is_on)


func _add_action_fields() -> void:
	_add_actor_field()
	if has_action_field:
		_add_id_field("STUDIO_STEP_ACT", StudioChoices.get_actions(words, _cast.get(cue.actor)))
	if cue.id == &"act.skill":
		if cue.skill_id == &"":
			cue.skill_id = words.skills.values()[0]
		add_choice("STUDIO_SKILL", StudioChoices.from_table(words.skills), cue.skill_id, func(id: StringName) -> void: cue.skill_id = id)
	if cue.id == &"act.stand":
		cue.mood_id = &"mood.neutral"
	else:
		_add_mood_field()
	if cue.id == &"act.stand":
		cue.target = ""
	else:
		_add_target_field("STUDIO_WITH_WHOM")
	var moves := StageActions.get_move(cue.id)
	if moves == StageActions.Move.EXIT:
		cue.asked_x = NAN
	if cue.id == &"act.stand" or (moves in [StageActions.Move.ENTER, StageActions.Move.EXIT, StageActions.Move.GO] and cue.target == ""):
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


func _add_crowd_fields() -> void:
	const COUNTS: Array[int] = [6, 10, 14, 20, 30, 40]
	_add_id_field("STUDIO_STEP_CROWD", StudioChoices.from_table(words.crowd_moves))
	add_choice("STUDIO_WHO", StudioChoices.from_optional(words.get_crowds(), &""), cue.crowd_id, func(id: StringName) -> void: cue.crowd_id = id)
	var counts: Dictionary[String, Variant] = {tr("STUDIO_USUAL"): 0}
	for count: int in COUNTS + ([cue.count] if cue.count > 0 and not COUNTS.has(cue.count) else []):
		counts[str(count)] = count
	add_choice("STUDIO_HOW_MANY", [ChoiceSheet.Group.new("", counts)], cue.count, func(count: int) -> void: cue.count = count)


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
