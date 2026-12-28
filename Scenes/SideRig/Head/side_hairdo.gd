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


## Hair that hangs and swings: from `root`, on the cord SideStrands.HAIR.
class Fall:
	extends RefCounted
	enum Kind { MASS, TAIL, BRAID }
	var kind: Kind
	var root: Vector3
	var half: float
	var tie: int = SidePalette.RIBBON
	## It comes this far ahead, over the shoulder.
	var ahead: float = 0.0

	func _init(hanging_as: Kind, from: Vector3, half_width: float, forward: float = 0.0) -> void:
		kind = hanging_as
		root = from
		half = half_width
		ahead = forward


var id: StringName
## Its cut; -1 for the one its wearer has when hair is tied.
var cut: int = -1
## The cut under a hat, when its own would not fit; -1 for the same.
var cut_under_hat: int = -1
var knots: Array[Knot] = []
var ropes: Array[Rope] = []
var falls: Array[Fall] = []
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
	var phoenix := _add(&"hair.phoenix", KIND.SWOOP)
	phoenix.knots = [Knot.new(Vector3(-9.4, -24.6, 0.0), 3.9, SidePalette.RIBBON, Vector3(2.6, 3.4, 0.0))]
	phoenix._let_fall(10, 5.2, [Fall.new(Fall.Kind.TAIL, Vector3(-11.2, -22.4, 0.0), 4.8)])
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
