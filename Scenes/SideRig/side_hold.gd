class_name SideHold
extends RefCounted
## How one prop of the store is held: where it is before the chest, how it
## lies there, and what each hand does to it. All of it is in space, so the
## same hold is right from the side, from the front and from behind, and on
## every body. A prop has two: how it is carried, and what is done with it
## (given, played, lifted for its light). A new one is an entry in `_make`.
## [codeblock]
## var hold := SideHold.get_hold(&"prop.lute", SideHold.CARRIED)
## [/codeblock]
##
## Directions are x ahead, y up, z to the near side, unless a hand says that
## they are the prop's own: x and y as it is drawn (y up), z out of its face.

enum Shape { ROUND, ROD, PLATE, BOX } ## The same from all around; long; flat; lying, with a top and sides.
## How far each kind of hand bends its fingers.
enum Kind { FLAT, CUP, FIST, PINCH, HOOK, PLUCK }

const CARRIED: int = 0
const USED: int = 1


class Hand:
	extends RefCounted
	var kind: Kind
	## Where it holds, in the drawing's own space; z out of its face.
	var at: Vector3
	var fingers: Vector3
	var palm: Vector3
	## From there to the middle of the hand: half the thing's thickness.
	var gap: float
	var is_own: bool = false
	## Where the elbow points, near side to z.
	var elbow := Vector3(-0.5, -1.0, 0.45)

	func _init(how: Kind, where: Vector3, way: Vector3, facing: Vector3, thick: float) -> void:
		kind = how
		at = where
		fingers = way.normalized()
		palm = (facing - fingers * facing.dot(fingers)).normalized()
		gap = thick

	func own() -> Hand:
		is_own = true
		return self

	func bent(way: Vector3) -> Hand:
		elbow = way
		return self


var shape: Shape
## Of `pivot`, a point of the drawing, from the middle of the chest.
var at: Vector3
var pivot: Vector2
## A rod's way from left to right as drawn; a plate's way up; on a box the
## way from its near edge to the far one, for who reads its top.
var axis := Vector3.UP
## The same turned to us: a long thing seen from its end tells nothing.
var front_axis := Vector3.UP
## Where a plate's face looks, in degrees from ahead to the near side: seen
## from the side, and from the front.
var facing := Vector2(50.0, 10.0)
## Near and far, null for a hand that stays free.
var hands: Array[Hand] = [null, null]
## Lies on the forearms, so it is before them.
var is_on_arms: bool = false
## Hangs from the hand and swings.
var is_hanging: bool = false
## Of a box: half of its top, across and along.
var half := Vector2(12.4, 8.4)
## Its drawing shows by itself how much of its length is seen.
var has_ends: bool = false

## Who may need a hold of their own: a child, and somebody with a belly.
const ANYBODY: StringName = &"anybody"
const CHILD: StringName = &"child"
const STOUT: StringName = &"stout"
const BUILDS: Array[StringName] = [ANYBODY, CHILD, STOUT]

static var _holds: Dictionary[StringName, Array] = {}
static var _spare_holds: Dictionary[StringName, Array] = {}
## By build and prop, for those of BUILDS after the first.
static var _own_holds: Dictionary[StringName, Dictionary] = {}


func _init(as_shape: Shape, where: Vector3, held_at: Vector2, near: Hand, far: Hand) -> void:
	shape = as_shape
	at = where
	pivot = held_at
	hands = [near, far]


func along(way: Vector3) -> SideHold:
	axis = way.normalized()
	front_axis = axis
	return self


func turned(way: Vector3) -> SideHold:
	front_axis = way.normalized()
	return self


func faced(from_side: float, from_front: float) -> SideHold:
	facing = Vector2(from_side, from_front)
	return self


func on_arms() -> SideHold:
	is_on_arms = true
	return self


func hanging() -> SideHold:
	is_hanging = true
	return self


func with_ends() -> SideHold:
	has_ends = true
	return self


func sized(across: float, along_it: float) -> SideHold:
	half = Vector2(across, along_it)
	return self


static func has(id: StringName) -> bool:
	return _get_holds().has(id)


## `is_spare`: for one hand alone, because the other one has a weapon.
static func get_hold(id: StringName, which: int, build: StringName = ANYBODY, is_spare: bool = false) -> SideHold:
	if is_spare:
		if _spare_holds.is_empty():
			_spare_holds = _make_spare()
		if _spare_holds.has(id):
			return _spare_holds[id][which]
	var own: Array = _get_own_holds().get(build, {}).get(id, [])
	return (own if not own.is_empty() else _get_holds()[id])[which]


static func get_build(body: SideBody) -> StringName:
	return CHILD if body.is_harmless else (STOUT if body.has_belly else ANYBODY)


## For a prop from a file: how it is carried and used; empty for none.
static func put_hold(id: StringName, build: StringName, both: Array) -> void:
	var holds: Dictionary = _get_holds() if build == ANYBODY else _get_own_holds()[build]
	if both.is_empty():
		holds.erase(id)
	else:
		holds[id] = both


## What `put_hold` would need to put it back, by build.
static func list_holds(id: StringName) -> Dictionary[StringName, Array]:
	var found: Dictionary[StringName, Array] = {}
	for build: StringName in BUILDS:
		var holds: Dictionary = _get_holds() if build == ANYBODY else _get_own_holds()[build]
		found[build] = holds.get(id, [])
	return found


static func _get_holds() -> Dictionary[StringName, Array]:
	if _holds.is_empty():
		_holds = _make()
	return _holds


static func _get_own_holds() -> Dictionary[StringName, Dictionary]:
	if _own_holds.is_empty():
		_own_holds = {CHILD: _make_for_children(), STOUT: _make_for_the_stout()}
	return _own_holds


static func _hand(kind: Kind, at: Vector3, fingers: Vector3, palm: Vector3, gap: float) -> Hand:
	return Hand.new(kind, at, fingers, palm, gap)


static func _make() -> Dictionary[StringName, Array]:
	const UP := Vector3(0, 1, 0)
	const OUT := Vector3(0, 0, 1)
	const LOW_NEAR := Vector3(0.93, 0.0, -0.36)
	const LOW_FAR := Vector3(0.93, 0.0, 0.36)
	## Lying over both hands, with one end to the near side.
	const ACROSS := Vector3(0.16, 0.0, -0.987)
	var wide := Vector3(-0.2, -0.75, 1.0)
	var far_elbow := Vector3(-0.3, -1.0, 0.5)
	var low := Vector3(0.1, -1.0, 0.0)
	return {
		# Its round body rests on the near hand, the far one has the neck.
		&"prop.lute": [
			SideHold.new(Shape.PLATE, Vector3(13, -15, 2), Vector2(0, -15),
				_hand(Kind.CUP, Vector3(-5, -1.5, 0), Vector3(0.9, 0.0, -0.4), UP, 1.0),
				_hand(Kind.FIST, Vector3(0, -45, 0), Vector3(1, 0, 0), OUT, 1.9).own().bent(wide)).along(Vector3(0.42, 0.9, -0.1)).turned(Vector3(0.3, 0.86, -0.42)).faced(58, 12),
			SideHold.new(Shape.PLATE, Vector3(9, -15, 8), Vector2(0, -15),
				_hand(Kind.PLUCK, Vector3(-1, -17, 0), Vector3(0.75, 0.35, 0.0), Vector3(0, 0, -1), 2.6).own().bent(Vector3(-1.0, -0.3, 0.9)),
				_hand(Kind.CUP, Vector3(1.0, -47, 0), Vector3(-1, 0.0, 0.15), Vector3(-0.3, 0, -1), 1.6).own().bent(far_elbow)).along(Vector3(0.8, 0.46, -0.38)).turned(Vector3(0.36, 0.5, -0.78)).faced(55, 10),
		],
		# Too tall for one arm: upright before the body, embraced.
		&"prop.big_lute": [
			SideHold.new(Shape.PLATE, Vector3(14, -27, 2), Vector2(0, -20),
				_hand(Kind.FLAT, Vector3(-4, -22, 0), Vector3(0.95, 0.2, 0.0), Vector3(0, 0, -1), 1.5).own().bent(Vector3(-1.0, -0.5, 0.7)),
				_hand(Kind.FIST, Vector3(0, -56, 0), Vector3(1, 0, 0), OUT, 2.3).own().bent(wide)).along(Vector3(0.24, 0.97, -0.05)).turned(Vector3(0.2, 0.92, -0.34)).faced(58, 12),
			SideHold.new(Shape.PLATE, Vector3(9, -18, 9), Vector2(0, -18),
				_hand(Kind.PLUCK, Vector3(-1, -20, 0), Vector3(0.75, 0.35, 0.0), Vector3(0, 0, -1), 2.6).own().bent(Vector3(-1.0, -0.3, 0.9)),
				_hand(Kind.CUP, Vector3(1.0, -55, 0), Vector3(-1, 0.0, 0.15), Vector3(-0.3, 0, -1), 1.8).own().bent(far_elbow)).along(Vector3(0.7, 0.62, -0.36)).turned(Vector3(0.32, 0.62, -0.72)).faced(55, 10),
		],
		# In its cloth, like a child in one's arms.
		&"prop.wrapped_lute": [
			SideHold.new(Shape.PLATE, Vector3(13, -12, 1), Vector2(0, -22),
				_hand(Kind.CUP, Vector3(6, -4, 0), Vector3(0.9, 0.15, -0.4), UP, 2.0),
				_hand(Kind.CUP, Vector3(0, -45, 0), Vector3(1, 0, 0), OUT, 4.0).own().bent(low)).along(Vector3(0.62, 0.76, -0.2)).turned(Vector3(0.36, 0.72, -0.6)).faced(58, 14).on_arms(),
			SideHold.new(Shape.PLATE, Vector3(21, -4, 0), Vector2(0, -26),
				_hand(Kind.CUP, Vector3(7.6, -16, 0), LOW_NEAR, UP, 0.8),
				_hand(Kind.CUP, Vector3(5.5, -46, 0), LOW_FAR, UP, 1.5)).along(Vector3(0.72, 0.12, -0.68)).turned(Vector3(0.3, 0.12, -0.94)).faced(50, 10).on_arms(),
		],
		# Rolled up under the arm; given lying on both hands.
		&"prop.mat": [
			SideHold.new(Shape.ROD, Vector3(3, -13, 12), Vector2.ZERO,
				_hand(Kind.CUP, Vector3(13, 0, 0), Vector3(0.7, -0.1, -0.7), Vector3(0, 0.9, -0.45), 6.4).bent(Vector3(-0.8, -0.7, 0.9)),
				null).along(Vector3(0.995, 0.07, -0.06)).with_ends(),
			SideHold.new(Shape.ROD, Vector3(20, -5, 0), Vector2.ZERO,
				_hand(Kind.CUP, Vector3(-9, 0, 0), LOW_NEAR, UP, 6.2),
				_hand(Kind.CUP, Vector3(9, 0, 0), LOW_FAR, UP, 6.2)).along(ACROSS).with_ends().on_arms(),
		],
		# Glass: one hand under its foot, the other round its neck.
		&"prop.glass_vase": [
			SideHold.new(Shape.ROUND, Vector3(15, -18, 0), Vector2.ZERO,
				_hand(Kind.FLAT, Vector3(-0.5, 0, 0), Vector3(0.95, 0.0, -0.3), UP, 1.1),
				_hand(Kind.CUP, Vector3(-0.5, -20.5, 0), Vector3(0.95, 0.2, -0.1), OUT, 2.8).bent(wide)).on_arms(),
			SideHold.new(Shape.ROUND, Vector3(24, -13, 0), Vector2.ZERO,
				_hand(Kind.FLAT, Vector3(-0.5, 0, 0), Vector3(0.95, 0.0, -0.3), UP, 1.1),
				_hand(Kind.CUP, Vector3(-0.5, -20.5, 0), Vector3(0.95, 0.2, -0.1), OUT, 2.8).bent(wide)).on_arms(),
		],
		# In the hollow of both hands, nothing is closed on it.
		&"prop.glass_shards": [
			SideHold.new(Shape.ROUND, Vector3(16, -9, 0), Vector2.ZERO,
				_hand(Kind.CUP, Vector3(0, 0.3, 2.7), Vector3(0.9, 0.1, -0.42), Vector3(-0.1, 0.95, -0.35), 1.2),
				_hand(Kind.CUP, Vector3(0, 0.3, -2.7), Vector3(0.9, 0.1, 0.42), Vector3(-0.1, 0.95, 0.35), 1.2)),
			SideHold.new(Shape.ROUND, Vector3(24, -2, 0), Vector2.ZERO,
				_hand(Kind.FLAT, Vector3(0, 0.3, 2.7), Vector3(0.9, 0.0, -0.42), Vector3(-0.1, 0.95, -0.35), 1.2),
				_hand(Kind.FLAT, Vector3(0, 0.3, -2.7), Vector3(0.9, 0.0, 0.42), Vector3(-0.1, 0.95, 0.35), 1.2)),
		],
		# By its ring, away from the body; lifted to light the way.
		&"prop.oil_lamp": [
			SideHold.new(Shape.ROUND, Vector3(17, -1, 5), Vector2(0, -25.2),
				_hand(Kind.HOOK, Vector3(0, -25.2, 0), Vector3(1, 0, 0), Vector3(0, -1, 0), 1.3), null).hanging(),
			SideHold.new(Shape.ROUND, Vector3(20, 15, 11), Vector2(0, -25.2),
				_hand(Kind.HOOK, Vector3(0, -25.2, 0), Vector3(0.95, 0.3, 0), Vector3(0.3, -0.95, 0), 1.3), null).hanging(),
		],
		# Both hands round it, thumbs on the rim.
		&"prop.leaf_bowl": [
			SideHold.new(Shape.ROUND, Vector3(15, -11, 0), Vector2.ZERO,
				_hand(Kind.CUP, Vector3(-1.5, -0.9, 3.4), Vector3(0.92, 0.0, -0.4), Vector3(0, 0.86, -0.5), 1.9),
				_hand(Kind.CUP, Vector3(-1.0, -1.8, -5.6), Vector3(0.92, 0.0, 0.4), Vector3(0, 0.4, 0.9), 1.9)),
			SideHold.new(Shape.ROUND, Vector3(24, -5, 0), Vector2.ZERO,
				_hand(Kind.CUP, Vector3(-1.5, -0.9, 3.4), Vector3(0.92, 0.0, -0.4), Vector3(0, 0.86, -0.5), 1.9),
				_hand(Kind.CUP, Vector3(-1.0, -1.8, -5.6), Vector3(0.92, 0.0, 0.4), Vector3(0, 0.4, 0.9), 1.9)),
		],
		# Upright like a bunch of flowers.
		&"prop.moxa": [
			SideHold.new(Shape.ROD, Vector3(15, -7, 5), Vector2(0, -3.7),
				_hand(Kind.CUP, Vector3(-3, -3.7, 0), Vector3(0.95, -0.3, 0.0), Vector3(0, 0, -1), 3.6), null).along(Vector3(0.3, 0.95, -0.08)).with_ends(),
			SideHold.new(Shape.ROD, Vector3(25, -1, 3), Vector2(0, -3.7),
				_hand(Kind.CUP, Vector3(-3, -3.7, 0), Vector3(0.95, -0.3, 0.0), Vector3(0, 0, -1), 3.6), null).along(Vector3(0.7, 0.7, -0.1)).with_ends(),
		],
		# The knot between thumb and finger, the strings hang free.
		&"prop.coins": [
			SideHold.new(Shape.ROUND, Vector3(16, -3, 5), Vector2(0, -19),
				_hand(Kind.PINCH, Vector3(0, -19, 0), Vector3(0.8, -0.6, 0), Vector3(-0.4, -0.5, -0.75), 1.8), null).hanging(),
			SideHold.new(Shape.ROUND, Vector3(21, 9, 9), Vector2(0, -19),
				_hand(Kind.PINCH, Vector3(0, -19, 0), Vector3(0.95, 0.1, 0), Vector3(0.1, -0.75, -0.65), 1.8), null).hanging(),
		],
		# Pressed to the heart; given lying on both forearms.
		&"prop.brocade_coat": [
			SideHold.new(Shape.BOX, Vector3(14, -10, 0), Vector2.ZERO,
				_hand(Kind.FLAT, Vector3(-8, 1, 5.4), Vector3(0.95, -0.1, -0.3), Vector3(0, -1, 0), 1.0).bent(Vector3(-0.8, -0.6, 0.9)),
				_hand(Kind.FLAT, Vector3(4, 5.5, 0), Vector3(0.9, 0.0, 0.4), UP, 1.0)).along(Vector3(-1.0, 0.05, 0.0)).on_arms(),
			SideHold.new(Shape.BOX, Vector3(20.5, -3, 0), Vector2.ZERO,
				_hand(Kind.FLAT, Vector3(-7.0, 3, 0), LOW_NEAR, UP, 1.0).bent(Vector3(-0.2, -1.0, 0.2)),
				_hand(Kind.FLAT, Vector3(7.0, 3, 0), LOW_FAR, UP, 1.0).bent(Vector3(-0.2, -1.0, 0.2))).along(Vector3(-1.0, 0.0, 0.0)).on_arms(),
		],
		# In one fist like a staff of office; its free end to whom it is given.
		&"prop.scroll": [
			SideHold.new(Shape.ROD, Vector3(16, -6, 5), Vector2(-3, -3),
				_hand(Kind.FIST, Vector3(-3, -3, 0), Vector3(0.85, -0.5, 0.0), Vector3(0, 0, -1), 2.5), null).along(Vector3(0.5, 0.85, -0.12)).with_ends(),
			SideHold.new(Shape.ROD, Vector3(23, 1, 5), Vector2(-4, -3),
				_hand(Kind.FIST, Vector3(-4, -3, 0), Vector3(0.9, -0.44, 0.0), Vector3(0, 0, -1), 2.5), null).along(Vector3(0.74, 0.66, -0.1)).with_ends(),
		],
		# By its upper rod, so the sheet hangs: at the side like a bag, or
		# from both ends of the rod with its writing to whom it is shown.
		&"prop.sealed_letter": [
			SideHold.new(Shape.PLATE, Vector3(9, -21, 13), Vector2(0, -23.4),
				_hand(Kind.FIST, Vector3(0, -23.4, 0), Vector3(0.25, -0.95, 0.0), Vector3(0, 0, -1), 1.6), null).along(Vector3(0.06, 0.99, 0.0)).faced(82, 82),
			SideHold.new(Shape.PLATE, Vector3(22, 6, 0), Vector2(0, -23.4),
				_hand(Kind.FIST, Vector3(-7.4, -23.4, 0), Vector3(0.95, 0.1, -0.2), Vector3(0, -1, 0), 1.6),
				_hand(Kind.FIST, Vector3(7.4, -23.4, 0), Vector3(0.95, 0.1, 0.2), Vector3(0, -1, 0), 1.6)).along(Vector3(0.05, 0.99, 0.0)).faced(20, 20).on_arms(),
		],
		# A leaf between thumb and fingers, or folded; held out by its edge.
		&"prop.paper": [
			SideHold.new(Shape.PLATE, Vector3(11, -17, 10), Vector2(0, -16.5),
				_hand(Kind.PINCH, Vector3(0, -16.0, 0), Vector3(0.7, -0.7, 0.0), Vector3(0, 0, -1), 0.8), null).along(Vector3(0.06, 0.99, 0.0)).faced(78, 60),
			SideHold.new(Shape.PLATE, Vector3(24, 1, 5), Vector2(0, -16.5),
				_hand(Kind.PINCH, Vector3(0, -16.0, 0), Vector3(0.95, -0.1, 0.0), Vector3(0, 0, -1), 0.8), null).along(Vector3(0.06, 0.99, 0.0)).faced(70, 30),
		],
		# Level, both hands under its rim.
		&"prop.meal": [
			SideHold.new(Shape.BOX, Vector3(25, -11, 0), Vector2.ZERO,
				_hand(Kind.CUP, Vector3(-14.5, -3, 0), Vector3(0.8, 0.0, -0.6), UP, 1.0),
				_hand(Kind.CUP, Vector3(14.5, -3, 0), Vector3(0.8, 0.0, 0.6), UP, 1.0)).along(Vector3(-1.0, 0.0, 0.0)).sized(16, 16).on_arms(),
			SideHold.new(Shape.BOX, Vector3(30, -6, 0), Vector2.ZERO,
				_hand(Kind.CUP, Vector3(-14.5, -3, 0), Vector3(0.8, 0.0, -0.6), UP, 1.0),
				_hand(Kind.CUP, Vector3(14.5, -3, 0), Vector3(0.8, 0.0, 0.6), UP, 1.0)).along(Vector3(-1.0, 0.0, 0.0)).sized(16, 16).on_arms(),
		],
		# Its foot in the hollow of one hand.
		&"prop.rice_bowl": [
			SideHold.new(Shape.ROUND, Vector3(17, -8, 5), Vector2.ZERO, _hand(Kind.CUP, Vector3(-0.5, -0.6, 0), Vector3(0.95, 0.0, -0.3), UP, 1.0), null).on_arms(),
			SideHold.new(Shape.ROUND, Vector3(25, -1, 4), Vector2.ZERO, _hand(Kind.CUP, Vector3(-0.5, -0.6, 0), Vector3(0.95, 0.0, -0.3), UP, 1.0), null).on_arms(),
		],
		# Shut, against the heart under one hand; given flat on the palm.
		&"prop.book": [
			SideHold.new(Shape.BOX, Vector3(9.5, -9, 1), Vector2.ZERO,
				_hand(Kind.FLAT, Vector3(-1, 2, 4.2), Vector3(0.0, 0.3, -0.95), Vector3(-1, 0, 0), 0.8).bent(Vector3(-0.3, -0.9, 0.8)), null).along(Vector3(-0.14, 0.98, 0.0)).sized(7.6, 10.2),
			SideHold.new(Shape.BOX, Vector3(23, -3, 4), Vector2.ZERO,
				_hand(Kind.FLAT, Vector3(0, 2, 0), LOW_NEAR, UP, 1.0).bent(Vector3(-0.4, -1.0, 0.3)), null).along(Vector3(-1.0, 0.0, 0.0)).sized(7.6, 10.2).on_arms(),
		],
	}


# How children carry what is too long for their arms: against the chest, a
# hand on its face instead of under it, and a vase by its two sides.
static func _make_for_children() -> Dictionary[StringName, Array]:
	const INWARDS := Vector3(0, 0, -1)
	const OUT := Vector3(0, 0, 1)
	const AHEAD := Vector3(0.95, -0.2, 0)
	var elbow := Vector3(-1.0, -0.5, 0.7)
	var wide := Vector3(-0.6, -0.8, 0.9)
	var low := Vector3(-0.4, -0.7, 0.9)
	var near := _hand(Kind.CUP, Vector3(-2, -9, 7), Vector3(0.97, 0.1, -0.2), INWARDS, 0.6).bent(low)
	var far := _hand(Kind.CUP, Vector3(-2, -9, -7), Vector3(0.97, 0.1, 0.2), OUT, 0.6).bent(low)
	return {
		&"prop.lute": [
			SideHold.new(Shape.PLATE, Vector3(13, -15, 2), Vector2(0, -15),
				_hand(Kind.FLAT, Vector3(-3, -17, 0), AHEAD, INWARDS, 1.6).own().bent(elbow),
				_hand(Kind.FIST, Vector3(0, -40, 0), Vector3(1, 0, 0), OUT, 1.9).own().bent(wide)).along(Vector3(0.42, 0.9, -0.1)).turned(Vector3(0.3, 0.86, -0.42)).faced(58, 12),
			_get_holds()[&"prop.lute"][USED],
		],
		&"prop.wrapped_lute": [
			SideHold.new(Shape.PLATE, Vector3(13, -12, 1), Vector2(0, -22),
				_hand(Kind.FLAT, Vector3(-3, -18, 0), AHEAD, INWARDS, 2.0).own().bent(elbow),
				_hand(Kind.CUP, Vector3(0, -42, 0), Vector3(1, 0, 0), OUT, 4.0).own().bent(low)).along(Vector3(0.62, 0.76, -0.2)).turned(Vector3(0.36, 0.72, -0.6)).faced(58, 14),
			_get_holds()[&"prop.wrapped_lute"][USED],
		],
		&"prop.glass_vase": [
			SideHold.new(Shape.ROUND, Vector3(13, -15, 0), Vector2.ZERO, near, far),
			SideHold.new(Shape.ROUND, Vector3(20, -13, 0), Vector2.ZERO, near, far),
		],
	}


# A vase as high as others hold it would hide the face over a belly.
static func _make_for_the_stout() -> Dictionary[StringName, Array]:
	const UP := Vector3(0, 1, 0)
	var under := _hand(Kind.FLAT, Vector3(-0.5, 0, 0), Vector3(0.95, 0.0, -0.3), UP, 1.1)
	var round_neck := _hand(Kind.CUP, Vector3(-0.5, -20.5, 0), Vector3(0.95, 0.2, -0.1), Vector3(0, 0, 1), 2.8).bent(Vector3(-0.2, -0.75, 1.0))
	return {
		&"prop.glass_vase": [
			SideHold.new(Shape.ROUND, Vector3(17, -17, 0), Vector2.ZERO, under, round_neck).on_arms(),
			SideHold.new(Shape.ROUND, Vector3(23, -14, 0), Vector2.ZERO, under, round_neck).on_arms(),
		],
	}


# Written for the near hand like all others; SideHeld mirrors them. What one
# hand holds anyway is not here.
static func _make_spare() -> Dictionary[StringName, Array]:
	const UP := Vector3(0, 1, 0)
	const INWARDS := Vector3(0, 0, -1)
	const LOW := Vector3(0.95, 0.0, -0.3)
	var embraced := Vector3(-0.9, -0.6, 0.7)
	return {
		# Hugged: the arm goes round it and the hand lies on its face.
		&"prop.lute": [
			SideHold.new(Shape.PLATE, Vector3(9, -16, 8), Vector2(0, -15),
				_hand(Kind.FLAT, Vector3(3, -9, 0), Vector3(0.95, -0.2, 0), INWARDS, 2.0).own().bent(embraced), null).along(Vector3(0.12, 0.92, 0.36)).faced(62, 40),
			SideHold.new(Shape.PLATE, Vector3(17, -9, 8), Vector2(0, -15),
				_hand(Kind.FLAT, Vector3(3, -9, 0), Vector3(0.95, -0.2, 0), INWARDS, 2.0).own().bent(embraced), null).along(Vector3(0.24, 0.9, 0.34)).faced(62, 40),
		],
		&"prop.big_lute": [
			SideHold.new(Shape.PLATE, Vector3(10, -19, 9), Vector2(0, -18),
				_hand(Kind.FLAT, Vector3(3, -16, 0), Vector3(0.95, -0.2, 0), INWARDS, 2.0).own().bent(embraced), null).along(Vector3(0.08, 0.92, 0.38)).faced(62, 40),
			SideHold.new(Shape.PLATE, Vector3(17, -12, 9), Vector2(0, -18),
				_hand(Kind.FLAT, Vector3(3, -16, 0), Vector3(0.95, -0.2, 0), INWARDS, 2.0).own().bent(embraced), null).along(Vector3(0.18, 0.91, 0.36)).faced(62, 40),
		],
		&"prop.wrapped_lute": [
			SideHold.new(Shape.PLATE, Vector3(9, -16, 8), Vector2(0, -15),
				_hand(Kind.FLAT, Vector3(3, -11, 0), Vector3(0.95, -0.2, 0), INWARDS, 2.0).own().bent(embraced), null).along(Vector3(0.12, 0.92, 0.36)).faced(62, 40),
			SideHold.new(Shape.PLATE, Vector3(18, -8, 8), Vector2(0, -15),
				_hand(Kind.FLAT, Vector3(3, -11, 0), Vector3(0.95, -0.2, 0), INWARDS, 2.0).own().bent(embraced), null).along(Vector3(0.24, 0.9, 0.34)).faced(62, 40),
		],
		# One arm does not lift it out ahead: it only comes forward.
		&"prop.mat": [
			_get_holds()[&"prop.mat"][CARRIED],
			SideHold.new(Shape.ROD, Vector3(10, -12, 12), Vector2.ZERO,
				_hand(Kind.CUP, Vector3(7, 0, 0), Vector3(0.7, -0.1, -0.7), Vector3(0, 0.9, -0.45), 6.4).bent(Vector3(-0.8, -0.7, 0.9)), null).along(Vector3(0.98, 0.16, -0.06)).with_ends(),
		],
		# By its neck.
		&"prop.glass_vase": [
			SideHold.new(Shape.ROUND, Vector3(16, -5, 6), Vector2(0, -21),
				_hand(Kind.FIST, Vector3(0, -21, 0), Vector3(0.9, -0.2, 0.0), Vector3(0, 0, -1), 2.6), null),
			SideHold.new(Shape.ROUND, Vector3(25, 2, 5), Vector2(0, -21),
				_hand(Kind.FIST, Vector3(0, -21, 0), Vector3(0.95, 0.0, 0.0), Vector3(0, 0, -1), 2.6), null),
		],
		&"prop.glass_shards": [
			SideHold.new(Shape.ROUND, Vector3(16, -9, 5), Vector2.ZERO, _hand(Kind.CUP, Vector3(0, 0.3, 0), LOW, UP, 1.2), null),
			SideHold.new(Shape.ROUND, Vector3(25, -2, 4), Vector2.ZERO, _hand(Kind.FLAT, Vector3(0, 0.3, 0), LOW, UP, 1.2), null),
		],
		# On the palm.
		&"prop.leaf_bowl": [
			SideHold.new(Shape.ROUND, Vector3(16, -10, 5), Vector2.ZERO, _hand(Kind.CUP, Vector3(0, -0.4, 0), LOW, UP, 1.1), null),
			SideHold.new(Shape.ROUND, Vector3(25, -3, 4), Vector2.ZERO, _hand(Kind.FLAT, Vector3(0, -0.4, 0), LOW, UP, 1.1), null),
		],
		# On one palm, up to the elbow.
		&"prop.brocade_coat": [
			SideHold.new(Shape.BOX, Vector3(14, -10, 6), Vector2.ZERO, _hand(Kind.FLAT, Vector3(0, 3.5, 0), LOW, UP, 1.0).bent(Vector3(-0.4, -1.0, 0.3)), null).along(Vector3(-1.0, 0.0, 0.0)).on_arms(),
			SideHold.new(Shape.BOX, Vector3(21, -3, 4), Vector2.ZERO, _hand(Kind.FLAT, Vector3(0, 3.5, 0), LOW, UP, 1.0).bent(Vector3(-0.4, -1.0, 0.3)), null).along(Vector3(-1.0, 0.0, 0.0)).on_arms(),
		],
		# On one palm under its middle.
		&"prop.meal": [
			SideHold.new(Shape.BOX, Vector3(24, -8, 8), Vector2.ZERO, _hand(Kind.FLAT, Vector3(0, -2, 0), LOW, UP, 1.0).bent(Vector3(-0.4, -1.0, 0.3)), null).along(Vector3(-1.0, 0.0, 0.0)).sized(16, 16).on_arms(),
			SideHold.new(Shape.BOX, Vector3(27, -3, 7), Vector2.ZERO, _hand(Kind.FLAT, Vector3(0, -2, 0), LOW, UP, 1.0).bent(Vector3(-0.4, -1.0, 0.3)), null).along(Vector3(-1.0, 0.0, 0.0)).sized(16, 16).on_arms(),
		],
		# In whichever hand, its writing is on the near side.
		&"prop.sealed_letter": [
			SideHold.new(Shape.PLATE, Vector3(9, -21, 13), Vector2(0, -23.4),
				_hand(Kind.FIST, Vector3(0, -23.4, 0), Vector3(0.25, -0.95, 0.0), Vector3(0, 0, -1), 1.6), null).along(Vector3(0.06, 0.99, 0.0)).faced(-82, -82),
			SideHold.new(Shape.PLATE, Vector3(23, 8, 6), Vector2(0, -23.4), _hand(Kind.FIST, Vector3(0, -23.4, 0), Vector3(0.95, 0.1, 0.0), Vector3(0, -1, 0), 1.6), null).along(Vector3(0.05, 0.99, 0.0)).faced(20, 20).on_arms(),
		],
	}
