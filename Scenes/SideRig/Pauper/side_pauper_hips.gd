class_name SidePauperHips
extends RefCounted
## Both trouser legs from front or back as one piece: no line at the crotch,
## and a seam right between the legs, so it stays still whichever leg is
## painted first.

const _DEPTH_FULL: float = 20.0

var legs: Array[SidePauperLeg] = [] ## The one behind first.

var _brush: SideBrush
var _s: SideSubject


func _init(brush: SideBrush, subject: SideSubject) -> void:
	_brush = brush
	_s = subject
	var apart := _s.depth[SideRig.AN] - _s.depth[SideRig.AN_B]
	var first := SideRig.FAR if apart > 0.5 else SideRig.NEAR
	legs = [SidePauperLeg.new(_brush, _s, first, clampf((absf(apart) - 3.0) / _DEPTH_FULL, 0.0, 0.8)), SidePauperLeg.new(_brush, _s, 1 - first, 0.0)]


func paint() -> void:
	for leg: SidePauperLeg in legs:
		leg.paint()
	_join()
	for leg: SidePauperLeg in legs:
		leg.sew_patch()


func _join() -> void:
	const STEPS: int = 5
	const ABOVE: float = 5.0
	var right := legs[0] if legs[0].hip.x > legs[1].hip.x else legs[1]
	var left := legs[1] if right == legs[0] else legs[0]
	var top := minf(right.hip.y, left.hip.y) - 1.5
	var low := minf(right.knee.y, left.knee.y)
	if low <= top + 1.0:
		return
	for leg: SidePauperLeg in legs:
		var way := 1.0 if leg == right else -1.0
		var inner := PackedVector2Array([Vector2(_get_middle(right, left, top - ABOVE) - way * 0.3, top - ABOVE)])
		var outer := PackedVector2Array([Vector2(leg.get_thigh_at(top).x + way, top - ABOVE)])
		for index: int in STEPS:
			var y := lerpf(top, low, float(index) / (STEPS - 1))
			inner.append(Vector2(_get_middle(right, left, y) - way * 0.3, y))
			outer.append(Vector2(leg.get_thigh_at(y).x + way, y))
		outer.reverse()
		_brush.fill(inner + outer, leg.cloth)
		if not _s.is_plain:
			_brush.canvas.push_clip(leg.trousers)
			_brush.fill(leg.shade, leg.cloth_dark)
			_brush.canvas.pop_clip(1)
	if not _s.is_plain:
		_paint_seam(right, left, top, low)


# Pointed below the crotch, then as wide as the gap between the knees.
func _paint_seam(right: SidePauperLeg, left: SidePauperLeg, top: float, low: float) -> void:
	const STEPS: int = 4
	var from := lerpf(top, low, 0.45)
	var knees := right.get_thigh_at(low)
	var other := left.get_thigh_at(low)
	var half := maxf(0.7, (knees.x - knees.y - other.x - other.y) / 2.0 - 0.1)
	var one := PackedVector2Array()
	var two := PackedVector2Array()
	for index: int in STEPS:
		var share := float(index) / (STEPS - 1)
		var y := lerpf(from, low, share)
		one.append(Vector2(_get_middle(right, left, y) + half * share, y))
		two.append(Vector2(_get_middle(right, left, y) - half * share, y))
	var end := _get_middle(right, left, low)
	one.append(Vector2(end + half, low))
	two.append(Vector2(end - half, low))
	two.reverse()
	_brush.canvas.fill_gradient(one + two, Vector2(0.0, from), Vector2(0.0, low), [0.0, 0.45], [_s.colors[SidePalette.PANTS_DARK], SideBrush.INK])


func _get_middle(right: SidePauperLeg, left: SidePauperLeg, y: float) -> float:
	var one := right.get_thigh_at(y)
	var two := left.get_thigh_at(y)
	return (one.x - one.y + two.x + two.y) / 2.0
