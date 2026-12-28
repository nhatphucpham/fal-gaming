class_name StepForm
extends StudioForm
## Everything a step of a scene, or a scene's heading, can say, as fields.
## The stage above plays the step with the characters it names.
## [codeblock]
## var form := StepForm.new(cue, line, draft.play.cast, "Cảnh: làng quê")
## form.done.connect(func(text: String) -> void: draft.set_line(index, text))
## [/codeblock]

## Stands for the exact place a character was dragged to.
const EXACT: StringName = &"exact"
const TITLES: Dictionary[StringName, String] = {
	ScreenplayCue.SAY: "STUDIO_STEP_SAY", ScreenplayCue.ACT: "STUDIO_STEP_ACT", ScreenplayCue.NARRATE: "STUDIO_STEP_NARRATE",
	ScreenplayCue.CAMERA: "STUDIO_STEP_CAMERA", ScreenplayCue.EFFECT: "STUDIO_STEP_EFFECT", ScreenplayCue.SOUND: "STUDIO_STEP_SOUND",
	ScreenplayCue.MUSIC: "STUDIO_STEP_MUSIC", ScreenplayCue.CARD: "STUDIO_STEP_CARD", ScreenplayCue.WAIT: "STUDIO_STEP_WAIT", ScreenplayCue.SCENE: "STUDIO_PLACE",
}
## What a new step of each kind begins with.
const FIRST_IDS: Dictionary[StringName, StringName] = {
	ScreenplayCue.ACT: &"act.enter", ScreenplayCue.CAMERA: &"shot.close", ScreenplayCue.EFFECT: &"fx.lightning", ScreenplayCue.SOUND: &"wind_gust",
	ScreenplayCue.MUSIC: &"music_prep", ScreenplayCue.SCENE: &"place.village",
}
## Offered for how much closer, and how far beside, a shot is.
const ZOOMS: Array[float] = [0.6, 0.8, 1.0, 1.2, 1.5, 2.0]
const SHIFTS: Array[float] = [-30.0, -20.0, -10.0, 0.0, 10.0, 20.0, 30.0]

var cue: ScreenplayCue

var _original: String
var _cast: Dictionary[String, ScreenplayActor]
var _heading: String


## `heading` is the "Cảnh:" line the step belongs to; `original` the step's
## own line, "" for a new one.
func _init(edited: ScreenplayCue, original: String, cast: Dictionary[String, ScreenplayActor], heading: String) -> void:
	cue = edited
	_original = original
	_cast = cast
	_heading = heading
	super(TITLES[cue.kind])


## A new step; `actor` is who most likely does it.
static func make_cue(kind: StringName, actor: String) -> ScreenplayCue:
	var made := ScreenplayCue.new()
	made.kind = kind
	made.id = FIRST_IDS.get(kind, &"")
	if kind == ScreenplayCue.SAY or kind == ScreenplayCue.ACT:
		made.actor = actor
	if kind == ScreenplayCue.WAIT:
		made.asked_seconds = 1.0
	return made


func _write() -> String:
	return ScreenplayWriter.write_cue(cue, _original)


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
			_add_camera_fields()
		ScreenplayCue.EFFECT:
			_add_id_field("STUDIO_STEP_EFFECT", StudioChoices.get_effects(words))
			_add_target_field("STUDIO_AT_WHOM")
			if cue.target == "":
				_add_spot_field()
			add_color("STUDIO_COLOR", cue.color, func(color: Color) -> void: cue.color = color)
			add_seconds(cue.asked_seconds, true, _set_seconds)
		ScreenplayCue.WAIT:
			add_seconds(cue.asked_seconds, false, _set_seconds)
	if cue.kind != ScreenplayCue.SCENE:
		add_switch("STUDIO_TOGETHER", cue.is_with_previous, func(is_on: bool) -> void: cue.is_with_previous = is_on)


func _add_camera_fields() -> void:
	_add_id_field("STUDIO_STEP_CAMERA", StudioChoices.from_table(words.shots))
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
	if moves in [StageActions.Move.EXIT, StageActions.Move.TRAVEL]:
		cue.asked_x = NAN
	if cue.id == &"act.stand" or moves == StageActions.Move.TRAVEL or (moves in [StageActions.Move.ENTER, StageActions.Move.EXIT, StageActions.Move.GO] and cue.target == ""):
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


# The cast, the place, whoever the step needs, and the step.
func _get_preview(line: String) -> String:
	var script: Array[String] = []
	for actor_name: String in _cast:
		script.append(ScreenplayWriter.write_actor(_cast[actor_name]))
	script.append(line if cue.kind == ScreenplayCue.SCENE else (_heading if _heading != "" else "Cảnh: đường đất"))
	var present: Array[String] = []
	for actor_name: String in [cue.actor, cue.target]:
		if actor_name != "" and not (actor_name == cue.actor and _comes_in()):
			present.append(actor_name)
	if present.is_empty() and cue.actor == "" and not _cast.is_empty():
		present.append(_cast.keys()[0])
	if cue.id != &"act.stand":
		for actor_name: String in present:
			script.append("%s đứng sẵn" % actor_name)
	if cue.kind != ScreenplayCue.SCENE:
		# After the scene has faded in, and long enough to be seen.
		script.append(line.trim_prefix(ScreenplayParser.WITH_PREVIOUS_MARK).strip_edges())
	script.append("Chờ: 1")
	return "\n".join(script)


func _comes_in() -> bool:
	return cue.kind == ScreenplayCue.ACT and (StageActions.get_move(cue.id) == StageActions.Move.ENTER or cue.id == &"act.appear")
