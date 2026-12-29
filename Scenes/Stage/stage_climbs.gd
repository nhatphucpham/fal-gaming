class_name StageClimbs
extends RefCounted
## Which actions climb which things, where on the stage somebody begins and
## where they are afterwards. StageTimeline plans with it, SidePuppet shows
## it; the props themselves are PropCatalog's.
## [codeblock]
## var climb := StageClimbs.find(&"act.climb_over")
## var from := climb.get_start(prop_x, 1.0, actor)
## [/codeblock]

## What is done with a prop: PropCatalog.Row.climb_id.
const ON: StringName = &"climb.on"
const OVER: StringName = &"climb.over"
const DOWN: StringName = &"climb.down"


class Climb:
	extends RefCounted
	var climb_id: StringName
	var clip_id: StringName
	## The one there is when the script puts none on the stage.
	var usual_prop_id: StringName
	## Which way the climber looks: 1 right, -1 left, 0 to where they go.
	var way: float

	func _init(kind: StringName, clip: StringName, prop: StringName, looks: float = 0.0) -> void:
		climb_id = kind
		clip_id = clip
		usual_prop_id = prop
		way = looks

	## Where `actor` stands to begin at a prop at `prop_x`, looking `facing`.
	func get_start(prop_id: StringName, prop_x: float, facing: float, actor: ScreenplayActor) -> float:
		if clip_id == &"clip.climb_out":
			return get_middle(prop_id, prop_x)
		return _get_x(SideClimbClips.WAYS[clip_id][0][2]["x"], prop_id, prop_x, facing, actor)

	## And where they are when it is done.
	func get_end(prop_id: StringName, prop_x: float, facing: float, actor: ScreenplayActor) -> float:
		return get_end_of(clip_id, prop_id, prop_x, facing, actor)

	static func get_end_of(clip: StringName, prop_id: StringName, prop_x: float, facing: float, actor: ScreenplayActor) -> float:
		var last := Vector2.ZERO
		for key: Array in SideClimbClips.WAYS[clip]:
			last = key[2].get("x", last)
		return _get_x(last, prop_id, prop_x, facing, actor)

	static func get_middle(prop_id: StringName, prop_x: float) -> float:
		return prop_x + PropCatalog.get_row(prop_id).ledge.get_center().x * SidePuppet.UNIT

	static func _get_x(place: Vector2, prop_id: StringName, prop_x: float, facing: float, actor: ScreenplayActor) -> float:
		var half := PropCatalog.get_row(prop_id).ledge.size.x / 2.0 * SidePuppet.UNIT
		var body := SideCasting.get_body(actor)
		var own := SidePuppet.UNIT * StagePuppet.get_own_scale(actor) * body.figure_scale * SideClimb.get_unit(body)
		return get_middle(prop_id, prop_x) + facing * (place.x * half + place.y * own)


static var _climbs: Dictionary[StringName, Climb] = {
	&"act.climb_on": Climb.new(ON, &"clip.climb_on", &"prop.stone_elephant", 1.0),
	&"act.climb_over": Climb.new(OVER, &"clip.climb_over", &"prop.wall"),
	&"act.climb_down": Climb.new(DOWN, &"clip.climb_down", &"prop.cellar", 1.0),
	&"act.climb_out": Climb.new(DOWN, &"clip.climb_out", &"prop.cellar", -1.0),
}


## Null for an action that climbs nothing.
static func find(action_id: StringName) -> Climb:
	return _climbs.get(action_id)


## For the figure of `scale` stage units a rig unit that stands at `x`.
static func make_way(cue: ScreenplayCue, x: float, facing: float, scale: float) -> SideClimb:
	var row := PropCatalog.get_row(cue.climbed_id)
	var middle := (Climb.get_middle(cue.climbed_id, cue.climbed_x) - x) * facing
	return SideClimb.new(middle / scale, row.ledge.size.x / 2.0 * SidePuppet.UNIT / scale, row.ledge.size.y * SidePuppet.UNIT / scale)
