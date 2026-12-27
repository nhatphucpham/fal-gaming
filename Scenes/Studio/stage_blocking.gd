class_name StageBlocking
extends RefCounted
## Writes where a character stands into the script, for one put there by
## hand: into the step that brought them ("vào", "đi tới", "đứng sẵn"),
## or as a new step when none did.
## [codeblock]
## var line := StageBlocking.put(draft, stage.timeline, "Lan", -30.0, stage.time)
## [/codeblock]


## What brings `actor_name` somewhere, or takes them away, in one scene.
class Mark:
	extends RefCounted
	var time: float
	var cue: ScreenplayCue
	## Stood there without a step that says so.
	var is_placed: bool = false


## Makes `actor_name` stand at `x` at `time` of the planned film. Returns
## the line (from 0) of the step that now says so.
static func put(draft: ScreenplayDraft, plan: StageTimeline, actor_name: String, x: float, time: float) -> int:
	x = clampf(roundf(x), -ScreenplayParser.MAX_PLACE_X, ScreenplayParser.MAX_PLACE_X)
	var scene := _find_scene(plan, time)
	var cues := _get_cues(plan, scene)
	var mark := _find_mark(plan, actor_name, scene, cues, time)
	if mark == null:
		return _stand_from_the_start(draft, cues, actor_name, x)
	var cue := mark.cue
	var line := cue.line_number - 1
	if mark.is_placed:
		if cue.actor == actor_name and cue.id in [&"act.stand", &"act.appear"]:
			return _write_place(draft, line, x)
		if mark.time < cue.start or cues.find(cue) <= 1:
			return _stand_from_the_start(draft, cues, actor_name, x)
		# Back after having left: just before what they do.
		return _insert(draft, line, _make_step(&"act.stand", actor_name, x, cue.is_with_previous))
	match StageActions.get_move(cue.id):
		StageActions.Move.ENTER, StageActions.Move.GO:
			return _write_place(draft, line, x)
	# Gone, or carried off by a fight: a new step once that is over.
	var is_gone := StageActions.get_move(cue.id) == StageActions.Move.EXIT or cue.id == &"act.vanish"
	return _insert(draft, _find_end(cues, cue), _make_step(&"act.enter" if is_gone else &"act.walk", actor_name, x, false))


## When the scene begins in which `actor_name` is first seen; 0 when never.
static func find_first_time(plan: StageTimeline, actor_name: String) -> float:
	var start := 0.0
	for cue: ScreenplayCue in plan.cues:
		if cue.kind == ScreenplayCue.SCENE:
			start = cue.start
		elif cue.actor == actor_name or cue.target == actor_name:
			return start
	return 0.0


## When the step of a line has brought its actor to their place.
static func find_arrival(plan: StageTimeline, line: int) -> float:
	for cue: ScreenplayCue in plan.cues:
		if cue.line_number == line + 1:
			return cue.start + cue.move_seconds
	return 0.0


static func _find_scene(plan: StageTimeline, time: float) -> int:
	var scene := 0
	for cue: ScreenplayCue in plan.cues:
		if cue.kind == ScreenplayCue.SCENE and (cue.start <= time or scene == 0):
			scene += 1
	return scene


# The scene's heading and steps; scene 0 is a script without headings.
static func _get_cues(plan: StageTimeline, wanted: int) -> Array[ScreenplayCue]:
	var found: Array[ScreenplayCue] = []
	var scene := 0
	for cue: ScreenplayCue in plan.cues:
		if cue.kind == ScreenplayCue.SCENE:
			scene += 1
		if scene == wanted:
			found.append(cue)
	return found


# The last mark by `time`, else the first that comes later.
static func _find_mark(plan: StageTimeline, actor_name: String, scene: int, cues: Array[ScreenplayCue], time: float) -> Mark:
	var marks: Array[Mark] = []
	for placement: StageTimeline.Placement in plan.placements:
		if placement.actor == actor_name and placement.scene == scene:
			marks.append(_make_mark(placement.time, placement.cue, true))
	for cue: ScreenplayCue in cues:
		if cue.kind == ScreenplayCue.ACT and cue.actor == actor_name and _moves(cue):
			marks.append(_make_mark(cue.start, cue, false))
	var found: Mark
	for mark: Mark in marks:
		if found == null:
			found = mark
		elif mark.time <= time and (found.time > time or mark.time >= found.time):
			found = mark
		elif found.time > time and mark.time < found.time:
			found = mark
	return found


static func _moves(cue: ScreenplayCue) -> bool:
	match StageActions.get_move(cue.id):
		StageActions.Move.ENTER, StageActions.Move.GO, StageActions.Move.EXIT:
			return true
	return cue.id == &"act.vanish" or absf(cue.rest_x - cue.from_x) > 0.5


static func _make_mark(time: float, cue: ScreenplayCue, is_placed: bool) -> Mark:
	var mark := Mark.new()
	mark.time = time
	mark.cue = cue
	mark.is_placed = is_placed
	return mark


static func _make_step(action_id: StringName, actor_name: String, x: float, is_with_previous: bool) -> String:
	var cue := ScreenplayCue.new()
	cue.kind = ScreenplayCue.ACT
	cue.id = action_id
	cue.actor = actor_name
	cue.asked_x = x
	cue.is_with_previous = is_with_previous
	return ScreenplayWriter.write_cue(cue)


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
