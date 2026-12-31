class_name StageDeeds
extends RefCounted
## What an action does to a thing of the prop store or to somebody close by:
## where its actor has to stand for it, and on which frame of its clip the
## thing changes owner, falls or opens. SideDeedClips has the clips; a new one
## is a row here, one in StageActions and its words.
## [codeblock]
## var deed := StageDeeds.find(&"act.give")
## var second := deed.get_second(speed)
## [/codeblock]

## Where the thing goes.
enum To { NOBODY, ACTOR, TARGET, GROUND, FLOOR, OPEN, SHUT }
## Which thing, when the script names none: what the actor or the target has in
## their hands, the nearest that can be picked up, that stands on another one,
## or that opens and shuts.
enum From { ACTOR, TARGET, GROUND, TOP, LEAF, NOWHERE }

const PAPER: StringName = &"prop.paper"
## These are torn up; other things in the hands are left alone.
const TORN: Array[StringName] = [PAPER, &"prop.sealed_letter", &"prop.scroll"]
## How far ahead of its actor's feet a clip has the thing, in rig units.
const _REACH: Dictionary[StringName, float] = {
	&"act.pick_up": 24.0, &"act.put_down": 24.0, &"act.trace": 34.0, &"act.tear_out": 30.0, &"act.pry": 32.0, &"act.knock_over": 32.0, &"act.close_door": 31.0, &"act.knock": 28.0, &"act.pound": 30.0,
}
## Between two people, of the reach of each of them.
const _BETWEEN: Dictionary[StringName, float] = {&"act.give": 30.0, &"act.take": 30.0, &"act.hold_hands": 27.5, &"act.carry_back": 13.0}

static var _deeds: Dictionary[StringName, Deed] = {
	&"act.tear": Deed.new(12, To.NOBODY, From.ACTOR), &"act.tear_out": Deed.new(42, To.ACTOR, From.NOWHERE, PAPER), &"act.fold": Deed.new(30, To.SHUT, From.ACTOR, PAPER),
	&"act.give": Deed.new(42, To.TARGET, From.ACTOR), &"act.take": Deed.new(19, To.ACTOR, From.TARGET),
	&"act.pick_up": Deed.new(34, To.ACTOR, From.GROUND), &"act.put_down": Deed.new(37, To.GROUND, From.ACTOR),
	&"act.put_away": Deed.new(32, To.NOBODY, From.ACTOR), &"act.take_out": Deed.new(26, To.ACTOR, From.NOWHERE),
	&"act.pry": Deed.new(93, To.OPEN, From.LEAF), &"act.knock_over": Deed.new(19, To.FLOOR, From.TOP), &"act.close_door": Deed.new(24, To.SHUT, From.LEAF),
}


class Deed:
	extends RefCounted
	## Of the clip, 60 a second.
	var frame: float
	var to: To
	var from: From
	## Comes into the hands when nothing is named and they are empty.
	var usual_prop_id: StringName

	func _init(on_frame: float, goal: To, source: From, usual: StringName = &"") -> void:
		frame = on_frame
		to = goal
		from = source
		usual_prop_id = usual

	func get_second(speed: float) -> float:
		return frame / SideMotion.CLIP_FPS / speed


## Null for an action that moves no thing.
static func find(action_id: StringName) -> Deed:
	return _deeds.get(action_id)


## Whether a script may name a thing after the action.
static func takes_prop(action_id: StringName) -> bool:
	return _deeds.has(action_id) or _REACH.has(action_id)


## How far from the middle of a thing its actor stands, in stage units.
static func get_gap(action_id: StringName, actor: ScreenplayActor) -> float:
	return _REACH.get(action_id, 0.0) * _get_scale(actor)


## How far from each other two stand for it.
static func get_gap_between(action_id: StringName, actor: ScreenplayActor, other: ScreenplayActor) -> float:
	const USUAL: float = 24.0
	var reach: float = _BETWEEN.get(action_id, USUAL)
	return reach * (_get_scale(actor) + _get_scale(other)) if not BeastCasting.fits(other) else StageActions.get_talk_gap(actor, other)


# Stage units to one of the clips'.
static func _get_scale(actor: ScreenplayActor) -> float:
	var body := SideCasting.get_body(actor)
	return SidePuppet.UNIT * StagePuppet.get_own_scale(actor) * body.figure_scale * body.leg_scale
