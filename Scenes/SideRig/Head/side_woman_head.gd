class_name SideWomanHead
extends SideHead
## The grown woman's head: a thin fringe, a knot with a gold pin on top of
## the long hair, all of it up in a bigger knot, or hair to the chin.

## The knot's middle, half its size and turn, by view.
const _KNOTS: Dictionary[View, Array] = {
	View.SIDE: [Vector2(-10.0, -21.6), Vector2(4.5, 3.9), -0.6], View.QUARTER: [Vector2(-6.8, -22.6), Vector2(4.6, 3.9), -0.4],
	View.FRONT: [Vector2(0.0, -23.2), Vector2(4.6, 3.8), 0.0], View.BACK: [Vector2(0.0, -20.6), Vector2(4.6, 3.8), 0.0],
}
const _PINS: Dictionary[View, String] = {
	View.SIDE: "M-17.2-19.2L-4.4-25.4", View.QUARTER: "M-14.2-20.8L-1-26.2", View.FRONT: "M-9.4-25.4L0-23.4", View.BACK: "M-7.6-23.6L7.6-19.6",
}
const _TIES: Dictionary[View, String] = {
	View.SIDE: "M-13.4-9.4Q-11.6-11-10-10Q-9.2-8-10-6.2Q-12-5.6-13.4-6.6Z", View.QUARTER: "M-11.4-9.4Q-10.2-10.8-9.3-10Q-8.7-8-9.3-6.2Q-10.4-5.6-11.2-6.4Z",
	View.BACK: "M-3.4-9.8Q0-11.2 3.4-9.8L3-6.4Q0-5.2-3-6.4Z",
}
const _LIPS := Color("cf6a62")
## How far hair swings, of the way the long hair would hang, by view.
const _SWINGS: Dictionary[View, float] = {View.SIDE: 0.0, View.QUARTER: 0.1, View.FRONT: 0.12, View.BACK: 0.0}


func _prepare() -> void:
	features.has_lashes = true
	features.lip_color = _LIPS
	features.nose_color = _s.colors[SidePalette.SKIN_DARK].lerp(SidePalette.INK, 0.15)
	if _s.look.hairdo != null:
		return
	if _s.look.hair == SideLook.Hair.SHAVED:
		cut = SideHairCut.get_cut(SideHairCut.Kind.BALD)
	elif _s.is_short_haired:
		cut = SideHairCut.get_swung(SideHairCut.Kind.BOB, _get_bob_swing())
	else:
		cut = SideHairCut.get_swung(SideHairCut.Kind.FRINGE, clampf(_get_drift() * _SWINGS[view], -1.0, 1.0))


func _paint_locks() -> void:
	if view == View.SIDE and _s.look.hairdo == null and not (_s.is_short_haired or cut.is_bald or cut.covers_ears):
		# The lock is a strand of the figure's space, not of the head's.
		var before := _brush.canvas.transform
		_brush.canvas.transform = _brush.place
		SideClothPainter.paint_lock(_brush, _s, get_place(), [skull.face_side, cut.side[0]])
		_brush.canvas.transform = before


# How far the hair's end hangs ahead of its root.
func _get_drift() -> float:
	var hair := _s.strands[SideStrands.HAIR]
	return (hair[3].x - hair[0].x) * (_s.frame.face if view == View.SIDE or view == View.QUARTER else 1.0)


func _get_bob_swing() -> float:
	const AHEAD: float = 0.8
	return clampf(_get_drift() * 0.22 + (AHEAD if _s.is_side else 0.0), -2.6, 1.6)


func _has_knot() -> bool:
	return not cut.is_bald and (_s.is_hair_up or not (_s.is_modern or _s.is_short_haired))


func _paint_under() -> void:
	if _has_knot() and view != View.BACK:
		_paint_knot()


# A knot of all the hair is bigger than the one on top of long hair.
func _paint_knot() -> void:
	const ALL_OF_IT: float = 1.3
	var place: Array = _KNOTS[view]
	var center: Vector2 = place[0]
	_paint_pin(_PINS[view])
	_put_shape(SideBrush.ellipse(center, place[1] * (ALL_OF_IT if _s.is_hair_up else 1.0), place[2]), _s.colors[SidePalette.HAIR])
	if view != View.FRONT:
		for part: PackedVector2Array in SideOutline.read("M-2.5-1Q-.2-2.9 2.2-1.4"):
			_brush.trim(SideBrush.shifted(part, center), _s.colors[SidePalette.HAIR_LIGHT], 0.9)


func _paint_strands() -> void:
	const FINE: float = 0.7
	if cut.is_bald:
		_streak("M-6-20.4Q-2-22.6 3-21.6", _s.colors[SidePalette.SKIN_LIGHT], 1.1)
		return
	var light := _s.colors[SidePalette.HAIR_LIGHT]
	match view:
		View.SIDE:
			_streak("M-3.6-19Q-1.4-20.8 1-20.4", light, 1.3)
			_streak("M2.2-20.2Q4.2-19.8 5.6-18.4", light, 1.1)
			_streak("M-8.6-21.4Q-12-18-12-11.6M-8.4-6.4Q-10.6-9.4-10-13", light, FINE)
			if not cut.covers_ears:
				_streak("M-5.6-5.4Q-6.4-3-9-2.6M-4.8-2.4Q-6-.4-8.2-.2", light, FINE)
		View.QUARTER:
			_streak_plainly("M-2.8-20Q-.6-21.8 2-21.4M4-21Q6.2-20.2 7.4-18.4", 1.1)
			_streak_plainly("M-7-21.4Q-9.6-18-9.5-12.6", FINE)
			if not cut.covers_ears:
				_streak_plainly("M-6.4-5.2Q-7.2-3-8.8-2.6M-5.4-2.4Q-6.2-.6-7.6-.4", FINE)
		View.FRONT:
			_streak("M-6.6-20Q-4-22-.6-21.8M2.6-21.6Q5.2-21 6.8-19.2", light, 1.1)
		View.BACK:
			_streak("M-7.4-17.6Q-8.8-12-6.8-5M7.4-17.6Q8.8-12 6.8-5M-3.6-16Q-4.4-12-3.2-9.6M3.6-16Q4.4-12 3.2-9.6", light, 0.8)


func _paint_over() -> void:
	if not (_s.is_plain or _s.is_hair_up or _s.is_short_haired) and _TIES.has(view):
		_put_shape(SideOutline.read_shape(_TIES[view]), _s.colors[SidePalette.RIBBON], 1.6)
	if _has_knot() and view == View.BACK:
		_paint_knot()
	if _s.look.has_headband:
		SideHeadband.paint(self)


# A path drawn for the half-turned head itself.
func _streak_plainly(path: String, width: float) -> void:
	for part: PackedVector2Array in SideOutline.read(path):
		_brush.trim(part, _s.colors[SidePalette.HAIR_LIGHT], width)
