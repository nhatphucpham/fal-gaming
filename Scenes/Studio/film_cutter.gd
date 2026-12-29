class_name FilmCutter
extends RefCounted
## Writes into the script what a hand did on the timeline: a step put at
## another moment, made longer or taken out, a scene put elsewhere. Steps
## follow one another in a script, so a moment becomes a place in that order,
## "+1.5" after a step it comes with, or a pause before it. What came with a
## moved step comes along; everything else keeps its order.
## [codeblock]
## var drop := FilmCutter.find_drop(stage.timeline, cue, 12.5, 0.3)
## var line := FilmCutter.move(draft, stage.timeline, cue, drop)
## [/codeblock]

enum How {
	## Where it was.
	STAY,
	## In the order, before or after a group.
	BEFORE, AFTER,
	## While the group goes on.
	TOGETHER,
	## Where it is in the order, but later: after a pause.
	LATER,
	## The same, by the pause that is there already.
	RESET_WAIT,
}

## Kinds that take their turn; the others go along with one of these.
const TAKING_TURNS: Array[StringName] = [ScreenplayCue.SAY, ScreenplayCue.NARRATE, ScreenplayCue.ACT, ScreenplayCue.CARD, ScreenplayCue.WAIT]
const SPOKEN: Array[StringName] = [ScreenplayCue.SAY, ScreenplayCue.NARRATE]
const MOMENT_SEC: float = 0.05
const MIN_SEC: float = 0.1


## A step and all that starts by its beginning.
class Group:
	extends RefCounted
	var cues: Array[ScreenplayCue] = []
	var start: float
	var end: float

	func is_scene() -> bool:
		return cues[0].kind == ScreenplayCue.SCENE


## Where a step held over the timeline would go.
class Drop:
	extends RefCounted
	var how: How = How.STAY
	## When it would start, by the plan as it is before the change.
	var time: float
	var group: Group


## The step and what comes with it: what moves when it is moved.
static func get_party(plan: StageTimeline, cue: ScreenplayCue) -> Array[ScreenplayCue]:
	for group: Group in _list_groups(plan):
		if group.cues[0] == cue:
			return group.cues
	return [cue]


## Where `cue` goes when its beginning is let go at `time`. Within `snap_sec`
## of where something begins, ends or strikes, it is taken to be meant.
static func find_drop(plan: StageTimeline, cue: ScreenplayCue, time: float, snap_sec: float) -> Drop:
	var party := get_party(plan, cue)
	var drop := Drop.new()
	drop.time = clampf(time, plan.intro_seconds, plan.story_end)
	var at: Group
	var next: Group
	var before_own: Group
	var after_own: Group
	for group: Group in _list_groups(plan, party):
		if group.start <= drop.time:
			at = group
		elif next == null:
			next = group
		if group.cues[0].line_number < cue.line_number:
			before_own = group
		elif after_own == null:
			after_own = group
	if absf(drop.time - cue.start) < MOMENT_SEC:
		drop.time = cue.start
		return drop
	if at == null:
		drop.group = next
		if next != null:
			drop.how = How.BEFORE
			drop.time = next.start
		return drop
	drop.group = at
	if not TAKING_TURNS.has(cue.kind):
		drop.how = How.TOGETHER
		drop.time = _snap(plan, party, drop.time, at.start, snap_sec)
		if drop.time < at.start or next != null and drop.time >= next.start:
			drop.group = next if next != null and drop.time >= next.start else at
			drop.time = maxf(drop.time, drop.group.start)
		return drop
	var is_own_turn := not cue.is_with_previous and at == before_own
	if is_own_turn and at.cues.size() == 1 and at.cues[0].kind == ScreenplayCue.WAIT and drop.time > at.start + maxf(snap_sec, MIN_SEC):
		drop.how = How.RESET_WAIT
		drop.time = at.start + minf(drop.time - at.start, ScreenplayParser.MAX_WAIT_SEC)
		return drop
	if drop.time >= at.end - snap_sec:
		drop.how = How.AFTER
		if is_own_turn:
			# Its own place again, or some time after it.
			drop.how = How.LATER if drop.time > cue.start + maxf(snap_sec, MIN_SEC) else How.STAY
			drop.time = drop.time if drop.how == How.LATER else cue.start
			if drop.how == How.LATER and plan.fights.has(cue) and plan.fights.has(at.cues[-1]) and plan.fights[cue] == plan.fights[at.cues[-1]]:
				# A pause would end the fight.
				drop.how = How.TOGETHER
		else:
			drop.time = at.end
		return drop
	if at.is_scene() and drop.time < at.start + at.cues[0].seconds:
		drop.how = How.AFTER
		drop.time = at.end
	elif cue.kind == ScreenplayCue.WAIT or _is_in_the_way(at, cue, drop.time):
		# Its turn is before or after, whichever is nearer.
		var is_before := drop.time < (at.start + at.end) / 2.0 and not at.is_scene()
		drop.how = How.BEFORE if is_before else How.AFTER
		drop.time = at.start if is_before else at.end
	else:
		drop.how = How.TOGETHER
		drop.time = maxf(at.start, _snap(plan, party, drop.time, at.start, snap_sec))
	if is_own_turn and drop.how == How.AFTER or cue.line_number > 0 and not cue.is_with_previous and at == after_own and drop.how == How.BEFORE:
		drop.how = How.STAY
		drop.time = cue.start
	return drop


## Writes a drop. Returns the line (from 0) the step is on now, or -1 when
## nothing changed. `followed`: another line to be told about instead.
static func move(draft: ScreenplayDraft, plan: StageTimeline, cue: ScreenplayCue, drop: Drop, followed: int = -1) -> int:
	var line := cue.line_number - 1
	followed = followed if followed >= 0 else line
	match drop.how:
		How.STAY:
			return -1
		How.LATER:
			return _write(draft, [], {line: [[_make_wait(drop.time - _find_end_before(plan, cue)), -1]]}, {}, followed)
		How.RESET_WAIT:
			var wait := drop.group.cues[0].line_number - 1
			return _write(draft, [], {}, {wait: _make_wait(drop.time - drop.group.start)}, followed)
	var party := get_party(plan, cue)
	var marks := _close_gap(draft, plan, party)
	var taken: Array[int] = []
	for member: ScreenplayCue in party:
		taken.append(member.line_number - 1)
	if drop.how == How.TOGETHER:
		return _write_together(draft, drop, party, taken, marks, followed)
	var texts: Array[Array] = []
	for own: int in taken:
		texts.append([ScreenplayParser.strip_mark(draft.lines[own]) if own == line else draft.lines[own], own])
	# Before a line; after the last one, before the line below it.
	var at := drop.group.cues[0].line_number - 1 if drop.how == How.BEFORE else drop.group.cues[-1].line_number
	return _write(draft, taken, {at: texts}, marks, followed)


## A step that is not in the script yet, with the time it would take, to be
## held over the timeline; null when `text` is no step of this film.
static func plan_new(source: String, text: String) -> ScreenplayCue:
	var play := ScreenplayParser.parse("%s\n%s" % [source, ScreenplayParser.strip_mark(text)])
	if not play.is_valid():
		return null
	var cue: ScreenplayCue = StageTimeline.new(play, func(_cue: ScreenplayCue) -> float: return 0.0).cues[-1]
	if cue.line_number <= source.split("\n").size() or cue.kind == ScreenplayCue.SCENE:
		return null
	# Nowhere yet.
	cue.line_number = 0
	cue.start = -INF
	return cue


## Writes a new step, `cue` of plan_new(), where it was dropped. Returns its
## line.
static func insert(draft: ScreenplayDraft, text: String, cue: ScreenplayCue, drop: Drop) -> int:
	text = ScreenplayParser.strip_mark(text)
	if drop.how == How.TOGETHER:
		return _write_together(draft, drop, [cue], [], {}, -1, text)
	var at := draft.lines.size()
	if drop.group != null:
		at = drop.group.cues[0].line_number - 1 if drop.how == How.BEFORE else drop.group.cues[-1].line_number
	return _write(draft, [], {at: [[text, -1]]}, {}, -1)


## Whether the script can say how long a step takes.
static func can_resize(cue: ScreenplayCue) -> bool:
	match cue.kind:
		ScreenplayCue.WAIT, ScreenplayCue.EFFECT:
			return true
		ScreenplayCue.ACT:
			return cue.id != &"act.stand" and cue.id != &"act.skill" and not (_is_blow_after_a_walk(cue))
	return false


## Makes a step take `seconds`, or as near to it as it can. Returns its line,
## or -1 when nothing changed.
static func resize(draft: ScreenplayDraft, cue: ScreenplayCue, seconds: float) -> int:
	if not can_resize(cue):
		return -1
	var line := cue.line_number - 1
	var changed := draft.get_cue(line)
	if changed == null:
		return -1
	# Of a walk only the way there is given its time.
	var rest := cue.seconds - cue.move_seconds if cue.kind == ScreenplayCue.ACT and cue.move_seconds > 0.0 else 0.0
	changed.asked_seconds = clampf(roundf((seconds - rest) * 10.0) / 10.0, MIN_SEC, ScreenplayParser.MAX_WAIT_SEC)
	var text := ScreenplayWriter.write_cue(changed, draft.lines[line])
	draft.read_again()
	var now := _write(draft, [], {}, {line: text}, line) if text != draft.lines[line].strip_edges() else -1
	if now >= 0 and absf(_plan_seconds(draft, line) - cue.seconds) < MOMENT_SEC:
		# It cannot be that short.
		draft.undo()
		return -1
	return now


## Ends music or the sound of a place at `time`, with "Nhạc: tắt" or by moving
## the one that is there. The next of its kind ends it at the latest. Returns
## the loop's line, or -1 when nothing changed.
static func end_loop(draft: ScreenplayDraft, plan: StageTimeline, loop: ScreenplayCue, time: float) -> int:
	var next: ScreenplayCue
	for cue: ScreenplayCue in plan.cues.slice(plan.cues.find(loop) + 1):
		if cue.kind == loop.kind:
			next = cue
			break
	time = maxf(time, loop.start + MIN_SEC)
	var is_off := next != null and next.id == &""
	if next != null and not is_off and time >= next.start - MIN_SEC:
		return -1
	if is_off:
		if time >= plan.story_end - StageTimeline.END_SEC:
			return remove(draft, plan, next, loop.line_number - 1)
		return move(draft, plan, next, find_drop(plan, next, time, 0.0), loop.line_number - 1)
	if time >= plan.story_end - StageTimeline.END_SEC:
		return -1
	var off := ScreenplayCue.new()
	off.kind = loop.kind
	# Nowhere yet.
	off.start = -INF
	return _write_together(draft, find_drop(plan, off, time, 0.0), [off], [], {}, loop.line_number - 1, "%s: tắt" % ScreenplayWriter.LEADS[loop.kind])


## Takes a step out; what came with it stays. Returns where the line
## `followed` is now.
static func remove(draft: ScreenplayDraft, plan: StageTimeline, cue: ScreenplayCue, followed: int = -1) -> int:
	return _write(draft, [cue.line_number - 1], {}, _close_gap(draft, plan, [cue]), followed)


# --- Groups ---

# Without the cues of `except`.
static func _list_groups(plan: StageTimeline, except: Array[ScreenplayCue] = []) -> Array[Group]:
	var groups: Array[Group] = []
	for cue: ScreenplayCue in plan.cues:
		var is_member := cue.is_with_previous or plan.answers.has(cue)
		if except.has(cue):
			continue
		if groups.is_empty() or not is_member or cue.kind == ScreenplayCue.SCENE:
			var group := Group.new()
			group.start = cue.start
			group.end = cue.get_end()
			groups.append(group)
		groups[-1].cues.append(cue)
		groups[-1].end = maxf(groups[-1].end, cue.get_end())
	return groups


# Two voices at once, or one body doing two things.
static func _is_in_the_way(group: Group, cue: ScreenplayCue, time: float) -> bool:
	return group.cues.any(func(other: ScreenplayCue) -> bool:
		if other.start >= time + cue.seconds or other.get_end() <= time:
			return false
		return SPOKEN.has(cue.kind) and SPOKEN.has(other.kind) or not StageFight.is_aside(cue) and not StageFight.is_aside(other) and other.actor == cue.actor)


# The nearest moment something begins, ends or strikes, or `time` itself, in
# round numbers after `from`.
static func _snap(plan: StageTimeline, except: Array[ScreenplayCue], time: float, from: float, snap_sec: float) -> float:
	var found := from + roundf((time - from) / MOMENT_SEC) * MOMENT_SEC
	var nearest := snap_sec
	for cue: ScreenplayCue in plan.cues:
		if except.has(cue):
			continue
		var moments: Array[float] = [cue.start, cue.get_end()]
		for impact: float in cue.impacts:
			moments.append(cue.start + impact)
		for moment: float in moments:
			if absf(moment - time) < nearest:
				nearest = absf(moment - time)
				found = moment
	return found


static func _find_end_before(plan: StageTimeline, cue: ScreenplayCue) -> float:
	var end := 0.0
	for before: ScreenplayCue in plan.cues.slice(0, plan.cues.find(cue)):
		end = maxf(end, before.get_end())
	return end


# A blow is struck on arrival: its time is its own.
static func _is_blow_after_a_walk(cue: ScreenplayCue) -> bool:
	return cue.move_seconds > 0.0 and StageActions.get_move(cue.id) == StageActions.Move.STRIKE


# --- Lines ---

# The lines left behind by `gone`, by number, so that they stay at their
# moment: the first of a group left without its head starts it.
static func _close_gap(draft: ScreenplayDraft, plan: StageTimeline, gone: Array[ScreenplayCue]) -> Dictionary[int, String]:
	var changed: Dictionary[int, String] = {}
	for group: Group in _list_groups(plan):
		if not group.cues.any(func(cue: ScreenplayCue) -> bool: return gone.has(cue)):
			continue
		var previous: ScreenplayCue
		var is_after := false
		for cue: ScreenplayCue in group.cues:
			if gone.has(cue):
				is_after = true
				continue
			if is_after and cue.is_with_previous:
				var line := cue.line_number - 1
				changed[line] = _mark(draft.lines[line], cue.start - previous.start if previous != null else NAN)
			previous = cue
			is_after = false
	return changed


# The party goes in among the group, each by its moment, and all get their
# "+" anew. Answers to a blow are told their moment by it. `new_text`: the
# line of a step that had none.
static func _write_together(draft: ScreenplayDraft, drop: Drop, party: Array[ScreenplayCue], taken: Array[int], marks: Dictionary[int, String], followed: int, new_text: String = "") -> int:
	var moments: Dictionary[ScreenplayCue, float] = {}
	for cue: ScreenplayCue in drop.group.cues:
		moments[cue] = cue.start
	for cue: ScreenplayCue in party:
		moments[cue] = drop.time + (cue.start - party[0].start if cue != party[0] else 0.0)
	var order: Array[ScreenplayCue] = drop.group.cues.duplicate()
	for cue: ScreenplayCue in party:
		var at := order.size()
		while at > 1 and moments[order[at - 1]] > moments[cue] + 0.001:
			at -= 1
		order.insert(at, cue)
	var added: Dictionary[int, Array] = {}
	var below := drop.group.cues[0].line_number
	for index: int in range(1, order.size()):
		var cue := order[index]
		var line := cue.line_number - 1
		var text := draft.lines[line] if line >= 0 else new_text
		if cue.is_with_previous or party[0] == cue or not _is_right_after_blow(order, index):
			var delay := snappedf(moments[cue] - moments[order[index - 1]], 0.01)
			if not cue.is_with_previous or absf(delay - cue.delay) >= 0.01:
				text = _mark(text, delay)
			# So that what is rounded away does not add up.
			moments[cue] = moments[order[index - 1]] + delay
		if party.has(cue):
			added.get_or_add(below, []).append([text, line])
			continue
		below = line + 1
		if text != draft.lines[line]:
			marks[line] = text
	return _write(draft, taken, added, marks, followed)


# Whether an answer still follows the blow it answers.
static func _is_right_after_blow(order: Array[ScreenplayCue], index: int) -> bool:
	for before: int in range(index - 1, -1, -1):
		if not StageFight.is_aside(order[before]):
			return order[before].target == order[index].actor and not order[before].impacts.is_empty()
	return false


static func _make_wait(seconds: float) -> String:
	return "Chờ: %s" % String.num(clampf(seconds, MIN_SEC, ScreenplayParser.MAX_WAIT_SEC), 1).trim_suffix(".0")


static func _plan_seconds(draft: ScreenplayDraft, line: int) -> float:
	StageTimeline.new(draft.play, func(_cue: ScreenplayCue) -> float: return 0.0)
	return draft.get_cue(line).seconds


# NAN: it starts by itself.
static func _mark(line: String, delay: float) -> String:
	return (ScreenplayParser.make_mark(delay) if not is_nan(delay) else "") + ScreenplayParser.strip_mark(line)


# Lines taken out, put in before a line and changed, in one step to undo.
# What is put in is [text, line it was on or -1]. Returns where the line
# `followed` is now, -1 when nothing changed.
static func _write(draft: ScreenplayDraft, taken: Array[int], added: Dictionary[int, Array], changed: Dictionary[int, String], followed: int) -> int:
	var out: PackedStringArray = []
	var found := -1
	for line: int in draft.lines.size() + 1:
		for entry: Array in added.get(line, []):
			if entry[1] == followed:
				found = out.size()
			out.append(entry[0])
		if line == draft.lines.size() or taken.has(line):
			continue
		if line == followed:
			found = out.size()
		out.append(changed.get(line, draft.lines[line]))
	var text := "\n".join(out)
	if text == draft.get_text():
		return -1
	draft.replace_text(text)
	return found
