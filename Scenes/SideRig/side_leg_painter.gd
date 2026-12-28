class_name SideLegPainter
extends RefCounted
## A leg seen from the side: the trouser is one ribbon through the knee, so
## it bends softly, with a boot or a shoe at its end.

const _FOOT: Array[Vector2] = [
	Vector2(-2.6, -1.5), Vector2(-3.0, 2.0), Vector2(-2.2, 3.4), Vector2(3.6, 3.4), Vector2(8.0, 3.3), Vector2(7.8, 1.6), Vector2(4.0, -0.4), Vector2(2.1, -2.4),
]


static func paint(brush: SideBrush, s: SideSubject, side: int, is_far: bool) -> void:
	var colors := s.colors
	var knee := s.joint(SideRig.KN, side)
	var ankle := s.joint(SideRig.AN, side)
	var boot_color := colors[SidePalette.BOOT_DARK if is_far else SidePalette.BOOT]
	var foot := _get_foot(s, side)
	_add_trouser(brush, s, side, is_far)
	if not s.is_modern:
		brush.add(SideBrush.limb(knee.lerp(ankle, 0.36), ankle, 3.35, 2.45, 0.15), boot_color)
		brush.shade_under(knee, ankle, 2.4, colors[SidePalette.BOOT_DARK], s.frame.face)
	var has_shoe := s.frame.is_flat or s.is_modern
	if not has_shoe:
		brush.add(foot, boot_color)
	brush.flush()
	if has_shoe:
		_paint_shoe(brush, s, side, is_far, foot)
	if not s.is_modern:
		var cuff := knee.lerp(ankle, 0.33)
		brush.line_around(SideBrush.across(cuff, knee, ankle, 3.0 + SideLine.outline(0.4)), 1.7, 1.5)
		brush.trim(SideBrush.across(cuff, knee, ankle, 3.0), colors[SidePalette.GOLD], 1.7)


static func _add_trouser(brush: SideBrush, s: SideSubject, side: int, is_far: bool) -> void:
	var hip := s.joint(SideRig.HIP, side)
	var knee := s.joint(SideRig.KN, side)
	var ankle := s.joint(SideRig.AN, side)
	var color := s.colors[SidePalette.PANTS_FAR if is_far else SidePalette.PANTS]
	var bend := knee.lerp(hip.lerp(ankle, 0.5), 0.1)
	var end := ankle if s.is_modern else knee.lerp(ankle, 0.5)
	var width := _jeans_width if s.is_modern else _trouser_width
	var cloth := SideBrush.band(PackedVector2Array([hip, hip.lerp(bend, 0.5), bend, bend.lerp(end, 0.55), end]), width, width)
	var dark := PackedVector2Array()
	for index: int in cloth.spine.size():
		dark.append(cloth.spine[index] + Vector2(-float(width.call(float(index) / (cloth.spine.size() - 1))) * 0.72 * s.frame.face, 1.0))
	brush.add(SideBrush.dot(hip, 5.4), color)
	brush.add(SideBrush.dot(end, width.call(1.0)), color)
	brush.add(cloth.get_outline(), color)
	brush.shade_line(dark, 4.0, s.colors[SidePalette.PANTS_FAR_DARK if is_far else SidePalette.PANTS_DARK])


static func _trouser_width(t: float) -> float:
	return 5.5 - 3.4 * t if t < 0.62 else 3.4 - 1.2 * (t - 0.62)


static func _jeans_width(t: float) -> float:
	return 5.5 - 4.0 * t if t < 0.5 else 3.5 - 1.9 * (t - 0.5)


static func _get_foot(s: SideSubject, side: int) -> PackedVector2Array:
	var ankle := s.joint(SideRig.AN, side)
	var ahead := s.joint(SideRig.TOE, side) - ankle
	if not s.is_side and absf(ahead.x) < 4.0:
		# Mid-spin the foot must not shrink to a line.
		ahead.x = 4.0 * (signf(ahead.x) if ahead.x != 0.0 else s.frame.face)
	var down := s.joint(SideRig.SOLE, side) - ankle
	var points := PackedVector2Array()
	for corner: Vector2 in _FOOT:
		points.append(ankle + ahead * corner.x / s.frame.body.foot + down * corner.y / s.frame.body.ankle)
	return SideBrush.blob(points)


static func _paint_shoe(brush: SideBrush, s: SideSubject, side: int, is_far: bool, foot: PackedVector2Array) -> void:
	brush.draw(foot, s.colors[SidePalette.SHOE_FAR if is_far else SidePalette.SHOE])
	if s.is_plain:
		return
	var heel := s.joint(SideRig.SOLE, side)
	var toe := s.joint(SideRig.TOE, side) + Vector2(0.0, s.frame.body.ankle)
	brush.canvas.push_clip(foot)
	brush.trim(PackedVector2Array([heel.lerp(toe, -1.0), heel.lerp(toe, 2.0)]), s.colors[SidePalette.SOLE_FAR if is_far else SidePalette.SOLE], 2.0)
	brush.canvas.pop_clip(1)
