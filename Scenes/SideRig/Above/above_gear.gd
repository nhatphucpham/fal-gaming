class_name AboveGear
extends RefCounted
## What a figure seen from above carries, sits on and stands at. Weapons and
## what hands hold are the side view's painters', since their joints are
## already moved; shields, tables and seats are solid things of their own.

const _WOOD := Color("8a4f3d")
const _TOP := Color("b9745a")
const _SEAT := Color("a8644a")
const _BAMBOO := Color("d8ac63")
const _IRON := Color("7a8092")
const _CHINA := Color("eaf6f0")
const _CLAY := Color("b4603f")
const _LINE: float = 2.6

var _a: AboveSubject
var _s: SideSubject
var _brush: SideBrush


func _init(subject: AboveSubject) -> void:
	_a = subject
	_s = subject.s
	_brush = subject.brush


## A weapon out of its scabbard, or any shaft.
func has_weapon() -> bool:
	return _s.v[SidePose.HOLD] > 0.0 or not _s.is_bare and _s.v[SidePose.SHEATHED] <= 0.0


## The weapon, and over it the hands on it.
func paint_weapon(dress: AboveDress) -> void:
	var is_shaft := _s.v[SidePose.HOLD] > 0.0
	if is_shaft:
		SideSpearPainter.paint(_brush, _s)
	else:
		SideGrip.paint_sword(_brush, _s)
	for side: int in [SideRig.FAR, SideRig.NEAR]:
		if SideGrip.holds(_s, side):
			SideGrip.paint_fist(_brush, _s, side)
		elif side == SideRig.NEAR or is_shaft and _s.v[SidePose.TWO] > 0.5:
			dress.paint_hand(side)


func paint_scabbard() -> void:
	SideGearPainter.paint_scabbard(_brush, _s, false)


## Of a sword that is put away. It stands out ahead of the hip, so it may be
## before a skirt that hides the scabbard.
func paint_sheathed_hilt() -> void:
	SideGrip.paint_sheathed(_brush, _s)


func paint_blade() -> void:
	SideGrip.paint_blade(_brush, _s)


func paint_held_hilt() -> void:
	SideGrip.paint_hilt(_brush, _s)
	SideGrip.paint_fist(_brush, _s, SideRig.NEAR)


func get_scabbard_depth() -> float:
	return (_a.get_depth(SideRig.MOUTH) + _a.get_depth(SideRig.SCABBARD_END)) / 2.0


func get_shield_depth() -> float:
	const BEHIND_BACK: float = 13.0
	var held := _a.view.get_depth(_a.joint(SideRig.WR, SideRig.FAR) + _a.solid.ahead * 3.0) + 2.0
	var slung := _a.view.get_depth(_a.solid.at[SideRig.NECK].lerp(_a.solid.at[SideRig.WAIST], 0.5) - _a.solid.ahead * BEHIND_BACK) + 6.0
	return lerpf(held, slung, _s.v[SidePose.SLUNG])


func paint_shield() -> void:
	SideShieldPainter.paint_disc(_brush, _s, _s.get_shield())


## Tables and seats grow out of the ground with the pose's SET.
func has_furniture() -> bool:
	return _s.v[SidePose.TABLE] != SideProps.Table.NONE and _s.v[SidePose.SET] > 0.02 and not _s.is_plain


## What it sits on; it is painted before the figure.
func paint_seat() -> void:
	if _s.seat != null:
		return
	match int(_s.v[SidePose.TABLE]):
		SideProps.Table.TEA, SideProps.Table.BOARD:
			_paint_table(Vector2(-15.0, 9.0), 9.0, 26.0, _SEAT, _WOOD)
		SideProps.Table.BENCH:
			paint_bench()


func paint_bench(half: float = 10.0) -> void:
	_paint_table(Vector2(-32.0, 10.0), half, 21.6, _BAMBOO, SideStoutTones.deepen(_BAMBOO, 0.3), 9)


func get_table_depth() -> float:
	return _a.view.get_depth(_stand(Vector3(44.0, 30.0, 0.0)))


## What stands before it.
func paint_table() -> void:
	match int(_s.v[SidePose.TABLE]):
		SideProps.Table.TEA:
			_paint_table(Vector2(32.0, 68.0), 15.0, 31.0, _TOP, _WOOD)
			_paint_pot(Vector3(50.0, 31.0, -2.0), _CHINA)
		SideProps.Table.BENCH:
			if _s.v[SidePose.SET] > 1.02 and _s.seat == null:
				_paint_table(Vector2(26.0, 58.0), 12.0, 24.6, _TOP, _WOOD)
				_paint_pot(Vector3(45.0, 24.6, -2.0), _CLAY)
				if int(_s.v[SidePose.PROP]) != SideProps.Held.CUP:
					_paint_cup(Vector3(33.0, 24.6, 4.0))
		SideProps.Table.DESK:
			_paint_board(17.0)
			_paint_desk_top()
		SideProps.Table.BOARD:
			_paint_board(23.0)
			if int(_s.v[SidePose.PROP]) == SideProps.Held.CUP:
				_paint_pot(Vector3(46.0, 38.0, -2.0), _CHINA)
			elif _s.v[SidePose.SET] > 1.02:
				for dish: Array in SideMeal.DISHES:
					_paint_dish(Vector3(dish[0], 38.0, dish[1]), dish[2], dish[3])
		SideProps.Table.BRAZIER:
			_paint_brazier()


func _paint_board(half: float) -> void:
	if _s.seat != null:
		_s.seat.paint_table.call(_brush)
	else:
		_paint_table(Vector2(14.0, 60.0), half, 38.0, _TOP, _WOOD)


# In the reference's units: x ahead, y up, z to the near side.
func _stand(point: Vector3) -> Vector3:
	var size := SideProps.SIZE * _s.frame.body.leg_scale
	var up := minf(_s.v[SidePose.SET], 1.0)
	return _s.frame.stand(Vector2(point.x, -point.y * up) * size, point.z * size)


func _see(points: Array[Vector3]) -> PackedVector2Array:
	var seen := PackedVector2Array()
	for point: Vector3 in points:
		seen.append(_a.view.project(_stand(point)))
	return seen


func _paint_table(ends: Vector2, half: float, high: float, top: Color, wood: Color, slats: int = 0) -> void:
	const THICK: float = 4.0
	const IN: float = 3.0
	for z: float in [-half + IN, half - IN]:
		for x: float in [ends.x + IN, ends.y - IN]:
			_brush.draw(_a.view.limb(_stand(Vector3(x, high - THICK, z)), _stand(Vector3(x, 0.0, z)), 1.7, 1.5), wood, _LINE)
	var board := _see([Vector3(ends.x, high, -half), Vector3(ends.y, high, -half), Vector3(ends.y, high, half), Vector3(ends.x, high, half)])
	var under := _see([Vector3(ends.x, high - THICK, -half), Vector3(ends.y, high - THICK, -half), Vector3(ends.y, high - THICK, half), Vector3(ends.x, high - THICK, half)])
	_brush.draw(AboveView.enclose(board + under), wood, _LINE)
	_brush.fill(board, top)
	_brush.line(board, SideBrush.INK, 1.0, true)
	for index: int in slats:
		var x := lerpf(ends.x, ends.y, (index + 1.0) / (slats + 1.0))
		_brush.trim(_see([Vector3(x, high, -half), Vector3(x, high, half)]), wood, 0.8)
	if slats == 0:
		for z: float in [-half * 0.4, half * 0.35]:
			_brush.trim(_see([Vector3(ends.x + 4.0, high, z), Vector3(ends.y - 6.0, high, z)]), SideStoutTones.deepen(top, 0.14), 0.8)


func _paint_pot(at: Vector3, color: Color) -> void:
	var middle := _stand(at + Vector3(0.0, 5.0, 0.0))
	_brush.draw(_a.view.limb(middle, _stand(at + Vector3(9.4, 7.6, 0.0)), 1.6, 1.0), color, _LINE)
	_brush.draw(_a.view.ball(middle, Basis.from_scale(Vector3(6.2, 5.0, 6.2))), color, _LINE)
	_brush.draw(_a.view.ball(_stand(at + Vector3(0.0, 9.4, 0.0)), Basis.from_scale(Vector3(3.4, 1.2, 3.4))), color, 1.8)
	_brush.draw(_a.view.dot(_stand(at + Vector3(0.0, 11.0, 0.0)), 1.2), color, 1.8)


func _paint_cup(at: Vector3) -> void:
	var foot := _ring(at, 1.8)
	var rim := _ring(at + Vector3(0.0, 4.0, 0.0), 3.0)
	_brush.draw(AboveView.enclose(foot + rim), _CHINA, 2.0)
	_brush.fill(_ring(at + Vector3(0.0, 4.0, 0.0), 2.2), Color("9a7a48"))


func _paint_dish(at: Vector3, radius: float, food: Color) -> void:
	const HIGH: float = 2.6
	var rim := _ring(at + Vector3(0.0, HIGH, 0.0), radius)
	_brush.draw(AboveView.enclose(_ring(at, radius * 0.6) + rim), _CHINA, 2.0)
	_brush.fill(_ring(at + Vector3(0.0, HIGH, 0.0), radius * 0.72), food)


func _ring(at: Vector3, radius: float) -> PackedVector2Array:
	return _a.view.project_all(AboveView.ring(_stand(at), Vector3(radius, 0.0, 0.0), Vector3(0.0, 0.0, radius), 14))


func _paint_desk_top() -> void:
	const HIGH: float = 38.2
	if int(_s.v[SidePose.PROP]) != SideProps.Held.SHEET:
		_brush.draw(_see([Vector3(17.0, HIGH, -12.0), Vector3(39.0, HIGH, -12.0), Vector3(39.0, HIGH, 12.0), Vector3(17.0, HIGH, 12.0)]), Color("fffaf0"), 1.8)
		var corner := _see([Vector3(28.0, HIGH, 0.0), Vector3(29.0, HIGH, 0.0), Vector3(28.0, HIGH, 1.0)])
		_brush.canvas.push_clip(_see([Vector3(17.0, HIGH, -12.0), Vector3(39.0, HIGH, -12.0), Vector3(39.0, HIGH, 12.0), Vector3(17.0, HIGH, 12.0)]))
		SideWriting.paint(_brush, Transform2D((corner[1] - corner[0]) * 0.52, (corner[2] - corner[0]) * 0.8, corner[0]), _s.v[SidePose.WORD])
		_brush.canvas.pop_clip(1)
	_brush.draw(_see([Vector3(44.0, HIGH, -11.0), Vector3(52.0, HIGH, -11.0), Vector3(52.0, HIGH, -1.0), Vector3(44.0, HIGH, -1.0)]), Color("4a4456"), 2.0)
	_brush.fill(_ring(Vector3(48.0, HIGH, -5.0), 2.6), Color("1c1626"))
	_brush.draw(AboveView.enclose(_ring(Vector3(51.0, HIGH, 9.0), 2.6) + _ring(Vector3(51.0, HIGH + 9.0, 9.0), 2.8)), Color("5b9c86"), 2.0)
	_brush.fill(_ring(Vector3(51.0, HIGH + 9.0, 9.0), 1.9), Color("2b4f45"))


func _paint_brazier() -> void:
	const AT: float = 66.0
	for turn: int in 3:
		var way := Vector2.from_angle(TAU * turn / 3.0 + 0.5) * 8.0
		_brush.draw(_a.view.limb(_stand(Vector3(AT + way.x * 0.4, 20.0, way.y * 0.4)), _stand(Vector3(AT + way.x, 0.0, way.y)), 1.6, 1.4), SideStoutTones.deepen(_IRON, 0.2), _LINE)
	var rim := _ring(Vector3(AT, 30.0, 0.0), 12.0)
	_brush.draw(AboveView.enclose(rim + _ring(Vector3(AT, 19.0, 0.0), 5.0)), _IRON, _LINE)
	_brush.fill(_ring(Vector3(AT, 30.0, 0.0), 9.6), Color("3a2a30"))
	_brush.line(_ring(Vector3(AT, 30.0, 0.0), 9.6), SideBrush.INK, 1.0, true)
	if _s.v[SidePose.USE] > 0.02:
		var fire := SideLight.State.new()
		fire.age = _s.frame.light.age
		var at := _a.view.project(_stand(Vector3(AT, 28.0, 0.0)))
		_brush.canvas.fill_glow(at, 60.0 * _s.v[SidePose.USE], Color(SideLight.FIRE[1], 0.4))
		SideLight.paint_fire(_brush.canvas, at, fire, 1.5 * _s.v[SidePose.USE])
