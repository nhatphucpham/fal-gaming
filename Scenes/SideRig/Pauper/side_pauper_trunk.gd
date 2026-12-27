class_name SidePauperTrunk
extends RefCounted
## A bent back, flat chest and hollow belly in a thin shirt tied with a rope
## of straw, and the shirt's hem below it. RAGS hang open over collarbone
## and ribs, torn and patched; HOMESPUN is the same shirt while it was whole,
## closed to the neck.

const LINE: float = SidePauperArm.LINE
const _HEM_STEPS: int = 14

var outline: PackedVector2Array
var neck: PackedVector2Array

var _brush: SideBrush
var _s: SideSubject
var _is_torn: bool
var _wide: float ## 1 seen from front or back, 0 from the side.
var _spine: float
var _lean: float
var _pelvis: Vector2
var _waist: Vector2
var _neck: Vector2


func _init(brush: SideBrush, subject: SideSubject) -> void:
	_brush = brush
	_s = subject
	_is_torn = _s.look.outfit == SideLook.Outfit.RAGS
	_wide = absf(_s.frame.sine)
	_spine = deg_to_rad(_s.v[SidePose.SP])
	_lean = deg_to_rad(_s.frame.trunk.lean)
	_pelvis = _s.frame.local[SideRig.PELVIS]
	_waist = _s.frame.local[SideRig.WAIST]
	_neck = _s.frame.local[SideRig.NECK]
	outline = SideBrush.blob(PackedVector2Array([_rim_low(-4.3, 0.0, 5.8), _rim_waist(-4.6, 1.0), _rim_high(-6.3, 11.0, 5.2), _rim_high(-5.4, 4.6, 6.2), _rim_high(-2.6, 0.2, 3.2),
		_rim_high(1.8, 0.2, 3.2), _rim_high(3.8, 4.8, 6.2), _rim_high(4.3, 10.4, 5.2), _rim_waist(3.1, 0.6), _rim_low(4.1, 0.0, 5.8)]))
	neck = SideBrush.limb(_high(0.0, 0.0), _get_nape(), 2.3, 2.0)


## Adds neck and shirt to the brush's group.
func add() -> void:
	_brush.add(neck, _s.colors[SidePalette.SKIN])
	_brush.add(outline, _s.colors[SidePalette.COAT])
	var edge := PackedVector2Array()
	var spots: Array[Vector2] = [_low(0.0, 1.0), _at(_waist, _spine, 0.0, 0.0), _high(0.0, 9.0), _high(0.0, 3.0)]
	var widths: Array[float] = [2.6, 2.6, 3.0, 5.0]
	for index: int in spots.size():
		edge.append(spots[index] - Vector2(widths[index] * _s.frame.face, 0.0))
	var out := Vector2(18.0 * _s.frame.face, 0.0)
	_brush.shade_area(SideBrush.curve(edge) + PackedVector2Array([_s.at[SideRig.NECK] - out, _s.at[SideRig.PELVIS] - out + Vector2(0.0, 3.0)]), _s.colors[SidePalette.COAT_DARK])


func paint_details() -> void:
	if _s.is_plain:
		return
	_brush.canvas.push_clip(outline)
	if _s.is_back:
		_paint_back()
	elif _is_torn:
		_paint_open_chest()
	else:
		_paint_collar()
	_brush.canvas.pop_clip(1)
	if _is_torn:
		_sew_patch()
	_cast_chin()
	_paint_throat()


## The rope of straw, its knot and ends.
func paint_belt() -> void:
	var belt := SideBrush.blob(PackedVector2Array([_rim_low(-4.6, -1.2, 6.4), _rim_low(-4.6, -3.8, 5.9), _low(0.0, -3.6), _rim_low(4.2, -3.8, 5.9), _rim_low(4.4, -1.2, 6.4), _low(0.0, -0.8)]))
	_brush.draw(belt, _s.colors[SidePalette.SASH], LINE)
	if not _s.is_plain:
		var middle := _low(0.0, -2.4)
		_brush.canvas.push_clip(belt)
		for turn: int in range(-4, 5):
			_brush.trim(PackedVector2Array([middle + Vector2(turn * 1.9 - 0.8, 2.0), middle + Vector2(turn * 1.9 + 0.8, -2.0)]), _s.colors[SidePalette.SASH_DARK], 0.6)
		_brush.canvas.pop_clip(1)
	if not _s.is_back:
		_paint_rope_ends()


# They swing with the hem they hang on.
func _paint_rope_ends() -> void:
	const NARROWER: float = 0.72
	var hem := _s.strands[SideStrands.TAIL_F]
	var knot := _s.frame.project(_pelvis + Vector2(2.6, -3.0).rotated(_spine), 4.0)
	var long := PackedVector2Array()
	var short := PackedVector2Array()
	for index: int in hem.size():
		var down := knot + (hem[index] - hem[0]) * Vector2(NARROWER, 1.0)
		long.append(down)
		if index < hem.size() - 1:
			short.append(down + Vector2(index * 0.9 * _s.frame.face, -index * 0.3))
	var thin := func(_t: float) -> float: return 0.55
	var frayed := func(t: float) -> float: return 0.6 + 0.3 * t
	_brush.add(SideBrush.band(short, thin, thin).get_outline(), _s.colors[SidePalette.SASH_DARK])
	_brush.add(SideBrush.band(long, frayed, frayed).get_outline(), _s.colors[SidePalette.SASH])
	_brush.add(SideBrush.dot(knot, 1.4), _s.colors[SidePalette.SASH])
	_brush.flush(LINE)


## The shirt below the belt, over the thighs; `thighs` take its shadow.
func paint_hem(thighs: Array[PackedVector2Array]) -> void:
	var ahead := _s.strands[SideStrands.TAIL_F]
	var behind := _s.strands[SideStrands.TAIL_B]
	var front := PackedVector2Array()
	var back := PackedVector2Array()
	var face := _s.frame.face
	for index: int in ahead.size():
		var t := float(index) / (ahead.size() - 1)
		var middle := ahead[index].lerp(behind[index], 0.5)
		var half := (ahead[index] - behind[index]) / 2.0
		half = Vector2(half.x + face * (_wide * (5.6 + 1.2 * t) + 0.6 * t), half.y * (1.0 - _wide * 0.8))
		front.append(middle + half)
		back.append(middle - half)
	var edge := _get_edge(front, back)
	front = SideBrush.curve(front)
	back = SideBrush.curve(back)
	var turned := back.duplicate()
	turned.reverse()
	var shirt := front + edge + turned
	_brush.cast(thighs, [shirt], Vector2(0.8, 2.4), 0.6)
	_brush.add(shirt, _s.colors[SidePalette.COAT])
	var dark := back if face > 0.0 else front
	var light := front if face > 0.0 else back
	var inner := PackedVector2Array()
	for index: int in dark.size():
		inner.append(dark[index].lerp(light[index], 0.24 + 0.06 * sin(index * 0.6)))
	inner.reverse()
	_brush.shade_area(dark + inner, _s.colors[SidePalette.COAT_DARK])
	_brush.flush(LINE)
	if _s.is_plain:
		return
	_brush.canvas.push_clip(shirt)
	for fold: Vector2 in [Vector2(0.3, SidePalette.COAT_LIGHT), Vector2(0.62, SidePalette.COAT_DARK)]:
		var line := PackedVector2Array()
		for index: int in range(dark.size() / 3, dark.size(), 4):
			line.append(light[index].lerp(dark[index], fold.x))
		_brush.trim(line, _s.colors[int(fold.y)], 0.6)
	_brush.canvas.pop_clip(1)


# From the front end to the back end: torn, or straight.
func _get_edge(front: PackedVector2Array, back: PackedVector2Array) -> PackedVector2Array:
	const RENT: int = 5
	var last := front.size() - 1
	var out := PackedVector2Array()
	for index: int in _HEM_STEPS + 1:
		var t := float(index) / _HEM_STEPS
		var low := front[last].lerp(back[last], t)
		var down := (low - front[last - 2].lerp(back[last - 2], t)).normalized()
		var length := 1.2 * sin(t * PI)
		if _is_torn:
			length = -0.9 * SideRags.noise(index) - 0.2 if index % 2 == 1 else 2.4 * SideRags.noise(index * 3.7 + 1.0)
			if index == RENT:
				length = -4.4
		out.append(low + down * length)
	return out


## Soft shade in place of ink where the near arm lies on the shirt, and a
## line that grows from nothing at the armpit. The caller clears the areas.
func blend_shoulder(arm: SidePauperArm) -> void:
	const BARE_LENGTH: float = 6.6
	const GROWTH: float = 4.6
	var place := Transform2D((arm.elbow - arm.shoulder).angle(), arm.shoulder)
	var upper := arm.get_upper()
	var dark := _s.colors[SidePalette.COAT_DARK]
	_brush.canvas.push_clip(outline)
	for layer: Vector2 in [Vector2(5.4, 0.45), Vector2(3.2, 0.9)]:
		_brush.canvas.stroke_gradient(upper, true, layer.x, place * Vector2(0.5, 0.0), place * Vector2(14.0, 0.0), [0.0, 0.5, 1.0], [Color(dark, 0.0), Color(dark, layer.y), Color(dark, 0.3 * layer.y)])
	_brush.canvas.pop_clip(1)
	_brush.bare_areas = [outline]
	_brush.bare_from = place * Vector2(BARE_LENGTH - GROWTH, 0.0)
	_brush.bare_to = place * Vector2(BARE_LENGTH + GROWTH, 0.0)


# ---- What shows on the shirt ----

func _paint_open_chest() -> void:
	var skin_dark := _s.colors[SidePalette.SKIN_DARK]
	var face := _s.frame.face
	if _s.is_front:
		var left := PackedVector2Array()
		var right := PackedVector2Array()
		var spots: Array[Vector2] = [_high(0.0, -2.0), _high(0.0, 5.0), _high(0.0, 12.0), _at(_waist, _spine, 0.0, 1.0)]
		var halves: Array[float] = [2.6, 2.7, 1.8, 0.3]
		for index: int in spots.size():
			left.append(spots[index] - Vector2(halves[index], 0.0))
			right.append(spots[index] + Vector2(halves[index] * 0.9, 0.0))
		left = SideBrush.curve(left)
		right = SideBrush.curve(right)
		var turned := right.duplicate()
		turned.reverse()
		var skin := left + turned
		_brush.fill(skin, _s.colors[SidePalette.SKIN])
		_brush.canvas.push_clip(skin)
		for side: float in [-1.0, 1.0]:
			_rib([_high(0.0, 2.4) + Vector2(side * 0.6, 0.0), _high(0.0, 1.8) + Vector2(side * 1.8, 0.0), _high(0.0, 2.2) + Vector2(side * 3.4, 0.0)], 0.8)
			for down: float in [5.2, 7.4, 9.6]:
				_rib([_high(0.0, down) + Vector2(side * 0.5, 0.0), _high(0.0, down + 0.5) + Vector2(side * 1.7, 0.0), _high(0.0, down + 1.6) + Vector2(side * 3.0, 0.0)], 0.7)
		_brush.trim(PackedVector2Array([_high(0.0, 4.4), _high(0.0, 10.4)]), skin_dark, 0.5)
		_brush.canvas.pop_clip(1)
		_brush.trim(left, SideBrush.INK, 0.9)
		_brush.trim(right, SideBrush.INK, 0.9)
		return
	var edge := SideBrush.curve(PackedVector2Array([_high(0.2, -2.0), _high(0.6, 4.0), _high(1.8, 10.0), _at(_waist, _spine, 3.4, 0.6)]))
	var open := edge + PackedVector2Array([_high(9.0, 14.0), _high(9.0, -2.0)])
	_brush.fill(open, _s.colors[SidePalette.SKIN])
	_brush.canvas.push_clip(open)
	_rib([_high(0.6, 2.4), _high(2.0, 3.0), _high(3.6, 2.6)], 0.8)
	for down: float in [5.4, 7.6, 9.8]:
		_rib([_high(1.2, down + 0.9), _high(2.6, down + 0.4), _high(4.4, down - 0.5)], 0.7)
	_brush.canvas.pop_clip(1)
	# The arm's own shade is there; a line would circle the shoulder.
	_brush.canvas.push_cut(SideBrush.dot(_s.joint(SideRig.SH, _s.near) - Vector2(0.0, 1.0), 4.8 if face != 0.0 else 0.0))
	_brush.trim(edge, SideBrush.INK, 0.9)
	_brush.canvas.pop_clip(1)


func _rib(points: Array, width: float) -> void:
	_brush.trim(SideBrush.curve(PackedVector2Array(points)), _s.colors[SidePalette.SKIN_DARK], width)


# One side of the shirt laid over the other, a small V of skin at the neck.
func _paint_collar() -> void:
	var dark := _s.colors[SidePalette.COAT_DARK]
	if _s.is_front:
		var point := _high(0.0, 5.2)
		_brush.fill(PackedVector2Array([_high(0.0, -1.0) - Vector2(2.8, 0.0), _high(0.0, -1.0) + Vector2(2.8, 0.0), point]), _s.colors[SidePalette.SKIN])
		_brush.trim(PackedVector2Array([_high(0.0, -0.6) - Vector2(3.0, 0.0), point]), SideBrush.INK, 0.9)
		_brush.trim(SideBrush.curve(PackedVector2Array([_high(0.0, -0.6) + Vector2(3.0, 0.0), point, _high(0.0, 11.0) - Vector2(1.6, 0.0), _at(_waist, _spine, 0.0, 1.0) - Vector2(2.4, 0.0)])), SideBrush.INK, 0.9)
		for button: float in [8.0, 12.5]:
			_brush.fill(SideBrush.dot(_high(0.0, button) - Vector2(2.2, 0.0), 0.75), dark)
		return
	_brush.fill(PackedVector2Array([_high(0.6, -1.0), _high(2.2, 3.4), _high(5.0, 1.4), _high(4.0, -2.0)]), _s.colors[SidePalette.SKIN])
	_brush.trim(PackedVector2Array([_high(0.4, -0.6), _high(2.2, 3.4), _high(4.6, 2.0)]), SideBrush.INK, 0.9)
	_brush.trim(SideBrush.curve(PackedVector2Array([_high(2.2, 3.4), _high(2.8, 9.0), _at(_waist, _spine, 2.0, 0.6)])), dark, 0.8)


# The spine stands out; rags have a rent that shows a shoulder blade.
func _paint_back() -> void:
	var dark := _s.colors[SidePalette.COAT_DARK]
	var neck_at := _s.at[SideRig.NECK]
	if _is_torn:
		var rent := SideBrush.blob(PackedVector2Array([_high(0.0, 5.4) + Vector2(1.6, 0.0), _high(0.0, 6.4) + Vector2(4.0, 0.0), _high(0.0, 9.6) + Vector2(2.6, 0.0), _high(0.0, 7.4) + Vector2(1.0, 0.0)]))
		_brush.fill(rent, _s.colors[SidePalette.SKIN])
		_brush.trim(rent + PackedVector2Array([rent[0]]), SideBrush.INK, 0.8)
	_brush.trim(PackedVector2Array([_high(0.0, 2.0), _high(0.0, 6.0)]), dark, 0.8)
	_brush.trim(SideBrush.curve(PackedVector2Array([neck_at + Vector2(-3.8, 5.6), neck_at + Vector2(-2.2, 8.4), neck_at + Vector2(-3.4, 10.4)])), dark, 0.8)


func _sew_patch() -> void:
	var up := deg_to_rad(6.0)
	if _s.is_back:
		SideRags.sew(_brush, outline, _high(0.0, 14.0) - Vector2(1.4, 0.0), Vector2.DOWN.rotated(-up), Vector2(2.8, 3.0), SideRags.PATCHES[0])
	elif _s.is_front:
		SideRags.sew(_brush, outline, _high(0.0, 13.0) + Vector2(3.6, 0.0), Vector2.DOWN.rotated(up), Vector2(1.7, 2.4), SideRags.PATCHES[0])
	else:
		SideRags.sew(_brush, outline, _high(-3.0, 13.4), (_high(0.0, 13.0) - _high(0.0, 0.0)).normalized(), Vector2(2.2, 2.6), SideRags.PATCHES[0])


func _cast_chin() -> void:
	var at := _s.at[SideRig.NECK] + Vector2(0.0 if _s.is_full else 1.6 * _s.frame.face, -1.6)
	_brush.cast([outline, neck], [SideBrush.ellipse(at, Vector2(5.4, 2.0 if _s.is_back else 2.8))], Vector2.ZERO, 0.7)


# Two strings of a thin neck.
func _paint_throat() -> void:
	if _s.is_back:
		return
	var low := _high(0.0, 0.0)
	var top := _get_nape()
	var skin_dark := _s.colors[SidePalette.SKIN_DARK]
	if _s.is_front:
		for side: float in [-1.0, 1.0]:
			_brush.trim(PackedVector2Array([low.lerp(top, 0.75) + Vector2(side * 1.3, 0.0), low.lerp(top, 0.05) + Vector2(side * 0.5, 0.0)]), skin_dark, 0.6)
	else:
		_brush.trim(PackedVector2Array([low.lerp(top, 0.7), low + Vector2(1.2 * _s.frame.face, 0.0)]), skin_dark, 0.6)


# ---- Places on the body ----

func _get_nape() -> Vector2:
	return _s.frame.project(_neck + Vector2(1.65, -4.0).rotated(deg_to_rad(_s.frame.trunk.lean * 0.45 + _s.v[SidePose.HD])))


func _at(from: Vector2, turn: float, x: float, y: float) -> Vector2:
	return _s.frame.project(from + Vector2(x, y).rotated(turn))


func _low(x: float, y: float) -> Vector2:
	return _at(_pelvis, _spine, x, y)


func _high(x: float, y: float) -> Vector2:
	return _at(_neck, _lean, x, y)


func _rim_low(x: float, y: float, half: float) -> Vector2:
	return _rim(_pelvis, _spine, x, y, half)


func _rim_waist(x: float, y: float) -> Vector2:
	return _rim(_waist, _spine, x, y, 4.5)


func _rim_high(x: float, y: float, half: float) -> Vector2:
	return _rim(_neck, _lean, x, y, half)


# A point of the outline: `x` ahead or behind as seen from the side, `half`
# the width seen from the front.
func _rim(from: Vector2, turn: float, x: float, y: float, half: float) -> Vector2:
	var middle := _at(from, turn, 0.0, y)
	var out := _at(from, turn, x, y) - middle
	return middle + Vector2(out.x + signf(x) * _s.frame.face * _wide * half * (1.0 - absf(_s.frame.cosine) * 0.5), out.y * (1.0 - _wide * 0.8))
