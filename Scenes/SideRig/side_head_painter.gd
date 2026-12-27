class_name SideHeadPainter
extends RefCounted
## Head and hair in profile, from front and from behind; SideFacePainter
## adds what the face shows. Outlines are drawn around the neck's top,
## looking right, and placed by get_place().

const FACE := "M7.6-18Q10-14 9.9-11Q9.9-9 11.2-7.5Q11.7-6.5 10.6-6.1Q10.9-4.9 10.4-3.7Q10-1.5 7.4-.7Q4.6-.3 2-1.6Q-2-3.6-4-8L-4-18Z"
const _SCALP := "M9.4-16.2Q7.6-23.6-1-23.4Q-11.4-22.8-11.2-12Q-11-4.6-6-3.2Q-3.2-4.4-2.6-8.6Q-2-12.2-.4-14.4Q.8-11.6 2.4-10.9Q2.6-13.6 4-15.2Q5-12.8 6.8-12.2Q7-14 8-15.2Q8.6-13.4 9.9-13Z"
const _BACK := "M0-23.6Q11.4-23.4 11.2-12Q11-4.4 6.4-1.6Q0 .6-6.4-1.6Q-11-4.4-11.2-12Q-11.4-23.4 0-23.6Z"
const FACE_FRONT := "M-9-17Q-9.8-8-7.4-4.6Q-3.4-.2 0-.1Q3.4-.2 7.4-4.6Q9.8-8 9-17Z"
const _FRINGE := "M0-23.6Q11.4-23.4 11.2-12Q11.2-6.4 9.4-3.6Q8-8.6 7.6-12.6Q5.8-11.8 4.8-13.6Q3.4-10.8 1.6-11Q.4-12.2 0-14.4Q-1.2-11-3.4-11.2Q-4.6-12-5-13.8Q-6-12-7.6-12.6Q-8-8.6-9.4-3.6Q-11.2-6.4-11.2-12Q-11.4-23.4 0-23.6Z"
const _TIE := "M-11.4-8.6Q-9.4-10.4-7.8-9.4Q-7.2-7.4-8-5.6Q-10-5-11.4-6Z"
const _TIE_BACK := "M-3.4-9.8Q0-11.2 3.4-9.8L3-6.4Q0-5.2-3-6.4Z"
const _PIN := "M-15.4-18.2L-2.6-24.4"
const _PIN_TURNED := "M-7.4-22.4L7.4-18.6"
# Chin-long hair hanging still, and swung ahead by 1: the wind blends them.
const _BOB_SIDE: Array[String] = [
	"M-1-23.4Q-12-22.8-11.8-12Q-12.6-5-11.9 .2Q-10.6 2.6-7 2.3Q-2.6 2.4-.4 .6Q1.5-3 .4-8Q-.4-12.2 .2-15Z",
	"M-1-23.4Q-12-22.8-11.8-12Q-12.6-5-10.9 .2Q-9.6 2.6-6 2.3Q-1.6 2.4 .4 .6Q2-3 .4-8Q-.4-12.2 .2-15Z",
]
const _BOB_BACK: Array[String] = [
	"M0-23.6Q11.7-23.4 11.9-13Q12.3-6.4 10.4-2.4Q8.6 .7 5.2 .5Q2.6 .3 0 .9Q-2.6 .3-5.2 .5Q-8.6 .7-10.4-2.4Q-12.3-6.4-11.9-13Q-11.7-23.4 0-23.6Z",
	"M0-23.6Q11.7-23.4 11.9-13Q12.3-6.4 11.4-2.4Q9.6 .7 6.2 .5Q3.6 .3 1 .9Q-1.6 .3-4.2 .5Q-7.6 .7-9.4-2.4Q-12.3-6.4-11.9-13Q-11.7-23.4 0-23.6Z",
]
const _BOB_FRONT: Array[String] = [
	"M0-23.6Q11.9-23.4 12-12.5Q12.6-6 11-.6Q9.4 1.7 6.6 .9Q5.9-1.2 5-2.6L-5-2.6Q-5.9-1.2-6.6 .9Q-9.4 1.7-11-.6Q-12.6-6-12-12.5Q-11.9-23.4 0-23.6Z",
	"M0-23.6Q11.9-23.4 12-12.5Q12.6-6 12-.6Q10.4 1.7 7.6 .9Q5.9-1.2 5-2.6L-5-2.6Q-5.9-1.2-5.6 .9Q-8.4 1.7-10-.6Q-12.6-6-12-12.5Q-11.9-23.4 0-23.6Z",
]
const _BOB_LOCKS: Array[String] = [
	"M11.4-13Q12.2-6 11-.6Q9.4 1.7 6.6 .9Q8.2-2.6 8.2-6.8Q8.5-9.6 7.2-13Z",
	"M11.4-13Q12.2-6 12-.6Q10.4 1.7 7.6 .9Q8.7-2.6 8.2-6.8Q8.5-9.6 7.2-13Z",
	"M-11.4-13Q-12.2-6-11-.6Q-9.4 1.7-6.6 .9Q-8.2-2.6-8.2-6.8Q-8.5-9.6-7.2-13Z",
	"M-11.4-13Q-12.2-6-10-.6Q-8.4 1.7-5.6 .9Q-7.7-2.6-8.2-6.8Q-8.5-9.6-7.2-13Z",
]

const _OUTLINE: float = SideBrush.LINE * 2.0


static func paint(brush: SideBrush, s: SideSubject) -> void:
	var place := get_place(s)
	brush.canvas.transform = brush.place * place
	if s.is_side:
		_paint_profile(brush, s)
	elif s.is_back:
		_paint_back(brush, s)
	else:
		_paint_front(brush, s)
	brush.canvas.transform = brush.place
	if s.is_side and not s.is_short_haired:
		SideClothPainter.paint_lock(brush, s, place, [SideOutline.read_shape(FACE), SideOutline.read_shape(_SCALP)])


static func get_place(s: SideSubject) -> Transform2D:
	var turn := s.frame.head_turn if s.is_side else s.frame.head_facing
	var place := Transform2D(0.0, Vector2(s.frame.face, 1.0), 0.0, s.at[SideRig.NECK])
	return place * Transform2D(turn, Vector2.ZERO) * Transform2D(0.0, Vector2(0.4, -1.6))


# How far short hair swings, from the way the long hair would hang.
static func _get_swing(s: SideSubject) -> float:
	var hair := s.strands[SideStrands.HAIR]
	var swing := (hair[3].x - hair[0].x) * 0.22
	return clampf(swing * s.frame.face + 0.8 if s.is_side else swing, -2.6, 1.6)


static func _get_swung(shapes: Array[String], first: int, swing: float) -> PackedVector2Array:
	return SideOutline.blend(SideOutline.read_shape(shapes[first]), SideOutline.read_shape(shapes[first + 1]), swing)


static func _has_bun(s: SideSubject) -> bool:
	return s.is_hair_up or not (s.is_modern or s.is_short_haired)


# A knot of all the hair is bigger than the one on top of long hair.
static func _get_bun(s: SideSubject, center: Vector2, tilt: float = 0.0) -> PackedVector2Array:
	return SideBrush.ellipse(center, Vector2(4.6, 3.9) * (1.3 if s.is_hair_up else 1.0), tilt)


static func _streak(brush: SideBrush, path: String, color: Color, width: float) -> void:
	for part: PackedVector2Array in SideOutline.read(path):
		brush.trim(part, color, width)


static func _paint_bun(brush: SideBrush, s: SideSubject, pin: String, bun: PackedVector2Array) -> void:
	_streak(brush, pin, SideBrush.INK, 3.0)
	_streak(brush, pin, s.colors[SidePalette.GOLD], 1.3)
	brush.ink(bun, _OUTLINE)
	brush.fill(bun, s.colors[SidePalette.HAIR])


static func _paint_profile(brush: SideBrush, s: SideSubject) -> void:
	var hair := s.colors[SidePalette.HAIR]
	var light := s.colors[SidePalette.HAIR_LIGHT]
	var face := SideOutline.read_shape(FACE)
	var scalp := SideOutline.read_shape(_SCALP)
	var bob := PackedVector2Array()
	if _has_bun(s):
		_paint_bun(brush, s, _PIN, _get_bun(s, Vector2(-8.2, -20.6), -0.6))
		_streak(brush, "M-10.6-21.6Q-8.4-23.6-6-22", light, 0.9)
	if s.is_short_haired:
		bob = _get_swung(_BOB_SIDE, 0, _get_swing(s))
		brush.ink(bob, _OUTLINE)
	brush.ink(face, _OUTLINE)
	brush.ink(scalp, _OUTLINE)
	brush.fill(face, s.colors[SidePalette.SKIN])
	if not s.is_plain:
		SideFacePainter.paint_profile(brush, s, face)
	if s.is_short_haired:
		if not s.is_plain:
			brush.canvas.push_clip(face)
			brush.fill(SideBrush.shifted(bob, Vector2(1.1, 0.5)), s.colors[SidePalette.SKIN_DARK])
			brush.canvas.pop_clip(1)
		brush.fill(bob, hair)
	brush.fill(scalp, hair)
	_streak(brush, "M-3.6-19Q-1.4-20.8 1-20.4", light, 1.3)
	_streak(brush, "M2.2-20.2Q4.2-19.8 5.6-18.4", light, 1.1)
	_streak(brush, "M-6.4-5.6Q-8.8-9-8.4-12.4M-7.4-21.6Q-10.6-18-10.6-11", light, 0.7)
	if not s.is_short_haired:
		_paint_tie(brush, s, _TIE)


static func _paint_tie(brush: SideBrush, s: SideSubject, path: String) -> void:
	if not (s.is_plain or s.is_hair_up):
		var tie := SideOutline.read_shape(path)
		brush.ink(tie, 1.6)
		brush.fill(tie, s.colors[SidePalette.RIBBON])


static func _paint_back(brush: SideBrush, s: SideSubject) -> void:
	var light := s.colors[SidePalette.HAIR_LIGHT]
	var hair := _get_swung(_BOB_BACK, 0, _get_swing(s)) if s.is_short_haired else SideOutline.read_shape(_BACK)
	brush.draw(hair, s.colors[SidePalette.HAIR])
	if s.is_short_haired:
		_streak(brush, "M-7.4-17Q-9.4-10-7-4M7.4-17Q9.4-10 7-4M-3.2-18Q-4.6-11-3-3.4M3.2-18Q4.6-11 3-3.4", light, 0.8)
		return
	_streak(brush, "M-7.6-17Q-9-12-7-6M7.6-17Q9-12 7-6M-3.6-15Q-4.4-11-3-7.4M3.6-15Q4.4-11 3-7.4", light, 0.8)
	_paint_tie(brush, s, _TIE_BACK)
	if _has_bun(s):
		_paint_bun(brush, s, _PIN_TURNED, _get_bun(s, Vector2(0.0, -20.0)))
		_streak(brush, "M-2.6-21Q0-22.8 2.6-21", light, 0.9)


static func _paint_front(brush: SideBrush, s: SideSubject) -> void:
	var color := s.colors[SidePalette.HAIR]
	var swing := _get_swing(s) if s.is_short_haired else 0.0
	var hair := _get_swung(_BOB_FRONT, 0, swing) if s.is_short_haired else SideOutline.read_shape(_BACK)
	var face := SideOutline.read_shape(FACE_FRONT)
	brush.ink(hair, _OUTLINE)
	if _has_bun(s):
		_paint_bun(brush, s, _PIN_TURNED, _get_bun(s, Vector2(0.0, -24.0)))
	brush.fill(hair, color)
	if s.is_short_haired:
		brush.ink(face, SideBrush.LINE * 1.4)
	brush.fill(face, s.colors[SidePalette.SKIN])
	if not s.is_plain:
		SideFacePainter.paint_front(brush, s)
	if s.is_short_haired:
		brush.fill(_get_swung(_BOB_LOCKS, 0, swing), color)
		brush.fill(_get_swung(_BOB_LOCKS, 2, swing), color)
	brush.fill(SideOutline.read_shape(_FRINGE), color)
	_streak(brush, "M-6-19Q-3.4-21 0-20.8M3-20.4Q5.4-19.8 6.8-18", s.colors[SidePalette.HAIR_LIGHT], 1.1)
