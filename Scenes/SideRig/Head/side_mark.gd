class_name SideMark
extends RefCounted
## What a blow leaves on a face: a black eye, a lump, a bleeding nose, a
## scar. A face has any number of them. Each says where it lies once as the
## front shows it and once as the profile does, so SideMarkPainter puts it on
## any head in any view; a new one is an entry in `_make_all` and a word in
## `marks` of the vocabulary.
## [codeblock]
## figure.face.marks.append(SideMark.find(&"mark.black_eye"))
## [/codeblock]


class Piece:
	extends RefCounted
	var kind: Kind
	var front: String
	var side: String
	var color: Color
	## Of a line, at its thickest.
	var width: float

	func _init(shape: Kind, from_front: String, from_side: String, tone: Color, line_width: float = 0.0) -> void:
		kind = shape
		front = from_front
		side = from_side
		color = tone
		width = line_width


## STAIN: a shape in the skin, soft at its edge. PRINT: the same with a
## sharp one, no darker where two lie on each other. SWELLING: skin pushed
## out. CUT: a line that is thin at both ends. TRICKLE: runs down to a drop
## at its end. LINE: of one width. PATCH: something stuck on, with an ink
## edge.
enum Kind { STAIN, PRINT, SWELLING, CUT, TRICKLE, LINE, PATCH }

## Takes all marks off a face; not one itself.
const NONE: StringName = &"mark.none"
## Not one either: growths drop off and leave the skin under them.
const SHED: StringName = &"mark.shed"
const BLOOD := Color("b81f2d")
const SORE := Color("e0524f")
const _BRUISE := Color("6d4688")
const _BRUISE_EDGE := Color("b4597c")
const _SCAR := Color("b4655c")

var id: StringName
## What lies in the skin, under eyes and mouth, and what lies over them.
var in_skin: Array[Piece] = []
var on_skin: Array[Piece] = []
## A lump that stands out of the head, as SideSpots counts places, through
## the hair if there is any; none when `lump_size` is 0.
var lump_at: Vector3
var lump_size: float = 0.0
## What kind of lump: sore from a blow; a growth, round and long there, of
## these colours, light and dark; or, `is_bare`, the skin where one was.
var growth_colors: PackedColorArray
var has_grain: bool = false
var is_bare: bool = false
## On the left of whoever has it, whichever way they look.
var is_on_left: bool = false
## The mark a growth leaves when it drops off.
var leaves: StringName

static var _all: Dictionary[StringName, SideMark] = {}


## By a script's word; null when there is none such.
static func find(mark_id: StringName) -> SideMark:
	if _all.is_empty():
		_make_all()
	return _all.get(mark_id)


static func get_ids() -> Array[StringName]:
	find(&"")
	return _all.keys()


## Those with these ids, in their order.
static func find_all(ids: Array[StringName]) -> Array[SideMark]:
	var out: Array[SideMark] = []
	for mark_id: StringName in ids:
		if find(mark_id) != null:
			out.append(find(mark_id))
	return out


## Those left once the growths among them have dropped off.
static func shed(ids: Array[StringName]) -> Array[StringName]:
	var out: Array[StringName] = []
	for mark_id: StringName in ids:
		var mark := find(mark_id)
		out.append(mark.leaves if mark != null and mark.leaves != &"" else mark_id)
	return out


## Where its lump is on a head that is drawn mirrored or not.
func get_lump_at(is_mirrored: bool) -> Vector3:
	return Vector3(lump_at.x, lump_at.y, -lump_at.z) if is_on_left and not is_mirrored else lump_at


static func _add(mark_id: StringName) -> SideMark:
	var mark := SideMark.new()
	mark.id = mark_id
	_all[mark_id] = mark
	return mark


static func _make_all() -> void:
	_make_lumps()
	_make_growths()
	_make_bruises()
	_make_bleeding()
	_make_scars()


static func _make_lumps() -> void:
	var brow := _add(&"mark.lump")
	brow.lump_at = Vector3(7.2, -17.3, 3.9)
	brow.lump_size = 2.5
	var crown := _add(&"mark.lump_head")
	crown.lump_at = Vector3(0.6, -23.6, 3.0)
	crown.lump_size = 3.3
	_add(&"mark.swollen_cheek").on_skin = [
		Piece.new(Kind.SWELLING, "M-8.7-6.4Q-8.6-9-6-8.8Q-3.4-8.6-3.2-5.8Q-3.4-2.9-6-2.7Q-8.8-3-8.7-6.4Z", "M1.8-6Q2-8.8 4.8-8.7Q7.6-8.5 7.6-5.7Q7.4-2.8 4.8-2.7Q1.8-3 1.8-6Z", SORE),
	]


static func _make_growths() -> void:
	# As large as an orange.
	_add_growth(&"mark.growth_temple", &"mark.bare_temple", Vector3(1.8, -14.8, 8.6), 3.7)
	_add_growth(&"mark.growth_temple_left", &"mark.bare_temple_left", Vector3(1.8, -14.8, 8.6), 3.7)
	for mark_id: StringName in [&"mark.growth_temple_left", &"mark.bare_temple_left"]:
		_all[mark_id].is_on_left = true
	var ear := _add_growth(&"mark.growth_ear", &"mark.bare_ear", Vector3(-6.6, -8.4, 9.2), 2.6)
	ear.growth_colors = [Color("b98350"), Color("7d5230")]
	ear.has_grain = true


static func _add_growth(mark_id: StringName, bare_id: StringName, at: Vector3, size: float) -> SideMark:
	var growth := _add(mark_id)
	growth.lump_at = at
	growth.lump_size = size
	growth.growth_colors = [Color("d99a78"), Color("a8664f")]
	growth.leaves = bare_id
	var bare := _add(bare_id)
	# On the skin, not beside it.
	bare.lump_at = at + Vector3(1.4, 0.8, -1.8)
	bare.lump_size = size * 0.72
	bare.is_bare = true
	return growth


static func _make_bruises() -> void:
	var eye := _add(&"mark.black_eye")
	eye.in_skin = [
		Piece.new(Kind.STAIN, "M-7.5-10.8Q-7.4-13.9-4.1-13.9Q-1-13.8-.9-10.7Q-1.2-7.4-4.1-7.2Q-7.4-7.5-7.5-10.8Z", "M3.6-10.8Q3.8-13.9 6.9-13.9Q9.2-13.7 9.3-10.8Q9-7.5 6.8-7.2Q3.7-7.5 3.6-10.8Z", _BRUISE_EDGE),
		Piece.new(Kind.STAIN, "M-6.6-10.9Q-6.5-13.2-4-13.2Q-1.6-13.1-1.5-10.8Q-1.8-8.3-4-8.2Q-6.5-8.4-6.6-10.9Z", "M4.4-10.9Q4.6-13.2 6.9-13.2Q8.7-13 8.8-10.8Q8.5-8.3 6.8-8.2Q4.5-8.4 4.4-10.9Z", _BRUISE),
	]
	eye.on_skin = [Piece.new(Kind.CUT, "M-6.1-9.2Q-4.2-7.8-2.2-9.1", "M5-9.2Q6.7-7.8 8.4-9.2", _BRUISE, 0.45)]
	_add(&"mark.bruise").in_skin = [
		Piece.new(Kind.STAIN, "M-7.8-6.6Q-7.4-8.9-5-8.7Q-2.7-8.4-2.9-6.2Q-3.3-3.9-5.3-3.9Q-7.6-4.2-7.8-6.6Z", "M2.4-6.4Q3-8.7 5.2-8.6Q7.6-8.2 7.2-6Q6.7-3.9 4.8-3.8Q2.4-4.2 2.4-6.4Z", _BRUISE_EDGE),
		Piece.new(Kind.STAIN, "M-7.3-6.9Q-7.1-8.4-5.3-8.2Q-3.2-8.2-3.4-6.6Q-3.3-5.2-4.8-4.5Q-6.4-4.2-6.7-5.4Q-7.4-6-7.3-6.9Z", "M2.8-6.7Q3-8.2 4.8-8Q6.9-8 6.7-6.4Q6.8-5 5.3-4.3Q3.7-4 3.4-5.2Q2.7-5.8 2.8-6.7Z", _BRUISE),
	]
	# Four fingers and the ball of the hand.
	_add(&"mark.slap").in_skin = [
		Piece.new(Kind.PRINT, "M-8.9-6.6Q-8.6-9-7.2-8.6Q-6.2-7.8-6.3-6Q-6.4-4.2-7.4-3.6Q-8.7-4-8.9-6.6Z", "M.4-6.2Q.8-8.6 2.4-8.4Q3.6-7.8 3.5-5.8Q3.4-3.8 2.3-3.4Q.6-3.8 .4-6.2Z", SORE),
		Piece.new(Kind.LINE, "M-7-8.1L-3.6-9.4M-6.7-7L-2.5-7.7M-6.6-5.8L-2.7-6M-6.8-4.7L-3.7-4.4", "M2.9-7.9L6.6-9.2M3.2-6.7L7.7-7.3M3.2-5.5L7.5-5.6M2.9-4.3L6.4-3.9", SORE, 0.95),
	]


static func _make_bleeding() -> void:
	_add(&"mark.split_lip").on_skin = [
		Piece.new(Kind.CUT, "M-1-5.7L-2.7-4.1", "M9.4-5.7L7.8-4.1", BLOOD, 0.9), Piece.new(Kind.TRICKLE, "M-2-4.8Q-3-3.9-2.8-1.4", "M8.4-4.8Q7.5-3.9 7.6-1.6", BLOOD, 0.8),
	]
	_add(&"mark.nosebleed").on_skin = [Piece.new(Kind.TRICKLE, "M-.9-7.2Q-1.5-5.8-1.2-4.1", "M9.5-7.2Q9.6-5.6 8.9-4.3", BLOOD, 0.85)]
	_add(&"mark.bleeding_head").on_skin = [
		Piece.new(Kind.TRICKLE, "M-5.4-19.4Q-5.6-16-6.2-13.6Q-6.9-11-6.8-8.6Q-6.7-6-5.9-3.7", "M5-19.4Q4.8-16 4.1-13.6Q3.4-11 3.4-8.6Q3.4-6 4.6-3.6", BLOOD, 1.2),
		Piece.new(Kind.TRICKLE, "M-3.7-19.4Q-3.9-17-3.5-14.1", "M7-19Q6.8-17 7.2-14.2", BLOOD, 0.95),
	]
	_add(&"mark.cut").on_skin = [
		Piece.new(Kind.CUT, "M-7.3-8.3Q-5.2-7.4-3-6.1", "M2.8-8.3Q5-7.4 7.1-6.1", BLOOD, 0.85), Piece.new(Kind.TRICKLE, "M-5-7.2L-5.2-4.7", "M5-7.2L4.8-4.7", BLOOD, 0.7),
	]
	_add(&"mark.scrape").on_skin = [
		Piece.new(Kind.CUT, "M-7.4-7.9L-4.3-6.1M-7-6.4L-3.4-4.5M-5.9-8.4L-3.2-7", "M2.7-7.9L5.8-6.1M3.1-6.4L6.7-4.5M4.2-8.4L6.9-7", SORE.darkened(0.12), 0.7),
	]


static func _make_scars() -> void:
	_add(&"mark.scar").on_skin = [
		Piece.new(Kind.CUT, "M-7.2-8.8Q-5.6-7.1-3.3-4.8", "M3-8.8Q4.6-7.1 6.9-4.8", _SCAR, 0.7),
		Piece.new(Kind.LINE, "M-6.7-7.2L-5.7-8.1M-5.6-6L-4.6-7M-4.4-4.9L-3.5-5.9", "M3.5-7.2L4.5-8.1M4.6-6L5.6-7M5.8-4.9L6.7-5.9", _SCAR, 0.5),
	]
	# Over brow and cheek; the eye between them was spared.
	_add(&"mark.scar_eye").on_skin = [
		Piece.new(Kind.CUT, "M-4.7-18.2Q-5-15.3-4.4-12.5", "M6.5-18.2Q6.2-15.3 6.8-12.5", _SCAR, 0.6), Piece.new(Kind.CUT, "M-4.3-9.7Q-4.3-7.4-5.1-4.4", "M6.9-9.7Q6.9-7.4 6.1-4.4", _SCAR, 0.6),
	]
	_add(&"mark.plaster").on_skin = [
		Piece.new(Kind.PATCH, "M-7.4-5.8Q-7.7-7-6.6-7.5L-3.2-8.7Q-2.2-8.9-1.9-7.9Q-1.7-7-2.6-6.6L-6.1-5.3Q-7.1-5-7.4-5.8Z", "M2-6Q1.8-7.2 2.8-7.7L6.2-8.9Q7.2-9.1 7.5-8.1Q7.7-7.2 6.8-6.8L3.3-5.5Q2.3-5.2 2-6Z", Color("efcf9f")),
		Piece.new(Kind.LINE, "M-5.4-7.9L-4.7-5.7M-4.2-8.3L-3.5-6.1", "M4-8.1L4.7-5.9M5.2-8.5L5.9-6.3", Color("c99a68"), 0.5),
	]
