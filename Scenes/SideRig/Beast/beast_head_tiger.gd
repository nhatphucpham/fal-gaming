class_name BeastHeadTiger
extends BeastHead
## The tiger: a heavy muzzle, a ruff of cheek hair, round ears with a white
## spot at the back, stripes on the brow.

const _UPPER: PackedVector2Array = [Vector2(14.4, 3.6), Vector2(17.6, 5.4), Vector2(21.6, 5.6), Vector2(25.6, 4.6), Vector2(28.4, 2.2)]
const _LOWER: PackedVector2Array = [Vector2(17.6, 5.4), Vector2(21.6, 5.6), Vector2(25.8, 4.7)]
const _CHIN: PackedVector2Array = [Vector2(26.6, 6.8), Vector2(24.6, 9.8), Vector2(20, 11.4), Vector2(13, 12), Vector2(7, 11.4), Vector2(6, 7)]
const _EAR: String = "M-4-10.6Q-6-18.6 0-19.6Q6-19 5.4-11.6Z"
const _EAR_ROOT := Vector2(0.0, -11.0)
const _FAR_EAR := Vector2(7.4, 0.0)
const _STRIPES: Array[String] = [
	"M-1-16Q1-11 5-9.4Q1.6-8.4-3-12Z", "M4-16Q6-13.4 9.4-12.6Q6.4-11-1-14Z", "M-10-6Q-4-6.4-.4-3Q-5-3-11-1Z",
	"M-11 2Q-5 .4-1.6 2.6Q-6 4-10 7Z", "M2 1Q5.6 2 6.6 6Q3.6 5 .6 6.6Q2.4 4 2 1Z", "M-6 9Q-3 6.4 1 7.6Q-2 9.6-3 13Z",
]
const _EYE := Color("f2b632")

static var _skull: PackedVector2Array

var _mouth: BeastMouth


func shape() -> void:
	if _skull.is_empty():
		_skull = _join_lip(
			"M-8-10Q-2-15.6 6-15Q14-14 18-9Q23-7.6 26.4-6Q29.8-4.4 29.4-.6Q29.2 1 28.4 2.2", BeastMouth.get_upper(_UPPER),
			"L12.8 8Q12 11 9 14Q8 11.4 6 11Q4 15 0 17Q0 13.4-2 12.4Q-5 14.6-9 14.4Q-7.6 10.6-9.6 7Q-12-2-8-10Z")
	_mouth = BeastMouth.new(jaw * 0.6, Vector2(5.0, 4.0), _UPPER, _LOWER, _CHIN)
	silhouettes = [_mouth.jaw, _skull]


func paint_back(pen: BeastPen) -> void:
	var far := Transform2D(0.0, _FAR_EAR)
	pen.shape(far * _get_ear_points(_EAR), coat.base, line)
	pen.fill(far * BeastCurve.turned(BeastCurve.trace("M-2.4-12Q-2.8-17 .6-17.6Q3.6-17 3.2-12Z"), minf(ear, 0.0) * 0.7, _EAR_ROOT), BeastPen.INK)
	_mouth.paint_back(pen, line)


func paint_front(pen: BeastPen) -> void:
	pen.fill(_mouth.jaw, coat.belly)
	pen.clip(_mouth.jaw)
	pen.fill(_mouth.turned(BeastCurve.trace("M2 6Q14 10.6 28 7.4L28 18L2 18Z")), coat.belly_shade)
	pen.unclip()
	_mouth.paint_inside(pen, 3.0, [Vector3(0.76, 0.2, 7.4), Vector3(0.5, 0.1, 1.8), Vector3(0.36, 0.1, 1.6)], [Vector3(0.84, 0.18, 5.4), Vector3(0.5, 0.1, 1.6)])
	pen.fill(_skull, coat.base)
	pen.clip(_skull)
	pen.fill(BeastCurve.trace("M31-1Q24-2.6 19-3Q15 .4 9-.6Q3 2-2 5Q-8 4-12 8L-10 20L30 20Z"), coat.belly)
	pen.fill(BeastCurve.trace("M-12 12Q-2 8 6 7.6Q11 6 14.4 4L14 20L-12 20Z"), coat.belly_shade)
	pen.fill(BeastCurve.trace("M7-10.4Q12-11.4 14.6-8.4Q11-7.6 7-10.4Z"), coat.belly)
	for stripe: String in _STRIPES:
		pen.fill(BeastCurve.trace(stripe), coat.stripe)
	pen.unclip()
	pen.fill(BeastCurve.trace("M24.8-6.6Q30-5.8 29.4-2.4Q27.4-1.2 25.8-3Q25.6-5 24.8-6.6Z"), NOSE)
	pen.line(BeastCurve.trace("M24.8-6.4Q30-5.8 29.3-2.4Q27.4-1.2 25.8-3"), BeastPen.INK, 1.1)
	_mouth.paint_lips(pen, line * 0.95)
	for at: Vector2 in [Vector2(20.6, 0.6), Vector2(23.0, 1.4), Vector2(18.8, 2.0)]:
		pen.dot(at, 0.55, BeastPen.INK)
	pen.line(BeastCurve.trace("M20 .6Q14 3 9 7.4"), WHITE, 0.7)
	pen.line(BeastCurve.trace("M21 1.4Q16 5.4 13 10.4"), WHITE, 0.7)
	_paint_eye(pen, Vector2(14.4, -7.4), 0.22, 1.0, _EYE)


func paint_top(pen: BeastPen) -> void:
	const SPOT := Color("fff6e2")
	var points := _get_ear_points(_EAR)
	var roots := BeastCurve.turned([Vector2(-4.0, -10.6), Vector2(5.4, -11.6)], _get_ear_turn(), _EAR_ROOT)
	_paint_ear(pen, points, roots[0], roots[1], coat.base, coat.shade)
	pen.clip(points)
	pen.fill(_get_ear_points("M-5-14.6Q0-13 6-14.6L6-21L-7-21Z"), BeastPen.INK)
	pen.fill(_get_ear_points("M-3.4-15.6Q0-14.4 3.4-15.6L2.4-18.4L-2.4-18.4Z"), SPOT)
	pen.unclip()


func _get_ear_turn() -> float:
	return ear * (0.7 if ear < 0.0 else 0.12)


func _get_ear_points(path: String) -> PackedVector2Array:
	return BeastCurve.turned(BeastCurve.trace(path), _get_ear_turn(), _EAR_ROOT)
