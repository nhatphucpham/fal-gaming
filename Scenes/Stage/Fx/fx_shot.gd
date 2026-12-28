class_name FxShot
extends RefCounted
## One effect while it plays, as its painter sees it. Painters work in rig
## units around `at`: a grown figure is 100 tall, y grows downwards and the
## effect runs towards +x. Frame effects use the same units, `frame` being
## all there is to see.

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


func fit_stage(view: Rect2) -> void:
	var unit := SidePuppet.UNIT * size
	home = Transform2D(turn, Vector2(unit * side, unit), 0.0, place)
	frame = home.affine_inverse() * view


func get_opacity() -> float:
	if not effect.is_loop:
		return 1.0
	const FADE_SEC: float = 0.35
	return clampf(minf(time, seconds - time) / FADE_SEC, 0.0, 1.0)


func is_over() -> bool:
	return time >= seconds


## Still coming, all there or going, so that it has to be painted as often
## as the stage moves; a steady loop needs less.
func is_quick() -> bool:
	return not effect.is_loop
