class_name StagePuppet
extends Node2D
## The body of a StageActor: what is drawn and how it moves. The actor
## knows where it stands and what the script asks; a puppet knows how to
## show it. SidePuppet is a person, BeastPuppet an animal or a rider.
## Coordinates are stage units, the origin between the feet.
## [codeblock]
## var puppet := StagePuppet.make(actor, clock)
## [/codeblock]

## Sideways, or as the script had it turn from there.
enum Turn { ASIDE, TO_US, AWAY }

const FIGURE_SHADER: Shader = preload("res://Scenes/Stage/figure.gdshader")
const STONE_SEC: float = 0.4
const BIG_SCALE: float = 1.24
const SMALL_SCALE: float = 0.8

## 1 looks right, -1 left.
var facing: float = 1.0
var body_scale: float = 1.0
## How far it is turned to the camera, in degrees; see SideMotion.view_aim.
## Only people can be seen from before and behind.
var view_aim: float = 0.0:
	set(value):
		if value != view_aim:
			view_aim = value
			_turn_in_view()
## How much wider it is seen at the crown than at the feet.
var taper: float = 0.0:
	set(value):
		if value != taper:
			taper = value
			_lay_taper(value)
## How steeply it is looked down on, in degrees: above 0 it is drawn as it is
## seen from above.
var pitch: float = 0.0:
	set(value):
		if value != pitch:
			pitch = value
			_turn_in_view()
## Of its clips, beside the one they were drawn at. Walking and running go by
## the way covered instead.
var move_speed: float = 1.0
## Slow changes of colour, stepped by the actor.
var fades := StageFades.new()


## The puppet that suits the look of a screenplay's actor.
static func make(actor: ScreenplayActor, clock: Callable, own_scale: float) -> StagePuppet:
	if BeastCasting.fits(actor):
		# By path: most scripts have no animal, and need not load one.
		return load("res://Scenes/Stage/beast_puppet.gd").new(actor, clock, own_scale)
	return SidePuppet.new(actor, clock, own_scale)


## How large the script wants it. A child's body is small by itself.
static func get_own_scale(actor: ScreenplayActor) -> float:
	if actor.is_big:
		return BIG_SCALE
	return SMALL_SCALE if actor.is_small and actor.body_id != &"body.child" else 1.0


## Shows the action of a cue; `distance` to its target in stage units, below
## 0 without one.
func perform(_cue: ScreenplayCue, _distance: float) -> void:
	pass


## Starts walking or running for `cue.move_seconds`.
func start_moving(_cue: ScreenplayCue) -> void:
	pass


## How far ahead an action carries it before it comes back, in stage units.
func get_far(_cue: ScreenplayCue) -> float:
	return 0.0


func stop_moving() -> void:
	pass


## How much of the way is behind it once `part` (0..1) of `seconds` is over.
func ease_move(part: float, _seconds: float) -> float:
	return part


## How far an action has carried it to stay since this was last asked, in
## stage units: the actor stands there from now on.
func take_way() -> float:
	return 0.0


## Put at another place without a move.
func arrive(_x: float) -> void:
	pass


## Between the blows of a fight it stands on guard.
func set_fighting(_is_on: bool) -> void:
	pass


## Ends a gathering without its strike, or a blow before the weapon is put
## away: back to how it stands meanwhile.
func settle() -> void:
	pass


## Lets a gathered skill go.
func release() -> void:
	pass


## Holds a prop of the store; only people have the hands for it.
func carry(_carried: SideCarried) -> void:
	pass


## Sits down at a table or on a stool of the scene, or null; only people do.
func take_seat(_seat: SidePlace) -> void:
	pass


## Sits at a table that stands there, so it cannot turn round.
func is_at_table() -> bool:
	return false


## 0 on its feet, 1 once seated at that table.
func get_share_at_table() -> float:
	return 0.0


## What it paints besides itself has changed.
func touch() -> void:
	pass


## With its back to us, so what it holds is behind it.
func is_turned_away() -> bool:
	return false


## From the space of the prop it carries to its own.
func get_carried_place() -> Transform2D:
	return Transform2D(0.0, Vector2(0.0, get_chest_y()))


## Where the thing it carries ends, for what rises from there; its chest when
## it carries none.
func get_carried_end() -> Vector2:
	return Vector2(0.0, get_chest_y())


## Riding, told apart here so that films without animals never load them: a
## rider goes on as the horse and the person who were two until now,
func take_pair(_horse: StagePuppet, _person: StagePuppet) -> void:
	pass


## a horse as that of a pair,
func take_horse(_pair: StagePuppet) -> void:
	pass


## a person with the motion of who sat on it.
func take_motion(_motion: SideMotion) -> void:
	pass


## On its way to a later moment, with nobody looking: see
## SideMotion.is_hurried.
## Bends under somebody on its back from now on, or no more.
func set_bearing(_is_on: bool) -> void:
	pass


## Sits on the back of `bearer`; `share` 0 stands on its own feet. Every
## step anew, before it advances.
func ride(_bearer: StagePuppet, _share: float) -> void:
	pass


## Does its part of what somebody else does with it: takes what is given.
func answer(_action_id: StringName) -> void:
	pass


## Lets go of the hands it holds.
func part() -> void:
	pass


## Where hands meet, ahead and up from its feet in stage units.
func meet_at(_place: Vector2) -> void:
	pass


func set_hurried(_is_on: bool) -> void:
	pass


func get_rider_motion() -> SideMotion:
	return null


## A horse that somebody rides later, or did before.
func set_saddled(_is_on: bool) -> void:
	pass


func take_hit() -> void:
	pass


## A blow caught on the guard.
func take_blocked_hit() -> void:
	pass


## Free to gesture: nothing but breathing plays.
func is_calm() -> bool:
	return true


## In the middle of a move that should not be turned round.
func is_acting() -> bool:
	return false


func is_down() -> bool:
	return false


## Seconds between two footfalls now; 0 without any.
func get_step_sec() -> float:
	return 0.0


func set_mood(_mood_id: StringName) -> void:
	pass


## How the script had it turn. Animals and riders are only seen from the side.
func get_turn() -> Turn:
	return Turn.ASIDE


## 0 shut to 3 wide open.
func set_mouth(_level: int) -> void:
	pass


## A line is being said: between two words the mouth shuts.
func set_speaking(_is_speaking: bool) -> void:
	pass


func set_crying(_is_crying: bool) -> void:
	pass


func set_stone(_is_stone: bool) -> void:
	pass


## Dissolves from the feet up: `part` 0 all there to 1 gone.
func set_gone(part: float) -> void:
	modulate.a = 1.0 - part


## Its face goes red with anger, 0..1. Animals keep their coat.
func set_flush(_part: float) -> void:
	pass


## The same with dread, purple from the brow down.
func set_dread(_part: float) -> void:
	pass


## Gives it eyes of SideEyes; empty for its own.
func set_eyes(_eyes_id: StringName) -> void:
	pass


## What blows have left on its face. Animals show none.
func set_marks(_marks: Array[SideMark]) -> void:
	pass


## Where a mark's lump is, as get_eyes() counts.
func get_lump_place(_mark: SideMark) -> Vector2:
	return get_eyes()


## Of its skin, the skin's shade, its hair and its eyes.
func get_tones() -> PackedColorArray:
	return PackedColorArray([Color("f7d3b5"), Color("dda383"), Color("2b1f33"), Color("5a3a2a")])


## The top of the head, from its feet.
func get_crown() -> Vector2:
	return Vector2(0.0, get_head_y() - 8.0 * body_scale)


func get_coat_color() -> Color:
	return Color.WHITE


## Heights above the feet are negative; `get_head_y` follows a kneel or fall.
func get_head_y() -> float:
	return 0.0


## Between its eyes at this moment, from its feet.
func get_eyes() -> Vector2:
	return Vector2(facing * get_head_x(), get_head_y() * cos(deg_to_rad(pitch)))


## Beside a grown person's head.
func get_head_size() -> float:
	return body_scale


## The head at this moment, for a shot of nothing else: x is where
## the neck begins (up is negative), y how tall it is.
func get_head_span() -> Vector2:
	const TALL: float = 11.0
	return Vector2(get_head_y(), TALL * body_scale) * cos(deg_to_rad(pitch))


func get_chest_y() -> float:
	return 0.0


## How much farther than a person's it reaches from its middle to each side.
func get_extra_length() -> float:
	return 0.0


## How far ahead of its feet the face is.
func get_head_x() -> float:
	return 0.0


## Where its arrow or light leaves, from its feet.
func get_launch() -> Vector2:
	return Vector2(0.0, get_chest_y())


## The hand itself, whatever it holds.
func get_palm() -> Vector2:
	return get_launch()


## The way the blade went on its latest cut; null for who has none.
func get_swing() -> BladeSwing:
	return null


## One step of `delta` seconds, standing at `x` on the stage.
func advance(_delta: float, _x: float) -> void:
	pass


## Up to speed and down again over StageActions.RAMP_SEC each: see ease_move.
static func ease_ramps(part: float, seconds: float) -> float:
	var ramp := minf(StageActions.RAMP_SEC / seconds, 0.5)
	var end := 1.0 - ramp
	if part < ramp:
		return part * part / (2.0 * ramp * end)
	if part > end:
		return 1.0 - (1.0 - part) * (1.0 - part) / (2.0 * ramp * end)
	return (part - ramp / 2.0) / end


## The way its drawing looks on the screen: turned to the camera or away, it
## has no left or right.
func get_shown_facing() -> float:
	return 1.0 if absf(view_aim) > SideMotion.FACING_FROM_DEG else facing


## How far its face is turned to the camera: 1 straight at it, 0 aside, -1 away.
func get_frontness() -> float:
	return 0.0


func _lay_taper(_part: float) -> void:
	pass


# At once: the camera has cut, and the next picture is already the new view.
func _turn_in_view() -> void:
	pass


# Crown wider or narrower than the feet, `tall` in the figure's own units.
static func set_figure_taper(figure: CanvasItem, part: float, tall: float) -> void:
	if figure.material != null or part != 0.0:
		var material := _get_figure_material(figure)
		material.set_shader_parameter(&"tall", tall)
		material.set_shader_parameter(&"taper", part)


## Fades `figure` to stone or back.
func turn_to_stone(figure: CanvasItem, is_stone: bool) -> void:
	if figure.material != null or is_stone:
		fades.start(_get_figure_material(figure), ^"shader_parameter/stone", 1.0 if is_stone else 0.0, STONE_SEC)


## Shows `figure`, `tall` in its own units, without the `part` that has
## crumbled from the feet up.
func dissolve(figure: CanvasItem, part: float, tall: float = 100.0) -> void:
	if figure.material != null or part > 0.0:
		var material := _get_figure_material(figure)
		material.set_shader_parameter(&"tall", tall)
		material.set_shader_parameter(&"gone", part)


## Cuts `figure` off below the line `pit.z` between `pit.x` and `pit.y`, and
## below `pit.w` beside that, in its own units; nothing for ZERO.
static func show_pit(figure: CanvasItem, pit: Vector4) -> void:
	_get_figure_material(figure).set_shader_parameter(&"pit", pit)


# Made when first needed: a figure without one shares its draw call.
static func _get_figure_material(figure: CanvasItem) -> ShaderMaterial:
	if figure.material == null:
		var made := ShaderMaterial.new()
		made.shader = FIGURE_SHADER
		made.set_shader_parameter(&"stone", 0.0)
		made.set_shader_parameter(&"gone", 0.0)
		figure.material = made
	return figure.material
