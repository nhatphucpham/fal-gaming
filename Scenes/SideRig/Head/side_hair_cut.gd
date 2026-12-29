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
## BLUNT: a straight fringe, locks cut at the jaw. CURTAIN: loose from a
## parting, over the ears. SIDE_PART, PIXIE: short and modern. QUEUE: shaved
## up to the crown. CURLY, AFRO: a mass of curls, and a great ball of them.
## SWOOP: parted off the forehead, a long lock before each ear. WOLF: a
## mane in jagged layers.
enum Kind { FRINGE, SWEPT, RECEDING, RING, BALD, BOB, SPIKY, MATTED, PARTED, COVERED, BLUNT, CURTAIN, SIDE_PART, PIXIE, QUEUE, CURLY, AFRO, SWOOP, WOLF }

var is_bald: bool = false
## How far what is pinned to it stands off, against smooth hair.
var bulk: float = 1.0
var covers_ears: bool = false
## Its edge fades into the skin instead of casting a hard shadow.
var is_rooted: bool = false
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


## Streaks of light, in the space of `view` (the profile's for a half-turned
## head).
func get_shine(view: SideHead.View) -> Array[String]:
	const CURLED: Array[String] = ["M-9-21Q-7.4-23.4-5-23.4M-1-24Q1.6-24.6 3.4-22.8M-11.6-13Q-12-15.6-10.4-17M-8.6-15Q-7.4-17.4-5-17M-10-6Q-11.4-8-10.4-10M-6.4-4Q-7.8-6-6-8M-4-20Q-2-21.4 0-20", "M-8-20.6Q-6-23.4-3.6-23M1-23.6Q4-24 5.6-21.8M-10.4-12Q-11.2-15-9.6-17M10.2-11Q11-14 9.6-16.4M-3-19.4Q-.6-21 1.6-19.4"]
	const SMOOTH: Array[String] = ["M-9-19Q-5-22.4 1.6-21.8M-8.4-6.4Q-10.6-9.4-10-13", "M-6.6-20Q-4-22-.6-21.8M2.6-21.6Q5.2-21 6.8-19.2", "M-7-17.6Q-8.4-12-6.4-6M7-17.6Q8.4-12 6.4-6M-3.2-16Q-3.8-12-2.8-8M3.2-16Q3.8-12 2.8-8"]
	var is_side := view == SideHead.View.SIDE or view == SideHead.View.QUARTER
	if covers_ears and behind.size() > 0:
		return [CURLED[0 if is_side else 1]]
	return [SMOOTH[0 if is_side else (1 if view == SideHead.View.FRONT else 2)]]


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
		Kind.BLUNT:
			cut._cut_like_a_man(SideHairLines.BLUNT_SIDE, SideHairLines.BLUNT_FRONT, SideHairLines.FULL_BACK)
			cut.far_quarter = SideOutline.read(SideHairLines.BLUNT_FAR_QUARTER)
			cut.nape = SideOutline.read(SideHairLines.FULL_NAPE)
		Kind.CURTAIN:
			cut._cut_like_a_man(SideHairLines.CURTAIN_SIDE, SideHairLines.CURTAIN_FRONT, SideHairLines.CURTAIN_BACK)
			cut.covers_ears = true
			cut.far_quarter = SideOutline.read(SideHairLines.CURTAIN_FAR_QUARTER)
			cut.nape = SideOutline.read(SideHairLines.FULL_NAPE)
		Kind.SWOOP:
			cut.is_rooted = true
			cut._cut_like_a_man(SideHairLines.SWOOP_SIDE, SideHairLines.SWOOP_FRONT, SideHairLines.MAN_BACK)
			cut.quarter = SideOutline.read(SideHairLines.SWOOP_QUARTER)
		Kind.WOLF:
			cut.is_rooted = true
			cut._cut_like_a_man(SideHairLines.WOLF_SIDE, SideHairLines.WOLF_FRONT, SideHairLines.WOLF_BACK)
			cut.quarter = SideOutline.read(SideHairLines.WOLF_QUARTER)
		Kind.SIDE_PART:
			cut._cut_like_a_man(SideHairLines.SIDE_PART_SIDE, SideHairLines.SIDE_PART_FRONT, SideHairLines.MAN_BACK)
		Kind.PIXIE:
			cut._cut_like_a_man(SideHairLines.PIXIE_SIDE, SideHairLines.PIXIE_FRONT, SideHairLines.PIXIE_BACK)
			cut.nape.clear()
		Kind.QUEUE:
			cut._cut_like_a_man(SideHairLines.QUEUE_SIDE, SideHairLines.RING_FRONT, SideHairLines.MAN_BACK)
		Kind.CURLY:
			cut.bulk = 1.12
			cut._curl([SideHairLines.CURLY_SIDE, SideHairLines.CURLY_FRONT, SideHairLines.CURLY_BACK, SideHairLines.CURLY_FAR_QUARTER, SideHairLines.CURLY_BEHIND], 3.7)
		Kind.AFRO:
			cut.bulk = 1.36
			cut._curl([SideHairLines.AFRO_SIDE, SideHairLines.AFRO_FRONT, SideHairLines.AFRO_BACK, SideHairLines.AFRO_FAR_QUARTER, SideHairLines.AFRO_BEHIND], 3.0)
	return cut


func _cut_like_a_man(side_path: String, front_path: String, back_path: String) -> void:
	side = SideOutline.read(side_path)
	quarter = SideOutline.read_bent(side_path, SideSkull.side_to_quarter)
	front = SideOutline.read(front_path)
	back = SideOutline.read(back_path)
	nape = SideOutline.read(SideHairLines.MAN_NAPE)


# `paths`: side, front, back, the far side half turned, behind the face.
func _curl(paths: Array[String], curl: float) -> void:
	covers_ears = true
	side = [curl_edge(SideOutline.read_shape(paths[0]), curl)]
	quarter = [curl_edge(SideOutline.read_bent(paths[0], SideSkull.side_to_quarter)[0], curl)]
	front = [curl_edge(SideOutline.read_shape(paths[1]), curl)]
	back = [curl_edge(SideOutline.read_shape(paths[2]), curl)]
	far_quarter = [curl_edge(SideOutline.read_shape(paths[3]), curl)]
	behind = [curl_edge(SideOutline.read_shape(paths[4]), curl)]


## The outline in round bumps, each about `curl` wide.
static func curl_edge(edge: PackedVector2Array, curl: float) -> PackedVector2Array:
	const STEPS: int = 5
	const HEIGHT: float = 0.3
	var length := edge[-1].distance_to(edge[0])
	for index: int in range(1, edge.size()):
		length += edge[index].distance_to(edge[index - 1])
	var count := maxi(4, roundi(length / curl))
	var marks := PackedVector2Array()
	var left := 0.0
	for index: int in edge.size():
		var from := edge[index]
		var to := edge[(index + 1) % edge.size()]
		var span := from.distance_to(to)
		while left < span and marks.size() < count:
			marks.append(from.lerp(to, left / span))
			left += length / count
		left -= span
	var way := 1.0 if Geometry2D.is_polygon_clockwise(edge) else -1.0
	var out := PackedVector2Array()
	for index: int in marks.size():
		var from := marks[index]
		var to := marks[(index + 1) % marks.size()]
		for step: int in STEPS:
			var t := float(step) / STEPS
			out.append(from.lerp(to, t) + (to - from).orthogonal() * way * HEIGHT * 4.0 * t * (1.0 - t))
	return out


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
	out.is_rooted = is_rooted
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
