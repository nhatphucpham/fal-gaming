class_name SideClothPainter
extends RefCounted
## Hair falling down the back with its ribbons, and the coat below the
## sash: thin cloth that closes round both legs down to a waving hem.


static func paint_hair(brush: SideBrush, s: SideSubject) -> void:
	SideHeads.paint_hairdo_fall(brush, s)
	if s.has_low_tail:
		_paint_low_tail(brush, s)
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


# Tied close below a helmet.
static func _paint_low_tail(brush: SideBrush, s: SideSubject) -> void:
	const LINKS: int = 6
	const TIE: float = 1.6
	var points := s.strands[SideStrands.HAIR].slice(0, LINKS)
	var width := func(t: float) -> float: return (1.7 + 1.9 * sin(PI * minf(1.0, t * 0.8 + 0.12))) * (1.0 - 0.86 * t * t * t)
	var tail := SideBrush.band(points, width, width)
	brush.draw(tail.get_outline(), s.colors[SidePalette.HAIR])
	if not s.is_plain:
		_streak(brush, s, tail.spine, tail.left, 0.4)
	brush.draw(SideBrush.limb(points[1] - Vector2(TIE, 0.0), points[1] + Vector2(TIE, 0.0), 1.1, 1.1), s.colors[SidePalette.GOLD])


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
		func(t: float) -> float: return 1.0 - 0.9 * t * t * t + 0.1,
		func(t: float) -> float: return 0.9 - 0.8 * t * t * t + 0.1).get_outline()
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
	brush.fill(SideBrush.limb(points[0] + (points[0] - points[1]).normalized(), points[0], 0.7, 1.0), s.colors[SidePalette.HAIR])


## The coat below the sash: one cloth hung between the two strands.
static func cut_robe(s: SideSubject) -> SideSkirt:
	const LEG_WIDTHS := Vector3(5.2, 3.5, 3.0)
	const RIPPLE: float = 0.15
	const SEAT := Vector2(9.4, 12.5)
	const WAIST := Vector2(9.2, -2.5)
	const HIGH_WAIST := Vector2(6.6, -6.5)
	const UNDER_THIGH: float = 9.0
	var body := s.frame.body
	var full_length := 36.0 * body.cloth
	var open := absf(s.frame.sine)
	var face := s.frame.face
	var share := s.look.costume.get_length() if s.look.costume != null else 1.0
	var ahead := _lengthen(s.strands[SideStrands.TAIL_F], full_length * (share - 1.0))
	var behind := _lengthen(s.strands[SideStrands.TAIL_B], full_length * (share - 1.0))
	var pelvis := s.at[SideRig.PELVIS]
	var front := ahead[0] + Vector2((_get_spread(0.0, open) + 1.2) * face, 0.0)
	var back := behind[0] - Vector2((_get_spread(0.0, open) + 1.2) * face, 0.0)
	if s.is_lead and not s.is_full:
		var over := Vector2(open * 2.9 * face, 0.0)
		front -= over
		back += over
	if s.is_full:
		# Without a sash over its corners a skirt begins within the waist.
		var corner := WAIST if s.has_sash or not s.has_bare_legs else HIGH_WAIST
		front = pelvis + Vector2(corner.x * open * body.build.z * (0.86 if s.is_lead else 1.0) * face, corner.y)
		back = pelvis + Vector2(-corner.x * open * body.build.z * (0.86 if s.is_lead else 1.0) * face, corner.y)
	var skirt := SideSkirt.new(front, back, face)
	skirt.wave = (ahead[-1].x - ahead[0].x) * RIPPLE
	skirt.add_sway(_spread_edge(ahead, open, body.build.z * face))
	skirt.add_sway(_spread_edge(behind, open, body.build.z * -face))
	var length := full_length * maxf(1.0, share)
	if s.is_full:
		skirt.add_sway(_spread_edge(ahead, open, body.build.z * -face))
		skirt.add_sway(_spread_edge(behind, open, body.build.z * face))
		length = minf(full_length * maxf(1.0, share), front.distance_to(_spread_edge(ahead, open, body.build.z * face)[-1]) - 0.6)
	else:
		skirt.down = (pelvis - s.at[SideRig.WAIST]).normalized()
	for side: int in 2:
		skirt.add_leg(PackedVector2Array([s.joint(SideRig.HIP, side), s.joint(SideRig.KN, side), s.joint(SideRig.AN, side)]), LEG_WIDTHS)
	if s.has_bare_legs and open > 0.2 and _is_lying(s):
		skirt.lay(0.88)
		return skirt
	length *= minf(1.0, share)
	var raised := _get_raised(s) if s.has_bare_legs else 0.0
	if s.is_full and s.is_back:
		# Sitting down, the thighs point away from us: it still covers the seat.
		skirt.add_sway(PackedVector2Array([pelvis + Vector2(SEAT.x, SEAT.y), pelvis + Vector2(-SEAT.x, SEAT.y)]))
		length = maxf(length, SEAT.y + 2.5 + UNDER_THIGH * raised)
	var seat := SideSeated.of(s)
	skirt.cut(length)
	if seat != null:
		skirt.last = seat.lay(skirt.last)
		skirt.finish()
		skirt.outline = seat.settle(skirt.outline)
	elif not s.has_bare_legs:
		skirt.outline = SideSeated.cover(s, skirt.outline)
	if s.look.costume != null and s.look.costume.flare > 0.0:
		skirt.spread(s.look.costume.flare * (1.0 - raised))
	return skirt


# How far a thigh points across the picture: 0 standing or walking, 1 seated.
static func _get_raised(s: SideSubject) -> float:
	const STRIDE: float = 8.0
	const SEATED: float = 15.0
	var across := 0.0
	for side: int in 2:
		across = maxf(across, absf(s.joint(SideRig.KN, side).x - s.joint(SideRig.HIP, side).x))
	return smoothstep(STRIDE, SEATED, across)


static func _is_lying(s: SideSubject) -> bool:
	var spine := (s.frame.local[SideRig.NECK] - s.frame.local[SideRig.PELVIS]).rotated(s.frame.rotation)
	return absf(spine.x) > absf(spine.y)


static func paint_robe(brush: SideBrush, s: SideSubject, skirt: SideSkirt) -> void:
	brush.ink(skirt.outline, 2.6)
	brush.fill(skirt.outline, s.colors[SidePalette.COAT])
	if s.is_plain:
		return
	brush.canvas.push_clip(skirt.outline)
	brush.fill(skirt.get_shade(0.16, 0.07, 0.34), s.colors[SidePalette.COAT_DARK])
	brush.fill(_get_far_fold(skirt), s.colors[SidePalette.TAIL_FAR])
	brush.trim(skirt.get_fold(0.2, 5, 23), s.colors[SidePalette.COAT_LIGHT], 0.8)
	brush.trim(skirt.get_fold(0.36, 10, 24), s.colors[SidePalette.COAT_DARK], 0.7)
	brush.trim(skirt.get_fold(0.76, 7, 24), s.colors[SidePalette.COAT_DARK], 0.7)
	if s.look.costume == null:
		brush.trim(skirt.get_hem(1.7), s.colors[SidePalette.GOLD], 1.2)
	brush.canvas.pop_clip(1)


# A deep fold down the middle, wider to the hem.
static func _get_far_fold(skirt: SideSkirt) -> PackedVector2Array:
	const FROM: int = 8
	const STEPS: int = 16
	var points := PackedVector2Array()
	var edge := PackedVector2Array()
	for index: int in STEPS + 1:
		var light := skirt.light[FROM + index]
		var dark := skirt.dark[FROM + index]
		points.append(light.lerp(dark, 0.52 - 0.0006 * index * index))
		edge.append(light.lerp(dark, 0.52 + 0.012 * index))
	edge.reverse()
	return points + edge


# How far the cloth stands out beside its strand, from sash to hem.
static func _get_spread(t: float, open: float) -> float:
	return 0.4 + (1.0 - open) * 1.8 * t + open * (3.6 + 7.4 * t)


# The strand carried on straight, for a coat longer than it.
static func _lengthen(strand: PackedVector2Array, by: float) -> PackedVector2Array:
	if by <= 0.0:
		return strand
	var out := strand.duplicate()
	out.append(strand[-1] + (strand[-1] - strand[-3]).normalized() * by)
	return out


static func _spread_edge(strand: PackedVector2Array, open: float, way: float) -> PackedVector2Array:
	var points := PackedVector2Array()
	for index: int in range(1, strand.size()):
		points.append(strand[index] + Vector2(_get_spread(float(index) / (strand.size() - 1), open) * way, 0.0))
	return points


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
