class_name SideChildHead
extends RefCounted
## A child's head: high round forehead, plump cheeks, big eyes set low, and
## hair in two buns, to the chin, in a tuft on a shaved head, or shaved.
## Outlines are drawn around the neck's top, looking right.

const FACE := "M9-20Q12.7-16.6 12.2-12.4Q11.9-10.4 12.4-9.2Q13-8.2 14-7.5Q14.4-6.5 13.2-6.1Q12.5-5.8 12.6-5Q12.6-4.2 12.3-3.6Q12.4-.9 9.4-.5Q5.2 .3 1-1.2Q-4.4-3.2-5.4-9L-4-21Z"
const _SCALP := "M11.8-14.4Q13.4-20.4 8.8-24.2Q4-27.4-2-26.8Q-10.4-25.8-12.8-18Q-14.4-10.8-11-5.4Q-9.2-2.6-5.4-2.6Q-3.8-5-4-9L-1.5-9.4Q-.5-11-.4-13.2Q2-12.4 4-14.2Q6.4-12.6 8.4-14Q10-13 11.8-14.4Z"
const FACE_FRONT := "M-11-19Q-13-8-9.4-4Q-5-.2 0-.2Q5-.2 9.4-4Q13-8 11-19Z"
const _HAIR_FRONT := "M0-26.8Q-11.6-26.6-12.8-15.6Q-13.4-9.6-11-4.8Q-9.6-8.6-9.8-13.6Q-7-12.2-5-14.2Q-2.6-12.4 0-14Q2.6-12.4 5-14.2Q7-12.2 9.8-13.6Q9.6-8.6 11-4.8Q13.4-9.6 12.8-15.6Q11.6-26.6 0-26.8Z"
const _BACK := "M0-26.8Q-11.8-26.6-12.9-15.6Q-13.6-7.6-8.6-3.4Q-4.6-1 0-1.4Q4.6-1 8.6-3.4Q13.6-7.6 12.9-15.6Q11.8-26.6 0-26.8Z"
## What a child wears for a cut that is not its own.
const _LIKE: Dictionary[SideLook.Hair, SideLook.Hair] = {
	SideLook.Hair.LONG: SideLook.Hair.BUNS, SideLook.Hair.BUN: SideLook.Hair.BUNS, SideLook.Hair.CROPPED: SideLook.Hair.TUFT, SideLook.Hair.TOPKNOT: SideLook.Hair.TUFT,
}
## As thick on the head as elsewhere.
const _LINE: float = SideChildDress.LINE / SideChild.HEAD_SIZE
const _EAR := Vector2(-2.7, -7.4)
const _EAR_SIZE := Vector2(1.7, 2.1)
const _POLLEN := Color("ffe28a")


static func get_cut(hair: SideLook.Hair) -> SideLook.Hair:
	return _LIKE.get(hair, hair)


static func paint(brush: SideBrush, s: SideSubject) -> void:
	var turn := s.frame.head_turn if s.is_side else s.frame.head_facing
	var place := Transform2D(0.0, Vector2(s.frame.face, 1.0), 0.0, s.at[SideRig.NECK]) * Transform2D(turn, Vector2.ZERO) * Transform2D(0.0, Vector2.ONE * SideChild.HEAD_SIZE, 0.0, Vector2(0.0, 1.0))
	brush.canvas.transform = brush.place * place
	if s.is_side:
		_paint_profile(brush, s)
	elif s.is_back:
		_paint_back(brush, s)
	else:
		_paint_front(brush, s)
	brush.canvas.transform = brush.place


## A bun's ribbon; painted before or after the head by the outfit.
static func paint_ribbon(brush: SideBrush, s: SideSubject, strand: int) -> void:
	if get_cut(s.look.hair) != SideLook.Hair.BUNS:
		return
	var width := func(t: float) -> float: return 0.6 + 0.8 * t
	brush.draw(SideBrush.band(s.strands[strand], width, width).get_outline(), s.colors[SidePalette.RIBBON], SideChildDress.LINE)


## The hair that falls on the neck.
static func paint_nape(brush: SideBrush, s: SideSubject) -> void:
	var cut := get_cut(s.look.hair)
	if cut != SideLook.Hair.BUNS and cut != SideLook.Hair.SHORT:
		return
	var strand := s.strands[SideStrands.HAIR]
	var hair := s.colors[SidePalette.HAIR]
	if cut == SideLook.Hair.BUNS:
		brush.draw(SideBrush.band(strand, func(t: float) -> float: return 2.8 * (1.0 - t * t) + 0.1, func(t: float) -> float: return 2.5 * (1.0 - t * t) + 0.1).get_outline(), hair, SideChildDress.LINE)
	elif s.is_side:
		var width := func(t: float) -> float: return 4.9 - 0.9 * t
		brush.draw(SideBrush.band(SideBrush.shifted(strand, Vector2(2.6 * s.frame.face, -0.8)), width, width).get_outline(), hair, SideChildDress.LINE)
	else:
		var middle := s.at[SideRig.NECK] - Vector2(0.0, 3.0)
		brush.draw(SideBrush.limb(middle - Vector2(5.6, 0.0), middle + Vector2(5.6, 0.0), 3.8, 3.8), hair, SideChildDress.LINE)


static func _is_shaved(s: SideSubject) -> bool:
	return get_cut(s.look.hair) in [SideLook.Hair.TUFT, SideLook.Hair.SHAVED]


static func _fill(brush: SideBrush, path: String, color: Color) -> void:
	brush.fill(SideOutline.read_shape(path), color)


static func _ink(brush: SideBrush, path: String, width: float = _LINE) -> void:
	brush.ink(SideOutline.read_shape(path), width)


static func _streak(brush: SideBrush, path: String, color: Color, width: float) -> void:
	for part: PackedVector2Array in SideOutline.read(path):
		brush.trim(part, color, width)


static func _paint_profile(brush: SideBrush, s: SideSubject) -> void:
	_paint_bun(brush, s, Vector2(4.4, -28.0), 4.3, Vector2(2.8, -25.0))
	_ink(brush, FACE)
	_ink(brush, _SCALP)
	_fill(brush, FACE, s.colors[SidePalette.SKIN])
	if not s.is_plain:
		_shade_profile(brush, s)
		SideChildFace.paint_profile(brush, s)
	_fill(brush, _SCALP, s.colors[SidePalette.SKIN if _is_shaved(s) else SidePalette.HAIR])
	_paint_ear(brush, s)
	if not _is_shaved(s):
		_streak(brush, "M-7.6-20.6Q-3.6-24.4 2-23.6", s.colors[SidePalette.HAIR_LIGHT], 1.3)
		_streak(brush, "M4.6-22.8Q7.6-21.6 8.8-19.2M-9.8-9Q-10.6-12-9.8-15", s.colors[SidePalette.HAIR_LIGHT], 0.9)
	_paint_bun(brush, s, Vector2(-7.4, -28.0), 5.0, Vector2(-6.2, -24.2))
	_paint_tuft(brush, s)
	_paint_flower(brush, s, Vector2(-2.0, -21.0))


static func _shade_profile(brush: SideBrush, s: SideSubject) -> void:
	brush.canvas.push_clip(SideOutline.read_shape(FACE))
	if not _is_shaved(s):
		_fill(brush, "M-6-22L12.6-22L12.4-14.4Q6-11.4-.4-12.6L-1-5Z", s.colors[SidePalette.SKIN_DARK])
	_fill(brush, "M-4-5Q3 .7 12-.9L12 3L-6 3Z", s.colors[SidePalette.SKIN_DARK])
	_fill(brush, "M-.2-12.4Q6-11.4 13-13.6L15-7Q13.6-3 9.6-2.4Q4.4-.6-.6-4.4Z", s.colors[SidePalette.SKIN])
	brush.canvas.pop_clip(1)


# The rim has a line; where it grows out of the head it has only shade.
static func _paint_ear(brush: SideBrush, s: SideSubject) -> void:
	if s.is_plain:
		return
	brush.trim(_get_rim(1.6, 4.4), SidePalette.INK, 1.7)
	brush.trim(_get_rim(1.25, 4.75), SidePalette.INK, 1.0)
	var ear := SideBrush.ellipse(_EAR, _EAR_SIZE, 0.2)
	brush.fill(ear, s.colors[SidePalette.SKIN])
	brush.canvas.push_clip(ear)
	brush.trim(_get_rim(-1.3, 1.3), s.colors[SidePalette.SKIN_DARK], 0.9)
	brush.canvas.pop_clip(1)
	_streak(brush, "M-3.4-8.2Q-2.4-7.8-3-6.7", s.colors[SidePalette.SKIN_DARK], 0.6)


static func _get_rim(from: float, to: float) -> PackedVector2Array:
	const STEPS: int = 10
	var out := PackedVector2Array()
	for index: int in STEPS + 1:
		var angle := lerpf(from, to, float(index) / STEPS)
		out.append(_EAR + (Vector2(cos(angle), sin(angle)) * _EAR_SIZE).rotated(0.2))
	return out


static func _paint_front(brush: SideBrush, s: SideSubject) -> void:
	_paint_buns(brush, s)
	_ink(brush, FACE_FRONT)
	if _is_shaved(s):
		_ink(brush, _BACK)
		_paint_ears(brush, s, Vector2(11.9, -8.0))
	else:
		_ink(brush, _HAIR_FRONT)
	_fill(brush, FACE_FRONT, s.colors[SidePalette.SKIN])
	if not s.is_plain:
		SideChildFace.paint_front(brush, s)
	if not _is_shaved(s):
		_fill(brush, _HAIR_FRONT, s.colors[SidePalette.HAIR])
		_streak(brush, "M-8-20.4Q-5-23.8 0-23.6M4-23Q7.4-21.6 8.8-18.6", s.colors[SidePalette.HAIR_LIGHT], 1.2)
	_paint_tuft(brush, s)
	_paint_flower(brush, s, Vector2(-8.4, -19.0))


static func _paint_back(brush: SideBrush, s: SideSubject) -> void:
	_paint_buns(brush, s)
	_ink(brush, _BACK)
	if _is_shaved(s):
		_paint_ears(brush, s, Vector2(12.2, -8.6))
		brush.canvas.push_clip(SideOutline.read_shape(_BACK))
		_fill(brush, "M-14-20Q-11.6-8-6-4.6Q0-2.4 10-2.4L10 2L-14 2Z", s.colors[SidePalette.SKIN_DARK])
		brush.canvas.pop_clip(1)
		_paint_tuft(brush, s)
		return
	_fill(brush, _BACK, s.colors[SidePalette.HAIR])
	if get_cut(s.look.hair) == SideLook.Hair.BUNS:
		_streak(brush, "M0-26Q.8-16 0-6", s.colors[SidePalette.HAIR_LIGHT], 0.8)
	_streak(brush, "M-8.6-19.4Q-6-22.8-3-23.2M8.6-19.4Q6-22.8 3-23.2M-7-8Q-6-6-3.4-5M7-8Q6-6 3.4-5", s.colors[SidePalette.HAIR_LIGHT], 1.0)


# Both ears and the head melt into one skin.
static func _paint_ears(brush: SideBrush, s: SideSubject, at: Vector2) -> void:
	const SIZE := Vector2(1.9, 2.4)
	var ears: Array[PackedVector2Array] = [SideBrush.ellipse(Vector2(-at.x, at.y), SIZE), SideBrush.ellipse(at, SIZE)]
	for ear: PackedVector2Array in ears:
		brush.ink(ear, _LINE)
	_fill(brush, _BACK, s.colors[SidePalette.SKIN])
	var edge := SideOutline.read_shape(_BACK)
	for index: int in 2:
		brush.fill(ears[index], s.colors[SidePalette.SKIN])
		brush.canvas.push_clip(ears[index])
		brush.trim(edge, Color(s.colors[SidePalette.SKIN_DARK], 0.45 if index == 1 else 0.8), 1.1)
		brush.canvas.pop_clip(1)


static func _paint_buns(brush: SideBrush, s: SideSubject) -> void:
	for side: float in [-1.0, 1.0]:
		_paint_bun(brush, s, Vector2(9.4 * side, -27.6), 4.8, Vector2(7.6 * side, -24.0))


static func _paint_bun(brush: SideBrush, s: SideSubject, at: Vector2, radius: float, tie: Vector2) -> void:
	if get_cut(s.look.hair) != SideLook.Hair.BUNS:
		return
	brush.draw(SideBrush.ellipse(at, Vector2(radius, radius * 0.92), 0.3, 30), s.colors[SidePalette.HAIR], _LINE)
	brush.trim(SideBrush.curve(PackedVector2Array([at + Vector2(-0.5, -0.1) * radius, at + Vector2(-0.05, -0.5) * radius, at + Vector2(0.5, -0.4) * radius])), s.colors[SidePalette.HAIR_LIGHT], 0.9)
	brush.draw(SideBrush.ellipse(tie, Vector2(radius * 0.62, 1.5), (tie - at).angle() + PI / 2.0), s.colors[SidePalette.RIBBON], 1.8)


# A shaved head with a lock over the brow and one tied up on top.
static func _paint_tuft(brush: SideBrush, s: SideSubject) -> void:
	if get_cut(s.look.hair) != SideLook.Hair.TUFT:
		return
	var top := "M-4.4-25.4Q-6-31-10.4-33.4Q-5.6-33.6-3.6-31.6Q-3-35.4 .4-36.6Q-.6-33 .6-31.4Q3.4-32.6 5.6-31.6Q1.4-29.8 .8-25.6Z" if s.is_side else "M-2.6-25.6Q-4-31-7.6-33.2Q-3-33.4-1.6-31.4Q-1-35.4 1.6-36.8Q1-33 2-31.4Q4.6-32.8 7.2-32Q3-30 2.6-25.6Z"
	brush.draw(SideOutline.read_shape(top), s.colors[SidePalette.HAIR], _LINE)
	brush.draw(SideBrush.ellipse(Vector2(-1.8 if s.is_side else 0.0, -26.4), Vector2(3.0, 1.4)), s.colors[SidePalette.RIBBON], 1.8)
	if s.is_back:
		return
	var lock := "M12.2-18Q13-15.6 10.8-14.9Q5.6-13.6 4.4-17Q4.6-21.6 9-23.6Q11.4-21.4 12.2-18Z" if s.is_side else "M0-25Q-6.6-21-5-14.8Q-2.6-12.2 0-13.2Q2.6-12.2 5-14.8Q6.6-21 0-25Z"
	brush.draw(SideOutline.read_shape(lock), s.colors[SidePalette.HAIR], 1.8)
	_streak(brush, "M7-20.6Q8.4-22 9.8-20.8" if s.is_side else "M-2.6-21.4Q0-23 2.4-21.6", s.colors[SidePalette.HAIR_LIGHT], 0.9)


static func _paint_flower(brush: SideBrush, s: SideSubject, at: Vector2) -> void:
	const PETALS: int = 5
	if not s.look.has_flower or get_cut(s.look.hair) != SideLook.Hair.SHORT:
		return
	for index: int in PETALS:
		brush.add(SideBrush.dot(at + Vector2.from_angle(TAU * index / PETALS) * 1.9, 1.5), s.colors[SidePalette.RIBBON])
	brush.flush(1.4)
	brush.fill(SideBrush.dot(at, 1.2), _POLLEN)
