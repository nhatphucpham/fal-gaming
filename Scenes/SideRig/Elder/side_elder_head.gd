class_name SideElderHead
extends RefCounted
## An old head: his is lean, bald in front, with a small topknot; hers is
## round, hair combed back into a knot at the nape. A turban or a kerchief
## goes over either. Outlines are drawn around the neck's top, looking
## right, as in SideHeadPainter. Wrinkles are dark skin, never ink; ears
## have a line only where they stand clear of the head.

const _LINE: float = SideBrush.LINE * 2.0
## The old look up a little less than their neck says.
const _LOOK_DOWN: float = deg_to_rad(3.0)
const _FACE_MAN := "M8.4-21.5Q11.2-19 11.2-15.4L11-14Q12-12.2 13.9-9.4Q14.2-7.7 12.1-7.5Q11.6-6.8 12-6.1Q12.4-5.2 11.4-4.5Q11.9-2 9.4-.8Q5 .8 1-1.6Q-4.6-4-5.6-10L-4-22Z"
const _FACE_WOMAN := "M8.8-21Q11.6-18 11.3-14.6L11.1-13.4Q12-11.8 13-9.8Q13.3-8.2 11.6-7.9Q11.1-7.2 11.6-6.4Q12-5.4 11.1-4.8Q11.8-2.6 10-1Q5.6 1.6 1.4-.2Q-4.6-3-5.6-9L-4-22Z"
const _FRONT_MAN := "M-10.4-20Q-11.6-12-10-8Q-8.8-3.4-5-1Q-2.4 .3 0 .3Q2.4 .3 5-1Q8.8-3.4 10-8Q11.6-12 10.4-20Z"
const _FRONT_WOMAN := "M-10.4-20Q-11.8-12-10.9-7.4Q-9.8-2.4-5-.4Q-2.4 .5 0 .5Q2.4 .5 5-.4Q9.8-2.4 10.9-7.4Q11.8-12 10.4-20Z"
const _DOME := "M10-16Q10.8-24.4 1.4-25.2Q-9.6-25.2-11.6-15.4Q-12.4-7.4-7.6-3.6L1-2.4L6-12Z"
const _DOME_FULL := "M0-25.2Q-11-25-11.6-14.6Q-11.6-7-8-3.6Q-4-.8 0-.8Q4-.8 8-3.6Q11.6-7 11.6-14.6Q11-25 0-25.2Z"
## Seen from the side, from the front, from behind.
const _THIN_HAIR: Array[String] = [
	"M3.4-24.7Q-9.4-26.2-11.9-15.6Q-12.7-7.4-8.4-3.4Q-6.4-2.2-5-3.4Q-4.4-6-4.8-10Q-3.4-13.4-.6-13Q.6-15.6 .4-18.4Q3.6-20.6 3.4-24.7Z",
	"M-6-23.8Q-11.8-20.6-11.7-13.4Q-11.4-9.6-10.3-7.4Q-9.4-10-9.6-13Q-9-18.6-5.4-21.4Q-3-22.8 0-22.9Q3-22.8 5.4-21.4Q9-18.6 9.6-13Q9.4-10 10.3-7.4Q11.4-9.6 11.7-13.4Q11.8-20.6 6-23.8Q0-26.6-6-23.8Z",
	_COMBED_BACK,
]
const _RING_HAIR: Array[String] = [
	"M-4-21Q-10.4-21.4-11.9-14.6Q-12.5-7.4-8.4-3.4Q-6.4-2.2-5-3.4Q-4.4-6-4.8-10Q-3.4-13-1.2-13Q-.6-17-4-21Z",
	"M-10.4-18.4Q-11.9-16-11.7-13.4Q-11.4-9.6-10.3-7.4Q-9.6-10-9.8-13ZM10.4-18.4Q11.9-16 11.7-13.4Q11.4-9.6 10.3-7.4Q9.6-10 9.8-13Z",
	"M-11.4-16Q0-19 11.4-16Q12-7.4 8.4-3Q0-.4-8.4-3Q-12-7.4-11.4-16Z",
]
const _FULL_HAIR: Array[String] = [
	"M10.6-17.6Q9.4-25.6 .4-25.7Q-10-25.6-12-15.6Q-12.8-7-8.6-3Q-5.6-1.6-4.6-3.8Q-4.4-7.4-4-11Q1.4-12.4 5-16.6Q7.8-18.4 10.6-17.6Z",
	"M0-25.7Q-11.4-25.6-12-14.6Q-12-9.6-10.6-6.6Q-9.6-9.4-9.7-12.6Q-4-14.8 0-19.6Q4-14.8 9.7-12.6Q9.6-9.4 10.6-6.6Q12-9.6 12-14.6Q11.4-25.6 0-25.7Z",
	_COMBED_BACK,
]
const _COMBED_BACK := "M0-25.6Q-11.4-25.4-11.8-14.6Q-11.8-6.4-8.4-3Q0-.4 8.4-3Q11.8-6.4 11.8-14.6Q11.4-25.4 0-25.6Z"
## By hat, from side, front and back: outline, then its folds.
const _HATS: Dictionary[SideLook.Hat, Array] = {
	SideLook.Hat.TURBAN: [
		["M11.6-17.6Q12.6-21.6 9.6-24.6Q2-28.6-7-25.4Q-12.8-21.4-13-15.4Q-12.6-12.4-10.4-12.6Q-7-17.6-1-18.8Q6-19.6 11.6-17.6Z", "M11.4-20Q2-23.4-6-20.4Q-11-18-12.6-13.4M10.4-22.8Q2-26-6.6-22.8Q-11.4-20.4-13-15.6"],
		["M-12-15.6Q-13.4-21-10-24.4Q0-28.8 10-24.4Q13.4-21 12-15.6Q6-19.4 0-20.4Q-6-19.4-12-15.6Z", "M-12.4-18Q-5-22 0-22.6Q5-22 12.4-18M-11-21.4Q-5-24.4 0-24.9Q5-24.4 11-21.4M0-20.4L0-27"],
		["M-12-13Q-13.6-20-10-24Q0-29 10-24Q13.6-20 12-13Q0-9.6-12-13Z", "M-13-17Q0-13.6 13-17M-12-20.6Q0-17.4 12-20.6"],
	],
	SideLook.Hat.KERCHIEF: [
		["M12.2-17.4Q11.4-26.6 1-27.2Q-11-27-13.4-15.4Q-14-7-10-2.6Q-6 .8-.6-.6Q.8-3 .6-7Q1-12.6 5.4-16Q8.6-18.4 12.2-17.4Z", "M11-21Q4-22-1-16Q-4-11-3.6-3M3-25Q-6-22-9.6-7"],
		["M0-27.2Q-12.8-27-13.2-14Q-13-5-8.6-1Q-6 .6-3.4 .8Q-9.4-4-9.7-10.4Q-6.8-15.4 0-18.2Q6.8-15.4 9.7-10.4Q9.4-4 3.4 .8Q6 .6 8.6-1Q13-5 13.2-14Q12.8-27 0-27.2Z", "M0-27L0-19M-5-25Q-11-20-11.4-10M5-25Q11-20 11.4-10"],
		["M0-27.2Q-12.8-27-13.2-14Q-13-5-9-1.6Q0 1.8 9-1.6Q13-5 13.2-14Q12.8-27 0-27.2Z", "M-5-25Q-11-20-11.4-10M5-25Q11-20 11.4-10"],
	],
}
## The kerchief's two ends, tied at the nape.
const _ENDS_SIDE: Array[String] = ["M-10-5Q-17-5.4-18.6 .4Q-13.6 1.4-9.4-1.8Z", "M-10-4Q-14.6 1-13.4 7Q-9 3-8-2Z"]
const _ENDS_BACK: Array[String] = ["M0-4Q-8-2-9 5Q-3 4 1-1Z", "M0-4Q8-2 8 7Q2 5-1-1Z"]


static func paint(brush: SideBrush, s: SideSubject) -> void:
	brush.canvas.transform = brush.place * _get_place(s, true)
	if s.is_side:
		_paint_profile(brush, s)
	elif s.is_back:
		_paint_back(brush, s)
	else:
		_paint_front(brush, s)
	brush.canvas.transform = brush.place
	if s.look.has_beard and not s.is_back and not s.strands[SideStrands.BEARD].is_empty():
		SideElderBeard.paint(brush, s, _get_place(s, false))
		brush.canvas.transform = brush.place * _get_place(s, true)
		SideElderBeard.paint_moustache(brush, s)
		brush.canvas.transform = brush.place


# Facing us or away, looking down only lowers the head.
static func _get_place(s: SideSubject, sinks: bool) -> Transform2D:
	var turn := s.frame.head_turn + _LOOK_DOWN if s.is_side else s.frame.head_facing + _LOOK_DOWN * absf(s.frame.cosine)
	var place := Transform2D(0.0, Vector2(s.frame.face, 1.0), 0.0, s.at[SideRig.NECK]) * Transform2D(turn, Vector2.ZERO)
	if s.is_side or not sinks:
		return place
	return place * Transform2D(0.0, Vector2(0.0, clampf(rad_to_deg(s.frame.head_turn) / 30.0, -0.7, 0.9) * 2.4))


static func _is_man(s: SideSubject) -> bool:
	return SideElderFace.is_man(s)


static func _is_veiled(s: SideSubject) -> bool:
	return s.look.hat == SideLook.Hat.KERCHIEF


# Under a turban, or cut short, he has a ring of hair left.
static func _has_ring(s: SideSubject) -> bool:
	return _is_man(s) and (s.look.hat == SideLook.Hat.TURBAN or s.look.hair in [SideLook.Hair.SHAVED, SideLook.Hair.CROPPED, SideLook.Hair.SHORT])


static func _get_hair(s: SideSubject) -> Array[String]:
	if _has_ring(s):
		return _RING_HAIR
	return _THIN_HAIR if _is_man(s) else _FULL_HAIR


static func _fill(brush: SideBrush, path: String, color: Color) -> void:
	for part: PackedVector2Array in SideOutline.read(path):
		brush.fill(part, color)


static func _ink(brush: SideBrush, path: String) -> void:
	for part: PackedVector2Array in SideOutline.read(path):
		brush.ink(part, _LINE)


static func _streak(brush: SideBrush, path: String, color: Color, width: float) -> void:
	for part: PackedVector2Array in SideOutline.read(path):
		brush.trim(part, color, width)


# A knot of hair, with a pin through it.
static func _paint_knot(brush: SideBrush, s: SideSubject, at: Vector2, size: Vector2) -> void:
	var pin := PackedVector2Array([at + Vector2(-size.x - 2.4, 1.6), at + Vector2(size.x + 2.2, -1.8)])
	brush.line(pin, SideBrush.INK, 3.2)
	brush.line(pin, s.colors[SidePalette.RIBBON], 1.4)
	var knot := SideBrush.ellipse(at, size)
	brush.add(knot, s.colors[SidePalette.HAIR])
	brush.shade_area(PackedVector2Array([at - size - Vector2(1.0, 0.0), at + Vector2(-size.x * 0.4, -size.y * 0.1), at + Vector2(size.x * 0.4, size.y * 0.5), at + size, at + Vector2(-size.x - 1.0, size.y + 1.0)]), s.colors[SidePalette.HAIR_LIGHT])
	brush.flush(_LINE)
	SideManFace.draw_curve(brush, at + size * Vector2(-0.5, -0.1), at + size * Vector2(0.0, -0.8), at + size * Vector2(0.6, -0.2), 0.9, Color.WHITE)


static func _paint_topknot(brush: SideBrush, s: SideSubject) -> void:
	if _is_man(s) and not _has_ring(s) and not _is_veiled(s):
		_paint_knot(brush, s, Vector2(-5.0, -27.4) if s.is_side else Vector2(0.0, -27.6), Vector2(4.4, 3.8))


static func _paint_hat(brush: SideBrush, s: SideSubject) -> void:
	if not _HATS.has(s.look.hat):
		return
	var from := 0 if s.is_side else (2 if s.is_back else 1)
	var parts: Array = _HATS[s.look.hat][from]
	if _is_veiled(s) and s.is_side:
		_paint_ends(brush, s, _ENDS_SIDE)
	var outline := SideOutline.read_shape(parts[0])
	brush.draw(outline, s.colors[SidePalette.HAT], _LINE)
	if not s.is_plain:
		brush.canvas.push_clip(outline)
		_streak(brush, parts[1], s.colors[SidePalette.HAT_LIGHT], 0.85)
		brush.canvas.pop_clip(1)
	if _is_veiled(s) and s.is_back:
		_paint_ends(brush, s, _ENDS_BACK)
		brush.draw(SideBrush.ellipse(Vector2(0.0, -3.4), Vector2(2.4, 2.0)), s.colors[SidePalette.HAT], _LINE)


static func _paint_ends(brush: SideBrush, s: SideSubject, ends: Array[String]) -> void:
	for path: String in ends:
		brush.draw(SideOutline.read_shape(path), s.colors[SidePalette.HAT], _LINE)


static func _paint_profile(brush: SideBrush, s: SideSubject) -> void:
	var man := _is_man(s)
	var face := _FACE_MAN if man else _FACE_WOMAN
	var hair := _get_hair(s)[0]
	_paint_topknot(brush, s)
	if not man and not _is_veiled(s):
		_paint_knot(brush, s, Vector2(-12.6, -7.6), Vector2(5.0, 4.6))
	for path: String in [face, _DOME, hair]:
		_ink(brush, path)
	_fill(brush, _DOME, s.colors[SidePalette.SKIN])
	_fill(brush, face, s.colors[SidePalette.SKIN])
	if not s.is_plain:
		_shade_profile(brush, s, face)
		SideElderFace.paint_profile_eye(brush, s)
		if not s.look.has_beard:
			SideElderFace.paint_mouth(brush, s, 9.6 if man else 9.2, 0.82)
		_streak(brush, "M13.8-9.1Q14-8 12.6-7.7" if man else "M12.9-9.5Q13.1-8.5 11.9-8.1", s.colors[SidePalette.SKIN_DARK], 0.8)
	if not _is_veiled(s):
		_paint_side_hair(brush, s, hair)
		_paint_ear(brush, s)
	_paint_hat(brush, s)


static func _shade_profile(brush: SideBrush, s: SideSubject, face: String) -> void:
	var dark := s.colors[SidePalette.SKIN_DARK]
	var man := _is_man(s)
	brush.canvas.push_clip(SideOutline.read_shape(face))
	_fill(brush, "M-7-5Q2 .4 10-1.6L8 4L-7 4Z", dark)
	if man:
		_fill(brush, "M1-9.4Q4-7.6 6.4-4L2-1L-3-6Z", Color(dark, 0.55))
	brush.canvas.pop_clip(1)
	SideElderFace.paint_cheek(brush, s, 4.4 if man else 3.8, 2.0 if man else 2.7)
	if man:
		_streak(brush, "M5-19.4Q8-20.2 10.2-19M4.4-21.7Q7.4-22.5 9.4-21.4M9.4-8.4Q7.8-7 7.8-5M4.8-11.4L3.3-12.2M4.8-10.4L3.1-10.2", dark, 0.7)
	else:
		_streak(brush, "M9-8.2Q7.2-6.6 7.4-4.4M4.6-11.4L3.2-12.2M4.6-10.4L3-10.2M3-2.4Q5-.9 7.4-1.4M7.6-18.6Q9-18.9 10.4-18.4", dark, 0.7)


static func _paint_side_hair(brush: SideBrush, s: SideSubject, hair: String) -> void:
	_fill(brush, hair, s.colors[SidePalette.HAIR])
	if s.is_plain:
		return
	var shade := s.colors[SidePalette.HAIR_LIGHT]
	var man := _is_man(s)
	brush.canvas.push_clip(SideOutline.read_shape(hair))
	_fill(brush, "M-13-16Q-9-9-4.6-7L-5-2L-13-2Z" if man else "M-13.4-17Q-9-8-4-6.6L-5-1L-13-1Z", shade)
	if not man:
		_streak(brush, "M7.4-18.6Q1-20.6-5-16Q-9-12-10.6-8M3-24Q-5-23-9.6-14", shade, 0.8)
	elif not _has_ring(s):
		_streak(brush, "M-1-15Q-4-20-4.6-24M-5-11Q-9-17-6-24", shade, 0.8)
	brush.canvas.pop_clip(1)


static func _paint_ear(brush: SideBrush, s: SideSubject) -> void:
	if s.is_plain:
		return
	var dark := s.colors[SidePalette.SKIN_DARK]
	var ear := SideBrush.ellipse(Vector2(-2.6, -9.2), Vector2(2.1, 3.1), 0.15)
	_streak(brush, "M-2.5-6.1Q-4.5-6.7-4.7-9.5Q-4.5-12-2.4-12.3", SideBrush.INK, 1.8)
	brush.fill(ear, s.colors[SidePalette.SKIN])
	_streak(brush, "M-3.6-10.8Q-2-10.6-2.8-8.2M-1.2-11.6Q-.2-9-1.8-6.4", dark, 0.7)
	if not _is_man(s):
		brush.draw(SideBrush.dot(Vector2(-2.2, -5.4), 0.9), s.colors[SidePalette.RIBBON], 1.4)


# Line first, fill after, so ear and head are one; where they join there is
# only shade.
static func _paint_ears(brush: SideBrush, s: SideSubject) -> void:
	var ears: Array[PackedVector2Array] = []
	for side: float in [-1.0, 1.0]:
		ears.append(SideBrush.ellipse(Vector2(11.4 * side, -9.8), Vector2(2.0, 3.2), side * 0.12))
		brush.ink(ears[-1], _LINE)
	_ink(brush, _DOME_FULL)
	_fill(brush, _DOME_FULL, s.colors[SidePalette.SKIN])
	for ear: PackedVector2Array in ears:
		brush.fill(ear, s.colors[SidePalette.SKIN])
		if not s.is_plain:
			brush.canvas.push_clip(ear)
			_streak(brush, _DOME_FULL, Color(s.colors[SidePalette.SKIN_DARK], 0.8 if ear == ears[0] else 0.45), 1.1)
			brush.canvas.pop_clip(1)


static func _paint_front(brush: SideBrush, s: SideSubject) -> void:
	var man := _is_man(s)
	var face := _FRONT_MAN if man else _FRONT_WOMAN
	_paint_topknot(brush, s)
	if _is_veiled(s):
		_fill(brush, _DOME_FULL, s.colors[SidePalette.SKIN])
	else:
		_paint_ears(brush, s)
	_ink(brush, face)
	if not man and not _is_veiled(s):
		_ink(brush, _FULL_HAIR[1])
	_fill(brush, _DOME_FULL, s.colors[SidePalette.SKIN])
	_fill(brush, face, s.colors[SidePalette.SKIN])
	if not s.is_plain:
		_paint_front_face(brush, s, face)
	if not _is_veiled(s):
		_fill(brush, _get_hair(s)[1], s.colors[SidePalette.HAIR])
		if not s.is_plain and not _has_ring(s):
			var hair := SideOutline.read_shape(_get_hair(s)[1])
			brush.canvas.push_clip(hair)
			_fill(brush, "M-13-26L-9.4-20Q-10.6-12-9.8-6L-13-6Z", Color(s.colors[SidePalette.HAIR_LIGHT], 0.8))
			if not man:
				_streak(brush, "M-1-24Q-6-20-10.4-15M1-24Q6-20 10.4-15", s.colors[SidePalette.HAIR_LIGHT], 0.8)
			brush.canvas.pop_clip(1)
	_paint_hat(brush, s)


static func _paint_front_face(brush: SideBrush, s: SideSubject, face: String) -> void:
	var man := _is_man(s)
	var dark := s.colors[SidePalette.SKIN_DARK]
	brush.canvas.push_clip(SideOutline.read_shape(face))
	_fill(brush, "M-12-10Q-7-8-5 1L-12 2Z" if man else "M-12.6-9Q-8.4-7-7 1L-13 2Z", Color(dark, 0.55))
	brush.canvas.pop_clip(1)
	for side: float in [-1.0, 1.0]:
		SideElderFace.paint_cheek(brush, s, 6.8 * side, 1.9 if man else 2.4)
	_streak(brush, "M-3-9Q-4.6-7.4-4.8-5M3-9Q4.6-7.4 4.8-5M-8.4-11.6L-9.6-12.2M-8.4-10.6L-9.7-10.4M8.4-11.6L9.6-12.2M8.4-10.6L9.7-10.4", dark, 0.7)
	if man:
		_streak(brush, "M-4.6-19Q0-20 4.6-19M-3.6-21.2Q0-22 3.6-21.2", dark, 0.7)
	SideElderFace.paint_front_eyes(brush, s)
	if not s.look.has_beard:
		SideElderFace.paint_mouth(brush, s, 0.0, 1.0)
	_streak(brush, "M-1.7-7.9Q0-6.7 1.7-7.9", dark, 0.95)


static func _paint_back(brush: SideBrush, s: SideSubject) -> void:
	_paint_topknot(brush, s)
	_paint_ears(brush, s)
	if not _is_veiled(s):
		var path := _get_hair(s)[2]
		var hair := SideOutline.read_shape(path)
		brush.add(hair, s.colors[SidePalette.HAIR])
		brush.shade_area(SideOutline.read_shape("M-13-20Q-10-8-3-4Q3-1.4 9-2L8 3L-13 3Z"), s.colors[SidePalette.HAIR_LIGHT])
		brush.flush(_LINE)
		_streak(brush, "M-3-16Q-7-12-3-6M3-16Q7-12 3-6M-9-14Q-9.4-10-7-6M9-14Q9.4-10 7-6" if _has_ring(s) else "M-3-24Q-7-14-3-6M3-24Q7-14 3-6M-8-20Q-10-12-7-6M8-20Q10-12 7-6", s.colors[SidePalette.HAIR_LIGHT], 0.8)
		if not _is_man(s):
			_paint_knot(brush, s, Vector2(0.0, -7.4), Vector2(5.6, 5.0))
	_paint_hat(brush, s)
