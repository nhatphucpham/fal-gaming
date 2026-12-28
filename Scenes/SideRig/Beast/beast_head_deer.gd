class_name BeastHeadDeer
extends BeastHead
## Deer: a slim face with a dark nose and large ears; the coat says who
## carries antlers.

const _UPPER: PackedVector2Array = [Vector2(16.6, 5.0), Vector2(20, 6.2), Vector2(24.4, 6.0), Vector2(28.4, 4.0)]
const _LOWER: PackedVector2Array = [Vector2(20, 6.2), Vector2(24.2, 6.0), Vector2(26.6, 5.2)]
const _CHIN: PackedVector2Array = [Vector2(27, 6.8), Vector2(24, 8.6), Vector2(17, 9), Vector2(9, 9.8), Vector2(6, 7)]
const _EAR: String = "M-2.6 1.4Q-8.4-3.4-15.6-5.4Q-20-6.4-22.6-5.4Q-19.6 .6-13 2.6Q-7 4.6-1.4 3.4Z"
const _EAR_ROOT := Vector2(-2.4, -7.4)
const _FAR_EAR := Vector2(4.6, -2.0)
## Each branch of an antler: its points from the root, and how thick.
const _BRANCHES: Array[Array] = [
	["M0 0Q-9-9-8.6-20Q-7.4-32 3-39", 1.7], ["M-4.4-6Q2.4-8.4 6.6-15", 1.25], ["M-8.6-19Q-1-20.4 3.6-27", 1.2], ["M-7-28Q-13-32-13.6-39", 1.1],
]
const _ANTLER_ROOT := Vector2(2.2, -9.0)

static var _skull: PackedVector2Array

var _mouth: BeastMouth


func shape() -> void:
	if _skull.is_empty():
		_skull = _join_lip("M-6-6Q-1-11 6-10Q12-8.6 17-4.6Q22-2.6 26.6-2.4Q29.8-1.4 29.6 1.6Q29.4 3 28.4 4", BeastMouth.get_upper(_UPPER), "L14 7.2Q9 11.2 2 11Q-6 9-7.4 2Q-8-3-6-6Z")
	_mouth = BeastMouth.new(jaw * 0.36, Vector2(7.0, 6.0), _UPPER, _LOWER, _CHIN)
	silhouettes = [_mouth.jaw, _skull]


func paint_back(pen: BeastPen) -> void:
	if coat.has_antlers:
		_paint_antler(pen, Transform2D(-0.5, Vector2(0.94, 0.94), 0.0, _ANTLER_ROOT + Vector2(3.4, 0.4)), coat.horn_shade, coat.horn_shade)
	pen.shape(_get_ear_place(1.0) * BeastCurve.trace(_EAR), coat.shade, line)
	_mouth.paint_back(pen, line)


func paint_front(pen: BeastPen) -> void:
	pen.fill(_mouth.jaw, coat.belly)
	pen.clip(_mouth.jaw)
	pen.fill(_mouth.turned(BeastCurve.trace("M4 8Q16 7.6 28 6L28 16L4 16Z")), coat.belly_shade)
	pen.unclip()
	_mouth.paint_inside(pen, 1.8, [], [])
	pen.fill(_skull, coat.base)
	pen.clip(_skull)
	pen.fill(BeastCurve.trace("M-9 6Q2 7 9 3.6Q16 1 21 2.4L31 3L31 16L-9 16Z"), coat.belly)
	pen.fill(BeastCurve.trace("M-9 9Q2 9.6 14 6.4L14 16L-9 16Z"), coat.belly_shade)
	pen.fill(BeastCurve.trace("M25.6-5Q24.4-1 26.4 .8Q28 2 31 1.6L31-5Z"), coat.muzzle)
	if BeastCoat.has(coat.light):
		pen.fill(BeastCurve.trace("M0-12Q10-8 19-3.4L14-10Z"), coat.light)
	pen.unclip()
	_mouth.paint_lips(pen, line * 0.9)
	# Light round a dark eye.
	pen.fill(BeastPen.oval(Vector2(9.4, -3.0), Vector2(5.2, 4.2)), coat.belly)
	_paint_eye(pen, Vector2(9.0, -3.2), 0.16, 1.12)


func paint_top(pen: BeastPen) -> void:
	if coat.has_antlers:
		_paint_antler(pen, Transform2D(-0.66, _ANTLER_ROOT), coat.horn, coat.horn_shade)
	var place_of_ear := _get_ear_place(0.0)
	var points := place_of_ear * BeastCurve.trace(_EAR)
	_paint_ear(pen, points, place_of_ear * Vector2(-2.6, 1.4), place_of_ear * Vector2(-1.4, 3.4), coat.base, coat.shade)
	pen.clip(points)
	pen.fill(place_of_ear * BeastCurve.trace("M-4.4 1.4Q-11-2.6-19.6-4.6Q-14 1.4-5 2.6Z"), coat.ear_inside)
	pen.unclip()


func _paint_antler(pen: BeastPen, at: Transform2D, color: Color, shade: Color) -> void:
	var tubes: Array[BeastTube] = []
	for branch: Array in _BRANCHES:
		var points := at * BeastCurve.trace(branch[0])
		var widths := PackedFloat32Array()
		for index: int in points.size():
			widths.append(float(branch[1]) * lerpf(1.0, 0.3, float(index) / (points.size() - 1)))
		tubes.append(BeastTube.new(points, widths, 1))
	for tube: BeastTube in tubes:
		pen.ink(tube.outline, line * 0.8)
	for tube: BeastTube in tubes:
		pen.fill(tube.outline, color)
	if color != shade:
		pen.clip(tubes[0].outline)
		pen.fill(tubes[0].strip(-1.2, -0.2), shade)
		pen.unclip()


# `far`: 1 for the ear behind.
func _get_ear_place(far: float) -> Transform2D:
	var turn := 0.42 + ear * (-0.5 if ear < 0.0 else 0.3) + far * 0.34
	return Transform2D(turn, Vector2.ONE * 0.82, 0.0, _EAR_ROOT + _FAR_EAR * far)
