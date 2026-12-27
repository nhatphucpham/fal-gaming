class_name SideStoutHead
extends SideHead
## A round head with full cheeks, a double chin, a big nose, heavy brows
## and bags under the eyes; the hair up in a knot or shaved, with a
## moustache, and a cloth or a rich man's cap from SideStoutHat.

const _BALD_BROW := Color("6b4433")
const _MOUSTACHES: Dictionary[View, String] = {
	View.SIDE: "M10.4-7.2Q8.2-8 5.8-6.4Q4.2-5.2 2-5.8Q3.2-4 5.8-4.6Q8.2-5.2 10.6-6Z",
	View.QUARTER: "M6.2-7.4Q3.6-8 2-6.2Q.8-5-.8-5.8Q.4-3.8 2.6-4.4Q4.6-5.2 6.4-6Q7.4-5.2 8.4-4.6Q9.4-4.6 9.8-5.6Q8.8-5.4 8.2-6.4Q7.4-7.8 6.2-7.4Z",
	View.FRONT: "M0-7.2Q-3-8-4.4-6.2Q-5.8-5-7.4-5.8Q-6.2-3.8-4-4.4Q-1.8-5.2 0-6Q1.8-5.2 4-4.4Q6.2-3.8 7.4-5.8Q5.8-5 4.4-6.2Q3-8 0-7.2Z",
}
## On the chin: a tuft, and a long beard; from the side and from the front.
const _TUFTS: Array[String] = ["M8.6-2.8Q7.4-3 6.6-2.4Q7 0 8.4 .8Q9.2-1 8.6-2.8Z", "M-1.3-2.8Q0-3.4 1.3-2.8Q1 0 0 .9Q-1 0-1.3-2.8Z"]
const _LONG_BEARDS: Array[String] = ["M8.8-2.6Q6-3 3.6-1.6Q4.6 5.6 8.4 12Q10.6 5.4 8.8-2.6Z", "M-4.4-2.8Q0-3.8 4.4-2.8Q3.8 6 0 12Q-3.8 6-4.4-2.8Z"]
## The incense marks of a monk lie in two rows at these places.
const _MARKS: Dictionary[View, Array] = {View.SIDE: [2.0, 4.4], View.QUARTER: [3.0, 5.4], View.FRONT: [-2.2, 0.0, 2.2]}


func _prepare() -> void:
	const CALM: float = 0.5
	cut = SideHairCut.get_cut(SideHairCut.Kind.BALD if _s.look.hair == SideLook.Hair.SHAVED else SideHairCut.Kind.SWEPT)
	features.brow_width = 1.7
	features.has_bags = true
	if cut.is_bald:
		features.brow_color = _BALD_BROW
	_cheek_color = Color(SidePalette.BLUSH, CALM)


func _get_dip() -> float:
	const NOD: float = 5.0
	return sin(_s.frame.head_turn - _s.frame.rotation) * NOD * _s.frame.sine


func _paint_under() -> void:
	if view != View.BACK:
		_paint_knot()


# All of it up in a knot, unless it is cropped, shaved or under the cap.
func _paint_knot() -> void:
	if cut.is_bald or _s.look.hair == SideLook.Hair.CROPPED or _s.look.hat == SideLook.Hat.RICH_CAP:
		return
	var x: float = {View.SIDE: -4.4, View.QUARTER: -3.2}.get(view, 0.0)
	_put_shape(SideBrush.ellipse(Vector2(x, -27.2), Vector2(4.3, 3.8)), _s.colors[SidePalette.HAIR])
	_brush.trim(SideBrush.curve(PackedVector2Array([Vector2(x - 2.0, -28.6), Vector2(x + 0.2, -29.3), Vector2(x + 2.4, -28.6)])), _s.colors[SidePalette.HAIR_LIGHT], 1.0)
	_put_shape(SideBrush.ellipse(Vector2(x, -25.0), Vector2(3.3, 1.2)), _s.colors[SidePalette.RIBBON])


# The fold of the double chin and the round wings of the nose.
func _paint_on_face() -> void:
	var dark := _s.colors[SidePalette.SKIN_DARK]
	if view == View.SIDE:
		_streak("M8.8-.2Q6 1 2.8-.4M9-8.8Q8.2-7.2 9.8-6.8", dark, 0.9)
		return
	var is_quarter := view == View.QUARTER
	var nose := SideOutline.read_shape("M4.9-8Q4.6-10.2 7-10.4Q8.9-10.2 8.7-8Q7-6.7 4.9-8Z" if is_quarter else "M-2.1-8Q-2.4-10.2 0-10.4Q2.4-10.2 2.1-8Q0-6.7-2.1-8Z")
	_brush.fill(nose, _s.colors[SidePalette.SKIN].lerp(SidePalette.BLUSH, 0.3))
	for line: PackedVector2Array in SideOutline.read("M4.9-8.6Q5.2-7.3 7-7.3Q8.8-7.3 8.6-8.6M.2-1Q3.6 1 7.4-.4" if is_quarter else "M-2.1-8.6Q-1.8-7.3 0-7.3Q1.8-7.3 2-8.6M-4.6-.9Q0 .9 4.6-.9"):
		_brush.trim(line, dark, 0.9)


func _paint_lower() -> void:
	var is_long := _s.look.has_long_beard
	if not (_s.look.has_beard or is_long):
		return
	var hair := _s.colors[SidePalette.HAIR]
	var paths := _LONG_BEARDS if is_long else _TUFTS
	var chin := SideOutline.read_shape(paths[0]) if view == View.SIDE else _get_front(paths[1], view == View.QUARTER)[0]
	_put_shape(chin, hair, OUTLINE if is_long else 1.0)
	_put_shape(SideOutline.read_shape(_MOUSTACHES[view]), hair, 0.5)


func _paint_strands() -> void:
	const FINE: float = 0.7
	if view == View.BACK:
		if cut.is_bald:
			_streak("M-4.6-5.4Q0-3.8 4.6-5.4M-3.8-3.4Q0-2 3.8-3.4", _s.colors[SidePalette.SKIN_DARK], 0.9)
		else:
			_streak("M-6.4-11Q-7-6-5.2-2.4M6.4-11Q7-6 5.2-2.4M-2.8-10Q-3.2-6-2.2-1.6M2.8-10Q3.2-6 2.2-1.6", _s.colors[SidePalette.HAIR_LIGHT], 0.8)
	elif view != View.FRONT and not cut.is_bald:
		_streak("M-5.6-5.4Q-6.4-3-9-2.6M-4.8-2.4Q-6-.4-8.2-.2M-8.4-6.4Q-10.6-9.4-10-13", _s.colors[SidePalette.HAIR_LIGHT], FINE)


func _paint_over() -> void:
	if view == View.BACK:
		_paint_knot()
	elif cut.is_bald and not _s.is_plain:
		_paint_crown()
	if _s.look.hat == SideLook.Hat.RICH_CAP:
		SideStoutHat.paint_cap(self)
	elif _s.look.has_headband:
		SideStoutHat.paint_cloth(self)


func _paint_crown() -> void:
	_streak("M-5.4-19.8Q0-22.8 5.4-20.2" if view == View.FRONT else "M-6-20.4Q-2-22.6 3-21.6", _s.colors[SidePalette.SKIN_LIGHT], 1.3)
	for x: float in _MARKS[view]:
		for y: float in [-20.6, -18.6]:
			_brush.fill(SideBrush.ellipse(Vector2(x, y), Vector2(0.5, 0.42), 0.0, 8), _s.colors[SidePalette.SKIN_DARK])


## For what is worn on it: an inked shape with its side away from the light.
func put_shaded(path: String, color: Color, shade: String) -> void:
	var points: PackedVector2Array = turn_path(path)[0]
	_put_shape(points, color)
	if _s.is_plain:
		return
	_brush.canvas.push_clip(points)
	_brush.fill(turn_path(shade)[0], SideStoutTones.deepen(color, 0.32))
	_brush.canvas.pop_clip(1)


func put_light(path: String, color: Color, width: float) -> void:
	_streak(path, color, width)


## Drawn for this very view.
func put_piece(points: PackedVector2Array, color: Color) -> void:
	_put_shape(points, color)


func get_color(slot: int) -> Color:
	return _s.colors[slot]
