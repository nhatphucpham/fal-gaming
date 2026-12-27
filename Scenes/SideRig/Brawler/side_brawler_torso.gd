class_name SideBrawlerTorso
extends RefCounted
## Front and back of a broad body: neck, shoulders and chest as one piece,
## bare with its muscles or in a jacket with crossed collar, and the sash.
## Heights along the spine are 0 at the neck, 1 at the waist, 2 at the
## pelvis; sideways the unit is the figure's own.

const NECK_WIDTH := Vector2(5.6, 5.0)
const _SHAPE: Array[Vector2] = [
	Vector2(-0.06, 5.2), Vector2(0.08, 8.0), Vector2(0.22, 12.2), Vector2(0.4, 14.0), Vector2(0.58, 13.4), Vector2(0.8, 11.2),
	Vector2(1.0, 10.0), Vector2(1.3, 9.5), Vector2(1.6, 9.7), Vector2(1.86, 10.0),
]
const _CAP: float = 5.7

var outline: PackedVector2Array
var sash: PackedVector2Array

var _brush: SideBrush
var _s: SideSubject
var _neck: Vector2
var _waist: Vector2
var _pelvis: Vector2
var _open: float
var _is_sleeved: bool
var _cloth: Color
var _cloth_dark: Color


func _init(brush: SideBrush, subject: SideSubject) -> void:
	_brush = brush
	_s = subject
	_neck = _s.at[SideRig.NECK]
	_waist = _s.at[SideRig.WAIST]
	_pelvis = _s.at[SideRig.PELVIS]
	_open = absf(_s.frame.sine)
	_is_sleeved = _s.look.outfit == SideLook.Outfit.WRAP
	_cloth = _s.colors[SidePalette.COAT if _is_sleeved else SidePalette.SKIN]
	_cloth_dark = _s.colors[SidePalette.COAT_DARK if _is_sleeved else SidePalette.SKIN_DARK]
	outline = _edge(-1.0)
	var back := _edge(1.0)
	back.reverse()
	outline.append_array(back)


## Marks (height, sideways) as points.
func trace(marks: Array[Vector2]) -> PackedVector2Array:
	var out := PackedVector2Array()
	for mark: Vector2 in marks:
		out.append(_at(mark.x, mark.y))
	return out


func _at(height: float, sideways: float) -> Vector2:
	var spine := _neck.lerp(_waist, height) if height < 1.0 else _waist.lerp(_pelvis, height - 1.0)
	return spine + Vector2(sideways * _open, 0.0)


func _edge(way: float) -> PackedVector2Array:
	var marks: Array[Vector2] = []
	for mark: Vector2 in _SHAPE:
		marks.append(Vector2(mark.x, mark.y * way))
	return SideBrush.curve(trace(marks))


func _line(marks: Array[Vector2], width: float) -> void:
	_brush.trim(SideBrush.curve(trace(marks)), _cloth_dark, width)


func _spot(marks: Array[Vector2], color: Color) -> void:
	_brush.fill(SideBrush.blob(trace(marks)), color)


# The same marks on both sides.
func _lines(marks: Array[Vector2], width: float) -> void:
	for way: float in [-1.0, 1.0]:
		_line(_mirror(marks, way), width)


func _mirror(marks: Array[Vector2], way: float) -> Array[Vector2]:
	var out: Array[Vector2] = []
	for mark: Vector2 in marks:
		out.append(Vector2(mark.x, mark.y * way))
	return out


## `arms`: their upper halves melt into the shoulders; the line between arm
## and body only starts at the armpit.
func paint(arms: Array[SideBrawlerArm]) -> void:
	var skin := _s.colors[SidePalette.SKIN]
	_brush.add(SideBrush.limb(_neck, Vector2(_s.at[SideRig.CROWN].x, _neck.y - 5.0), NECK_WIDTH.x, NECK_WIDTH.y), skin)
	_brush.add(outline, _cloth)
	for arm: SideBrawlerArm in arms:
		_brush.add(_get_yoke(arm.shoulder), _cloth)
	for arm: SideBrawlerArm in arms:
		_brush.add(SideBrush.dot(arm.shoulder, _CAP), _cloth)
	_brush.flush()
	if not _s.is_plain:
		_brush.canvas.push_clip(outline)
		if _is_sleeved:
			_paint_jacket()
		elif _s.is_front:
			_paint_chest()
		else:
			_paint_back()
		_brush.canvas.pop_clip(1)
	for arm: SideBrawlerArm in arms:
		_melt_shoulder(arm)
	if not _s.is_plain:
		_brush.fill(SideBrush.ellipse(_at(-0.04, -0.3), Vector2(4.9, 3.0 if _s.is_front else 2.0)), _s.colors[SidePalette.SKIN_DARK])


# From neck to shoulder, sloping.
func _get_yoke(shoulder: Vector2) -> PackedVector2Array:
	var way := -1.0 if shoulder.x < _neck.x else 1.0
	var top := _at(-0.17, 4.4 * way)
	var points := SideBrush.curve(PackedVector2Array([top, top + Vector2(way * 2.4, 2.6), Vector2(top.x + way * 5.6, maxf(top.y + 3.8, shoulder.y - 6.3)), shoulder + Vector2(-way * 0.5, -5.7)]))
	points.append(shoulder)
	points.append_array(trace([Vector2(0.4, 10.0 * way), Vector2(0.3, 0.0), Vector2(-0.17, 0.0)]))
	return points


func _melt_shoulder(arm: SideBrawlerArm) -> void:
	var shoulder := arm.shoulder
	var way := -1.0 if shoulder.x < _neck.x else 1.0
	_brush.canvas.push_clip(SideBrush.shifted(PackedVector2Array([Vector2(-20.0, -9.0), Vector2(20.0, -9.0), Vector2(20.0, 9.0), Vector2(-20.0, 9.0)]), shoulder))
	_brush.fill(arm.get_upper(), _cloth)
	arm.tone_upper()
	_brush.canvas.pop_clip(1)
	_brush.trim(SideBrush.curve(PackedVector2Array([shoulder + Vector2(-way * 4.6, -2.6), shoulder + Vector2(-way * 5.6, 1.6), shoulder + Vector2(-way * 4.8, 5.0)])), _cloth_dark, 1.0)


# The body's side away from the light.
func _paint_dark_side(marks: Array[Vector2]) -> void:
	var points := SideBrush.curve(trace(marks))
	points.append_array(trace([Vector2(1.9, -14.0), Vector2(0.4, -17.0)]))
	_brush.fill(points, _cloth_dark)


func _paint_chest() -> void:
	var skin := _s.colors[SidePalette.SKIN]
	_spot([Vector2(0.56, -11.6), Vector2(0.66, 0.0), Vector2(0.56, 11.6), Vector2(0.95, 9.0), Vector2(1.5, 7.4), Vector2(1.5, -7.4), Vector2(0.95, -9.0)], _s.colors[SidePalette.SKIN_MID])
	for way: float in [-1.0, 1.0]:
		_spot(_mirror([Vector2(0.24, 0.7), Vector2(0.18, 6.0), Vector2(0.3, 12.4), Vector2(0.5, 11.6), Vector2(0.64, 6.4), Vector2(0.6, 0.8)], way), skin)
		for height: float in [0.76, 0.97, 1.2]:
			_spot(_mirror([Vector2(height, 0.6), Vector2(height, 4.6), Vector2(height + 0.16, 4.9), Vector2(height + 0.17, 0.6)], way), skin)
	_paint_dark_side([Vector2(0.44, -14.5), Vector2(0.6, -10.6), Vector2(0.9, -7.8), Vector2(1.3, -7.0), Vector2(1.9, -7.6)])
	_lines([Vector2(0.46, 12.4), Vector2(0.62, 7.0), Vector2(0.62, 1.4), Vector2(0.56, 0.0)], 1.5)
	_lines([Vector2(0.13, 8.6), Vector2(0.17, 4.0), Vector2(0.14, 1.0)], 1.0)
	_lines([Vector2(1.02, 8.4), Vector2(1.3, 6.4), Vector2(1.6, 4.4)], 0.9)
	_line([Vector2(0.18, 0.0), Vector2(0.4, 0.0), Vector2(0.58, 0.0)], 1.0)
	_line([Vector2(0.66, 0.0), Vector2(1.0, 0.0), Vector2(1.44, 0.0)], 0.9)


func _paint_back() -> void:
	_spot([Vector2(0.1, 0.0), Vector2(0.5, -2.6), Vector2(1.0, -1.8), Vector2(1.6, -3.0), Vector2(1.6, 3.0), Vector2(1.0, 1.8), Vector2(0.5, 2.6)], _s.colors[SidePalette.SKIN_MID])
	_paint_dark_side([Vector2(0.44, -14.5), Vector2(0.6, -11.0), Vector2(0.9, -8.0), Vector2(1.3, -7.2), Vector2(1.9, -7.8)])
	_line([Vector2(0.12, 0.0), Vector2(0.8, 0.0), Vector2(1.6, 0.0)], 1.1)
	_lines([Vector2(0.16, 10.6), Vector2(0.4, 7.6), Vector2(0.62, 3.0), Vector2(0.8, 0.8)], 1.1)
	_lines([Vector2(0.34, 11.6), Vector2(0.5, 9.4), Vector2(0.6, 5.6)], 0.9)
	_lines([Vector2(0.66, 12.0), Vector2(0.95, 6.8), Vector2(1.36, 2.2)], 1.0)


# The near flap of a crossed jacket lies over the far one.
func _paint_jacket() -> void:
	_paint_dark_side([Vector2(0.44, -14.5), Vector2(0.6, -11.0), Vector2(0.9, -8.4), Vector2(1.3, -7.6), Vector2(1.9, -8.2)])
	if _s.is_back:
		_line([Vector2(0.5, 0.0), Vector2(1.0, 0.4), Vector2(1.7, 0.0)], 1.0)
		_lines([Vector2(0.4, 9.6), Vector2(0.62, 5.6)], 1.0)
		return
	_brush.fill(trace([Vector2(-0.14, -5.0), Vector2(0.4, 0.0), Vector2(-0.14, 5.0)]), _s.colors[SidePalette.SKIN])
	for edge: Array[Vector2] in [
			[Vector2(-0.14, -5.0), Vector2(0.4, 0.0)] as Array[Vector2],
			[Vector2(-0.14, 5.0), Vector2(0.4, 0.0), Vector2(0.9, -5.0), Vector2(1.5, -8.4)] as Array[Vector2]]:
		var line := SideBrush.curve(trace(edge))
		_brush.trim(line, SideBrush.INK, 3.8)
		_brush.trim(line, _s.colors[SidePalette.GOLD], 2.3)
	_line([Vector2(0.9, 6.0), Vector2(1.5, 2.0)], 0.9)


func paint_sash() -> void:
	sash = SideBrush.curve(trace(_sash_edge(1.5, 0.05)))
	var low := SideBrush.curve(trace(_sash_edge(1.9, 0.07)))
	low.reverse()
	sash.append_array(low)
	_brush.add(sash, _s.colors[SidePalette.SASH])
	_brush.shade_area(trace([Vector2(1.4, -12.0), Vector2(1.4, -6.4), Vector2(2.1, -7.4), Vector2(2.1, -12.0)]), _s.colors[SidePalette.SASH_SHADE])
	_brush.flush()
	_brush.trim(SideBrush.curve(trace([Vector2(1.7, -9.0), Vector2(1.76, 0.0), Vector2(1.7, 9.0)])), _s.colors[SidePalette.SASH_FOLD], 0.8)
	if _s.is_front:
		_brush.draw(SideBrush.dot(_at(1.74, 0.0), 2.3), _s.colors[SidePalette.KNOT])


func _sash_edge(height: float, sag: float) -> Array[Vector2]:
	return [Vector2(height, -10.3), Vector2(height + sag, -5.0), Vector2(height + sag * 1.3, 0.0), Vector2(height + sag, 5.0), Vector2(height, 10.3)]
