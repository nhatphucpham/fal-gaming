class_name SideSpots
extends RefCounted
## Where places of a head or a body are seen: x ahead, y down, z to its near
## side. What is worn is described once in these places and so is right from
## the side, half turned, from front, behind and above.
## [codeblock]
## var spots := SideSpots.on_head(SideHead.View.FRONT)
## var pin := spots.see.call(Vector3(-4.0, -24.0, 6.0))
## var is_ahead := spots.get_lead(Vector3(-4.0, 0.0, 6.0)) > 0.0
## [/codeblock]

## func(place: Vector3) -> Vector2.
var see: Callable
## How large a unit is there.
var size: float = 1.0

## What leads the middle by more than this lies over a head.
var over: float = 0.6

## How much each way points to the viewer.
var _to_viewer: Vector3
var _middle: Vector3

static var _heads: Dictionary[SideHead.View, SideSpots] = {}


func _init(seeing: Callable, to_viewer: Vector3, unit: float = 1.0, middle: Vector3 = Vector3.ZERO) -> void:
	see = seeing
	size = unit
	_to_viewer = to_viewer
	_middle = middle


## Of the painted heads. Half turned they are no true turn: these numbers
## are those of the drawn ear, nose and crown.
static func on_head(view: SideHead.View) -> SideSpots:
	if _heads.is_empty():
		_heads = {
			SideHead.View.SIDE: SideSpots.new(func(at: Vector3) -> Vector2: return Vector2(at.x, at.y), Vector3(0.0, 0.0, 1.0)),
			SideHead.View.QUARTER: SideSpots.new(func(at: Vector3) -> Vector2: return Vector2(0.74 * at.x - 0.62 * at.z + 0.7, at.y), Vector3(0.7, 0.0, 0.7)),
			SideHead.View.FRONT: SideSpots.new(func(at: Vector3) -> Vector2: return Vector2(-at.z, at.y), Vector3(1.0, 0.0, 0.0)),
			SideHead.View.BACK: SideSpots.new(func(at: Vector3) -> Vector2: return Vector2(at.z, at.y), Vector3(-1.0, 0.0, 0.0)),
		}
	return _heads[view]


## Of a body, its places counted from `joint` in the figure's flat space.
static func on_body(s: SideSubject, joint: int, lean: float) -> SideSpots:
	var origin := s.frame.local[joint]
	var project := s.project
	var seeing := func(at: Vector3) -> Vector2: return project.call(origin + Vector2(at.x, at.y).rotated(lean), at.z)
	return SideSpots.new(seeing, Vector3(s.frame.sine, 0.0, s.frame.cosine))


func see_all(places: PackedVector3Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for at: Vector3 in places:
		out.append(see.call(at))
	return out


## How much nearer to the viewer this place is than the middle.
func get_lead(place: Vector3) -> float:
	return (place - _middle).dot(_to_viewer)


## The same for a way, from nowhere in particular.
func get_way(way: Vector3) -> float:
	return way.dot(_to_viewer)


## Seen from no higher than it stands.
func is_level() -> bool:
	return is_zero_approx(_to_viewer.y)


## Whether what points this way is turned to the viewer.
func is_facing(way: Vector3) -> bool:
	return way.dot(_to_viewer) > 0.0
