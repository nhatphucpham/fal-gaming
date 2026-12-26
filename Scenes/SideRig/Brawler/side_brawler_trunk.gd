class_name SideBrawlerTrunk
extends RefCounted
## A broad body in profile, turned as far as its head: the shoulders lie
## over each other and the chest's middle is close to its front edge.
## Around a spin its edges widen from this depth to the width seen from the
## front.

const _SASH_KNOT: float = 1.9

var outline: PackedVector2Array

var _brush: SideBrush
var _s: SideSubject
var _pelvis: Vector2
var _waist: Vector2
var _neck: Vector2
var _tilt: float ## Of the pelvis, radians.
var _lean: float ## Of the chest, radians.
var _middle: float ## Where the chest's middle line is.
var _is_sleeved: bool
var _cloth: Color
var _cloth_dark: Color


func _init(brush: SideBrush, subject: SideSubject) -> void:
	_brush = brush
	_s = subject
	var trunk := _s.frame.trunk
	_pelvis = trunk.pelvis
	_waist = trunk.waist
	_neck = trunk.neck
	_tilt = deg_to_rad(_s.v[SidePose.SP])
	_lean = deg_to_rad(trunk.lean)
	_middle = 0.0 if _s.is_front else clampf(6.2 + _s.v[SidePose.TW] * 3.4, 2.5, 9.0)
	_is_sleeved = _s.look.outfit == SideLook.Outfit.WRAP
	_cloth = _s.colors[SidePalette.COAT if _is_sleeved else SidePalette.SKIN]
	_cloth_dark = _s.colors[SidePalette.COAT_DARK if _is_sleeved else SidePalette.SKIN_DARK]
	outline = SideBrush.blob(PackedVector2Array([
		_hip_edge(-7.8, 2.0, 9.0), _hip_edge(-8.0, -4.0, 8.8), _waist_edge(-8.0, 1.0, 9.6), _waist_edge(-9.4, -6.0, 12.0),
		_chest_edge(-11.8, 13.0, 16.0), _chest_edge(-12.0, 7.0, 17.0), _chest_edge(-9.6, 0.6, 11.0), _chest_edge(-5.4, -4.0, 5.4),
		_chest_edge(5.0, -2.4, 5.4), _chest_edge(7.6, 2.0, 11.0), _chest_edge(9.8, 8.0, 17.0), _chest_edge(9.8, 13.0, 16.0),
		_waist_edge(8.6, -5.0, 12.0), _waist_edge(8.2, 1.0, 9.6), _hip_edge(8.6, -4.0, 8.8), _hip_edge(8.2, 2.0, 9.0)]))


func _at(origin: Vector2, turn: float, x: float, y: float) -> Vector2:
	return _s.frame.project(origin + Vector2(x, y).rotated(turn))


func _chest(x: float, y: float) -> Vector2:
	return _at(_neck, _lean, x, y)


func _belly(x: float, y: float) -> Vector2:
	return _at(_waist, _tilt, x, y)


func _chest_edge(x: float, y: float, wide: float) -> Vector2:
	return _edge(_neck, _lean, Vector2(x, y), wide)


func _waist_edge(x: float, y: float, wide: float) -> Vector2:
	return _edge(_waist, _tilt, Vector2(x, y), wide)


func _hip_edge(x: float, y: float, wide: float) -> Vector2:
	return _edge(_pelvis, _tilt, Vector2(x, y), wide)


# As deep as `by.x` from the side and `wide` from the front, both blended.
func _edge(origin: Vector2, turn: float, by: Vector2, wide: float) -> Vector2:
	var middle := _at(origin, turn, 0.0, by.y)
	var step := _at(origin, turn, by.x, by.y) - middle
	var open := signf(by.x) * _s.frame.face * wide * absf(_s.frame.sine)
	var length := step.length()
	if length < 0.01:
		return middle + Vector2(open, 0.0)
	var full := maxf(sqrt(length * length + open * open), 0.001)
	var share := minf(1.0, length / 2.0 + 0.01)
	return middle + Vector2((step.x / length * share + signf(open if open != 0.0 else step.x) * (1.0 - share)) * full, step.y)


## Neck and body.
func paint() -> void:
	const SHADE_WIDTH: float = 7.0
	_brush.add(SideBrush.limb(_s.at[SideRig.NECK], _at(_neck, _lean * 0.45 + deg_to_rad(_s.v[SidePose.HD]), 0.6, -4.5), 7.2, 5.8), _s.colors[SidePalette.SKIN])
	_brush.shade_line(PackedVector2Array([_s.at[SideRig.NECK], _chest(1.0, -3.0)]), 4.0, _s.colors[SidePalette.SKIN_DARK])
	_brush.flush()
	var dark_edge := PackedVector2Array([_hip_edge(-8.0, 3.0, 9.0), _waist_edge(-8.4, 0.0, 9.6), _chest_edge(-11.6, 10.0, 16.6), _chest_edge(-9.0, 1.0, 11.0)])
	if _s.frame.cosine < 0.0:
		# The light does not turn with the body.
		dark_edge = PackedVector2Array([_hip_edge(9.4, 3.0, 9.0), _waist_edge(9.4, 0.0, 9.6), _chest_edge(11.4, 11.0, 16.0), _chest_edge(9.0, 2.0, 12.0)])
	_brush.add(outline, _cloth)
	_brush.shade_line(SideBrush.curve(dark_edge), SHADE_WIDTH, _cloth_dark)
	_brush.flush()
	if not _s.is_plain:
		_paint_front()
		if _s.look.has_beads:
			_paint_beads()


func _paint_front() -> void:
	if _s.is_back:
		_paint_back()
		return
	_brush.canvas.push_clip(outline)
	if _is_sleeved:
		_paint_collar()
	else:
		_paint_muscles()
	_brush.canvas.pop_clip(1)


func _line(points: Array[Vector2], width: float) -> void:
	_brush.trim(SideBrush.curve(PackedVector2Array(points)), _cloth_dark, width)


func _paint_back() -> void:
	_line([_chest(0.0, 3.0), _belly(0.0, 0.0)], 1.0)
	_line([_chest_edge(-11.0, 7.0, 12.0), _chest_edge(-4.4, 11.0, 5.0), _chest(0.0, 9.0), _chest_edge(4.4, 11.0, 5.0), _chest_edge(11.0, 7.0, 12.0)], 1.1)
	_line([_chest_edge(-8.0, 13.0, 9.0), _chest_edge(-4.0, 18.0, 5.0)], 1.0)
	_line([_chest_edge(8.0, 13.0, 9.0), _chest_edge(4.0, 18.0, 5.0)], 1.0)


# A point of the chest or belly counted from the middle line; the part
# beyond it is foreshortened.
func _on_chest(x: float, y: float) -> Vector2:
	return _chest(_middle + _foreshorten(x), y)


func _on_belly(x: float, y: float) -> Vector2:
	return _belly(_middle * 0.8 + _foreshorten(x), y)


func _foreshorten(x: float) -> float:
	return x * 0.4 if x > 0.0 and not _s.is_front else x


# Two halves of the chest and six bellies, lit on a darker ground.
func _paint_muscles() -> void:
	var skin := _s.colors[SidePalette.SKIN]
	_brush.fill(SideBrush.blob(PackedVector2Array([_on_chest(-9.6, 13.0), _on_chest(0.0, 11.0), _on_chest(9.4, 13.0), _on_belly(7.6, -2.0), _on_belly(5.6, 9.0), _on_belly(-5.6, 9.0), _on_belly(-8.0, -2.0)])), _s.colors[SidePalette.SKIN_MID])
	for way: float in [-1.0, 1.0]:
		_brush.fill(SideBrush.blob(PackedVector2Array([_on_chest(way * 0.7, 5.0), _on_chest(way * 5.4, 3.6), _on_chest(way * 10.6, 6.6), _on_chest(way * 10.0, 12.6), _on_chest(way * 5.6, 15.6), _on_chest(way * 0.8, 14.0)])), skin)
		for y: float in [-5.2, -0.4, 4.4]:
			_brush.fill(SideBrush.blob(PackedVector2Array([_on_belly(way * 0.6, y - 1.9), _on_belly(way * 4.2, y - 1.8), _on_belly(way * 4.5, y + 1.4), _on_belly(way * 0.6, y + 1.9)])), skin)
	_line([_on_chest(-10.4, 12.0), _on_chest(-5.8, 15.9), _on_chest(-0.6, 14.2), _on_chest(0.0, 13.4), _on_chest(0.6, 14.2), _on_chest(5.8, 15.9), _on_chest(10.2, 12.0)], 1.5)
	_line([_on_chest(0.0, 4.6), _on_chest(0.0, 13.4)], 1.0)
	_line([_on_chest(0.0, 16.0), _on_belly(0.0, 8.0)], 0.9)
	_line([_on_chest(-9.0, 1.6), _on_chest(-3.0, 2.6), _on_chest(0.0, 3.8), _on_chest(3.0, 2.6), _on_chest(8.0, 1.8)], 1.0)
	for way: float in [-1.0, 1.0]:
		_line([_on_belly(way * 7.4, 1.0), _on_belly(way * 5.6, 5.0), _on_belly(way * 3.0, 9.0)], 0.9)


func _paint_collar() -> void:
	var low := _chest(_middle, 6.4)
	var near := _chest(_middle - 4.6, -2.0)
	var far := _chest(_middle + 4.0, -2.0)
	_brush.fill(PackedVector2Array([near, low, far]), _s.colors[SidePalette.SKIN])
	for edge: PackedVector2Array in [PackedVector2Array([far, low, _chest(_middle - 4.6, 11.0), _belly(_middle - 7.0, 4.0)]), PackedVector2Array([near, low])]:
		_brush.trim(SideBrush.curve(edge), SideBrush.INK, 3.8)
		_brush.trim(SideBrush.curve(edge), _s.colors[SidePalette.GOLD], 2.3)
	_line([_chest(_middle + 5.0, 11.0), _belly(_middle + 1.0, 3.0)], 0.9)


func _paint_beads() -> void:
	const RADIUS: float = 1.5
	const STEPS: int = 3
	var middle := 0.0 if _s.is_back else _middle
	var string := PackedVector2Array([_chest(middle - 6.0, -0.6), _chest(middle - 4.4, 7.0), _chest(middle, 10.6), _chest(middle + 4.0, 7.0), _chest(middle + 5.0, -0.6)])
	if _s.is_back:
		string = PackedVector2Array([_chest_edge(-4.0, 0.0, 5.0), _chest(0.0, 2.4), _chest_edge(4.0, 0.0, 5.0)])
	for bead: Vector2 in ShapeCanvas.smooth(string, STEPS):
		_brush.draw(SideBrush.dot(bead, RADIUS), _s.colors[SidePalette.BEADS])


## Trousers between the legs and the sash, without a line; then the sash
## with its hanging end.
func paint_sash() -> void:
	var wide := 1.0 if _s.is_side else 1.12
	var seat := PackedVector2Array()
	for point: Vector2 in [Vector2(-7.0 * wide, -4.0), Vector2(-7.6 * wide, 1.0), Vector2(-6.8 * wide, 6.0), Vector2(0.0, 8.4), Vector2(5.0 * wide, 5.4), Vector2(6.6 * wide, 0.0), Vector2(6.8 * wide, -4.0)]:
		seat.append(_at(_pelvis, _tilt, point.x, point.y))
	_brush.fill(SideBrush.blob(seat), _s.colors[SidePalette.PANTS])
	if not _s.is_back:
		SideClothPainter.paint_sash_end(_brush, _s)
	_brush.draw(SideBrush.blob(PackedVector2Array([
		_hip_edge(-8.6, -1.6, 9.4), _hip_edge(-8.4, -7.0, 9.2), _at(_pelvis, _tilt, 0.0, -6.6), _hip_edge(8.8, -7.0, 9.2), _hip_edge(9.0, -1.4, 9.4), _at(_pelvis, _tilt, 0.0, -0.6)])), _s.colors[SidePalette.SASH])
	if _s.is_plain:
		return
	_brush.trim(SideBrush.curve(PackedVector2Array([_hip_edge(-7.4, -3.8, 8.0), _at(_pelvis, _tilt, 0.0, -3.2), _hip_edge(7.4, -3.8, 8.0)])), _s.colors[SidePalette.SASH_FOLD], 0.8)
	if not _s.is_back:
		_brush.draw(SideBrush.dot(_at(_pelvis, _tilt, 4.4, -3.8), _SASH_KNOT), _s.colors[SidePalette.KNOT])


## The near arm grows out of the body: no ink around its shoulder, only the
## shadow it throws on the flank; the line comes in from the armpit down.
func blend_shoulder(arm: SideBrawlerArm) -> void:
	if _s.is_plain or _is_sleeved:
		return
	var from := arm.shoulder
	var to := arm.elbow
	var skin := _s.colors[SidePalette.SKIN]
	var shadow := Color(0.588, 0.282, 0.188, 0.55)
	_brush.canvas.push_clip(outline)
	_brush.canvas.stroke_gradient(arm.outline, true, SideBrush.LINE * 2.0 + 0.8, from, to, [0.28, 0.72], [skin, Color(skin, 0.0)])
	_brush.canvas.fill_gradient(SideBrush.shifted(arm.outline, Vector2(-2.0, 1.6)), from + Vector2(-2.0, 1.6), to + Vector2(-2.0, 1.6), [0.28, 0.72], [shadow, Color(shadow, 0.0)])
	_brush.canvas.pop_clip(1)
	var place := Transform2D((to - from).angle(), from)
	var reach := from.distance_to(to) * 0.8
	_brush.canvas.push_clip(place * PackedVector2Array([Vector2(-12.0, -14.0), Vector2(reach, -14.0), Vector2(reach, 14.0), Vector2(-12.0, 14.0)]))
	_brush.fill(arm.outline, skin)
	arm.shade_upper()
	_brush.canvas.pop_clip(1)
