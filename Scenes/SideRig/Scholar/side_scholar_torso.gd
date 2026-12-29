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
var _neck: SideNeck


func _init(brush: SideBrush, subject: SideSubject) -> void:
	_brush = brush
	_s = subject
	_wide = absf(_s.frame.sine)
	outline = SideBrush.blob(PackedVector2Array([
		_rim(PELVIS, -5.8, -5, 7.4), _rim(WAIST, -5.7, 1, 7.2), _rim(WAIST, -6.2, -7, 7.9), _rim(NECK, -6.9, 8, 9), _rim(NECK, -5.6, 3, 7.6), _rim(NECK, -2.8, -0.8, 3.6),
		_rim(NECK, 2.8, -0.6, 3.6), _rim(NECK, 4.8, 3.4, 7.6), _rim(NECK, 5.9, 8, 9), _rim(WAIST, 5.9, -7, 7.9), _rim(WAIST, 5.6, 1, 7.2), _rim(PELVIS, 5.8, -5, 7.4)]))
	if _s.is_lead:
		outline = _get_lead_outline()
	sash = SideBrush.blob(PackedVector2Array([
		_rim(PELVIS, -6.2, -4, 7.9), _rim(PELVIS, -6, -8.4, 7.6), _at(PELVIS, 0, -8), _rim(PELVIS, 6, -8.4, 7.6), _rim(PELVIS, 6.2, -4, 7.9), _at(PELVIS, 0, -3.4)]))
	if _s.is_lead:
		sash = _get_belt(-8.3, -4.5)
	_neck = SideHeads.make_neck(_brush, _s)


# Broad in the chest, with one slope from the neck to the shoulder.
func _get_lead_outline() -> PackedVector2Array:
	const BACK: Array[Array] = [[PELVIS, 5.9, -5.0, 7.4], [WAIST, 5.3, 1.0, 7.3], [WAIST, 5.9, -5.0, 7.7], [NECK, 7.0, 13.5, 8.6], [NECK, 7.2, 8.6, 9.0], [NECK, 6.0, 4.4, 8.4], [NECK, 4.2, 1.3, 5.8], [NECK, 2.8, -0.8, 3.5]]
	const AHEAD: Array[Array] = [[PELVIS, 5.9, -5.0, 7.4], [WAIST, 5.9, 1.0, 7.3], [WAIST, 6.3, -5.0, 7.7], [NECK, 6.9, 14.0, 8.6], [NECK, 6.7, 9.0, 9.0], [NECK, 5.5, 4.4, 8.4], [NECK, 4.0, 1.2, 5.8], [NECK, 2.8, -0.8, 3.5]]
	var points := PackedVector2Array()
	for way: float in [-1.0, 1.0]:
		var half := PackedVector2Array()
		for row: Array in (AHEAD if way > 0.0 else BACK):
			half.append(_rim(row[0], float(row[1]) * way, row[2], row[3]))
		if way > 0.0:
			half.reverse()
		points.append_array(half)
	return SideBrush.blob(points)


# A belt round the waist from one height to another: flat, with firm edges.
func _get_belt(top: float, bottom: float) -> PackedVector2Array:
	var upper := SideBrush.curve(PackedVector2Array([_rim(PELVIS, -5.9, top, 7.6), _at(PELVIS, 0, top + 0.7), _rim(PELVIS, 5.9, top, 7.6)]))
	var lower := SideBrush.curve(PackedVector2Array([_rim(PELVIS, 6.2, bottom, 7.9), _at(PELVIS, 0, bottom + 0.8), _rim(PELVIS, -6.2, bottom, 7.9)]))
	upper.append_array(lower)
	return upper


func _at(from: int, x: float, y: float) -> Vector2:
	var trunk := _s.frame.trunk
	var lean := trunk.lean if from == NECK else _s.v[SidePose.SP]
	var origin: Vector2 = [trunk.pelvis, trunk.waist, trunk.neck][from]
	return _s.frame.project(origin + Vector2(x, y).rotated(deg_to_rad(lean)))


# A point of the edge: `x` seen from the side, `z` from the front.
func _rim(from: int, x: float, y: float, z: float) -> Vector2:
	var build := _s.frame.body.build
	z *= [build.z, build.y, lerpf(1.0, build.x, clampf((absf(z) - 3.6) / 4.0, 0.0, 1.0))][from]
	var middle := _at(from, 0.0, y)
	var out := _at(from, x, y) - middle
	return middle + Vector2(out.x * (1.0 - _wide * 0.4) + signf(x) * _s.frame.face * _wide * z * (1.0 - absf(_s.frame.cosine) * 0.35), out.y * (1.0 - _wide * 0.8))


func _get_shade() -> PackedVector2Array:
	var line := PackedVector2Array()
	for point: Array in [[PELVIS, 0.0, 3.4], [WAIST, 0.0, 3.0], [NECK, 10.0, 3.6], [NECK, 3.0, 7.0]]:
		line.append(_at(point[0], 0.0, point[1]) - Vector2(point[2], 0.0))
	var out := ShapeCanvas.smooth(line, 8)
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
	if _s.is_lead:
		for arm: SideScholarArm in arms:
			_brush.ink(_s.get_shoulder_slope(arm.side, SideScholarArm.LEAD_TOP), SideBrush.LINE * 2.0)
	_brush.ink(outline, SideBrush.LINE * 2.0)
	_brush.ink(_neck.outline, SideBrush.LINE * 2.0)
	for arm: SideScholarArm in arms:
		_paint_sleeve_top(arm)
	_brush.fill(_neck.outline, _s.colors[SidePalette.SKIN])
	if not _s.is_plain:
		_neck.cast_shade(_brush, _s)
	_brush.fill(outline, _s.colors[SidePalette.COAT])
	if _s.is_lead:
		for arm: SideScholarArm in arms:
			_brush.fill(_s.get_shoulder_slope(arm.side, SideScholarArm.LEAD_TOP), _s.colors[SidePalette.COAT])
	if _s.is_plain:
		return
	_brush.canvas.push_clip(outline)
	if _s.is_lead:
		_brush.shade_edge(outline, _s.colors[SidePalette.COAT_DARK], Vector2(lerpf(2.6, 4.2, _wide), 0.0))
	else:
		_brush.fill(_get_shade(), _s.colors[SidePalette.COAT_DARK])
	if _s.look.costume != null:
		pass # Has a collar of its own.
	elif _s.is_back:
		_paint_back_collar()
	else:
		_paint_collar()
	_brush.canvas.pop_clip(1)


func _paint_sleeve_top(arm: SideScholarArm) -> void:
	_brush.fill(arm.upper, _s.colors[SidePalette.COAT])
	if _s.is_plain:
		return
	if _s.is_lead:
		_brush.canvas.push_cut(outline)
		_brush.canvas.push_cut(_s.get_shoulder_slope(arm.side, SideScholarArm.LEAD_TOP))
		arm.shade_part(arm.upper)
		_brush.canvas.pop_clip(2)
		return
	_brush.canvas.push_clip(arm.upper)
	_brush.fill(SideSubject.form(arm.shoulder, arm.elbow, 3.7, 3.9, 0.3), _s.colors[SidePalette.COAT_DARK])
	for width: float in [5.0, 3.2, 1.6]:
		_brush.canvas.stroke_gradient(outline, true, width, arm.shoulder, arm.elbow, [0.36, 0.7], [Color(SidePalette.CAST, 0.0), Color(SidePalette.CAST, 0.09)])
	_brush.canvas.pop_clip(1)


# White lining, then the coat's edge crossing over down to the sash.
func _paint_collar() -> void:
	var is_front := _s.is_front
	if _s.is_lead:
		_paint_lead_collar()
		return
	var left := _rim(NECK, -3, -1.6, 3.4) if is_front else _at(NECK, -3, -1.6)
	var right := _rim(NECK, 3, -1.4, 3.4) if is_front else _at(NECK, 3, -1.4)
	var low := _at(NECK, 0, 6.4) if is_front else _at(NECK, 4.6, 6)
	_brush.fill(PackedVector2Array([left, low, right]), _s.colors[SidePalette.SKIN])
	_brush.fill(PackedVector2Array([left, left.lerp(low, 0.45), right.lerp(low, 0.35), right]), Color(SidePalette.CAST, 0.2))
	var under := SideBrush.curve(PackedVector2Array([right, right.lerp(low, 0.55), _at(NECK, 0, 8) if is_front else low]))
	# Under a breastplate it ends there, not in the gap over the sash.
	var end := _at(NECK, _s.frame.face * 2.0, 12) if _s.look.has_armor else _rim(WAIST, _s.frame.face * 5.4, 1, 5.4)
	var over := SideBrush.curve(PackedVector2Array([
		left, left.lerp(low, 0.6) if is_front else _at(NECK, 0.4, 3.6), _at(NECK, 0, 8.6) if is_front else _at(NECK, 4, 9.6), end if is_front else _at(WAIST, 6.4, -2)]))
	var trim := _s.colors[SidePalette.TRIM]
	_brush.trim(under, _s.colors[SidePalette.LINING], 4.4)
	_brush.trim(under, trim, 2.6)
	_brush.trim(over, _s.colors[SidePalette.LINING], 5.2)
	over = SideBrush.shifted(over, Vector2(0.0, 0.9) if is_front else Vector2(-0.7 * _s.frame.face, 0.6))
	_brush.line_around(over, 3.1, 1.1)
	_brush.trim(over, trim, 3.1)
	_brush.trim(over, _s.colors[SidePalette.TRIM_LIGHT], 0.6)
	if not is_front:
		_brush.trim(SideBrush.curve(PackedVector2Array([_at(NECK, -4.4, -0.2), _at(NECK, -0.6, 1.2), _at(NECK, 3.4, 0.2)])), trim, 2.8)
	var fold := [_rim(NECK, 5, 12, 5), _rim(WAIST, 3, -4, 3.4)] if is_front else [_at(NECK, -2, 11), _at(WAIST, -0.4, -3)]
	_brush.trim(PackedVector2Array(fold), _s.colors[SidePalette.COAT_DARK], 0.7)


# White shows only at the throat; two laps come round the neck and one of them
# crosses over the other down to the belt.
func _paint_lead_collar() -> void:
	const HEIGHT: float = 0.3
	var face := _s.frame.face
	var trim := _s.colors[SidePalette.TRIM]
	var ring := SideNeckRing.new(_brush, _s)
	var is_behind := _s.frame.sine < -0.1
	var is_front := _s.is_front
	var low := _at(NECK, 0.0, 6.4) if is_front else _at(NECK, 4.6, 6.0)
	# Under a breastplate it ends there, not in the gap over the sash.
	var end := _at(NECK, face * 2.0, 12.0) if _s.look.has_armor else _rim(PELVIS, face * 4.6, -6.0, 4.6) if is_front else _at(PELVIS, 5.2, -6.0)
	var under_rest := PackedVector2Array([_at(NECK, 4.6, 3.4), low, _at(NECK, 3.4, 10.0)])
	var over_rest := PackedVector2Array([_at(NECK, 1.2, 3.8), _at(NECK, 4.0, 9.6), end])
	if is_front:
		under_rest = PackedVector2Array([_rim(NECK, 1.6 * face, 3.2, 1.6), _at(NECK, -0.6 * face, 8.4)])
		over_rest = PackedVector2Array([_rim(NECK, -1.5 * face, 3.8, 1.5), _at(NECK, 0.0, 8.6), end])
	elif is_behind:
		under_rest = PackedVector2Array()
		over_rest = PackedVector2Array()
	var under := ring.get_lap(-1.0, 64.0, HEIGHT, under_rest)
	var over := ring.get_lap(1.0, 64.0, HEIGHT, over_rest)
	var lining := SideBrush.shifted(over.slice(0, over.size() / 2), Vector2(1.5 * face, -0.4))
	_brush.canvas.pop_clip(1)
	ring.paint_behind(trim.lerp(SideBrush.INK, 0.3), 1.6)
	if not is_behind:
		ring.paint_over(outline, func() -> void:
			_brush.fill(PackedVector2Array([ring.at(70.0, 0.6), low, ring.at(-70.0 if is_front else -40.0, 0.6)]), _s.colors[SidePalette.SKIN])
			if ring.is_far(-1.0):
				ring.paint_ribbon(under, 2.4, trim), ring.is_far(-1.0))
	ring.paint_neck()
	ring.paint_over(outline, func() -> void:
		if not ring.is_far(-1.0):
			if is_front:
				_brush.trim(SideBrush.shifted(under.slice(0, under.size() * 3 / 5), Vector2(-1.5 * face, 0.0)), _s.colors[SidePalette.LINING], 1.7)
			ring.paint_ribbon(under, 2.9, trim)
		if not is_behind:
			_brush.trim(lining, _s.colors[SidePalette.LINING], 1.7)
		ring.paint_ribbon(over, 2.9, trim)
		_brush.trim(SideBrush.shifted(over, Vector2(-0.95 * face, 0.3)), _s.colors[SidePalette.TRIM_LIGHT], 0.45))
	_brush.canvas.push_clip(outline)
	if is_behind:
		return
	# Folds from the armpit to the belt.
	for way: float in ([-1.0, 1.0] if is_front else [-1.0]):
		_brush.trim(SideBrush.curve(PackedVector2Array([_rim(NECK, 5.0 * way, 13.0, 6.4), _rim(WAIST, 3.6 * way, -4.0, 5.0), _rim(WAIST, 2.6 * way, 2.0, 3.2)])), _s.colors[SidePalette.COAT_DARK], 0.7)


func _paint_back_collar() -> void:
	_brush.trim(SideBrush.curve(PackedVector2Array([_rim(NECK, -3.4, -0.6, 3.8), _at(NECK, 0, 0.8), _rim(NECK, 3.4, -0.6, 3.8)])), _s.colors[SidePalette.TRIM], 3.0)
	_brush.trim(PackedVector2Array([_at(NECK, 0, 4), _at(WAIST, 0, -1)]), _s.colors[SidePalette.COAT_DARK], 0.8)


func paint_sash() -> void:
	_brush.add(sash, _s.colors[SidePalette.SASH])
	_brush.shade_area(_get_shade(), _s.colors[SidePalette.SASH_DARK])
	_brush.flush()
	if _s.is_lead:
		_paint_belt()
		return
	_brush.canvas.push_clip(sash)
	_brush.trim(SideBrush.curve(PackedVector2Array([_rim(PELVIS, -6, -6.4, 7.8), _at(PELVIS, 0, -5.9), _rim(PELVIS, 6, -6.4, 7.8)])), _s.colors[SidePalette.TRIM_LIGHT], 0.7)
	_brush.canvas.pop_clip(1)


# A thin edge above and below, and a metal clasp in front.
func _paint_belt() -> void:
	if _s.is_plain:
		return
	_brush.canvas.push_clip(sash)
	for height: float in [-7.7, -5.0]:
		_brush.trim(SideBrush.curve(PackedVector2Array([_rim(PELVIS, -6, height, 7.8), _at(PELVIS, 0, height + 0.75), _rim(PELVIS, 6, height, 7.8)])), _s.colors[SidePalette.TRIM_LIGHT], 0.5)
	_brush.canvas.pop_clip(1)
	if _s.is_back:
		return
	var half := Vector2(lerpf(0.9, 2.1, _wide), 1.75)
	var middle := _at(PELVIS, 0.0, -5.7).lerp(_rim(PELVIS, 6.0, -5.7, 0.0), 1.0 - _wide * 0.9)
	middle.x -= _s.frame.face * half.x * (1.0 - _wide)
	_brush.canvas.push_clip(sash)
	_brush.draw(SideBrush.blob(PackedVector2Array([middle + Vector2(-half.x, -half.y * 0.6), middle + Vector2(0.0, -half.y), middle + Vector2(half.x, -half.y * 0.6), middle + Vector2(half.x, half.y * 0.6), middle + Vector2(0.0, half.y), middle + Vector2(-half.x, half.y * 0.6)])), Color("b9c0cc"), 1.6)
	_brush.fill(SideBrush.dot(middle, 0.8 * half.x / 2.1 + 0.1), Color("4f8f7c"))
	_brush.canvas.pop_clip(1)


## The knot at the back, its ends hanging.
func paint_knot() -> void:
	var knot := _at(PELVIS, 0, -6)
	if _s.is_lead:
		_paint_ribbon(knot)
		return
	for end: Vector2 in [Vector2(-2.4, 11.0), Vector2(2.0, 13.0)]:
		_brush.add(SideBrush.limb(knot, knot + end, 0.9, 1.4), _s.colors[SidePalette.SASH])
	_brush.add(SideBrush.limb(knot - Vector2(0.6, 0.0), knot + Vector2(0.6, 0.0), 1.8, 1.8), _s.colors[SidePalette.SASH])
	_brush.flush()


# Flat ends of cloth cut aslant, under a small knot.
func _paint_ribbon(knot: Vector2) -> void:
	var cloth := _s.colors[SidePalette.SASH]
	var fall := (_s.at[SideRig.PELVIS] - knot).normalized()
	var out := fall.orthogonal()
	for end: Vector2 in [Vector2(2.0, 15.0), Vector2(-1.6, 18.0)]:
		var low := knot + fall * end.y + out * end.x
		_brush.draw(PackedVector2Array([knot - out * 0.7, knot + out * 0.7, low + out * 1.35 - fall * 0.5, low - out * 1.35 + fall * 0.9]), cloth, 2.0)
		_brush.trim(PackedVector2Array([knot + fall * 3.0, low - fall * 1.6]), _s.colors[SidePalette.SASH_DARK], 0.5)
	_brush.draw(SideBrush.blob(PackedVector2Array([knot + Vector2(-1.9, -1.2), knot + Vector2(1.9, -1.2), knot + Vector2(1.5, 1.4), knot + Vector2(-1.5, 1.4)])), cloth, 2.0)


## Seen from the side the near sleeve is one with the shoulder.
func blend_shoulder(arm: SideScholarArm) -> void:
	_brush.canvas.push_clip(outline)
	_brush.fill(SideBrush.dot(arm.shoulder + Vector2(0.0, -1.6), 4.4), _s.colors[SidePalette.COAT])
	_brush.canvas.pop_clip(1)
