class_name SideLegPainter
extends RefCounted
## A leg seen from the side: the trouser is one ribbon through the knee, so
## it bends softly, with a boot or a shoe at its end.

## Of the thigh, what shorts under a skirt cover.
const SHORTS: float = 0.3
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
	if not s.has_shoes:
		brush.add(SideBrush.limb(knee.lerp(ankle, 0.36), ankle, 3.35, 2.45, 0.15), boot_color)
		brush.shade_under(knee, ankle, 2.4, colors[SidePalette.BOOT_DARK], s.frame.face)
	var has_shoe := s.frame.is_flat or s.has_shoes
	if not has_shoe:
		brush.add(foot, boot_color)
	brush.flush()
	if has_shoe:
		_paint_shoe(brush, s, side, is_far, foot)
	if not s.has_shoes:
		var cuff := knee.lerp(ankle, 0.33)
		brush.line_around(SideBrush.across(cuff, knee, ankle, 3.0 + SideLine.outline(0.4)), 1.7, 1.5)
		brush.trim(SideBrush.across(cuff, knee, ankle, 3.0), colors[SidePalette.GOLD], 1.7)


static func _add_trouser(brush: SideBrush, s: SideSubject, side: int, is_far: bool) -> void:
	var hip := s.joint(SideRig.HIP, side)
	var knee := s.joint(SideRig.KN, side)
	var ankle := s.joint(SideRig.AN, side)
	var color := s.colors[SidePalette.PANTS_FAR if is_far else SidePalette.PANTS]
	var bend := knee.lerp(hip.lerp(ankle, 0.5), 0.1)
	var end := ankle if s.has_shoes else knee.lerp(ankle, 0.5)
	var width := _bare_width if s.has_bare_legs else _jeans_width if s.has_shoes else _trouser_width
	if s.is_sturdy:
		var slim := width
		width = func(t: float) -> float: return float(slim.call(t)) + 0.8 * smoothstep(0.0, 0.4, t)
	var cloth := SideBrush.band(PackedVector2Array([hip, hip.lerp(bend, 0.5), bend, bend.lerp(end, 0.55), end]), width, width)
	var dark := PackedVector2Array()
	for index: int in cloth.spine.size():
		dark.append(cloth.spine[index] + Vector2(-float(width.call(float(index) / (cloth.spine.size() - 1))) * 0.72 * s.frame.face, 1.0))
	brush.add(SideBrush.dot(hip, 5.4), color)
	brush.add(SideBrush.dot(end, width.call(1.0)), color)
	if s.has_shoes and not s.has_bare_legs:
		var seat := SideSeated.get_trouser_seat(s, side, 3.3)
		if not seat.is_empty():
			brush.add(seat, color)
			var lit := SideBrush.shifted(seat, Vector2(2.4 * s.frame.face, -0.8))
			brush.shade_area(SideSeated.get_largest(Geometry2D.clip_polygons(seat, lit)), s.colors[SidePalette.PANTS_FAR_DARK if is_far else SidePalette.PANTS_DARK])
	brush.add(cloth.get_outline(), color)
	brush.shade_line(dark, 4.0, s.colors[SidePalette.PANTS_FAR_DARK if is_far else SidePalette.PANTS_DARK])
	if s.has_bare_legs:
		_add_shorts(brush, s, side)


## Short trousers under a short skirt, for a leg thrown high.
static func _add_shorts(brush: SideBrush, s: SideSubject, side: int) -> void:
	var hip := s.joint(SideRig.HIP, side)
	brush.add(SideBrush.limb(hip, hip.lerp(s.joint(SideRig.KN, side), SHORTS), 5.6, 4.6), s.colors[SidePalette.SASH_DARK])


## The bare leg below a short skirt, to take its shadow.
static func get_bare_shape(s: SideSubject, side: int) -> PackedVector2Array:
	return SideBrush.limb(s.joint(SideRig.HIP, side), s.joint(SideRig.KN, side), 5.4, 3.3)


static func _bare_width(t: float) -> float:
	return 5.4 - 4.4 * t if t < 0.5 else 3.2 - 0.2 * sin((t - 0.5) * TAU) * -1.0 - 2.6 * maxf(0.0, t - 0.5)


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
	if s.is_sturdy:
		ahead *= 1.18
	# Turned to us a foot gets shorter, but its heel stays as round.
	var round_heel := clampf(s.frame.body.foot / maxf(ahead.length(), 0.1), 1.0, 1.5) if s.frame.is_flat else 1.0
	for corner: Vector2 in _FOOT:
		if corner.x < 0.0:
			corner.x *= round_heel
		points.append(ankle + ahead * corner.x / s.frame.body.foot + down * corner.y / s.frame.body.ankle)
	return SideBrush.blob(points)


static func _paint_shoe(brush: SideBrush, s: SideSubject, side: int, is_far: bool, foot: PackedVector2Array) -> void:
	var is_boot := s.is_lead and not s.has_shoes
	brush.draw(foot, s.colors[(SidePalette.BOOT_DARK if is_far else SidePalette.BOOT) if is_boot else SidePalette.SHOE_FAR if is_far else SidePalette.SHOE])
	if s.is_plain:
		return
	var heel := s.joint(SideRig.SOLE, side)
	var toe := s.joint(SideRig.TOE, side) + Vector2(0.0, s.frame.body.ankle)
	brush.canvas.push_clip(foot)
	brush.trim(PackedVector2Array([heel.lerp(toe, -1.0), heel.lerp(toe, 2.0)]), s.colors[SidePalette.SHOE].lightened(0.28) if s.is_lead else s.colors[SidePalette.SOLE_FAR if is_far else SidePalette.SOLE], 1.3 if s.is_lead else 2.0)
	brush.canvas.pop_clip(1)
