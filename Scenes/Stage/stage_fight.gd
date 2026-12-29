class_name StageFight
extends RefCounted
## A run of blows, guards and dodges that follow one another in a script,
## performed as one fight instead of turn by turn: a counter starts while
## the first blow is still being recovered from, whoever is told to dodge or
## block right after a blow does it in time for that blow, and between
## blows the fighters stand on guard. StageTimeline asks it when each cue
## starts; StageView who takes part. Anything else a script says (a line, a
## pause, an exit) ends the fight.
## [codeblock]
## var fights := StageFight.find_all(screenplay.cues)
## cue.start = fights[cue].find_start(cue, not_before)
## fights[cue].note(cue, speed)
## [/codeblock]

## Seconds at a clip's own speed, from a blow until who took it, caught it
## on the guard or only watched it can begin something.
const REEL_SEC: float = 0.3
const BLOCKED_SEC: float = 0.1
const WATCH_SEC: float = 0.1
## How long a guard is seen before the next thing happens, and until the one
## who holds it strikes from it.
const GUARD_SEC: float = 0.15
const LEAVE_GUARD_SEC: float = 0.35
## The part of a dodge, a roll or a fall after which others go on.
const EVADED_SHARE: float = 0.4
const GUARDS: Array[StringName] = [&"act.block", &"act.parry", &"act.brace"]
## Ways out of a blow, and how long before it lands each has to begin.
const EVASIONS: Dictionary[StringName, float] = {&"act.dodge": 0.12, &"act.roll": 0.35}
const GUARD_LEAD_SEC: float = 0.3
## Ways to go down that belong to the blow before them.
const FALLS: Array[StringName] = [&"act.fall", &"act.die", &"act.faint", &"act.kneel", &"act.kneel_both", &"act.collapse"]
## May come between two blows without ending the fight.
const BRIDGES: Array[StringName] = [&"act.rage", &"act.gather", &"act.jump"]
const BRIDGE_KINDS: Array[StringName] = [ScreenplayCue.EFFECT, ScreenplayCue.SOUND, ScreenplayCue.MUSIC, ScreenplayCue.AMBIENCE, ScreenplayCue.CAMERA]
## Struck so hard that nothing else can be done meanwhile.
const HELPLESS: Array[StringName] = [&"act.knocked_back", &"act.wounded"]

var cues: Array[ScreenplayCue] = []
## Who strikes, guards or dodges, and whom each of them faces.
var fighters: Dictionary[String, String] = {}
## Fighters, and those who are only struck.
var company: Array[String] = []
## Its flourish is shown to the end.
var last_strike: ScreenplayCue

## When each one can begin something, and is back where a blow reaches them.
var _free: Dictionary[String, float] = {}
var _home: Dictionary[String, float] = {}
## When the last thing that happened has been seen, and has landed.
var _seen: float = 0.0
var _landed: float = 0.0


## The fights of a script, by every cue that belongs to one.
static func find_all(script: Array[ScreenplayCue]) -> Dictionary[ScreenplayCue, StageFight]:
	var found: Dictionary[ScreenplayCue, StageFight] = {}
	var fight := StageFight.new()
	# What belongs to the fight only if another blow follows.
	var pending: Array[ScreenplayCue] = []
	for cue: ScreenplayCue in script:
		if fight._takes(cue):
			fight.cues.append_array(pending)
			fight.cues.append(cue)
			pending.clear()
			fight._enlist(cue)
		elif is_bridge(cue):
			# Nothing but people opens a fight.
			if not is_aside(cue) or not (fight.cues.is_empty() and pending.is_empty()):
				pending.append(cue)
		else:
			fight._add_to(found)
			fight = StageFight.new()
			pending.clear()
	fight._add_to(found)
	return found


static func is_strike(cue: ScreenplayCue) -> bool:
	return cue.kind == ScreenplayCue.ACT and (StageActions.get_move(cue.id) == StageActions.Move.STRIKE or cue.id in [SideMoves.SWORD_WAVE, SideMoves.PALM, SideMoves.CHANT, &"act.skill"])


## Whether `cue` takes up nobody's body: all but actions, and a change of
## face, which goes with whatever its actor is doing.
static func is_aside(cue: ScreenplayCue) -> bool:
	return cue.kind != ScreenplayCue.ACT or cue.id == &"act.face"


static func is_bridge(cue: ScreenplayCue) -> bool:
	if cue.kind == ScreenplayCue.SAY or cue.kind == ScreenplayCue.NARRATE:
		# Shouted in the middle of it.
		return cue.is_with_previous
	if cue.kind != ScreenplayCue.ACT:
		return BRIDGE_KINDS.has(cue.kind)
	return is_aside(cue) or BRIDGES.has(cue.id) or (StageActions.get_move(cue.id) == StageActions.Move.GO and StageActions.ACTIONS[cue.id].has(StageActions.IS_RUN))


## Whether `cue`, done by `performer`, is how the target of `blow` escapes
## it: by a guard put up in time or by getting out of its way. A guard with
## a step of its own that another blow follows is meant for that one.
func is_defence(cue: ScreenplayCue, blow: ScreenplayCue, performer: ScreenplayActor) -> bool:
	if blow == null or not is_strike(blow) or blow.impacts.is_empty() or cue.kind != ScreenplayCue.ACT or cue.actor != blow.target or cue.actor == blow.actor:
		return false
	if EVASIONS.has(cue.id):
		return true
	return StageActions.is_guard(cue.id, performer) and (cue.is_with_previous or not _is_struck_next(cue))


## When a defence has to start to be in time for `blow`.
static func get_defence_start(cue: ScreenplayCue, blow: ScreenplayCue, speed: float) -> float:
	var lead: float = EVASIONS.get(cue.id, GUARD_LEAD_SEC)
	return blow.start + maxf(blow.impacts[0] - lead / speed, 0.0)


## Whether a defence, never begun before `earliest`, still helps. One given
## its moment by the script ("+0.4") keeps it.
static func is_in_time(cue: ScreenplayCue, blow: ScreenplayCue, speed: float, earliest: float) -> bool:
	if cue.delay > 0.0:
		return cue.start < blow.start + blow.impacts[0]
	return get_defence_start(cue, blow, speed) >= earliest


## Starts `cue` in time for `blow`, which misses or meets a guard. `home`:
## how long an evasion takes; blows after that are caught on the guard.
static func defend(cue: ScreenplayCue, blow: ScreenplayCue, speed: float, home: float) -> void:
	if cue.delay <= 0.0:
		cue.start = get_defence_start(cue, blow, speed)
	blow.is_blocked = true
	if EVASIONS.has(cue.id):
		blow.missed_until = cue.start + home - blow.start


## When `cue`, planned already, starts; never before `earliest`.
func find_start(cue: ScreenplayCue, earliest: float) -> float:
	if is_aside(cue):
		return maxf(earliest, _landed)
	var start := maxf(maxf(earliest, _seen), _free.get(cue.actor, 0.0))
	if is_strike(cue) and not cue.impacts.is_empty():
		start = maxf(start, _home.get(cue.target, 0.0) - cue.impacts[0])
	return start


## Whether the fight goes on after `cue`, a blow, so that its striker has to
## be back on guard instead of putting the weapon away.
func goes_on_after(cue: ScreenplayCue) -> bool:
	return is_strike(cue) and cue != last_strike and cue.asked_seconds <= 0.0


## Takes in when a planned `cue` starts and ends; `home`: seconds after which
## its actor is back in place, `ready`: after which it can act again.
func note(cue: ScreenplayCue, speed: float, home: float, ready: float) -> void:
	if is_aside(cue):
		if cue.kind == ScreenplayCue.CAMERA:
			_see(cue.get_end())
		return
	_cut_short(cue)
	var end := cue.get_end()
	if is_strike(cue):
		var last := cue.start + (cue.impacts[-1] if not cue.impacts.is_empty() else cue.seconds)
		_landed = last
		_see(last + WATCH_SEC / speed)
		_free[cue.actor] = cue.start + ready
		_home[cue.actor] = cue.start + home
		if cue.target != "":
			_hold(cue.target, last + (BLOCKED_SEC if cue.is_blocked else REEL_SEC) / speed)
	elif GUARDS.has(cue.id):
		_see(cue.start + GUARD_SEC / speed)
		_hold(cue.actor, cue.start + LEAVE_GUARD_SEC / speed)
	elif EVASIONS.has(cue.id):
		_see(cue.start + ready * EVADED_SHARE)
		_hold(cue.actor, cue.start + ready)
		_home[cue.actor] = cue.start + home
	elif StageActions.STRUCK.has(cue.id):
		_hold(cue.actor, end if HELPLESS.has(cue.id) else cue.start + REEL_SEC / speed)
		_see(cue.start + REEL_SEC / speed)
	elif FALLS.has(cue.id):
		_hold(cue.actor, end)
		_see(cue.start + cue.seconds * EVADED_SHARE)
	else:
		_hold(cue.actor, end)
		_home[cue.actor] = end
		_landed = end
		_see(end)


## Whether anyone gets out of a blow's way, and needs room for it.
func has_evasion() -> bool:
	return cues.any(func(cue: ScreenplayCue) -> bool: return cue.kind == ScreenplayCue.ACT and EVASIONS.has(cue.id))


func get_end() -> float:
	return cues.reduce(func(end: float, cue: ScreenplayCue) -> float: return maxf(end, cue.get_end()), 0.0)


# Whether `cue` is part of the fighting itself.
func _takes(cue: ScreenplayCue) -> bool:
	if cue.kind != ScreenplayCue.ACT:
		return false
	if FALLS.has(cue.id) and last_strike != null and last_strike.target == cue.actor:
		return true
	return is_strike(cue) or GUARDS.has(cue.id) or EVASIONS.has(cue.id) or StageActions.STRUCK.has(cue.id)


func _is_struck_next(cue: ScreenplayCue) -> bool:
	for next: ScreenplayCue in cues.slice(cues.find(cue) + 1):
		if not is_aside(next):
			return is_strike(next) and next.target == cue.actor
	return false


func _enlist(cue: ScreenplayCue) -> void:
	for person: String in [cue.actor, cue.target]:
		if person != "" and not company.has(person):
			company.append(person)
	var is_blow := is_strike(cue)
	if is_blow:
		last_strike = cue
	if is_blow or GUARDS.has(cue.id) or EVASIONS.has(cue.id):
		if fighters.get(cue.actor, "") == "":
			fighters[cue.actor] = cue.target if cue.target != cue.actor else ""
	# Who is struck looks at who does it.
	if is_blow and fighters.has(cue.target) and fighters[cue.target] == "":
		fighters[cue.target] = cue.actor


# A single act is no fight.
func _add_to(found: Dictionary[ScreenplayCue, StageFight]) -> void:
	if last_strike == null or cues.filter(func(cue: ScreenplayCue) -> bool: return not is_aside(cue)).size() < 2:
		return
	for name: String in fighters:
		if fighters[name] == "":
			for cue: ScreenplayCue in cues:
				if is_strike(cue) and cue.target == name:
					fighters[name] = cue.actor
					break
	for cue: ScreenplayCue in cues:
		found[cue] = self


# Whoever begins something new is done with what came before.
func _cut_short(cue: ScreenplayCue) -> void:
	for earlier: ScreenplayCue in cues:
		if earlier == cue:
			return
		if not is_aside(earlier) and earlier.actor == cue.actor and earlier.start < cue.start and earlier.get_end() > cue.start:
			earlier.seconds = cue.start - earlier.start


func _see(moment: float) -> void:
	_seen = maxf(_seen, moment)


func _hold(person: String, until: float) -> void:
	_free[person] = maxf(_free.get(person, 0.0), until)
