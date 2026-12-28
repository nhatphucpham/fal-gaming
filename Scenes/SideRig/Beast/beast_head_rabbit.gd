class_name BeastHeadRabbit
extends BeastHead
## The rabbit: a small round head, a blunt nose and long ears.

const _UPPER: PackedVector2Array = [Vector2(11, 3.0), Vector2(12.8, 4.2), Vector2(15, 4.0), Vector2(17, 2.2)]
const _LOWER: PackedVector2Array = [Vector2(12.8, 4.2), Vector2(15.2, 4.0)]
const _CHIN: PackedVector2Array = [Vector2(15.4, 5.6), Vector2(13, 7.4), Vector2(8, 8.4), Vector2(3, 8.2), Vector2(3, 5)]
const _EAR: String = "M-3.4 2Q-7.4-9-4.6-20Q-3-26.4 0-28.4Q4.6-24 5-15Q5-5 3.4 1.6Z"
const _EAR_ROOT := Vector2(-3.0, -8.6)
const _FAR_EAR := Vector2(4.6, -0.6)

static var _skull: PackedVector2Array

var _mouth: BeastMouth


func shape() -> void:
	if _skull.is_empty():
		_skull = _join_lip("M-8-2Q-7-10.6 1-11.4Q8-11.4 12-7Q16-4.4 17.6-2Q18.6 .4 17 2.2", BeastMouth.get_upper(_UPPER), "L9 5.6Q6 9.6 0 9.4Q-8 7.4-8-2Z")
	_mouth = BeastMouth.new(jaw * 0.4, Vector2(4.0, 4.0), _UPPER, _LOWER, _CHIN)
	silhouettes = [_mouth.jaw, _skull]


func paint_back(pen: BeastPen) -> void:
	pen.shape(_get_ear_points(_EAR, 1.0), coat.shade, line)
	_mouth.paint_back(pen, line)


func paint_front(pen: BeastPen) -> void:
	pen.fill(_mouth.jaw, coat.belly)
	_mouth.paint_inside(pen, 1.4, [], [])
	pen.fill(_skull, coat.base)
	pen.clip(_skull)
	pen.fill(BeastCurve.trace("M20-1.6Q14-2.4 11 .4Q7 4-9 4L-9 14L20 14Z"), coat.belly)
	pen.fill(BeastCurve.trace("M-9 7.4Q3 7.4 9 4.4L9 14L-9 14Z"), coat.belly_shade)
	pen.unclip()
	pen.fill(BeastCurve.trace("M15.8-3.4Q18.6-2.6 18-.8Q16.8-.4 16-1.4Z"), NOSE)
	_mouth.paint_lips(pen, line * 0.9)
	_paint_eye(pen, Vector2(8.0, -3.6), 0.05, 1.05, coat.eye)


func paint_top(pen: BeastPen) -> void:
	var points := _get_ear_points(_EAR, 0.0)
	var roots := _get_ear_points("M-3.4 2L3.4 1.6", 0.0)
	_paint_ear(pen, points, roots[0], roots[1], coat.base, coat.base)
	pen.clip(points)
	pen.fill(_get_ear_points("M-1.4-2Q-4-11-1.8-20Q0-23.4 1.2-23Q3-16 2-3Z", 0.0), coat.ear_inside)
	pen.unclip()


# `far`: 1 for the ear behind.
func _get_ear_points(path: String, far: float) -> PackedVector2Array:
	var turn := -0.42 + ear * (0.8 if ear < 0.0 else 0.2) + far * 0.2
	return Transform2D(turn, _EAR_ROOT + _FAR_EAR * far) * BeastCurve.trace(path)
