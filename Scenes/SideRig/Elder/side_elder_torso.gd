class_name SideElderTorso
extends RefCounted
## An old trunk under a wrapped coat: flat chest, the hump of the upper back,
## sloping shoulders ahead of it and a neck that juts out. `outline` and `neck`
## are traced once from the bones, for the side as for front and back.

var outline: PackedVector2Array
var neck: SideNeck

var _brush: SideBrush
var _s: SideSubject
var _body: SideElderBody
var _trunk: SideRig.Trunk
var _spine: float
var _waist_lean: float
## How much of the front is seen, 0..1.
var _open: float
## Where the light ends, from the shoulder to the hip.
var _lights := PackedVector2Array()


func _init(brush: SideBrush, subject: SideSubject, body: SideElderBody) -> void:
	_brush = brush
	_s = subject
	_body = body
	_trunk = subject.frame.trunk
	_spine = subject.v[SidePose.SP]
	_waist_lean = (_spine + _trunk.lean) / 2.0
	_open = absf(subject.frame.sine)
	var up := _trunk.lean + body.neck_jut
	var front := body.ahead
	var back := body.behind
	var wide := body.across
	outline = SideBrush.blob(PackedVector2Array([
		_hip(-back[0], 0.0, wide[0]), _rim(_trunk.waist, _waist_lean, -back[1], 0.0, wide[1]), _chest(-back[2], 9.5, wide[2]), _chest(-back[3], 3.4, wide[3]), _chest(-2.6, -0.6, wide[3] * 0.62),
		_rim(_trunk.neck, up, -2.6, 0.6, 3.4), _rim(_trunk.neck, up, 2.8, 2.6, 3.4),
		_chest(front[3], 3.6, wide[3]), _chest(front[2], 9.5, wide[2]), _rim(_trunk.waist, _waist_lean, front[1], 0.6, wide[1]), _hip(front[0], 0.0, wide[0]),
	]))
	neck = SideHeads.make_neck(brush, subject)
	_trace_light()


## From the side, in one group with the neck.
func paint_side() -> void:
	_brush.add(neck.outline, _s.colors[SidePalette.SKIN])
	_brush.shade_area(neck.shade, _s.colors[SidePalette.SKIN_DARK])
	_brush.add(outline, _s.colors[SidePalette.COAT])
	_brush.shade_area(_get_shade(), _s.colors[SidePalette.COAT_DARK])
	_brush.flush()


## From front or back the upper arms are one with the body.
func paint_full(arms: Array[SideElderArm]) -> void:
	const INK: float = SideBrush.LINE * 2.0
	for arm: SideElderArm in arms:
		if arm.is_behind():
			_brush.canvas.push_cut(arm.fore)
		_brush.ink(arm.upper, INK)
		if arm.is_behind():
			_brush.canvas.pop_clip(1)
	if not _s.is_back:
		_brush.ink(neck.outline, INK)
	_brush.ink(outline, INK)
	for arm: SideElderArm in arms:
		arm.paint_upper(outline)
	if not _s.is_back:
		_brush.fill(neck.outline, _s.colors[SidePalette.SKIN])
		neck.cast_shade(_brush, _s)
	_brush.fill(outline, _s.colors[SidePalette.COAT])
	if _s.is_plain:
		return
	_brush.canvas.push_clip(outline)
	_brush.fill(_get_shade(), _s.colors[SidePalette.COAT_DARK])
	_brush.canvas.pop_clip(1)


## The crossed collar, or the seams of the back; `sleeve` lies over them.
func paint_collar(sleeve: PackedVector2Array) -> void:
	if _s.is_plain:
		return
	var canvas := _brush.canvas
	canvas.push_clip(outline)
	if not sleeve.is_empty():
		canvas.push_cut(sleeve)
	var back := _body.behind
	var dark := _s.colors[SidePalette.COAT_DARK]
	if _s.is_back:
		_brush.trim(SideBrush.curve(PackedVector2Array([_on_chest(-back[3], 2.0), _on_chest(-back[2], 8.0), _at(_trunk.waist, _spine, -back[1], -1.0)])), dark, 0.9)
	elif _s.look.costume == null:
		_paint_lapel()
	if not _s.is_full:
		_brush.trim(SideBrush.curve(PackedVector2Array([_on_chest(-back[2] + 1.4, 12.0), _at(_trunk.waist, _spine, -back[1] + 3.2, -1.6)])), dark, 0.9)
	canvas.pop_clip(1 if sleeve.is_empty() else 2)
	if not _s.is_back:
		_shade_neck()


func paint_sash() -> void:
	if _s.look.costume != null and not _s.has_sash:
		return
	var tall := _body.sash_height
	var wide := _body.across[0]
	var front := _body.ahead[0]
	var back := _body.behind[0]
	var knot := _on_hip(0.0, -tall / 2.0) + Vector2(-3.0, 0.0) if _s.is_front else _on_hip(front - 2.2, -tall / 2.0)
	if not _s.is_back:
		var tail := _s.strands[SideStrands.TAIL_F]
		var sway := (tail[2].x - tail[0].x) * 0.4
		_brush.add(SideBrush.limb(knot, knot + Vector2(sway - 1.3, 9.5), 1.1, 1.5), _s.colors[SidePalette.SASH_DARK])
		_brush.add(SideBrush.limb(knot, knot + Vector2(sway + 1.5, 7.5), 1.1, 1.5), _s.colors[SidePalette.SASH])
		_brush.flush()
	_brush.add(SideBrush.blob(PackedVector2Array([
		_hip(-back - 0.5, 0.0, wide + 0.3), _hip(-back - 0.2, -tall, wide + 0.1), _on_hip(0.0, 0.3 - tall), _hip(front + 0.3, -tall, wide + 0.1), _hip(front + 0.5, 0.0, wide + 0.3), _on_hip(0.0, 0.8),
	])), _s.colors[SidePalette.SASH])
	var pelvis := _s.at[SideRig.PELVIS]
	var waist := _s.at[SideRig.WAIST]
	_brush.shade_area(PackedVector2Array([Vector2(_lights[-2].x + 0.6, waist.y - 4.0), Vector2(_lights[-1].x + 0.6, pelvis.y + 5.0), Vector2(pelvis.x - 20.0, pelvis.y + 5.0), Vector2(pelvis.x - 20.0, waist.y - 4.0)]), _s.colors[SidePalette.SASH_DARK])
	_brush.flush()
	if not _s.is_back:
		_brush.draw(SideBrush.limb(knot + Vector2(-0.8, 0.0), knot + Vector2(0.8, 0.0), 1.5, 1.5), _s.colors[SidePalette.SASH])


func _paint_lapel() -> void:
	var up := _trunk.lean + _body.neck_jut
	var front := _body.ahead
	var left := _rim(_trunk.neck, up, -3.0, 1.4, 3.0)
	var right := _rim(_trunk.neck, up, 3.0, 1.4, 3.0)
	var low := _on_chest(1.0, 10.0) if _s.is_front else _on_chest(front[3] + 0.6, 7.5)
	var end := _on_hip(0.0, -3.0) + Vector2(-2.6, 0.0) if _s.is_front else _on_hip(front[0] - 2.0, -3.0)
	_brush.fill(PackedVector2Array([left, low, right]), _s.colors[SidePalette.WRAP])
	if _s.is_front:
		_brush.trim(PackedVector2Array([right, low]), _s.colors[SidePalette.GOLD], 1.7)
	_brush.trim(SideBrush.curve(PackedVector2Array([left, left.lerp(low, 0.55), low, end])), _s.colors[SidePalette.GOLD], 1.7)


# The chin's shadow on neck and collar.
func _shade_neck() -> void:
	var at := _s.at[SideRig.NECK] + Vector2(0.0 if _s.is_front else 2.4 * _s.frame.face, 1.0)
	for area: PackedVector2Array in SideBrush.join([outline, neck.outline]):
		_brush.canvas.push_clip(area)
		_brush.fill(SideBrush.ellipse(at, Vector2(7.4, 4.0)), Color(SidePalette.CAST, 0.2))
		_brush.canvas.pop_clip(1)


func _trace_light() -> void:
	const SHARE: float = 0.52
	var side_share := absf(_s.frame.cosine)
	var from := _body.behind if _s.frame.face > 0.0 else _body.ahead
	for mark: Array in [[_on_chest(0.0, 4.0), 3], [_on_chest(0.0, 9.0), 2], [_at(_trunk.waist, _spine, 0.0, 0.0), 1], [_on_hip(0.0, 1.0), 0]]:
		var index: int = mark[1]
		_lights.append((mark[0] as Vector2) - Vector2((_open * _body.across[index] + side_share * from[index]) * SHARE, 0.0))


func _get_shade() -> PackedVector2Array:
	var pelvis := _s.at[SideRig.PELVIS]
	var nape := _on_chest(0.0, 0.0)
	return ShapeCanvas.smooth(_lights, 4) + PackedVector2Array([pelvis + Vector2(-26.0, 3.0), nape + Vector2(-26.0, -4.0)])


func _on_chest(x: float, y: float) -> Vector2:
	return _at(_trunk.nape, _trunk.lean, x, y)


func _on_hip(x: float, y: float) -> Vector2:
	return _at(_trunk.pelvis, _spine, x, y)


func _chest(x: float, y: float, wide: float) -> Vector2:
	return _rim(_trunk.nape, _trunk.lean, x, y, wide)


func _hip(x: float, y: float, wide: float) -> Vector2:
	return _rim(_trunk.pelvis, _spine, x, y, wide)


# A point `x` ahead of and `y` below `origin` on a bone leaning by `lean`.
func _at(origin: Vector2, lean: float, x: float, y: float) -> Vector2:
	return _s.frame.project(origin + Vector2(x, y).rotated(deg_to_rad(lean)))


# On the outline: `x` ahead from the side, `wide` aside from the front.
func _rim(origin: Vector2, lean: float, x: float, y: float, wide: float) -> Vector2:
	var middle := _at(origin, lean, 0.0, y)
	var off := _at(origin, lean, x, y) - middle
	var turned := signf(x) * _s.frame.face * _open * wide * (1.0 - absf(_s.frame.cosine) * 0.5)
	return middle + Vector2(off.x + turned, off.y * (1.0 - _open * 0.8))
