class_name StageBlocking
extends RefCounted
## Writes where a character stands into the script, for one put there by
## hand: into the step that brought them ("vào", "đi tới", "đứng sẵn"),
## or as a new step when none did. Whoever stood somewhere only because of
## where the moved one was gets their old place in writing too.
## [codeblock]
## var line := StageBlocking.put(draft, stage.timeline, "Lan", -30.0, stage.time)
## [/codeblock]


## What brings somebody to a place, or takes them away, in one scene.
class Mark:
	extends RefCounted
	var actor: String
	var time: float
	## From the middle of the stage by then.
	var x: float
	var cue: ScreenplayCue
	## Stood there without a step that says so.
	var is_placed: bool = false


## Makes `actor_name` stand at `x` at `time` of the planned film, or with
## `is_first` where they are first seen in the scene of that time. Returns
## the line (from 0) of the step that now says so. One undo step of the
## draft each line: the caller keeps the text from before.
static func put(draft: ScreenplayDraft, plan: StageTimeline, actor_name: String, x: float, time: float, is_first: bool = false) -> int:
	x = clampf(roundf(x - plan.get_origin(time)), -ScreenplayParser.MAX_PLACE_X, ScreenplayParser.MAX_PLACE_X)
	var scene := _find_scene(plan, time)
	var before := _list_marks(plan, scene)
	var line := _put_one(draft, plan, scene, actor_name, x, -INF if is_first else time)
	return _keep_others(draft, scene, before, actor_name, line)


## When the scene begins in which `actor_name` is first seen; 0 when never.
static func find_first_time(plan: StageTimeline, actor_name: String) -> float:
	var start := 0.0
	for cue: ScreenplayCue in plan.cues:
		if cue.kind == ScreenplayCue.SCENE:
			start = cue.start
		elif cue.actor == actor_name or cue.target == actor_name:
			return start
	return 0.0


## When the step of a line has brought its actor to their place, in sight.
static func find_arrival(plan: StageTimeline, line: int) -> float:
	for cue: ScreenplayCue in plan.cues:
		if cue.line_number == line + 1:
			return cue.start + (StageActor.FADE_SEC if cue.id == &"act.appear" else cue.move_seconds)
	return 0.0


static func _put_one(draft: ScreenplayDraft, plan: StageTimeline, scene: int, actor_name: String, x: float, time: float) -> int:
	var cues := _get_cues(plan, scene)
	var marks := _list_marks(plan, scene).filter(func(mark: Mark) -> bool: return mark.actor == actor_name)
	var mark := _find_mark(marks, time)
	if mark == null:
		return _stand_from_the_start(draft, cues, actor_name, x)
	var cue := mark.cue
	var line := cue.line_number - 1
	if mark.is_placed:
		if cue.actor == actor_name and cue.id in [&"act.stand", &"act.appear"]:
			return _write_place(draft, line, x)
		if mark.time < cue.start or _is_first_step(cues, cue):
			return _stand_from_the_start(draft, cues, actor_name, x)
		# Back after having left: just before what they do.
		return _insert(draft, line, _make_step(&"act.stand", actor_name, x, cue.is_with_previous))
	if _can_say_place(cue):
		return _write_place(draft, line, x)
	if time < cue.get_end() and StageActions.get_move(cue.id) in [StageActions.Move.STRIKE, StageActions.Move.THROWN]:
		# In the middle of a fight it is there that they fight.
		return _write_place(draft, line, x)
	if not _is_leaving(cue):
		# Carried off by a fight: a new step once that is over.
		return _insert(draft, _find_end(cues, cue), _make_step(&"act.walk", actor_name, x, false))
	for later: Mark in marks:
		if later.time <= mark.time:
			continue
		var next := later.cue.line_number - 1
		if later.is_placed and not (later.cue.actor == actor_name and later.cue.id in [&"act.stand", &"act.appear"]):
			return _insert(draft, next, _make_step(&"act.stand", actor_name, x, later.cue.is_with_previous))
		if later.is_placed or _can_say_place(later.cue):
			return _write_place(draft, next, x)
	if time < cue.get_end():
		# Held back on the way out.
		var stay := _make_step(&"act.walk", actor_name, x, cue.is_with_previous, cue.delay)
		draft.set_line(line, stay)
		return line
	return _insert(draft, _find_next(cues, cue, time), _make_step(&"act.enter", actor_name, x, false))


# Default places depend on who else is there, so moving one may move
# others: they get the place they had in writing, one after the other.
static func _keep_others(draft: ScreenplayDraft, scene: int, before: Array[Mark], moved: String, line: int) -> int:
	for attempt: int in before.size():
		var plan := StageTimeline.new(draft.play, func(_cue: ScreenplayCue) -> float: return 0.0)
		var strayed := _find_strayed(before, _list_marks(plan, scene), moved)
		if strayed == null:
			break
		var x := strayed.x
		var cue := strayed.cue
		if not strayed.is_placed or cue.actor == strayed.actor and cue.id in [&"act.stand", &"act.appear"]:
			_write_place(draft, cue.line_number - 1, x)
			continue
		var cues := _get_cues(plan, scene)
		var at := cue.line_number - 1
		if strayed.time < cue.start or _is_first_step(cues, cue):
			at = _stand_from_the_start(draft, cues, strayed.actor, x)
		else:
			_insert(draft, at, _make_step(&"act.stand", strayed.actor, x, cue.is_with_previous))
		if at <= line:
			line += 1
	return line


# The first mark of the new plan, with the place it had before, of somebody
# who chose no place, follows nobody and stands elsewhere now.
static func _find_strayed(before: Array[Mark], after: Array[Mark], moved: String) -> Mark:
	var counts: Dictionary[String, int] = {}
	for mark: Mark in after:
		var index: int = counts.get(mark.actor, 0)
		counts[mark.actor] = index + 1
		if mark.actor == moved or not (mark.is_placed or _can_say_place(mark.cue) and mark.cue.target == "") or not is_nan(mark.cue.asked_x) and mark.cue.actor == mark.actor:
			continue
		var own := before.filter(func(old: Mark) -> bool: return old.actor == mark.actor)
		if index < own.size() and absf(own[index].x - mark.x) > 0.5:
			mark.x = own[index].x
			return mark
	return null


static func _find_scene(plan: StageTimeline, time: float) -> int:
	var scene := 0
	for cue: ScreenplayCue in plan.cues:
		if cue.kind == ScreenplayCue.SCENE and cue.start <= maxf(time, 0.0):
			scene += 1
	return scene


# The scene's heading and steps; scene 0 is what comes before the first.
static func _get_cues(plan: StageTimeline, wanted: int) -> Array[ScreenplayCue]:
	var found: Array[ScreenplayCue] = []
	var scene := 0
	for cue: ScreenplayCue in plan.cues:
		if cue.kind == ScreenplayCue.SCENE:
			scene += 1
		if scene == wanted:
			found.append(cue)
	return found


# Everybody's marks of a scene, in the order of the script.
static func _list_marks(plan: StageTimeline, scene: int) -> Array[Mark]:
	var marks: Array[Mark] = []
	for cue: ScreenplayCue in _get_cues(plan, scene):
		for placement: StageTimeline.Placement in plan.placements:
			if placement.cue == cue:
				marks.append(_make_mark(placement.actor, placement.time, placement.x - placement.origin_x, cue, true))
		if cue.kind == ScreenplayCue.ACT and _moves(cue, plan.get_actor(cue.actor)):
			marks.append(_make_mark(cue.actor, cue.start, cue.rest_x - cue.origin_x, cue, false))
	return marks


# The last mark by `time`, else the first that comes later.
static func _find_mark(marks: Array[Mark], time: float) -> Mark:
	var found: Mark
	for mark: Mark in marks:
		if found == null or mark.time <= time and (found.time > time or mark.time >= found.time) or found.time > time and mark.time < found.time:
			found = mark
	return found


# A blow in reach already moves nobody now, but would from another place.
static func _moves(cue: ScreenplayCue, actor: ScreenplayActor) -> bool:
	if _can_say_place(cue) or _is_leaving(cue) or absf(cue.rest_x - cue.from_x) > 0.5:
		return true
	return StageActions.get_move(cue.id) == StageActions.Move.STRIKE and cue.target != "" and not StageActions.is_ranged(cue.id, actor)


static func _can_say_place(cue: ScreenplayCue) -> bool:
	return cue.kind == ScreenplayCue.ACT and StageActions.get_move(cue.id) in [StageActions.Move.ENTER, StageActions.Move.GO]


static func _is_leaving(cue: ScreenplayCue) -> bool:
	return StageActions.get_move(cue.id) == StageActions.Move.EXIT or cue.id == &"act.vanish"


static func _make_mark(actor: String, time: float, x: float, cue: ScreenplayCue, is_placed: bool) -> Mark:
	var mark := Mark.new()
	mark.actor = actor
	mark.time = time
	mark.x = x
	mark.cue = cue
	mark.is_placed = is_placed
	return mark


static func _make_step(action_id: StringName, actor_name: String, x: float, is_with_previous: bool, delay: float = 0.0) -> String:
	var cue := ScreenplayCue.new()
	cue.kind = ScreenplayCue.ACT
	cue.id = action_id
	cue.actor = actor_name
	cue.asked_x = x
	cue.is_with_previous = is_with_previous
	cue.delay = delay
	return ScreenplayWriter.write_cue(cue)


static func _is_first_step(cues: Array[ScreenplayCue], cue: ScreenplayCue) -> bool:
	return cues.find(cue) <= (1 if cues[0].kind == ScreenplayCue.SCENE else 0)


# With the heading, so that nothing after it starts later than before.
static func _stand_from_the_start(draft: ScreenplayDraft, cues: Array[ScreenplayCue], actor_name: String, x: float) -> int:
	var has_heading := not cues.is_empty() and cues[0].kind == ScreenplayCue.SCENE
	var at := draft.lines.size() if cues.is_empty() else cues[0].line_number - (0 if has_heading else 1)
	return _insert(draft, at, _make_step(&"act.stand", actor_name, x, has_heading))


static func _write_place(draft: ScreenplayDraft, line: int, x: float) -> int:
	var cue := draft.get_cue(line)
	cue.asked_x = x
	if not cue.id in ScreenplayWriter.ENTRANCES:
		cue.spot_id = &""
	draft.set_line(line, ScreenplayWriter.write_cue(cue, draft.lines[line]))
	return line


static func _insert(draft: ScreenplayDraft, line: int, text: String) -> int:
	var next := draft.lines.duplicate()
	next.insert(line, text)
	draft.replace_text("\n".join(next))
	return line


# The line after a step and all that happens together with it.
static func _find_end(cues: Array[ScreenplayCue], cue: ScreenplayCue) -> int:
	var index := cues.find(cue)
	while index + 1 < cues.size() and cues[index + 1].is_with_previous:
		index += 1
	return cues[index].line_number


# The line of the first step after `cue` that has not begun at `time`.
static func _find_next(cues: Array[ScreenplayCue], cue: ScreenplayCue, time: float) -> int:
	for next: ScreenplayCue in cues.slice(cues.find(cue) + 1):
		if next.start >= time and not next.is_with_previous:
			return next.line_number - 1
	return cues[-1].line_number
