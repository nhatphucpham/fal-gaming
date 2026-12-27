class_name SideScholarTorso
extends RefCounted
## A slim man's upper body in a coat with crossed collar: narrow sloping
## shoulders, flat chest, straight back, a thin sash at the waist. Points
## are given from pelvis, waist and neck along the leaning spine.

enum { PELVIS, WAIST, NECK }

var outline: PackedVector2Array
var sash: PackedVector2Array

var _brush: SideBrush
var _s: SideSubject
var _wide: float
var _neck: PackedVector2Array


func _init(brush: SideBrush, subject: SideSubject) -> void:
	_brush = brush
	_s = subject
	_wide = absf(_s.frame.sine)
	outline = SideBrush.blob(PackedVector2Array([
		_rim(PELVIS, -5.8, -5, 7.4), _rim(WAIST, -5.7, 1, 7.2), _rim(WAIST, -6.2, -7, 7.9), _rim(NECK, -6.9, 8, 9), _rim(NECK, -5.6, 3, 7.6), _rim(NECK, -2.8, -0.8, 3.6),
		_rim(NECK, 2.8, -0.6, 3.6), _rim(NECK, 4.8, 3.4, 7.6), _rim(NECK, 5.9, 8, 9), _rim(WAIST, 5.9, -7, 7.9), _rim(WAIST, 5.6, 1, 7.2), _rim(PELVIS, 5.8, -5, 7.4)]))
	sash = SideBrush.blob(PackedVector2Array([
		_rim(PELVIS, -6.2, -4, 7.9), _rim(PELVIS, -6, -8.4, 7.6), _at(PELVIS, 0, -8), _rim(PELVIS, 6, -8.4, 7.6), _rim(PELVIS, 6.2, -4, 7.9), _at(PELVIS, 0, -3.4)]))
	var tilt := _s.frame.trunk.lean * 0.45 + _s.v[SidePose.HD]
	_neck = SideBrush.limb(_s.at[SideRig.NECK], _s.frame.project(_s.frame.trunk.neck + Vector2(0.9, -7.0).rotated(deg_to_rad(tilt))), 2.9, 2.7)


func _at(from: int, x: float, y: float) -> Vector2:
	var trunk := _s.frame.trunk
	var lean := trunk.lean if from == NECK else _s.v[SidePose.SP]
	var origin: Vector2 = [trunk.pelvis, trunk.waist, trunk.neck][from]
	return _s.frame.project(origin + Vector2(x, y).rotated(deg_to_rad(lean)))


# A point of the edge: `x` seen from the side, `z` from the front.
func _rim(from: int, x: float, y: float, z: float) -> Vector2:
	var middle := _at(from, 0.0, y)
	var out := _at(from, x, y) - middle
	return middle + Vector2(out.x * (1.0 - _wide * 0.4) + signf(x) * _s.frame.face * _wide * z * (1.0 - absf(_s.frame.cosine) * 0.35), out.y * (1.0 - _wide * 0.8))


func _get_shade() -> PackedVector2Array:
	var line := PackedVector2Array()
	for point: Array in [[PELVIS, 0.0, 3.4], [WAIST, 0.0, 3.0], [NECK, 10.0, 3.6], [NECK, 3.0, 7.0]]:
		line.append(_at(point[0], 0.0, point[1]) - Vector2(point[2], 0.0))
	var out := ShapeCanvas.smooth(line, 4)
	out.append_array([_s.at[SideRig.NECK] - Vector2(22.0, 0.0), _s.at[SideRig.PELVIS] + Vector2(-22.0, 4.0)])
	return out


## `arms`: from front and back the upper sleeves are one with the body; only
## the outer edge has a line.
func paint(arms: Array[SideScholarArm]) -> void:
	for arm: SideScholarArm in arms:
		if arm.is_behind():
			_brush.canvas.push_cut(arm.outline)
			_brush.ink(arm.upper, SideBrush.LINE * 2.0)
			_brush.canvas.pop_clip(1)
		else:
			_brush.ink(arm.upper, SideBrush.LINE * 2.0)
	_brush.ink(outline, SideBrush.LINE * 2.0)
	_brush.ink(_neck, SideBrush.LINE * 2.0)
	for arm: SideScholarArm in arms:
		_paint_sleeve_top(arm)
	_brush.fill(_neck, _s.colors[SidePalette.SKIN])
	_brush.fill(outline, _s.colors[SidePalette.COAT])
	if _s.is_plain:
		return
	_brush.canvas.push_clip(outline)
	_brush.fill(_get_shade(), _s.colors[SidePalette.COAT_DARK])
	if _s.is_back:
		_paint_back_collar()
	else:
		_paint_collar()
	_brush.canvas.pop_clip(1)
	_brush.canvas.push_clip(_neck)
	_brush.fill(SideBrush.ellipse(_s.at[SideRig.NECK] + Vector2(-0.6 + (0.0 if _s.is_full else 1.4 * _s.frame.face), -1.6), Vector2(5.4, 2.0 if _s.is_back else 3.2)), Color(SidePalette.CAST, 0.24))
	_brush.canvas.pop_clip(1)


func _paint_sleeve_top(arm: SideScholarArm) -> void:
	_brush.fill(arm.upper, _s.colors[SidePalette.COAT])
	if _s.is_plain:
		return
	_brush.canvas.push_clip(arm.upper)
	_brush.fill(SideSubject.form(arm.shoulder, arm.elbow, 3.7, 3.9, 0.3), _s.colors[SidePalette.COAT_DARK])
	for width: float in [5.0, 3.2, 1.6]:
		_brush.canvas.stroke_gradient(outline, true, width, arm.shoulder, arm.elbow, [0.36, 0.7], [Color(SidePalette.CAST, 0.0), Color(SidePalette.CAST, 0.09)])
	_brush.canvas.pop_clip(1)


# White lining, then the coat's edge crossing over down to the sash.
func _paint_collar() -> void:
	var is_front := _s.is_front
	var left := _rim(NECK, -3, -1.6, 3.4) if is_front else _at(NECK, -3, -1.6)
	var right := _rim(NECK, 3, -1.4, 3.4) if is_front else _at(NECK, 3, -1.4)
	var low := _at(NECK, 0, 6.4) if is_front else _at(NECK, 4.6, 6)
	_brush.fill(PackedVector2Array([left, low, right]), _s.colors[SidePalette.SKIN])
	_brush.fill(PackedVector2Array([left, left.lerp(low, 0.45), right.lerp(low, 0.35), right]), Color(SidePalette.CAST, 0.2))
	var under := SideBrush.curve(PackedVector2Array([right, right.lerp(low, 0.55), _at(NECK, 0, 8) if is_front else low]))
	var over := SideBrush.curve(PackedVector2Array([
		left, left.lerp(low, 0.6) if is_front else _at(NECK, 0.4, 3.6), _at(NECK, 0, 8.6) if is_front else _at(NECK, 4, 9.6), _rim(WAIST, _s.frame.face * 5.4, 1, 5.4) if is_front else _at(WAIST, 6.4, -2)]))
	var trim := _s.colors[SidePalette.TRIM]
	_brush.trim(under, _s.colors[SidePalette.LINING], 4.4)
	_brush.trim(under, trim, 2.6)
	_brush.trim(over, _s.colors[SidePalette.LINING], 5.2)
	over = SideBrush.shifted(over, Vector2(0.0, 0.9) if is_front else Vector2(-0.7 * _s.frame.face, 0.6))
	_brush.trim(over, SideBrush.INK, 4.2)
	_brush.trim(over, trim, 3.1)
	_brush.trim(over, _s.colors[SidePalette.TRIM_LIGHT], 0.6)
	if not is_front:
		_brush.trim(SideBrush.curve(PackedVector2Array([_at(NECK, -4.4, -0.2), _at(NECK, -0.6, 1.2), _at(NECK, 3.4, 0.2)])), trim, 2.8)
	var fold := [_rim(NECK, 5, 12, 5), _rim(WAIST, 3, -4, 3.4)] if is_front else [_at(NECK, -2, 11), _at(WAIST, -0.4, -3)]
	_brush.trim(PackedVector2Array(fold), _s.colors[SidePalette.COAT_DARK], 0.7)


func _paint_back_collar() -> void:
	_brush.trim(SideBrush.curve(PackedVector2Array([_rim(NECK, -3.4, -0.6, 3.8), _at(NECK, 0, 0.8), _rim(NECK, 3.4, -0.6, 3.8)])), _s.colors[SidePalette.TRIM], 3.0)
	_brush.trim(PackedVector2Array([_at(NECK, 0, 4), _at(WAIST, 0, -1)]), _s.colors[SidePalette.COAT_DARK], 0.8)


func paint_sash() -> void:
	_brush.add(sash, _s.colors[SidePalette.SASH])
	_brush.shade_area(_get_shade(), _s.colors[SidePalette.SASH_DARK])
	_brush.flush()
	_brush.canvas.push_clip(sash)
	_brush.trim(SideBrush.curve(PackedVector2Array([_rim(PELVIS, -6, -6.4, 7.8), _at(PELVIS, 0, -5.9), _rim(PELVIS, 6, -6.4, 7.8)])), _s.colors[SidePalette.TRIM_LIGHT], 0.7)
	_brush.canvas.pop_clip(1)


## The knot at the back, its ends hanging.
func paint_knot() -> void:
	var knot := _at(PELVIS, 0, -6)
	for end: Vector2 in [Vector2(-2.4, 11.0), Vector2(2.0, 13.0)]:
		_brush.add(SideBrush.limb(knot, knot + end, 0.9, 1.4), _s.colors[SidePalette.SASH])
	_brush.add(SideBrush.limb(knot - Vector2(0.6, 0.0), knot + Vector2(0.6, 0.0), 1.8, 1.8), _s.colors[SidePalette.SASH])
	_brush.flush()


## Seen from the side the near sleeve is one with the shoulder.
func blend_shoulder(arm: SideScholarArm) -> void:
	_brush.canvas.push_clip(outline)
	_brush.fill(SideBrush.dot(arm.shoulder + Vector2(0.0, -1.6), 4.4), _s.colors[SidePalette.COAT])
	_brush.canvas.pop_clip(1)
