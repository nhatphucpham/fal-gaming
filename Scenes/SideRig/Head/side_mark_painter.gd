class_name SideMarkPainter
extends RefCounted
## Paints the marks of blows on a head it only knows by its lines and spots,
## so one painter serves every head in every view, also from above.
## [codeblock]
## SideMarkPainter.paint_in_skin(brush, s, find_lines)
## [/codeblock]

const _OUTLINE: float = SideBrush.LINE * 2.0


## Those its look has for good, then those of this moment.
static func get_marks(s: SideSubject) -> Array[SideMark]:
	var marks: Array[SideMark] = []
	if not s.is_plain:
		marks.append_array(s.look.marks)
		for mark: SideMark in s.face.marks:
			if not marks.has(mark):
				marks.append(mark)
	return marks


## What eyes, nose and mouth are drawn over. `find_lines`: as for
## SideAccessoryPainter.paint_face.
static func paint_in_skin(brush: SideBrush, s: SideSubject, find_lines: Callable) -> void:
	for mark: SideMark in get_marks(s):
		for piece: SideMark.Piece in mark.in_skin:
			_paint_piece(brush, s, piece, find_lines.call(piece.front, piece.side), PackedVector2Array())


## What lies over them, under the hair. `face`: its outline, past which a
## swelling shows a line; empty when that is not to be seen.
static func paint_on_skin(brush: SideBrush, s: SideSubject, find_lines: Callable, face: PackedVector2Array) -> void:
	for mark: SideMark in get_marks(s):
		for piece: SideMark.Piece in mark.on_skin:
			_paint_piece(brush, s, piece, find_lines.call(piece.front, piece.side), face)


## Lumps, over the hair and under a hat; behind the head when not `is_over`.
static func paint_lumps(brush: SideBrush, s: SideSubject, spots: SideSpots, is_over: bool) -> void:
	for mark: SideMark in get_marks(s):
		if mark.lump_size > 0.0 and (spots.get_lead(mark.lump_at) > spots.over) == is_over:
			_paint_lump(brush, s, spots, mark)


static func _paint_piece(brush: SideBrush, s: SideSubject, piece: SideMark.Piece, parts: Array[PackedVector2Array], face: PackedVector2Array) -> void:
	for part: PackedVector2Array in parts:
		if part.size() < 2:
			continue
		match piece.kind:
			SideMark.Kind.STAIN:
				_paint_soft(brush, _fit(part, piece), piece.color, 0.62)
			SideMark.Kind.PRINT:
				brush.fill(part, _sink_in(s, piece.color))
			SideMark.Kind.SWELLING:
				_paint_swelling(brush, s, _fit(part, piece), piece.color, face)
			SideMark.Kind.CUT:
				_paint_taper(brush, part, piece.color, piece.width, false)
			SideMark.Kind.TRICKLE:
				_paint_taper(brush, part, piece.color, piece.width, true)
			SideMark.Kind.LINE:
				# As broad as it says: a mark of its own, no line of a drawing.
				brush.fill(SideBrush.limb(part[0], part[part.size() - 1], piece.width / 2.0, piece.width / 2.0), _sink_in(s, piece.color))
			SideMark.Kind.PATCH:
				brush.draw(_fit(part, piece), piece.color, _OUTLINE)


# The colour as that skin shows it.
static func _sink_in(s: SideSubject, color: Color) -> Color:
	const SHARE: float = 0.62
	return s.colors[SidePalette.SKIN].lerp(color, SHARE)


# Ever smaller layers, so that it is deepest in its middle.
static func _paint_soft(brush: SideBrush, area: PackedVector2Array, color: Color, depth: float, smallest: float = 0.5) -> void:
	const LAYERS: int = 7
	var middle := _get_middle(area)
	var veil := 1.0 - pow(1.0 - depth, 1.0 / LAYERS)
	for layer: int in LAYERS:
		var size := lerpf(1.0, smallest, float(layer) / (LAYERS - 1))
		brush.fill(Transform2D(0.0, Vector2(size, size), 0.0, middle * (1.0 - size)) * area, Color(color, veil))


static func _paint_swelling(brush: SideBrush, s: SideSubject, bent: PackedVector2Array, color: Color, face: PackedVector2Array) -> void:
	const RED: float = 0.5
	# Round on any cheek, however that bends lines.
	var middle := _get_middle(bent)
	var half := _get_half(bent, middle)
	var area := SideBrush.ellipse(middle, half)
	if not face.is_empty():
		brush.canvas.push_cut(face)
		brush.ink(area, _OUTLINE)
		brush.canvas.pop_clip(1)
	brush.fill(area, s.colors[SidePalette.SKIN])
	_paint_soft(brush, area, color, RED, 0.2)
	# Its shade below, its light above.
	var fold := PackedVector2Array([middle + half * Vector2(-0.6, 0.72)])
	SideOutline.add_curve(fold, middle + half * Vector2(0.1, 1.15), middle + half * Vector2(0.8, 0.4))
	_paint_taper(brush, fold, s.colors[SidePalette.SKIN_DARK].lerp(color, 0.35), 0.5, false)
	brush.fill(SideBrush.ellipse(middle + half * Vector2(-0.2, -0.4), half * Vector2(0.22, 0.11), -0.4, 12), Color(Color.WHITE, 0.35))


# Round at both ends and thicker at its last when it `drips`, else as thin
# at its last as at its start.
static func _paint_taper(brush: SideBrush, line: PackedVector2Array, color: Color, width: float, drips: bool) -> void:
	const THINNEST: float = 0.12
	var half := func(t: float) -> float: return width / 2.0 * (lerpf(0.55, 0.8, t) if drips else maxf(THINNEST, minf(1.0, 1.35 * sin(PI * t))))
	brush.fill(SideBrush.band(_divide(line), half, half).get_outline(), color)
	if drips:
		brush.fill(SideBrush.dot(line[0], width * 0.275, 10), color)
		var end := line[line.size() - 1]
		brush.fill(SideBrush.ellipse(end, Vector2(0.62, 0.85) * width, 0.0, 14), color)
		brush.fill(SideBrush.dot(end + Vector2(-0.18, -0.2) * width, 0.16 * width, 8), Color(Color.WHITE, 0.55))


# A dome pushing out from the middle of the head, sore at its top.
static func _paint_lump(brush: SideBrush, s: SideSubject, spots: SideSpots, mark: SideMark) -> void:
	const MIDDLE := Vector3(-1.0, -12.5, 0.0)
	# Pointing up, its size 1. The rim is open where it grows out of the head.
	const RIM: String = "M-.96.1Q-.94-1.02 0-1.02Q.94-1.02.96.1"
	const FOOT: String = "M.96.1Q1.02.48.72.58Q0 .8-.72.58Q-1.02.48-.96.1"
	const RED: float = 0.6
	var at: Vector2 = spots.see.call(mark.lump_at)
	var out := at - (spots.see.call(MIDDLE) as Vector2)
	var size := mark.lump_size * spots.size
	var place := Transform2D((out.angle() if out.length() > 0.01 else -PI / 2.0) + PI / 2.0, Vector2(size, size), 0.0, at)
	var rim := place * SideOutline.read_shape(RIM)
	var dome := rim + place * SideOutline.read_shape(FOOT).slice(1)
	brush.fill(dome, s.colors[SidePalette.SKIN])
	brush.canvas.push_clip(dome)
	_paint_soft(brush, place * SideBrush.ellipse(Vector2(0.0, -0.5), Vector2(1.0, 0.85)), SideMark.SORE, RED, 0.25)
	brush.canvas.pop_clip(1)
	_paint_taper(brush, rim, SidePalette.INK, 0.42, false)
	brush.fill(place * SideBrush.ellipse(Vector2(-0.36, -0.58), Vector2(0.2, 0.11), -0.7, 12), Color(Color.WHITE, 0.45))


# A broad face moves a mark out, but does not stretch it.
static func _fit(part: PackedVector2Array, piece: SideMark.Piece) -> PackedVector2Array:
	var drawn := SideOutline.read_shape(piece.front)
	var most := _get_half(drawn, _get_middle(drawn))
	var middle := _get_middle(part)
	var half := _get_half(part, middle)
	var by := Vector2(minf(1.0, most.x / maxf(half.x, 0.01)), minf(1.0, most.y / maxf(half.y, 0.01)))
	return Transform2D(0.0, by, 0.0, middle - middle * by) * part if by != Vector2.ONE else part


# With enough points for its width to change evenly.
static func _divide(line: PackedVector2Array) -> PackedVector2Array:
	const STEPS: int = 10
	if line.size() >= STEPS:
		return line
	var out := PackedVector2Array()
	var parts := ceili(float(STEPS) / (line.size() - 1))
	for index: int in line.size() - 1:
		for step: int in parts:
			out.append(line[index].lerp(line[index + 1], float(step) / parts))
	out.append(line[line.size() - 1])
	return out


static func _get_middle(area: PackedVector2Array) -> Vector2:
	var sum := Vector2.ZERO
	for point: Vector2 in area:
		sum += point
	return sum / area.size()


static func _get_half(area: PackedVector2Array, middle: Vector2) -> Vector2:
	var half := Vector2.ZERO
	for point: Vector2 in area:
		half = half.max((point - middle).abs())
	return half
