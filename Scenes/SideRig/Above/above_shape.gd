class_name AboveShape
extends RefCounted
## How thick a type of character is all round, for the view from above: half
## its breadth and depth at shoulders, chest, waist and hips, and its limbs.
## The side view's painters know only what is seen from one side at a time.

## Half breadth (x) and depth (y).
var shoulder: Vector2
var chest: Vector2
var waist: Vector2
var hip: Vector2
## How far ahead of the spine chest and belly stand.
var bust: float
var belly: float = 0.0
## Shoulder, elbow, wrist.
var arm: Vector3
## Thigh, knee, ankle.
var leg: Vector3
var hand: float
var neck: float

static var _shapes: Dictionary[SideBody.Head, AboveShape] = {}


static func get_shape(kind: SideBody.Head) -> AboveShape:
	if not _shapes.has(kind):
		_shapes[kind] = _make(kind)
	return _shapes[kind]


static func _make(kind: SideBody.Head) -> AboveShape:
	match kind:
		SideBody.Head.MAN:
			return AboveShape.new([Vector2(16.0, 6.8), Vector2(14.4, 9.4), Vector2(10.4, 7.4), Vector2(10.8, 8.2)], 1.4, Vector3(5.2, 4.4, 3.4), Vector3(6.6, 5.0, 3.6), 3.3, 4.6)
		SideBody.Head.SCHOLAR:
			return AboveShape.new([Vector2(9.6, 5.0), Vector2(9.2, 6.8), Vector2(7.4, 5.4), Vector2(8.2, 6.4)], 0.6, Vector3(3.6, 3.2, 2.6), Vector3(5.0, 4.0, 2.9), 2.6, 3.0)
		SideBody.Head.CHILD:
			return AboveShape.new([Vector2(5.6, 3.8), Vector2(5.9, 5.2), Vector2(5.6, 5.2), Vector2(6.2, 5.4)], 0.4, Vector3(2.6, 2.3, 2.0), Vector3(3.6, 3.0, 2.3), 2.0, 2.4)
		SideBody.Head.STOUT:
			return AboveShape.new([Vector2(12.6, 7.6), Vector2(13.8, 11.0), Vector2(15.0, 14.0), Vector2(14.2, 13.0)], 2.0, Vector3(4.8, 4.2, 3.3), Vector3(6.4, 5.0, 3.6), 3.0, 4.6, 5.0)
		SideBody.Head.GAUNT:
			return AboveShape.new([Vector2(8.4, 4.4), Vector2(7.8, 5.4), Vector2(6.0, 4.4), Vector2(6.8, 5.0)], 0.4, Vector3(2.5, 2.2, 1.9), Vector3(3.8, 3.0, 2.3), 2.3, 2.6)
		SideBody.Head.OLD_MAN:
			return AboveShape.new([Vector2(9.6, 5.0), Vector2(9.6, 6.4), Vector2(8.4, 5.8), Vector2(8.6, 6.0)], 0.2, Vector3(3.3, 3.0, 2.4), Vector3(4.6, 3.9, 3.0), 2.5, 2.8)
		SideBody.Head.OLD_WOMAN:
			return AboveShape.new([Vector2(9.0, 5.0), Vector2(9.8, 7.0), Vector2(10.4, 7.8), Vector2(10.8, 8.2)], 0.8, Vector3(3.2, 2.9, 2.3), Vector3(4.8, 4.2, 3.2), 2.4, 2.8)
	return AboveShape.new([Vector2(8.6, 4.8), Vector2(8.4, 6.6), Vector2(6.4, 5.0), Vector2(8.2, 6.4)], 1.2, Vector3(3.3, 2.9, 2.4), Vector3(4.8, 3.9, 2.8), 2.4, 2.7)


func _init(rings: Array[Vector2], bust_out: float, arm_radii: Vector3, leg_radii: Vector3, hand_radius: float, neck_radius: float, belly_out: float = 0.0) -> void:
	shoulder = rings[0]
	chest = rings[1]
	waist = rings[2]
	hip = rings[3]
	bust = bust_out
	arm = arm_radii
	leg = leg_radii
	hand = hand_radius
	neck = neck_radius
	belly = belly_out
