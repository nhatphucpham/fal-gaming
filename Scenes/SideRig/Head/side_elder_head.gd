class_name SideElderHead
extends SideHead
## An old head: his is lean, bald in front, with a small topknot, bushy
## brows and a long beard; hers is round, hair combed back into a knot at the
## nape. A turban or a kerchief goes over either. Wrinkles are dark skin,
## never ink.

const _WRINKLES: Dictionary[View, String] = {
	View.SIDE: "M8.8-7Q7.2-5.8 7.2-4.2M4-11.8L2.7-12.4M4-10.8L2.6-10.6", View.QUARTER: "M4.6-7Q3-5.8 2.8-4M.2-11.8L-1.1-12.4M.2-10.8L-1.2-10.6",
	View.FRONT: "M-2.4-7.2Q-3.8-6-3.9-4M2.4-7.2Q3.8-6 3.9-4M-6.6-11.8L-7.8-12.4M-6.6-10.8L-7.9-10.6M6.6-11.8L7.8-12.4M6.6-10.8L7.9-10.6",
}
const _FOREHEADS: Dictionary[View, String] = {
	View.SIDE: "M4.4-18.6Q6.8-19.4 8.4-18.4M3.8-20.6Q6-21.4 7.4-20.4", View.QUARTER: "M2.6-18.6Q5.4-19.6 8-18.6M2.8-20.6Q5.2-21.4 7.2-20.6", View.FRONT: "M-4.2-18.6Q0-19.6 4.2-18.6M-3.2-20.6Q0-21.4 3.2-20.6",
}
## Middle and half size: his on top, hers at the nape.
const _TOPKNOTS: Dictionary[View, Vector2] = {View.SIDE: Vector2(-5.0, -26.8), View.QUARTER: Vector2(-3.4, -26.8), View.FRONT: Vector2(0.0, -27.0), View.BACK: Vector2(0.0, -27.0)}
const _TOPKNOT_SIZE := Vector2(4.3, 3.7)
const _LOW_KNOTS: Dictionary[View, Array] = {
	View.SIDE: [Vector2(-14.6, -7.0), Vector2(4.8, 4.5)], View.QUARTER: [Vector2(-12.0, -6.4), Vector2(4.8, 4.5)], View.BACK: [Vector2(0.0, -7.0), Vector2(5.2, 4.8)],
}
const _THREAD: float = 0.85

var _is_man: bool
var _is_veiled: bool
var _has_beard: bool


func _read_expression() -> SideExpression:
	return SideElderFace.read(_s)


func _prepare() -> void:
	_is_man = SideElderFace.is_man(_s)
	_is_veiled = SideHat.hides_hair(_s.look.hat)
	_has_beard = _s.look.has_beard and view != View.BACK and not _s.strands[SideStrands.BEARD].is_empty()
	cut = SideHairCut.get_cut(_get_kind())
	features.has_bags = true
	features.brow_width = 1.6 if _is_man else 1.1
	features.brow_color = _s.colors[SidePalette.HAIR if _is_man else SidePalette.HAIR_LIGHT]
	features.has_brow_edge = _is_man
	features.hides_mouth = _has_beard


# Under a turban, or cut short, he has a ring of hair left.
func _get_kind() -> SideHairCut.Kind:
	if not _is_man:
		return SideHairCut.Kind.PARTED
	var has_ring := not SideHat.is_bare_topped(_s.look.hat) or _s.look.hair in [SideLook.Hair.SHAVED, SideLook.Hair.CROPPED, SideLook.Hair.SHORT]
	return SideHairCut.Kind.RING if has_ring else SideHairCut.Kind.RECEDING


func _hides_top() -> bool:
	return super() and _s.look.hat != SideLook.Hat.TURBAN


func get_hat() -> SideLook.Hat:
	return SideLook.Hat.NONE if _s.look.hat == SideLook.Hat.TURBAN else super()


func _get_dip() -> float:
	const DEEPEST: float = 2.4
	return clampf(rad_to_deg(_s.frame.head_turn) / 30.0, -0.7, 0.9) * DEEPEST


func _get_nape_color() -> Color:
	return _s.colors[SidePalette.HAIR_LIGHT]


func paint() -> void:
	super()
	if not _has_beard:
		return
	SideElderBeard.paint(_brush, _s, self)
	_move(get_place())
	if expression.mouth != SideExpression.Mouth.REST and not _s.is_plain:
		_paint_mouth(skull.face_side)
	_put_shape(SideElderBeard.get_moustache(view), _s.colors[SidePalette.HAIR], 1.7)
	_brush.canvas.transform = _brush.place


func _paint_under() -> void:
	if view != View.BACK:
		_paint_knots()


func _paint_knots() -> void:
	if _is_veiled:
		return
	if not _is_man:
		if _LOW_KNOTS.has(view):
			_paint_knot(_LOW_KNOTS[view][0], _LOW_KNOTS[view][1])
	elif _get_kind() == SideHairCut.Kind.RECEDING:
		_paint_knot(_TOPKNOTS[view], _TOPKNOT_SIZE)


func _paint_cloth() -> void:
	if _s.look.hat == SideLook.Hat.TURBAN:
		SideElderHat.paint_turban(self)
	else:
		super()


# A knot of hair, with a pin through it.
func _paint_knot(at: Vector2, size: Vector2) -> void:
	var pin := PackedVector2Array([at + Vector2(-size.x - 2.4, 1.6), at + Vector2(size.x + 2.2, -1.8)])
	_brush.trim(pin, SidePalette.INK, 3.2)
	_brush.trim(pin, _s.colors[SidePalette.RIBBON], 1.4)
	var knot := SideBrush.ellipse(at, size)
	_put_shape(knot, _s.colors[SidePalette.HAIR])
	_brush.canvas.push_clip(knot)
	_brush.fill(PackedVector2Array([at - size - Vector2(1.0, 0.0), at + Vector2(-size.x * 0.4, -size.y * 0.1), at + Vector2(size.x * 0.4, size.y * 0.5), at + size, at + Vector2(-size.x - 1.0, size.y + 1.0)]), _s.colors[SidePalette.HAIR_LIGHT])
	_brush.canvas.pop_clip(1)
	_brush.trim(SideBrush.curve(PackedVector2Array([at + size * Vector2(-0.5, -0.1), at + size * Vector2(0.0, -0.45), at + size * Vector2(0.6, -0.2)])), Color.WHITE, 0.9)


func _paint_on_face() -> void:
	const FINE: float = 0.7
	var dark := _s.colors[SidePalette.SKIN_DARK]
	var paths: Array[String] = [_WRINKLES[view]]
	if _is_man:
		paths.append(_FOREHEADS[view])
	elif view == View.SIDE:
		paths.append("M2.8-2.9Q4.6-1.8 6.6-2.2")
	for path: String in paths:
		for line: PackedVector2Array in SideOutline.read(path):
			_brush.trim(line, dark, FINE)


func _paint_strands() -> void:
	if _is_veiled:
		return
	var shade := _s.colors[SidePalette.HAIR_LIGHT]
	var hair: Array[PackedVector2Array] = [cut.side, cut.quarter, cut.front, cut.back][view]
	if view == View.FRONT and _is_man:
		return
	_brush.canvas.push_clip(hair[0])
	match view:
		View.FRONT:
			_streak("M-1-23.6Q-5.4-19.6-9.4-15M1-23.6Q5.4-19.6 9.4-15", shade, _THREAD)
		View.BACK:
			_brush.fill(SideOutline.read_shape("M-12-20Q-9-8-3-3Q3-.4 9-1L8 4L-13 4Z"), shade)
			_streak("M-2.6-23Q-6.4-14-2.6-3M2.6-23Q6.4-14 2.6-3M-7-19Q-9-12-6.4-4M7-19Q9-12 6.4-4", shade, _THREAD)
		_:
			_brush.fill(turn_path("M-14-17Q-10-9-5.4-6.4L-3 3L-14 3Z")[0], shade)
			if not _is_man:
				_streak("M8-18.6Q1-20.6-5-16Q-9.6-12-11-8M3-23.4Q-5-22.6-10-14", shade, _THREAD)
			elif _get_kind() == SideHairCut.Kind.RECEDING:
				_streak("M-1-15Q-4-19.4-4.6-23.6M-5-14.6Q-8.6-18-6.4-23", shade, _THREAD)
	_brush.canvas.pop_clip(1)


func _paint_over() -> void:
	if view == View.BACK:
		_paint_knots()
	elif not _is_man and view != View.FRONT:
		_put_shape(SideBrush.dot(Vector2(-6.4 if view == View.QUARTER else -3.1, -6.4), 0.9), _s.colors[SidePalette.RIBBON], 1.4)
	if _s.look.hat == SideLook.Hat.TURBAN:
		SideElderHat.paint_turban(self)
	elif _s.look.has_headband:
		SideHeadband.paint(self)
