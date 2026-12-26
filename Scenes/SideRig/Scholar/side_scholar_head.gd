class_name SideScholarHead
extends RefCounted
## A slender man's head: long oval face, thin chin, hair pinned in a
## topknot, half up or in a high tail, or under a scholar's cap or turban.
## Outlines are drawn around the neck's top, looking right, as in
## SideHeadPainter; SideScholarFace adds what the face shows.

const _FACE := "M7.8-19Q10-15 9.5-11.4Q8.9-9.6 9.4-8.6L11.8-5.7Q11.8-4.9 10.1-4.6Q10.7-3.8 10-3.1Q10.4-2.4 9.6-1.9Q10.1-.3 8.5 .7Q7.1 1.7 4.9 1.1Q.8 .1-3.2-3.2Q-7.6-5.4-8.8-10L-8-19Z"
const _FACE_FRONT := "M-9.2-18Q-9.8-9.4-8-5.6Q-4.4 1.2 0 1.4Q4.4 1.2 8-5.6Q9.8-9.4 9.2-18Z"
const _HAIR := "M9.2-15.2Q9.8-20.4 4.4-22.8Q-2.6-25-8-21.4Q-12-17.6-11-11.6Q-10.4-7.6-7.6-5.2L-5.9-6.2Q-6-9.4-4.6-11.2L-1.9-11.8Q-1.8-8.6-1-6.8Q.3-10 .7-13.4Q4.6-16.6 9.2-15.2Z"
const _HAIR_FRONT := "M0-24.4Q-11.4-24-10.6-13Q-10.4-9.4-9-7.6Q-8.6-11.4-7.6-13.8Q-4-17 0-16.2Q4-17 7.6-13.8Q8.6-11.4 9-7.6Q10.4-9.4 10.6-13Q11.4-24 0-24.4Z"
const _HAIR_BACK := "M0-24.4Q-11.4-24-10.7-13Q-10.2-6.8-6.4-3.9Q-3-2.4 0-3Q3-2.4 6.4-3.9Q10.2-6.8 10.7-13Q11.4-24 0-24.4Z"
const _FORELOCK := "M3.4-20.4Q9.6-19.6 9.9-11.6Q8.6-13.8 6.8-15.4Q7-13.4 6.4-11.8Q4.4-15.6 3.4-20.4Z"
const _FORELOCK_FRONT := "M-1-20.6Q5.6-19.6 5.8-10.8Q4-14 1.8-15.2Q1.6-13.6 .6-12.4Q-1-16-1-20.6Z"
const _BEARD := "M9.8-2.4Q10.4 5 7.4 9.6Q5.6 5.4 4.8 1Q7.6 1.4 9.8-2.4Z"
const _BEARD_FRONT := "M-4.6-.6Q0 2.4 4.6-.6Q3 7.4 0 9.6Q-3 7.4-4.6-.6Z"
## By hat: outline, fold, shine and shade from the side, then turned.
const _HATS: Dictionary[SideLook.Hat, Array] = {
	SideLook.Hat.CAP: [
		"M9.7-16.4Q.4-20.8-10.9-13.8Q-12.4-19-12.2-25.4Q-10-28.4-3-28.6Q5-28.8 8.6-26.2Q10.2-21.4 9.7-16.4Z", "M9.6-20.4Q0-24.8-11.6-18.2", "M2-26.6Q5.6-26.4 7-24.8", "M-13-10L-13-32L-5.4-32Q-8-24-6.4-14Z",
		"M-10.8-15.2Q0-19.6 10.8-15.2Q11.6-21 9.8-26.2Q0-30-9.8-26.2Q-11.6-21-10.8-15.2Z", "M-11-19.4Q0-23.8 11-19.4", "M3-27Q6.4-26.6 7.8-25.2", "M-12-13L-12-33L-5.6-33Q-8-24-6.6-15Z"],
	SideLook.Hat.TURBAN: [
		"M10.2-15.4Q.6-19.4-10.4-11.8Q-12.4-15.4-11.4-18.6Q-2-26.4 9.4-22Q11.4-18.8 10.2-15.4Z", "M10.6-18Q0-22.6-11.4-14.6M10.2-20.2Q0-24.6-11.4-17", "M4-22Q7-21.6 8.6-20.6", "M-13-8L-13-24L-6-24Q-8-18-6.6-12Z",
		"M-10.8-14.4Q0-19 10.8-14.4Q12.4-17.6 10.8-20.4Q0-25.6-10.8-20.4Q-12.4-17.6-10.8-14.4Z", "M-11.4-16.4Q-4-19.4 2-20.8M11.4-16.4Q4-19.4-2-20.8M-11-18.6Q-5-21-1-22.4M11-18.6Q5-21 1-22.4", "M4-22.6Q7-22 8.6-21", "M-13-11L-13-25L-6.4-25Q-8.4-19-7-14Z"],
}
const _LINE: float = SideBrush.LINE * 2.0
## The tail of hair is tied this much above the cap's knot.
const _TAIL_ABOVE: float = 4.4


static func paint(brush: SideBrush, s: SideSubject) -> void:
	const SIZE: float = 0.84
	var turn := s.frame.head_turn if s.is_side else s.frame.head_facing
	var middle := Vector2(0.6 if s.is_side else 0.0, -3.6)
	var place := Transform2D(0.0, Vector2(s.frame.face, 1.0), 0.0, s.at[SideRig.NECK]) * Transform2D(turn, Vector2.ZERO) * Transform2D(0.0, Vector2(SIZE, SIZE), 0.0, middle)
	brush.canvas.transform = brush.place * place
	_paint_knot(brush, s)
	if s.is_side:
		_paint_profile(brush, s)
	elif s.is_back:
		_paint_back(brush, s)
	else:
		_paint_front(brush, s)
	_paint_hat(brush, s)
	if s.look.has_headband:
		_paint_headband(brush, s)
	brush.canvas.transform = brush.place


## Hair that hangs, with the ribbon behind it.
static func paint_loose_hair(brush: SideBrush, s: SideSubject) -> void:
	paint_ribbon(brush, s, SideStrands.RIBBON_B)
	var chain := s.strands[SideStrands.HAIR]
	if chain.is_empty():
		return
	var is_tail := s.look.hair == SideLook.Hair.PONYTAIL
	var wide := 3.4 + 3.6 * absf(s.frame.sine)
	var half := func(t: float) -> float: return wide * (1.0 - 0.75 * pow(t, 1.6)) + 0.5
	if is_tail:
		chain = SideBrush.shifted(chain, _get_tail_shift(s))
		wide = 2.0
		half = func(t: float) -> float: return (1.5 + 2.6 * sin(PI * minf(1.0, t * 0.8 + 0.12))) * (1.0 - 0.86 * t * t * t)
	var band := SideBrush.band(chain, half, half)
	brush.draw(band.get_outline(), s.colors[SidePalette.HAIR])
	for off: float in [-0.5, 0.45]:
		var line := band.spine.slice(3, -4)
		for index: int in line.size():
			line[index].x += off * wide * (1.0 - float(index) / line.size() / 1.4)
		brush.trim(line, s.colors[SidePalette.HAIR_LIGHT], 0.7)


static func paint_ribbon(brush: SideBrush, s: SideSubject, kind: int) -> void:
	var chain := s.strands[kind]
	if chain.is_empty():
		return
	var start := 1.1
	if s.look.hat == SideLook.Hat.NONE and s.look.hair == SideLook.Hair.PONYTAIL:
		chain = SideBrush.shifted(chain.slice(0, 5), _get_tail_shift(s))
		start = 0.8
	var half := func(t: float) -> float: return start + t * 0.65
	brush.draw(SideBrush.band(chain, half, half).get_outline(), s.colors[SidePalette.RIBBON])


static func _get_tail_shift(s: SideSubject) -> Vector2:
	return (s.at[SideRig.CROWN] - s.at[SideRig.NECK]).normalized() * _TAIL_ABOVE


static func _fill(brush: SideBrush, path: String, color: Color) -> void:
	brush.fill(SideOutline.read_shape(path), color)


static func _ink(brush: SideBrush, path: String) -> void:
	brush.ink(SideOutline.read_shape(path), _LINE)


static func _streak(brush: SideBrush, path: String, color: Color, width: float) -> void:
	for part: PackedVector2Array in SideOutline.read(path):
		brush.trim(part, color, width)


static func _has_forelock(s: SideSubject) -> bool:
	return s.look.hat == SideLook.Hat.NONE and s.look.hair in [SideLook.Hair.PONYTAIL, SideLook.Hair.SHORT, SideLook.Hair.CROPPED]


# Where all hair comes together on top: tied for a tail, else a knot with a
# pin through a small crown. A cap covers it.
static func _paint_knot(brush: SideBrush, s: SideSubject) -> void:
	var hair := s.look.hair
	if s.look.hat == SideLook.Hat.CAP or hair in [SideLook.Hair.SHORT, SideLook.Hair.CROPPED, SideLook.Hair.SHAVED]:
		return
	var color := s.colors[SidePalette.HAIR]
	if hair == SideLook.Hair.PONYTAIL:
		brush.draw(SideBrush.ellipse(Vector2(-8.4, -20.6), Vector2(3.3, 3.1)) if s.is_side else SideBrush.ellipse(Vector2(0.0, -23.6), Vector2(3.6, 3.4)), color, _LINE)
		_streak(brush, "M-11-22.4Q-8.6-20.6-10.8-18.2" if s.is_side else "M-3.2-22.6Q0-21.4 3.2-22.6", s.colors[SidePalette.RIBBON], 2.0)
		return
	var at := Vector2(-3.4 if s.is_side else 0.0, -26.0)
	brush.draw(SideBrush.ellipse(at, Vector2(4.1, 3.7)), color, _LINE)
	var pin := PackedVector2Array([at + Vector2(-7.6, 1.4), at + Vector2(7.4, -0.4)])
	brush.line(pin, SideBrush.INK, 3.0)
	brush.line(pin, s.colors[SidePalette.GOLD], 1.4)
	var crown := SideBrush.shifted(SideOutline.read_shape("M-3.6 4.6L-4 1.4Q0 2.8 4 1.4L3.6 4.6Q0 5.6-3.6 4.6Z"), at)
	brush.draw(crown, s.colors[SidePalette.GOLD], _LINE * 0.9)


# The band's two ends are the ribbons.
static func _paint_headband(brush: SideBrush, s: SideSubject) -> void:
	var line := SideOutline.read_shape("M-11-13.4Q-1-13 9.4-15.8" if s.is_side else ("M-10.4-15Q0-11.6 10.4-15" if s.is_back else "M-10.2-15.2Q0-12.2 10.2-15.2"))
	brush.line(line, SideBrush.INK, 4.4)
	brush.line(line, s.colors[SidePalette.RIBBON], 2.6)
	if not s.is_front:
		brush.draw(SideBrush.dot(Vector2(-11.0 if s.is_side else 0.0, -13.2), 2.0), s.colors[SidePalette.RIBBON], 1.8)


static func _paint_hat(brush: SideBrush, s: SideSubject) -> void:
	if s.look.hat == SideLook.Hat.NONE:
		return
	var from := 0 if s.is_side else 4
	var outline: PackedVector2Array = SideOutline.read_shape(_HATS[s.look.hat][from])
	brush.draw(outline, s.colors[SidePalette.HAT], _LINE)
	if s.is_plain:
		return
	brush.canvas.push_clip(outline)
	_fill(brush, _HATS[s.look.hat][from + 3], s.colors[SidePalette.HAT_DARK])
	_streak(brush, _HATS[s.look.hat][from + 1], s.colors[SidePalette.HAT_DARK], 1.0)
	brush.canvas.pop_clip(1)
	_streak(brush, _HATS[s.look.hat][from + 2], s.colors[SidePalette.HAT_LIGHT], 1.2)
	if s.look.hat == SideLook.Hat.CAP and s.is_front:
		brush.draw(SideOutline.read_shape("M0-21.6L1.9-19L0-16.4L-1.9-19Z"), s.colors[SidePalette.JADE], 1.8)
	elif s.look.hat == SideLook.Hat.CAP and s.is_back:
		brush.draw(SideBrush.ellipse(Vector2(0.0, -15.8), Vector2(2.5, 1.7)), s.colors[SidePalette.RIBBON], _LINE * 0.9)


static func _paint_profile(brush: SideBrush, s: SideSubject) -> void:
	var is_shaved := s.look.hair == SideLook.Hair.SHAVED
	_ink(brush, _FACE)
	_ink(brush, _HAIR)
	if s.look.has_beard:
		_ink(brush, _BEARD)
	_fill(brush, _FACE, s.colors[SidePalette.SKIN])
	if not s.is_plain:
		brush.canvas.push_clip(SideOutline.read_shape(_FACE))
		_fill(brush, "M-10-20L12-20L11-13.4Q5-13-.4-10.4L-1.4-5L-9-3Z", s.colors[SidePalette.SKIN_DARK])
		_fill(brush, "M-6-4.8Q1-2.6 5.6-.2Q8 .2 10-1L9 4L-6 4Z", s.colors[SidePalette.SKIN_DARK])
		_paint_cheek(brush, s, Vector2(5.4, -5.4))
		brush.canvas.pop_clip(1)
		SideScholarFace.paint_profile(brush, s)
	if s.look.has_beard:
		_fill(brush, _BEARD, s.colors[SidePalette.HAIR])
		_streak(brush, "M6.4-4.4Q8.4-5 9.8-4.2", s.colors[SidePalette.HAIR], 1.1)
	_fill(brush, _HAIR, s.colors[SidePalette.SKIN if is_shaved else SidePalette.HAIR])
	if not is_shaved:
		_streak(brush, "M-8.6-9.4Q-9.6-12-9-15M-6.6-7.6Q-7.6-10-6.8-13", s.colors[SidePalette.HAIR_LIGHT], 0.7)
		_streak(brush, "M-8-18.6Q-4-22 1.6-21.6", s.colors[SidePalette.HAIR_LIGHT], 1.1)
	if _has_forelock(s):
		brush.draw(SideOutline.read_shape(_FORELOCK), s.colors[SidePalette.HAIR], 1.2)
	_paint_ear(brush, s)


static func _paint_cheek(brush: SideBrush, s: SideSubject, at: Vector2) -> void:
	var shy := clampf(s.v[SidePose.BLUSH], 0.0, 1.0)
	brush.fill(SideBrush.ellipse(at, Vector2(1.9, 1.25) * (1.0 + 0.3 * shy)), Color(SidePalette.BLUSH, 0.22 + 0.5 * shy))


# Only the rim at the hair has a line, see SideManHead.
static func _paint_ear(brush: SideBrush, s: SideSubject) -> void:
	if s.is_plain:
		return
	var ear := SideBrush.ellipse(Vector2(-3.5, -8.0), Vector2(1.7, 2.6), 0.15)
	_streak(brush, "M-3.6-5.3Q-5.4-6-5.3-8.4Q-5-10.6-3.2-10.7", SideBrush.INK, 1.9)
	brush.fill(ear, s.colors[SidePalette.SKIN])
	_streak(brush, "M-4.2-9.2Q-3-8.8-3.7-7.2", s.colors[SidePalette.SKIN_DARK], 0.65)


# Both ears, their lines ending at the head.
static func _paint_ears(brush: SideBrush, s: SideSubject, at: Vector2, head: String) -> void:
	for side: float in [-1.0, 1.0]:
		var ear := SideBrush.ellipse(at * Vector2(side, 1.0), Vector2(1.8, 2.7))
		brush.ink(ear, _LINE)
	for side: float in [-1.0, 1.0]:
		var ear := SideBrush.ellipse(at * Vector2(side, 1.0), Vector2(1.8, 2.7))
		brush.fill(ear, s.colors[SidePalette.SKIN])
		brush.canvas.push_clip(ear)
		_streak(brush, head, Color(s.colors[SidePalette.SKIN_DARK], 0.85 if side < 0.0 else 0.45), 1.5)
		brush.canvas.pop_clip(1)


static func _paint_front(brush: SideBrush, s: SideSubject) -> void:
	var is_shaved := s.look.hair == SideLook.Hair.SHAVED
	_ink(brush, _FACE_FRONT)
	_ink(brush, _HAIR_FRONT)
	if s.look.has_beard:
		_ink(brush, _BEARD_FRONT)
	_paint_ears(brush, s, Vector2(9.6, -7.6), _FACE_FRONT)
	_fill(brush, _FACE_FRONT, s.colors[SidePalette.SKIN])
	if not s.is_plain:
		brush.canvas.push_clip(SideOutline.read_shape(_FACE_FRONT))
		if not is_shaved:
			_fill(brush, "M-11-20L11-20L9.6-12.6Q4-14.6 0-14.2Q-4-14.6-7-12.4L-7.6-6Q-5-1.4-1 2L-11 2Z", s.colors[SidePalette.SKIN_DARK])
		_paint_cheek(brush, s, Vector2(-5.0, -5.4))
		_paint_cheek(brush, s, Vector2(5.0, -5.4))
		brush.canvas.pop_clip(1)
		SideScholarFace.paint_front(brush, s)
	if s.look.has_beard:
		_fill(brush, _BEARD_FRONT, s.colors[SidePalette.HAIR])
		_streak(brush, "M-3.4-3.2Q-1.6-4.8 0-4.2Q1.6-4.8 3.4-3.2", s.colors[SidePalette.HAIR], 1.1)
	_fill(brush, _HAIR_FRONT, s.colors[SidePalette.SKIN if is_shaved else SidePalette.HAIR])
	if _has_forelock(s):
		brush.draw(SideOutline.read_shape(_FORELOCK_FRONT), s.colors[SidePalette.HAIR], 1.2)
	if not is_shaved:
		_streak(brush, "M-7-18.6Q-4.6-22 0-22M3.6-21.4Q6.4-20.4 7.8-18", s.colors[SidePalette.HAIR_LIGHT], 1.1)


static func _paint_back(brush: SideBrush, s: SideSubject) -> void:
	var is_shaved := s.look.hair == SideLook.Hair.SHAVED
	_ink(brush, _HAIR_BACK)
	_paint_ears(brush, s, Vector2(10.2, -8.0), _HAIR_BACK)
	_fill(brush, _HAIR_BACK, s.colors[SidePalette.SKIN if is_shaved else SidePalette.HAIR])
	if not is_shaved:
		_streak(brush, "M-6-9.6Q-5.4-6.6-3-5M6-9.6Q5.4-6.6 3-5M0-13L0-5", s.colors[SidePalette.HAIR_LIGHT], 0.8)
