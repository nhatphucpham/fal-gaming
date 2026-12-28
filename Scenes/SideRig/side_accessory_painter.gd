class_name SideAccessoryPainter
extends RefCounted
## Paints accessories on a head or a body it only knows by its spots
## (SideSpots), so one painter serves the four drawn views and the view from
## above.
## [codeblock]
## SideAccessoryPainter.paint_pins(brush, s, SideSpots.on_head(view), true)
## [/codeblock]

const _WIDTH: float = 2.0
## Radius of the neck and how far the chest is ahead of it.
const _NECKS: Dictionary[SideBody.Head, Vector2] = {
	SideBody.Head.WOMAN: Vector2(4.4, 8.0), SideBody.Head.MAN: Vector2(7.4, 13.5), SideBody.Head.SCHOLAR: Vector2(4.8, 8.0), SideBody.Head.CHILD: Vector2(3.4, 4.8),
	SideBody.Head.STOUT: Vector2(7.6, 13.0), SideBody.Head.GAUNT: Vector2(4.0, 7.0), SideBody.Head.OLD_MAN: Vector2(4.6, 8.0), SideBody.Head.OLD_WOMAN: Vector2(4.6, 8.0),
}


static func get_worn(s: SideSubject, place: SideAccessory.Place) -> SideAccessory:
	for worn: SideAccessory in s.look.accessories:
		if worn.place == place:
			return worn
	return null


## How far the chest is ahead of the neck.
static func get_chest(s: SideSubject) -> float:
	return _NECKS[s.frame.body.head].y


## `find_lines`: func(piece_front: String, piece_side: String) ->
## Array[PackedVector2Array], where they lie on this very face.
static func paint_face(brush: SideBrush, s: SideSubject, find_lines: Callable) -> void:
	var worn := get_worn(s, SideAccessory.Place.FACE)
	if worn == null or s.is_plain:
		return
	for piece: SideAccessory.FacePiece in worn.face:
		var color := worn.color if piece.color.a == 0.0 else piece.color
		var holes: Array[PackedVector2Array] = find_lines.call(piece.front_holes, piece.side_holes)
		for hole: PackedVector2Array in holes:
			brush.canvas.push_cut(hole)
		for part: PackedVector2Array in find_lines.call(piece.front, piece.side):
			if piece.width > 0.0:
				if piece.width > 1.0 and piece.color.a == 0.0 and color.get_luminance() > 0.2:
					brush.trim(part, SidePalette.INK, piece.width + 1.3)
				brush.trim(part, color, piece.width)
			elif color.a < 1.0:
				brush.fill(part, color)
			else:
				brush.draw(part, color, _WIDTH)
		if not holes.is_empty():
			brush.canvas.pop_clip(holes.size())
			for hole: PackedVector2Array in holes:
				brush.line(hole, SidePalette.INK, 0.9, true)


## What is worn in the hair and at the ears: that over the head, or that
## behind it. A thick head of hair (`bulk`) pushes it out.
static func paint_pins(brush: SideBrush, s: SideSubject, spots: SideSpots, is_over: bool, has_hat: bool, has_ears: bool, bulk: float) -> void:
	for worn: SideAccessory in s.look.accessories:
		var is_ear := worn.place == SideAccessory.Place.EAR
		if s.is_plain or not (has_ears if is_ear else worn.place == SideAccessory.Place.PIN and not has_hat):
			continue
		if worn.arc != Vector2.ZERO and is_over and not has_hat:
			_paint_arc(brush, spots, worn, bulk)
		for trinket: SideAccessory.Trinket in worn.trinkets:
			# Earrings hang free of the head and are seen past its edge.
			var lead := spots.get_lead(trinket.at) + (1.0 if is_ear else 0.0)
			if (lead > spots.over) == is_over:
				_paint_trinket(brush, spots, trinket, worn.color if trinket.color.a == 0.0 else trinket.color, 1.0 if is_ear else bulk)


static func _push_out(at: Vector3, bulk: float) -> Vector3:
	const MIDDLE := Vector3(-1.5, -13.4, 0.0)
	return MIDDLE + (at - MIDDLE) * bulk


static func _paint_trinket(brush: SideBrush, spots: SideSpots, trinket: SideAccessory.Trinket, color: Color, bulk: float) -> void:
	var at: Vector2 = spots.see.call(_push_out(trinket.at, bulk))
	var size := trinket.size * spots.size
	match trinket.kind:
		SideAccessory.Trinket.Kind.FLOWER:
			brush.draw(SideBrush.blossom(at, size * 1.2), color, _WIDTH)
			brush.fill(SideBrush.dot(at, size * 0.4, 10), Color("ffe08a"))
		SideAccessory.Trinket.Kind.BEAD, SideAccessory.Trinket.Kind.DISC:
			brush.draw(SideBrush.dot(at, size), color, _WIDTH)
			brush.fill(SideBrush.dot(at + Vector2(0.3, -0.35) * size, size * 0.3, 8), color.lerp(Color.WHITE, 0.6))
		SideAccessory.Trinket.Kind.STICK:
			var line := PackedVector2Array([at, spots.see.call(_push_out(trinket.end, bulk))])
			brush.trim(line, SidePalette.INK, size * 2.0 + 1.5)
			brush.trim(line, color, size * 2.0)
		SideAccessory.Trinket.Kind.BOW:
			_paint_bow(brush, at, size, color)


static func _paint_bow(brush: SideBrush, at: Vector2, size: float, color: Color) -> void:
	for side: float in [-1.0, 1.0]:
		brush.draw(SideBrush.limb(at, at + Vector2(0.75 * side, 0.85) * size, size * 0.12, size * 0.24), color, _WIDTH)
	for side: float in [-1.0, 1.0]:
		var loop := SideBrush.blob(PackedVector2Array([at, at + Vector2(0.62 * side, -0.62) * size, at + Vector2(1.18 * side, -0.4) * size, at + Vector2(1.1 * side, 0.3) * size, at + Vector2(0.55 * side, 0.3) * size]))
		brush.draw(loop, color, _WIDTH)
		brush.trim(PackedVector2Array([at + Vector2(0.3 * side, -0.05) * size, at + Vector2(0.8 * side, -0.12) * size]), color.lerp(SidePalette.INK, 0.4), 0.8)
	brush.draw(SideBrush.ellipse(at, Vector2(0.28, 0.34) * size), color.lerp(Color.WHITE, 0.15), _WIDTH)


# Only what is turned to us: seen from the side it is the near half.
static func _paint_arc(brush: SideBrush, spots: SideSpots, worn: SideAccessory, bulk: float) -> void:
	const STEPS: int = 18
	const LOWEST: float = -14.0
	const HALF_WAYS := Vector2(10.6, 11.6)
	const MIDDLE: float = -13.4
	var runs: Array[PackedVector2Array] = [PackedVector2Array()]
	for step: int in STEPS + 1:
		var angle := deg_to_rad(lerpf(LOWEST, 180.0 - LOWEST, float(step) / STEPS))
		var at := Vector3(worn.arc.x, MIDDLE - HALF_WAYS.y * bulk * sin(angle), HALF_WAYS.x * bulk * cos(angle))
		if spots.get_lead(at) > minf(spots.over, -spots.over) - 3.0:
			runs[-1].append(spots.see.call(at))
		elif not runs[-1].is_empty():
			runs.append(PackedVector2Array())
	for run: PackedVector2Array in runs:
		if run.size() > 1:
			var line := SideBrush.curve(run)
			brush.trim(line, SidePalette.INK, worn.arc.y * 2.0 * spots.size + _WIDTH)
			brush.trim(line, worn.color, worn.arc.y * 2.0 * spots.size)


## Before the head, after the clothes. `spots` count from the neck's end.
static func paint_neck(brush: SideBrush, s: SideSubject, spots: SideSpots) -> void:
	var worn := get_worn(s, SideAccessory.Place.NECK)
	if get_worn(s, SideAccessory.Place.BACK) != null and not s.is_plain and not spots.is_level() and spots.is_facing(Vector3.RIGHT):
		paint_clasp(brush, s, spots)
	if worn == null or s.is_plain:
		return
	var measure := _NECKS[s.frame.body.head]
	var ring := worn.neck
	var is_from_behind := spots.get_lead(Vector3.RIGHT) < -0.2
	if ring.has_corner_behind and spots.get_lead(Vector3.RIGHT) < 0.3:
		var corner := PackedVector2Array([spots.see.call(Vector3(-measure.x, 0.0, measure.x * 1.5)), spots.see.call(Vector3(-measure.x - 2.6, 9.0, 0.0)), spots.see.call(Vector3(-measure.x, 0.0, -measure.x * 1.5))])
		brush.draw(corner, worn.color, _WIDTH)
	if not is_from_behind:
		for tail: Vector3 in ring.tails:
			_paint_tail(brush, spots, worn, measure, tail)
	var line := _get_ring(spots, ring, measure)
	if ring.is_beaded:
		_paint_beads(brush, line, worn.color, ring.half * spots.size)
	elif ring.half < 1.0:
		brush.trim(line, SidePalette.INK, ring.half * 2.0 + 1.6)
		brush.trim(line, worn.color, ring.half * 2.0)
	else:
		var wide := func(t: float) -> float: return ring.half * spots.size * (0.82 + 0.18 * sin(PI * t))
		var band := SideBrush.band(line, wide, wide)
		brush.draw(band.get_outline(), worn.color, _WIDTH)
		_paint_folds(brush, band, worn.color, ring.stripes)
	if is_from_behind:
		return
	var front := _get_front(ring, measure)
	if ring.has_knot:
		brush.draw(SideBrush.ellipse(spots.see.call(front + Vector3(0.6, 0.6, 0.0)), Vector2(0.62, 0.72) * maxf(ring.half, 1.9) * spots.size * 1.5), worn.color, _WIDTH)
	if ring.pendant.a > 0.0:
		brush.draw(SideBrush.ellipse(spots.see.call(front + Vector3(0.4, 1.8, 0.0)), Vector2(1.5, 1.9) * spots.size), ring.pendant, _WIDTH)


## What holds a cloak together before the throat.
static func paint_clasp(brush: SideBrush, s: SideSubject, spots: SideSpots) -> void:
	var measure := _NECKS[s.frame.body.head]
	var worn := get_worn(s, SideAccessory.Place.BACK)
	var ring := SideAccessory.NeckRing.new()
	ring.radius = 1.3
	ring.drop = 3.0
	var line := _get_ring(spots, ring, measure)
	brush.trim(line, SidePalette.INK, 4.4)
	brush.trim(line, worn.color, 2.8)
	brush.draw(SideBrush.dot(spots.see.call(_get_front(ring, measure) + Vector3(0.4, 0.0, 0.0)), 1.7), s.colors[SidePalette.GOLD], _WIDTH)


# The lowest place of a ring, on the chest.
static func _get_front(ring: SideAccessory.NeckRing, measure: Vector2) -> Vector3:
	var ahead := lerpf(measure.x * ring.radius, measure.y, clampf(ring.drop / 9.0, 0.0, 1.0))
	return Vector3(ahead, ring.low + ring.drop, 0.0)


# Round the side turned to us, end to end.
static func _get_ring(spots: SideSpots, ring: SideAccessory.NeckRing, measure: Vector2) -> PackedVector2Array:
	const STEPS: int = 14
	const REACH: float = 2.0
	var front := _get_front(ring, measure)
	var to_us := atan2(spots.get_lead(Vector3.BACK), spots.get_lead(Vector3.RIGHT))
	var line := PackedVector2Array()
	for step: int in STEPS + 1:
		var angle := to_us + lerpf(-REACH, REACH, float(step) / STEPS)
		var ahead := (1.0 + cos(angle)) / 2.0
		var out := lerpf(-measure.x * ring.radius, front.x, ahead)
		line.append(spots.see.call(Vector3(out, ring.low - 1.0 + (ring.drop + 1.0) * pow(ahead, 1.6), measure.x * ring.radius * sin(angle))))
	return SideBrush.curve(line)


static func _paint_beads(brush: SideBrush, line: PackedVector2Array, color: Color, half: float) -> void:
	var walked := half
	for index: int in range(1, line.size()):
		walked += line[index].distance_to(line[index - 1])
		if walked >= half * 1.8:
			walked = 0.0
			brush.draw(SideBrush.dot(line[index], half, 12), color, 1.6)
			brush.fill(SideBrush.dot(line[index] + Vector2(0.3, -0.4) * half, half * 0.3, 6), color.lerp(Color.WHITE, 0.5))


static func _paint_folds(brush: SideBrush, band: SideBrush.Band, color: Color, stripes: Color) -> void:
	const FOLDS: int = 4
	const STRIPES: int = 11
	if stripes.a > 0.0:
		for index: int in STRIPES:
			var at := int((index + 0.5) / STRIPES * (band.spine.size() - 1))
			brush.trim(PackedVector2Array([band.left[at], band.right[at]]), stripes, 1.0)
		brush.trim(band.spine, stripes, 0.8)
		return
	for fold: int in FOLDS:
		var from := int((fold + 0.35) / FOLDS * (band.spine.size() - 1))
		var to := mini(from + band.spine.size() / 7, band.spine.size() - 1)
		brush.trim(PackedVector2Array([band.left[from].lerp(band.right[from], 0.25), band.left[to].lerp(band.right[to], 0.7)]), color.lerp(SidePalette.INK, 0.4), 0.9)


static func _paint_tail(brush: SideBrush, spots: SideSpots, worn: SideAccessory, measure: Vector2, tail: Vector3) -> void:
	const FRINGE: int = 3
	const LONGEST_ON: float = 7.4
	var ring := worn.neck
	var front := _get_front(ring, measure)
	var long := tail.y * measure.x / LONGEST_ON * 1.5 if measure.x < 4.0 else tail.y
	var line := SideBrush.curve(PackedVector2Array([spots.see.call(Vector3(front.x, front.y, tail.x * 0.5)), spots.see.call(Vector3(measure.y + 0.4, front.y + long * 0.45, tail.x)), spots.see.call(Vector3(measure.y - 0.4, front.y + long, tail.x * 1.15))]))
	var is_pointed := ring.has_corner_behind
	var wide := func(t: float) -> float: return tail.z * spots.size * ((0.5 + 1.2 * sin(PI * minf(t * 0.9 + 0.05, 1.0)) * (1.0 - t * 0.5)) if is_pointed else (0.72 + 0.28 * t))
	var band := SideBrush.band(line, wide, wide)
	brush.draw(band.get_outline(), worn.color, _WIDTH)
	if ring.stripes.a > 0.0:
		_paint_folds(brush, band, worn.color, ring.stripes)
	elif not is_pointed:
		for index: int in FRINGE:
			var from := band.left[-1].lerp(band.right[-1], (index + 0.5) / FRINGE)
			var down := (band.spine[-1] - band.spine[-2]).normalized()
			brush.trim(PackedVector2Array([from - down * 3.0, from]), worn.color.lerp(SidePalette.INK, 0.4), 0.8)
