class_name BeastHeadCat
extends BeastHead
## The cat: a round head with a short muzzle, tall ears and green eyes.

const _UPPER: PackedVector2Array = [Vector2(9.6, 1.8), Vector2(11.4, 3.2), Vector2(14, 3.2), Vector2(16.8, 1.2)]
const _LOWER: PackedVector2Array = [Vector2(11.4, 3.2), Vector2(14.2, 3.1)]
const _CHIN: PackedVector2Array = [Vector2(15, 4.6), Vector2(13, 6.8), Vector2(9, 7.6), Vector2(4, 7.6), Vector2(3, 5)]
const _EAR: String = "M-5-9Q-6-17-3-21.6Q3.6-18 4.4-11.4Z"
const _EAR_ROOT := Vector2(0.0, -11.0)
const _FAR_EAR := Vector2(7.4, 0.0)
const _STRIPES: Array[String] = ["M-2-15Q0-10 3-9.4Q0-8.6-4-11Z", "M3-15Q5-12 8-11.4Q4-10 1-13Z", "M-9-4Q-4-4-1.6-1.6Q-5-1.6-9 0Z"]
const _EYE := Color("8fc15a")
const _EAR_INSIDE := Color("e6a3a0")

static var _skull: PackedVector2Array

var _mouth: BeastMouth


func shape() -> void:
	if _skull.is_empty():
		_skull = _join_lip("M-8-3Q-8-12.4 1-13.4Q9-13.6 12.4-8Q16-6.4 17.4-4Q18.4-1.2 16.8 1.2", BeastMouth.get_upper(_UPPER), "L8.2 5.2Q5 9-1 8.6Q-8 6-8-3Z")
	_mouth = BeastMouth.new(jaw * 0.62, Vector2(3.0, 3.0), _UPPER, _LOWER, _CHIN)
	silhouettes = [_mouth.jaw, _skull]


func paint_back(pen: BeastPen) -> void:
	pen.shape(Transform2D(0.0, _FAR_EAR) * _get_ear_points(_EAR), coat.shade, line)
	_mouth.paint_back(pen, line)


func paint_front(pen: BeastPen) -> void:
	pen.fill(_mouth.jaw, coat.belly)
	pen.clip(_mouth.jaw)
	pen.fill(_mouth.turned(BeastCurve.trace("M0 5Q9 6.6 18 4.6L18 14L0 14Z")), coat.belly_shade)
	pen.unclip()
	_mouth.paint_inside(pen, 1.6, [Vector3(0.68, 0.24, 3.8)], [Vector3(0.84, 0.15, 1.8)])
	pen.fill(_skull, coat.base)
	pen.clip(_skull)
	pen.fill(BeastCurve.trace("M20-2.6Q14-3.4 11-2.6Q9 .6 4 2Q-2 4-9 3L-9 14L20 14Z"), coat.belly)
	pen.fill(BeastCurve.trace("M-9 7Q3 6 9 2.6L9 14L-9 14Z"), coat.belly_shade)
	if BeastCoat.has(coat.stripe):
		for stripe: String in _STRIPES:
			pen.fill(BeastCurve.trace(stripe), coat.stripe)
	pen.unclip()
	pen.fill(BeastCurve.trace("M15.8-4.8Q18.8-4.4 18-2.6Q16.8-2 16-3Z"), NOSE)
	_mouth.paint_lips(pen, line * 0.95)
	pen.line(BeastCurve.trace("M12.6-.4Q8 .4 3.6 3"), WHITE, 0.6)
	pen.line(BeastCurve.trace("M13 .6Q9 2.6 6 6"), WHITE, 0.6)
	_paint_eye(pen, Vector2(8.8, -5.2), 0.1, 0.98, _EYE, true)


func paint_top(pen: BeastPen) -> void:
	var points := _get_ear_points(_EAR)
	var roots := BeastCurve.turned([Vector2(-5.0, -9.0), Vector2(4.4, -11.4)], _get_ear_turn(), _EAR_ROOT)
	_paint_ear(pen, points, roots[0], roots[1], coat.base, coat.shade)
	pen.clip(points)
	pen.fill(_get_ear_points("M-3-12Q-4-15.6-2.4-18.4Q1.6-15.6 2.2-11Z"), _EAR_INSIDE)
	pen.unclip()


func _get_ear_turn() -> float:
	return ear * (0.9 if ear < 0.0 else 0.1)


func _get_ear_points(path: String) -> PackedVector2Array:
	return BeastCurve.turned(BeastCurve.trace(path), _get_ear_turn(), _EAR_ROOT)
