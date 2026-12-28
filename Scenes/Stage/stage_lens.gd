class_name StageLens
extends RefCounted
## Where the camera stands around the stage, and so where things on the
## ground are seen. The stage is a line of x with a little room before and
## behind it; from its side a character is seen where it stands. Looking
## along the line, x becomes distance: what is farther is smaller and nearer
## to the horizon. From above, heights shrink
## and figures have a drawing of their own (AbovePainter).
## [codeblock]
## lens.look(&"angle.behind", 1.0)
## lens.eye_x = walker.position.x
## puppet_transform = lens.place(other.position.x, 26.0)
## [/codeblock]

enum Kind { SIDE, ALONG, ABOVE }

const SIDE_ANGLE: StringName = &"angle.side"
## `aim`: how far figures are turned to the camera (SideMotion.view_aim);
## `towards`: 1 looks the way the character goes, -1 back at them. `pitch`:
## how steeply it looks down, in degrees; `taper`: how much wider a side view
## is at the crown than at the feet. `room`: how much wider than from the side a
## shot is. `anchor`: where the feet are on the screen, when not where they
## always are.
const ANGLES: Dictionary[StringName, Dictionary] = {
	SIDE_ANGLE: {},
	&"angle.quarter": {"aim": 45.0},
	&"angle.front": {"kind": Kind.ALONG, "towards": -1.0},
	&"angle.behind": {"kind": Kind.ALONG, "towards": 1.0},
	&"angle.high": {"kind": Kind.ABOVE, "pitch": 40.0, "room": 1.15, "anchor": 0.62},
	&"angle.top": {"kind": Kind.ABOVE, "pitch": 58.0, "room": 1.7, "anchor": 0.54},
	&"angle.low": {"taper": -0.3, "room": 0.94, "anchor": 0.95},
}
## Along the stage: from the eye to whom it looks at, and how high the eye
## is, which is where the horizon lies.
const FAR_OFF: float = 150.0
const EYE_Y: float = -56.0
## Nearer to the eye than this things are not shown.
const NEAREST: float = 62.0
## How deep a figure is beside its height, as far as it shows from above.
const FIGURE_DEEP: float = 0.22

var angle_id: StringName = SIDE_ANGLE
var kind: Kind = Kind.SIDE
## The way along x the camera looks: 1 to the right.
var way: float = 1.0
## Whom it looks at stands here.
var eye_x: float = 0.0
## In degrees; above 0 figures are seen from above.
var pitch: float = 0.0
## Heights and depths as seen from above.
var upright: float = 1.0
var lying: float = 0.0
## The same for a standing figure: it is not flat, and its head is nearer to
## the eye than its feet.
var figure_tall: float = 1.0
var taper: float = 0.0
var room: float = 1.0
## Below 0: where the feet always are.
var anchor: float = -1.0

var _aim: float = 0.0


## `facing`: the way whom it looks at goes or looks, 1 to the right.
func look(id: StringName, facing: float = 1.0) -> void:
	var angle: Dictionary = ANGLES.get(id, {})
	angle_id = id if ANGLES.has(id) else SIDE_ANGLE
	kind = angle.get("kind", Kind.SIDE)
	way = facing * float(angle.get("towards", 1.0))
	pitch = angle.get("pitch", 0.0)
	upright = cos(deg_to_rad(pitch))
	lying = sin(deg_to_rad(pitch))
	figure_tall = upright + FIGURE_DEEP * lying
	taper = angle.get("taper", 0.0)
	room = angle.get("room", 1.0)
	anchor = angle.get("anchor", -1.0)
	_aim = angle.get("aim", 0.0)


## The stage from its side, as it is drawn.
func is_flat() -> bool:
	return kind == Kind.SIDE


func is_along() -> bool:
	return kind == Kind.ALONG


## How far a figure that looks to `facing` is turned to the camera.
func get_aim(facing: float) -> float:
	if kind == Kind.ALONG:
		return -90.0 if facing * way > 0.0 else 90.0
	return _aim


## How much larger than whom it looks at a thing at `x` is seen; 0 when it
## is not in front of the camera.
func get_size(x: float) -> float:
	if kind != Kind.ALONG:
		return 1.0
	var far := FAR_OFF + (x - eye_x) * way
	return FAR_OFF / far if far >= NEAREST else 0.0


## From the space of a thing standing at `x`, `aside` to the right of the
## stage's line, to the picture, in stage units.
func place(x: float, aside: float = 0.0) -> Transform2D:
	match kind:
		Kind.ALONG:
			var size := get_size(x)
			return Transform2D(0.0, Vector2(size, size), 0.0, Vector2(aside * size, EYE_Y * (1.0 - size)))
		Kind.ABOVE:
			return Transform2D(0.0, Vector2(1.0, upright), 0.0, Vector2(x, aside * lying))
	return Transform2D(0.0, Vector2(x, 0.0))


## The same for a figure, which is drawn as it is seen from above.
func place_figure(x: float, aside: float = 0.0) -> Transform2D:
	if kind == Kind.ABOVE:
		return Transform2D(0.0, Vector2(x, aside * lying))
	return place(x, aside)
