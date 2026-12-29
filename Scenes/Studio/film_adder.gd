class_name FilmAdder
extends RefCounted
## Writes into the script what was picked from the library or the tools over
## the picture: a character, a place, a whole scene, a step at the moment
## shown, and what is done with a step as a whole. Lines are counted from 0;
## those that change a step return the line it is on, -1 when nothing changed.
## [codeblock]
## FilmAdder.set_place(draft, scene, &"place.bamboo")
## var line := FilmAdder.copy_step(draft, stage.timeline, cue)
## [/codeblock]

## A step is not split so near to its beginning or end.
const MIN_PART_SEC: float = 0.2
## Side, front, back and side again.
const TURNS: Array[StringName] = [&"act.turn_front", &"act.face_us", &"act.turn_back"]
const TOGETHER_SEC: float = 0.05


## Introduces the character of a "Nhân vật" line, if they are not there yet;
## another one of that name gets a number. Returns the name in the film.
static func add_actor(draft: ScreenplayDraft, line: String) -> String:
	var actor := CharacterSamples.read(line)
	if draft.play.cast.has(actor.name):
		if ScreenplayWriter.write_actor(draft.play.cast[actor.name]) == ScreenplayWriter.write_actor(actor):
			return actor.name
		actor.name = CharacterShelf.make_free_name(actor.name, draft.play.cast.keys())
	draft.add_actor(ScreenplayWriter.write_actor(actor))
	return actor.name


static func set_place(draft: ScreenplayDraft, scene: int, phrase: String) -> void:
	if scene < 0 or draft.scenes[scene].cue == null:
		draft.add_scene("Cảnh: %s" % phrase)
		return
	var heading := draft.scenes[scene].cue
	heading.id = ScreenplayVocabulary.load_default().places[phrase]
	draft.set_line(draft.scenes[scene].heading, ScreenplayWriter.write_cue(heading, draft.lines[draft.scenes[scene].heading]))


## Puts a little scene with its characters after another one, or last when
## `after` is -1. Whoever is in the film already plays along as they are.
## Returns the line of its heading.
static func add_scene(draft: ScreenplayDraft, script: String, after: int) -> int:
	var added := ScreenplayDraft.new(script)
	for actor: ScreenplayActor in added.play.cast.values():
		if not draft.play.cast.has(actor.name):
			draft.add_actor(added.lines[actor.line_number - 1])
	var scene := added.scenes[-1]
	var place := draft.add_scene(added.lines[scene.heading], draft.scenes[after] if after >= 0 else null)
	for line: int in scene.steps:
		draft.add_line(draft.scenes[place], added.lines[line])
	return draft.scenes[place].heading


## Another heading like the last one, with everybody where they are.
static func add_empty_scene(draft: ScreenplayDraft, places: Dictionary[String, float]) -> int:
	var heading := "Cảnh: làng quê"
	for scene: ScreenplayDraft.Scene in draft.scenes:
		if scene.cue != null:
			scene.cue.text = ""
			heading = ScreenplayWriter.write_cue(scene.cue)
	var place := draft.add_scene(heading)
	for actor_name: String in places:
		draft.add_line(draft.scenes[place], "+ %s đứng sẵn chỗ %d" % [actor_name, roundi(places[actor_name])])
	draft.add_line(draft.scenes[place], "Chờ: 2")
	return draft.scenes[place].heading


## Writes a step of the library that starts at `time` of the planned film.
static func add_step(draft: ScreenplayDraft, plan: StageTimeline, text: String, time: float) -> int:
	var cue := FilmCutter.plan_new(draft.get_text(), text)
	if cue == null:
		return -1
	return FilmCutter.insert(draft, text, cue, FilmCutter.find_drop(plan, cue, time, 0.0))


## The step again, after itself and all that comes with it.
static func copy_step(draft: ScreenplayDraft, plan: StageTimeline, cue: ScreenplayCue) -> int:
	var after := cue.line_number
	for member: ScreenplayCue in FilmCutter.get_party(plan, cue):
		after = maxi(after, member.line_number)
	var next := draft.lines.duplicate()
	next.insert(after, ScreenplayParser.strip_mark(draft.lines[cue.line_number - 1]))
	draft.replace_text("\n".join(next))
	return after


static func can_split(cue: ScreenplayCue, time: float) -> bool:
	if time < cue.start + MIN_PART_SEC or time > cue.get_end() - MIN_PART_SEC:
		return false
	if cue.kind in [ScreenplayCue.SAY, ScreenplayCue.NARRATE]:
		return cue.text.strip_edges().contains(" ")
	return FilmCutter.can_resize(cue) and cue.move_seconds <= 0.0


## Makes two steps of one: the second begins at `time`. A line is parted
## between two words.
static func split_step(draft: ScreenplayDraft, plan: StageTimeline, cue: ScreenplayCue, time: float) -> int:
	if not can_split(cue, time):
		return -1
	var line := cue.line_number - 1
	var parts: Array[ScreenplayCue] = [draft.get_cue(line), ScreenplayDraft.new(draft.get_text()).get_cue(line)]
	if cue.kind in [ScreenplayCue.SAY, ScreenplayCue.NARRATE]:
		var at := _find_gap(cue.text, (time - cue.start) / cue.seconds)
		parts[0].text = cue.text.left(at)
		parts[1].text = cue.text.substr(at + 1)
	else:
		parts[0].asked_seconds = time - cue.start
		parts[1].asked_seconds = cue.get_end() - time
	parts[1].is_with_previous = false
	var last := line
	for member: ScreenplayCue in FilmCutter.get_party(plan, cue):
		last = maxi(last, member.line_number - 1)
	var original := draft.lines[line]
	var next := draft.lines.duplicate()
	next[line] = ScreenplayWriter.write_cue(parts[0], original)
	next.insert(last + 1, ScreenplayWriter.write_cue(parts[1], original))
	draft.replace_text("\n".join(next))
	return last + 1


## Takes a character out of one scene: every step that names them there.
static func remove_actor(draft: ScreenplayDraft, scene: int, actor_name: String) -> void:
	var gone := draft.find_lines_with(actor_name).filter(func(line: int) -> bool: return draft.scenes[scene].steps.has(line))
	var kept: PackedStringArray = []
	for line: int in draft.lines.size():
		if not gone.has(line):
			kept.append(draft.lines[line])
	draft.replace_text("\n".join(kept))


## Has a character do something at `time`: what they are doing then becomes
## it, or a new step begins. `action.target` may be left empty.
static func set_action(draft: ScreenplayDraft, plan: StageTimeline, action: ScreenplayCue, time: float, others: Array[String]) -> int:
	var present := find_action(plan, action.actor, time)
	if present != null and (action.id == &"act.face") == (present.id == &"act.face"):
		var line := present.line_number - 1
		action.is_with_previous = present.is_with_previous
		action.delay = present.delay
		action.target = present.target
		if action.target == "" and _needs_target(action) and not others.is_empty():
			action.target = others[0]
		draft.set_line(line, ScreenplayWriter.write_cue(action))
		return line
	if _needs_target(action) and not others.is_empty():
		action.target = others[0]
	return add_step(draft, plan, ScreenplayWriter.write_cue(action), time)


## What a character is doing at `time`; null when they only stand there.
static func find_action(plan: StageTimeline, actor_name: String, time: float) -> ScreenplayCue:
	var found: ScreenplayCue
	for cue: ScreenplayCue in plan.cues:
		if cue.kind == ScreenplayCue.ACT and cue.actor == actor_name and cue.id != &"act.stand" and cue.start <= time and time < cue.get_end():
			found = cue
	return found


## Turns a character to the front, to the back and to the side again.
static func turn_actor(draft: ScreenplayDraft, plan: StageTimeline, actor_name: String, time: float) -> int:
	var last := _find_turn(plan, actor_name, time)
	# Left and right are to the side as well.
	var index := maxi(TURNS.find(last.id), 0) if last != null else 0
	return turn_actor_to(draft, plan, actor_name, TURNS[(index + 1) % TURNS.size()], time)


## Has a character turn as the action `turn_id` does; a turn still going on
## at `time` becomes that one.
static func turn_actor_to(draft: ScreenplayDraft, plan: StageTimeline, actor_name: String, turn_id: StringName, time: float) -> int:
	var last := _find_turn(plan, actor_name, time)
	var turn := ScreenplayCue.new()
	turn.kind = ScreenplayCue.ACT
	turn.actor = actor_name
	turn.id = turn_id
	if last != null and time < last.get_end():
		turn.is_with_previous = last.is_with_previous
		turn.delay = last.delay
		draft.set_line(last.line_number - 1, ScreenplayWriter.write_cue(turn))
		return last.line_number - 1
	return add_step(draft, plan, ScreenplayWriter.write_cue(turn), time)


# How the character was last told to turn in the scene of `time`.
static func _find_turn(plan: StageTimeline, actor_name: String, time: float) -> ScreenplayCue:
	var last: ScreenplayCue
	for cue: ScreenplayCue in plan.cues:
		if cue.kind == ScreenplayCue.SCENE and cue.start <= time:
			last = null
		elif cue.actor == actor_name and (TURNS.has(cue.id) or StageActions.SIDES.has(cue.id)) and cue.start <= time + TOGETHER_SEC:
			last = cue
	return last


static func _needs_target(action: ScreenplayCue) -> bool:
	return StageActions.get_move(action.id) == StageActions.Move.STRIKE


# The space nearest to `share` of a text.
static func _find_gap(text: String, share: float) -> int:
	var found := text.find(" ")
	for at: int in text.length():
		if text[at] == " " and absf(at - text.length() * share) < absf(found - text.length() * share):
			found = at
	return found
