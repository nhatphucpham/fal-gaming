class_name SideBrawlerHips
extends RefCounted
## Both legs in knee trousers from front or back, as one piece of cloth:
## the seam between the thighs starts where they part and fades out.

const _DEPTH_FULL: float = 26.0

## Hip and thighs: what the sash's shadow falls on.
var areas: Array[PackedVector2Array] = []

var _brush: SideBrush
var _s: SideSubject
var _torso: SideBrawlerTorso
var _right: SideBrawlerLeg
var _left: SideBrawlerLeg
var _front: SideBrawlerLeg


func _init(brush: SideBrush, subject: SideSubject, torso: SideBrawlerTorso) -> void:
	_brush = brush
	_s = subject
	_torso = torso


func paint() -> void:
	var apart := _s.depth[SideRig.AN] - _s.depth[SideRig.AN_B]
	var deep := clampf((absf(apart) - 3.0) / _DEPTH_FULL, 0.0, 1.0)
	# Side by side they keep their order, so the seam does not flicker.
	var first := SideRig.FAR if apart > 0.5 else SideRig.NEAR
	var behind := SideBrawlerLeg.new(_brush, _s, first, false, deep)
	_front = SideBrawlerLeg.new(_brush, _s, 1 - first, false)
	_right = behind if behind.hip.x > _front.hip.x else _front
	_left = _front if _right == behind else behind
	var hip := SideBrush.blob(_torso.trace([Vector2(1.62, -8.0), Vector2(1.7, -9.8), Vector2(2.0, -10.6), Vector2(2.3, -10.4), Vector2(2.6, -6.0),
		Vector2(2.6, 6.0), Vector2(2.3, 10.4), Vector2(2.0, 10.6), Vector2(1.7, 9.8), Vector2(1.62, 8.0)]))
	_brush.draw(hip, _s.colors[SidePalette.PANTS])
	behind.paint_full()
	_front.paint_full()
	_join_thighs()
	if _s.is_plain:
		return
	areas = [hip, behind.thigh, _front.thigh]
	var shade := _torso.trace([Vector2(1.7, -14.0), Vector2(1.7, 14.0)])
	shade.append_array(SideBrush.curve(_torso.trace([Vector2(2.0, 11.0), Vector2(2.06, 4.0), Vector2(2.1, 0.0), Vector2(2.14, -5.0), Vector2(2.24, -11.0)])))
	for area: PackedVector2Array in SideBrush.join(areas):
		_brush.canvas.push_clip(area)
		_brush.fill(shade, _s.colors[SidePalette.PANTS_DARK])
		_brush.canvas.pop_clip(1)


func _get_middle(y: float) -> float:
	var right := _right.get_thigh_at(y)
	var left := _left.get_thigh_at(y)
	return (right.x - right.y + left.x + left.y) / 2.0


func _get_gap(y: float) -> float:
	var right := _right.get_thigh_at(y)
	var left := _left.get_thigh_at(y)
	return right.x - right.y - left.x - left.y


func _join_thighs() -> void:
	const STEPS: int = 6
	const PARTED: float = 1.6
	var pelvis := _s.at[SideRig.PELVIS].y
	var end := minf(_right.knee.y, _left.knee.y) - 2.0
	var y := pelvis + 6.0
	while y < end and _get_gap(y) < PARTED:
		y += 0.5
	y = minf(end, maxf(pelvis + 6.0, pelvis + (y - pelvis) * 0.72))
	var middle := PackedVector2Array()
	for index: int in STEPS + 1:
		var high := lerpf(pelvis - 5.0, y, float(index) / STEPS)
		middle.append(Vector2(_get_middle(high), high))
	middle.append(Vector2(_get_middle(y), y + 2.0))
	_cover_inside(_left, middle, -1.0, pelvis)
	_cover_inside(_right, middle, 1.0, pelvis)
	if _s.is_plain:
		return
	var from := clampf((y - 4.0 - _right.hip.y) / maxf(1.0, _right.knee.y - _right.hip.y), 0.1, 0.6)
	_brush.canvas.push_clip(_right.thigh)
	_brush.fill(SideSubject.form(_right.hip, _right.knee, 7.2, 5.6, from), _right.cloth_dark)
	_brush.canvas.pop_clip(1)
	_paint_seam(y, pelvis)


# Cloth over the ink between hip and the point where the legs part.
func _cover_inside(leg: SideBrawlerLeg, middle: PackedVector2Array, way: float, pelvis: float) -> void:
	var outline := PackedVector2Array()
	for index: int in middle.size() - 1:
		var y := middle[index].y
		var x := middle[index].x
		if y <= leg.knee.y - 5.0:
			x = leg.get_thigh_at(y).x + (way * 3.0 if y < pelvis + 1.0 else 0.0)
		outline.append(Vector2(x, y))
	for index: int in range(middle.size() - 1, -1, -1):
		outline.append(middle[index] - Vector2(way * 0.3, 0.0))
	if _s.is_plain:
		_brush.fill(outline, leg.cloth)
	else:
		_brush.fill_faded(outline, leg.hip, leg.knee, leg.cloth, leg.knee_cloth)


# Runs into the edge of the leg in front instead of ending blunt.
func _paint_seam(y: float, pelvis: float) -> void:
	const LENGTH: float = 8.0
	const STEPS: int = 4
	var top := y - minf(LENGTH, y - pelvis)
	var way := -1.0 if _front == _right else 1.0
	var left := PackedVector2Array([Vector2(_get_middle(top), top)])
	var right := PackedVector2Array()
	for index: int in STEPS + 1:
		var down := LENGTH * index / STEPS
		var thigh := _front.get_thigh_at(y + down)
		var x := lerpf(_get_middle(y + down), thigh.x + way * (thigh.y + 1.0), down / LENGTH)
		var half := 0.75 - down * 0.04
		left.append(Vector2(x + half, y + down))
		right.append(Vector2(x - half, y + down))
	right.reverse()
	_brush.canvas.fill_gradient(left + right, Vector2(0.0, top), Vector2(0.0, y + 2.5), [0.0, 0.6], [_s.colors[SidePalette.PANTS_DARK], SideBrush.INK])
