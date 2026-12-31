class_name PropPapers
extends RefCounted
## Paints cloth and paper that a story turns on: a folded brocade coat with a
## name sewn into its collar, a scroll, a letter with half a seal and a book.

const _BROCADE := Color("2f5f9c")
const _SILVER := Color("cfd6dc")
const _PAPER := Color("f2e4c2")
const _SEAL := Color("c2321f")
const _WRITING := Color("35283a")
const _COVER := Color("3d5a94")
## The name Lương, 梁: its strokes in a box from 0 to 10.
static var _name: Array[PackedVector2Array] = [
	PackedVector2Array([Vector2(0.8, 0.6), Vector2(2.0, 1.5)]), PackedVector2Array([Vector2(0.4, 2.5), Vector2(1.6, 3.3)]), PackedVector2Array([Vector2(0.6, 5.2), Vector2(2.3, 3.4)]),
	PackedVector2Array([Vector2(3.4, 0.9), Vector2(7.7, 0.9), Vector2(7.5, 4.0), Vector2(6.8, 4.7), Vector2(6.2, 4.2)]), PackedVector2Array([Vector2(5.4, 1.0), Vector2(5.0, 3.0), Vector2(3.4, 4.9)]),
	PackedVector2Array([Vector2(3.7, 2.0), Vector2(3.1, 3.2)]), PackedVector2Array([Vector2(8.7, 1.8), Vector2(9.5, 3.0)]),
	PackedVector2Array([Vector2(0.6, 6.3), Vector2(9.4, 6.3)]), PackedVector2Array([Vector2(5.0, 5.0), Vector2(5.0, 10.0)]), PackedVector2Array([Vector2(4.8, 6.4), Vector2(3.2, 8.3), Vector2(0.8, 9.6)]), PackedVector2Array([Vector2(5.2, 6.4), Vector2(6.8, 8.3), Vector2(9.2, 9.6)]),
]


## Folded square with its collar on top; the name is sewn in there with silver
## thread that has gone dull.
static func paint_coat(brush: SideBrush, look: PropLook) -> void:
	var cloth := look.get_color(_BROCADE)
	if not look.is_held:
		_lay_coat_down(look)
	_paint_lying_coat(brush, look, cloth)


# It lies flat on what it was put on, its collar away from the stage's viewer.
static func _lay_coat_down(look: PropLook) -> void:
	const HALF: float = 8.0
	var middle := look.see(Vector3.ZERO)
	look.ways[0] = (look.see(Vector3(HALF, 0.0, 0.0)) - look.see(Vector3(-HALF, 0.0, 0.0))) / (2.0 * HALF)
	look.ways[1] = (look.see(Vector3(0.0, 0.0, -HALF)) - middle) / HALF
	look.ways[2] = look.see(Vector3(0.0, 1.0, 0.0)) - middle
	look.nearness = Vector3(0.0, 0.0, 1.0)


# Folded flat, in space: its sides show the folds, its top the collar.
static func _paint_lying_coat(brush: SideBrush, look: PropLook, cloth: Color) -> void:
	const HALF := Vector2(12.4, 8.4)
	const FOLDS: int = 4
	const THICK: float = 1.35
	const ROUND: float = 2.4
	# How far the cloth hangs down at its ends, off the hands.
	const SAG: float = 0.7
	# From the drawing of the top to its middle.
	const MIDDLE := Vector2(0.0, -12.8)
	# From its end the top is a sliver: nothing on it can be read.
	const READABLE: float = 0.4
	var x := look.ways[0]
	var y := -look.ways[1]
	var sheet := _round_corners(HALF, ROUND)
	for fold: int in FOLDS:
		# Folded by hand: no layer ends just where the one below does.
		var size := Vector2(1.0 - 0.035 * (fold % 2), 1.0 - 0.02 * ((fold + 1) % 2))
		var lower := PackedVector2Array()
		var upper := PackedVector2Array()
		for corner: Vector2 in sheet:
			var at := corner * size
			var sunk := Vector2(0.0, SAG * (at / HALF).length_squared() * 0.5)
			lower.append(x * at.x + y * at.y + look.ways[2] * THICK * fold + sunk)
			upper.append(x * at.x + y * at.y + look.ways[2] * THICK * (fold + 1.0) + sunk)
		brush.draw(Geometry2D.convex_hull(lower + upper), cloth.darkened(0.26 if fold % 2 == 0 else 0.1), 1.7)
		if fold < FOLDS - 1 or look.nearness[2] <= 0.05:
			continue
		brush.draw(upper, cloth, 0.9)
		if x.length() < READABLE:
			continue
		var before := brush.canvas.transform
		brush.canvas.transform = before * Transform2D(x, y, look.ways[2] * THICK * FOLDS).translated_local(-MIDDLE)
		_paint_coat_top(brush, look, cloth, Transform2D(0.0, MIDDLE) * sheet)
		brush.canvas.transform = before


static func _round_corners(half: Vector2, by: float) -> PackedVector2Array:
	const STEPS: int = 4
	var line := PackedVector2Array()
	for corner: int in 4:
		var middle := Vector2(half.x - by, half.y - by) * Vector2(1.0 if corner in [0, 3] else -1.0, 1.0 if corner < 2 else -1.0)
		for step: int in STEPS + 1:
			line.append(middle + Vector2.from_angle((corner + step / float(STEPS)) * PI / 2.0) * by)
	return line


static func _paint_coat_top(brush: SideBrush, look: PropLook, cloth: Color, top: PackedVector2Array) -> void:
	var dark := cloth.darkened(0.3)
	brush.canvas.push_clip(top)
	brush.fill(PackedVector2Array([Vector2(-13, -7), Vector2(13, -6.2), Vector2(13, -4), Vector2(-13, -4)]), dark)
	# Clouds woven into it.
	for row: int in 3:
		for column: int in 5:
			var at := Vector2((column - 2) * 5.4 + (row % 2) * 2.7, -7.4 - row * 4.6)
			for ring: float in [1.7, 0.9]:
				var cloud := PackedVector2Array()
				for step: int in 10:
					cloud.append(at + Vector2.from_angle(-PI * 1.15 + step * 0.4) * Vector2(ring, ring * 0.8))
				brush.trim(cloud, cloth.lightened(0.28), 0.4)
			brush.trim(PackedVector2Array([at + Vector2(1.6, 0.5), at + Vector2(3.2, 0.6)]), cloth.lightened(0.28), 0.4)
	brush.canvas.pop_clip(1)
	# The collar, laid open.
	var collar := _round(PackedVector2Array([Vector2(-8.4, -20.8), Vector2(8.4, -20.8), Vector2(9.2, -15.6), Vector2(4.4, -10.6), Vector2(-4.4, -10.6), Vector2(-9.2, -15.6)]))
	brush.draw(collar, cloth.darkened(0.34), 1.8)
	var lining := _round(PackedVector2Array([Vector2(-6.9, -19.6), Vector2(6.9, -19.6), Vector2(7.4, -15.9), Vector2(3.6, -11.8), Vector2(-3.6, -11.8), Vector2(-7.4, -15.9)]))
	brush.fill(lining, cloth.lerp(Color("20304a"), 0.55))
	brush.trim(lining + PackedVector2Array([lining[0]]), Color(_SILVER, 0.75), 0.35)
	_write_name(brush, look, Vector2(0, -15.7), 6.4)


# Sewn: every stroke is a row of short stitches.
static func _write_name(brush: SideBrush, look: PropLook, middle: Vector2, tall: float) -> void:
	const STITCH: float = 0.5
	const GAP: float = 0.12
	var size := tall / 10.0
	var place := Transform2D(0.0, Vector2(-size if look.is_mirrored else size, size), 0.0, middle) * Transform2D(0.0, Vector2(-5.0, -5.0))
	for stroke: PackedVector2Array in _name:
		var line := place * stroke
		for index: int in line.size() - 1:
			var way := line[index + 1] - line[index]
			var count := maxi(1, roundi(way.length() / (STITCH + GAP)))
			for stitch: int in count:
				var from := line[index] + way * (stitch / float(count))
				var to := line[index] + way * ((stitch + 1.0 - GAP / (STITCH + GAP)) / count)
				brush.trim(PackedVector2Array([from, to]), _SILVER.darkened(0.06 * (stitch % 3)), 0.42)


static func paint_scroll(brush: SideBrush, look: PropLook) -> void:
	var paper := look.get_color(_PAPER)
	if look.is_held:
		_paint_held_scroll(brush, look, paper)
		return
	brush.draw(SideBrush.limb(Vector2(-9, -3), Vector2(9, -3), 2.6, 2.6), paper, 2.0)
	brush.trim(PackedVector2Array([Vector2(-8.4, -1.6), Vector2(8.4, -1.6)]), paper.darkened(0.2), 1.0)
	brush.trim(PackedVector2Array([Vector2(-8.6, -4.0), Vector2(5, -4.2)]), paper.darkened(0.12), 0.4)
	for end: Array in [[2.0, 0.4], [1.2, 0.35]]:
		brush.trim(SideBrush.ellipse(Vector2(9.6, -3), Vector2(end[0] * 0.55, end[0])), paper.darkened(0.4), end[1])
	brush.draw(SideBrush.limb(Vector2(-0.6, -0.4), Vector2(-0.4, -5.6), 0.7, 0.7), _SEAL, 1.0)
	brush.trim(ShapeCanvas.smooth(PackedVector2Array([Vector2(-0.5, -1), Vector2(-2.6, 0.8), Vector2(-2.0, 2.4)]), 8), _SEAL, 0.6)


# The end that points to us shows how it is rolled.
static func _paint_held_scroll(brush: SideBrush, look: PropLook, paper: Color) -> void:
	const HALF: float = 10.5
	const RADIUS: float = 2.7
	const MIDDLE: float = -3.0
	var seen := sqrt(maxf(1.0 - look.end * look.end, 0.0))
	var half := HALF * seen
	var bulge := RADIUS * absf(look.end)
	var near := signf(look.end) if look.end != 0.0 else 1.0
	var body := Transform2D(0.0, Vector2(0, MIDDLE)) * PropHousewares.get_roll(half, maxf(bulge, 0.4), RADIUS)
	brush.draw(body, paper, 2.0)
	brush.canvas.push_clip(body)
	brush.trim(PackedVector2Array([Vector2(-half - 3, MIDDLE + 1.5), Vector2(half + 3, MIDDLE + 1.5)]), paper.darkened(0.2), 1.2)
	brush.trim(PackedVector2Array([Vector2(-half, MIDDLE - 1.0), Vector2(half * 0.6, MIDDLE - 1.2)]), paper.darkened(0.12), 0.4)
	var ribbon := PackedVector2Array()
	for step: int in 9:
		var angle := -PI / 2.0 + PI * step / 8.0
		ribbon.append(Vector2(cos(angle) * bulge * near, MIDDLE + sin(angle) * RADIUS))
	brush.trim(ribbon, _SEAL, 1.5)
	brush.canvas.pop_clip(1)
	brush.trim(ShapeCanvas.smooth(PackedVector2Array([Vector2(bulge * near * 0.6, -0.8), Vector2(-1.6, 1.0), Vector2(-1.0, 2.6)]), 5), _SEAL, 0.6)
	if bulge < 0.7:
		return
	var disc := Vector2(half * near, MIDDLE)
	brush.draw(SideBrush.ellipse(disc, Vector2(bulge, RADIUS), 0.0, 20), paper.lightened(0.15), 1.2)
	for ring: float in [0.66, 0.34]:
		var curl := SideBrush.ellipse(disc, Vector2(bulge, RADIUS) * ring, 0.0, 16)
		brush.trim(curl + PackedVector2Array([curl[0]]), paper.darkened(0.45), 0.4)


## Half unrolled: columns of writing, and half of an office's red seal at the
## torn edge.
static func paint_letter(brush: SideBrush, look: PropLook) -> void:
	var paper := look.get_color(_PAPER)
	var sheet := PackedVector2Array([Vector2(-8.6, -1.6), Vector2(8.4, -1.8), Vector2(9.0, -7), Vector2(8.2, -12), Vector2(9.0, -17), Vector2(8.4, -23), Vector2(-8.8, -23)])
	brush.draw(sheet, paper.darkened(0.07) if look.is_turned_away else paper, 2.0 * look.line)
	if not look.is_turned_away:
		_write_letter(brush, sheet)
	brush.draw(SideBrush.limb(Vector2(-9.2, -23.4), Vector2(9.0, -23.4), 1.3, 1.3), paper.darkened(0.08), 1.6 * look.line)
	brush.draw(SideBrush.limb(Vector2(-9.2, -1.2), Vector2(9.0, -1.2), 1.3, 1.3), paper.darkened(0.08), 1.6 * look.line)


## A leaf torn out of a book, one edge ragged. Shut it is folded twice, to a
## note that fits in a palm.
static func paint_page(brush: SideBrush, look: PropLook) -> void:
	const SIZE := Vector2(13.0, 17.0)
	const FOLDED := Vector2(6.8, 4.8)
	var paper := look.get_color(_PAPER)
	var open := look.opening
	# First the lower half comes up, then one side over the other.
	var tall := lerpf(FOLDED.y, SIZE.y, smoothstep(0.35, 1.0, open))
	var half := lerpf(FOLDED.x, SIZE.x, smoothstep(0.0, 0.55, open)) / 2.0
	var sheet := PackedVector2Array([Vector2(half, -tall), Vector2(half, 0)])
	for step: int in 9:
		var ragged := (0.5 if step % 2 == 0 else -0.5) * open * (0.5 + 0.5 * (step % 3))
		sheet.append(Vector2(-half + ragged, -tall * step / 8.0))
	if look.is_held:
		# It hangs from the fingers.
		for index: int in sheet.size():
			sheet[index].y += tall - SIZE.y
	brush.draw(sheet, paper.darkened(0.07) if look.is_turned_away else paper, 1.8 * look.line)
	var top := -SIZE.y if look.is_held else -tall
	if open > 0.6 and not look.is_turned_away:
		for column: int in 4:
			var x := -half + 2.6 + column * 2.6
			brush.trim(PackedVector2Array([Vector2(x, top + 2.0), Vector2(x, top + tall - (3.0 if column % 2 == 0 else 5.5))]), Color(_WRITING, 0.8), 0.5)
	elif open <= 0.6:
		brush.trim(PackedVector2Array([Vector2(-half + 0.4, top + tall * 0.36), Vector2(half - 0.4, top + tall * 0.3)]), paper.darkened(0.28), 0.6)


static func _write_letter(brush: SideBrush, sheet: PackedVector2Array) -> void:
	brush.canvas.push_clip(sheet)
	var dice := RandomNumberGenerator.new()
	dice.seed = 9
	for column: int in 5:
		var x := -6.8 + column * 2.4
		var y := -21.0
		while y < -4.0 - column % 2 * 3.0:
			for stroke: int in 3:
				var at := Vector2(x + dice.randf_range(-0.6, 0.6), y + dice.randf_range(-0.6, 0.6))
				brush.trim(PackedVector2Array([at, at + Vector2(dice.randf_range(-0.7, 0.7), dice.randf_range(-0.6, 0.6))]), _WRITING, 0.32)
			y += 2.0
	var seal := Vector2(8.8, -8.0)
	for box: Array in [[4.6, 0.7], [3.6, 0.3]]:
		var half: float = box[0]
		brush.trim(PackedVector2Array([seal + Vector2(-half, -half), seal + Vector2(half, -half), seal + Vector2(half, half), seal + Vector2(-half, half), seal + Vector2(-half, -half)]), _SEAL, box[1])
	for bar: Array in [[Vector2(-2.6, -2.4), Vector2(0, -2.4)], [Vector2(-2.6, -0.6), Vector2(0, -0.6)], [Vector2(-2.6, -2.4), Vector2(-2.6, 2.6)], [Vector2(-1.2, -0.6), Vector2(-1.2, 2.6)], [Vector2(-2.6, 2.6), Vector2(0, 2.6)]]:
		brush.trim(PackedVector2Array([seal + bar[0], seal + bar[1]]), _SEAL, 0.65)
	brush.canvas.pop_clip(1)


## Shut and lying: sewn at the back, the cover blue with a paper label.
static func paint_book(brush: SideBrush, look: PropLook) -> void:
	var cover := look.get_color(_COVER)
	if look.is_held:
		_paint_held_book(brush, look, cover)
		return
	brush.draw(PackedVector2Array([Vector2(-10, -0.2), Vector2(10, -0.2), Vector2(9.6, -4.2), Vector2(-9.6, -4.2)]), _PAPER, 1.8)
	for y: float in [-1.4, -2.3, -3.2]:
		brush.trim(PackedVector2Array([Vector2(-9.2, y), Vector2(9.2, y)]), _PAPER.darkened(0.25), 0.35)
	brush.draw(PackedVector2Array([Vector2(-10.4, 0), Vector2(10.4, 0), Vector2(10.4, -0.9), Vector2(-10.4, -0.9)]), cover.darkened(0.2), 1.2)
	brush.draw(PackedVector2Array([Vector2(-10.4, -3.8), Vector2(10.4, -3.8), Vector2(8.4, -6.8), Vector2(-8.6, -6.8)]), cover, 1.8)
	brush.fill(PackedVector2Array([Vector2(0.4, -5.6), Vector2(7.4, -5.6), Vector2(6.8, -6.4), Vector2(0.4, -6.4)]), _PAPER)
	brush.trim(PackedVector2Array([Vector2(-8.2, -3.9), Vector2(-6.8, -6.7)]), _PAPER, 0.5)


# Shut, in space: its boards, the leaves between them and its back.
static func _paint_held_book(brush: SideBrush, look: PropLook, cover: Color) -> void:
	const HALF := Vector2(7.6, 10.2)
	const BOARD: float = 0.8
	const THICK: float = 4.2
	const INSET := Vector2(0.5, 0.6)
	const READABLE: float = 0.25
	var is_open_side := look.nearness[0] > 0.0
	var boards: Array[Vector2] = [Vector2(0.0, BOARD), Vector2(THICK - BOARD, THICK)]
	if look.nearness[2] < 0.0:
		boards.reverse()
	brush.draw(_get_slab(look, -HALF, HALF, boards[0]), cover.darkened(0.2), 1.4)
	var back := _get_slab(look, -HALF, Vector2(-HALF.x + BOARD, HALF.y), Vector2(0.0, THICK))
	if is_open_side:
		brush.draw(back, cover.darkened(0.25), 1.2)
	brush.draw(_get_slab(look, -HALF + INSET, HALF - INSET, Vector2(BOARD, THICK - BOARD)), _PAPER, 1.0)
	for leaf: int in 3:
		var high := lerpf(BOARD, THICK - BOARD, (leaf + 1.0) / 4.0)
		for edge: PackedVector2Array in _get_near_edges(look, HALF - INSET, high):
			brush.trim(edge, _PAPER.darkened(0.25), 0.3)
	if not is_open_side:
		brush.draw(back, cover.darkened(0.25), 1.2)
	brush.draw(_get_slab(look, -HALF, HALF, boards[1]), cover, 1.4)
	if look.nearness[2] < READABLE * 0.4:
		return
	var face := Transform2D(look.ways[0], -look.ways[1], look.ways[2] * THICK)
	brush.trim(face * PackedVector2Array([Vector2(-HALF.x + 1.6, -HALF.y), Vector2(-HALF.x + 1.6, HALF.y)]), _PAPER, 0.5)
	brush.fill(face * PackedVector2Array([Vector2(1.6, -8.2), Vector2(5.4, -8.2), Vector2(5.4, 2.4), Vector2(1.6, 2.4)]), _PAPER)
	if look.nearness[2] < READABLE:
		return
	for letter: int in 3:
		var y := -6.6 + letter * 3.2
		for stroke: PackedVector2Array in [PackedVector2Array([Vector2(2.5, y), Vector2(4.5, y)]), PackedVector2Array([Vector2(3.5, y - 0.8), Vector2(3.5, y + 1.2)]), PackedVector2Array([Vector2(2.6, y + 1.2), Vector2(4.4, y + 1.0)])]:
			brush.trim(face * stroke, _WRITING, 0.4)


# What is seen of a level block, y towards its foot, `high` out of its face.
static func _get_slab(look: PropLook, from: Vector2, to: Vector2, high: Vector2) -> PackedVector2Array:
	var corners := PackedVector2Array()
	for out: float in [high.x, high.y]:
		for corner: Vector2 in [from, Vector2(to.x, from.y), to, Vector2(from.x, to.y)]:
			corners.append(look.ways[0] * corner.x - look.ways[1] * corner.y + look.ways[2] * out)
	return Geometry2D.convex_hull(corners)


# The edges of a leaf at that height that are turned to us.
static func _get_near_edges(look: PropLook, half: Vector2, high: float) -> Array[PackedVector2Array]:
	var face := Transform2D(look.ways[0], -look.ways[1], look.ways[2] * high)
	var x := half.x * signf(look.nearness[0])
	var y := -half.y * signf(look.nearness[1])
	return [face * PackedVector2Array([Vector2(x, -half.y), Vector2(x, half.y)]), face * PackedVector2Array([Vector2(-half.x, y), Vector2(half.x, y)])]


# Like SideBrush.blob, for what is seen from very near.
static func _round(points: PackedVector2Array) -> PackedVector2Array:
	const STEPS: int = 12
	var ring := PackedVector2Array([points[-1]]) + points + PackedVector2Array([points[0], points[1]])
	var smooth := ShapeCanvas.smooth(ring, STEPS)
	return smooth.slice(STEPS, smooth.size() - STEPS - 1)
