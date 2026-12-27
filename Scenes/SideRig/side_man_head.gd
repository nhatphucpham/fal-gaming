class_name SideManHead
extends RefCounted
## A man's head: square jaw, thick brows, stubble or a full beard, and hair
## of its own cuts. Outlines are drawn around the neck's top, looking right,
## as in SideHeadPainter; SideManFace adds what the face shows.

const _FACE := "M8-18Q10.4-15 10.7-12.2Q10.6-10.8 10-9.8L12.7-6.3Q12.8-5.4 10.9-5.1L11.5-3.9L10.8-2.9L11.2-2L10.5-1.1Q11.4 .2 10.4 1Q9.2 1.6 7.4 1.2L3.4 .6L-3.6-3.2Q-8-4-9-9L-8-18Z"
const _FACE_FRONT := "M-9.4-18Q-10-8-8.6-4.6Q-5 .2 0 .3Q5 .2 8.6-4.6Q10-8 9.4-18Z"
const _BEARD := "M-3.6-6.6L-1-6.4L2.8-3.8Q5-5.6 9.8-4.6L10.9-4L11 1.2Q9 4 6.4 3.6L-1 .6Z"
const _BEARD_FRONT := "M-9.4-8.4L-7-5Q-3-5.4 0-4.6Q3-5.4 7-5L9.4-8.4Q9.4-2 6 1.4Q0 4.6-6 1.4Q-9.4-2-9.4-8.4Z"
## By cut: outlines from the side, behind and before, then the light on
## them from the side and turned.
const _CUTS: Dictionary[SideLook.Hair, Array] = {
	SideLook.Hair.CROPPED: [
		"M10.6-15.4Q12.8-18 12-21.4Q10.2-20.8 9-21.4Q9-24.6 6-26Q5-24.4 2.8-24.4Q1-27-2.6-26.8Q-2.8-25.2-4.6-24.2Q-7.6-25.4-10-23.4Q-9.4-22.2-9.8-20.4Q-12-19.6-12-16.6L-11.4-11.8L-9.8-8.2L-7.4-6.6L-6.2-10.4L-3.4-10.8L-2.6-7.4L-1-7.6L-.6-13.4Q3-14.4 5-14.2Q8-14.2 10.6-15.4Z",
		"M0-26.6Q2.2-25.6 4-26Q5-24.6 7.6-24.6Q8-22.4 10.8-20.6Q10.4-18.6 11.6-15.6L10.8-9.6Q8.6-6.6 7.4-5.4Q0-3.4-7.4-5.4Q-8.6-6.6-10.8-9.6L-11.6-15.6Q-10.4-18.6-10.8-20.6Q-8-22.4-7.6-24.6Q-5-24.6-4-26Q-2.2-25.6 0-26.6Z",
		"M0-26.6Q2.2-25.6 4-26Q5-24.6 7.6-24.6Q8-22.4 10.8-20.6Q10.4-18.6 12-15.6Q10.6-13.6 10.4-9.6L8.4-14.4L5.4-13.8L2.6-15L0-13.8L-3-15L-5.6-13.8L-8.4-14.4L-10.4-9.6Q-10.6-13.6-12-15.6Q-10.4-18.6-10.8-20.6Q-8-22.4-7.6-24.6Q-5-24.6-4-26Q-2.2-25.6 0-26.6Z",
		"M-4-22.4Q-1.4-24.4 1.4-23M4-22.4Q6-22.2 7-20.4M-9.6-19.6Q-8-21.4-6-21.4", "M-5-21Q-3-23 0-22.8M3-21.6Q5.6-21.6 7-19.6"],
	SideLook.Hair.TOPKNOT: [
		"M10.6-14.6Q11.4-21.4 4-23.6Q-3-25.4-8.6-21.4Q-12.6-17.6-11.4-11.8L-9.8-8.2L-7.4-6.6L-6.2-10.4L-3.4-10.8L-2.6-7L-1-7.2L-.6-13Q3-17.4 10.6-14.6Z",
		"M0-24.2Q11.8-24 11.6-14L10.8-9.6Q8.6-6.6 7.4-5.4Q0-3.4-7.4-5.4Q-8.6-6.6-10.8-9.6L-11.6-14Q-11.8-24 0-24.2Z",
		"M0-24.2Q11.8-24 11.6-14L10.4-9.6L9.4-14Q5-18 0-16.4Q-5-18-9.4-14L-10.4-9.6L-11.6-14Q-11.8-24 0-24.2Z",
		"M-8-18.6Q-5-22 0-22M2.4-21.4Q5.6-20.6 7.6-18.4", "M-6.6-17Q-5-21-1.4-22M6.6-17Q5-21 1.4-22"],
	SideLook.Hair.SHAVED: [
		"M10.4-12Q12-20.6 5-23.2Q-3-25.4-8.6-21.4Q-12.6-17.6-11.4-11.8L-9.8-7.4L-7.4-5.6L0-7L2-11.6Z",
		"M0-24Q11.6-23.8 11.4-14Q11-7.6 7.4-4.6Q0-2.6-7.4-4.6Q-11-7.6-11.4-14Q-11.6-23.8 0-24Z",
		"M0-24Q11.6-23.8 10-13.4Q0-15.6-10-13.4Q-11.6-23.8 0-24Z",
		"M0-20.6Q4-20.6 6.4-18.4", "M-6-18.4Q-4-20.8-.6-21"],
}
## What a man wears for a cut that is not his own.
const _LIKE: Dictionary[SideLook.Hair, SideLook.Hair] = {
	SideLook.Hair.LONG: SideLook.Hair.TOPKNOT, SideLook.Hair.BUN: SideLook.Hair.TOPKNOT, SideLook.Hair.SHORT: SideLook.Hair.CROPPED,
	SideLook.Hair.PONYTAIL: SideLook.Hair.TOPKNOT, SideLook.Hair.HALF_UP: SideLook.Hair.TOPKNOT,
}
const _LINE: float = SideBrush.LINE * 2.0


static func paint(brush: SideBrush, s: SideSubject) -> void:
	const SIZE: float = 0.8
	var turn := s.frame.head_turn if s.is_side else s.frame.head_facing
	var place := Transform2D(0.0, Vector2(s.frame.face, 1.0), 0.0, s.at[SideRig.NECK]) * Transform2D(turn, Vector2.ZERO) * Transform2D(0.0, Vector2(SIZE, SIZE), 0.0, Vector2(0.8, -2.6))
	brush.canvas.transform = brush.place * place
	if s.is_side:
		_paint_profile(brush, s)
	elif s.is_back:
		_paint_back(brush, s)
	else:
		_paint_front(brush, s)
	brush.canvas.transform = brush.place


static func _get_cut(s: SideSubject) -> SideLook.Hair:
	return _LIKE.get(s.look.hair, s.look.hair)


static func _get_hair_color(s: SideSubject, id: int) -> Color:
	if _get_cut(s) != SideLook.Hair.SHAVED:
		return s.colors[id]
	return s.colors[SidePalette.SKIN_LIGHT if id == SidePalette.HAIR_LIGHT else SidePalette.SKIN]


static func _fill(brush: SideBrush, path: String, color: Color) -> void:
	brush.fill(SideOutline.read_shape(path), color)


static func _ink(brush: SideBrush, path: String) -> void:
	brush.ink(SideOutline.read_shape(path), _LINE)


static func _streak(brush: SideBrush, path: String, color: Color, width: float) -> void:
	for part: PackedVector2Array in SideOutline.read(path):
		brush.trim(part, color, width)


# The band round the head; its two ends are strands.
static func _paint_band(brush: SideBrush, s: SideSubject, path: String) -> void:
	var line := SideOutline.read_shape(path)
	brush.line(line, SideBrush.INK, 4.8)
	brush.line(line, s.colors[SidePalette.RIBBON], 2.8)


static func _paint_knot(brush: SideBrush, s: SideSubject, at: Vector2, size: Vector2) -> void:
	var knot := SideBrush.ellipse(at, size)
	brush.ink(knot, 1.8)
	brush.fill(knot, s.colors[SidePalette.RIBBON])


static func _paint_topknot(brush: SideBrush, s: SideSubject) -> void:
	const RADIUS := Vector2(4.6, 4.0)
	if _get_cut(s) != SideLook.Hair.TOPKNOT:
		return
	var knot := SideBrush.ellipse(Vector2(-6.4, -25.6), RADIUS, -0.5) if s.is_side else SideBrush.ellipse(Vector2(0.0, -25.8), RADIUS)
	brush.ink(knot, _LINE)
	brush.fill(knot, s.colors[SidePalette.HAIR])
	brush.line(SideOutline.read_shape("M-8.6-21.4L-2.6-23.4" if s.is_side else "M-3.4-22.6L3.4-22.6"), s.colors[SidePalette.RIBBON], 2.4 if s.is_side else 2.0)


static func _paint_profile(brush: SideBrush, s: SideSubject) -> void:
	var cut := _CUTS[_get_cut(s)]
	_paint_topknot(brush, s)
	_ink(brush, _FACE)
	_ink(brush, cut[0])
	if s.look.has_beard:
		_ink(brush, _BEARD)
	_fill(brush, _FACE, s.colors[SidePalette.SKIN])
	if not s.is_plain:
		_shade_profile(brush, s)
		SideManFace.paint_profile(brush, s)
	if s.look.has_beard:
		_fill(brush, _BEARD, s.colors[SidePalette.HAIR])
		SideManFace.paint_profile_mouth(brush, s)
	_fill(brush, cut[0], _get_hair_color(s, SidePalette.HAIR))
	_streak(brush, cut[3], _get_hair_color(s, SidePalette.HAIR_LIGHT), 1.2)
	_paint_ear(brush, s)
	if s.look.has_headband:
		_paint_band(brush, s, "M-11.4-13.6Q0-13.6 10.6-16.4")
		_paint_knot(brush, s, Vector2(-11.6, -13.4), Vector2(2.1, 2.3))


static func _shade_profile(brush: SideBrush, s: SideSubject) -> void:
	brush.canvas.push_clip(SideOutline.read_shape(_FACE))
	_fill(brush, "M-10-18L10.6-18L10.8-12.8Q4-11 0-9.6L-2-6L-9-4Z", s.colors[SidePalette.SKIN_DARK])
	_fill(brush, "M-3.4-4.6L-1-6.4L3.4-4.8Q6.8-6 10.4-5L11 2L-4 2Z", s.colors[SidePalette.STUBBLE])
	_fill(brush, "M7-3.8Q9-4.9 13-4.4L12.4-1.4L7.6-1.3Z", s.colors[SidePalette.SKIN])
	brush.canvas.pop_clip(1)
	_streak(brush, "M9.5-5.2Q9.7-6.4 10.7-6", s.colors[SidePalette.SKIN_DARK], 0.8)
	_streak(brush, "M2.6-6.4L5.2-4.2", s.colors[SidePalette.SKIN_LIGHT], 0.9)


# Only the rim at the hair has a line; the cheek runs into the ear, set
# apart by the shade in and under it.
static func _paint_ear(brush: SideBrush, s: SideSubject) -> void:
	if s.is_plain:
		return
	var dark := s.colors[SidePalette.SKIN_DARK]
	_streak(brush, "M-4.2-10.9Q-6.4-11.4-6.7-9.2Q-6.8-6.6-5.2-5.3", SideBrush.INK, 1.7)
	_fill(brush, "M-3-10.6Q-6.2-11.6-6.4-9Q-6.5-6.6-5-5.4Q-3.8-5-2.6-6.2Z", s.colors[SidePalette.SKIN])
	_fill(brush, "M-3.3-9.6Q-5.4-10.2-5.5-8.6Q-5.4-7.2-4.5-6.5Q-4.7-7.6-3.7-8Q-3-8.4-3.3-9.6Z", dark)
	_fill(brush, "M-5-5.4Q-3.8-5-2.8-6Q-2.6-4.6-3.6-3.6Q-4.8-4-5-5.4Z", dark)


static func _paint_back(brush: SideBrush, s: SideSubject) -> void:
	var cut := _CUTS[_get_cut(s)]
	_ink(brush, cut[1])
	_fill(brush, cut[1], _get_hair_color(s, SidePalette.HAIR))
	_paint_topknot(brush, s)
	_streak(brush, cut[4], _get_hair_color(s, SidePalette.HAIR_LIGHT), 0.9)
	if s.look.has_headband:
		_paint_band(brush, s, "M-10.6-15.4Q0-11.6 10.6-15.4")
		_paint_knot(brush, s, Vector2(0.0, -13.4), Vector2(2.4, 2.0))


static func _paint_front(brush: SideBrush, s: SideSubject) -> void:
	var cut := _CUTS[_get_cut(s)]
	var hair := _get_hair_color(s, SidePalette.HAIR)
	_paint_topknot(brush, s)
	_ink(brush, cut[1])
	_fill(brush, cut[1], hair)
	_ink(brush, _FACE_FRONT)
	_fill(brush, _FACE_FRONT, s.colors[SidePalette.SKIN])
	if not s.is_plain:
		SideManFace.paint_front(brush, s)
	if s.look.has_beard:
		_fill(brush, _BEARD_FRONT, s.colors[SidePalette.HAIR])
	if not s.is_plain:
		SideManFace.paint_front_mouth(brush, s)
	_fill(brush, cut[2], hair)
	_streak(brush, cut[4], _get_hair_color(s, SidePalette.HAIR_LIGHT), 1.1)
	if s.look.has_headband:
		_paint_band(brush, s, "M-10.4-15.6Q0-12.4 10.4-15.6")
