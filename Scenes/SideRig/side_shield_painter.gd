class_name SideShieldPainter
extends RefCounted
## A round shield of planks with an iron rim, on the arm or on the back, and
## the spear that goes with it. Which of them lies over what depends on where
## the figure is seen from, so SideLoadPainter calls this three times: before
## the whole figure, between its body and near arm, and after everything.
## [codeblock]
## SideShieldPainter.paint(brush, subject, SideLoadPainter.Place.MIDDLE)
## [/codeblock]

const _FACE := Color("a8643f")
const _FACE_DARK := Color("7c4329")
const _FACE_LIGHT := Color("c98a5c")
const _RIM := Color("a9b4c6")
const _RIM_DARK := Color("6d7890")
const _BACK := Color("7a4a34")
const _STRAP := Color("c08a55")
const _BELT := Color("a8703f")
const _BELT_LIGHT := Color("d09a62")


static func paint(brush: SideBrush, s: SideSubject, place: SideLoadPainter.Place) -> void:
	var shape := s.get_shield()
	var slung := s.v[SidePose.SLUNG]
	var is_slung := slung > 0.5
	if s.is_side and slung > 0.0 and slung < 1.0:
		# Between back and hand it passes behind the far shoulder.
		if place == SideLoadPainter.Place.BEHIND:
			paint_disc(brush, s, shape)
	elif place == (_find_slung_place(s, shape) if is_slung else _find_place(s, shape)):
		if is_slung and place == SideLoadPainter.Place.MIDDLE:
			_paint_ties(brush, s, shape)
		paint_disc(brush, s, shape)
		if is_slung and s.is_back and place == SideLoadPainter.Place.AHEAD:
			SideHeads.paint_loose_hair(brush, s)
	if place != SideLoadPainter.Place.BEHIND:
		_paint_weapon(brush, s, place == SideLoadPainter.Place.AHEAD)


# On the arm: its outside covers the hand, its inside lies behind the arm.
static func _find_place(s: SideSubject, shape: SideShieldShape) -> SideLoadPainter.Place:
	if s.is_full:
		return SideLoadPainter.Place.AHEAD if s.is_front else SideLoadPainter.Place.BEHIND
	if s.near == SideRig.FAR:
		return SideLoadPainter.Place.AHEAD if shape.is_outside_seen else SideLoadPainter.Place.MIDDLE
	return SideLoadPainter.Place.MIDDLE if shape.is_outside_seen else SideLoadPainter.Place.BEHIND


# In profile it covers the back of the hat.
static func _find_slung_place(s: SideSubject, shape: SideShieldShape) -> SideLoadPainter.Place:
	if s.is_full:
		return SideLoadPainter.Place.BEHIND if s.is_front else SideLoadPainter.Place.AHEAD
	return SideLoadPainter.Place.MIDDLE if shape.is_outside_seen else SideLoadPainter.Place.BEHIND


# In profile a sword is the dress's to paint, and a level spear passes under
# the near arm. An upright one is held out before it.
static func _paint_weapon(brush: SideBrush, s: SideSubject, is_ahead: bool) -> void:
	const UPRIGHT: float = 0.8
	var has_spear := s.v[SidePose.HOLD] > 0.0
	if not has_spear:
		if is_ahead and s.is_full and SideGrip.holds(s, SideRig.NEAR):
			SideGrip.paint_sword(brush, s)
			SideGrip.paint_fist(brush, s, SideRig.NEAR)
		return
	var way := (s.at[SideRig.TIP] - s.at[SideRig.BUTT]).normalized()
	var is_over := s.is_full or absf(way.y) >= UPRIGHT
	if is_over == is_ahead:
		SideSpearPainter.paint(brush, s)
	if not is_ahead:
		return
	if is_over or absf(cos(deg_to_rad(s.v[SidePose.SA] - s.v[SidePose.L]))) <= SideCouchPainter.STRAIGHTEST:
		SideGrip.paint_fist(brush, s, SideRig.NEAR)
	else:
		SideCouchPainter.paint(brush, s)


## The shield alone, whichever side of it is seen.
static func paint_disc(brush: SideBrush, s: SideSubject, shape: SideShieldShape) -> void:
	var outline := shape.get_outline()
	var wood := s.colors[SidePalette.COAT_DARK] if s.is_plain else _FACE
	if s.is_plain:
		brush.draw(outline, wood)
		return
	brush.draw(outline, _RIM if shape.is_outside_seen else _RIM_DARK)
	brush.canvas.push_clip(outline)
	if shape.is_outside_seen:
		_paint_face(brush, shape)
	else:
		_paint_inside(brush, shape)
	brush.canvas.pop_clip(1)
	if shape.is_outside_seen:
		_paint_boss(brush, s, shape)


static func _paint_inside(brush: SideBrush, shape: SideShieldShape) -> void:
	const SEAMS: Array[float] = [-7.5, 0.0, 7.5]
	const STRAPS: Array[float] = [-2.4, 2.4]
	var far := SideShieldShape.RADIUS * 1.4
	var inner := shape.get_ring(0.9, 0.0)
	brush.fill(inner, _BACK)
	brush.canvas.push_clip(inner)
	for x: float in SEAMS:
		brush.trim(PackedVector2Array([shape.at(x, -far, 0.0), shape.at(x, far, 0.0)]), Color(SideBrush.INK, 0.45), 0.8)
	brush.canvas.pop_clip(1)
	brush.line(inner, SideBrush.INK, 0.7, true)
	for y: float in STRAPS:
		var strap := PackedVector2Array([shape.at(-9.0, y - 1.0, -0.4), shape.at(9.0, y + 1.0, -0.4)])
		brush.trim(strap, SideBrush.INK, 3.4)
		brush.trim(strap, _STRAP, 1.8)


# Planks, dark away from the light, and rivets round the rim.
static func _paint_face(brush: SideBrush, shape: SideShieldShape) -> void:
	const PLANKS: Array[float] = [-0.66, -0.33, 0.0, 0.33, 0.66]
	const RIVETS: int = 8
	const BROADEST: float = 0.25
	var face := shape.get_ring(0.87, 1.7)
	brush.fill(face, _FACE)
	brush.canvas.push_clip(face)
	for share: float in PLANKS:
		var seam := PackedVector2Array()
		for down: float in [-1.0, -0.5, 0.0, 0.5, 1.0]:
			seam.append(shape.at(share * SideShieldShape.RADIUS, down * SideShieldShape.RADIUS, 1.8 + 1.2 * (1.0 - minf(1.0, share * share + down * down * 0.5))))
		brush.trim(seam, _FACE_DARK, 0.7)
	brush.canvas.push_cut(SideBrush.shifted(face, Vector2(2.6 * shape.width + 0.6, -3.4)))
	brush.fill(face, Color(SidePalette.CAST, 0.26))
	brush.canvas.pop_clip(2)
	var light := shape.get_ring(0.76, 2.1)
	brush.trim(light.slice(25, 31), _FACE_LIGHT, 1.3)
	brush.line(face, SideBrush.INK, 0.8, true)
	if shape.width > BROADEST:
		var rivets := shape.get_disc(Vector2.ZERO, SideShieldShape.RADIUS * 0.94, 1.5, RIVETS)
		for rivet: Vector2 in rivets:
			brush.fill(SideBrush.ellipse(rivet, Vector2(0.7 * maxf(0.5, shape.width), 0.7), 0.0, 6), _RIM_DARK)


static func _paint_boss(brush: SideBrush, s: SideSubject, shape: SideShieldShape) -> void:
	const SIDES: int = 13
	var boss := SideShieldShape.enclose(shape.get_disc(Vector2.ZERO, 3.8, 2.8, SIDES) + shape.get_disc(Vector2.ZERO, 3.0, 4.4, SIDES) + shape.get_disc(Vector2.ZERO, 1.4, 5.6, SIDES))
	brush.draw(boss, s.colors[SidePalette.GOLD])
	brush.canvas.push_clip(boss)
	brush.fill(shape.get_disc(Vector2(-0.8, 2.1), 2.6, 4.0, SIDES), Color(SidePalette.CAST, 0.24))
	brush.fill(SideBrush.ellipse(shape.at(0.3, -1.2, 5.2) + Vector2(0.6 * shape.width, 0.0), Vector2(0.9 * maxf(0.5, shape.width), 0.9), 0.0, 8), Color(Color.WHITE, 0.6))
	brush.canvas.pop_clip(1)


## The belt a slung shield hangs by, from the near shoulder across the chest
## to the far side; nothing of it leaves `torso`.
static func paint_belt(brush: SideBrush, s: SideSubject, torso: PackedVector2Array) -> void:
	const POINTS: Array[Vector3] = [Vector3(-2.0, -2.0, 6.0), Vector3(5.0, 2.5, 4.6), Vector3(8.0, 8.0, 1.5), Vector3(8.4, 13.0, -2.4), Vector3(6.6, 18.0, -6.6), Vector3(2.0, 22.0, -10.0)]
	if s.is_plain or not s.has_shield or s.v[SidePose.SLUNG] <= 0.5:
		return
	var path := PackedVector2Array()
	for point: Vector3 in POINTS:
		path.append(_at_spine(s, point))
	path = SideBrush.curve(path)
	brush.canvas.push_clip(torso)
	brush.trim(path, SideBrush.INK, 4.0)
	brush.trim(path, _BELT, 2.3)
	brush.trim(path, _BELT_LIGHT, 0.6)
	brush.canvas.pop_clip(1)


# From shoulder and ribs to the inside of a shield seen in profile.
static func _paint_ties(brush: SideBrush, s: SideSubject, shape: SideShieldShape) -> void:
	const ENDS: Array[Vector2] = [Vector2(3.5, -9.3), Vector2(18.5, 6.3)]
	for end: Vector2 in ENDS:
		var tie := PackedVector2Array([_at_spine(s, Vector3(-3.0, end.x, 4.0)), shape.at(0.0, end.y, 0.0)])
		brush.trim(tie, SideBrush.INK, 4.0)
		brush.trim(tie, _BELT, 2.3)


# Ahead of the spine and down it from the neck.
static func _at_spine(s: SideSubject, point: Vector3) -> Vector2:
	var trunk := s.frame.trunk
	var down := (trunk.waist - trunk.neck).normalized()
	return s.project.call(trunk.neck + Vector2(down.y, -down.x) * point.x + down * point.y, point.z)
