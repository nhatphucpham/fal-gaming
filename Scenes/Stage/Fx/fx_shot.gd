class_name FxShot
extends RefCounted
## One effect while it plays, as its painter sees it. Painters work in rig
## units around `at`: a grown figure is 100 tall, y grows downwards and the
## effect runs towards +x. Frame effects use the same units, `frame` being
## all there is to see.

## How a blade strikes, for its slash and the wound; DRIP is a wound that is
## held, after the blow.
enum Blow { CUT, HEAVY, THRUST, DRIP }

## A blow may land as its cut begins; its blade is looked for until then.
const LATEST_BLADE_SEC: float = 0.2

var effect: StageEffect
## Where it happens, in stage units.
var place: Vector2
## Follows this actor, if any.
var actor: StageActor
## 1 runs to the right, -1 to the left.
var side: float = 1.0
var size: float = 1.0
## What flies looks where it goes, in radians.
var turn: float = 0.0
var colors: PackedColorArray
## Seconds since it began and until it ends, on its own clock, and how much
## faster than the stage's that clock goes.
var time: float = 0.0
var seconds: float
var pace: float = 1.0
## How far what flies goes.
var reach: float = 100.0
## How far below `place` the ground is.
var ground: float = 0.0
## Skin, its shade, hair and iris of whoever it is about.
var tones: PackedColorArray
var blow: Blow = Blow.CUT
## Whose blade it is the light of, and the way that blade went. Without one
## a slash is drawn by itself.
var striker: StageActor
var swing: BladeSwing
## The coat of whoever is struck.
var cloth: Color = Color("8a6455")
## Which of its forms it takes; neighbours of a kind differ.
var variant: int = 0
## The growth that drops off a head.
var mark: SideMark
## Of FxElement, what force is made of; empty for bare force.
var element_id: StringName = &""
## Came by itself with a feeling: small, and no comic signs.
var is_quiet: bool = false
## How far whoever it is on looks at the camera: 1 straight at it, 0 aside,
## -1 away.
var frontness: float = 0.0
## Of the head of whoever it is on, beside a grown one on the same body.
var head_size: float = 1.0
## From its place down to the feet it belongs to, in stage units.
var rise: float = 0.0
## Changing eyes without the close-up.
var is_brief: bool = false
## From the painter's units to those of the layer it paints on; set, with
## `frame`, by the layer before it calls the painter.
var home: Transform2D
## The whole picture, in the painter's units.
var frame: Rect2
## What focus lines point at, in units of the frame.
var focus: Vector2


## Paints over the frame of `pixels` instead of on the stage: the ground
## near y 0, x 0 in the middle.
func fit_frame(pixels: Vector2) -> void:
	const TALL: float = 178.0
	const WIDE: float = 110.0
	const BELOW: float = 34.0
	var unit := maxf(minf(pixels.y / TALL, pixels.x / WIDE), 0.01)
	var below := BELOW * maxf(1.0, pixels.y / unit / 200.0)
	home = Transform2D(0.0, Vector2(unit, unit), 0.0, Vector2(pixels.x / 2.0, pixels.y - below * unit))
	frame = home.affine_inverse() * Rect2(Vector2.ZERO, pixels)


## `seen`: how the camera sees what stands there; see StageLens.place.
func fit_stage(view: Rect2, seen: Transform2D) -> void:
	home = seen * _get_own()
	frame = home.affine_inverse() * view


## Along the way a blade went, or over its point when it thrust. Before it has
## gone far enough to tell, nothing happens.
func lay_on(blade: BladeSwing) -> void:
	const LEAST_LENGTH: float = 6.0
	const LEAST_STEPS: int = 8
	const BEHIND: float = 26.0
	if blade.get_length() < LEAST_LENGTH:
		return
	if not blade.is_thrust():
		swing = blade
		return
	if blade.tips.size() < LEAST_STEPS:
		# Every cut begins like a thrust.
		return
	var foot := place.y + ground * SidePuppet.UNIT * size
	var way := blade.get_direction()
	blow = Blow.THRUST
	striker = null
	place = blade.tips[-1] - way * BEHIND * SidePuppet.UNIT
	ground = (foot - place.y) / (SidePuppet.UNIT * size)
	side = -1.0 if way.x < 0.0 else 1.0
	turn = way.angle() if side > 0.0 else (-way).angle()


## Whether the light of a blade is still to come.
func awaits_blade() -> bool:
	const LONGEST_SEC: float = 0.07
	return striker != null and swing == null and time < LONGEST_SEC


## Points of the stage in the painter's units.
func to_own(points: PackedVector2Array) -> PackedVector2Array:
	return _get_own().affine_inverse() * Transform2D(0.0, Vector2(-place.x, 0.0)) * points


# From the painter's units to the stage, x from the effect's place.
func _get_own() -> Transform2D:
	var unit := SidePuppet.UNIT * size
	return Transform2D(turn, Vector2(unit * side, unit), 0.0, Vector2(0.0, place.y))


## Before it is painted: the camera may have cut since it began.
func look_at_actor() -> void:
	if actor != null:
		frontness = actor.puppet.get_frontness()


## Nothing of the face shows.
func is_from_behind() -> bool:
	const AWAY: float = -0.4
	return frontness < AWAY


## One of `count` forms, by turns.
func get_form(count: int) -> int:
	return posmod(variant, count)


func get_seed() -> float:
	return variant * 37.0


func get_opacity() -> float:
	if not effect.is_loop:
		return effect.strength
	const FADE_SEC: float = 0.35
	return effect.strength * clampf(minf(time, seconds - time) / FADE_SEC, 0.0, 1.0)


func is_over() -> bool:
	return time >= seconds


## Still coming, all there or going, so that it has to be painted as often
## as the stage moves; a steady loop needs less.
func is_quick() -> bool:
	return not effect.is_loop
