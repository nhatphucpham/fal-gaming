class_name SideAccessory
extends RefCounted
## Something small that is worn: on the face, in the hair, at the ears,
## round the neck or down the back, one in each of these places. It says
## where it lies on a head or a body, so SideAccessoryPainter puts it on
## anyone and in any view; a new one is an entry in `_make_all` and a word
## in the vocabulary. Its id starts with its place, as in `face.glasses`.
## [codeblock]
## look.accessories.append(SideAccessory.find(&"pin.flower").dye(Color.WHITE))
## [/codeblock]


## A line or a shape on the face, once as the front shows it and once as the
## profile does. Empty: not to be seen from there.
class FacePiece:
	extends RefCounted
	var front: String
	var side: String
	## Transparent: the colour of the whole thing.
	var color: Color
	## Of a line; 0 for a filled shape.
	var width: float
	## Openings in it.
	var front_holes: String
	var side_holes: String

	func _init(from_front: String, from_side: String, tone: Color = MAIN, line_width: float = 0.0) -> void:
		front = from_front
		side = from_side
		color = tone
		width = line_width


## A small thing at a spot of the head, as SideSpots counts them.
class Trinket:
	extends RefCounted
	enum Kind { FLOWER, BEAD, STICK, BOW, DISC }
	var kind: Kind
	var at: Vector3
	var size: float
	var color: Color
	## The other end of a stick.
	var end: Vector3

	func _init(shape: Kind, where: Vector3, how_large: float, tone: Color = MAIN, to: Vector3 = Vector3.ZERO) -> void:
		kind = shape
		at = where
		size = how_large
		color = tone
		end = to


## Round the neck; lengths are shares of the neck's radius and, ahead, of
## how far the chest is before it.
class NeckRing:
	extends RefCounted
	## How far off the neck, how thick, how low, and how much lower in front.
	var radius: float = 1.0
	var half: float = 1.0
	var low: float = 0.0
	var drop: float = 0.0
	var is_beaded: bool = false
	## Hang on the chest: x aside, then how long and how wide.
	var tails: Array[Vector3] = []
	var has_corner_behind: bool = false
	var has_knot: bool = false
	## Lines across the cloth; none when transparent.
	var stripes: Color = MAIN
	var pendant: Color = MAIN


enum Place { FACE, PIN, EAR, NECK, BACK }

## Stands for the colour of the whole thing.
const MAIN := Color(0.0, 0.0, 0.0, 0.0)
const PLACES: Dictionary[StringName, Place] = {&"face": Place.FACE, &"pin": Place.PIN, &"ear": Place.EAR, &"neck": Place.NECK, &"back": Place.BACK}
const _GOLD := Color("f3c35a")
const _PEARL := Color("fff3e2")
const _JADE := Color("5cc49a")
const _DARK := Color("2b2436")
const _GLASS := Color(0.86, 0.95, 1.0, 0.3)

var id: StringName
var place: Place
var color: Color
var face: Array[FacePiece] = []
var trinkets: Array[Trinket] = []
## A band from ear to ear over the head: how far ahead its top is and half
## its width; none when 0.
var arc: Vector2 = Vector2.ZERO
var neck: NeckRing
var is_cape: bool = false

static var _all: Dictionary[StringName, SideAccessory] = {}


## By a script's word; null when there is none such.
static func find(accessory_id: StringName) -> SideAccessory:
	if _all.is_empty():
		_make_all()
	return _all.get(accessory_id)


static func get_ids() -> Array[StringName]:
	find(&"")
	return _all.keys()


## The part of an id that says where it is worn: only one goes there.
static func get_slot(accessory_id: StringName) -> StringName:
	return StringName(String(accessory_id).get_slice(".", 0))


## The same thing in another colour.
func dye(tone: Color) -> SideAccessory:
	var out := SideAccessory.new()
	for name: StringName in [&"id", &"place", &"face", &"trinkets", &"arc", &"neck", &"is_cape"]:
		out.set(name, get(name))
	out.color = tone
	return out


static func _add(accessory_id: StringName, tone: Color) -> SideAccessory:
	var out := SideAccessory.new()
	out.id = accessory_id
	out.place = PLACES[get_slot(accessory_id)]
	out.color = tone
	_all[accessory_id] = out
	return out


static func _make_all() -> void:
	_make_for_face()
	_make_for_hair()
	_make_for_ears()
	_make_for_neck()
	_add(&"back.cape", Color("8c2338")).is_cape = true


static func _make_for_face() -> void:
	const ROUND := "M-7.3-11Q-7.3-14.2-4.2-14.2Q-1.2-14.2-1.2-11Q-1.2-7.9-4.2-7.9Q-7.3-7.9-7.3-11ZM7.3-11Q7.3-14.2 4.2-14.2Q1.2-14.2 1.2-11Q1.2-7.9 4.2-7.9Q7.3-7.9 7.3-11Z"
	const ROUND_SIDE := "M9.9-11Q9.9-14.2 7.5-14.2Q5-14.2 5-11Q5-7.9 7.5-7.9Q9.9-7.9 9.9-11Z"
	const BRIDGE := "M-1.3-11.5Q0-12.4 1.3-11.5M-7.2-11.8L-9.4-12.2M7.2-11.8L9.4-12.2"
	const TEMPLE := "M5.1-11.7L-2.2-12"
	_add(&"face.glasses", Color("4a2f2a")).face = [
		FacePiece.new(ROUND, ROUND_SIDE, _GLASS), FacePiece.new(ROUND, ROUND_SIDE, MAIN, 0.75), FacePiece.new(BRIDGE, TEMPLE, MAIN, 0.75),
	]
	const SHADES := "M-7.8-13.4L-1-13.2Q-.9-8.6-4.2-8.4Q-7.6-8.6-7.8-13.4ZM7.8-13.4L1-13.2Q.9-8.6 4.2-8.4Q7.6-8.6 7.8-13.4Z"
	_add(&"face.sunglasses", Color("2b2436")).face = [
		FacePiece.new(SHADES, "M10.3-13.4L5-13.3Q4.8-8.8 7.8-8.4Q10-8.8 10.3-13.4Z"), FacePiece.new("M-1.4-12.9L1.4-12.9M-7.6-13L-9.4-12.6M7.6-13L9.4-12.6", "M5.2-12.9L-2.2-12.3", MAIN, 1.5),
		FacePiece.new("M-6-12L-3.8-9.8M2.4-12L4.6-9.8", "M6.6-12.2L8.2-9.9", Color(1.0, 1.0, 1.0, 0.5), 0.9),
	]
	_add(&"face.eyepatch", _DARK).face = [
		FacePiece.new("M9.4-9.4L-9.6-15.6", "M9.4-14.4L-13-11.6", MAIN, 1.2), FacePiece.new("M-7.4-13.4L-1.4-13Q-1.4-8.6-4.4-8Q-7.4-8.8-7.4-13.4Z", "M9.7-13.8L4.4-13.2Q4.4-9 7.2-8.2Q9.5-9 9.7-13.8Z"),
	]
	_add(&"face.mask", Color("d9ecf2")).face = [
		FacePiece.new("M-7-8.6L-9.4-10.2M7-8.6L9.4-10.2M-6.6-3.6L-9.2-7.4M6.6-3.6L9.2-7.4", "M3.4-8L-2.4-9.8M3.4-3.4L-2.4-7.2", Color("a9c4ce"), 0.8),
		FacePiece.new("M-7.4-8.6Q-3-9.8 0-9.8Q3-9.8 7.4-8.6Q7.6-4.6 6-2.4Q3-.2 0-.2Q-3-.2-6-2.4Q-7.6-4.6-7.4-8.6Z", "M10.4-10Q13.2-8 12.8-6.6Q12.6-3 10.2-.4Q6-.4 3.2-3L3.2-8.4Q7-9.6 10.4-10Z"),
		FacePiece.new("M-6.4-6.6Q0-7.6 6.4-6.6M-5.8-4.2Q0-4.6 5.8-4.2", "M4-6.4Q8-7.4 12-6.8M4.2-4.2Q8-4.6 11.6-4.2", Color("a9c4ce"), 0.7),
	]
	_add(&"face.veil", Color("e58aa0")).face = [
		FacePiece.new("M-9-10.4Q0-8.6 9-10.4L9.6 1.6Q5 4.6 0 5.2Q-5 4.6-9.6 1.6Z", "M11-9Q12.8-7 12.6-2Q12.2 3 9.6 5Q3.4 4.4-.6 1.6L.2-10.4Q6-8.8 11-9Z"),
		FacePiece.new("M-9-10.4Q0-8.6 9-10.4", "M11-9Q6-8.8 .2-10.4L-2.6-11", _GOLD, 1.3),
		FacePiece.new("M-5-7Q-5.6-2-4.6 2.6M0-6.6L0 3.4M5-7Q5.6-2 4.6 2.6", "M4-7Q3.4-2 4.2 2.6M8.4-7Q8.4-2 8 3", Color(1.0, 1.0, 1.0, 0.35), 0.8),
	]
	var half_mask := FacePiece.new("M-9.4-15.4Q-5-17.4 0-14.8Q5-17.4 9.4-15.4Q9.4-9.6 5.6-7.8Q2-7.6 0-9.4Q-2-7.6-5.6-7.8Q-9.4-9.6-9.4-15.4Z", "M10.2-14.8Q10-12 10.4-10.2Q9-7.8 6.4-7.7Q2.4-8.2 1-11.4Q.6-14.8 2-16Q6.4-17.2 10.2-14.8Z")
	half_mask.front_holes = "M-7.2-11.2Q-5-13.6-2-10.8Q-4-9-6.4-9.6ZM7.2-11.2Q5-13.6 2-10.8Q4-9 6.4-9.6Z"
	half_mask.side_holes = "M9.4-12.6Q6.6-13.6 4.4-11.4Q6.4-9.4 9.2-9.8Z"
	_add(&"face.half_mask", Color("f4ead8")).face = [half_mask, FacePiece.new("M-8.4-14.6Q-5-16-1.6-14.2M8.4-14.6Q5-16 1.6-14.2", "M2.6-15Q6-16 9.4-14.4", Color("c8453c"), 1.0), FacePiece.new("", "M1-12.4L-12.6-12", Color("c8453c"), 1.1)]


static func _make_for_hair() -> void:
	const KIND := Trinket.Kind
	_add(&"pin.flower", Color("ff9fb8")).trinkets = [Trinket.new(KIND.FLOWER, Vector3(0.0, -18.4, 9.8), 2.9)]
	_add(&"pin.hairpin", _GOLD).trinkets = [
		Trinket.new(KIND.STICK, Vector3(-12.6, -19.0, 5.0), 0.8, MAIN, Vector3(-3.4, -23.4, 8.4)), Trinket.new(KIND.BEAD, Vector3(-3.0, -23.6, 8.6), 1.9, _JADE),
		Trinket.new(KIND.STICK, Vector3(-3.0, -21.6, 9.0), 0.4, MAIN, Vector3(-3.2, -16.0, 10.2)), Trinket.new(KIND.BEAD, Vector3(-3.2, -15.4, 10.4), 1.1, _PEARL), Trinket.new(KIND.BEAD, Vector3(-3.1, -18.6, 9.8), 0.8, _PEARL),
	]
	_add(&"pin.bow", Color("e8493f")).trinkets = [Trinket.new(KIND.BOW, Vector3(-4.0, -23.8, 5.4), 4.6)]
	_add(&"pin.band", Color("e8493f")).arc = Vector2(1.6, 1.25)


static func _make_for_ears() -> void:
	const KIND := Trinket.Kind
	var drops := _add(&"ear.rings", _GOLD)
	var phones := _add(&"ear.phones", Color("3f4a63"))
	phones.arc = Vector2(-2.6, 1.1)
	for side: float in [-1.0, 1.0]:
		drops.trinkets.append_array([Trinket.new(KIND.STICK, Vector3(-3.4, -6.8, 9.3 * side), 0.45, MAIN, Vector3(-3.4, -4.2, 9.5 * side)), Trinket.new(KIND.BEAD, Vector3(-3.4, -3.2, 9.5 * side), 1.35)])
		phones.trinkets.append_array([Trinket.new(KIND.DISC, Vector3(-3.0, -10.2, 10.4 * side), 4.2), Trinket.new(KIND.DISC, Vector3(-3.0, -10.2, 11.2 * side), 2.2, Color("e8493f"))])


static func _make_for_neck() -> void:
	var scarf := _hang(&"neck.scarf", Color("3f7f9f"), 1.25, 2.7)
	scarf.has_knot = true
	scarf.tails = [Vector3(1.6, 17.0, 2.5), Vector3(-1.0, 13.0, 2.3)]
	var tie := _hang(&"neck.pioneer", Color("e2352e"), 1.12, 1.35)
	tie.drop = 2.6
	tie.has_knot = true
	tie.has_corner_behind = true
	tie.tails = [Vector3(2.6, 9.0, 1.5), Vector3(-2.6, 9.0, 1.5)]
	var checked := _hang(&"neck.checked", Color("f4efe6"), 1.2, 2.2)
	checked.stripes = Color("2b2436")
	checked.drop = 1.6
	checked.tails = [Vector3(4.4, 19.0, 2.3), Vector3(-4.4, 19.0, 2.3)]
	var chain := _hang(&"neck.chain", _GOLD, 1.3, 0.55)
	chain.low = 1.6
	chain.drop = 7.0
	chain.pendant = _JADE
	var beads := _hang(&"neck.beads", Color("7d3b2a"), 1.5, 1.35)
	beads.low = 1.6
	beads.drop = 11.0
	beads.is_beaded = true


static func _hang(accessory_id: StringName, tone: Color, radius: float, half: float) -> NeckRing:
	var ring := NeckRing.new()
	ring.radius = radius
	ring.half = half
	_add(accessory_id, tone).neck = ring
	return ring
