class_name SideArmorPainter
extends RefCounted
## Armour over any coat: rows of small plates on the trunk, from the collar
## to the waist, and three plates over each shoulder. A dress paints the
## chest once its sash is on, and with it the belt of a slung shield; in
## profile the near shoulder goes over everything.
## [codeblock]
## SideArmorPainter.paint_chest(brush, subject, torso.outline)
## [/codeblock]

const _PLATE := Color("8f9bb0")
const _PLATE_DARK := Color("5f6a84")
const _PLATE_LIGHT := Color("c9d2e0")
const _FAR_ACROSS: float = 30.0
const _ROWS: int = 5
## Shares of the way from the neck to the waist.
const _TOP: float = 0.16
const _BOTTOM: float = 1.12


static func paint_chest(brush: SideBrush, s: SideSubject, outline: PackedVector2Array) -> void:
	if s.look.has_armor:
		var neck := s.frame.project(s.frame.trunk.neck)
		var waist := s.frame.project(s.frame.trunk.waist)
		# Across the chest, and down it from the neck (0) to the waist (1).
		var place := Transform2D((waist - neck).normalized().orthogonal(), waist - neck, neck)
		if s.is_full:
			_paint_rows(brush, s, place, outline)
			_paint_shoulders_and_bust(brush, s, place, outline)
		else:
			_paint_swollen(brush, s, place, outline)
	if s.is_full and s.is_front and s.look.has_armor:
		return
	SideShieldPainter.paint_belt(brush, s, outline)


# In profile the plates stand out before the chest and go down to the belt
# in one line.
static func _paint_swollen(brush: SideBrush, s: SideSubject, place: Transform2D, outline: PackedVector2Array) -> void:
	const OUT: Array[Vector2] = [Vector2(0.05, 0.0), Vector2(0.17, 0.9), Vector2(0.41, 1.8), Vector2(0.64, 2.6), Vector2(1.05, 0.8), Vector2(1.2, 0.0)]
	const FRONT_FROM: float = 1.0
	const FRONT_TO: float = 4.0
	var to_place := place.affine_inverse()
	var swollen := outline.duplicate()
	for index: int in swollen.size():
		var point := to_place * swollen[index]
		var front := clampf((point.x * s.frame.face - FRONT_FROM) / (FRONT_TO - FRONT_FROM), 0.0, 1.0)
		for step: int in OUT.size() - 1:
			if point.y >= OUT[step].x and point.y < OUT[step + 1].x:
				point.x += remap(point.y, OUT[step].x, OUT[step + 1].x, OUT[step].y, OUT[step + 1].y) * front * s.frame.cosine
		swollen[index] = place * point
	brush.canvas.push_clip(_get_band(place))
	brush.draw(swollen, _get_plate(s))
	brush.canvas.pop_clip(1)
	_paint_rows(brush, s, place, swollen)


# From front or back both shoulders are one with the chest, and from the
# front its bulge lies before them.
static func _paint_shoulders_and_bust(brush: SideBrush, s: SideSubject, place: Transform2D, outline: PackedVector2Array) -> void:
	const PROFILE: Array[Vector2] = [Vector2(6.6, 0.15), Vector2(8.3, 0.27), Vector2(9.5, 0.45), Vector2(9.3, 0.64), Vector2(8.1, 0.86), Vector2(7.3, 1.12)]
	const USUAL_WIDTH: float = 8.6
	const SHADES: Array[Vector2] = [Vector2(6.0, 0.17), Vector2(3.2, 0.26)]
	var caps := _paint_joined_shoulder(brush, s, SideRig.FAR, outline) + _paint_joined_shoulder(brush, s, SideRig.NEAR, outline)
	if s.is_back:
		return
	var body := s.frame.body
	var wide := absf(s.frame.sine) * absf(body.wide[SideRig.SH]) / USUAL_WIDTH * (0.93 if body.head == SideBody.Head.WOMAN else 1.0)
	place.x *= wide
	var right := PackedVector2Array(PROFILE)
	var left := PackedVector2Array()
	for point: Vector2 in PROFILE:
		left.append(point * Vector2(-1.0, 1.0))
	var sides: Array[PackedVector2Array] = [place * SideBrush.curve(left), place * SideBrush.curve(right)]
	var edge := place * PackedVector2Array(left + _reversed(right))
	var bust := sides[0].duplicate()
	bust.append(place * Vector2(0.0, 1.16))
	bust.append_array(_reversed(sides[1]))
	bust.append(place * Vector2(0.0, 0.2))
	if not s.is_plain:
		for cap: PackedVector2Array in caps:
			brush.canvas.push_clip(cap)
			for shade: Vector2 in SHADES:
				brush.canvas.stroke(edge, true, Color(SidePalette.CAST, shade.y), shade.x)
			brush.canvas.pop_clip(1)
	brush.draw(bust, _get_plate(s))
	if not s.is_plain:
		brush.canvas.push_clip(bust)
		_paint_bust(brush, s, place, sides[0])
		brush.canvas.pop_clip(1)
	SideShieldPainter.paint_belt(brush, s, bust)


static func _reversed(points: PackedVector2Array) -> PackedVector2Array:
	var out := points.duplicate()
	out.reverse()
	return out


# Rows, borders, the side away from the light and a gleam on it.
static func _paint_bust(brush: SideBrush, s: SideSubject, place: Transform2D, dark_side: PackedVector2Array) -> void:
	var sag := func(height: float, by: float) -> PackedVector2Array:
		var points := PackedVector2Array()
		for x: float in [-11.0, -6.0, 0.0, 6.0, 11.0]:
			points.append(place * Vector2(x, height + by * (1.0 - x * x / 121.0)))
		return SideBrush.curve(points)
	for row: int in range(1, _ROWS):
		brush.trim(sag.call(0.13 + 0.192 * row, 0.09), _PLATE_DARK, 1.1)
	for height: float in [0.17, 1.08]:
		brush.line_around(sag.call(height, 0.05), 1.6, 1.4)
		brush.trim(sag.call(height, 0.05), s.colors[SidePalette.GOLD], 1.6)
	for width: float in [6.0, 3.0]:
		brush.trim(dark_side, Color(SidePalette.CAST, 0.16), width)
	brush.trim(SideBrush.curve(place * PackedVector2Array([Vector2(6.6, 0.36), Vector2(7.3, 0.5), Vector2(6.9, 0.66)])), _PLATE_LIGHT, 0.9)


static func _get_plate(s: SideSubject) -> Color:
	return s.colors[SidePalette.COAT] if s.is_plain else _PLATE


# Rows sag in the middle, like the chest they lie round.
static func _get_row(place: Transform2D, height: float) -> PackedVector2Array:
	return place * PackedVector2Array([Vector2(-_FAR_ACROSS, height - 0.1), Vector2(-9.0, height - 0.04), Vector2(0.0, height), Vector2(9.0, height - 0.04), Vector2(_FAR_ACROSS, height - 0.1)])


static func _get_band(place: Transform2D) -> PackedVector2Array:
	var band := _get_row(place, _TOP)
	band.append_array(_reversed(_get_row(place, _BOTTOM)))
	return band


static func _paint_rows(brush: SideBrush, s: SideSubject, place: Transform2D, outline: PackedVector2Array) -> void:
	brush.canvas.push_clip(outline)
	brush.fill(_get_band(place), _get_plate(s))
	if not s.is_plain:
		# The side away from the light: the back, in profile.
		var dark := -s.frame.face
		brush.fill(place * PackedVector2Array([Vector2(3.4 * dark, _TOP), Vector2(_FAR_ACROSS * dark, _TOP), Vector2(_FAR_ACROSS * dark, _BOTTOM), Vector2(3.0 * dark, _BOTTOM)]), Color(_PLATE_DARK, 0.55))
		# From the front only a rim of them shows beside the bust.
		for row: int in range(1, 1 if s.is_full and s.is_front else _ROWS):
			brush.trim(_get_row(place, lerpf(_TOP, _BOTTOM, float(row) / _ROWS)), _PLATE_DARK, 1.1)
		for edge: float in [_TOP, _BOTTOM]:
			brush.line_around(_get_row(place, edge), 1.6, 1.4)
			brush.trim(_get_row(place, edge), s.colors[SidePalette.GOLD], 1.6)
	brush.canvas.stroke(outline, true, SideBrush.INK, SideLine.outline(0.9))
	brush.canvas.pop_clip(1)


## The near one, in profile; from front or back they belong to the chest.
static func paint_shoulders(brush: SideBrush, s: SideSubject) -> void:
	if s.look.has_armor and not s.is_full and not s.is_back:
		_paint_plates(brush, s, _get_plates(s, s.near))


# No ink where it lies on the chest, only a soft shade. Returns its outlines.
static func _paint_joined_shoulder(brush: SideBrush, s: SideSubject, side: int, torso: PackedVector2Array) -> Array[PackedVector2Array]:
	const SHADES: Array[Vector2] = [Vector2(4.6, 0.11), Vector2(2.2, 0.17)]
	var plates := _get_plates(s, side)
	var caps := SideBrush.join(plates)
	for cap: PackedVector2Array in caps:
		if not s.is_plain:
			brush.canvas.push_clip(torso)
			for shade: Vector2 in SHADES:
				brush.canvas.stroke(cap, true, Color(SidePalette.CAST, shade.y), shade.x)
			brush.canvas.pop_clip(1)
		brush.canvas.push_cut(torso)
		brush.ink(cap, SideBrush.LINE * 2.0)
		brush.canvas.pop_clip(1)
		brush.fill(cap, _get_plate(s))
	for index: int in plates.size():
		if index > 0:
			# Its lower edge, over the plate below.
			brush.trim(plates[index].slice(18) + plates[index].slice(0, 7), SideBrush.INK, SideLine.outline(SideBrush.LINE))
		_paint_gleam(brush, plates[index])
	return caps


# The lowest plate first, each over the next.
static func _get_plates(s: SideSubject, side: int) -> Array[PackedVector2Array]:
	const SHARES: Array[float] = [0.42, 0.22, 0.0]
	const SIDES: int = 24
	const SHORTEST: float = 13.0
	const HALF := Vector2(3.8, 5.6)
	var shoulder := s.joint(SideRig.SH, side)
	# However short a bent arm looks, the plates do not close up.
	var way := s.joint(SideRig.EL, side) - shoulder
	var elbow := shoulder + way.normalized() * maxf(way.length(), SHORTEST)
	var size := 1.25 if s.frame.body.head == SideBody.Head.MAN or s.frame.body.has_belly else 1.0
	var plates: Array[PackedVector2Array] = []
	for share: float in SHARES:
		plates.append(SideBrush.ellipse(shoulder.lerp(elbow, share), HALF * size, way.angle(), SIDES))
	return plates


static func _paint_plates(brush: SideBrush, s: SideSubject, plates: Array[PackedVector2Array]) -> void:
	for plate: PackedVector2Array in plates:
		brush.draw(plate, _get_plate(s))
		_paint_gleam(brush, plate)


# The upper edge catches the light.
static func _paint_gleam(brush: SideBrush, plate: PackedVector2Array) -> void:
	const INNER: float = 0.74
	var middle := (plate[0] + plate[plate.size() / 2]) / 2.0
	brush.trim((Transform2D(0.0, Vector2.ONE * INNER, 0.0, middle * (1.0 - INNER)) * plate).slice(8, 19), Color(_PLATE_LIGHT, 0.75), 0.8)
