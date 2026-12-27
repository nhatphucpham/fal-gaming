class_name SidePauperHead
extends SideHead
## The head of a man worn out by hunger: hollow cheeks under high bones,
## bags under the eyes, drooping brows, stubble, matted hair, pinned up with
## a splint of bamboo when it is long enough.

const _STUBBLE: Dictionary[View, String] = {
	View.SIDE: "M-1.6-5.8Q2-4 5-4.6Q7-6.4 10.4-6.2L10 2L-3 2Z", View.QUARTER: "M-4-6.4Q-.4-4 2.6-4.6Q4-6.4 6.4-6.2Q8-6.2 9.4-6.8L8 2L-3 2Z",
	View.FRONT: "M-9-6.6Q-6-4.2-3.6-5Q-2.4-6.4 0-6.2Q2.4-6.4 3.6-5Q6-4.2 9-6.6L6 2L-6 2Z",
}
## Below the cheekbones, and the light on them.
const _HOLLOWS: Dictionary[View, String] = {
	View.SIDE: "M-1.2-8.2Q2.6-8.2 5.2-6.4Q5.8-5.2 5.4-4.2Q2.8-5.8-1.2-5.8Z", View.QUARTER: "M-4.2-8.4Q-1-8.2 .8-6.2Q1.2-5 .8-4Q-1.4-5.6-4-6Z",
	View.FRONT: "M-9-9.2Q-6.4-8-5-5.6Q-5-4-5.8-3L-9.6-5.6ZM9-9.2Q6.8-8 5.8-5.6Q5.8-4 6.2-3L9.6-5.6Z",
}
const _BONES: Dictionary[View, String] = {View.SIDE: "M1.6-9.3Q3.6-9.4 5.4-8.2", View.QUARTER: "M-1.6-9.4Q.2-9.4 1.6-8.2", View.FRONT: "M-7-9.2Q-5.2-9-4.2-7.8M7-9.2Q5.4-9 4.4-7.9"}
const _HAIRS: Dictionary[View, Array] = {
	View.SIDE: [Vector2(3.4, -2.8), Vector2(4.9, -2.0), Vector2(6.4, -2.9), Vector2(7.8, -1.8), Vector2(8.6, -2.8)],
	View.QUARTER: [Vector2(1.0, -2.8), Vector2(2.6, -2.0), Vector2(4.2, -2.6), Vector2(5.4, -1.7), Vector2(6.8, -2.4)],
	View.FRONT: [Vector2(-3.0, -2.4), Vector2(-1.6, -1.6), Vector2(0.0, -2.2), Vector2(1.6, -1.6), Vector2(3.0, -2.5)],
}
const _GOATEE := "M3-3.2Q5.4-5 7.6-4.2L9.6-4.4Q10.4-1.8 9.4 1.6L8.2 5.6L7 3L5.8 4.6L5 1.4Q3.8-.4 3-3.2Z"
const _GOATEE_FRONT := "M-4.8-3.6Q-2.4-4.4 0-2.4Q2.4-4.4 4.8-3.6Q3.8 0 2.2 1.8L1.3 5.2L.2 3.2L-.9 5.6L-1.8 2.2Q-3.9 0-4.8-3.6Z"
const _KNOT_X: Dictionary[View, float] = {View.SIDE: -4.6, View.QUARTER: -3.2, View.FRONT: 1.2, View.BACK: -1.2}


func _read_expression() -> SideExpression:
	const DROOP: float = 0.55
	var out := SideExpression.new(_s, -0.6)
	if _s.v[SidePose.MOOD] <= 0.0 and out.frown <= 0.0:
		out.frown = minf(out.frown, -DROOP)
	return out


func _prepare() -> void:
	cut = SideHairCut.get_cut(SideHairCut.Kind.BALD if _s.look.hair == SideLook.Hair.SHAVED else SideHairCut.Kind.MATTED)
	features.brow_width = 1.05
	features.brow_color = _s.colors[SidePalette.HAIR]
	features.has_bags = true


# Strands that stand off, and the knot with its splint of bamboo.
func _paint_under() -> void:
	const WISP: float = 1.1
	if cut.is_bald:
		return
	if _s.look.hair in [SideLook.Hair.TOPKNOT, SideLook.Hair.BUN]:
		_paint_knot(Vector2(_KNOT_X[view], -27.0))
	var is_turned := view == View.FRONT or view == View.BACK
	_streak("M-8-21L-10.6-23.4M9-19L11.6-20.4M-9.6-12L-11.4-10.4" if is_turned else "M-10-20L-13-21.6M-10.6-14L-13.8-13.6M3-24L5.4-27", SidePalette.INK, WISP)


func _paint_knot(at: Vector2) -> void:
	var splint := PackedVector2Array([at + Vector2(-6.0, 1.8), at + Vector2(6.0, -1.6)])
	var knot := SideBrush.ellipse(at, Vector2(3.7, 3.0))
	_brush.trim(splint, SidePalette.INK, 2.6)
	_brush.ink(knot, OUTLINE)
	_brush.trim(splint, _s.colors[SidePalette.SOLE], 1.1)
	_brush.fill(knot, _s.colors[SidePalette.HAIR])
	_brush.trim(SideBrush.curve(PackedVector2Array([at + Vector2(-1.8, -0.4), at + Vector2(-0.3, -1.6), at + Vector2(1.6, -1.2)])), _s.colors[SidePalette.HAIR_LIGHT], 0.8)
	for loose: PackedVector2Array in SideOutline.read("M-2.4-2L-4.4-4.4M.6-2.8L1.4-5.2"):
		_brush.trim(SideBrush.shifted(loose, at), SidePalette.INK, 1.0)
	_put_shape(SideBrush.ellipse(at + Vector2(0.4, 2.9), Vector2(2.7, 1.0)), _s.colors[SidePalette.RIBBON], 1.6)


func _paint_tone() -> void:
	const DEPTH: float = 0.62
	_brush.fill(SideOutline.read_shape(_STUBBLE[view]), _s.colors[SidePalette.STUBBLE])
	for hollow: PackedVector2Array in SideOutline.read(_HOLLOWS[view]):
		_brush.fill(hollow, _s.colors[SidePalette.SKIN].lerp(_s.colors[SidePalette.SKIN_DARK], DEPTH))


func _paint_on_face() -> void:
	for bone: PackedVector2Array in SideOutline.read(_BONES[view]):
		_brush.trim(bone, _s.colors[SidePalette.SKIN_LIGHT], 0.8)
	if _s.look.has_beard:
		return
	for at: Vector2 in _HAIRS[view]:
		_brush.trim(PackedVector2Array([at, at + Vector2(0.2, 0.7)]), _s.colors[SidePalette.HAIR], 0.45)


func _paint_lower() -> void:
	if _s.look.has_beard:
		var goatee := SideOutline.read_shape(_GOATEE) if view == View.SIDE else _get_front(_GOATEE_FRONT, view == View.QUARTER)[0]
		_put_shape(goatee, _s.colors[SidePalette.HAIR], 2.0)


func _paint_strands() -> void:
	const WIDTH: float = 0.85
	if cut.is_bald:
		_streak("M-5.4-19.8Q0-22.8 5.4-20.2" if view == View.FRONT or view == View.BACK else "M-6-20.4Q-2-22.6 3-21.6", _s.colors[SidePalette.SKIN_LIGHT], WIDTH)
		return
	var light := _s.colors[SidePalette.HAIR_LIGHT]
	match view:
		View.FRONT:
			_streak("M-6.4-20Q-4.6-22.8-1-23.2M3.4-22.8Q6.2-21.4 7.2-18.6", light, WIDTH)
		View.BACK:
			_streak("M-7-19Q-5-22.4-2.2-22.8M7-19Q5-22.4 2.4-22.8M-5.8-10Q-5-5-4-2.6M5-10Q4.6-5 3.6-2M0-22Q.6-12 0-3", light, WIDTH)
		_:
			_streak("M-8-19.6Q-5-23 0-23M5-22Q7.2-20.6 8-18.6M-8.4-6.4Q-10.6-9.4-10-13M-6-4.6Q-7-2-8.6-1.4", light, WIDTH)


func _paint_over() -> void:
	if _s.look.has_headband:
		SideHeadband.paint(self)
