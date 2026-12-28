class_name StagePuppet
extends Node2D
## The body of a StageActor: what is drawn and how it moves. The actor
## knows where it stands and what the script asks; a puppet knows how to
## show it. SidePuppet is a person, BeastPuppet an animal or a rider.
## Coordinates are stage units, the origin between the feet.
## [codeblock]
## var puppet := StagePuppet.make(actor, clock)
## [/codeblock]

const STONE_SHADER: Shader = preload("res://Scenes/Stage/stone.gdshader")
const STONE_SEC: float = 0.4
const BIG_SCALE: float = 1.24
const SMALL_SCALE: float = 0.8

## 1 looks right, -1 left.
var facing: float = 1.0
var body_scale: float = 1.0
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


## Ends a gathering without its strike.
func settle() -> void:
	pass


## Lets a gathered skill go.
func release() -> void:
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


## 0 shut to 3 wide open.
func set_mouth(_level: int) -> void:
	pass


func set_crying(_is_crying: bool) -> void:
	pass


func set_stone(_is_stone: bool) -> void:
	pass


func get_coat_color() -> Color:
	return Color.WHITE


## Heights above the feet are negative; `get_head_y` follows a kneel or fall.
func get_head_y() -> float:
	return 0.0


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


## Fades `figure` to stone or back.
func turn_to_stone(figure: CanvasItem, is_stone: bool) -> void:
	if figure.material == null:
		if not is_stone:
			return
		var stone := ShaderMaterial.new()
		stone.shader = STONE_SHADER
		stone.set_shader_parameter(&"amount", 0.0)
		figure.material = stone
	fades.start(figure.material, ^"shader_parameter/amount", 1.0 if is_stone else 0.0, STONE_SEC)
