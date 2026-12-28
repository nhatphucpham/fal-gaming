class_name BeastKind
extends RefCounted
## The measures of one four-legged kind, read from BeastKinds. The body hangs
## on a line from `rump` to `chest`; `top` and `low` say how far back and
## belly are from it (x: 0 rump to 1 chest). Angles are in radians.


## A pair of legs.
class Limb:
	extends RefCounted
	## The foot's place from the joint it hangs on, and how far apart the two
	## stand.
	var offset: float
	var spread: float
	## Hind: thigh, shin, cannon. Fore: forearm, cannon.
	var bones: PackedFloat32Array
	## Where the hind cannon leans when the foot is below the hip.
	var cannon: float
	## From ankle to toe.
	var foot: Vector2
	## Size of the paw or hoof.
	var paw: float
	## Half thickness at the root, the upper joint, the muscle, the lower
	## joint, the cannon and the ankle.
	var radii: PackedFloat32Array
	## Of clawed kinds: from the shoulder to the elbow. 0: hidden in the body.
	var upper_arm: float = 0.0

	func _init(values: Dictionary) -> void:
		for field: String in values:
			set(field, values[field])

	func get_length() -> float:
		var length := 0.0
		for bone: float in bones:
			length += bone
		return length


var head_id: StringName
var is_hoofed: bool
var is_cloven: bool = false
var has_dewlap: bool = false
## Width of the ink line.
var line: float
## What poses are measured in: 1 is a horse.
var unit: float
var head_size: float
var head_length: float

var rump: Vector2
var chest: Vector2
var hip: Vector2
var elbow: Vector2
var shoulder: Vector2
## Top of the shoulder blade, of clawed kinds.
var blade := Vector2.INF

## Hock and elbow stay this high above the ground.
var hock_min: float
var elbow_min: float
## Far feet stand a little higher, further away.
var far_up: float
var gap: float
## How far the rump sticks out behind.
var butt: float
## How much a walking clawed kind lowers its chest and head.
var sink: float = 0.0
var prowl: float = 0.0

var top: PackedVector2Array
var low: PackedVector2Array

var neck_at: Vector2
var neck_angle: float
var neck_length: float
var neck_curve: float
var neck_radii: PackedFloat32Array
## Where back and belly go over into the neck.
var neck_from: float
var neck_to: float
var head_angle: float

var hind: Limb
var fore: Limb

var tail_id: StringName
var tail_at: Vector2
var tail_length: float
var tail_width: float
## Angles at root and tip, hanging and raised.
var tail_low: Vector2
var tail_high: Vector2
var tail_sway: float
var tail_curl: float = 0.0
var tail_end: float = 0.8

## Goes everywhere in bounds, however slowly.
var is_hopping: bool = false
## Stride in rig units and length in frames at 60 a second, by gait.
var gaits: Dictionary[StringName, Vector2] = {}


func _init(values: Dictionary) -> void:
	for field: String in values:
		var value: Variant = values[field]
		if field == "hind" or field == "fore":
			set(field, Limb.new(value))
		elif field == "gaits":
			gaits.assign(value)
		else:
			assert(field in self, "BeastKind: there is no measure %s" % field)
			set(field, value)


## Horses and deer: the head is carried high and reaches far down.
func has_long_neck() -> bool:
	return head_id in [&"horse", &"deer"]


## Height of the withers above the ground.
func get_height() -> float:
	return -chest.y + BeastCurve.profile(top, 0.8)


func get_body_length() -> float:
	return chest.x - rump.x
