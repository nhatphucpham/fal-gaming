class_name SideChildHead
extends SideHead
## A child's head: high forehead, plump cheeks, a small nose, big eyes set
## low, and hair in two buns, to the chin, or shaved with or without tufts.

const _BLUSH := Color("ff9285")
const _POLLEN := Color("ffe28a")
const _CUTS: Dictionary[SideLook.Hair, SideHairCut.Kind] = {
	SideLook.Hair.SHORT: SideHairCut.Kind.BOB, SideLook.Hair.TUFT: SideHairCut.Kind.BALD, SideLook.Hair.SHAVED: SideHairCut.Kind.BALD,
}
## Where the lock over the brow and the light in it lie, by view.
const _LOCKS: Dictionary[View, Array] = {
	View.SIDE: ["M9.4-18.38Q9.8-16.71 7.8-16.26Q3.4-15.8 2.4-18.08Q2.6-21.27 6.6-22.64Q8.8-20.82 9.4-18.38Z", "M4.6-19.6Q5.8-20.8 7-19.8"],
	View.QUARTER: ["M5.6-23.25Q.6-20.82 1.6-16.71Q3.6-15.19 5.6-15.8Q7.8-15.19 9.4-16.71Q9.8-20.51 5.6-23.25Z", "M3.6-20Q5.6-21.4 7.6-20"],
	View.FRONT: ["M0-23.55Q-5.8-20.82-4.4-16.56Q-2.2-14.89 0-15.65Q2.2-14.89 4.4-16.56Q5.8-20.82 0-23.55Z", "M-2.4-20.4Q0-22 2.2-20.6"],
}
const _FLOWERS: Dictionary[View, Vector2] = {View.SIDE: Vector2(-2.0, -19.4), View.QUARTER: Vector2(-3.6, -19.4), View.FRONT: Vector2(-7.2, -17.6)}

var _hair: SideLook.Hair


func _read_expression() -> SideExpression:
	return SideChildFace.read(_s)


func _prepare() -> void:
	const CALM: float = 0.55
	_hair = SideChildHair.get_cut(_s.look.hair)
	cut = SideHairCut.get_cut(_CUTS.get(_hair, SideHairCut.Kind.FRINGE))
	features.brow_width = 0.85
	features.has_lashes = true
	features.eye_size = 1.22
	_cheek_color = Color(_BLUSH, minf(1.0, CALM + 0.4 * _s.v[SidePose.PUFF]))


func _paint_under() -> void:
	match view:
		View.SIDE:
			_paint_bun(Vector2(3.8, -25.6), 3.9, Vector2(2.4, -22.8))
		View.QUARTER:
			_paint_bun(Vector2(6.0, -24.8), 3.8, Vector2(5.0, -22.0))
		_:
			_paint_bun(Vector2(-7.6, -25.0), 4.3, Vector2(-6.0, -21.8))
			_paint_bun(Vector2(7.6, -25.0), 4.3, Vector2(6.0, -21.8))


func _paint_bun(at: Vector2, radius: float, tie: Vector2) -> void:
	if _hair != SideLook.Hair.BUNS:
		return
	_put_shape(SideBrush.ellipse(at, Vector2(radius, radius * 0.92), 0.3), _s.colors[SidePalette.HAIR])
	_brush.trim(SideBrush.curve(PackedVector2Array([at + Vector2(-0.5, -0.1) * radius, at + Vector2(-0.05, -0.5) * radius, at + Vector2(0.5, -0.4) * radius])), _s.colors[SidePalette.HAIR_LIGHT], 0.9)
	_put_shape(SideBrush.ellipse(tie, Vector2(radius * 0.62, 1.5), (tie - at).angle() + PI / 2.0), _s.colors[SidePalette.RIBBON], 1.8)


func _paint_lower() -> void:
	if view == View.SIDE and SideChildFace.is_weeping(_s):
		_brush.canvas.push_clip(skull.face_side)
		SideChildFace.paint_running_tears(_brush, _s)
		_brush.canvas.pop_clip(1)


func _paint_strands() -> void:
	if cut.is_bald:
		return
	var light := _s.colors[SidePalette.HAIR_LIGHT]
	var has_buns := _hair == SideLook.Hair.BUNS
	match view:
		View.FRONT:
			_streak("M-6.2-20Q-4-22-.6-21.8M2.6-21.6Q5-21 6.4-19.2", light, 1.1)
		View.BACK:
			_streak("M-6.8-17.6Q-8-12-6.2-5M6.8-17.6Q8-12 6.2-5M-3.4-16Q-4.2-10-3-4M3.4-16Q4.2-10 3-4", light, 0.8)
			if has_buns:
				_streak("M0-24Q.8-14 0-2", light, 0.8)
		_:
			_streak("M-3.6-19Q-1.4-20.8 1-20.4M2.2-20.2Q4.2-19.8 5.6-18.4", light, 1.1)
			_streak("M-8.4-6.4Q-10.6-9.4-10-13", light, 0.7)
			if has_buns:
				_streak("M-5.6-5.4Q-6.4-3-9-2.6M-4.8-2.4Q-6-.4-8.2-.2", light, 0.6)


func _paint_over() -> void:
	if view == View.SIDE:
		_paint_bun(Vector2(-7.6, -25.0), 4.6, Vector2(-5.8, -21.6))
	elif view == View.QUARTER:
		_paint_bun(Vector2(-6.2, -25.0), 4.5, Vector2(-4.8, -21.7))
	if _hair == SideLook.Hair.TUFT:
		_paint_tuft()
	if _s.look.has_headband:
		SideHeadband.paint(self)
	if _s.look.has_flower and _hair == SideLook.Hair.SHORT and _FLOWERS.has(view):
		_paint_flower(_FLOWERS[view])


# A shaved head with a lock over the brow and one tied up on top.
func _paint_tuft() -> void:
	const TIE := Vector2(3.0, 1.4)
	var is_turned := view == View.FRONT or view == View.BACK
	var hair := _s.colors[SidePalette.HAIR]
	var top := "M-2.6-23.1Q-4-28.5-7.6-30.7Q-3-30.9-1.6-28.9Q-1-32.9 1.6-34.3Q1-30.5 2-28.9Q4.6-30.3 7.2-29.5Q3-27.5 2.6-23.1Z" if is_turned \
			else "M-4-22.9Q-5.6-28.5-10-30.9Q-5.2-31.1-3.2-29.1Q-2.6-32.9 .8-34.1Q-.2-30.5 1-28.9Q3.8-30.1 6-29.1Q1.8-27.3 1.2-23.1Z"
	_put_shape(SideOutline.read_shape(top), hair)
	_put_shape(SideBrush.ellipse(Vector2(0.0 if is_turned else -1.4, -23.9), TIE), _s.colors[SidePalette.RIBBON], 1.8)
	if view == View.BACK:
		return
	_put_shape(SideOutline.read_shape(_LOCKS[view][0]), hair, 1.8)
	_brush.trim(SideOutline.read_shape(_LOCKS[view][1]), _s.colors[SidePalette.HAIR_LIGHT], 0.9)


func _paint_flower(at: Vector2) -> void:
	const PETALS: int = 5
	for index: int in PETALS:
		_brush.add(SideBrush.dot(at + Vector2.from_angle(TAU * index / PETALS) * 1.9, 1.5), _s.colors[SidePalette.RIBBON])
	_brush.flush(1.4)
	_brush.fill(SideBrush.dot(at, 1.2), _POLLEN)
