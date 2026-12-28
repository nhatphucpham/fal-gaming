class_name BirdKind
extends RefCounted
## The measures of one kind of bird, read from BirdKinds: an egg for a body,
## a neck of many joints, legs that bend backwards. Angles are in radians.

## `chicken`, `duck` or `heron`: see BirdHead.
var head_id: StringName
## `sickle`, `fan` or `short`.
var tail_id: StringName
## Width of the ink line.
var line: float
## What poses are measured in.
var unit: float
## Long legged and long necked.
var is_wader: bool = false
var is_webbed: bool = false
var is_waddling: bool = false
var can_swim: bool = false
var can_fly: bool = false

## The egg: its middle, half its length and height, its tilt.
var middle: Vector2
var half: Vector2
var tilt: float

var hip: Vector2
var thigh: float
var shank: float
var shank_radius: float
var toe: float
## How far apart the two legs stand.
var gap: float

## From the middle of the egg.
var neck_at: Vector2
var neck_angle: float
var neck_length: float
var neck_curve: float
var neck_radii: PackedFloat32Array
var head_size: float

var wing_at: Vector2
## Folded.
var wing_size: Vector2
## Spread, from shoulder to tip.
var span: float

## Stride in rig units and length in frames at 60 a second, by gait.
var gaits: Dictionary[StringName, Vector2] = {}


func _init(values: Dictionary) -> void:
	for field: String in values:
		assert(field in self, "BirdKind: there is no measure %s" % field)
		if field == "gaits":
			gaits.assign(values[field])
		else:
			set(field, values[field])


## From the middle of the head to the tip of the beak.
func get_beak_length() -> float:
	const OF_WADER: float = 18.2
	const OF_OTHERS: float = 9.0
	return (OF_WADER if is_wader else OF_OTHERS) * get_head_scale()


## Heads are drawn for this size.
func get_head_scale() -> float:
	const DRAWN: float = 3.6
	return head_size / DRAWN


## Of the head's middle above the ground, standing.
func get_height() -> float:
	return -BirdFrame.new(self, BirdPose.new()).head.origin.y
