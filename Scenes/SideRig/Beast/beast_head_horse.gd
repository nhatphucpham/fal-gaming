class_name BeastHeadHorse
extends BeastHead
## The horse: a long face with a loose lower lip, small upright ears and a
## forelock that leaves the eye free.

const _SKULL: String = "M-5-8Q2-11.4 9-10Q18-8.4 25-5Q32-3.6 36.4-3Q41.4-1.4 41 3.4Q40.6 8 36 8.6Q30 8.4 25 7.6Q20 8.6 16 11.6Q9 16.4 2 14Q-6 9-8 2Q-8-5-5-8Z"
const _JAW: String = "M7 5Q9 13 15 12.4Q24 10.6 30 11.4Q35 11.6 35.6 8.6Q35 6 30 6L12 1Z"
const _EAR: String = "M-3.1 1.6Q-4.9-4-3-8.6Q-1.5-12.2 1.4-15.2Q4.3-10.4 4.2-6Q4-1.6 2.9 1.6Z"
const _HINGE := Vector2(9.0, 5.0)
const _CORNER := Vector2(24.6, 7.7)
const _GAPE: float = 0.34

var _jaw_points: PackedVector2Array
var _mouth: PackedVector2Array
var _lower_lip: PackedVector2Array
var _is_open: bool


func shape() -> void:
	_jaw_points = _jawed(BeastCurve.trace(_JAW))
	silhouettes = [_jaw_points, BeastCurve.trace(_SKULL)]
	_is_open = jaw > 0.12
	var tip := _jawed([Vector2(34.8, 8.2)])[0]
	var low := _jawed([Vector2(30.0, 8.6)])[0]
	_lower_lip = PackedVector2Array([_CORNER]) + BeastCurve.quad(_CORNER, low, tip)
	var rim := Vector2(36.0, 8.6).lerp(tip, 0.5).lerp(_CORNER, 0.5)
	_mouth = BeastCurve.trace("M24.6 7.7Q30 8.5 36 8.6") + BeastCurve.quad(Vector2(36.0, 8.6), rim, tip) + BeastCurve.quad(tip, low, _CORNER)


func paint_back(pen: BeastPen) -> void:
	pen.shape(_get_ear_place(1.0) * BeastCurve.trace(_EAR), coat.shade, line)
	if _is_open:
		pen.ink(_jaw_points, line)
		pen.ink(_mouth, line)


func paint_front(pen: BeastPen) -> void:
	_paint_jaw(pen)
	var skull := BeastCurve.trace(_SKULL)
	pen.fill(skull, coat.base)
	pen.clip(skull)
	pen.fill(BeastCurve.trace("M-8 6Q0 9 8 7Q15 4 20 5Q29 5.6 42 4.4L42 12L-6 18Z"), coat.shade)
	pen.fill(BeastCurve.trace("M29-6Q30.6 2 28.6 10L44 12L44-6Z"), coat.muzzle)
	pen.fill(BeastCurve.trace("M34 5Q38 6 42 3L42 10L30 10Z"), coat.muzzle_shade)
	if BeastCoat.has(coat.blaze):
		pen.fill(BeastCurve.trace("M7-12Q14-7.6 22-4.6Q28-2.4 33-2.6L38-4L22-9Z"), coat.blaze)
	pen.unclip()
	pen.line(BeastCurve.trace("M15.4 11.6Q18.6 6.6 15.4 1.8"), coat.crease if BeastCoat.has(coat.crease) else BeastPen.INK, 1.1)
	pen.line(BeastCurve.trace("M24.6 7.7Q30 8.5 36 8.6Q37.6 8.4 38.7 7.7"), BeastPen.INK, line)
	if _is_open:
		pen.line(_lower_lip, BeastPen.INK, line)
	pen.fill(BeastCurve.trace("M35-.6Q38.6-1.4 38.8 1Q37.6 2.8 36.2 1.8Q36.8 .4 35-.6Z"), BeastPen.INK)
	_paint_eye(pen, Vector2(11.6, -4.0), 0.18, 1.05)


func paint_top(pen: BeastPen) -> void:
	if BeastCoat.has(coat.hair):
		pen.shape(BeastCurve.trace("M-5.4-8.6Q-3-12 2-12.2Q7-12.6 11-11.2Q15.4-9.6 19.4-7.4Q14.6-7.4 10.6-8.7Q8.4-9.2 7.4-8.2Q7.4-7.2 6.6-6.4Q5.4-7.8 2.6-8.2Q-1-8.8-5.4-8.6Z"), coat.hair, line * 0.8)
		pen.line(BeastCurve.trace("M-1-10Q5-11.6 10.6-10"), coat.hair_light, 0.9)
	var at := _get_ear_place(0.0)
	var points := at * BeastCurve.trace(_EAR)
	var root := Transform2D(at.get_rotation(), at.origin)
	_paint_ear(pen, points, root * Vector2(-2.8, 1.4), root * Vector2(2.6, 1.4), coat.base, coat.base)
	pen.clip(points)
	pen.fill(at * BeastCurve.trace("M-.4-1Q-1.9-6 1.4-13Q3.4-8.6 2.7-4Q2-1 .8-.2Z"), coat.shade)
	pen.unclip()


func _paint_jaw(pen: BeastPen) -> void:
	const BIT := Color("fff6e2")
	pen.clip(_jaw_points)
	pen.fill(_jawed(BeastCurve.trace("M8 5L36 5L36 14L8 14Z")), coat.shade)
	pen.unclip()
	if not _is_open:
		pen.clip(_jaw_points)
		pen.fill(BeastCurve.trace("M28.4 6L37 6L37 13L28 13Z"), coat.muzzle_shade)
		pen.unclip()
		return
	var tip := _lower_lip[-1]
	var low := _jawed([Vector2(30.0, 8.6), Vector2(29.0, 11.3)])
	pen.fill([Vector2(15.0, 11.8), Vector2(16.0, 7.0), _CORNER, tip, low[1]], coat.shade)
	pen.clip(_jaw_points)
	pen.fill(_jawed([Vector2(28.4, 6.0), Vector2(37.0, 6.0), Vector2(37.0, 13.0), Vector2(28.0, 13.0)]), coat.muzzle_shade)
	pen.unclip()
	pen.fill(_mouth, BeastMouth.HOLE)
	pen.clip(_mouth)
	pen.fill([_CORNER, _CORNER.lerp(low[0], 0.7), tip, tip.lerp(Vector2(36.0, 8.6), 0.34), _CORNER.lerp(Vector2(33.0, 9.6), 0.5)], BeastMouth.TONGUE)
	pen.fill(_jawed([Vector2(31.4, 5.9), Vector2(34.8, 6.0), Vector2(35.2, 9.0), Vector2(31.2, 9.0)]), BIT)
	pen.fill(BeastCurve.trace("M32.6 8L36.6 8L36 10.4L32.8 10.2Z"), BIT)
	pen.unclip()


func _jawed(points: PackedVector2Array) -> PackedVector2Array:
	return BeastCurve.turned(points, jaw * _GAPE, _HINGE)


# `far`: 1 for the ear behind.
func _get_ear_place(far: float) -> Transform2D:
	const ROOT := Vector2(-1.6, -7.4)
	var turn := -0.8 + ear * (0.75 if ear < 0.0 else 0.3) + far * 0.16
	return Transform2D(turn, Vector2(0.9, 0.9), 0.0, ROOT + Vector2(4.6, -1.6) * far)
