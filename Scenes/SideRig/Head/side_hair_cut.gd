class_name SideHairCut
extends RefCounted
## The hair lying on a head, as shapes for each side it is seen from. What
## falls free, knots and hats belong to the heads and dresses.
## [codeblock]
## var cut := SideHairCut.get_cut(SideHairCut.Kind.SWEPT)
## var bob := SideHairCut.get_swung(SideHairCut.Kind.BOB, 0.6)
## [/codeblock]

## FRINGE: thin tufts over the forehead. SWEPT: combed back. RECEDING:
## the temples bare. RING: bald on top. BOB: to the chin, over the ears.
## SPIKY: cropped, in tufts. MATTED: long, uncombed. PARTED: combed back
## from the middle. COVERED: the same under a kerchief that hides the ears.
enum Kind { FRINGE, SWEPT, RECEDING, RING, BALD, BOB, SPIKY, MATTED, PARTED, COVERED }

var is_bald: bool = false
var covers_ears: bool = false
## Every piece is inked first, then all are filled.
var side: Array[PackedVector2Array] = []
var quarter: Array[PackedVector2Array] = []
var front: Array[PackedVector2Array] = []
var back: Array[PackedVector2Array] = []
## Before the ears, seen from the front: without a line of their own.
var locks: Array[PackedVector2Array] = []
## The same before the near ear of the half-turned head, and what shows of
## the hair on its far side.
var quarter_locks: Array[PackedVector2Array] = []
var far_quarter: Array[PackedVector2Array] = []
## Behind the face, and behind the neck, seen from the front.
var behind: Array[PackedVector2Array] = []
var nape: Array[PackedVector2Array] = []

static var _still: Dictionary[Kind, SideHairCut] = {}
static var _ahead: Dictionary[Kind, SideHairCut] = {}


static func get_cut(kind: Kind) -> SideHairCut:
	if not _still.has(kind):
		_still[kind] = _make(kind, 0)
	return _still[kind]


## The cut with its loose ends swung ahead by `swing` units.
static func get_swung(kind: Kind, swing: float) -> SideHairCut:
	if absf(swing) < 0.05:
		return get_cut(kind)
	if not _ahead.has(kind):
		_ahead[kind] = _make(kind, 1)
	return get_cut(kind)._blend(_ahead[kind], swing)


static func _make(kind: Kind, swung: int) -> SideHairCut:
	var cut := SideHairCut.new()
	match kind:
		Kind.FRINGE:
			cut.side = SideOutline.read(SideHairLines.FRINGE_SIDE)
			cut.quarter = SideOutline.read(SideHairLines.FRINGE_QUARTER)
			cut.far_quarter = SideOutline.read(SideHairLines.FRINGE_FAR_QUARTER)
			cut.quarter_locks = SideOutline.read(SideHairLines.TEMPLE_QUARTER[swung])
			cut.front = SideOutline.read(SideHairLines.FRINGE_FRONT)
			cut.locks = SideOutline.read(SideHairLines.TEMPLES[swung])
			cut.back = SideOutline.read(SideHairLines.FULL_BACK)
			cut.nape = SideOutline.read(SideHairLines.FULL_NAPE)
		Kind.SWEPT:
			cut._cut_like_a_man(SideHairLines.SWEPT_SIDE, SideHairLines.SWEPT_FRONT, SideHairLines.MAN_BACK)
		Kind.RECEDING:
			cut._cut_like_a_man(SideHairLines.RECEDING_SIDE, SideHairLines.RECEDING_FRONT, SideHairLines.MAN_BACK)
		Kind.RING:
			cut._cut_like_a_man(SideHairLines.RING_SIDE, SideHairLines.RING_FRONT, SideHairLines.RING_BACK)
		Kind.SPIKY:
			cut._cut_like_a_man(SideHairLines.SPIKY_SIDE, SideHairLines.SPIKY_FRONT, SideHairLines.SPIKY_BACK)
		Kind.PARTED, Kind.COVERED:
			cut._cut_like_a_man(SideHairLines.SWEPT_SIDE, SideHairLines.PARTED_FRONT, SideHairLines.MAN_BACK)
			cut.covers_ears = kind == Kind.COVERED
			if cut.covers_ears:
				cut.nape.clear()
		Kind.MATTED:
			cut._cut_like_a_man(SideHairLines.MATTED_SIDE, SideHairLines.MATTED_FRONT, SideHairLines.MATTED_BACK)
			cut.nape = SideOutline.read(SideHairLines.MATTED_NAPE)
		Kind.BALD:
			cut.is_bald = true
			cut.back = SideOutline.read(SideHairLines.BALD_BACK)
		Kind.BOB:
			cut._cut_to_the_chin(swung)
	return cut


func _cut_like_a_man(side_path: String, front_path: String, back_path: String) -> void:
	side = SideOutline.read(side_path)
	quarter = SideOutline.read_bent(side_path, SideSkull.side_to_quarter)
	front = SideOutline.read(front_path)
	back = SideOutline.read(back_path)
	nape = SideOutline.read(SideHairLines.MAN_NAPE)


func _cut_to_the_chin(swung: int) -> void:
	covers_ears = true
	side = SideOutline.read(SideHairLines.BOB_SIDE[swung]) + SideOutline.read(SideHairLines.FRINGE_SIDE)
	quarter = SideOutline.read(SideHairLines.BOB_QUARTER[swung]) + SideOutline.read(SideHairLines.BOB_CAP_QUARTER)
	far_quarter = SideOutline.read(SideHairLines.BOB_FAR_QUARTER[swung])
	front = SideOutline.read(SideHairLines.BOB_FRINGE_FRONT)
	locks = SideOutline.read(SideHairLines.BOB_LOCKS[swung])
	behind = SideOutline.read(SideHairLines.BOB_BEHIND[swung])
	back = SideOutline.read(SideHairLines.BOB_BACK[swung])


func _blend(ahead: SideHairCut, share: float) -> SideHairCut:
	var out := SideHairCut.new()
	out.is_bald = is_bald
	out.covers_ears = covers_ears
	out.side = _blend_all(side, ahead.side, share)
	out.quarter = _blend_all(quarter, ahead.quarter, share)
	out.front = front
	out.back = _blend_all(back, ahead.back, share)
	out.locks = _blend_all(locks, ahead.locks, share)
	out.quarter_locks = _blend_all(quarter_locks, ahead.quarter_locks, share)
	out.far_quarter = _blend_all(far_quarter, ahead.far_quarter, share)
	out.behind = _blend_all(behind, ahead.behind, share)
	out.nape = nape
	return out


static func _blend_all(from: Array[PackedVector2Array], to: Array[PackedVector2Array], share: float) -> Array[PackedVector2Array]:
	var out: Array[PackedVector2Array] = []
	for index: int in from.size():
		out.append(from[index] if from[index] == to[index] else SideOutline.blend(from[index], to[index], share))
	return out
