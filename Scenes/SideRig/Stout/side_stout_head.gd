class_name SideStoutHead
extends RefCounted
## A round head with full cheeks, a double chin and a fold at the nape.
## Outlines are drawn round the neck's top, looking right, as in
## SideManHead; SideStoutFace adds what the face shows, SideStoutHat what is
## worn on it.

const _FACE := "M8.4-20Q10.6-16.6 10.3-13.6Q14-13 14-10.2Q13.8-8.2 11.6-8Q12.4-6.4 11.7-4.6Q12-1.8 9.4-.7Q8 2.6 2.6 2.8Q-5.6 3-9 .2Q-11.4-3.6-10.6-8.4L-8-21Z"
const _FACE_FRONT := "M-9.8-20Q-11.4-14-11.8-10Q-13.8-4.4-10.2-.6Q-6 3 0 3Q6 3 10.2-.6Q13.8-4.4 11.8-10Q11.4-14 9.8-20Z"
const _HAIR := "M9.6-18.6Q9.4-24.6 0-25.6Q-10.6-25.4-12-15Q-12.6-8.4-10.4-4.6Q-8.2-4.2-7.2-6.4L-7-12Q-5.4-14.4-4-12.6L-3.4-9.4Q-2-10-1.8-13.4Q3-17.4 9.6-18.6Z"
const _HAIR_FRONT := "M0-25.6Q-10.6-25.4-11.6-15.4L-12-10.6Q-10.4-10.4-9.8-13.4Q-9.2-19 0-19.4Q9.2-19 9.8-13.4Q10.4-10.4 12-10.6L11.6-15.4Q10.6-25.4 0-25.6Z"
const _HEAD_BACK := "M0-25.6Q-10.8-25.4-11.8-15Q-13-7.4-10.4-3Q-6 1.6 0 1.4Q6 1.6 10.4-3Q13-7.4 11.8-15Q10.8-25.4 0-25.6Z"
const _NAPE := "M-14-7Q-9-3.8 0-3.8Q9-3.8 14-7L14 4L-14 4Z"
const _BARE_CROWN := "M9-17Q9.6-25-1-25.4Q-11.6-25-11.6-13L-9-4L6-12Z"
const _LINE: float = SideBrush.LINE * 1.9
## The incense marks of a monk.
const _MARKS: Array[Vector2] = [Vector2(4.0, -22.6), Vector2(6.4, -21.0), Vector2(2.0, -20.8), Vector2(4.6, -19.2)]
const _MARKS_FRONT: Array[Vector2] = [Vector2(-2.4, -21.6), Vector2(0.0, -21.6), Vector2(2.4, -21.6), Vector2(-2.4, -19.6), Vector2(0.0, -19.6), Vector2(2.4, -19.6)]
const _EAR := Vector2(-4.8, -10.0)


static func paint(brush: SideBrush, s: SideSubject) -> void:
	const SIZE: float = 1.04
	const NOD: float = 5.0
	var turn := s.frame.head_turn if s.is_side else s.frame.head_facing
	var nod := 0.0 if s.is_side else sin(s.frame.head_turn - s.frame.rotation) * NOD * s.frame.sine
	var place := Transform2D(0.0, Vector2(s.frame.face, 1.0), 0.0, s.at[SideRig.NECK] + Vector2(0.0, nod)) * Transform2D(turn, Vector2.ZERO) * Transform2D(0.0, Vector2(SIZE, SIZE), 0.0, Vector2(1.2, 0.0))
	brush.canvas.transform = brush.place * place
	if s.is_side:
		_paint_profile(brush, s)
	elif s.is_back:
		_paint_back(brush, s)
	else:
		_paint_front(brush, s)
	SideStoutHat.paint(brush, s)
	brush.canvas.transform = brush.place


static func _is_shaved(s: SideSubject) -> bool:
	return s.look.hair == SideLook.Hair.SHAVED


static func _fill(brush: SideBrush, path: String, color: Color) -> void:
	brush.fill(SideOutline.read_shape(path), color)


static func _ink(brush: SideBrush, path: String) -> void:
	brush.ink(SideOutline.read_shape(path), _LINE)


static func _streak(brush: SideBrush, path: String, color: Color, width: float) -> void:
	for part: PackedVector2Array in SideOutline.read(path):
		brush.trim(part, color, width)


# All of it up in a knot, unless it is cropped or shaved.
static func _paint_knot(brush: SideBrush, s: SideSubject) -> void:
	if _is_shaved(s) or s.look.hair == SideLook.Hair.CROPPED or s.look.hat == SideLook.Hat.RICH_CAP:
		return
	var x := -4.4 if s.is_side else 0.0
	brush.draw(SideBrush.ellipse(Vector2(x, -27.6), Vector2(4.4, 3.9)), s.colors[SidePalette.HAIR], _LINE)
	brush.trim(SideBrush.curve(PackedVector2Array([Vector2(x - 2.0, -29.0), Vector2(x + 0.2, -29.7), Vector2(x + 2.4, -29.0)])), s.colors[SidePalette.HAIR_LIGHT], 1.0)
	brush.draw(SideBrush.ellipse(Vector2(x, -24.6), Vector2(3.4, 1.3)), s.colors[SidePalette.RIBBON], _LINE)


static func _paint_profile(brush: SideBrush, s: SideSubject) -> void:
	var skin := s.colors[SidePalette.SKIN]
	var crown := _BARE_CROWN if _is_shaved(s) else _HAIR
	_paint_knot(brush, s)
	_ink(brush, _FACE)
	_ink(brush, crown)
	if _is_shaved(s):
		_fill(brush, crown, skin)
	_fill(brush, _FACE, skin)
	if not s.is_plain:
		_shade_profile(brush, s)
		SideStoutFace.paint_profile(brush, s)
	if _is_shaved(s):
		_paint_shine(brush, s, "M-6-22Q-2-24.2 3-23.2", _MARKS)
	else:
		_fill(brush, _HAIR, s.colors[SidePalette.HAIR])
		_streak(brush, "M-10-8Q-11-11-10.4-13.4", s.colors[SidePalette.HAIR_LIGHT], 0.9)
	_paint_ear(brush, s)


static func _shade_profile(brush: SideBrush, s: SideSubject) -> void:
	var dark := s.colors[SidePalette.SKIN_DARK]
	brush.canvas.push_clip(SideOutline.read_shape(_FACE))
	_fill(brush, "M-12-3Q-6-1.6 2-1Q8-.4 12-2.4L10 5L-12 5Z", dark)
	if not _is_shaved(s):
		_fill(brush, "M-4-22L12-22L11-16.6Q3-15.4-1.4-13L-3-9Z", dark)
	SideStoutFace.paint_cheek(brush, s, Vector2(4.4, -7.0), 2.8)
	brush.canvas.pop_clip(1)
	_streak(brush, "M9.8-1.5Q7 .3 3 .1", dark, 1.0)
	_streak(brush, "M-10-1.6Q-7.6-2.8-6-1.8", dark, 1.0)
	_streak(brush, "M11.6-8.2Q10.2-8 10.2-9.4", dark, 0.9)


static func _paint_shine(brush: SideBrush, s: SideSubject, path: String, marks: Array[Vector2]) -> void:
	if s.is_plain:
		return
	_streak(brush, path, s.colors[SidePalette.SKIN_LIGHT], 1.4)
	for mark: Vector2 in marks:
		brush.fill(SideBrush.dot(mark, 0.5), s.colors[SidePalette.SKIN_DARK])


# Only the rim behind has a line; the cheek runs into the ear.
static func _paint_ear(brush: SideBrush, s: SideSubject) -> void:
	if s.is_plain:
		return
	var dark := s.colors[SidePalette.SKIN_DARK]
	var ear := SideBrush.ellipse(_EAR, Vector2(2.0, 2.9), 0.15)
	_streak(brush, "M-5.2-12.8Q-7.2-11.8-6.9-9.6Q-6.6-7.4-5.2-7.1", SideBrush.INK, 1.8)
	brush.fill(ear, s.colors[SidePalette.SKIN])
	brush.canvas.push_clip(ear)
	_streak(brush, "M-4.4-13Q-2.6-11.4-2.9-9.4Q-3.2-7.6-4.8-7", dark, 1.0)
	brush.canvas.pop_clip(1)
	_streak(brush, "M-5.6-11.2Q-4.2-10.8-5-9", dark, 0.8)


# Ears seen past the face: a line round the outside, a soft shade where
# they join `head`.
static func _paint_ears(brush: SideBrush, s: SideSubject, head: String) -> void:
	for way: float in [-1.0, 1.0]:
		var ear := SideBrush.ellipse(Vector2(12.0 * way, -10.6), Vector2(2.1, 3.0))
		brush.fill(ear, s.colors[SidePalette.SKIN])
		brush.canvas.push_clip(ear)
		brush.trim(SideOutline.read_shape(head), Color(s.colors[SidePalette.SKIN_DARK], 0.75 if way < 0.0 else 0.4), 1.8)
		brush.canvas.pop_clip(1)


static func _ink_ears(brush: SideBrush) -> void:
	for way: float in [-1.0, 1.0]:
		brush.ink(SideBrush.ellipse(Vector2(12.0 * way, -10.6), Vector2(2.1, 3.0)), _LINE)


static func _paint_front(brush: SideBrush, s: SideSubject) -> void:
	var skin := s.colors[SidePalette.SKIN]
	var crown := _HEAD_BACK if _is_shaved(s) else _HAIR_FRONT
	_paint_knot(brush, s)
	_ink_ears(brush)
	_ink(brush, _FACE_FRONT)
	_ink(brush, crown)
	if _is_shaved(s):
		_fill(brush, crown, skin)
	_fill(brush, _FACE_FRONT, skin)
	_paint_ears(brush, s, _FACE_FRONT)
	if not s.is_plain:
		_shade_front(brush, s)
		SideStoutFace.paint_front(brush, s)
	if _is_shaved(s):
		_paint_shine(brush, s, "M-6-21.4Q0-24.4 6-21.8", _MARKS_FRONT)
	else:
		_fill(brush, _HAIR_FRONT, s.colors[SidePalette.HAIR])


static func _shade_front(brush: SideBrush, s: SideSubject) -> void:
	var dark := s.colors[SidePalette.SKIN_DARK]
	brush.canvas.push_clip(SideOutline.read_shape(_FACE_FRONT))
	_fill(brush, "M-15-2Q-8-.2 0-.2Q8-.2 15-2L12 5L-12 5Z", dark)
	_fill(brush, "M-14-14Q-10.4-9-11.4-4L-8 3L-16 3Z", dark)
	if not _is_shaved(s):
		_fill(brush, "M-12-22L12-22L11-15.8Q8-18.6 0-18.6Q-8-18.6-11-15.8Z", dark)
	for way: float in [-1.0, 1.0]:
		SideStoutFace.paint_cheek(brush, s, Vector2(7.6 * way, -7.0), 2.7)
	brush.canvas.pop_clip(1)
	_streak(brush, "M-5.4-1.2Q0 1 5.4-1.2", dark, 1.0)


static func _paint_back(brush: SideBrush, s: SideSubject) -> void:
	var dark := s.colors[SidePalette.SKIN_DARK]
	_paint_knot(brush, s)
	_ink_ears(brush)
	_ink(brush, _HEAD_BACK)
	_fill(brush, _HEAD_BACK, s.colors[SidePalette.SKIN if _is_shaved(s) else SidePalette.HAIR])
	_paint_ears(brush, s, _HEAD_BACK)
	if s.is_plain:
		return
	brush.canvas.push_clip(SideOutline.read_shape(_HEAD_BACK))
	if _is_shaved(s):
		_fill(brush, "M-14-26L-8-26Q-10-12-7-4L0 3L-14 3Z", dark)
	else:
		_fill(brush, _NAPE, s.colors[SidePalette.SKIN])
		_fill(brush, "M-14-7Q-9-4-6-3.8L-6 4L-14 4Z", dark)
	_streak(brush, "M-7-1.6Q0 .2 7-1.6", dark, 1.1)
	brush.canvas.pop_clip(1)
	if not _is_shaved(s):
		_streak(brush, "M-8-10Q-7-7.4-4-6.4M8-10Q7-7.4 4-6.4", s.colors[SidePalette.HAIR_LIGHT], 1.0)
