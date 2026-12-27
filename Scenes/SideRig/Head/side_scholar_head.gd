class_name SideScholarHead
extends SideHead
## A slender man's head: a slightly square jaw, clear brows, hair swept
## back into a topknot, half up or in a high tail, a scholar's cap or a
## turban.

const _HATS: Dictionary[SideLook.Hat, Array] = {
	## Outline, fold, shine and shade from the side, then turned.
	SideLook.Hat.CAP: [
		"M9.7-17Q-.53-21.4-12.96-14.4Q-14.61-19.6-14.39-26Q-11.97-29-4.27-29.2Q4.53-29.4 8.49-26.8Q10.25-22 9.7-17Z", "M9.59-21Q-.97-25.4-13.73-18.8",
		"M1.23-27.2Q5.19-27 6.73-25.4", "M-15.27-10.6L-15.27-32.6L-6.91-32.6Q-9.77-24.6-8.01-14.6Z",
		"M-10.15-15.8Q0-20.2 10.15-15.8Q10.9-21.6 9.21-26.8Q0-30.6-9.21-26.8Q-10.9-21.6-10.15-15.8Z", "M-10.34-20Q0-24.4 10.34-20",
		"M2.82-27.6Q6.02-27.2 7.33-25.8", "M-11.28-13L-11.28-33L-5.26-33Q-7.52-24-6.2-15Z"],
	SideLook.Hat.TURBAN: [
		"M10.25-16Q-.31-20-12.41-12.4Q-14.61-16-13.51-19.2Q-3.17-27 9.37-22.6Q11.57-19.4 10.25-16Z", "M10.69-18.6Q-.97-23.2-13.51-15.2M10.25-20.8Q-.97-25.2-13.51-17.6",
		"M3.43-22.6Q6.73-22.2 8.49-21.2", "M-15.27-8.6L-15.27-24.6L-7.57-24.6Q-9.77-18.6-8.23-12.6Z",
		"M-10.15-15.2Q0-19.8 10.15-15.2Q11.66-18.4 10.15-21.2Q0-26.4-10.15-21.2Q-11.66-18.4-10.15-15.2Z", "M-10.72-17.2Q-3.76-20.2 1.88-21.6M10.72-17.2Q3.76-20.2-1.88-21.6M-10.34-19.4Q-4.7-21.8-.94-23.2M10.34-19.4Q4.7-21.8 .94-23.2",
		"M3.76-23.4Q6.58-22.8 8.08-21.8", "M-12.22-11L-12.22-25L-6.02-25Q-7.9-19-6.58-14Z"],
}
const _FORELOCKS: Dictionary[View, String] = {
	View.SIDE: "M3.4-20.4Q9.8-19.6 9.7-12.4Q8.6-13.8 6.8-15.4Q7-13.6 6-12.4Q4.2-15.8 3.4-20.4Z", View.QUARTER: "M4.4-20.6Q10.2-19.6 9.9-11.8Q8.8-13.8 7.2-15.4Q7.2-13.6 6.4-12.2Q4.8-15.8 4.4-20.6Z",
	View.FRONT: "M-1-20.6Q5-19.6 5.2-11.6Q3.6-14 1.8-15.2Q1.6-13.6 .6-12.4Q-1-16-1-20.6Z",
}
## Where the topknot sits, by view.
const _KNOT_X: Dictionary[View, float] = {View.SIDE: -4.6, View.QUARTER: -3.4, View.FRONT: 0.0, View.BACK: 0.0}
const _CLOSE_CUTS: Array[SideLook.Hair] = [SideLook.Hair.SHORT, SideLook.Hair.CROPPED, SideLook.Hair.SHAVED]


func _prepare() -> void:
	cut = SideHairCut.get_cut(SideHairCut.Kind.BALD if _s.look.hair == SideLook.Hair.SHAVED else SideHairCut.Kind.SWEPT)
	features.brow_width = 1.05
	_cheek_color = Color(SidePalette.BLUSH, 0.2)


func _get_dip() -> float:
	return _get_nod() * (-0.02 if view == View.BACK else 0.05)


func _is_capped() -> bool:
	return _s.look.hat == SideLook.Hat.CAP


func _paint_under() -> void:
	if view != View.BACK:
		_paint_knot()


# Where all hair comes together on top: tied for a tail, else a knot with a
# pin through a small crown. A cap covers it.
func _paint_knot() -> void:
	const HEIGHT: float = -27.0
	if _is_capped() or _s.look.hair in _CLOSE_CUTS:
		return
	if _s.look.hair == SideLook.Hair.PONYTAIL:
		_paint_tail_root()
		return
	var at := Vector2(_KNOT_X[view], HEIGHT + (1.2 if _s.look.hat == SideLook.Hat.TURBAN else 0.0))
	var gold := _s.colors[SidePalette.GOLD]
	_put_shape(SideBrush.ellipse(at, Vector2(4.1, 3.7)), _s.colors[SidePalette.HAIR])
	_brush.trim(PackedVector2Array([at + Vector2(-2.0, -0.8), at + Vector2(0.0, -1.9), at + Vector2(2.2, -1.4)]), _s.colors[SidePalette.HAIR_LIGHT], 0.9)
	var pin := PackedVector2Array([at + Vector2(-7.6, 1.4), at + Vector2(7.4, -0.4)])
	_brush.trim(pin, SidePalette.INK, 3.0)
	_brush.trim(pin, gold, 1.4)
	_put_shape(SideBrush.shifted(SideOutline.read_shape("M-3.6 4.6L-4 1.4Q0 2.8 4 1.4L3.6 4.6Q0 5.6-3.6 4.6Z"), at), gold)


func _paint_tail_root() -> void:
	var is_turned := view == View.FRONT or view == View.BACK
	var at := Vector2(0.0, -23.8) if is_turned else Vector2(-8.4 if view == View.QUARTER else -10.2, -20.8)
	_put_shape(SideBrush.ellipse(at, Vector2(3.4, 3.2) if is_turned else Vector2(3.2, 3.0)), _s.colors[SidePalette.HAIR])
	var tie := SideBrush.shifted(SideOutline.read_shape("M-3 1Q0 2.2 3 1" if is_turned else "M-2.6-1.8Q-.2 0-2.4 2.4"), at)
	if not is_turned:
		_brush.trim(tie, SidePalette.INK, 3.6)
	_brush.trim(tie, _s.colors[SidePalette.RIBBON], 2.0)


func _paint_lower() -> void:
	if not _s.look.has_beard:
		return
	var hair := _s.colors[SidePalette.HAIR]
	if view == View.SIDE:
		_put("M9.4-3.2Q10.2 4 7.2 8.4Q5.4 4.2 4.4-1.4Q7.4-1 9.4-3.2Z", hair)
		_streak("M6.8-6.1Q8.6-6.9 10-6", hair, 1.0)
		return
	var is_quarter := view == View.QUARTER
	_put_shape(_get_front("M-3.8-2.4Q0-.8 3.8-2.4Q2.8 6 0 8.4Q-2.8 6-3.8-2.4Z", is_quarter)[0], hair)
	for part: PackedVector2Array in _get_front("M-3-5.2Q-1.4-6.8 0-6.2Q1.4-6.8 3-5.2", is_quarter):
		_brush.trim(part, hair, 1.0)


func _paint_strands() -> void:
	if cut.is_bald:
		return
	var light := _s.colors[SidePalette.HAIR_LIGHT]
	match view:
		View.FRONT:
			if not _is_capped():
				_streak("M-6.2-18.8Q-4-21.8-.4-22M3-21.6Q5.6-20.6 6.9-18.4", light, 1.0)
		View.BACK:
			_streak("M-6.6-12Q-7.4-7-5.4-3M6.6-12Q7.4-7 5.4-3M-3-10Q-3.4-6-2.4-2M3-10Q3.4-6 2.4-2", light, 0.8)
			if not _is_capped():
				_streak("M-6.4-15Q-5-20-2-22M6.4-15Q5-20 2-22", light, 0.8)
		_:
			_streak("M-5.6-5.4Q-6.4-3-9-2.6M-4.8-2.4Q-6-.4-8.2-.2M-8.4-6.4Q-10.6-9.4-10-13", light, 0.65)
			if not _is_capped():
				_streak("M-9-19Q-5-22.4 1.6-21.8M-7-17Q-2-20.4 4.6-19.4", light, 0.9)
	if _FORELOCKS.has(view) and _s.look.hat == SideLook.Hat.NONE and _s.look.hair in [SideLook.Hair.PONYTAIL, SideLook.Hair.SHORT, SideLook.Hair.CROPPED]:
		_put_shape(SideOutline.read_shape(_FORELOCKS[view]), _s.colors[SidePalette.HAIR], 1.2)


func _paint_over() -> void:
	if view == View.BACK:
		_paint_knot()
	if _HATS.has(_s.look.hat):
		_paint_hat(_HATS[_s.look.hat])
	if _s.look.has_headband:
		_paint_headband()


func _paint_hat(paths: Array) -> void:
	var from := 4 if view == View.FRONT or view == View.BACK else 0
	var outline: PackedVector2Array = turn_path(paths[from])[0]
	_put_shape(outline, _s.colors[SidePalette.HAT])
	if _s.is_plain:
		return
	_brush.canvas.push_clip(outline)
	_brush.fill(turn_path(paths[from + 3])[0], _s.colors[SidePalette.HAT_DARK])
	_streak(paths[from + 1], _s.colors[SidePalette.HAT_DARK], 1.0)
	_brush.canvas.pop_clip(1)
	_streak(paths[from + 2], _s.colors[SidePalette.HAT_LIGHT], 1.2)
	if not _is_capped() or view == View.SIDE:
		return
	if view == View.BACK:
		_put_shape(SideBrush.ellipse(Vector2(0.0, -16.2), Vector2(2.5, 1.7)), _s.colors[SidePalette.RIBBON])
	else:
		var jade := SideOutline.read_shape("M0-22.2L1.8-19.6L0-17L-1.8-19.6Z")
		_put_shape(SideBrush.shifted(jade, Vector2(6.0 if view == View.QUARTER else 0.0, 0.0)), _s.colors[SidePalette.JADE], 1.8)
