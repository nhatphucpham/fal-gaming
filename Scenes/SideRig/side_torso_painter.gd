class_name SideTorsoPainter
extends RefCounted
## Neck, coat and sash. From the side the body is a blob between edge
## points; from front and back it is one outline from collar to hem, whose
## height is counted 0 at the neck, 1 at the waist, 2 at the hip.
## [codeblock]
## var torso := SideTorsoPainter.new(brush, subject)
## torso.paint(hips.yoke)
## torso.paint_sash()
## [/codeblock]

# Half width at each height, from front (y) and back (z).
const _COAT_SHAPE: Array[Vector3] = [
	Vector3(0.0, 3.3, 3.3), Vector3(0.24, 6.1, 6.1), Vector3(0.5, 7.7, 6.6), Vector3(0.7, 7.7, 6.1), Vector3(0.9, 6.2, 5.6), Vector3(1.1, 4.9, 4.9),
	Vector3(1.28, 4.5, 4.5), Vector3(1.46, 5.2, 5.2), Vector3(1.68, 7.4, 7.4), Vector3(1.92, 9.2, 9.2), Vector3(2.2, 10.1, 10.1),
]
const _SWEATER_SHAPE: Array[Vector3] = [
	Vector3(0.0, 3.3, 3.3), Vector3(0.24, 6.1, 6.1), Vector3(0.5, 7.6, 6.7), Vector3(0.7, 7.6, 6.4), Vector3(0.9, 6.7, 6.0), Vector3(1.1, 5.9, 5.9),
	Vector3(1.28, 5.8, 5.8), Vector3(1.46, 6.2, 6.2), Vector3(1.68, 7.4, 7.4), Vector3(1.92, 9.0, 9.0), Vector3(2.2, 9.7, 9.7),
]
## A man's: as wide from the ribs down, without a waist.
const _MANS_SWEATER_SHAPE: Array[Vector3] = [
	Vector3(0.0, 3.5, 3.5), Vector3(0.24, 6.6, 6.6), Vector3(0.5, 7.6, 7.4), Vector3(0.7, 7.5, 7.3), Vector3(0.9, 7.2, 7.1), Vector3(1.1, 6.9, 6.9),
	Vector3(1.28, 6.8, 6.8), Vector3(1.46, 6.9, 6.9), Vector3(1.68, 7.2, 7.2), Vector3(1.92, 7.7, 7.7), Vector3(2.2, 8.2, 8.2),
]

var outline: PackedVector2Array

var _brush: SideBrush
var _s: SideSubject
var _pelvis: Vector2
var _waist: Vector2
var _neck: Vector2
var _spine: PackedVector2Array ## Neck, waist and pelvis as seen.
var _tilt: float ## Of the pelvis, radians.
var _lean: float ## Of the chest, radians.


func _init(brush: SideBrush, subject: SideSubject) -> void:
	_brush = brush
	_s = subject
	var trunk := _s.frame.trunk
	_pelvis = trunk.pelvis
	_waist = trunk.waist
	_neck = trunk.neck
	_tilt = deg_to_rad(_s.v[SidePose.SP])
	_lean = deg_to_rad(trunk.lean)
	for point: Vector2 in [_neck, _waist, _pelvis]:
		_spine.append(_s.frame.project(point))
	outline = _get_full_outline() if _s.is_full else _get_side_outline()


## `yoke`: the trousers under the hem, which take the coat's shadow.
func paint(yoke: PackedVector2Array) -> void:
	SideHeads.paint_neck(_brush, _s)
	if not yoke.is_empty() and not _s.is_plain:
		_brush.canvas.push_clip(yoke)
		_brush.fill(SideBrush.shifted(outline, Vector2(-0.7, 3.2)), _s.colors[SidePalette.PANTS_DARK])
		_brush.canvas.pop_clip(1)
	if _s.is_lead and _s.is_full:
		for side: int in 2:
			_brush.ink(_get_slope(side), SideBrush.LINE * 2.0)
	_brush.add(outline, _s.colors[SidePalette.COAT])
	var dark := _s.colors[SidePalette.COAT_DARK]
	if _s.is_full:
		var side := SideBrush.curve(PackedVector2Array([_on(0.74, -7.2), _on(0.84, -4.9), _on(1.05, -3.6), _on(1.45, -3.9), _on(1.8, -5.6), _on(2.3, -7.2)]))
		side.append_array([_on(2.3, -14.0), _on(1.2, -9.0), _on(0.74, -9.0)])
		_brush.shade_area(side, dark)
	else:
		_brush.shade_line(SideBrush.curve(PackedVector2Array([_at(_pelvis, _tilt, -6.0, 3.0), _at(_waist, _tilt, -5.0, 0.0), _at(_neck, _lean, -7.0, 6.0), _at(_neck, _lean, -5.0, 1.0)])), 6.0, dark)
	_brush.flush()
	if _s.is_full and not _s.is_plain:
		_join_shoulder(SideRig.FAR)
		_join_shoulder(SideRig.NEAR)


## Light, folds and collar; after the coat's upper tail.
func paint_front() -> void:
	if _s.is_plain:
		return
	if _s.is_full:
		if _s.is_front:
			if _s.frame.body.head == SideBody.Head.WOMAN:
				_shade_chest()
			if not _s.is_lead or _s.look.costume == null:
				_shade_collar()
		else:
			_shade_back()
	if not _s.is_back and _s.look.costume == null:
		_paint_opening()


## What a costume adds, on the coat and on its skirt (null without one).
func paint_costume(robe: SideSkirt) -> void:
	if _s.look.costume == null:
		return
	if _s.has_bare_chest:
		_join_trousers()
	var skirt := SideClothChart.on_skirt(_s, robe.outline, robe.first, robe.last) if robe != null else null
	SideCostumePainter.paint(_brush, _s, SideClothChart.on_trunk(_s, outline, 2.16 if robe == null else 1.7), skirt)


func paint_sash() -> void:
	if not _s.has_sash:
		if _s.look.costume == null:
			_paint_hem()
	elif _s.is_full:
		_paint_full_sash()
	else:
		_paint_side_sash()


## A point of the body as seen: from `origin`, in axes leaning by `lean`.
func _at(origin: Vector2, lean: float, x: float, y: float) -> Vector2:
	return _s.frame.project(origin + Vector2(x, y).rotated(lean))


# The body's edge: as deep as x from the side, `wide` from the front, and
# between the two while turning.
func _get_rim(origin: Vector2, lean: float, x: float, y: float, wide: float) -> Vector2:
	var middle := _at(origin, lean, 0.0, y)
	var across := signf(x) * _s.frame.face * wide * absf(_s.frame.sine)
	if _s.is_full:
		return Vector2(middle.x + across * minf(1.0, absf(x) / 5.0), middle.y)
	var step := _at(origin, lean, x, y) - middle
	var length := step.length()
	if length < 0.01:
		return Vector2(middle.x + across, middle.y)
	var size := Vector2(length, across).length()
	var share := minf(1.0, length / 2.0 + 0.01)
	var way := signf(across if across != 0.0 else step.x)
	return Vector2(middle.x + step.x / length * size * share + (1.0 - share) * way * size, middle.y + step.y)


# A point of the body from front or back: height, then across.
func _on(height: float, across: float) -> Vector2:
	var part := 0 if height < 1.0 else 1
	var point := _spine[part].lerp(_spine[part + 1], height - part)
	var roll := _s.v[SidePose.ROLL] * clampf(-0.55 + 1.55 * height / 1.7, -0.55, 1.0)
	return point + Vector2(across * absf(_s.frame.sine), across * _s.frame.sine * roll)


func _get_full_outline() -> PackedVector2Array:
	var left := PackedVector2Array()
	var right := PackedVector2Array()
	for row: Vector3 in _get_shape():
		var half := (row.y if _s.is_front else row.z) * _get_build(row.x) * (1.0 - 0.1 * smoothstep(1.5, 1.7, row.x) if _s.is_lead else 1.0)
		left.append(_on(row.x, -half))
		right.append(_on(row.x, half))
	right.reverse()
	var out := ShapeCanvas.smooth(left, 8)
	out.append_array(ShapeCanvas.smooth(PackedVector2Array([left[-1], _on(2.27, -5.0), _on(2.29, 0.0), _on(2.27, 5.0), right[0]]), 8))
	out.append_array(ShapeCanvas.smooth(right, 8))
	return out


# How wide this body is at a height, against its type.
func _get_build(height: float) -> float:
	var build := _s.frame.body.build
	if _s.is_lead and _s.is_modern and _s.frame.body.head != SideBody.Head.WOMAN:
		# A shirt hangs straight from a broad chest over the trousers.
		build = Vector3(build.x * 1.06, 1.16, 1.2)
	return lerpf(build.x, build.y, smoothstep(0.6, 1.2, height)) if height < 1.3 else lerpf(build.y, build.z, smoothstep(1.4, 1.9, height))


func _get_shape() -> Array[Vector3]:
	if not _s.is_modern:
		return _COAT_SHAPE
	return _SWEATER_SHAPE if _s.frame.body.head == SideBody.Head.WOMAN else _MANS_SWEATER_SHAPE


func _get_side_outline() -> PackedVector2Array:
	if _s.is_lead and _s.frame.body.head != SideBody.Head.WOMAN:
		return _get_mans_side_outline()
	# Drawing a bow opens the chest towards us.
	var open := clampf((-_s.v[SidePose.TW] - 0.7) / 0.7, 0.0, 1.0) * 2.4
	var hip := 0.7 if _s.is_modern else 0.0 # Over the buttocks, no sash holds it in.
	return SideBrush.blob(PackedVector2Array([
		_get_rim(_pelvis, _tilt, -6.4 - hip, 2.0, 7.2), _get_rim(_pelvis, _tilt, -6.2, -4.0, 6.8), _get_rim(_waist, _tilt, -5.0 - open * 0.3, 0.0, 6.0),
		_get_rim(_neck, _lean, -6.7 - open, 9.0, 7.6), _get_rim(_neck, _lean, -6.1 - open, 3.4, 8.0), _get_rim(_neck, _lean, -3.7, 0.6, 3.4),
		_get_rim(_neck, _lean, 1.8, 1.0, 3.4), _get_rim(_neck, _lean, 6.0 + open, 3.6, 8.0), _get_rim(_neck, _lean, 7.6 + open * 0.5, 8.8, 7.6),
		_get_rim(_waist, _tilt, 5.0, -0.5, 6.0), _get_rim(_pelvis, _tilt, 6.0, -4.0, 6.8), _get_rim(_pelvis, _tilt, 6.3, 2.0, 7.2),
	]))


# Deeper in the chest than at the waist, the back softly curved.
func _get_mans_side_outline() -> PackedVector2Array:
	var hip := 1.0 if _s.is_modern else 0.0
	return SideBrush.blob(PackedVector2Array([
		_get_rim(_pelvis, _tilt, -6.6, 2.0 + hip, 7.6), _get_rim(_pelvis, _tilt, -6.3, -4.0, 7.2), _get_rim(_waist, _tilt, -5.4, 0.0, 6.8),
		_get_rim(_neck, _lean, -7.2, 9.6, 8.4), _get_rim(_neck, _lean, -6.6, 4.0, 8.4), _get_rim(_neck, _lean, -3.7, 0.6, 3.6),
		_get_rim(_neck, _lean, 1.8, 1.0, 3.6), _get_rim(_neck, _lean, 6.4, 4.0, 8.4), _get_rim(_neck, _lean, 8.2, 9.6, 8.4),
		_get_rim(_waist, _tilt, 6.0, -0.5, 6.8), _get_rim(_pelvis, _tilt, 6.2, -4.0, 7.2), _get_rim(_pelvis, _tilt, 6.5, 2.0 + hip, 7.6),
	]))


func _get_slope(side: int) -> PackedVector2Array:
	return _s.get_shoulder_slope(side, 4.1 - 1.2 * _s.arm_width)


# Repaints the upper half of the sleeve over the body's ink and lays one
# slope from collar to shoulder, so the line starts only at the armpit.
func _join_shoulder(side: int) -> void:
	var shoulder := _s.joint(SideRig.SH, side)
	var elbow := _s.joint(SideRig.EL, side)
	var along := (elbow - shoulder).normalized()
	var out := along.orthogonal() * -1.0
	var middle := shoulder.lerp(elbow, 0.5)
	var radius := 4.1 - 1.2 * _s.arm_width
	var collar := _at(_neck, _lean, 0.0, 0.0)
	var way := 1.0 if shoulder.x >= _s.at[SideRig.NECK].x else -1.0
	var slope := SideBrush.curve(PackedVector2Array([
		collar + Vector2(-way * 0.4, -1.3), collar + Vector2(way * 4.0, -0.9), shoulder + Vector2(-way * 1.6, -radius - SideLine.outline(SideBrush.LINE) * 0.7), shoulder + Vector2(way * radius * 0.55, -radius * 0.86),
	]))
	slope.append_array([shoulder + Vector2(0.0, 0.5), shoulder + Vector2(-way * 2.5, 3.0), collar + Vector2(way * 1.5, 6.0)])
	if _s.is_lead:
		slope = _get_slope(side)
	_brush.fill(slope, _s.colors[SidePalette.COAT])
	var half := PackedVector2Array([shoulder - along * 8.0 - out * 8.0, middle - out * 8.0, middle + out * 8.0, shoulder - along * 8.0 + out * 8.0])
	paint_sleeve_inside(_brush, _s, side, half)


## The sleeve without ink, only within `area`.
static func paint_sleeve_inside(brush: SideBrush, s: SideSubject, side: int, area: PackedVector2Array) -> void:
	var sleeve := SideArmPainter.get_upper_shape(s, side)
	brush.canvas.push_clip(area)
	brush.fill_faded(sleeve, s.joint(SideRig.SH, side), s.joint(SideRig.EL, side), s.colors[SidePalette.COAT], SideArmPainter.get_sleeve_end(s, side))
	brush.canvas.push_clip(sleeve)
	brush.fill(SideArmPainter.get_upper_shade(s, side), s.colors[SidePalette.COAT_DARK])
	brush.canvas.pop_clip(2)


# Only light and a soft shadow, no line: the coat is thick cloth.
func _shade_chest() -> void:
	var canvas := _brush.canvas
	var dusk := 0.62 if _s.is_modern else 1.0
	var dark := _s.colors[SidePalette.COAT_DARK]
	canvas.push_clip(outline)
	canvas.fill_glow(_on(0.52, 1.5), 6.2 * absf(_s.frame.sine), Color(_s.colors[SidePalette.COAT_LIT], 0.4))
	var fall := SideBrush.curve(PackedVector2Array([
		_on(0.6, -9.0), _on(0.76, -6.9), _on(0.88, -5.1), _on(0.93, -3.3), _on(0.91, -1.4), _on(0.89, 0.0), _on(0.91, 1.4), _on(0.93, 3.3), _on(0.88, 5.1), _on(0.76, 6.9), _on(0.6, 9.0),
	]))
	fall.append_array([_on(1.45, 9.0), _on(1.45, -9.0)])
	canvas.fill_gradient(fall, _on(0.8, 0.0), _on(1.42, 0.0), [0.0, 0.35, 1.0], [Color(dark, 0.95 * dusk), Color(dark, 0.8 * dusk), Color(dark, 0.0)])
	canvas.pop_clip(1)


# The chin's shadow on the collar.
func _shade_collar() -> void:
	var center := _at(_neck, _lean, -0.5, -0.4)
	var cloth := PackedVector2Array([Vector2(-9.0, 2.0), Vector2(-3.5, -0.4), Vector2(-1.0, -0.9), Vector2(2.0, -0.9), Vector2(4.3, -0.1), Vector2(9.0, 2.6), Vector2(10.0, 9.0), Vector2(-9.0, 9.0)])
	_brush.canvas.push_clip(SideBrush.shifted(cloth, center))
	_brush.fill(SideBrush.ellipse(center, Vector2(5.4, 3.1)), _s.colors[SidePalette.COAT_DARK])
	_brush.canvas.pop_clip(1)


# The hair's shadow on the shoulders, the hollow of the back, the collar.
func _shade_back() -> void:
	var canvas := _brush.canvas
	var dark := _s.colors[SidePalette.COAT_DARK]
	canvas.push_clip(outline)
	canvas.fill_gradient(PackedVector2Array([_on(-0.2, -9.0), _on(-0.2, 9.0), _on(0.42, 9.0), _on(0.42, -9.0)]), _on(0.05, 0.0), _on(0.42, 0.0), [0.0, 1.0], [Color(dark, 0.9), Color(dark, 0.0)])
	var hollow := SideBrush.curve(PackedVector2Array([_on(0.55, 0.0), _on(1.0, -0.8), _on(1.5, -1.5)]))
	hollow.append_array(SideBrush.curve(PackedVector2Array([_on(1.5, 1.5), _on(1.0, 0.8), _on(0.55, 0.0)])))
	canvas.fill_gradient(hollow, _on(0.55, 0.0), _on(1.5, 0.0), [0.0, 0.55, 1.0], [Color(dark, 0.0), Color(dark, 0.6), Color(dark, 0.1)])
	canvas.pop_clip(1)
	if _s.look.costume != null:
		return
	_paint_collar(SideBrush.curve(PackedVector2Array([_on(-0.03, -4.0), _on(0.0, -2.0), _on(0.01, 0.0), _on(0.0, 2.0), _on(-0.03, 4.0)])))


# The seam down the chest and the round neckline.
func _paint_opening() -> void:
	if not _s.is_modern:
		var seam := PackedVector2Array([_on(0.02, 0.0), _on(0.6, 0.0), _on(1.6, 0.0)])
		if not _s.is_full:
			seam = SideBrush.curve(PackedVector2Array([_at(_neck, _lean, 1.7, 1.4), _at(_neck, _lean, 4.4, 5.0), _at(_neck, _lean, 2.2, 10.0), _at(_waist, _tilt, 1.4, 0.0)]))
		_brush.trim(seam, _s.colors[SidePalette.GOLD], 1.2)
	if not _s.is_full:
		# Half turned, it is as wide as the neck shown there.
		var wide := 1.12 / absf(_s.frame.cosine) if _s.is_quarter else 1.0
		_paint_collar(SideBrush.curve(PackedVector2Array([_at(_neck, _lean, -3.55 * wide, -0.05), _at(_neck, _lean, -wide, 0.85), _at(_neck, _lean, 1.65 * wide, 0.95)])))
		return
	var skin := SideBrush.curve(PackedVector2Array([_on(-0.05, -3.4), _on(0.06, -2.2), _on(0.1, 0.0), _on(0.06, 2.2), _on(-0.05, 3.4)]))
	skin.append_array([_on(-0.16, 2.6), _on(-0.16, -2.6)])
	_brush.fill(skin, _s.colors[SidePalette.SKIN_DARK])
	_paint_collar(SideBrush.curve(PackedVector2Array([_on(-0.05, -4.2), _on(0.06, -2.4), _on(0.1, 0.0), _on(0.06, 2.4), _on(-0.05, 4.2)])))


func _paint_collar(line: PackedVector2Array) -> void:
	var width := 1.6 if _s.is_modern else 1.9
	_brush.line_around(line, width, 1.5)
	_brush.trim(line, _s.colors[SidePalette.GOLD], width)


# The sweater's coral hem.
func _paint_hem() -> void:
	if _s.is_plain:
		return
	var hem := PackedVector2Array([_on(2.14, -12.0), _on(2.189, -5.0), _on(2.21, 0.0), _on(2.189, 5.0), _on(2.14, 12.0)])
	if not _s.is_full:
		hem = SideBrush.curve(PackedVector2Array([_get_rim(_pelvis, _tilt, -8.0, 1.4, 9.0), _at(_pelvis, _tilt, 0.0, 2.2), _get_rim(_pelvis, _tilt, 8.0, 1.4, 9.0)]))
	_brush.canvas.push_clip(outline)
	_brush.trim(hem, _s.colors[SidePalette.GOLD], 2.2)
	_brush.canvas.pop_clip(1)


# Trousers go up to the waist: covers the line where a shirt would end.
func _join_trousers() -> void:
	const RADIUS: float = 5.0
	if _s.is_plain:
		return
	var near := _s.joint(SideRig.HIP, _s.near)
	var area := SideBrush.limb(_s.joint(SideRig.HIP, _s.far), near, RADIUS, RADIUS) if _s.is_full else SideBrush.dot(near, RADIUS)
	_brush.canvas.push_cut(outline)
	_brush.fill(area, _s.colors[SidePalette.PANTS])
	_brush.canvas.pop_clip(1)


func _paint_full_sash() -> void:
	var sash := _get_sash_edge(1.57, 0.05)
	var low := _get_sash_edge(1.87, 0.06)
	low.reverse()
	sash.append_array(low)
	var canvas := _brush.canvas
	canvas.push_clip(outline)
	_brush.add(sash, _s.colors[SidePalette.SASH])
	_brush.shade_area(PackedVector2Array([_on(1.1, -12.0), _on(1.1, -3.3), _on(1.5, -3.6), _on(1.9, -5.4), _on(1.9, -12.0)]), _s.colors[SidePalette.SASH_DARK])
	_brush.flush()
	canvas.pop_clip(1)
	if _s.is_plain:
		return
	canvas.push_clip(sash)
	canvas.stroke(outline, true, SideBrush.INK, SideLine.outline(0.7))
	canvas.pop_clip(1)
	if _s.is_front:
		_brush.draw(SideBrush.dot(_on(1.78, 0.0), 1.5), _s.colors[SidePalette.GOLD])


func _get_sash_edge(height: float, sag: float) -> PackedVector2Array:
	return SideBrush.curve(PackedVector2Array([_on(height, -11.0), _on(height + sag, -4.0), _on(height + sag * 1.3, 0.0), _on(height + sag, 4.0), _on(height, 11.0)]))


func _paint_side_sash() -> void:
	_brush.draw(SideBrush.blob(PackedVector2Array([
		_get_rim(_pelvis, _tilt, -6.6, -1.6, 7.4), _get_rim(_pelvis, _tilt, -5.9, -7.0, 6.6), _at(_pelvis, _tilt, 0.0, -6.6),
		_get_rim(_pelvis, _tilt, 5.8, -7.0, 6.6), _get_rim(_pelvis, _tilt, 6.6, -1.4, 7.4), _at(_pelvis, _tilt, 0.0, -0.6),
	])), _s.colors[SidePalette.SASH])
	if _s.is_plain:
		return
	_brush.trim(SideBrush.curve(PackedVector2Array([_get_rim(_pelvis, _tilt, -5.8, -3.8, 6.4), _at(_pelvis, _tilt, 0.0, -3.2), _get_rim(_pelvis, _tilt, 5.8, -3.8, 6.4)])), _s.colors[SidePalette.SASH_FOLD], 0.8)
	if not _s.is_back:
		_brush.draw(SideBrush.dot(_at(_pelvis, _tilt, 4.4, -3.8), 1.9), _s.colors[SidePalette.GOLD])
