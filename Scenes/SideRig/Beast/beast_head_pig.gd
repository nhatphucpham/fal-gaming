class_name BeastHeadPig
extends BeastHead
## Pig and boar: a short head with a flat snout and big ears; the coat gives
## a boar its tusks.

const _UPPER: PackedVector2Array = [Vector2(11.6, 4), Vector2(14.4, 6), Vector2(18.4, 6.6), Vector2(23, 5.4)]
const _LOWER: PackedVector2Array = [Vector2(14.4, 6), Vector2(18.4, 6.6), Vector2(21, 6.2)]
const _CHIN: PackedVector2Array = [Vector2(21.4, 8), Vector2(18.6, 10.2), Vector2(13, 11.6), Vector2(7, 11.6), Vector2(5, 9)]
const _EAR_ROOT := Vector2(2.0, -9.0)

static var _skull: PackedVector2Array

var _mouth: BeastMouth


func shape() -> void:
	if _skull.is_empty():
		_skull = _join_lip("M-7-10Q2-14 9-11Q14-7.4 18-3.4L25-4.4Q27.4-1 26 4.4L23 5.4", BeastMouth.get_upper(_UPPER), "L10.6 8.6L9 11Q0 14-8 8Q-10-3-7-10Z")
	_mouth = BeastMouth.new(jaw * 0.44, Vector2(5.0, 6.0), _UPPER, _LOWER, _CHIN)
	silhouettes = [_mouth.jaw, _skull]


func paint_back(pen: BeastPen) -> void:
	pen.shape(BeastCurve.turned(BeastCurve.trace("M5-9Q6-18 14-19.4Q16-13 12.6-7.6Z"), ear * 0.3, Vector2(8.0, -9.0)), coat.shade, line)
	_mouth.paint_back(pen, line)


func paint_front(pen: BeastPen) -> void:
	pen.fill(_mouth.jaw, coat.shade)
	_mouth.paint_inside(pen, 2.4, [], [Vector3(0.86, 0.16, 1.8)])
	pen.fill(_skull, coat.base)
	pen.clip(_skull)
	pen.fill(BeastCurve.trace("M-10 4Q2 7 10 4Q16 2 21 3L21 16L-10 16Z"), coat.shade)
	if BeastCoat.has(coat.patch):
		pen.fill(BeastCurve.trace("M-10-14L8-14Q12-6 7 0Q0 6-10 5Z"), coat.patch)
	pen.unclip()
	_mouth.paint_lips(pen, line)
	pen.shape(BeastCurve.trace("M22.6-5.4Q26.6-6 27.4-1Q27.8 4.6 24.6 5.6Q21.8 5.6 21.4 0Q21.2-4.6 22.6-5.4Z"), coat.muzzle, line * 0.75)
	pen.fill(BeastPen.oval(Vector2(25.0, -1.4), Vector2(0.8, 1.3)), BeastPen.INK)
	pen.fill(BeastPen.oval(Vector2(25.2, 2.2), Vector2(0.8, 1.2)), BeastPen.INK)
	if coat.has_tusks:
		pen.shape(BeastCurve.trace("M17.6 7Q17.2 3.4 19.8 .8Q21 4 19.8 7Z"), BeastMouth.TOOTH, line * 0.6)
	_paint_eye(pen, Vector2(10.6, -4.0), 0.0, 0.75)
	pen.fill(BeastPen.oval(Vector2(7.0, 2.6), Vector2(2.6, 1.7)), coat.blush if BeastCoat.has(coat.blush) else coat.shade)


func paint_top(pen: BeastPen) -> void:
	var turn := ear * 0.35 + 0.1
	var points := BeastCurve.turned(BeastCurve.trace("M-3-9Q-2-19 6-21.6Q10-14 7-7.6Q2-5.4-3-9Z"), turn, _EAR_ROOT)
	var roots := BeastCurve.turned([Vector2(-3.0, -9.0), Vector2(7.0, -7.6)], turn, _EAR_ROOT)
	var has_dark_ears := BeastCoat.has(coat.ear)
	_paint_ear(pen, points, roots[0], roots[1], coat.ear if has_dark_ears else coat.base, coat.ear if has_dark_ears else coat.shade)
	pen.clip(points)
	pen.fill(BeastCurve.turned(BeastCurve.trace("M-4-9Q-3-19 5-22L3-8Z"), turn, _EAR_ROOT), coat.ear_inside if has_dark_ears else coat.shade)
	pen.unclip()
