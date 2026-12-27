class_name SideClothPainter
extends RefCounted
## Hair falling down the back with its ribbons, and the coat's two tails:
## thin cloth gathered at the sash and widening to a waving hem.

const _HEM_STEPS: int = 8


static func paint_hair(brush: SideBrush, s: SideSubject) -> void:
	if s.is_short_haired or s.is_hair_up:
		return
	if not s.is_modern:
		_paint_ribbon(brush, s, SideStrands.RIBBON_B)
	var wide := 1.45 if s.is_full else 1.0
	var hair := SideBrush.band(s.strands[SideStrands.HAIR],
		func(t: float) -> float: return wide * (1.9 + sin(minf(1.0, t * 1.25) * PI) * 4.2) * (1.0 - pow(t, 5.0)) + 0.1,
		func(t: float) -> float: return wide * (1.9 + sin(minf(1.0, t * 1.15) * PI) * 3.8) * (1.0 - pow(t, 4.0)) + 0.1)
	brush.draw(hair.get_outline(), s.colors[SidePalette.HAIR])
	_streak(brush, s, hair.spine, hair.left, 0.45)
	_streak(brush, s, hair.spine, hair.right, 0.3)
	if not s.is_modern:
		_paint_ribbon(brush, s, SideStrands.RIBBON_A)


## The two ends of a headband.
static func paint_headband(brush: SideBrush, s: SideSubject) -> void:
	if s.look.has_headband:
		_paint_ribbon(brush, s, SideStrands.RIBBON_B)
		_paint_ribbon(brush, s, SideStrands.RIBBON_A)


## The end of a sash hanging before the hip.
static func paint_sash_end(brush: SideBrush, s: SideSubject) -> void:
	var width := func(t: float) -> float: return 2.1 + t * 0.9
	brush.draw(SideBrush.band(s.strands[SideStrands.TAIL_F], width, width).get_outline(), s.colors[SidePalette.SASH])


## The lock before the ear. It grows out of the hair without a line and
## only shades the cheek; `head` places the face outlines.
static func paint_lock(brush: SideBrush, s: SideSubject, head: Transform2D, outlines: Array[PackedVector2Array]) -> void:
	var points := s.strands[SideStrands.LOCK]
	var lock := SideBrush.band(points,
		func(t: float) -> float: return 1.9 * (1.0 - t * t * t) + 0.1,
		func(t: float) -> float: return 1.7 * (1.0 - t * t * t) + 0.1).get_outline()
	var canvas := brush.canvas
	if not s.is_plain:
		canvas.push_clip(head * outlines[0])
		brush.fill(SideBrush.shifted(lock, Vector2(1.1 * s.frame.face, 0.5)), s.colors[SidePalette.SKIN_DARK])
		canvas.pop_clip(1)
		for outline: PackedVector2Array in outlines:
			canvas.push_cut(head * outline)
		brush.ink(lock, 1.6)
		canvas.pop_clip(outlines.size())
	brush.fill(lock, s.colors[SidePalette.HAIR])
	brush.fill(SideBrush.limb(points[0] + (points[0] - points[1]).normalized() * 2.8, points[0], 1.3, 1.8), s.colors[SidePalette.HAIR])


## `way` is where the open edge of the tail points, seen from the side.
static func paint_tail(brush: SideBrush, s: SideSubject, strand: int, way: float) -> void:
	if not s.has_tails:
		return
	var is_first := strand == SideStrands.TAIL_F
	var is_main := is_first == s.is_front if s.is_full else is_first
	var tail := get_tail(s, strand, way)
	var is_left_inside := way * s.frame.face > 0.0
	var inner := tail.left if is_left_inside else tail.right
	var outer := tail.right if is_left_inside else tail.left
	var back := inner.duplicate()
	back.reverse()
	var cloth := outer + _get_hem(s, inner, outer, 0.0) + back
	brush.ink(cloth, 2.2)
	brush.fill(cloth, s.colors[SidePalette.COAT if is_main else SidePalette.TAIL_FAR])
	if s.is_plain:
		return
	brush.canvas.push_clip(cloth)
	brush.trim(inner, s.colors[SidePalette.COAT_DARK], 3.2)
	_fold(brush, inner, outer, 0.36, 0.3, s.colors[SidePalette.COAT_LIGHT if is_main else SidePalette.COAT_DARK])
	_fold(brush, inner, outer, 0.68, 0.48, s.colors[SidePalette.COAT_DARK])
	brush.trim(_get_hem(s, inner, outer, 1.5), s.colors[SidePalette.GOLD], 1.1)
	brush.canvas.pop_clip(1)


static func get_tail(s: SideSubject, strand: int, way: float) -> SideBrush.Band:
	var points := s.strands[strand]
	if s.is_full:
		return SideBrush.band(points, _even_width, _even_width)
	var open := absf(s.frame.sine)
	var inner := func(t: float) -> float: return (3.0 + 5.2 * pow(t, 0.8)) * (1.0 - open * 0.2)
	var outer := func(t: float) -> float: return 0.3 + open * (3.0 + 4.0 * t)
	return SideBrush.band(points, inner, outer) if way * s.frame.face > 0.0 else SideBrush.band(points, outer, inner)


static func _even_width(t: float) -> float:
	return 5.4 + 3.6 * pow(t, 0.9)


static func _paint_ribbon(brush: SideBrush, s: SideSubject, strand: int) -> void:
	var width := func(t: float) -> float: return 1.5 - t * 0.5
	brush.draw(SideBrush.band(s.strands[strand], width, width).get_outline(), s.colors[SidePalette.RIBBON])


static func _streak(brush: SideBrush, s: SideSubject, spine: PackedVector2Array, edge: PackedVector2Array, share: float) -> void:
	const FROM: int = 5
	const TO: int = 30
	var points := PackedVector2Array()
	for index: int in range(FROM, mini(TO, spine.size())):
		points.append(spine[index].lerp(edge[index], share))
	brush.trim(points, s.colors[SidePalette.HAIR_LIGHT], 0.8)


# The lower edge, `lift` above the real one; it waves with the cloth's bend.
static func _get_hem(s: SideSubject, inner: PackedVector2Array, outer: PackedVector2Array, lift: float) -> PackedVector2Array:
	var last := outer.size() - 1
	var along := (outer[last] - outer[last - 3]).normalized()
	var turn := (outer[last] - outer[last - 5]).cross(outer[last - 5] - outer[last - 12])
	var bend := clampf(turn * 0.12 * s.frame.face, -1.0, 1.0)
	var points := PackedVector2Array()
	for index: int in _HEM_STEPS + 1:
		var t := float(index) / _HEM_STEPS
		points.append(outer[last].lerp(inner[last], t) + along * (1.5 * (1.0 - t) + sin(t * TAU) * (0.7 + 0.5 * bend) - lift))
	return points


static func _fold(brush: SideBrush, inner: PackedVector2Array, outer: PackedVector2Array, share: float, from: float, color: Color) -> void:
	var points := PackedVector2Array()
	for index: int in range(floori((outer.size() - 1) * from), outer.size() - 1):
		points.append(outer[index].lerp(inner[index], share))
	brush.trim(points, color, 0.65)
