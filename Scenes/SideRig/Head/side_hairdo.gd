class_name SideHairdo
extends RefCounted
## A way to wear hair that goes on any head: how it is cut (SideHairCut),
## what is knotted or stands up on it, and what falls from it. Everything but
## the cut is given in space (SideSpots), so a new hairdo is one entry in
## `_make_all` and one word in the vocabulary.
## [codeblock]
## look.wear_hairdo(&"hair.twin_braids")
## [/codeblock]


## A knot of hair, bound at its root with something of the colour `tie`.
class Knot:
	extends RefCounted
	var at: Vector3
	var radius: float
	var tie: int
	## From its middle to its root.
	var root: Vector3

	func _init(place: Vector3, half: float, bound_with: int, to_root: Vector3) -> void:
		at = place
		radius = half
		tie = bound_with
		root = to_root


## Hair laid along a line: a roll, a loop, a spike that ends in a point.
class Rope:
	extends RefCounted
	var points: PackedVector3Array
	var start: float
	var end: float
	var is_twisted: bool = false

	func _init(along: PackedVector3Array, half_start: float, half_end: float) -> void:
		points = along
		start = half_start
		end = half_end


## One of the tapering strands of a fall: how far from the cord it spreads,
## how much of the cord it follows, how its end curls.
class Plume:
	extends RefCounted
	var spread: float
	var reach: float
	var half: float
	var curl: float
	var color: int
	var tip: int

	func _init(aside: float, share: float, half_width: float, curls: float, from: int = SidePalette.HAIR, to: int = SidePalette.HAIR) -> void:
		spread = aside
		reach = share
		half = half_width
		curl = curls
		color = from
		tip = to


## A pointed lock in space, for a head seen from above: there the paths of
## the details do not fit.
class Leaf:
	extends RefCounted
	var root: Vector3
	var end: Vector3
	var half: float
	var color: int
	var tip: int

	func _init(from: Vector3, to: Vector3, half_width: float, slot: int, tip_slot: int) -> void:
		root = from
		end = to
		half = half_width
		color = slot
		tip = tip_slot


## Hair that hangs and swings: from `root`, on the cord SideStrands.HAIR.
class Fall:
	extends RefCounted
	enum Kind { MASS, TAIL, BRAID, PLUMES }
	var kind: Kind
	var root: Vector3
	var half: float
	var tie: int = SidePalette.RIBBON
	## It comes this far ahead, over the shoulder.
	var ahead: float = 0.0
	## Of a fall of plumes, the lowest first.
	var plumes: Array[Plume] = []

	func _init(hanging_as: Kind, from: Vector3, half_width: float, forward: float = 0.0) -> void:
		kind = hanging_as
		root = from
		half = half_width
		ahead = forward

	## A hat that covers the top presses down what is tied up high.
	func get_root(is_under_hat: bool) -> Vector3:
		const BRIM: float = -9.0
		return Vector3(root.x, maxf(root.y, BRIM), root.z) if is_under_hat else root


var id: StringName
## Its cut; -1 for the one its wearer has when hair is tied.
var cut: int = -1
## The cut under a hat, when its own would not fit; -1 for the same.
var cut_under_hat: int = -1
var knots: Array[Knot] = []
var ropes: Array[Rope] = []
var falls: Array[Fall] = []
## Laid over the cut, the first lowest.
var details: Array[SideHairDetail] = []
## The locks among them as seen from above.
var leaves: Array[Leaf] = []
## Of the cord that all falls hang on: links, and how long each is.
var links: int = 0
var link_length: float = 0.0

static var _all: Dictionary[StringName, SideHairdo] = {}


## By a script's word; null when the word names a cut of the wardrobes.
static func find(hair_id: StringName) -> SideHairdo:
	if _all.is_empty():
		_make_all()
	return _all.get(hair_id)


static func get_ids() -> Array[StringName]:
	find(&"")
	return _all.keys()


## Bands and strands of light among its details, in place of the cut's.
func has_own_light() -> bool:
	return details.any(func(detail: SideHairDetail) -> bool: return detail.strength < 1.0)


func get_kind(usual: SideHairCut.Kind, is_under_hat: bool) -> SideHairCut.Kind:
	if is_under_hat and cut_under_hat >= 0:
		return cut_under_hat as SideHairCut.Kind
	return (cut as SideHairCut.Kind) if cut >= 0 else usual


## Knots and ropes on one side of the head: those over it or those behind.
func paint_top(brush: SideBrush, colors: PackedColorArray, spots: SideSpots, is_over: bool) -> void:
	for rope: Rope in ropes:
		_paint_rope(brush, colors, spots, rope, is_over)
	for knot: Knot in knots:
		if (spots.get_lead(knot.at) > spots.over) == is_over:
			_paint_knot(brush, colors, spots, knot)


func paint_leaves(brush: SideBrush, colors: PackedColorArray, spots: SideSpots, is_over: bool) -> void:
	for leaf: Leaf in leaves:
		if (spots.get_lead(leaf.end) > spots.over) != is_over:
			continue
		var from: Vector2 = spots.see.call(leaf.root)
		var to: Vector2 = spots.see.call(leaf.end)
		var wide := func(t: float) -> float: return leaf.half * spots.size * sin(PI * (0.3 + 0.7 * t)) + 0.05
		brush.add(SideBrush.band(PackedVector2Array([from, from.lerp(to, 0.35), from.lerp(to, 0.7), to]), wide, wide).get_outline(), colors[leaf.color])
		if leaf.tip != leaf.color:
			brush.fade_piece(from, to, colors[leaf.tip])
		brush.flush(1.6)


static func _paint_knot(brush: SideBrush, colors: PackedColorArray, spots: SideSpots, knot: Knot) -> void:
	var middle: Vector2 = spots.see.call(knot.at)
	var root: Vector2 = spots.see.call(knot.at + knot.root)
	var radius := knot.radius * spots.size
	var across := (middle - root).angle() + PI / 2.0
	var tie := SideBrush.ellipse(root, Vector2(radius * 0.72, 1.4), across)
	var is_tie_over := spots.is_facing(knot.root)
	if not is_tie_over:
		brush.draw(tie, colors[knot.tie], 2.0)
	brush.draw(SideBrush.ellipse(middle, Vector2(radius, radius * 0.9), across), colors[SidePalette.HAIR])
	if is_tie_over:
		brush.draw(tie, colors[knot.tie], 2.0)
	var light := colors[SidePalette.HAIR_LIGHT]
	brush.trim(SideBrush.curve(PackedVector2Array([middle + Vector2(-0.5, -0.12) * radius, middle + Vector2(0.0, -0.52) * radius, middle + Vector2(0.58, -0.3) * radius])), light, 0.9)
	brush.trim(SideBrush.curve(PackedVector2Array([middle + Vector2(-0.3, 0.4) * radius, middle + Vector2(0.1, 0.12) * radius, middle + Vector2(0.6, 0.22) * radius])), light, 0.6)


static func _paint_rope(brush: SideBrush, colors: PackedColorArray, spots: SideSpots, rope: Rope, is_over: bool) -> void:
	var seen := spots.see_all(rope.points)
	var hair := colors[SidePalette.HAIR]
	var last := seen.size() - 1
	var shown := PackedInt32Array()
	for index: int in last:
		var middle := (rope.points[index] + rope.points[index + 1]) / 2.0
		if (spots.get_lead(middle) > spots.over) != is_over:
			continue
		shown.append(index)
		var half := lerpf(rope.start, rope.end, float(index) / last)
		brush.add(SideBrush.limb(seen[index], seen[index + 1], half * spots.size, lerpf(rope.start, rope.end, float(index + 1) / last) * spots.size), hair)
	brush.flush()
	if not rope.is_twisted:
		return
	for index: int in shown:
		var along := seen[index + 1] - seen[index]
		if along.length() < 1.2:
			continue
		var side := along.normalized().orthogonal() * rope.start * spots.size * 0.8
		brush.trim(SideBrush.curve(PackedVector2Array([seen[index] - side, seen[index] + along * 0.6, seen[index + 1] + side])), colors[SidePalette.HAIR_LIGHT], 0.8)


## The points of a fall drawn as the cord hangs, its root at `from`.
static func hang(cord: PackedVector2Array, fall: Fall, from: Vector2, face: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	var by := from - cord[0]
	for index: int in cord.size():
		var t := float(index) / (cord.size() - 1)
		out.append(cord[index] + by + Vector2(fall.ahead * face * smoothstep(0.0, 0.45, t), 0.0))
	return out


## `widen` it for a view that shows its broad side.
static func paint_fall(brush: SideBrush, colors: PackedColorArray, line: PackedVector2Array, fall: Fall, widen: float = 1.0) -> void:
	match fall.kind:
		Fall.Kind.MASS:
			_paint_mass(brush, colors, line, fall.half * widen)
		Fall.Kind.TAIL:
			_paint_tail(brush, colors, line, fall)
		Fall.Kind.BRAID:
			_paint_braid(brush, colors, line, fall)
		Fall.Kind.PLUMES:
			_paint_plumes(brush, colors, line, fall, widen)


# Each on its own way from the root, so that they part as they fall.
static func _paint_plumes(brush: SideBrush, colors: PackedColorArray, line: PackedVector2Array, fall: Fall, widen: float) -> void:
	const STEPS: int = 9
	for plume: Plume in fall.plumes:
		var points := PackedVector2Array()
		for index: int in STEPS:
			var t := float(index) / (STEPS - 1)
			var on := _get_on(line, t * plume.reach)
			var across := (_get_on(line, minf(1.0, t * plume.reach + 0.05)) - _get_on(line, maxf(0.0, t * plume.reach - 0.05))).normalized().orthogonal()
			points.append(on + across * (plume.spread * widen * smoothstep(0.0, 0.8, t) + plume.curl * sin(t * PI * 1.5) * t))
		var wide := func(t: float) -> float: return plume.half * (0.5 + 0.5 * sin(PI * minf(1.0, t * 0.9 + 0.12))) * (1.0 - pow(t, 3.0)) + 0.05
		var band := SideBrush.band(points, wide, wide)
		brush.add(band.get_outline(), colors[plume.color])
		if plume.tip != plume.color:
			brush.fade_piece(points[2], points[-1], colors[plume.tip])
		brush.flush(2.2)
		for share: float in [0.45, -0.3]:
			var streak := PackedVector2Array()
			for index: int in range(band.spine.size() / 8, band.spine.size() * 2 / 3):
				streak.append(band.spine[index].lerp(band.left[index] if share > 0.0 else band.right[index], absf(share)))
			brush.trim(streak, Color(colors[SidePalette.HAIR_LIGHT], 0.8), 0.6)
	if fall.half > 0.0:
		_paint_tie(brush, colors[fall.tie], line[0], line[1], fall.half)


static func _paint_mass(brush: SideBrush, colors: PackedColorArray, line: PackedVector2Array, half: float) -> void:
	var wide := func(t: float) -> float: return half * (0.72 + 0.28 * sin(PI * minf(1.0, t * 1.2))) * (1.0 - 0.9 * pow(t, 7.0))
	var mass := SideBrush.band(line, wide, wide)
	brush.draw(mass.get_outline(), colors[SidePalette.HAIR])
	# It grows out of the hair above, with no edge between them.
	brush.fill(SideBrush.ellipse(line[0], Vector2(half * 0.68, 3.2)), colors[SidePalette.HAIR])
	for share: float in [0.55, -0.45, 0.08]:
		var streak := PackedVector2Array()
		for index: int in range(mass.spine.size() / 6, mass.spine.size() * 5 / 6):
			streak.append(mass.spine[index].lerp(mass.left[index] if share > 0.0 else mass.right[index], absf(share)))
		brush.trim(streak, colors[SidePalette.HAIR_LIGHT], 0.8)


static func _paint_tail(brush: SideBrush, colors: PackedColorArray, line: PackedVector2Array, fall: Fall) -> void:
	var wide := func(t: float) -> float: return fall.half * (0.4 + 0.6 * sin(PI * minf(1.0, t * 0.85 + 0.1))) * (1.0 - 0.9 * pow(t, 4.0))
	var tail := SideBrush.band(line, wide, wide)
	brush.draw(tail.get_outline(), colors[SidePalette.HAIR])
	var streak := PackedVector2Array()
	for index: int in range(2, tail.spine.size() * 3 / 4):
		streak.append(tail.spine[index].lerp(tail.right[index], 0.45))
	brush.trim(streak, colors[SidePalette.HAIR_LIGHT], 0.8)
	_paint_tie(brush, colors[fall.tie], line[0], line[1], fall.half * 0.62)


# One plump link after the other, and a tuft below the ribbon.
static func _paint_braid(brush: SideBrush, colors: PackedColorArray, line: PackedVector2Array, fall: Fall) -> void:
	const PER_LINK: float = 1.45
	const TUFT: float = 0.86
	var hair := colors[SidePalette.HAIR]
	var spine := ShapeCanvas.smooth(line, 4)
	var length := 0.0
	for index: int in range(1, spine.size()):
		length += spine[index].distance_to(spine[index - 1])
	var count := maxi(3, roundi(length * TUFT / (fall.half * PER_LINK)))
	var from := spine[int(TUFT * (spine.size() - 1))]
	brush.draw(SideBrush.limb(from, spine[-1], fall.half * 0.75, 0.4), hair)
	for link: int in range(count - 1, -1, -1):
		var a := _get_on(spine, TUFT * link / count)
		var b := _get_on(spine, TUFT * (link + 1.0) / count)
		var half := fall.half * lerpf(1.0, 0.68, float(link) / count)
		var side := (b - a).normalized().orthogonal() * half * 0.42
		var way := 1.0 if link % 2 == 0 else -1.0
		brush.draw(SideBrush.limb(a + side * way, b - side * way * 0.6, half * 0.86, half * 0.6), hair, 2.0)
		brush.trim(PackedVector2Array([a + side * way * 1.5, a.lerp(b, 0.7)]), colors[SidePalette.HAIR_LIGHT], 0.8)
	_paint_tie(brush, colors[fall.tie], from, spine[-1], fall.half * 0.66)


static func _get_on(line: PackedVector2Array, share: float) -> Vector2:
	var at := clampf(share, 0.0, 1.0) * (line.size() - 1)
	var index := mini(int(at), line.size() - 2)
	return line[index].lerp(line[index + 1], at - index)


static func _paint_tie(brush: SideBrush, color: Color, at: Vector2, to: Vector2, half: float) -> void:
	var side := (to - at).normalized().orthogonal() * half
	brush.draw(SideBrush.limb(at - side, at + side, 1.1, 1.1), color, 2.0)


static func _make_all() -> void:
	const KIND := SideHairCut.Kind
	var braid := _add(&"hair.braid")
	braid._let_fall(9, 4.4, [Fall.new(Fall.Kind.BRAID, Vector3(-10.6, -4.6, 0.0), 2.7)])
	var twin_braids := _add(&"hair.twin_braids")
	twin_braids._let_fall(7, 3.9, _on_both_sides(Fall.Kind.BRAID, Vector3(-5.4, -4.6, 8.4), 2.2, 7.0))
	var twin_tails := _add(&"hair.twin_tails")
	twin_tails._let_fall(7, 4.2, _on_both_sides(Fall.Kind.TAIL, Vector3(-7.4, -18.6, 9.0), 3.6, 0.0))
	_add(&"hair.loose", KIND.CURTAIN)._let_fall(9, 4.6, [Fall.new(Fall.Kind.MASS, Vector3(-7.4, -7.4, 0.0), 5.2)])
	_add(&"hair.blunt", KIND.BLUNT)._let_fall(10, 5.0, [Fall.new(Fall.Kind.MASS, Vector3(-7.4, -7.4, 0.0), 5.4)])
	_add(&"hair.curly", KIND.CURLY)
	_add(&"hair.afro", KIND.AFRO).cut_under_hat = KIND.CURLY
	_make_phoenix(_add(&"hair.phoenix", KIND.SWOOP))
	_make_wolf(_add(&"hair.wolf", KIND.WOLF))
	_add(&"hair.side_part", KIND.SIDE_PART)
	_add(&"hair.pixie", KIND.PIXIE)
	var mohawk := _add(&"hair.mohawk", KIND.BALD)
	mohawk.ropes = _raise_crest()
	var coiled := _add(&"hair.coiled", KIND.PARTED)
	coiled.ropes = [_make_coil()]
	_add(&"hair.low_bun", KIND.PARTED).knots = [Knot.new(Vector3(-13.6, -6.6, 0.0), 4.7, SidePalette.RIBBON, Vector3(3.4, -0.6, 0.0))]
	_add(&"hair.double_bun").knots = [
		Knot.new(Vector3(-2.6, -25.4, -7.6), 4.5, SidePalette.RIBBON, Vector3(0.0, 4.2, 1.6)), Knot.new(Vector3(-2.6, -25.4, 7.6), 4.5, SidePalette.RIBBON, Vector3(0.0, 4.2, -1.6)),
	]
	_make_palace(_add(&"hair.palace", KIND.PARTED))
	var queue := _add(&"hair.queue", KIND.QUEUE)
	queue._let_fall(9, 5.2, [Fall.new(Fall.Kind.BRAID, Vector3(-11.0, -6.4, 0.0), 2.3)])


static func _add(hair_id: StringName, kind: int = -1) -> SideHairdo:
	var out := SideHairdo.new()
	out.id = hair_id
	out.cut = kind
	_all[hair_id] = out
	return out


func _let_fall(points: int, length: float, all: Array[Fall]) -> void:
	links = points
	link_length = length
	falls = all


static func _on_both_sides(kind: Fall.Kind, at: Vector3, half: float, ahead: float) -> Array[Fall]:
	return [Fall.new(kind, Vector3(at.x, at.y, -at.z), half, ahead), Fall.new(kind, at, half, ahead)]


# Spikes from the brow to the nape, the highest on the crown.
static func _raise_crest() -> Array[Rope]:
	const SPIKES: int = 9
	const MIDDLE := Vector3(-1.6, -13.2, 0.0)
	var out: Array[Rope] = []
	for index: int in SPIKES:
		var t := float(index) / (SPIKES - 1)
		var way := Vector3.LEFT.rotated(Vector3.BACK, deg_to_rad(lerpf(122.0, -14.0, t)))
		var root := MIDDLE + way * 9.0
		var high := 3.6 + 5.6 * sin(PI * (0.16 + 0.76 * t))
		out.append(Rope.new(PackedVector3Array([root, root + way * (high * 0.5 + 1.0), root + way * (high + 1.6) + Vector3(-1.6, 0.0, 0.0)]), 2.6, 0.5))
	return out


# A twisted roll all round the head, higher in front.
static func _make_coil() -> Rope:
	const STEPS: int = 22
	var ring := PackedVector3Array()
	for index: int in STEPS + 1:
		var angle := TAU * index / STEPS
		ring.append(Vector3(-1.8 + 10.4 * cos(angle), -19.6 - 1.6 * cos(angle), 10.6 * sin(angle)))
	var coil := Rope.new(ring, 3.1, 3.1)
	coil.is_twisted = true
	return coil


# Two tall loops beside a knot on the crown.
static func _make_palace(out: SideHairdo) -> void:
	const STEPS: int = 10
	for side: float in [-1.0, 1.0]:
		var loop := PackedVector3Array()
		for index: int in STEPS + 1:
			var angle := lerpf(0.0, TAU, float(index) / STEPS)
			loop.append(Vector3(-4.4 - 0.8 * sin(angle), -28.6 + 6.0 * cos(angle), side * (5.6 + 3.9 * sin(angle) + 1.8 * (1.0 - cos(angle)) / 2.0)))
		out.ropes.append(Rope.new(loop, 1.9, 1.9))
	out.knots = [Knot.new(Vector3(-4.6, -25.6, 0.0), 4.4, SidePalette.GOLD, Vector3(0.6, 4.2, 0.0)), Knot.new(Vector3(-13.0, -7.0, 0.0), 4.0, SidePalette.GOLD, Vector3(3.0, -0.6, 0.0))]


# A high tail of long plumes, lighter at their ends, a braid round the head
# and a loose lock on either side of the face.
static func _make_phoenix(out: SideHairdo) -> void:
	const HAIR := SidePalette.HAIR
	const GLOW := SidePalette.HAIR_ACCENT
	const BRAID: Array[Vector3] = [Vector3(6.4, -19.8, 4.6), Vector3(4.4, -20.4, 7.4), Vector3(0.4, -21.4, 8.9), Vector3(-4.0, -22.4, 7.8), Vector3(-8.0, -23.4, 4.4)]
	for side: float in [-1.0, 1.0]:
		var along := PackedVector3Array()
		for index: int in (BRAID.size() - 1) * 2 + 1:
			var at := BRAID[index / 2].lerp(BRAID[mini(index / 2 + 1, BRAID.size() - 1)], fmod(index, 2.0) / 2.0)
			along.append(Vector3(at.x, at.y, at.z * side))
		var braid := Rope.new(along, 0.55, 1.15)
		braid.is_twisted = true
		out.ropes.append(braid)
	out.knots = [Knot.new(Vector3(-9.4, -25.0, 0.0), 3.7, SidePalette.RIBBON, Vector3(1.6, 3.2, 0.0))]
	var tail := Fall.new(Fall.Kind.PLUMES, Vector3(-11.4, -23.4, 0.0), 2.4)
	tail.plumes = [
		Plume.new(-5.4, 0.8, 2.7, -2.4, HAIR, GLOW), Plume.new(4.6, 0.72, 2.5, 2.2, HAIR, GLOW),
		Plume.new(-2.0, 1.0, 3.2, 2.0, HAIR, GLOW), Plume.new(1.6, 0.88, 2.9, -1.6, HAIR, GLOW),
	]
	out._let_fall(11, 5.2, [tail])
	out.details = [
		SideHairDetail.new(SidePalette.HAIR_LIGHT, "M2.4-17.4Q-4-20.2-9.4-17.4Q-11.4-14.6-11.4-10.8Q-10.2-13.2-8.8-13.4Q-8-15.4-6-15.2Q-4.4-17-2.4-16Q0-17.4 2.4-17.4Z", "M2.2-20.4Q6.6-18 7.9-12.4Q8.4-15 8.9-15.4Q8.2-19.6 4.4-22Q3.4-21.6 2.2-20.4Z", "M8.6-13.4Q5-16.4 .6-16.6L.6-12.4Q2.2-10.6 3.6-13Q5-11 6.6-13Q7.6-12 8.6-13.4Z").pair().glow(0.18).turned("M1.8-17.4Q-3.4-20-7.8-17.4Q-9.6-14.6-9.6-10.8Q-8.8-13.4-7.8-13.6Q-7-15.4-5.4-15.2Q-4-17-2.2-16Q0-17.4 1.8-17.4Z"),
		SideHairDetail.new(SidePalette.HAIR_LIGHT, "M3-15.6Q-3-19-9-22.4M1.4-14Q-4-17.6-9.2-21.8M-6.2-14.2Q-8.6-18-9.4-22M-9.4-6Q-11.8-14-10-21.6M-8.2-4Q-10.6-9-10.4-14", "M1.4-21.2Q6.4-18 8.2-11M1.8-22.4Q7.4-19.4 9-12.6M1-20.2Q5.6-17.4 7.6-12", "M8.4-7Q9-15 3-22.4M6-5Q7.4-14 1.8-22.4M3.2-4.4Q4.4-13 .8-22").pair().thin(0.4).glow(0.55).turned("M2-15.8Q-3-19-7.4-22.4M-.4-14.6Q-4.4-17.6-7.6-21.8M-7-14.4Q-8.4-18-8-22M-9.2-7Q-10.6-14-8.6-21.6M-8.2-4.4Q-9.8-9-9.6-14"),
		SideHairDetail.new(HAIR, "M4.6-17.2Q2-14 2.2-10Q2.7-6 1.8-2.6Q1.2 .4 2.8 3Q-.4 1.4-.7-2Q-.7-5.4 .3-8.6Q.6-13.4 4.6-17.2Z", "M-5.6-17.6Q-8-14-7.4-9.8Q-6.8-6-7.4-2.6Q-7.8 .4-6.4 3Q-9.2 1.4-9.4-2Q-9.6-5.4-9-8.8Q-9.2-14-5.6-17.6Z").fade(GLOW).before_face().pair(),
		SideHairDetail.new(SidePalette.HAIR_LIGHT, "M3-14.6Q1-12 1-8.8Q1-4.6 .6-1.6M2.2-13Q1.4-10 1.6-7", "M-6.6-15.6Q-8.4-12.6-8.2-9Q-8-5-8.4-1.6M-7.2-13.4Q-7.8-10.6-7.6-7.4").before_face().pair().thin(0.4).glow(0.55),
	]
	for side: float in [-1.0, 1.0]:
		out.leaves.append(Leaf.new(Vector3(4.6, -17.0, side * 6.6), Vector3(3.0, 2.6, side * 7.6), 1.6, HAIR, GLOW))


# Tufts tied up on the crown with a cord, a mane below them, and one loose
# lock of another colour before the face.
static func _make_wolf(out: SideHairdo) -> void:
	const HAIR := SidePalette.HAIR
	const GREY := SidePalette.HAIR_ACCENT
	const ROOT := Vector3(-8.8, -23.4, 0.0)
	# Which way each tuft points, how long it is.
	const TUFTS: Array[Vector3] = [Vector3(-10.6, -0.2, 0.0), Vector3(-4.2, -9.4, -1.2), Vector3(-11.8, -4.6, -1.8), Vector3(-9.0, -8.2, 0.6)]
	for tuft: Vector3 in TUFTS:
		out.ropes.append(Rope.new(PackedVector3Array([ROOT, ROOT + tuft * 0.55 + Vector3(0.0, -0.8, 0.0), ROOT + tuft + Vector3(-0.6, 0.6, 0.0)]), 1.9, 0.25))
	out.knots = [Knot.new(ROOT + Vector3(-1.8, -1.5, 0.0), 2.3, SidePalette.RIBBON, Vector3(1.4, 1.5, 0.0))]
	var mane := Fall.new(Fall.Kind.PLUMES, Vector3(-9.0, -3.4, 0.0), 0.0)
	mane.plumes = [
		Plume.new(5.2, 0.66, 2.4, 1.8), Plume.new(-4.8, 0.7, 2.4, -1.6), Plume.new(2.4, 0.9, 2.7, -1.2),
		Plume.new(-2.4, 1.0, 2.7, 1.4), Plume.new(0.4, 0.82, 1.9, -1.8),
	]
	out._let_fall(9, 4.4, [mane])
	out.details = [
		SideHairDetail.new(SidePalette.HAIR_LIGHT, "M7-20.2Q3.6-23.6-1.6-23.6Q-7.6-23.2-10.8-18Q-8.8-19.4-7.6-18.8Q-6.6-20.6-4.6-20.2Q-3-21.8-1-20.8Q1.4-22 3-20.6Q5-21.4 7-20.2Z", "M-8-17.2Q-6.4-22.4-1.4-23.2Q-2.6-21.6-2.4-19.4Q-4-20.6-4.6-18.2Q-6.2-19.2-8-17.2ZM1.4-23.2Q6.4-22.2 8.4-16.6Q6.8-18.4 5.8-17.6Q5-20 3.6-19.4Q3-21.6 1.4-23.2Z", "M-9-14.6Q-5-17.6 0-17.6Q5-17.6 9-14.6Q7.6-12.6 6.6-13.6Q5-11.4 3.6-13.4Q1.6-11 0-13Q-1.6-11-3.6-13.4Q-5-11.4-6.6-13.6Q-7.6-12.6-9-14.6Z").glow(0.18).turned("M7.6-20Q4.4-23.4-.6-23.6Q-6-23.2-8.8-18.2Q-7.2-19.4-6.2-18.8Q-5.2-20.6-3.4-20.2Q-2-21.8 0-20.8Q2.2-22 3.8-20.6Q5.6-21.4 7.6-20Z"),
		SideHairDetail.new(SidePalette.HAIR_LIGHT, "M8.4-18.6Q3-23.4-6-23.4M6-17.4Q1-21.6-7-22.2M2.6-16.4Q-1-20-7.6-21.2M-6.4-14.6Q-8.6-17.6-8.4-20.6M-10-10Q-11.6-15-9.4-20.4M-12-7Q-13.2-13-10.6-19.4M-11.6-5Q-12.6-2-11.6 1M-9-6Q-10-1.6-9 2.4M-6.6-5Q-7.2-1.6-6.4 1.6", "M-6.6-16.4Q-5.4-21.4-1-25M-3.2-18.8Q-2.6-22-.4-25M4-17Q3.6-21.6 .8-25M7.2-15.6Q6-21.4 1.6-25M9.2-13Q9.2-8 8.4-3", "M-8-8Q-9-17-2-24M-5-6Q-6-16-1.2-24M-2-5Q-2.6-15-.4-24M2-5Q2.6-15 .4-24M5-6Q6-16 1.2-24M8-8Q9-17 2-24").thin(0.4).glow(0.55).turned("M8.6-18.4Q3.6-23.2-4.4-23.4M6.4-17.4Q1.8-21.4-5.4-22.2M3-16.6Q-.4-19.8-6-21.2M-6.6-14.8Q-7.8-17.8-7-20.6M-9.4-10Q-10.4-15.4-8-20.4M-9.8-6Q-10.2-2-9.4 1M-7.6-5Q-8.2-1.4-7.4 2M-5.6-4.6Q-6-1.8-5.4 .8"),
		SideHairDetail.new(GREY, "M5.6-18.6Q2-17 1.2-13Q.7-9.4 1.8-6.4Q2.6-3.2 .9 1Q4-2.4 3.6-6.6Q2.6-10 3-12.8Q3.6-16.4 5.6-18.6Z", "M-3.6-20Q-7.4-17.6-8.4-13.4Q-9-9.6-8.2-6.6Q-7.4-3.4-8.6 .8Q-5.6-2.6-5.9-6.6Q-6.8-10-6.4-12.8Q-5.8-16.8-3.6-20Z").before_face(),
		SideHairDetail.new(HAIR, "M4-17.4Q2.6-15.4 2.2-12.8Q1.8-9.6 2.8-6.4Q3-3.4 1.9-.8M3-15.4Q2-13 1.8-10.6", "M-4.8-18.6Q-6.8-16-7.4-13Q-7.9-9.6-7-6.6Q-6.4-3.4-7.5-.6M-5.8-16.8Q-6.6-14.6-6.9-12").before_face().thin(0.4).glow(0.5),
	]
	out.leaves = [Leaf.new(Vector3(5.4, -17.6, 6.0), Vector3(3.0, 1.0, 8.4), 1.7, GREY, GREY)]
