class_name PropLook
extends RefCounted
## How one prop is to be painted at this moment: the colour the script asks
## for, the time of the stage and the way the ground is seen.
## [codeblock]
## var look := PropLook.new()
## look.color = Color("3d5a94")
## PropCatalog.paint(&"prop.brocade_coat", brush, look)
## [/codeblock]

## How much of its depth a thing on the ground shows from the stage's side.
const SIDE_LYING: float = 0.3

## NO_COLOR for the prop's own.
var color := ScreenplayActor.NO_COLOR
## On the stage's clock, for flames and smoke.
var seconds: float = 0.0
## Of depths on the ground.
var lying: float = SIDE_LYING
## Painted on a figure that is shown mirrored: writing is turned back.
var is_mirrored: bool = false
var is_held: bool = false
## Held: how far its right end points to us, -1..1; its back is shown.
var end: float = 0.0
var is_turned_away: bool = false
## Held, for one that shows several faces: a unit to its right, along its top
## and out of its top as they are seen, and how far each of these points to us.
var ways := PackedVector2Array([Vector2.RIGHT, Vector2.UP, Vector2.ZERO])
var nearness := Vector3(0.0, 0.0, 1.0)
## From where one with a drawing for each side is seen: a view of PropPack.
var seen: StringName = PropPack.SIDE
## Held: how far its holder is turned to us, in degrees.
var aim: float = 0.0
## Only what lies over the hand is wanted.
var is_over: bool = false
## Of a thing with a lid or a door, 0..1.
var opening: float = 0.0
## Held: how much of its width is seen, 0..1.
var spread: float = 1.0
## Held aslant: lines are to be this much wider to look as wide as others.
var line: float = 1.0
## Sine of how steeply it is looked down on: round things show their inside.
var tilt: float = 0.0
## Standing, for a row that is `solid`: the eye that looks along the stage,
## null from elsewhere; and how much is left of heights, seen from above.
var eye: PropEye
var upright: float = 1.0
## A stool that has to reach higher, by so much.
var raised: float = 0.0


func _init(asked_color := ScreenplayActor.NO_COLOR) -> void:
	color = asked_color


## The colour asked for, or `usual`.
func get_color(usual: Color) -> Color:
	return color if color.a > 0.0 else usual


## How much of its height is left when it is looked down on.
func get_flat() -> float:
	return sqrt(maxf(1.0 - tilt * tilt, 0.0))


## From a place on the ground, x along the stage and y towards us, to the
## picture.
func lay(points: PackedVector2Array) -> PackedVector2Array:
	if eye != null:
		var seen := PackedVector2Array()
		for point: Vector2 in points:
			seen.append(eye.see(Vector3(point.x, 0.0, point.y)))
		return seen
	return Transform2D(0.0, Vector2(1.0, lying), 0.0, Vector2.ZERO) * points


## Where a point of a solid thing is seen: x along the stage, y up, z to us.
func see(point: Vector3) -> Vector2:
	if eye != null:
		return eye.see(point)
	return Vector2(point.x, point.z * lying - point.y * upright)
