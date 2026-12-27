class_name SideManHead
extends SideHead
## A strong man's head: square jaw, heavy brows, stubble or a full beard,
## and hair of its own cuts, with or without a band round it.

const _CUTS: Dictionary[SideLook.Hair, SideHairCut.Kind] = {
	SideLook.Hair.CROPPED: SideHairCut.Kind.SPIKY, SideLook.Hair.SHORT: SideHairCut.Kind.SPIKY, SideLook.Hair.SHAVED: SideHairCut.Kind.BALD,
}
## The light on each cut, from the side and turned.
const _SHINES: Dictionary[SideHairCut.Kind, Array] = {
	SideHairCut.Kind.SPIKY: ["M-4-22.4Q-1.4-24.4 1.4-23M4-22.4Q6-22.2 7-20.6M-9.4-19.6Q-8-21.4-6-21.4", "M-4.6-21Q-2.8-23 0-22.8M2.8-21.6Q5-21.6 6.2-19.8"],
	SideHairCut.Kind.SWEPT: ["M-9-19Q-5-22.4 1.6-21.8M-7-17Q-2-20.4 4.6-19.4M-8.4-6.4Q-10.6-9.4-10-13", "M-6-17Q-4.6-21-1.4-22M6-17Q4.6-21 1.4-22"],
	SideHairCut.Kind.BALD: ["M0-20.8Q4-20.8 6-18.8", "M-5.4-18.6Q-3.6-21-.6-21.2"],
}
## Where the knot sits and half its size.
const _KNOTS: Dictionary[View, Array] = {
	View.SIDE: [Vector2(-6.6, -25.8), Vector2(4.5, 3.9)], View.QUARTER: [Vector2(-5.6, -25.8), Vector2(4.5, 3.9)],
	View.FRONT: [Vector2(0.0, -26.2), Vector2(4.4, 3.8)], View.BACK: [Vector2(0.0, -26.2), Vector2(4.4, 3.8)],
}
const _BEARDS: Dictionary[View, String] = {
	View.SIDE: "M-2.8-6.6L-1-6.2L2.8-4Q5.4-6.4 9.9-5.9L10.2-4L9.8 1Q8 3.4 5.2 3L-1 .2Z",
	View.QUARTER: "M-4.4-7.2L-2.4-5.6L1.6-4.4Q3.6-6.2 6.2-6Q8-6.2 9-7L8.6-2.4Q7.6 2.2 4.6 2.6L-2.6-1.4Z",
	View.FRONT: "M-8.4-9L-6.8-6Q-3-6.6 0-6.1Q3-6.6 6.8-6L8.4-9Q8.6-2.6 5.4 1.2Q0 4.4-5.4 1.2Q-8.6-2.6-8.4-9Z",
}
const _STUBBLES: Dictionary[View, String] = {
	View.SIDE: "M-1.6-5.8Q2-4 5-4.8Q7-6.6 10.4-6.3L10 2L-3 2Z", View.QUARTER: "M-4-6.4Q-.4-4 2.6-4.8Q4-6.6 6.4-6.4Q8-6.4 9.4-7L8 2L-3 2Z",
	View.FRONT: "M-9-7Q-6-4.4-3.6-5.2Q-2.4-6.6 0-6.4Q2.4-6.6 3.6-5.2Q6-4.4 9-7L6 2L-6 2Z",
}

var _kind: SideHairCut.Kind


func _read_expression() -> SideExpression:
	var out := SideExpression.new(_s, 0.0)
	if _s.v[SidePose.MOOD] >= SideExpression.SHOUTING:
		out.mouth = SideExpression.Mouth.TEETH
	return out


func _prepare() -> void:
	_kind = _CUTS.get(_s.look.hair, SideHairCut.Kind.SWEPT)
	cut = SideHairCut.get_cut(_kind)
	features.brow_width = 1.6


func _paint_under() -> void:
	if view != View.BACK:
		_paint_knot()


func _paint_knot() -> void:
	if _kind != SideHairCut.Kind.SWEPT:
		return
	var at: Vector2 = _KNOTS[view][0]
	_put_shape(SideBrush.ellipse(at, _KNOTS[view][1]), _s.colors[SidePalette.HAIR])
	_brush.trim(PackedVector2Array([at + Vector2(-3.0, 3.6), at + Vector2(3.2, 3.0)]), _s.colors[SidePalette.RIBBON], 2.2)


func _paint_tone() -> void:
	if not _s.look.has_beard:
		_brush.fill(SideOutline.read_shape(_STUBBLES[view]), Color(_s.colors[SidePalette.STUBBLE], 0.75))


func _paint_on_face() -> void:
	if _s.look.has_beard:
		_put_shape(SideOutline.read_shape(_BEARDS[view]), _s.colors[SidePalette.HAIR])


func _paint_strands() -> void:
	var is_turned := view == View.FRONT or view == View.BACK
	_streak(_SHINES[_kind][1 if is_turned else 0], _s.colors[SidePalette.SKIN_LIGHT if cut.is_bald else SidePalette.HAIR_LIGHT], 1.1)


func _paint_over() -> void:
	if view == View.BACK:
		_paint_knot()
	if _s.look.has_headband:
		SideHeadband.paint(self)
