class_name SideReading
extends RefCounted
## A book or a sheet of paper that is read. It lies in the near hand, square
## to the reader's eyes and top edge up, whoever reads and however they sit,
## so nobody reads a book that is turned away. It is a thing in space: from
## the side we see the far page and the near cover, from the front the cover.
## The eyes follow what the hands hold with the pose's WATCH.
## [codeblock]
## if SideReading.is_read(prop):
##     SideReading.paint(brush, subject)
## [/codeblock]

const _PAPER := Color("fff6df")
const _PAPER_BACK := Color("eadcbc")
const _COVER := Color("3d5a94")
const _WRITING := Color("5b4152")
const _LINE: float = 2.2
## Of a woman's grown arm: a book's height, the width of one of its leaves,
## and those of a sheet.
const _BOOK := Vector2(14.5, 9.5)
const _SHEET := Vector2(18.0, 7.0)
## From the neck joint, on a body whose crown is as high as GROWN.
const _EYE := Vector2(6.8, -11.3)
const _GROWN: float = 11.6
## A page is never flatter than this many degrees off the ground, however low
## it is held, or its edge is all one sees of it.
const _STEEPEST: float = 52.0
## How far down the eyes can look, in degrees, before the head has to nod.
const _LOWEST_LOOK: float = 38.0


## Where the page is, in the figure's flat space: its middle, its way up and
## the way to the reader, both a unit long, and the size of things for this body.
class Page:
	extends RefCounted
	var middle: Vector2
	var up: Vector2
	var to_eye: Vector2
	var size: float


static func is_read(prop: int) -> bool:
	return prop == SideProps.Held.BOOK or prop == SideProps.Held.LETTER


static func get_eye(frame: SideFrame) -> Vector2:
	return frame.local[SideRig.NECK] + (_EYE * -frame.body.crown.y / _GROWN).rotated(deg_to_rad(frame.trunk.head_lean))


static func get_page(frame: SideFrame) -> Page:
	const ROUNDS: int = 3
	const HELD_BELOW: float = 0.4
	var page := Page.new()
	var eye := get_eye(frame)
	var grip := frame.local[SideRig.HA]
	page.size = frame.body.arm_scale
	var height := _get_size(int(frame.pose.v[SidePose.PROP])).x
	page.middle = grip
	for _round: int in ROUNDS:
		var way := eye - page.middle
		page.to_eye = Vector2.from_angle(clampf(way.angle(), deg_to_rad(-180.0), deg_to_rad(-180.0 + _STEEPEST)))
		page.up = Vector2(-page.to_eye.y, page.to_eye.x)
		page.middle = grip + page.up * height * HELD_BELOW * page.size
	return page


## How far to its side each hand holds it, on a body with arms of size 1.
static func get_half_width(prop: int) -> float:
	return _SHEET.y + 1.0 if prop == SideProps.Held.LETTER else _BOOK.y + 1.0


## Where the eyes turn, as SideExpression.gaze has it: y 1 is down.
static func get_gaze(frame: SideFrame) -> Vector2:
	var target := get_page(frame).middle if is_read(int(frame.pose.v[SidePose.PROP])) else frame.local[SideRig.HA]
	var step := target - get_eye(frame)
	var down := rad_to_deg(step.angle()) - frame.trunk.head_lean
	return Vector2(0.0, clampf(down / _LOWEST_LOOK, -0.6, 1.0) * SideExpression.LOWEST_GAZE)


static func paint(brush: SideBrush, s: SideSubject) -> void:
	var page := get_page(s.frame)
	if int(s.v[SidePose.PROP]) == SideProps.Held.LETTER:
		_paint_sheet(brush, s, page)
	else:
		_paint_book(brush, s, page)


static func _get_size(prop: int) -> Vector2:
	return _SHEET if prop == SideProps.Held.LETTER else _BOOK


# `along`: up the page; `aside`: to the near side; `out`: to the reader.
static func _see(s: SideSubject, page: Page, along: float, aside: float, out: float) -> Vector2:
	# Turned a little to us, or a page seen from its edge would be a line.
	const TURNED: float = 0.27
	out -= aside * TURNED * absf(s.frame.cosine)
	return s.project.call(page.middle + (page.up * along + page.to_eye * out) * page.size, aside * page.size)


# The near leaf and the far one stand up from the spine like a V.
static func _paint_book(brush: SideBrush, s: SideSubject, page: Page) -> void:
	const RISE: float = 0.55
	var sides: Array[float] = [-1.0, 1.0]
	if s.frame.cosine < 0.0:
		sides.reverse()
	for side: float in sides:
		_paint_leaf(brush, s, page, Vector2(side, RISE) * _BOOK.y, true)
		var use := s.v[SidePose.USE]
		if side == sides[0] and use > 0.02 and use < 0.98:
			var turned := Vector2.from_angle(PI * (1.0 - use))
			_paint_leaf(brush, s, page, Vector2(turned.x, RISE + (1.0 - RISE) * turned.y) * _BOOK.y * 0.92, false)


# `edge`: where its outer edge is, aside and out.
static func _paint_leaf(brush: SideBrush, s: SideSubject, page: Page, edge: Vector2, has_cover: bool) -> void:
	const COLUMNS: int = 4
	const MARGIN: float = 0.9
	var half := _BOOK.x / 2.0
	var at := func(along: float, share: float) -> Vector2: return _see(s, page, along, edge.x * share, edge.y * share)
	var leaf := PackedVector2Array([at.call(-half, 0.0), at.call(half, 0.0), at.call(half, 1.0), at.call(-half, 1.0)])
	var shows_page := (leaf[1] - leaf[0]).cross(leaf[3] - leaf[0]) * signf(edge.x) > 0.0
	brush.draw(leaf, _COVER if has_cover else _PAPER, _LINE)
	if not shows_page:
		if has_cover:
			# The label, and the thread of the binding.
			brush.fill(PackedVector2Array([at.call(half - 1.6, 0.45), at.call(half - 1.6, 0.75), at.call(0.4, 0.75), at.call(0.4, 0.45)]), _PAPER)
			brush.trim(PackedVector2Array([at.call(-half, 0.14), at.call(half, 0.14)]), _PAPER, 0.5)
		return
	var inner := half - MARGIN
	brush.fill(PackedVector2Array([at.call(-inner, 0.0), at.call(inner, 0.0), at.call(inner, 0.93), at.call(-inner, 0.93)]), _PAPER)
	for column: int in COLUMNS:
		var share := (column + 1.0) / (COLUMNS + 1.0)
		brush.trim(PackedVector2Array([at.call(-inner + (1.0 if column % 2 == 0 else 3.4), share), at.call(inner - 1.0, share)]), _WRITING, 0.55)


# It curls away at the top. Folded it is shorter, and opens with `use` going to 0.
static func _paint_sheet(brush: SideBrush, s: SideSubject, page: Page) -> void:
	const STEPS: int = 6
	const COLUMNS: int = 5
	const CURL: float = 2.6
	const FOLDED: float = 0.62
	const MARGIN: float = 0.12
	var length := _SHEET.x * (1.0 - FOLDED * s.v[SidePose.USE])
	# `share`: from the lower edge to the upper one; `aside`: -1 to 1.
	var at := func(share: float, aside: float) -> Vector2:
		return _see(s, page, length * share - _SHEET.x * 0.5, aside * _SHEET.y, -CURL * share * share * (1.0 - s.v[SidePose.USE]))
	var near := PackedVector2Array()
	var far := PackedVector2Array()
	for step: int in STEPS + 1:
		near.append(at.call(float(step) / STEPS, 1.0))
		far.append(at.call(float(step) / STEPS, -1.0))
	var shows_page := (near[STEPS] - near[0]).cross(far[0] - near[0]) < 0.0
	var outline := near.duplicate()
	far.reverse()
	outline.append_array(far)
	brush.draw(outline, _PAPER if shows_page else _PAPER_BACK, _LINE)
	for column: int in COLUMNS:
		var aside := lerpf(-1.0 + MARGIN * 2.0, 1.0 - MARGIN * 2.0, column / (COLUMNS - 1.0))
		var from := MARGIN if column % 2 == 0 else 0.34
		var points := PackedVector2Array()
		for step: int in STEPS + 1:
			points.append(at.call(lerpf(from, 1.0 - MARGIN, float(step) / STEPS), aside))
		# From behind the ink only shines through.
		brush.trim(points, _WRITING if shows_page else Color(_WRITING, 0.22), 0.6)
