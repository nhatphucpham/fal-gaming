class_name BeastHeadOx
extends BeastHead
## Buffalo and cow: a long head with a broad muzzle and ears standing out
## under the horns; a cow's horns are short and upright.

const _UPPER: PackedVector2Array = [Vector2(24, 6.6), Vector2(28, 8.1), Vector2(32, 8.1), Vector2(36, 6.8), Vector2(38, 4.6)]
const _LOWER: PackedVector2Array = [Vector2(28, 8.1), Vector2(32, 8.1), Vector2(35.2, 7.1)]
const _CHIN: PackedVector2Array = [Vector2(36, 9.2), Vector2(33.6, 11.6), Vector2(28, 12.4), Vector2(19, 13), Vector2(10, 13.4), Vector2(7, 10)]
const _SHORT_HORN: String = "M1-9Q2-19 10-22.6Q9-15 7.4-9.6Z"
const _LONG_HORN: String = "M8-10.6Q0-18-11-16.4Q-24-13-36-20Q-28-6.4-13-6.2Q-5-6.4 0-5.4Z"
const _EAR: String = "M-1-4Q-9-8.4-17-4Q-12 1.6-1 .6Z"
const _EAR_ROOT := Vector2(-1.0, -3.0)

static var _skull: PackedVector2Array

var _mouth: BeastMouth


func shape() -> void:
	if _skull.is_empty():
		_skull = _join_lip("M-6-8Q2-12 9-10.6Q19-7 28-4.6Q35-5 37.6-1.4Q39 2 38 4.6", BeastMouth.get_upper(_UPPER), "L21 10Q16 12 10 13.6Q-1 15-7 8Q-9-2-6-8Z")
	_mouth = BeastMouth.new(jaw * 0.34, Vector2(8.0, 8.0), _UPPER, _LOWER, _CHIN)
	silhouettes = [_mouth.jaw, _skull]


func paint_back(pen: BeastPen) -> void:
	const FAR_SHORT_HORN := Color("b7a68c")
	if coat.has_short_horns:
		pen.shape(Transform2D(0.0, Vector2(6.0, 0.0)) * BeastCurve.trace(_SHORT_HORN), FAR_SHORT_HORN, line)
	else:
		pen.shape(Transform2D(0.0, Vector2.ONE * 0.94, 0.0, Vector2(8.0, 1.0)) * BeastCurve.trace(_LONG_HORN), coat.horn_shade, line)
	_mouth.paint_back(pen, line)


func paint_front(pen: BeastPen) -> void:
	pen.fill(_mouth.jaw, coat.shade)
	pen.clip(_mouth.jaw)
	pen.fill(_mouth.turned(BeastCurve.trace("M27.4 4Q28.4 9 26.6 16L42 16L42 4Z")), coat.muzzle_shade)
	pen.unclip()
	_mouth.paint_inside(pen, 2.4, [], [Vector3(0.94, 0.12, 1.6), Vector3(0.83, 0.12, 1.6)])
	pen.fill(_skull, coat.base)
	pen.clip(_skull)
	pen.fill(BeastCurve.trace("M-9 6Q4 9 14 5Q22 3.4 40 5L40 18L-9 18Z"), coat.shade)
	pen.fill(BeastCurve.trace("M27-8Q28.6 1 26 12L42 14L42-8Z"), coat.muzzle)
	if BeastCoat.has(coat.light):
		pen.fill(BeastCurve.trace("M2-13Q12-9 24-5L14-12Z"), coat.light)
	pen.unclip()
	pen.fill(BeastCurve.trace("M32.4-.6Q36-1.8 36.4 .8Q35.2 2.8 33.6 1.6Q34 .2 32.4-.6Z"), BeastPen.INK)
	_mouth.paint_lips(pen, line)
	_paint_eye(pen, Vector2(11.0, -3.6), 0.2, 1.05)


func paint_top(pen: BeastPen) -> void:
	if not coat.has_short_horns:
		_paint_long_horn(pen)
	var turn := ear * 0.35 + (0.15 if coat.has_short_horns else -0.12)
	var points := BeastCurve.turned(BeastCurve.trace(_EAR), turn, _EAR_ROOT)
	_paint_ear(pen, points, Vector2(-1.0, 0.8), Vector2(-1.0, -4.2), coat.base, coat.shade)
	pen.clip(points)
	pen.fill(BeastCurve.trace("M-16-3Q-9-3-2-1L-2 3L-16 3Z"), coat.shade)
	pen.unclip()
	if coat.has_short_horns:
		var horn := BeastCurve.trace(_SHORT_HORN)
		pen.shape(horn, coat.horn, line)
		pen.clip(horn)
		pen.fill(BeastCurve.trace("M0-8Q2-18 9-23L0-24Z"), coat.horn_shade)
		pen.unclip()


func _paint_long_horn(pen: BeastPen) -> void:
	const RINGS: PackedVector2Array = [Vector2(-1, -16.4), Vector2(-6, -17), Vector2(-11, -16.6), Vector2(-16, -15.4)]
	var horn := BeastCurve.trace(_LONG_HORN)
	pen.shape(horn, coat.horn, line)
	pen.clip(horn)
	pen.fill(BeastCurve.trace("M4-7Q-6-10-14-9.6Q-26-10-36-20L-34-2L0-2Z"), coat.horn_shade)
	for at: Vector2 in RINGS:
		pen.line(PackedVector2Array([at]) + BeastCurve.quad(at, at + Vector2(-2.4, 5.0), at + Vector2(1.0, 9.0)), coat.horn_shade, 1.1)
	pen.unclip()
