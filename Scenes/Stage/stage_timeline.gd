class_name StageTimeline
extends RefCounted
## Plans a Screenplay: when each cue starts, how long it lasts and where
## the actors stand, before anything plays. Cues follow one another unless
## they start "with the previous one". Lengths of spoken lines come from
## the voice when there is one, else from the length of the text. Blows that
## follow one another overlap instead: see StageFight. Stage units are figure units: a figure is about 60 tall, x 0 is the middle.
## [codeblock]
## var plan := StageTimeline.new(screenplay, func(cue): return 0.0)
## print(plan.total_seconds)
## [/codeblock]

const SPOTS: Dictionary[StringName, float] = {
	&"spot.far_left": -72.0, &"spot.left": -40.0, &"spot.center": 0.0, &"spot.right": 40.0, &"spot.far_right": 72.0,
}
## Where to stand when the wanted spot is taken, in order of taste.
const SPARE_SPOTS: Array[float] = [40.0, -40.0, 72.0, -72.0, 0.0, 104.0, -104.0]
## Out of every frame's sight.
const WING_X: float = 165.0
const MIN_GAP: float = 27.0
## How far a blow throws someone, and what stops them.
const THROWN: float = 46.0
const THROWN_EDGE: float = 118.0
## A person may stand this much nearer to an animal than its nose reaches.
const ELBOW_SHARE: float = 0.75
## Between two things to climb.
const CLIMBED_ROOM: float = 62.0
const CHARS_PER_SEC: float = 13.0
const LINE_PAUSE_SEC: float = 0.35
const SCENE_SEC: float = 0.7
const CARD_SEC: float = 2.4
const EFFECT_SEC: float = 0.7
## A mark on a face is simply there.
const MARK_SEC: float = 0.3
const END_SEC: float = 1.2


## An actor put on stage without walking in.
class Placement:
	extends RefCounted
	var actor: String
	var x: float
	## The middle of the stage by then.
	var origin_x: float
	var time: float
	## How many scenes have begun by then: a scene may begin at the very
	## moment the one before ends, and clears the stage.
	var scene: int
	## What brought them: "đứng sẵn", or the first thing they do or suffer.
	var cue: ScreenplayCue


var cues: Array[ScreenplayCue] = []
var placements: Array[Placement] = []
## Steps that take their moment from the blow before them, being struck by it
## or getting out of its way, and that blow.
var answers: Dictionary[ScreenplayCue, ScreenplayCue] = {}
## The fights by each of their cues.
var fights: Dictionary[ScreenplayCue, StageFight] = {}
var total_seconds: float = 0.0
## Until when the intro goes on, and when the outro begins: at 0 and at
## total_seconds in a film without them.
var intro_seconds: float = 0.0
var story_end: float = 0.0

var _play: Screenplay
var _voice_seconds: Callable
var _x: Dictionary[String, float] = {}
var _guards: Dictionary[String, bool] = {}
## The things to climb that stand on the stage: [prop id, x].
var _climbed: Array[Array] = []
## Who sits on top of one, by the cue that took them there.
var _perched: Dictionary[String, ScreenplayCue] = {}
var _seats := StageSeats.new()
## Who is on whose back, and the way that one last went.
var _borne: Dictionary[String, String] = {}
var _ways: Dictionary[String, float] = {}
## Where the things are that are not in anybody's hands, by id.
var _things: Dictionary[StringName, float] = {}
var _mounts: ScreenplayMounts
var _nameless: Dictionary[String, ScreenplayActor] = {}
var _saddled: Dictionary[String, bool] = {}
## Who has been on stage since the scene began, also when gone again.
var _seen: Dictionary[String, bool] = {}
## Where the middle of the stage has been taken to by long walks, and when
## the last of them began.
var _origin: float = 0.0
var _travel_start: float = -1.0
## The scenes with such a walk.
var _travelled: Dictionary[int, bool] = {}
var _scene_start: float = 0.0
var _scene_count: int = 0


## `voice_seconds` is func(cue: ScreenplayCue) -> float: the length of the
## cue's voice, 0 when it has none.
func _init(screenplay: Screenplay, voice_seconds: Callable) -> void:
	_play = screenplay
	_mounts = ScreenplayMounts.new(screenplay.cast)
	_voice_seconds = voice_seconds
	cues = screenplay.cues
	for cue: ScreenplayCue in cues:
		cue.clear_plan()
	fights = StageFight.find_all(cues)
	intro_seconds = StageClip.get_seconds(screenplay.intro_id)
	var cursor := intro_seconds
	var previous_start := intro_seconds
	var previous: ScreenplayCue = null
	# Until when nothing new begins, for the eye to take in what was done.
	var rested := 0.0
	for cue: ScreenplayCue in cues:
		if cue.kind == ScreenplayCue.WAIT:
			# The writer says how long.
			rested = 0.0
		elif not cue.is_with_previous:
			cursor = maxf(cursor, rested)
		cue.start = previous_start + cue.delay if cue.is_with_previous else cursor
		if _is_answer(cue, previous):
			previous.answer_id = cue.id
			answers[cue] = previous
			cue.start = previous.start + previous.impacts[-1]
		_plan(cue)
		cue.origin_x = _origin
		var fight: StageFight = fights.get(cue)
		if fight != null:
			_fit_into(fight, cue, previous, previous_start)
		if not StageFight.is_aside(cue) or fight == null and not cue.is_with_previous:
			# A sound that comes with a blow does not part it from its answer.
			previous = cue
		previous_start = cue.start
		if fight == null or cue == fight.cues[-1]:
			# Whatever was broken off in a fight ends earlier than planned.
			cursor = maxf(cursor, cue.get_end() if fight == null else fight.get_end())
			if cue.kind == ScreenplayCue.ACT and cue.seconds > 0.0 and not cue.goes_on:
				rested = maxf(rested, (cue.get_end() if fight == null else cursor) + screenplay.get_rest_sec())
	_find_last_moves()
	placements.sort_custom(func(a: Placement, b: Placement) -> bool: return a.time < b.time if a.scene == b.scene else a.scene < b.scene)
	story_end = cursor + END_SEC
	total_seconds = story_end + StageClip.get_seconds(screenplay.outro_id)


# Lets a planned cue of a fight start as early as the others allow.
func _fit_into(fight: StageFight, cue: ScreenplayCue, previous: ScreenplayCue, previous_start: float) -> void:
	var speed := _play.get_move_speed()
	var move: SideMoves.Move = null
	if cue.kind == ScreenplayCue.ACT:
		move = StageActions.find_move(cue.id, _mounts.get_actor(cue.actor))
	var home := cue.move_seconds + move.home_sec / speed if move != null else cue.seconds
	var ready := cue.move_seconds + move.guard_sec / speed if move != null else cue.seconds
	# Steps start in the order of the script: after an effect of the blow it
	# is too late for a defence.
	if move != null and fight.is_defence(cue, previous, _mounts.get_actor(cue.actor)) and StageFight.is_in_time(cue, previous, speed, previous_start):
		StageFight.defend(cue, previous, speed, home)
		if cue.delay <= 0.0:
			answers[cue] = previous
	elif cue != fight.cues[0] and not cue.is_with_previous and not _is_answer(cue, previous):
		cue.start = fight.find_start(cue, previous_start)
	if cue.asked_seconds > 0.0:
		home = cue.seconds
		ready = cue.seconds
	elif move != null and fight.goes_on_after(cue) and not BeastCasting.fits(_mounts.get_actor(cue.actor)):
		# No step back, no putting the weapon away: on guard at once.
		cue.guard_sec = ready
		cue.seconds = home
		cue.rest_x = cue.to_x
		_x[cue.actor] = cue.to_x
	fight.note(cue, speed, home, home if StageFight.is_strike(cue) else ready)


# Who is hit and then said to be struck is struck by that blow, at that
# moment, unless the script gives the moment.
static func _is_answer(cue: ScreenplayCue, blow: ScreenplayCue) -> bool:
	return blow != null and cue.delay <= 0.0 and cue.kind == ScreenplayCue.ACT and blow.kind == ScreenplayCue.ACT and not blow.impacts.is_empty() \
			and cue.actor == blow.target and StageActions.STRUCK.has(cue.id)


## The finished video shown at `time`; empty while the story is told.
func find_clip(time: float) -> StringName:
	if time < intro_seconds:
		return _play.intro_id
	return _play.outro_id if time >= story_end and total_seconds > story_end else &""


## When the video shown at `time` begins.
func get_clip_start(time: float) -> float:
	return 0.0 if time < intro_seconds else story_end


## Whether somebody goes along the road in a scene, counted from 1.
func is_travelled(scene: int) -> bool:
	return _travelled.has(scene)


## Where the middle of the stage is at `time`, by then or on the way there.
func get_origin(time: float) -> float:
	var origin := 0.0
	for cue: ScreenplayCue in cues:
		if cue.start > time:
			break
		var is_on_the_way := cue.kind == ScreenplayCue.ACT and StageActions.get_move(cue.id) == StageActions.Move.TRAVEL and time < cue.start + cue.move_seconds
		origin = lerpf(origin, cue.origin_x, (time - cue.start) / cue.move_seconds) if is_on_the_way else cue.origin_x
	return origin


## As its line has it; also the horses that no line speaks of.
func get_actor(actor_name: String) -> ScreenplayActor:
	return _play.cast.get(actor_name, _nameless.get(actor_name))


## Whether somebody gets on that horse or down from it: it wears a saddle.
func is_saddled(actor_name: String) -> bool:
	return _saddled.has(actor_name)


func _plan(cue: ScreenplayCue) -> void:
	var asked := cue.asked_seconds
	match cue.kind:
		ScreenplayCue.SAY, ScreenplayCue.NARRATE:
			if cue.actor != "":
				_ensure_on_stage(cue)
			cue.seconds = _line_seconds(cue)
		ScreenplayCue.ACT:
			_ensure_target(cue)
			_plan_action(cue)
		ScreenplayCue.SCENE:
			_x.clear()
			_guards.clear()
			_climbed.clear()
			_perched.clear()
			_seats.clear()
			_things.clear()
			_borne.clear()
			_ways.clear()
			_mounts.open_scene()
			_seen.clear()
			_origin = 0.0
			_travel_start = -1.0
			_scene_start = cue.start
			_scene_count += 1
			cue.seconds = SCENE_SEC
		ScreenplayCue.CARD:
			cue.seconds = asked if asked > 0.0 else CARD_SEC
		ScreenplayCue.EFFECT when StageDisasters.has(cue.id):
			cue.seconds = StageDisasters.get_cue_sec(cue.id, asked)
		ScreenplayCue.EFFECT:
			_ensure_target(cue)
			cue.seconds = asked if asked > 0.0 else StageEffects.get_cue_sec(cue.id, MARK_SEC if ScreenplayVocabulary.is_mark(cue.id) else EFFECT_SEC)
		ScreenplayCue.CAMERA:
			_ensure_target(cue)
			cue.seconds = maxf(asked, 0.0)
		ScreenplayCue.PROP:
			_ensure_target(cue)
			_note_prop(cue)
		ScreenplayCue.WAIT:
			cue.seconds = asked


func _line_seconds(cue: ScreenplayCue) -> float:
	var spoken: float = _voice_seconds.call(cue)
	if spoken <= 0.0:
		spoken = 0.5 + VoiceService.display_text(cue.text).length() / CHARS_PER_SEC
	return spoken + LINE_PAUSE_SEC


func _plan_action(cue: ScreenplayCue) -> void:
	var move := StageActions.get_move(cue.id)
	var action: Dictionary = StageActions.ACTIONS[cue.id]
	if cue.id == &"act.stand":
		_put_on_stage(cue.actor, cue)
		return
	var performer := _mounts.get_actor(cue.actor)
	cue.is_sprinting = action.get(StageActions.IS_SPRINT, false)
	cue.is_skipping = action.get(StageActions.IS_SKIP, false)
	cue.gait_id = action.get(StageActions.GAIT, &"")
	_seen[cue.actor] = _seen.has(cue.actor) or move == StageActions.Move.ENTER or cue.id == &"act.climb_out"
	if move == StageActions.Move.ENTER:
		_plan_entrance(cue)
	elif cue.id == &"act.climb_out":
		_plan_climb(cue)
	else:
		_ensure_on_stage(cue)
		cue.from_x = _x[cue.actor]
		cue.to_x = cue.from_x
		match move:
			StageActions.Move.EXIT:
				var to_left := _is_left(cue.spot_id) or (cue.spot_id == &"" and cue.from_x < _origin)
				cue.to_x = _origin + (-WING_X if to_left else WING_X)
			StageActions.Move.GO:
				if not is_nan(cue.asked_x):
					cue.to_x = _origin + cue.asked_x
				else:
					cue.to_x = _x_beside(cue, _get_talk_gap(cue)) if cue.target != "" else _free_x(_get_goal(cue), cue.actor)
			StageActions.Move.STRIKE:
				if not is_nan(cue.asked_x):
					cue.to_x = _origin + cue.asked_x
				elif cue.target != "" and not StageActions.is_ranged(cue.id, performer):
					cue.to_x = _x_beside(cue, StageActions.get_strike_gap(cue.id, performer, _mounts.get_actor(cue.target)))
			StageActions.Move.REACH:
				_plan_reach(cue, performer)
			StageActions.Move.THROWN:
				cue.to_x = _origin + cue.asked_x if not is_nan(cue.asked_x) else _get_thrown_x(cue)
			StageActions.Move.DRAGGED:
				cue.to_x = _origin + cue.asked_x if not is_nan(cue.asked_x) else (_x_beside(cue, _get_talk_gap(cue)) if cue.target != "" else _get_thrown_x(cue))
			StageActions.Move.TRAVEL:
				_plan_travel(cue)
			StageActions.Move.CLIMB when StageClimbs.find(cue.id) == null:
				_plan_ride(cue)
			StageActions.Move.CLIMB:
				_plan_climb(cue)
			_ when StageSeats.wants(cue.id):
				cue.to_x = _seats.plan(cue, cue.from_x, performer, _find_company(cue))
	cue.is_running = action.get(StageActions.IS_RUN, false) or move == StageActions.Move.STRIKE
	if not move in [StageActions.Move.THROWN, StageActions.Move.TRAVEL, StageActions.Move.DRAGGED]:
		cue.move_seconds = StageActions.get_travel_sec(absf(cue.to_x - cue.from_x), performer, cue)
		if cue.asked_seconds > 0.0 and cue.move_seconds > 0.0 and not move in [StageActions.Move.STRIKE, StageActions.Move.REACH]:
			cue.move_seconds = cue.asked_seconds
	_plan_blows(cue)
	cue.rest_x = cue.to_x
	var climb := StageClimbs.find(cue.id)
	if climb != null:
		cue.rest_x = climb.get_end(cue.climbed_id, cue.climbed_x, _get_climb_way(cue), performer)
	if BeastCasting.fits(performer):
		cue.rest_x = _get_leap_end(cue, performer)
	elif move == StageActions.Move.STRIKE and cue.to_x != cue.from_x and is_nan(cue.asked_x):
		# A step back after the blow, so blades and faces do not overlap.
		cue.rest_x = _x[cue.target] + signf(cue.to_x - _x[cue.target]) * maxf(_get_talk_gap(cue), absf(cue.to_x - _x[cue.target]))
	_x[cue.actor] = cue.rest_x
	_plan_load(cue, move)
	if cue.seat_way == 0.0 and (cue.rest_x != cue.from_x or cue.id == &"act.rise" or StageSeats.wants(cue.id)):
		_seats.leave(cue.actor)
	_plan_way_down(cue)
	if cue.id == &"act.dismount":
		_x[cue.horse_name] = cue.rest_x
	if StageActions.is_leaving(cue.id):
		_x.erase(cue.actor)
	_guards[cue.actor] = StageActions.is_guard(cue.id, _mounts.get_actor(cue.actor))


# Within a hand's reach of whom it is done with, of the thing named, or of the
# place asked for.
func _plan_reach(cue: ScreenplayCue, performer: ScreenplayActor) -> void:
	if cue.target != "" and cue.target != cue.actor:
		cue.to_x = _x_beside(cue, StageDeeds.get_gap_between(cue.id, performer, _mounts.get_actor(cue.target)))
		return
	var thing_x: float = _things.get(cue.prop_id, NAN) if StageDeeds.takes_prop(cue.id) else NAN
	if not is_nan(cue.asked_x):
		cue.to_x = _origin + cue.asked_x
	elif not is_nan(thing_x):
		const NEAR_ENOUGH: float = 5.0
		var gap := StageDeeds.get_gap(cue.id, performer)
		var side := signf(cue.from_x - thing_x) if cue.from_x != thing_x else -1.0
		if absf(absf(cue.from_x - thing_x) - gap) > NEAR_ENOUGH:
			cue.to_x = thing_x + side * gap
	elif cue.spot_id != &"":
		cue.to_x = _origin + SPOTS.get(cue.spot_id, 0.0)
	cue.deed_x = thing_x


# To the horse and onto it, or down beside it: from then on the two are one,
# or two again.
func _plan_ride(cue: ScreenplayCue) -> void:
	if cue.id == &"act.dismount":
		cue.horse_name = _mounts.dismount(cue.actor)
		_seen[cue.horse_name] = true
	else:
		cue.horse_name = _mounts.mount(cue.actor, cue.target)
		_put_on_stage(cue.horse_name, cue)
		cue.to_x = _x[cue.horse_name]
		_x.erase(cue.horse_name)
	cue.becomes = _mounts.get_actor(cue.actor)
	_saddled[cue.horse_name] = true
	if not _play.cast.has(cue.horse_name):
		_nameless[cue.horse_name] = _mounts.get_actor(cue.horse_name)


# Who is on somebody's back is where that one is.
func _plan_load(cue: ScreenplayCue, move: StageActions.Move) -> void:
	const BEHIND: float = 15.0
	if cue.rest_x != cue.from_x:
		_ways[cue.actor] = signf(cue.rest_x - cue.from_x)
	if _borne.has(cue.actor) and move != StageActions.Move.NONE:
		_borne.erase(cue.actor)
	if cue.id == &"act.carry_back" or cue.id == &"act.carrying":
		if cue.target == "" or cue.target == cue.actor:
			return
		if cue.id == &"act.carry_back":
			_ways[cue.actor] = signf(cue.to_x - _x[cue.target])
		_borne[cue.target] = cue.actor
	elif cue.id == &"act.set_down":
		if _borne.has(cue.actor):
			cue.target = cue.actor
			cue.actor = _borne[cue.target]
		else:
			var borne: Variant = _borne.find_key(cue.actor)
			cue.target = borne if borne != null else ""
		_borne.erase(cue.target)
		if cue.target != "":
			cue.deed_x = _x[cue.actor] - _ways.get(cue.actor, 1.0) * BEHIND * StagePuppet.get_own_scale(_mounts.get_actor(cue.target))
			_x[cue.target] = cue.deed_x
		return
	for rider: String in _borne.keys():
		if _borne[rider] != cue.actor:
			continue
		_x[rider] = cue.rest_x
		if move == StageActions.Move.EXIT or cue.id == &"act.vanish":
			_x.erase(rider)
			_borne.erase(rider)


# Up to the nearest such thing; when there is none, one has been standing
# there since the scene began.
func _plan_climb(cue: ScreenplayCue) -> void:
	const AHEAD: float = 44.0
	const EDGE: float = 100.0
	var climb := StageClimbs.find(cue.id)
	var performer := _mounts.get_actor(cue.actor)
	var from: float = _x.get(cue.actor, _origin)
	var found: Array = []
	for thing: Array in _climbed:
		var fits: bool = thing[0] == cue.prop_id if cue.prop_id != &"" else PropCatalog.get_row(thing[0]).climb_id == climb.climb_id
		var goal := _origin + cue.asked_x if not is_nan(cue.asked_x) else (_origin + SPOTS[cue.spot_id] if cue.spot_id != &"" else from)
		if fits and (found.is_empty() or absf(thing[1] - goal) < absf(found[1] - goal)):
			found = thing
	if found.is_empty():
		var x: float = _origin + SPOTS.get(cue.spot_id, 0.0)
		if not is_nan(cue.asked_x):
			x = _origin + cue.asked_x
		elif cue.spot_id == &"" and absf(from - _origin) < AHEAD and _x.has(cue.actor):
			x = clampf(from + (AHEAD if from <= _origin or climb.way > 0.0 else -AHEAD), _origin - EDGE, _origin + EDGE)
		found = [cue.prop_id if cue.prop_id != &"" else climb.usual_prop_id, _find_ground(x)]
		_climbed.append(found)
		cue.brings_prop = true
	cue.climbed_id = found[0]
	cue.climbed_x = found[1]
	cue.from_x = from
	cue.to_x = climb.get_start(cue.climbed_id, cue.climbed_x, _get_climb_way(cue), performer)
	if cue.id == &"act.climb_out":
		cue.from_x = cue.to_x


# The nearest place to `x` where neither another thing to climb nor a horse
# stands.
func _find_ground(x: float) -> float:
	const STEP: float = 10.0
	const STEPS: int = 14
	for step: int in STEPS:
		for way: float in [1.0, -1.0]:
			var spot := x + way * step * STEP
			if _is_clear(spot) and _x.keys().all(func(other: String) -> bool: return not ScreenplayMounts.is_horse(_mounts.get_actor(other)) or absf(_x[other] - spot) >= CLIMBED_ROOM):
				return spot
	return x


func _is_clear(x: float) -> bool:
	return _climbed.all(func(thing: Array) -> bool: return absf(thing[1] - x) >= CLIMBED_ROOM)


# Which way they look while they climb.
static func _get_climb_way(cue: ScreenplayCue) -> float:
	var way := StageClimbs.find(cue.id).way
	return way if way != 0.0 else (1.0 if cue.from_x <= StageClimbs.Climb.get_middle(cue.climbed_id, cue.climbed_x) else -1.0)


# Who gets down from a statue stands behind it.
func _plan_way_down(cue: ScreenplayCue) -> void:
	if cue.id == &"act.climb_on":
		_perched[cue.actor] = cue
		return
	var up: ScreenplayCue = _perched.get(cue.actor)
	if up != null and cue.id == &"act.rise":
		cue.rest_x = StageClimbs.Climb.get_end_of(&"clip.climb_off", up.climbed_id, up.climbed_x, 1.0, _mounts.get_actor(cue.actor))
		cue.seconds = maxf(cue.seconds, SideClips.get_frames(&"clip.climb_off") / SideMotion.CLIP_FPS / _play.get_move_speed())
		_x[cue.actor] = cue.rest_x
	if cue.id == &"act.rise" or cue.rest_x != cue.from_x:
		_perched.erase(cue.actor)


# Where the nearest of the others is, or the middle of the stage.
func _find_company(cue: ScreenplayCue) -> float:
	if cue.target != "" and cue.target != cue.actor:
		return _x[cue.target]
	var nearest := _origin
	for other: String in _x:
		if other != cue.actor and (nearest == _origin or absf(_x[other] - cue.from_x) < absf(nearest - cue.from_x)):
			nearest = _x[other]
	return nearest


# A thing to climb, or to sit at, is put somewhere or taken away.
func _note_prop(cue: ScreenplayCue) -> void:
	var x: float = _origin + (cue.asked_x if not is_nan(cue.asked_x) else SPOTS.get(cue.spot_id, 0.0))
	_note_place(cue, x)
	if cue.target == "" and cue.prop_id == &"":
		_seats.note_prop(cue, x)
	if PropCatalog.get_row(cue.id).climb_id == &"":
		return
	var nearest: Array = []
	for thing: Array in _climbed:
		if thing[0] == cue.id and (nearest.is_empty() or absf(thing[1] - x) < absf(nearest[1] - x)):
			nearest = thing
	if cue.way_id != PropKeeper.ADD:
		_climbed.erase(nearest)
	if cue.way_id != PropKeeper.AWAY:
		_climbed.append([cue.id, x])


# Where a thing stands, for who does something to it later.
func _note_place(cue: ScreenplayCue, x: float) -> void:
	if cue.way_id == PropKeeper.OPEN or cue.way_id == PropKeeper.SHUT:
		return
	if cue.target != "" or cue.way_id == PropKeeper.AWAY:
		_things.erase(cue.id)
	else:
		_things[cue.id] = _things.get(cue.prop_id, x) if cue.prop_id != &"" and is_nan(cue.asked_x) else x


# Along the road; the stage comes along, so that "left" and "right" stay
# where the camera is. Two who go at once take it along once.
func _plan_travel(cue: ScreenplayCue) -> void:
	cue.move_seconds = cue.asked_seconds if cue.asked_seconds > 0.0 else StageActions.TRAVEL_SEC
	var before := _find_travel_before(cue)
	cue.came_on = before != null and before.goes_on and is_equal_approx(before.start + before.move_seconds, cue.start)
	cue.goes_on = _goes_on(cue)
	var is_run: bool = StageActions.ACTIONS[cue.id].get(StageActions.IS_RUN, false)
	var way := (-1.0 if _is_left(cue.spot_id) else 1.0) * StageActions.get_travel_distance(cue.move_seconds, is_run, not cue.came_on, not cue.goes_on)
	cue.to_x = cue.from_x + way
	_travelled[_scene_count] = true
	if cue.start != _travel_start:
		_travel_start = cue.start
		_origin += way


func _find_travel_before(cue: ScreenplayCue) -> ScreenplayCue:
	for index: int in range(cues.find(cue) - 1, -1, -1):
		if cues[index].kind == ScreenplayCue.SCENE:
			return null
		if not StageFight.is_aside(cues[index]) and cues[index].actor == cue.actor:
			return cues[index] if _is_same_travel(cues[index], cue) else null
	return null


# Whoever is about to leave has nobody to turn to any more.
func _find_last_moves() -> void:
	const AT_ONCE_SEC: float = 1.5
	var leavings: Dictionary[String, float] = {}
	for index: int in range(cues.size() - 1, -1, -1):
		var cue := cues[index]
		if cue.kind == ScreenplayCue.SCENE:
			leavings.clear()
		elif cue.kind == ScreenplayCue.ACT and cue.id != &"act.face":
			cue.is_last = leavings.get(cue.actor, INF) - (cue.start + cue.move_seconds) <= AT_ONCE_SEC
			if StageActions.is_leaving(cue.id):
				leavings[cue.actor] = cue.start
			else:
				leavings.erase(cue.actor)


# Whether the next thing to happen after this walk is the same walk again,
# with nothing but a new shot between them.
func _goes_on(cue: ScreenplayCue) -> bool:
	var is_next := false
	for index: int in range(cues.find(cue) + 1, cues.size()):
		var other := cues[index]
		if not other.is_with_previous:
			if is_next or other.kind == ScreenplayCue.SCENE:
				return false
			is_next = not (other.kind in [ScreenplayCue.CAMERA, ScreenplayCue.MUSIC, ScreenplayCue.AMBIENCE, ScreenplayCue.SOUND] and other.asked_seconds <= 0.0)
		if is_next and _is_same_travel(other, cue):
			return true
	return false


static func _is_same_travel(one: ScreenplayCue, other: ScreenplayCue) -> bool:
	return one.kind == ScreenplayCue.ACT and one.actor == other.actor and one.id == other.id and _is_left(one.spot_id) == _is_left(other.spot_id)


static func _is_left(spot_id: StringName) -> bool:
	return spot_id == &"spot.left" or spot_id == &"spot.far_left"


# An animal stays where its leap took it.
func _get_leap_end(cue: ScreenplayCue, performer: ScreenplayActor) -> float:
	if cue.target == "" or cue.target == cue.actor:
		return cue.to_x
	var way := _x[cue.target] - cue.to_x
	return cue.to_x + signf(way) * BeastCasting.get_way(cue.id, performer, _mounts.get_actor(cue.target), absf(way))


func _get_talk_gap(cue: ScreenplayCue) -> float:
	return StageActions.get_talk_gap(_mounts.get_actor(cue.actor), _mounts.get_actor(cue.target))


# Where a move without a spot or a target goes: a dash across the stage,
# any other to the middle.
func _get_goal(cue: ScreenplayCue) -> float:
	if cue.is_sprinting and cue.spot_id == &"":
		return _origin + (SPOTS[&"spot.far_left"] if cue.from_x > _origin else SPOTS[&"spot.far_right"])
	return _origin + SPOTS.get(cue.spot_id, 0.0)


# Away from who struck it, or from whoever stands nearest.
func _get_thrown_x(cue: ScreenplayCue) -> float:
	var from := cue.target
	if from == "" or from == cue.actor:
		for other: String in _x:
			if other != cue.actor and (from == "" or from == cue.actor or absf(_x[other] - cue.from_x) < absf(_x[from] - cue.from_x)):
				from = other
	var from_x: float = _x.get(from, _origin) if from != cue.actor else _origin
	var way := signf(cue.from_x - from_x) if cue.from_x != from_x else -1.0
	return cue.from_x + way * clampf(THROWN_EDGE - (cue.from_x - _origin) * way, 0.0, THROWN)


func _plan_blows(cue: ScreenplayCue) -> void:
	var performer := _mounts.get_actor(cue.actor)
	cue.seconds = cue.move_seconds + StageActions.get_seconds(cue.id, performer, _play.get_move_speed())
	if cue.asked_seconds > 0.0 and cue.move_seconds <= 0.0:
		cue.seconds = maxf(cue.asked_seconds, cue.seconds)
	cue.is_blocked = _guards.get(cue.target, false)
	for impact: float in StageActions.get_impacts(cue.id, performer, _play.get_move_speed()):
		cue.impacts.append(cue.move_seconds + impact)
	if cue.id in [SideMoves.SWORD_WAVE, SideMoves.PALM]:
		cue.launch_sec = cue.impacts[0]
		cue.impacts[0] += StageActions.get_wave_sec(cue.id, absf(_x[cue.target] - cue.to_x)) if cue.target != "" else 0.0
	if cue.id == &"act.skill":
		var look := StageSkills.get_look(cue.skill_id)
		cue.impacts = [look.get_impact_start()]
		cue.seconds = look.get_total_sec()
	elif cue.id == SideMoves.CHANT and cue.skill_id != &"":
		# It lands as the hand comes down, or later when it takes its time.
		var look := StageSkills.get_look(cue.skill_id, true)
		cue.launch_sec = maxf(cue.impacts[0] - look.get_impact_start(), 0.0)
		cue.impacts = [cue.launch_sec + look.get_impact_start()]
		cue.seconds = maxf(cue.seconds, cue.launch_sec + look.get_total_sec())


func _plan_entrance(cue: ScreenplayCue) -> void:
	var usual := cue.asked_x if not is_nan(cue.asked_x) else (40.0 if not _is_taken(_origin + 40.0, cue.actor) and _x.size() > 0 else -40.0)
	var wanted: float = SPOTS.get(cue.spot_id, usual)
	var from_left := wanted < 0.0 or (wanted == 0.0 and _count_side(-1.0) <= _count_side(1.0))
	cue.from_x = _origin + (-WING_X if from_left else WING_X)
	cue.to_x = _free_x(_origin + wanted, cue.actor)
	if cue.target != "":
		_x[cue.actor] = cue.from_x
		cue.to_x = _x_beside(cue, _get_talk_gap(cue))
	if not is_nan(cue.asked_x):
		cue.to_x = _origin + cue.asked_x


# An actor who speaks or acts without having walked in has been there
# since the scene began.
func _ensure_on_stage(cue: ScreenplayCue) -> void:
	_put_on_stage(cue.actor, cue)


func _ensure_target(cue: ScreenplayCue) -> void:
	if cue.target != "":
		_put_on_stage(cue.target, cue)


func _put_on_stage(actor_name: String, cue: ScreenplayCue) -> void:
	if _x.has(actor_name):
		return
	var placement := Placement.new()
	placement.actor = actor_name
	var usual := -40.0 if _x.is_empty() else SPARE_SPOTS[0]
	placement.x = _free_x(_origin + (SPOTS.get(cue.spot_id, usual) if cue.id == &"act.stand" else usual), actor_name)
	if not is_nan(cue.asked_x) and cue.actor == actor_name and cue.id in [&"act.stand", &"act.appear", &"act.rope_down", &"act.rope_hang", &"act.climb_rock", &"act.cling", &"act.lifted"]:
		placement.x = _origin + cue.asked_x
	placement.origin_x = _origin
	placement.cue = cue
	placement.time = cue.start if cue.id in [&"act.appear", &"act.rope_down"] or _seen.get(actor_name, false) else _scene_start
	placement.scene = _scene_count
	placements.append(placement)
	_x[actor_name] = placement.x
	_seen[actor_name] = true


func _x_beside(cue: ScreenplayCue, gap: float) -> float:
	var own := _x[cue.actor]
	var target := _x[cue.target]
	var side := signf(own - target) if own != target else -1.0
	# Close enough already: stay.
	return own if absf(own - target) <= gap else target + side * gap


func _free_x(wanted: float, actor_name: String) -> float:
	if not _is_taken(wanted, actor_name):
		return wanted
	var spots := SPARE_SPOTS.duplicate()
	spots.sort_custom(func(a: float, b: float) -> bool: return absf(_origin + a - wanted) < absf(_origin + b - wanted))
	for spot: float in spots:
		if not _is_taken(_origin + spot, actor_name):
			return _origin + spot
	return wanted


func _is_taken(x: float, except: String) -> bool:
	for actor_name: String in _x:
		if actor_name != except and absf(_x[actor_name] - x) < _get_elbow_room(actor_name, except):
			return true
	# Nobody could be seen on a statue behind a horse.
	return ScreenplayMounts.is_horse(_mounts.get_actor(except)) and not _is_clear(x)


func _get_elbow_room(actor_name: String, other_name: String) -> float:
	var one := _mounts.get_actor(actor_name)
	var other := _mounts.get_actor(other_name)
	var room := BeastCasting.get_gap_ahead(one) + BeastCasting.get_gap_ahead(other)
	return maxf(MIN_GAP, room if BeastCasting.fits(one) and BeastCasting.fits(other) else room * ELBOW_SHARE)


func _count_side(side: float) -> int:
	return _x.values().filter(func(x: float) -> bool: return (x - _origin) * side > 0.0).size()
