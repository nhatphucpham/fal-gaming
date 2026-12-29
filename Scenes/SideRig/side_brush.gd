class_name SideBrush
extends RefCounted
## Draws a side-view figure's shapes on a ShapeCanvas the way the reference
## does: pieces of a group are inked first and filled after, so they melt
## into one body with a line only around the outside.
## [codeblock]
## brush.add(SideBrush.limb(a, b, 3.0, 2.0), skin)
## brush.shade_line(PackedVector2Array([a, b]), 3.0, dark_skin)
## brush.flush()
## [/codeblock]

const LINE: float = 1.5
## Usual for `shade_edge`.
const FROM_LIGHT := Vector2(3.0, -2.4)
const INK := SidePalette.INK
const FAR_AWAY: float = 1000.0


class Piece:
	extends RefCounted
	var points: PackedVector2Array
	var color: Color
	## Not Vector2.INF: the colour runs from `color` at 30% of the way from
	## here to `fade_to`, where it is `end_color`.
	var fade_from := Vector2.INF
	var fade_to: Vector2
	var end_color: Color
	var shade := PackedVector2Array()
	var shade_color: Color
	## 0: `shade` is an area, else a line this wide.
	var shade_width: float = 0.0


## A ribbon along a chain: its middle and both edges.
class Band:
	extends RefCounted
	var spine: PackedVector2Array
	var left: PackedVector2Array
	var right: PackedVector2Array

	func get_outline() -> PackedVector2Array:
		var back := right.duplicate()
		back.reverse()
		return left + back


var canvas := ShapeCanvas.new()
## Where the whole figure is painted.
var place := Transform2D()
## An afterimage: no ink, no shading.
var is_plain: bool = false
## Where an arm lies on the body it has no line: areas without ink, but
## for the line that grows from nothing between two points along the arm.
var bare_areas: Array[PackedVector2Array] = []
var bare_from: Vector2
var bare_to: Vector2

var _pieces: Array[Piece] = []


func fill(points: PackedVector2Array, color: Color) -> void:
	canvas.fill(points, color)


## A line that belongs to the drawing: ink lines are left out of
## afterimages.
func line(points: PackedVector2Array, color: Color, width: float, is_closed: bool = false) -> void:
	if not (is_plain and color == INK):
		canvas.stroke(points, is_closed, color, SideLine.line(color, width))


## Ink under a coloured line `core` wide, `edge` wider in all.
func line_around(points: PackedVector2Array, core: float, edge: float) -> void:
	if not is_plain:
		canvas.stroke(points, false, INK, SideLine.around(core, edge))


## A fine line afterimages do without.
func trim(points: PackedVector2Array, color: Color, width: float) -> void:
	if not is_plain:
		canvas.stroke(points, false, color, SideLine.line(color, width))


## An ink line inside the clothes: a lapel, a placket, a pocket.
func seam(points: PackedVector2Array, width: float) -> void:
	if not is_plain:
		canvas.stroke(points, false, INK, SideLine.seam(width))


## `width` as in the first drawings, half of it under the fill.
func ink(points: PackedVector2Array, width: float) -> void:
	if is_plain:
		return
	width = SideLine.outline(width)
	if bare_areas.is_empty():
		canvas.stroke_behind(points, INK, width)
		return
	for area: PackedVector2Array in bare_areas:
		canvas.push_cut(area)
	canvas.stroke_behind(points, INK, width)
	canvas.pop_clip(bare_areas.size())
	canvas.stroke_growing(points, INK, width, bare_from, bare_to)


## Adds a piece to the group being built.
func add(points: PackedVector2Array, color: Color) -> void:
	var piece := Piece.new()
	piece.points = points
	piece.color = color
	_pieces.append(piece)


## The last piece turns to `end_color` along `from`..`to`.
func fade_piece(from: Vector2, to: Vector2, end_color: Color) -> void:
	_pieces[-1].fade_from = from
	_pieces[-1].fade_to = to
	_pieces[-1].end_color = end_color


## Fills `points` like a faded piece, without ink.
func fill_faded(points: PackedVector2Array, from: Vector2, to: Vector2, color: Color, end_color: Color) -> void:
	canvas.fill_gradient(points, from, to, [0.3, 1.0], [color, end_color])


func get_last_piece() -> PackedVector2Array:
	return _pieces[-1].points


## Shades the last piece with an area, kept inside the piece.
func shade_area(points: PackedVector2Array, color: Color) -> void:
	_pieces[-1].shade = points
	_pieces[-1].shade_color = color


## Shades the last piece with a line, kept inside the piece.
func shade_line(points: PackedVector2Array, width: float, color: Color) -> void:
	shade_area(points, color)
	_pieces[-1].shade_width = width


## Shades the last piece, a limb this thick, along its lower back edge.
func shade_under(a: Vector2, b: Vector2, radius: float, color: Color, face: float) -> void:
	var by := Vector2(-radius * 0.75 * face, radius * 0.55)
	shade_line(PackedVector2Array([a + by, b + by]), radius * 1.15, color)


## Dark along the edge of `area` that the light, above on the right, leaves:
## the part of it that is not covered once it moves by `by`.
func shade_edge(area: PackedVector2Array, dark: Color, by := FROM_LIGHT) -> void:
	if is_plain:
		return
	canvas.push_clip(area)
	canvas.push_cut(shifted(area, by))
	fill(area, dark)
	canvas.pop_clip(2)


## Draws the group: ink first, then fills and shades.
func flush(width: float = LINE * 2.0) -> void:
	if not is_plain:
		for piece: Piece in _pieces:
			ink(piece.points, width)
	for piece: Piece in _pieces:
		if piece.fade_from == Vector2.INF:
			canvas.fill(piece.points, piece.color)
		else:
			fill_faded(piece.points, piece.fade_from, piece.fade_to, piece.color, piece.end_color)
		if is_plain or piece.shade.is_empty():
			continue
		canvas.push_clip(piece.points)
		if piece.shade_width > 0.0:
			canvas.stroke(piece.shade, false, piece.shade_color, piece.shade_width)
		else:
			canvas.fill(piece.shade, piece.shade_color)
		canvas.pop_clip(1)
	_pieces.clear()


## Adds, inks and fills one piece at once.
func draw(points: PackedVector2Array, color: Color, width: float = LINE * 2.0) -> void:
	add(points, color)
	flush(width)


## The shadow of `casters` on `ground` (both may overlap), moved left and down: the light
## stands above on the right.
func cast(ground: Array[PackedVector2Array], casters: Array[PackedVector2Array], shift: Vector2, weight: float) -> void:
	if is_plain or weight < 0.03:
		return
	var color := Color(SidePalette.CAST, 0.34 * weight)
	var shapes := join(casters)
	for area: PackedVector2Array in join(ground):
		canvas.push_clip(area)
		canvas.transform = place.translated_local(Vector2(-shift.x, shift.y))
		for caster: PackedVector2Array in shapes:
			canvas.fill(caster, color)
		canvas.transform = place
		canvas.pop_clip(1)


static func limb(a: Vector2, b: Vector2, start: float, end: float, bulge: float = 0.0) -> PackedVector2Array:
	return ShapeCanvas.limb(a, b, start, end, bulge)


static func dot(at: Vector2, radius: float, sides: int = 24) -> PackedVector2Array:
	return ellipse(at, Vector2(radius, radius), 0.0, sides)


## The outline of a small blossom of five petals.
static func blossom(at: Vector2, radius: float) -> PackedVector2Array:
	const PETALS: int = 5
	const POINTS: PackedFloat32Array = [1.0, 0.92, 0.6, 0.92]
	var out := PackedVector2Array()
	for index: int in PETALS * POINTS.size():
		out.append(at + Vector2.from_angle(TAU * index / (PETALS * POINTS.size()) - PI / 2.0) * radius * POINTS[index % POINTS.size()])
	return out


static func ellipse(center: Vector2, radius: Vector2, turn: float = 0.0, sides: int = 24) -> PackedVector2Array:
	var out := PackedVector2Array()
	for index: int in sides:
		var angle := TAU * index / sides
		out.append(center + Vector2(cos(angle) * radius.x, sin(angle) * radius.y).rotated(turn))
	return out


static func curve(points: PackedVector2Array) -> PackedVector2Array:
	return ShapeCanvas.smooth(points, 6)


## A closed curve through `points`, `steps` between two of them.
static func blob(points: PackedVector2Array, steps: int = 6) -> PackedVector2Array:
	var ring := PackedVector2Array([points[-1]])
	ring.append_array(points)
	ring.append_array([points[0], points[1]])
	var smooth := ShapeCanvas.smooth(ring, steps)
	return smooth.slice(steps, smooth.size() - steps - 1)


## A ribbon along `points`; `left` and `right` are func(t: float) -> float,
## its half widths from start (0) to end (1). `steps` between two points.
static func band(points: PackedVector2Array, left: Callable, right: Callable, steps: int = 4) -> Band:
	var out := Band.new()
	out.spine = ShapeCanvas.smooth(points, steps)
	var last := out.spine.size() - 1
	var lefts := PackedFloat32Array()
	var rights := PackedFloat32Array()
	for index: int in out.spine.size():
		lefts.append(left.call(float(index) / last))
		rights.append(-float(right.call(float(index) / last)))
	out.left = ShapeCanvas.offset(out.spine, lefts)
	out.right = ShapeCanvas.offset(out.spine, rights)
	return out


## Overlapping shapes as one, so see-through colour does not add up.
static func join(shapes: Array[PackedVector2Array]) -> Array[PackedVector2Array]:
	var out: Array[PackedVector2Array] = []
	for shape: PackedVector2Array in shapes:
		var grown := shape
		var apart: Array[PackedVector2Array] = []
		for other: PackedVector2Array in out:
			var merged := Geometry2D.merge_polygons(grown, other)
			var outer := merged.filter(func(part: PackedVector2Array) -> bool: return not Geometry2D.is_polygon_clockwise(part))
			if outer.size() == 1:
				grown = outer[0]
			else:
				apart.append(other)
		apart.append(grown)
		out = apart
	return out


## A line across `from`..`to` at `center`, `half` long to each side.
static func across(center: Vector2, from: Vector2, to: Vector2, half: float) -> PackedVector2Array:
	var side := (to - from).normalized().orthogonal() * half
	return PackedVector2Array([center + side, center - side])


static func shifted(points: PackedVector2Array, by: Vector2) -> PackedVector2Array:
	return Transform2D(0.0, by) * points
