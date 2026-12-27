class_name StageActions
extends RefCounted
## What the timeline needs to know about each action a screenplay may use:
## how long it takes besides walking, and how it moves its actor. The
## moves themselves are key-pose clips in StageClips.

## How an action moves its actor: nowhere, in from a wing, out to a wing,
## to a spot or another actor, or up to its target to strike.
enum Move { NONE, ENTER, EXIT, GO, STRIKE, BACK_OFF }

const SECONDS: String = "seconds"
const MOVE: String = "move"
const IS_RUN: String = "is_run"
const STRIKES: String = "strikes"

const ACTIONS: Dictionary[StringName, Dictionary] = {
	&"act.enter": {"seconds": 0.15, "move": Move.ENTER},
	&"act.run_in": {"seconds": 0.15, "move": Move.ENTER, "is_run": true},
	&"act.appear": {"seconds": 0.8},
	&"act.exit": {"seconds": 0.0, "move": Move.EXIT},
	&"act.run_out": {"seconds": 0.0, "move": Move.EXIT, "is_run": true},
	&"act.vanish": {"seconds": 0.7},
	&"act.walk": {"seconds": 0.15, "move": Move.GO},
	&"act.run": {"seconds": 0.15, "move": Move.GO, "is_run": true},
	&"act.attack": {"seconds": 0.95, "move": Move.STRIKE, "strikes": 1},
	&"act.combo": {"seconds": 1.9, "move": Move.STRIKE, "strikes": 3},
	&"act.skill": {"seconds": 0.0},
	&"act.gather": {"seconds": 1.4},
	&"act.hit": {"seconds": 0.6},
	&"act.block": {"seconds": 0.35},
	&"act.dodge": {"seconds": 0.45, "move": Move.BACK_OFF},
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
	&"act.jump": {"seconds": 0.7},
	&"act.turn_back": {"seconds": 0.4},
	&"act.turn_front": {"seconds": 0.4},
	&"act.look": {"seconds": 0.4},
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
const RANGED_CLASSES: Array[StringName] = [&"class.archer", &"class.mage"]
## Seconds between the blows of a combo.
const COMBO_STEP_SEC: float = 0.5


static func get_move(action_id: StringName) -> Move:
	return ACTIONS[action_id].get(MOVE, Move.NONE)


static func get_impact_sec(class_id: StringName) -> float:
	return IMPACT_SEC.get(class_id, DEFAULT_IMPACT_SEC)


static func get_strike_gap(class_id: StringName) -> float:
	return STRIKE_GAPS.get(class_id, DEFAULT_STRIKE_GAP)


static func is_ranged(class_id: StringName) -> bool:
	return RANGED_CLASSES.has(class_id)
