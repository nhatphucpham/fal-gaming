class_name StagePuppet
extends Node2D
## The body of a StageActor: what is drawn and how it moves. The actor
## knows where it stands and what the script asks; a puppet knows how to
## show it. BoardPuppet is the board's figure, SidePuppet the side-view rig.
## Coordinates are stage units, the origin between the feet.
## [codeblock]
## var puppet := StagePuppet.make(actor, clock)
## [/codeblock]

const STONE_TINT := Color(0.62, 0.66, 0.72)
const STONE_SEC: float = 0.4

## 1 looks right, -1 left.
var facing: float = 1.0
var body_scale: float = 1.0


## The puppet that suits the look of a screenplay's actor.
static func make(actor: ScreenplayActor, clock: Callable, own_scale: float) -> StagePuppet:
	return SidePuppet.new(actor, clock, own_scale) if SideCasting.fits(actor) else BoardPuppet.new(actor, clock, own_scale)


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


func set_stone(is_stone: bool) -> void:
	create_tween().tween_property(self, "modulate", STONE_TINT if is_stone else Color.WHITE, STONE_SEC)


## Dissolves from the feet up: `part` 0 all there to 1 gone.
func set_gone(part: float) -> void:
	modulate.a = 1.0 - part


## Gives it eyes of SideEyes; empty for its own.
func set_eyes(_eyes_id: StringName) -> void:
	pass


## The middle and radius (z) of each open eye that shows, from its feet.
func get_eye_spots() -> PackedVector3Array:
	return PackedVector3Array()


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


func get_chest_y() -> float:
	return 0.0


## Where its arrow or light leaves, from its feet.
func get_launch() -> Vector2:
	return Vector2(0.0, get_chest_y())


## One step of `delta` seconds, standing at `x` on the stage.
func advance(_delta: float, _x: float) -> void:
	pass
