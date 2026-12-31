class_name StageActions
extends RefCounted
## What the timeline needs to know about each action a screenplay may use:
## how long it takes besides walking, how it moves its actor and when its
## blows land. The moves themselves are key-pose clips with times of their
## own: SideMoves for people, BeastCasting for animals and riders.

## How an action moves its actor: nowhere, in from a wing, out to a wing,
## to a spot or another actor, up to its target to strike, or thrown
## backwards by a blow, along the road for as long as the script says, up
## to a thing and over, onto or into it, within a hand's reach of a thing or
## somebody (StageDeeds), or dragged along the ground.
enum Move { NONE, ENTER, EXIT, GO, STRIKE, THROWN, TRAVEL, CLIMB, REACH, DRAGGED }

const SECONDS: String = "seconds"
const MOVE: String = "move"
const IS_RUN: String = "is_run"
const IS_SPRINT: String = "is_sprint"
const IS_SKIP: String = "is_skip"
const GAIT: String = "gait"
const STRIKES: String = "strikes"

## Ways to take a blow: after one, its target does this the moment it lands.
const STRUCK: Array[StringName] = [
	&"act.hit", &"act.hit_face", &"act.hit_belly", &"act.hit_back", &"act.knocked_back", &"act.wounded", &"act.hit_leg",
]

## Turns to the left (-1) or right (1) of the picture.
const SIDES: Dictionary[StringName, float] = {&"act.turn_left": -1.0, &"act.turn_right": 1.0}

const ACTIONS: Dictionary[StringName, Dictionary] = {
	&"act.stand": {"seconds": 0.0},
	&"act.enter": {"seconds": 0.15, "move": Move.ENTER},
	&"act.run_in": {"seconds": 0.15, "move": Move.ENTER, "is_run": true},
	&"act.appear": {"seconds": 0.8},
	&"act.exit": {"seconds": 0.0, "move": Move.EXIT},
	&"act.run_out": {"seconds": 0.0, "move": Move.EXIT, "is_run": true},
	&"act.vanish": {"seconds": 0.7},
	&"act.walk": {"seconds": 0.15, "move": Move.GO},
	&"act.run": {"seconds": 0.15, "move": Move.GO, "is_run": true},
	&"act.dash": {"seconds": 0.15, "move": Move.GO, "is_run": true, "is_sprint": true},
	&"act.sneak": {"seconds": 0.15, "move": Move.GO, "gait": &"gait.sneak"},
	&"act.limp": {"seconds": 0.15, "move": Move.GO, "gait": &"gait.limp"},
	&"act.crawl": {"seconds": 0.4, "move": Move.GO, "gait": &"gait.crawl"},
	&"act.travel": {"seconds": 0.0, "move": Move.TRAVEL},
	&"act.travel_run": {"seconds": 0.0, "move": Move.TRAVEL, "is_run": true},
	&"act.attack": {"seconds": 0.95, "move": Move.STRIKE, "strikes": 1},
	&"act.combo": {"seconds": 1.9, "move": Move.STRIKE, "strikes": 3},
	&"act.critical": {"seconds": 2.9, "move": Move.STRIKE, "strikes": 5},
	&"act.shoot": {"seconds": 0.95, "move": Move.STRIKE, "strikes": 1},
	&"act.sword_wave": {"seconds": 0.95, "strikes": 1},
	&"act.palm": {"seconds": 1.4, "strikes": 1},
	&"act.chant": {"seconds": 2.4, "strikes": 1},
	&"act.skill": {"seconds": 0.0},
	&"act.gather": {"seconds": 1.4},
	&"act.hit": {"seconds": 0.6},
	&"act.hit_face": {"seconds": 0.6},
	&"act.hit_belly": {"seconds": 0.8},
	&"act.hit_back": {"seconds": 0.6},
	&"act.knocked_back": {"seconds": 1.3, "move": Move.THROWN},
	&"act.wounded": {"seconds": 1.3},
	&"act.shock": {"seconds": 1.3},
	&"act.gasp": {"seconds": 1.3},
	&"act.collapse": {"seconds": 1.3},
	&"act.grieve": {"seconds": 1.8},
	&"act.clutch_head": {"seconds": 1.3},
	&"act.wail": {"seconds": 1.8},
	&"act.block": {"seconds": 0.35},
	&"act.bash": {"seconds": 0.95, "move": Move.STRIKE, "strikes": 1},
	&"act.stab": {"seconds": 0.95, "move": Move.STRIKE, "strikes": 1},
	&"act.parry": {"seconds": 0.35},
	&"act.brace": {"seconds": 0.8},
	&"act.dodge": {"seconds": 0.45},
	&"act.roll": {"seconds": 0.7},
	&"act.fall": {"seconds": 1.3},
	&"act.die": {"seconds": 1.3},
	&"act.rise": {"seconds": 0.9},
	&"act.kneel": {"seconds": 0.8},
	&"act.kneel_both": {"seconds": 0.8},
	&"act.bow": {"seconds": 1.5},
	&"act.nod": {"seconds": 0.8},
	&"act.shake_head": {"seconds": 1.0},
	&"act.point": {"seconds": 0.8},
	&"act.raise": {"seconds": 0.9},
	&"act.cheer": {"seconds": 1.5},
	&"act.laugh": {"seconds": 1.6},
	&"act.cry": {"seconds": 1.8},
	&"act.rage": {"seconds": 1.3},
	&"act.tremble": {"seconds": 1.3},
	&"act.think": {"seconds": 1.4},
	&"act.read": {"seconds": 1.4},
	&"act.read_letter": {"seconds": 1.4},
	&"act.write": {"seconds": 1.4},
	&"act.fan": {"seconds": 1.0},
	&"act.drink": {"seconds": 1.0},
	&"act.recite": {"seconds": 1.4},
	&"act.jump": {"seconds": 0.7},
	&"act.turn_back": {"seconds": 0.4},
	&"act.turn_front": {"seconds": 0.4},
	&"act.face_us": {"seconds": 0.4},
	&"act.turn_left": {"seconds": 0.4},
	&"act.turn_right": {"seconds": 0.4},
	&"act.look": {"seconds": 0.4},
	&"act.shy": {"seconds": 0.8},
	&"act.face": {"seconds": 1.1},
	&"act.skip": {"seconds": 0.15, "move": Move.GO, "is_run": true, "is_skip": true},
	&"act.wave": {"seconds": 1.5},
	&"act.clap": {"seconds": 1.5},
	&"act.hop": {"seconds": 0.7},
	&"act.spin": {"seconds": 0.7},
	&"act.sulk": {"seconds": 1.3},
	&"act.trip": {"seconds": 0.6},
	&"act.hide": {"seconds": 1.8},
	&"act.draw": {"seconds": 2.0},
	&"act.pinwheel": {"seconds": 1.4},
	&"act.hungry": {"seconds": 1.3},
	&"act.thirsty": {"seconds": 1.3},
	&"act.cough": {"seconds": 1.3},
	&"act.shiver": {"seconds": 1.3},
	&"act.beg": {"seconds": 1.5},
	&"act.eat": {"seconds": 1.5},
	&"act.dine": {"seconds": 1.8},
	&"act.huddle": {"seconds": 0.8},
	&"act.plead": {"seconds": 0.8},
	&"act.faint": {"seconds": 1.3},
	&"act.thank": {"seconds": 1.5},
	&"act.sit": {"seconds": 0.8},
	&"act.sit_table": {"seconds": 0.8},
	&"act.tell": {"seconds": 1.4},
	&"act.chew": {"seconds": 1.4},
	&"act.thread": {"seconds": 1.4},
	&"act.back_ache": {"seconds": 1.3},
	&"act.call": {"seconds": 1.5},
	&"act.pray": {"seconds": 1.5},
	&"act.stroke_beard": {"seconds": 1.4},
	&"act.scold": {"seconds": 0.8},
	&"act.sweep": {"seconds": 1.4},
	&"act.voice": {"seconds": 1.5},
	&"act.climb_on": {"seconds": 1.9, "move": Move.CLIMB},
	&"act.climb_over": {"seconds": 2.8, "move": Move.CLIMB},
	&"act.climb_down": {"seconds": 1.7, "move": Move.CLIMB},
	&"act.climb_out": {"seconds": 2.0, "move": Move.CLIMB},
	&"act.mount": {"seconds": 2.4, "move": Move.CLIMB},
	&"act.dismount": {"seconds": 1.9, "move": Move.CLIMB},
	&"act.tear": {"seconds": 2.6, "move": Move.REACH},
	&"act.tear_out": {"seconds": 1.4, "move": Move.REACH},
	&"act.fold": {"seconds": 1.9, "move": Move.REACH},
	&"act.give": {"seconds": 1.2, "move": Move.REACH},
	&"act.take": {"seconds": 1.2, "move": Move.REACH},
	&"act.pick_up": {"seconds": 1.5, "move": Move.REACH},
	&"act.put_down": {"seconds": 1.2, "move": Move.REACH},
	&"act.put_away": {"seconds": 1.5, "move": Move.REACH},
	&"act.take_out": {"seconds": 1.2, "move": Move.REACH},
	&"act.pry": {"seconds": 2.7, "move": Move.REACH},
	&"act.knock_over": {"seconds": 1.1, "move": Move.REACH},
	&"act.trace": {"seconds": 2.6, "move": Move.REACH},
	&"act.touch_temple": {"seconds": 1.7, "move": Move.REACH},
	&"act.hold_hands": {"seconds": 2.6, "move": Move.REACH},
	&"act.close_door": {"seconds": 2.4, "move": Move.REACH},
	&"act.knock": {"seconds": 1.7, "move": Move.REACH},
	&"act.pound": {"seconds": 2.0, "move": Move.REACH},
	&"act.rope_hang": {"seconds": 3.0, "move": Move.REACH},
	&"act.cut_rope": {"seconds": 3.6, "move": Move.REACH},
	&"act.climb_rock": {"seconds": 3.4, "move": Move.REACH},
	&"act.bandage": {"seconds": 4.0, "move": Move.REACH},
	&"act.receive": {"seconds": 1.6},
	&"act.rope_down": {"seconds": 2.8},
	&"act.cling": {"seconds": 3.4, "move": Move.REACH, "is_run": true},
	&"act.dragged": {"seconds": 2.6, "move": Move.DRAGGED},
	&"act.root_dragged": {"seconds": 2.6, "move": Move.DRAGGED},
	&"act.carry_back": {"seconds": 1.7, "move": Move.REACH},
	&"act.carrying": {"seconds": 0.1},
	&"act.set_down": {"seconds": 1.1},
	&"act.hit_leg": {"seconds": 1.6},
	&"act.lifted": {"seconds": 2.6},
	&"act.graze": {"seconds": 3.0},
	&"act.lie": {"seconds": 1.4},
	&"act.creep": {"seconds": 0.15, "move": Move.GO},
	&"act.trot": {"seconds": 0.15, "move": Move.GO},
	&"act.fly": {"seconds": 0.15, "move": Move.GO},
	&"act.flap": {"seconds": 1.0},
	&"act.rear": {"seconds": 1.5},
	&"act.pounce": {"seconds": 1.0, "move": Move.STRIKE, "strikes": 1},
	&"act.slam": {"seconds": 1.3},
	&"act.sweep_staff": {"seconds": 1.3},
	&"act.rune": {"seconds": 0.8},
	&"act.light": {"seconds": 0.8},
	&"act.petrify": {"seconds": 0.8},
	&"act.thaw": {"seconds": 0.5},
}
const FLIGHT_SEC: float = 0.22
## A sword wave leaves this far before its sender, and its stage units a
## second.
const WAVE_AHEAD: float = 50.0
const WAVE_SPEED: float = FxFight.WAVE_SPEED * SidePuppet.UNIT
## The palms are this far before whoever sends it.
const PALM_AHEAD: float = 21.0
const PALM_SPEED: float = FxPalm.PALM_SPEED * SidePuppet.UNIT
## Struck from afar, whatever is held.
const FAR_STRIKES: Array[StringName] = [SideMoves.SHOOT, SideMoves.SWORD_WAVE, SideMoves.PALM, SideMoves.CHANT]
const BLUNT_CLASSES: Array[StringName] = [&"class.plain", &"class.cane", &"class.broom", &"class.torch"]
const SHIELD_CLASSES: Array[StringName] = [&"class.shield", &"class.shield_spear", &"class.shield_back", &"class.shield_spear_back"]
const RANGED_CLASSES: Array[StringName] = [&"class.archer", &"class.mage", &"class.wand"]
## What they let fly is light.
const MAGIC_CLASSES: Array[StringName] = [&"class.mage", &"class.wand"]
## Walking, running, sprinting: stage units a second.
const SPEEDS := Vector3(36.0, 84.0, 186.0)
## An actor gets up to speed, and down again, over this long.
const RAMP_SEC: float = 0.25
## How long a walk along the road is that the script gives no time.
const TRAVEL_SEC: float = 6.0
## Other gaits than a walk, as a share of it.
const PACES: Dictionary[StringName, float] = {&"gait.sneak": 0.62, &"gait.limp": 0.5, &"gait.crawl": 0.36}


## Whether nobody is there any more after it.
static func is_leaving(action_id: StringName) -> bool:
	return get_move(action_id) == Move.EXIT or action_id == &"act.vanish" or action_id == &"act.climb_down"


static func get_move(action_id: StringName) -> Move:
	return ACTIONS[action_id].get(MOVE, Move.NONE)


## How long an action takes besides walking, its clip played at `speed`.
static func get_seconds(action_id: StringName, actor: ScreenplayActor, speed: float = 1.0) -> float:
	var move := find_move(action_id, actor)
	return move.seconds / speed if move != null else ACTIONS[action_id][SECONDS]


## When each blow of an action lands, from the action's start after walking.
static func get_impacts(action_id: StringName, actor: ScreenplayActor, speed: float = 1.0) -> PackedFloat32Array:
	var move := find_move(action_id, actor)
	var impacts := PackedFloat32Array()
	if move == null:
		return impacts
	# What flies does so at its own speed, whatever that of the archer.
	var flight := FLIGHT_SEC if SideMoves.MISSILES.has(move.clip_id) else 0.0
	for impact: float in move.impacts:
		impacts.append((impact - flight) / speed + flight)
	return impacts


## How long a sword wave or the force of a palm flies to a target `distance`
## away; 0 for what does not fly on its own.
static func get_wave_sec(action_id: StringName, distance: float) -> float:
	match action_id:
		SideMoves.SWORD_WAVE:
			return maxf(distance - WAVE_AHEAD, 0.0) / WAVE_SPEED
		SideMoves.PALM:
			return maxf(distance - PALM_AHEAD, 0.0) / PALM_SPEED
	return 0.0


## The clip and its times; null for actions without one.
static func find_move(action_id: StringName, actor: ScreenplayActor) -> SideMoves.Move:
	if BeastCasting.fits(actor):
		return BeastCasting.find_move(action_id, actor)
	return SideCasting.find_move(action_id, actor) if SideMoves.has_move(action_id) else null


static func get_strike_gap(action_id: StringName, actor: ScreenplayActor, target: ScreenplayActor) -> float:
	if BeastCasting.fits(actor):
		return BeastCasting.get_strike_gap(action_id, actor, target)
	return SideCasting.get_weapon(actor).gap * SidePuppet.UNIT


## How close two get to talk: noses do not touch.
static func get_talk_gap(actor: ScreenplayActor, other: ScreenplayActor) -> float:
	const TALK_GAP: float = 44.0
	const AIR: float = 10.0
	return maxf(TALK_GAP, BeastCasting.get_gap_ahead(actor) + BeastCasting.get_gap_ahead(other) + AIR)


## Its blows leave a slash; a push with a shield leaves none.
static func is_cut(action_id: StringName, actor: ScreenplayActor) -> bool:
	if is_animals(action_id, actor):
		return false
	var is_push := action_id == &"act.bash" and SHIELD_CLASSES.has(actor.class_id)
	return not BLUNT_CLASSES.has(actor.class_id) and not is_push and not is_ranged(action_id, actor)


## Can only be seen from the stage's side: a blow and what
## it throws, and a climb.
static func is_from_side(action_id: StringName) -> bool:
	return ACTIONS[action_id].has(STRIKES) or action_id == &"act.skill" or get_move(action_id) in [Move.CLIMB, Move.DRAGGED]


## Blocks the next blow. Kneeling down only does behind a shield.
static func is_guard(action_id: StringName, actor: ScreenplayActor) -> bool:
	return action_id in [&"act.block", &"act.parry"] or (action_id == &"act.brace" and SHIELD_CLASSES.has(actor.class_id))


## An animal does it, alone or under its rider.
static func is_animals(action_id: StringName, actor: ScreenplayActor) -> bool:
	return BeastCasting.fits(actor) and BeastCasting.is_animals(action_id, actor)


## Strikes from where it stands, with something that flies.
static func is_ranged(action_id: StringName, actor: ScreenplayActor) -> bool:
	return not is_animals(action_id, actor) and (RANGED_CLASSES.has(actor.class_id) or FAR_STRIKES.has(action_id))


## The stage lets something fly for it: not when it throws its own weapon.
static func has_missile(action_id: StringName, actor: ScreenplayActor) -> bool:
	if is_animals(action_id, actor) or (FAR_STRIKES.has(action_id) and action_id != SideMoves.SHOOT):
		return false
	return SideMoves.has_move(action_id) and SideMoves.MISSILES.has(SideCasting.find_move(action_id, actor).clip_id)


## The effect that flies there, if something does: see has_missile().
static func get_missile(action_id: StringName, actor: ScreenplayActor) -> StringName:
	if not MAGIC_CLASSES.has(actor.class_id):
		return &"fx.arrow"
	return &"fx.beam" if SideMoves.has_move(action_id) and SideMoves.BEAMS.has(SideCasting.find_move(action_id, actor).clip_id) else &"fx.bolt"


## How far a long walk of `seconds` goes, whoever walks: two who go together
## stay together. It gets up to speed only when it `sets_off`, and slows down
## only when it `stops`.
static func get_travel_distance(seconds: float, is_running: bool, sets_off: bool, stops: bool) -> float:
	return (SPEEDS.y if is_running else SPEEDS.x) * (seconds - (int(sets_off) + int(stops)) * minf(RAMP_SEC, seconds / 2.0) / 2.0)


## How much of that way is behind it once `part` (0..1) of `seconds` is over.
static func ease_travel(part: float, seconds: float, sets_off: bool, stops: bool) -> float:
	var ramp := minf(RAMP_SEC / seconds, 0.5)
	var whole := 1.0 - (int(sets_off) + int(stops)) * ramp / 2.0
	var gone := part
	if sets_off:
		gone = part * part / (2.0 * ramp) if part < ramp else part - ramp / 2.0
	if stops and part > 1.0 - ramp:
		return 1.0 - (1.0 - part) * (1.0 - part) / (2.0 * ramp * whole)
	return gone / whole


## How long the actor needs for `distance` stage units, going the way of `cue`.
static func get_travel_sec(distance: float, actor: ScreenplayActor, cue: ScreenplayCue) -> float:
	if distance <= 0.0:
		return 0.0
	if BeastCasting.fits(actor):
		return distance / BeastCasting.get_speed(cue, actor) + RAMP_SEC
	var speed := SPEEDS.z if cue.is_sprinting else (SPEEDS.y if cue.is_running else SPEEDS.x)
	var pace := SideCasting.get_body(actor).pace
	speed *= pace.z if cue.is_skipping else (pace.y if cue.is_sprinting else pace.x)
	return distance / (speed * PACES.get(cue.gait_id, 1.0)) + RAMP_SEC
