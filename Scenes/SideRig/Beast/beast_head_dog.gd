class_name BeastHeadDog
extends BeastHead
## Dog, wolf and fox: snout length and thinness, upright or drooping ears,
## mask and brows come from the coat.

const _CHIN_BACK: PackedVector2Array = [Vector2(17, 8.4), Vector2(11, 9.6), Vector2(6, 9.4), Vector2(6, 6)]
const _DROOPING_EAR: String = "M-3-11Q-9-11-10-3Q-9.6 2.4-6 3Q-1 0 2-9.6Z"
const _DROOPING_ROOT := Vector2(0.0, -10.0)
const _UPRIGHT_ROOT := Vector2(0.0, -9.0)
const _FAR_EAR := Vector2(6.4, 0.0)

static var _skulls: Dictionary[Vector2, PackedVector2Array] = {}

var _mouth: BeastMouth
var _skull: PackedVector2Array


func shape() -> void:
	var s := coat.snout_length
	var upper: PackedVector2Array = [Vector2(12, 3.2), Vector2(15.4, 4.8), Vector2(19.6 + s, 4.6), Vector2(23.6 + s, 3.2), Vector2(26.6 + s, 1.2)]
	var lower: PackedVector2Array = [Vector2(15.4, 4.8), Vector2(19.6 + s, 4.6), Vector2(23.8 + s, 3.2)]
	var chin: PackedVector2Array = [Vector2(24.4 + s, 4.8), Vector2(22.2 + s, 6.8)]
	_mouth = BeastMouth.new(jaw * 0.55, Vector2(6.0, 4.0), upper, lower, chin + _CHIN_BACK)
	_skull = _get_skull(upper)
	silhouettes = [_mouth.jaw, _skull]


func paint_back(pen: BeastPen) -> void:
	if not coat.has_drooping_ears:
		pen.shape(Transform2D(0.0, _FAR_EAR) * _get_upright_ear(), coat.shade, line)
	_mouth.paint_back(pen, line)


func paint_front(pen: BeastPen) -> void:
	var s := coat.snout_length
	var has_belly := BeastCoat.has(coat.belly)
	var under := coat.belly if has_belly else coat.base
	pen.fill(_mouth.jaw, under)
	pen.clip(_mouth.jaw)
	pen.fill(_mouth.turned(BeastCurve.trace("M0 6Q14 7.6 %s 4L40 20L0 20Z" % (28.0 + s))), coat.belly_shade if has_belly else coat.shade)
	if BeastCoat.has(coat.mask):
		pen.fill(_mouth.turned([Vector2(17.0 + s, 0.0), Vector2(40.0, 0.0), Vector2(40.0, 20.0), Vector2(15.6 + s, 20.0)]), coat.mask)
	pen.unclip()
	_mouth.paint_inside(pen, 2.0, [Vector3(0.77, 0.17, 5.6), Vector3(0.52, 0.09, 1.5), Vector3(0.38, 0.09, 1.3)], [Vector3(0.86, 0.16, 4.4), Vector3(0.5, 0.09, 1.3)])
	_paint_skull(pen, s, has_belly)
	var t := coat.snout_thin
	pen.fill(BeastCurve.trace("M%s %sQ%s -3 %s .2Q%s 1.4 %s -.6Z" % [23.4 + s, t - 3.4, 28.4 + s, 27.6 + s, 25.6 + s, 24.4 + s]), BeastPen.INK)
	_mouth.paint_lips(pen, line * 0.95)
	_paint_eye(pen, Vector2(8.6, -4.6), 0.1, 0.95, coat.eye, coat.has_slit_eyes)
	if BeastCoat.has(coat.paint):
		pen.line(BeastCurve.trace("M3-3Q.6-2.4-1.6-3.6"), coat.paint, 1.6)
		pen.fill(BeastCurve.trace("M8-11Q10-9.6 9.4-8Q7-8.4 8-11Z"), coat.paint)
	if BeastCoat.has(coat.brow):
		pen.fill(BeastPen.oval(Vector2(8.4, -9.2), Vector2(1.7, 1.1)), coat.brow)


func paint_top(pen: BeastPen) -> void:
	if coat.has_drooping_ears:
		_paint_drooping_ear(pen)
		return
	var points := _get_upright_ear()
	var turn := _get_ear_turn()
	var roots := BeastCurve.turned([Vector2(-5.0, -8.0), Vector2(5.0, -9.4)], turn, _UPRIGHT_ROOT)
	_paint_ear(pen, points, roots[0], roots[1], coat.base, coat.shade)
	pen.clip(points)
	if BeastCoat.has(coat.ear_tip):
		pen.fill(BeastCurve.turned(BeastCurve.trace("M-8-17L8-16L4-30L-6-30Z"), turn, _UPRIGHT_ROOT), coat.ear_tip)
	pen.fill(BeastCurve.turned(BeastCurve.trace("M-2.4-11.6Q-3-16-.6-20Q3-15 2.2-12Z"), turn, _UPRIGHT_ROOT), coat.ear_inside if BeastCoat.has(coat.ear_inside) else coat.shade)
	pen.unclip()


func _paint_skull(pen: BeastPen, s: float, has_belly: bool) -> void:
	pen.fill(_skull, coat.base)
	pen.clip(_skull)
	if has_belly:
		pen.fill(BeastCurve.trace("M%s -.6Q16-1.6 12-1Q7 1 2 1.6Q-6 3-16 2L-14 16L30 16Z" % (30.0 + s)), coat.belly)
		pen.fill(BeastCurve.trace("M-16 7Q-4 6 5 7Q9 6 12 3.6L12 16L-14 16Z"), coat.belly_shade)
	else:
		pen.fill(BeastCurve.trace("M-16 4Q-2 6 5 4.6Q13 1.6 %s .6L30 16L-14 16Z" % (30.0 + s)), coat.shade)
	if BeastCoat.has(coat.mask):
		pen.fill(BeastCurve.trace("M%s -6L16-5.4Q13-1 14 6L%s 8Z" % [32.0 + s, 32.0 + s]), coat.mask)
	if BeastCoat.has(coat.crown):
		pen.fill(BeastCurve.trace("M-12-2Q-4-7 4-6.4Q12-5 20-4.4L14-14L-10-14Z"), coat.crown)
	pen.unclip()


func _paint_drooping_ear(pen: BeastPen) -> void:
	var turn := ear * 0.35
	var points := BeastCurve.turned(BeastCurve.trace(_DROOPING_EAR), turn, _DROOPING_ROOT)
	var roots := BeastCurve.turned([Vector2(-3.0, -11.0), Vector2(2.0, -9.6)], turn, _DROOPING_ROOT)
	var color := coat.ear if BeastCoat.has(coat.ear) else coat.shade
	_paint_ear(pen, points, roots[0], roots[1], color, color)
	pen.line(BeastCurve.turned(BeastCurve.trace("M-6.6 0Q-7.4-4-5-8"), turn, _DROOPING_ROOT), coat.ear_inside if BeastCoat.has(coat.ear_inside) else coat.base, 1.0)


func _get_ear_turn() -> float:
	return ear * (0.8 if ear < 0.0 else 0.1)


func _get_upright_ear() -> PackedVector2Array:
	return BeastCurve.turned(BeastCurve.trace("M-5-8Q-5.6-18-1 %sQ5.4-17 5-9.4Z" % -coat.ear_height), _get_ear_turn(), _UPRIGHT_ROOT)


func _get_skull(upper: PackedVector2Array) -> PackedVector2Array:
	var s := coat.snout_length
	var t := coat.snout_thin
	var key := Vector2(s, t)
	if not _skulls.has(key):
		var before := "M-9-4Q-7-12 2-12.4Q9-12 12-6.8Q18 %s %s %sQ%s -1.6 %s 1.2" % [t * 0.5 - 5.0, 24.0 + s, t - 3.0, 27.8 + s, 26.6 + s]
		_skulls[key] = _join_lip(before, BeastMouth.get_upper(upper), "L11 7.4Q9 8.6 7 10Q3 13.4-1 13Q-1 10.6-3 10Q-7 12.4-11 11.6Q-9.4 8.6-10.6 6Q-13.6 6-15 4Q-11 1-9-4Z")
	return _skulls[key]
