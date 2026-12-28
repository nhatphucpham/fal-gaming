class_name AboveBeastHead
extends RefCounted
## An animal's head from above. Points are in the space of BeastHead, where x
## runs from the neck to the muzzle and y down, with z to our side.
## [codeblock]
## AboveBeastHead.new(beast, frame, coat).paint()
## [/codeblock]

const _DARK := Color("3a1c1c")

var _beast: AboveBeast
var _brush: SideBrush
var _view: AboveView
var _frame: BeastFrame
var _coat: BeastCoat
var _line: float


func _init(beast: AboveBeast, frame: BeastFrame, coat: BeastCoat) -> void:
	_beast = beast
	_brush = beast.brush
	_view = beast.view
	_frame = frame
	_coat = coat
	_line = frame.kind.line * 2.0


func paint() -> void:
	match _frame.kind.head_id:
		&"horse":
			_paint_horse()
		&"ox":
			_paint_ox()
		&"pig":
			_paint_pig()
		&"tiger":
			_paint_tiger()
		&"cat":
			_paint_cat()
		_:
			_paint_dog()


func _at(x: float, y: float, z: float) -> Vector3:
	return AboveCreature.lift(_frame.head * Vector2(x, y), z * _frame.kind.head_size)


func _limb(from: Vector3, to: Vector3, start: float, end: float) -> PackedVector2Array:
	var size := _frame.kind.head_size
	return _view.limb(_at(from.x, from.y, from.z), _at(to.x, to.y, to.z), start * size, end * size)


func _ball(at: Vector3, half: Vector3) -> PackedVector2Array:
	var size := _frame.kind.head_size
	var fore := AboveCreature.lift(Vector2.from_angle(_frame.head_turn))
	var up := AboveCreature.lift(Vector2.from_angle(_frame.head_turn - PI / 2.0))
	return _view.ball(_at(at.x, at.y, at.z), Basis(fore * half.x * size, up * half.y * size, Vector3(0.0, 0.0, half.z * size)))


# The lower jaw drops when the mouth opens.
func _paint_jaw(from: Vector3, to: Vector3, start: float, end: float) -> void:
	var jaw := _frame.pose.v[BeastPose.JAW]
	if jaw > 0.12:
		_brush.draw(_limb(from, to + Vector3(-2.0, 11.0 * jaw, 0.0), start, end), BeastMouth.HOLE, _line)


func _paint_eyes(at: Vector3, size: float, iris: Color = _DARK, slit: bool = false) -> void:
	const SHUT: float = 0.15
	var fore := AboveCreature.lift(Vector2.from_angle(_frame.head_turn))
	var up := AboveCreature.lift(Vector2.from_angle(_frame.head_turn - PI / 2.0))
	var scale := size * _frame.kind.head_size
	for side: float in [-1.0, 1.0]:
		var normal := (up * 0.62 + Vector3(0.0, 0.0, side) + fore * 0.25).normalized()
		var spot := _at(at.x, at.y, at.z * side)
		if _frame.pose.v[BeastPose.EYE] < SHUT:
			if normal.dot(_view.out) > 0.05:
				_brush.trim(_view.project_all(PackedVector3Array([spot - fore * 3.2 * scale, spot + fore * 3.2 * scale])), SideBrush.INK, 1.3 * _frame.kind.head_size)
			continue
		_beast.paint_spot(spot, normal, Vector2(4.2, 3.2) * scale, fore, SideBrush.INK)
		_beast.paint_spot(spot, normal, Vector2(3.4, 2.4) * scale, fore, iris)
		if iris != _DARK:
			_beast.paint_spot(spot + fore * 0.6 * scale, normal, Vector2(0.9 if slit else 1.5, 2.2) * scale, fore, SideBrush.INK)
		_beast.paint_spot(spot + (fore * 1.2 + up * 0.8) * scale, normal, Vector2(0.9, 0.8) * scale, fore, Color.WHITE)


func _paint_nose(at: Vector3, apart: float, color: Color) -> void:
	for side: float in [-1.0, 1.0]:
		_brush.fill(_ball(at + Vector3(0.0, 0.0, apart * side), Vector3(1.5, 1.2, 1.2)), color)


# Skull and snout as one outline, shaded; `end` is the snout's own colour.
func _paint_skull(pieces: Array[PackedVector2Array], end: PackedVector2Array, end_color: Color) -> PackedVector2Array:
	var whole := AboveView.join(pieces)
	_brush.draw(whole, _coat.base, _line)
	_brush.canvas.push_clip(whole)
	if BeastCoat.has(end_color):
		_brush.fill(end, end_color)
	_brush.canvas.pop_clip(1)
	_brush.shade_edge(whole, _coat.shade, Vector2(2.6, -3.0) * _frame.kind.head_size)
	return whole


# An ear from its root to its tip, hollow on the outside.
func _paint_ear(root: Vector3, tip: Vector3, start: float, color: Color, inside: Color) -> void:
	var middle := root.lerp(tip, 0.45)
	_brush.add(_limb(root, middle, start * 0.8, start), color)
	_brush.add(_limb(middle, tip, start, 0.7), color)
	_brush.flush(_line * 0.9)
	if BeastCoat.has(inside):
		_brush.fill(_limb(middle.lerp(root, 0.4), middle.lerp(tip, 0.6), start * 0.55, 0.5), inside)


func _get_ear_turn() -> float:
	return _frame.pose.v[BeastPose.EAR] * 6.0


func _paint_horse() -> void:
	var back := _get_ear_turn()
	_paint_jaw(Vector3(14, 6, 0), Vector3(33, 7, 0), 6.0, 4.4)
	var skull := _paint_skull([_ball(Vector3(5, 1, 0), Vector3(12, 11, 7.8)), _limb(Vector3(9, 0, 0), Vector3(35, 2.5, 0), 7.4, 5.6)], _ball(Vector3(36, 3, 0), Vector3(8, 8, 8)), _coat.muzzle)
	if BeastCoat.has(_coat.blaze):
		_brush.canvas.push_clip(skull)
		_brush.fill(_limb(Vector3(9, -8, 0), Vector3(33, -3, 0), 2.6, 1.8), _coat.blaze)
		_brush.canvas.pop_clip(1)
	_paint_nose(Vector3(39, -1, 0), 3.2, SideBrush.INK)
	_paint_eyes(Vector3(12, -4.6, 6.4), 0.95)
	for side: float in [-1.0, 1.0]:
		_paint_ear(Vector3(-1, -8, 4.6 * side), Vector3(-2 + back, -21, 5.2 * side), 3.0, _coat.base, _coat.shade)
	if BeastCoat.has(_coat.hair):
		_brush.draw(AboveView.join([_limb(Vector3(-5, -9, 0), Vector3(4, -11, 0), 4.0, 4.0), _limb(Vector3(4, -11, 0), Vector3(17, -8, 1), 3.8, 0.8)]), _coat.hair, _line * 0.8)
		_brush.trim(_view.project_all(PackedVector3Array([_at(-3, -13, 0), _at(5, -14, 0.6), _at(12, -11, 1)])), _coat.hair_light, 0.9)


func _paint_ox() -> void:
	_paint_jaw(Vector3(14, 8, 0), Vector3(30, 11, 0), 6.0, 6.0)
	for side: float in [-1.0, 1.0]:
		_paint_ear(Vector3(-2, -3, 8 * side), Vector3(-5 + _get_ear_turn(), 0, 21 * side), 4.0, _coat.base, _coat.shade)
	_paint_skull([_ball(Vector3(5, 0, 0), Vector3(12, 11, 10)), _limb(Vector3(8, 1, 0), Vector3(31, 5, 0), 9.0, 7.6)], _ball(Vector3(34, 6, 0), Vector3(9, 10, 10)), _coat.muzzle)
	_paint_nose(Vector3(38, 1.5, 0), 4.2, SideBrush.INK)
	_paint_eyes(Vector3(11, -3.6, 8.8), 0.95)
	for side: float in [-1.0, 1.0]:
		var points: Array[Vector3] = [Vector3(-1, -8, 6 * side), Vector3(-4, -10, 17 * side), Vector3(-13, -13, 25 * side), Vector3(-25, -18, 24 * side), Vector3(-33, -23, 17 * side)]
		if _coat.has_short_horns:
			points = [Vector3(0, -9, 6 * side), Vector3(2, -12, 13 * side), Vector3(6, -20, 15 * side)]
		var root := 3.0 if _coat.has_short_horns else 4.4
		for index: int in range(1, points.size()):
			_brush.add(_limb(points[index - 1], points[index], lerpf(root, 0.6, (index - 1.0) / (points.size() - 1)), lerpf(root, 0.6, float(index) / (points.size() - 1))), _coat.horn)
		_brush.flush(_line)


func _paint_pig() -> void:
	var ear := _coat.ear if BeastCoat.has(_coat.ear) else _coat.shade
	_paint_jaw(Vector3(12, 6, 0), Vector3(21, 9, 0), 5.0, 3.6)
	_paint_skull([_ball(Vector3(4, 0, 0), Vector3(11, 11, 10.5)), _limb(Vector3(9, 1, 0), Vector3(23, 3.5, 0), 8.0, 5.0)], PackedVector2Array(), BeastCoat.NONE)
	_brush.draw(_ball(Vector3(25, 3.8, 0), Vector3(2.0, 5.2, 5.6)), _coat.muzzle, _line)
	_paint_nose(Vector3(26, 1.6, 0), 2.2, _coat.shade.darkened(0.35))
	_paint_eyes(Vector3(12, -4.2, 6.6), 0.62)
	for side: float in [-1.0, 1.0]:
		_paint_ear(Vector3(1, -8, 7 * side), Vector3(14, -7, 12 * side), 4.6, ear, _coat.ear_inside)


func _paint_tiger() -> void:
	var eye := Color("e8c04a") if not BeastCoat.has(_coat.eye) else _coat.eye
	for side: float in [-1.0, 1.0]:
		_paint_ear(Vector3(0, -9, 9 * side), Vector3(-2 + _get_ear_turn(), -18, 9.6 * side), 4.4, _coat.base, _coat.stripe)
	_paint_jaw(Vector3(14, 6, 0), Vector3(23, 9, 0), 6.0, 4.6)
	var skull := _paint_skull([_ball(Vector3(6, -1, 0), Vector3(13.5, 12.5, 13.5)), _limb(Vector3(12, 1, 0), Vector3(23, 3, 0), 9.0, 6.4)], _limb(Vector3(20, 4, 0), Vector3(26, 4, 0), 7.2, 7.0), _coat.belly)
	_paint_stripes(skull, [[-4.0, 9.0], [1.0, 7.0], [6.0, 4.0]], 1.8)
	_brush.fill(_ball(Vector3(28.4, -0.6, 0), Vector3(2.0, 1.8, 2.8)), BeastHead.NOSE)
	_paint_eyes(Vector3(15, -5.4, 7.2), 0.95, eye)


func _paint_cat() -> void:
	const EYE := Color("8fc15a")
	const INSIDE := Color("e6a3a0")
	_paint_jaw(Vector3(9, 3, 0), Vector3(15, 6, 0), 4.0, 2.8)
	var skull := _paint_skull([_ball(Vector3(3, -3, 0), Vector3(10.6, 10.4, 11)), _limb(Vector3(8, -1, 0), Vector3(14, 0, 0), 5.6, 4.0)], _ball(Vector3(15, 1.6, 0), Vector3(5, 5, 5.4)), _coat.belly)
	if BeastCoat.has(_coat.stripe):
		_paint_stripes(skull, [[-4.0, 7.0], [0.0, 6.0], [4.0, 3.0]], 1.5)
	_brush.fill(_ball(Vector3(17.6, -3.0, 0), Vector3(1.3, 1.1, 1.6)), BeastHead.NOSE)
	_paint_eyes(Vector3(9.4, -6.0, 6.0), 0.9, EYE, true)
	for side: float in [-1.0, 1.0]:
		_paint_ear(Vector3(-1, -10, 6.4 * side), Vector3(-2 + _get_ear_turn(), -23, 7.4 * side), 3.7, _coat.base, INSIDE)


# Across the brow, one behind the other: how far back, how wide.
func _paint_stripes(skull: PackedVector2Array, rows: Array, width: float) -> void:
	_brush.canvas.push_clip(skull)
	for row: Array in rows:
		var x: float = row[0]
		var half: float = row[1]
		var line := PackedVector2Array()
		for share: float in [-1.0, -0.5, 0.0, 0.5, 1.0]:
			line.append(_view.project(_at(x + 2.0 * absf(share), -13.0 + 4.0 * share * share, half * share)))
		_brush.trim(SideBrush.curve(line), _coat.stripe, width * _frame.kind.head_size)
	_brush.canvas.pop_clip(1)


func _paint_dog() -> void:
	var long := 25.0 + _coat.snout_length
	var thin := 3.8 - _coat.snout_thin * 0.7
	var tip := _coat.ear_tip if BeastCoat.has(_coat.ear_tip) else BeastCoat.NONE
	var end := _coat.mask if BeastCoat.has(_coat.mask) else _coat.belly
	_paint_jaw(Vector3(11, 4, 0), Vector3(long - 3.0, 7, 0), 4.6, 2.6)
	var skull := _paint_skull([_ball(Vector3(4, -2, 0), Vector3(11, 10.4, 10.4)), _limb(Vector3(9, 0, 0), Vector3(long, 2.4, 0), 6.6, thin)], AboveView.join([_limb(Vector3(17, 5, 0), Vector3(long + 4.0, 5, 0), 5.0, 5.0), _ball(Vector3(8, 8, 0), Vector3(9, 8, 12))]), end)
	if BeastCoat.has(_coat.crown):
		_brush.canvas.push_clip(skull)
		_brush.fill(_ball(Vector3(1, -11, 0), Vector3(9, 5, 7)), _coat.crown)
		_brush.canvas.pop_clip(1)
	_brush.fill(_ball(Vector3(long + 2.6, 0.4, 0), Vector3(2.2, 1.9, 2.3)), Color("2a1c28"))
	if BeastCoat.has(_coat.paint):
		for side: float in [-1.0, 1.0]:
			_brush.trim(_view.project_all(PackedVector3Array([_at(5, -7.4, 8.4 * side), _at(11, -7.0, 6.6 * side), _at(15, -4.4, 4.4 * side)])), _coat.paint, 2.2 * _frame.kind.head_size)
		_brush.fill(_ball(Vector3(9, -11.4, 0), Vector3(3.0, 1.4, 1.1)), _coat.paint)
	_paint_eyes(Vector3(11.4, -4.6, 6.2), 0.84, _coat.eye if BeastCoat.has(_coat.eye) else _DARK, _coat.has_slit_eyes)
	for side: float in [-1.0, 1.0]:
		if _coat.has_drooping_ears:
			_paint_ear(Vector3(-1, -8, 7.4 * side), Vector3(1, 3, 14.5 * side), 4.4, _coat.shade, BeastCoat.NONE)
			continue
		var high := -8.0 - _coat.ear_height * 0.72
		var end_at := Vector3(-4 + _get_ear_turn(), high, 7.2 * side)
		_paint_ear(Vector3(-1, -8, 6 * side), end_at, 4.0, _coat.base, _coat.ear_inside if BeastCoat.has(_coat.ear_inside) else _coat.shade)
		if BeastCoat.has(tip):
			_brush.fill(_limb(Vector3(-1, -8, 6 * side).lerp(end_at, 0.72), end_at, 2.2, 0.6), tip)
