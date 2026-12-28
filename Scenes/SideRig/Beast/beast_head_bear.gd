class_name BeastHeadBear
extends BeastHead
## The bear: a broad round skull, a short light muzzle and small round ears.

const _UPPER: PackedVector2Array = [Vector2(12.4, 4.4), Vector2(16, 6.4), Vector2(20.6, 6.4), Vector2(25.6, 3.4)]
const _LOWER: PackedVector2Array = [Vector2(16, 6.4), Vector2(20.4, 6.4), Vector2(23.4, 5.2)]
const _CHIN: PackedVector2Array = [Vector2(23.6, 7.4), Vector2(20, 9.8), Vector2(12, 11.4), Vector2(5, 11.4), Vector2(4, 8)]
const _EAR: String = "M-5.4 3Q-8.6-4.4-3.4-7.4Q2.6-9 5 -3Q5.4 .6 3.6 2.6Z"
const _EAR_ROOT := Vector2(-3.4, -12.0)
const _FAR_EAR := Vector2(10.0, -0.6)

static var _skull: PackedVector2Array

var _mouth: BeastMouth


func shape() -> void:
	if _skull.is_empty():
		_skull = _join_lip("M-11-4Q-9-14 1-15.4Q9.6-15.4 13-9.4Q15-6 19-5.4Q24.6-5 26.8-2.6Q28 .6 25.6 3.4", BeastMouth.get_upper(_UPPER), "L11 7.4Q8 12.4 0 13.4Q-9 12.6-12 6Q-13 0-11-4Z")
	_mouth = BeastMouth.new(jaw * 0.56, Vector2(5.0, 5.0), _UPPER, _LOWER, _CHIN)
	silhouettes = [_mouth.jaw, _skull]


func paint_back(pen: BeastPen) -> void:
	pen.shape(_get_ear_points(_EAR, _FAR_EAR), coat.shade, line)
	_mouth.paint_back(pen, line)


func paint_front(pen: BeastPen) -> void:
	pen.fill(_mouth.jaw, coat.shade)
	pen.clip(_mouth.jaw)
	pen.fill(_mouth.turned([Vector2(14.0, 0.0), Vector2(34.0, 0.0), Vector2(34.0, 20.0), Vector2(12.0, 20.0)]), coat.muzzle_shade)
	pen.unclip()
	_mouth.paint_inside(pen, 2.4, [Vector3(0.76, 0.17, 5.0), Vector3(0.5, 0.09, 1.4)], [Vector3(0.86, 0.16, 4.0)])
	pen.fill(_skull, coat.base)
	pen.clip(_skull)
	pen.fill(BeastCurve.trace("M-14 5Q-2 9 7 6Q11 4 14 6L14 18L-14 18Z"), coat.shade)
	pen.fill(BeastCurve.trace("M16.4-7Q12.6-2 13.4 3Q14 6.6 17 8L31 8L31-7Z"), coat.muzzle)
	pen.fill(BeastCurve.trace("M13 5Q19 3.4 27 1.6L27 9L13 9Z"), coat.muzzle_shade)
	if BeastCoat.has(coat.light):
		pen.fill(BeastCurve.trace("M-6-13Q2-13.6 10-10.4L6-18L-8-17Z"), coat.light)
	pen.unclip()
	pen.fill(BeastCurve.trace("M21.6-5.8Q27.6-6.4 28-2.8Q27.4 .4 24.8-.6Q22.6-2 21.6-5.8Z"), BeastPen.INK)
	_mouth.paint_lips(pen, line * 0.95)
	_paint_eye(pen, Vector2(10.4, -5.0), 0.1, 0.82)


func paint_top(pen: BeastPen) -> void:
	var points := _get_ear_points(_EAR, Vector2.ZERO)
	var roots := _get_ear_points("M-5.4 3L3.6 2.6", Vector2.ZERO)
	_paint_ear(pen, points, roots[0], roots[1], coat.base, coat.base)
	pen.fill(_get_ear_points("M-3.4 1Q-5.6-3.6-2-5Q2-5.6 2.8-1.6Q2.8 .4 1.8 1.4Z", Vector2.ZERO), coat.ear_inside)


func _get_ear_points(path: String, by: Vector2) -> PackedVector2Array:
	return Transform2D(ear * (0.7 if ear < 0.0 else 0.1), _EAR_ROOT + by) * BeastCurve.trace(path)
