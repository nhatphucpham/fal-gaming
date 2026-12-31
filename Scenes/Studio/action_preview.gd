class_name ActionPreview
extends RefCounted
## Writes the little script that shows one character doing one thing: where
## it starts, who stands in for its opponent, what has to happen first and
## how the camera stands.
## [codeblock]
## var preview := ActionPreview.new(actor)
## for group: ActionPreview.Group in preview.list_groups():
##     stage.open(ScreenplayParser.parse(preview.write(group.cues.values()[0])))
## [/codeblock]

## Which way the character is turned while it does something.
enum View { SIDE, FRONT, BACK }

const PARTNER: String = "Bạn tập"
## When the character itself has that name.
const OTHER_PARTNER: String = "Bạn tập kia"
const PARTNER_LINE: String = "Nhân vật %s: nam, lực lưỡng, võ phục, tay không, áo nâu"
const PLACE_LINE: String = "Cảnh: phông trắng"
const WIDE_LINE: String = "Máy quay: toàn cảnh"
const WORDS_TO_SAY: String = "Hôm nay gió mát, trời trong quá!"
const LEAD_SEC: float = 0.4
## Long enough to see how a posture or a loop goes on.
const HOLD_SEC: float = 1.4
## What must have happened before some actions.
const BEFORE: Dictionary[StringName, StringName] = {&"act.rise": &"act.fall", &"act.thaw": &"act.petrify", &"act.set_down": &"act.carrying"}
const TURNS: Dictionary[View, StringName] = {View.FRONT: &"act.face_us", View.BACK: &"act.turn_back"}
## Not strikes, but nothing to see without an opponent.
const DUELS: Array[StringName] = [&"act.skill", &"act.block", &"act.sword_wave", &"act.palm", &"act.chant", &"act.give", &"act.take", &"act.hold_hands", &"act.carry_back", &"act.carrying", &"act.set_down"]
const COMING: Array[StringName] = [&"act.appear", &"act.climb_out", &"act.rope_down"]


class Group:
	extends RefCounted
	## A translation key, or words already translated.
	var title: String
	## By what the script calls it.
	var cues: Dictionary[String, ScreenplayCue] = {}

	func _init(new_title: String) -> void:
		title = new_title


var actor: ScreenplayActor
var view: View = View.SIDE
## Fights are fought against someone.
var has_partner: bool = true

var _partner: String = PARTNER
var _words := ScreenplayVocabulary.load_default()
## The ids of the actions this character can do.
var _actions: Dictionary[StringName, bool] = {}


func _init(shown: ScreenplayActor) -> void:
	actor = shown
	if actor.name.to_lower() == PARTNER.to_lower():
		_partner = OTHER_PARTNER
	for group: ChoiceSheet.Group in StudioChoices.get_actions(_words, actor):
		for action_id: StringName in group.choices.values():
			_actions[action_id] = true


## Everything this character can do: actions, ways to speak, skills and
## effects.
func list_groups() -> Array[Group]:
	var groups: Array[Group] = []
	for choices: ChoiceSheet.Group in StudioChoices.get_actions(_words, actor):
		var group := Group.new(choices.title)
		for phrase: String in choices.choices:
			# Shown by the skills and the faces themselves.
			if not choices.choices[phrase] in [&"act.skill", &"act.face"]:
				group.cues[phrase] = _make_cue(ScreenplayCue.ACT, choices.choices[phrase])
		groups.append(group)
	if _actions.has(&"act.face"):
		groups.append(_list_table("STUDIO_FACES", _words.moods, func(id: StringName) -> ScreenplayCue:
			var cue := _make_cue(ScreenplayCue.ACT, &"act.face")
			cue.mood_id = id
			return cue))
	groups.append(_list_table("STUDIO_SPEAKING", _words.moods, func(id: StringName) -> ScreenplayCue:
		var cue := _make_cue(ScreenplayCue.SAY)
		cue.mood_id = id
		cue.text = WORDS_TO_SAY
		return cue))
	if _actions.has(&"act.skill"):
		groups.append(_list_table("STUDIO_SKILLS", _words.skills, func(id: StringName) -> ScreenplayCue:
			var cue := _make_cue(ScreenplayCue.ACT, &"act.skill")
			cue.skill_id = id
			return cue))
	for choices: ChoiceSheet.Group in StudioChoices.get_effects(_words):
		var group := Group.new(tr("STUDIO_EFFECTS_ON_FORMAT") % tr(choices.title))
		for phrase: String in choices.choices:
			var cue := _make_cue(ScreenplayCue.EFFECT, choices.choices[phrase])
			cue.target = actor.name
			if not (actor.is_beast() and ScreenplayParser.is_for_people(cue.id)):
				group.cues[phrase] = cue
		groups.append(group)
	return groups.filter(func(group: Group) -> bool: return not group.cues.is_empty())


## The script that shows `cue`.
func write(cue: ScreenplayCue) -> String:
	var move := StageActions.get_move(cue.id) if cue.kind == ScreenplayCue.ACT else StageActions.Move.NONE
	var is_fight := has_partner and (move == StageActions.Move.STRIKE or DUELS.has(cue.id))
	var script: Array[String] = [ScreenplayWriter.write_actor(actor)]
	if is_fight:
		script.append(PARTNER_LINE % _partner)
	script.append(PLACE_LINE)
	if move in [StageActions.Move.ENTER, StageActions.Move.EXIT, StageActions.Move.GO]:
		script.append(WIDE_LINE)
		script.append_array(_write_way(cue, move))
	elif COMING.has(cue.id):
		script.append_array([_say(cue.id, &"spot.center")])
	else:
		if move == StageActions.Move.CLIMB:
			script.append(WIDE_LINE)
		script.append(_say(&"act.stand", &"spot.left" if is_fight else &"spot.center"))
		if is_fight:
			script.append("%s đứng sẵn bên phải" % _partner)
		script.append("Chờ: %s" % LEAD_SEC)
		if BEFORE.has(cue.id):
			script.append(_say(BEFORE[cue.id]))
		elif view != View.SIDE and can_turn(cue):
			script.append(_say(TURNS[view]))
		if cue.id == &"act.block":
			script.append_array([_say(cue.id), "%s đánh %s" % [_partner, actor.name]] if is_fight else [_say(cue.id)])
		elif cue.id != &"act.stand":
			script.append(write_step(cue, is_fight))
	script.append("Chờ: %s" % HOLD_SEC)
	return "\n".join(script)


## The line a writer would put into a film for `cue`.
func write_step(cue: ScreenplayCue, is_at_partner: bool = false) -> String:
	if not is_at_partner:
		return ScreenplayWriter.write_cue(cue)
	cue.target = _partner
	var line := ScreenplayWriter.write_cue(cue)
	cue.target = ""
	return line


## Whether `cue` can be seen from the front, or from behind.
func can_turn(cue: ScreenplayCue, to: View = view) -> bool:
	# Riders are drawn from one side only.
	if not _actions.has(TURNS[View.FRONT]) or actor.class_id == &"class.cavalry":
		return false
	if cue.kind != ScreenplayCue.ACT or cue.id in [&"act.stand", &"act.face"]:
		return true
	return not TURNS.values().has(cue.id) and SideMoves.has_move(cue.id) and SideMoves.keeps_facing(SideCasting.find_move(cue.id, actor).clip_id, -90.0 if to == View.BACK else 90.0)


# Across the stage and back, or in from a side or out of it.
func _write_way(cue: ScreenplayCue, move: StageActions.Move) -> Array[String]:
	match move:
		StageActions.Move.ENTER:
			return [_say(cue.id, &"spot.left")]
		StageActions.Move.EXIT:
			return [_say(&"act.stand", &"spot.left"), "Chờ: %s" % LEAD_SEC, _say(cue.id, &"spot.right")]
	return [_say(&"act.stand", &"spot.far_left"), "Chờ: %s" % LEAD_SEC, _say(cue.id, &"spot.far_right"), _say(cue.id, &"spot.far_left")]


func _say(action_id: StringName, spot_id: StringName = &"") -> String:
	var cue := _make_cue(ScreenplayCue.ACT, action_id)
	cue.spot_id = spot_id
	return ScreenplayWriter.write_cue(cue)


func _list_table(title: String, table: Dictionary[String, StringName], make: Callable) -> Group:
	var group := Group.new(title)
	for phrase: String in ScreenplayVocabulary.first_phrases(table):
		group.cues[phrase] = make.call(table[phrase])
	return group


func _make_cue(kind: StringName, id: StringName = &"") -> ScreenplayCue:
	var cue := ScreenplayCue.new()
	cue.kind = kind
	cue.id = id
	if kind != ScreenplayCue.EFFECT:
		cue.actor = actor.name
	return cue
