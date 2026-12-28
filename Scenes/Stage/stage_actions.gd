class_name StageActions
extends RefCounted
## What the timeline needs to know about each action a screenplay may use:
## how long it takes besides walking, how it moves its actor and when its
## blows land. The moves themselves are key-pose clips: StageClips for the
## board's figures, and SideMoves for actors of the side-view rig, which
## brings its own times.

## How an action moves its actor: nowhere, in from a wing, out to a wing,
## to a spot or another actor, or up to its target to strike.
enum Move { NONE, ENTER, EXIT, GO, STRIKE, BACK_OFF }

const SECONDS: String = "seconds"
const MOVE: String = "move"
const IS_RUN: String = "is_run"
const IS_SPRINT: String = "is_sprint"
const IS_SKIP: String = "is_skip"
const IS_SNEAK: String = "is_sneak"
const STRIKES: String = "strikes"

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
	&"act.sneak": {"seconds": 0.15, "move": Move.GO, "is_sneak": true},
	&"act.attack": {"seconds": 0.95, "move": Move.STRIKE, "strikes": 1},
	&"act.combo": {"seconds": 1.9, "move": Move.STRIKE, "strikes": 3},
	&"act.critical": {"seconds": 2.9, "move": Move.STRIKE, "strikes": 5},
	&"act.shoot": {"seconds": 0.95, "move": Move.STRIKE, "strikes": 1},
	&"act.skill": {"seconds": 0.0},
	&"act.gather": {"seconds": 1.4},
	&"act.hit": {"seconds": 0.6},
	&"act.block": {"seconds": 0.35},
	&"act.bash": {"seconds": 0.95, "move": Move.STRIKE, "strikes": 1},
	&"act.stab": {"seconds": 0.95, "move": Move.STRIKE, "strikes": 1},
	&"act.parry": {"seconds": 0.35},
	&"act.brace": {"seconds": 0.8},
	&"act.dodge": {"seconds": 0.45, "move": Move.BACK_OFF},
	&"act.roll": {"seconds": 0.7},
	&"act.fall": {"seconds": 1.3},
	&"act.rise": {"seconds": 0.9},
	&"act.kneel": {"seconds": 0.8},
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
	&"act.write": {"seconds": 1.4},
	&"act.fan": {"seconds": 1.0},
	&"act.drink": {"seconds": 1.0},
	&"act.recite": {"seconds": 1.4},
	&"act.jump": {"seconds": 0.7},
	&"act.turn_back": {"seconds": 0.4},
	&"act.turn_front": {"seconds": 0.4},
	&"act.face_us": {"seconds": 0.4},
	&"act.look": {"seconds": 0.4},
	&"act.shy": {"seconds": 0.8},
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
	&"act.cough": {"seconds": 1.3},
	&"act.shiver": {"seconds": 1.3},
	&"act.beg": {"seconds": 1.5},
	&"act.eat": {"seconds": 1.5},
	&"act.huddle": {"seconds": 0.8},
	&"act.plead": {"seconds": 0.8},
	&"act.faint": {"seconds": 1.3},
	&"act.thank": {"seconds": 1.5},
	&"act.sit": {"seconds": 0.8},
	&"act.tell": {"seconds": 1.4},
	&"act.chew": {"seconds": 1.4},
	&"act.thread": {"seconds": 1.4},
	&"act.back_ache": {"seconds": 1.3},
	&"act.call": {"seconds": 1.5},
	&"act.pray": {"seconds": 1.5},
	&"act.stroke_beard": {"seconds": 1.4},
	&"act.scold": {"seconds": 0.8},
	&"act.sweep": {"seconds": 1.4},
	&"act.slam": {"seconds": 1.3},
	&"act.sweep_staff": {"seconds": 1.3},
	&"act.rune": {"seconds": 0.8},
	&"act.light": {"seconds": 0.8},
	&"act.petrify": {"seconds": 0.8},
	&"act.thaw": {"seconds": 0.5},
}
## Seconds from the start of a strike to the blow, by class; arrows and
## bolts add their flight.
const IMPACT_SEC: Dictionary[StringName, float] = {
	&"class.sword": 0.24, &"class.shield": 0.3, &"class.spear": 0.22, &"class.archer": 0.56, &"class.mage": 0.66, &"class.cavalry": 0.22,
}
## How far from the target a blow is struck; long weapons stand off.
const STRIKE_GAPS: Dictionary[StringName, float] = {&"class.spear": 42.0, &"class.cavalry": 56.0}
const DEFAULT_STRIKE_GAP: float = 31.0
const DEFAULT_IMPACT_SEC: float = 0.24
const FLIGHT_SEC: float = 0.22
const BLUNT_CLASSES: Array[StringName] = [&"class.plain", &"class.cane", &"class.broom", &"class.torch"]
const SHIELD_CLASSES: Array[StringName] = [&"class.shield", &"class.shield_spear", &"class.shield_back", &"class.shield_spear_back"]
const RANGED_CLASSES: Array[StringName] = [&"class.archer", &"class.mage", &"class.wand"]
## What they let fly is light.
const MAGIC_CLASSES: Array[StringName] = [&"class.mage", &"class.wand"]
## Seconds between the blows of a combo.
const COMBO_STEP_SEC: float = 0.5


## Walking, running, sprinting: stage units a second.
const BOARD_SPEEDS := Vector3(48.0, 105.0, 150.0)
const SIDE_SPEEDS := Vector3(36.0, 84.0, 186.0)
## A side-view actor gets up to speed, and down again, over this long.
const RAMP_SEC: float = 0.25
## Creeping, as a share of a walk.
const SNEAK_PACE: float = 0.62


static func get_move(action_id: StringName) -> Move:
	return ACTIONS[action_id].get(MOVE, Move.NONE)


## The board's figures: seconds from the start of a strike to its blow.
static func get_impact_sec(class_id: StringName) -> float:
	return IMPACT_SEC.get(class_id, DEFAULT_IMPACT_SEC)


## How long an action takes besides walking.
static func get_seconds(action_id: StringName, actor: ScreenplayActor) -> float:
	if SideCasting.fits(actor) and SideMoves.has_move(action_id):
		return SideCasting.find_move(action_id, actor).seconds
	return ACTIONS[action_id][SECONDS]


## When each blow of an action lands, from the action's start after walking.
static func get_impacts(action_id: StringName, actor: ScreenplayActor) -> PackedFloat32Array:
	if SideCasting.fits(actor) and SideMoves.has_move(action_id):
		return SideCasting.find_move(action_id, actor).impacts
	var impacts := PackedFloat32Array()
	for blow: int in ACTIONS[action_id].get(STRIKES, 0):
		impacts.append(get_impact_sec(actor.class_id) + blow * COMBO_STEP_SEC)
	return impacts


static func get_strike_gap(actor: ScreenplayActor) -> float:
	if SideCasting.fits(actor):
		return SideCasting.get_weapon(actor).gap * SidePuppet.UNIT
	return STRIKE_GAPS.get(actor.class_id, DEFAULT_STRIKE_GAP)


## Its blows leave a slash; a push with a shield leaves none.
static func is_cut(action_id: StringName, actor: ScreenplayActor) -> bool:
	var is_push := action_id == &"act.bash" and SHIELD_CLASSES.has(actor.class_id)
	return not BLUNT_CLASSES.has(actor.class_id) and not is_push and not is_ranged(action_id, actor)


## Blocks the next blow. Kneeling down only does behind a shield.
static func is_guard(action_id: StringName, actor: ScreenplayActor) -> bool:
	return action_id in [&"act.block", &"act.parry"] or (action_id == &"act.brace" and SHIELD_CLASSES.has(actor.class_id))


## Strikes from where it stands, with something that flies.
static func is_ranged(action_id: StringName, actor: ScreenplayActor) -> bool:
	return RANGED_CLASSES.has(actor.class_id) or (action_id == SideMoves.SHOOT and SideCasting.fits(actor))


## The stage lets something fly for it: not when it throws its own weapon.
static func has_missile(action_id: StringName, actor: ScreenplayActor) -> bool:
	if SideCasting.fits(actor) and SideMoves.has_move(action_id):
		return SideMoves.MISSILES.has(SideCasting.find_move(action_id, actor).clip_id)
	return is_ranged(action_id, actor)


## The effect that flies there, if something does: see has_missile().
static func get_missile(action_id: StringName, actor: ScreenplayActor) -> StringName:
	if not MAGIC_CLASSES.has(actor.class_id):
		return &"fx.arrow"
	var is_side := SideCasting.fits(actor) and SideMoves.has_move(action_id)
	return &"fx.beam" if is_side and SideMoves.BEAMS.has(SideCasting.find_move(action_id, actor).clip_id) else &"fx.bolt"


## How long the actor needs for `distance` stage units, going the way of `cue`.
static func get_travel_sec(distance: float, actor: ScreenplayActor, cue: ScreenplayCue) -> float:
	if distance <= 0.0:
		return 0.0
	var is_side := SideCasting.fits(actor)
	var speeds := SIDE_SPEEDS if is_side else BOARD_SPEEDS
	var speed := speeds.z if cue.is_sprinting else (speeds.y if cue.is_running else speeds.x)
	if is_side:
		var pace := SideCasting.get_body(actor).pace
		speed *= pace.z if cue.is_skipping else (pace.y if cue.is_sprinting else pace.x)
	if cue.is_sneaking:
		speed *= SNEAK_PACE
	return distance / speed + (RAMP_SEC if is_side else 0.0)
