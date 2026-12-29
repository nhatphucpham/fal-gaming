class_name SideFurniture
extends RefCounted
## A writing desk with paper, ink and brushes, a low tea table with its pot,
## a stool, and a brazier to light. They grow out of the ground with the pose's SET.
## [codeblock]
## SideFurniture.paint_table(brush, subject)
## [/codeblock]

const _LEG := Color("7a4436")
const _FRAME := Color("8a4f3d")
const _TOP := Color("b9745a")
const _EDGE := Color("a05c47")
const _SEAT := Color("a8644a")
const _CHINA := Color("eaf6f0")
const _BLUE := Color("4c8fb4")
const _IRON := Color("7a8092")
const _IRON_DARK := Color("5b6070")
const _LINE: float = 2.5
const _STOOL_X: float = -3.0


static func paint_table(brush: SideBrush, s: SideSubject) -> void:
	var v := s.v
	var is_tea := v[SidePose.TABLE] == SideProps.Table.TEA
	var before := _set_up(brush, s)
	if v[SidePose.TABLE] == SideProps.Table.BRAZIER:
		_paint_brazier(brush, s)
	elif is_tea:
		_paint_board(brush, Vector2(34.0, 70.0), -31.0, Vector2(5.0, 4.0))
		_paint_tea(brush, -31.0)
	else:
		if s.seat != null:
			brush.canvas.transform = before
			s.seat.paint_table.call(brush)
			_set_up(brush, s)
		else:
			_paint_board(brush, Vector2(14.0, 60.0), -38.0, Vector2(9.0, 6.0))
		_paint_paper(brush, v, SideWriting.DESK)
		_paint_ink(brush, v[SidePose.PROP] == SideProps.Held.BRUSH)
	brush.canvas.transform = before


## Seen along the way the figure looks: a table with room before it, what is
## on it turned to who sits there.
static func paint_end_on(brush: SideBrush, s: SideSubject) -> void:
	const PAPER_X: float = 34.0
	const PAPER := Vector2(0.62, 0.9)
	const INK := Vector3(30.0, SideBoard.HEIGHT, -15.0)
	const INK_FOOT := Vector2(50.0, -41.0)
	const FIRE_X: float = 66.0
	var view := SideBoard.View.of(s)
	var before := brush.canvas.transform
	if s.v[SidePose.TABLE] == SideProps.Table.BRAZIER:
		_set_up(brush, s)
		var way := view.see(Vector3(FIRE_X, 0.0, 0.0)) / view.size
		brush.canvas.transform = brush.canvas.transform.translated_local(way - Vector2(FIRE_X, 0.0))
		_paint_brazier(brush, s)
		brush.canvas.transform = before
		return
	SideBoard.paint_table(brush, s)
	if s.v[SidePose.TABLE] != SideProps.Table.DESK:
		return
	var middle := view.see(Vector3(PAPER_X, SideBoard.HEIGHT, 0.0))
	var right := view.see(Vector3(PAPER_X, SideBoard.HEIGHT, 1.0)) - middle
	var ahead := view.see(Vector3(PAPER_X + 1.0, SideBoard.HEIGHT, 0.0)) - middle
	_paint_paper(brush, s.v, Transform2D(right * PAPER.x, -ahead * PAPER.y, middle))
	brush.canvas.transform = before * Transform2D(Vector2(view.size, 0.0), Vector2(0.0, view.size * view.up), view.see(INK)).translated_local(-INK_FOOT)
	_paint_ink(brush, s.v[SidePose.PROP] == SideProps.Held.BRUSH)
	brush.canvas.transform = before


static func paint_stool(brush: SideBrush, s: SideSubject) -> void:
	var before := _set_up(brush, s)
	brush.canvas.transform = brush.canvas.transform.translated_local(Vector2(_STOOL_X * absf(s.frame.cosine), 0.0))
	for side: float in [-1.0, 1.0]:
		brush.draw(PackedVector2Array([Vector2(9 * side, -22), Vector2(10.4 * side, 2), Vector2(7.4 * side, 2), Vector2(5.4 * side, -22)]), _FRAME, _LINE)
	brush.draw(_box(-9, -10, 18, 2.6), _FRAME, _LINE)
	brush.draw(_box(-12, -26, 24, 4.6), _SEAT, _LINE)
	brush.canvas.transform = before


## The teapot alone; `place`: where its foot stands.
static func paint_pot(brush: SideBrush, place: Transform2D) -> void:
	const FOOT := Vector2(52.0, -34.4)
	var before := brush.canvas.transform
	brush.canvas.transform = before * place.translated_local(-FOOT)
	_paint_tea(brush, -31.0)
	brush.canvas.transform = before


# Returns the canvas's transform to put back.
static func _set_up(brush: SideBrush, s: SideSubject) -> Transform2D:
	var before := brush.canvas.transform
	var size := SideProps.SIZE * s.frame.body.leg_scale
	brush.canvas.transform = before * Transform2D(Vector2(size, 0.0), Vector2(0.0, size * minf(s.v[SidePose.SET], 1.0)), Vector2.ZERO)
	return before


# `ends`: from and to; `size`: how deep the top looks, how high the frame.
static func _paint_board(brush: SideBrush, ends: Vector2, y: float, size: Vector2) -> void:
	for x: float in [ends.x + 2.0, ends.y - 5.0]:
		brush.draw(_box(x, y, 3.4, 3.0 - y), _LEG, _LINE)
	brush.draw(_box(ends.x + 3.0, y + 1.0, ends.y - ends.x - 6.0, size.y), _FRAME, _LINE)
	brush.draw(PackedVector2Array([Vector2(ends.x, y), Vector2(ends.x + 5.0, y - size.x), Vector2(ends.y + 3.0, y - size.x), Vector2(ends.y, y)]), _TOP, _LINE)
	brush.draw(_box(ends.x - 0.6, y - 0.4, ends.y - ends.x + 1.2, 3.2), _EDGE, _LINE)


static func _paint_tea(brush: SideBrush, y: float) -> void:
	var handle := ShapeCanvas.smooth([Vector2(45.8, -37), Vector2(42.6, -38.6), Vector2(42.6, -41.4), Vector2(45.8, -43)], 8)
	brush.line_around(handle, 1.1, 2.1)
	brush.trim(handle, _CHINA, 1.1)
	brush.draw(PackedVector2Array([Vector2(58, -39), Vector2(61.6, -39.8), Vector2(63.6, -43), Vector2(61.4, -43.4), Vector2(60, -41.8), Vector2(57, -41.6)]), _CHINA, _LINE)
	brush.draw(ShapeCanvas.smooth([Vector2(46, y - 3.4), Vector2(46.2, -41), Vector2(48.6, -44.2), Vector2(52, -45), Vector2(55.8, -44.2), Vector2(58, -41), Vector2(58, y - 3.4)], 8), _CHINA, _LINE)
	brush.draw(ShapeCanvas.smooth([Vector2(49, -45), Vector2(50.6, -46.8), Vector2(52.4, -47.2), Vector2(54, -46.6), Vector2(55, -45)], 8), _CHINA, _LINE)
	brush.trim(ShapeCanvas.smooth([Vector2(46.6, -39), Vector2(52, -38), Vector2(57.4, -39)], 8), _BLUE, 1.0)


static func _paint_paper(brush: SideBrush, v: PackedFloat32Array, place: Transform2D) -> void:
	if v[SidePose.PROP] == SideProps.Held.SHEET:
		return
	brush.draw(place * PackedVector2Array([Vector2(-20, -11), Vector2(20, -11), Vector2(20, 11.4), Vector2(-20, 11.4)]), Color("fffaf0"), 1.8)
	SideWriting.paint(brush, place, v[SidePose.WORD])


static func _paint_brazier(brush: SideBrush, s: SideSubject) -> void:
	const AT: float = 66.0
	for side: float in [-1.0, 1.0]:
		brush.draw(PackedVector2Array([Vector2(AT + 3.0 * side, -20), Vector2(AT + 9.0 * side, 2), Vector2(AT + 6.4 * side, 2), Vector2(AT + 0.6 * side, -20)]), _IRON_DARK, _LINE)
	brush.draw(ShapeCanvas.smooth([Vector2(AT - 11, -28), Vector2(AT - 8, -20.5), Vector2(AT, -17), Vector2(AT + 8, -20.5), Vector2(AT + 11, -28)], 8), _IRON, _LINE)
	brush.draw(_box(AT - 12.4, -30, 24.8, 3.4), _IRON.lightened(0.2), _LINE)
	brush.fill(SideBrush.ellipse(Vector2(AT, -30), Vector2(9.6, 1.5)), Color("3a2a30"))
	if s.v[SidePose.USE] > 0.02:
		var fire := SideLight.State.new()
		fire.age = s.frame.light.age
		brush.canvas.fill_glow(Vector2(AT, -38), 60.0 * s.v[SidePose.USE], Color(SideLight.FIRE[1], 0.4))
		SideLight.paint_fire(brush.canvas, Vector2(AT, -27), fire, 1.5 * s.v[SidePose.USE])


static func _paint_ink(brush: SideBrush, is_brush_taken: bool) -> void:
	brush.draw(PackedVector2Array([Vector2(41.6, -41.2), Vector2(42.6, -45), Vector2(50, -45), Vector2(50.4, -41.2)]), Color("4a4456"), 2.0)
	brush.fill(SideBrush.ellipse(Vector2(46.2, -43.7), Vector2(2.8, 0.9)), Color("1c1626"))
	if not is_brush_taken:
		brush.line_around(PackedVector2Array([Vector2(56, -44), Vector2(55.4, -60)]), 1.2, 1.8)
		brush.trim(PackedVector2Array([Vector2(56, -44), Vector2(55.4, -60)]), Color("c98d4e"), 1.2)
	brush.draw(PackedVector2Array([Vector2(53.4, -41), Vector2(53.6, -50), Vector2(58.6, -50), Vector2(58.8, -41)]), Color("5b9c86"), 2.0)


static func _box(x: float, y: float, width: float, height: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(x, y), Vector2(x + width, y), Vector2(x + width, y + height), Vector2(x, y + height)])
