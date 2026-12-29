class_name SideArmPainter
extends RefCounted
## An arm with sleeve, bracer and hand, slender from every side. Seen from
## the side in an easy pose it is one ribbon through the elbow; bent hard,
## or seen from front and back, upper arm and forearm are two pieces that
## can lie before and behind each other.

enum Part { WHOLE, UPPER, FORE }

const _BEHIND_ELBOW: float = -4.0


static func paint(brush: SideBrush, s: SideSubject, side: int, is_far: bool, part: Part = Part.WHOLE) -> void:
	if part != Part.UPPER and _has_wide_sleeves(s):
		var is_whole := part == Part.WHOLE
		var arm := SideScholarArm.new(brush, s, side, is_far, SideScholarArm.Part.ALL if is_whole and not s.is_full else SideScholarArm.Part.FORE)
		arm.paint(is_whole and s.is_full)
		if s.is_full:
			arm.blend_elbow(2.3)
		return
	if not s.is_full and (s.has_plain_sleeves or (s.v[SidePose.FEM] > 0.0 and part == Part.WHOLE)):
		_paint_soft(brush, s, side, is_far)
		return
	match part:
		Part.UPPER:
			_add_upper(brush, s, side, is_far)
			brush.flush()
			return
		Part.FORE:
			_paint_fore(brush, s, side, is_far)
			return
	if not is_far and side == SideRig.NEAR and s.v[SidePose.KF] < 0.0:
		# Elbow drawn back past the shoulder: the forearm comes over it.
		_add_upper(brush, s, side, is_far)
		brush.flush()
		_paint_fore(brush, s, side, is_far)
	elif s.is_full and not is_straight(s, side) and s.get_lead(SideRig.EL, SideRig.HA, side) < _BEHIND_ELBOW:
		_paint_fore(brush, s, side, is_far)
		_add_upper(brush, s, side, is_far)
		brush.flush()
	else:
		_add_fore(brush, s, side, is_far)
		_add_upper(brush, s, side, is_far)
		brush.flush()
		_trim_cuffs(brush, s, side, is_far)


static func paint_fist(brush: SideBrush, s: SideSubject, side: int, is_far: bool) -> void:
	# The painter of wide sleeves draws the hand before the sleeve.
	if SidePropHand.is_mine(s, side) or _has_wide_sleeves(s):
		return
	var hand := s.joint(SideRig.HA, side)
	var open := s.v[SidePose.OPEN + side]
	var skin := _get_skin(s, side, is_far)
	if _has_fine_hand(s, side):
		SideFineHand.paint(brush, s, side, skin)
		return
	var fingers := hand.lerp(s.joint(SideRig.FI, side), open)
	brush.draw(SideBrush.limb(hand, fingers, 2.7 - open * 0.4 - 0.35 * s.arm_width, 2.7 - open * 1.2 - 0.2 * s.arm_width), skin)
	brush.fill(SideBrush.limb(s.joint(SideRig.WR, side), hand, 1.7, 2.0), skin)


static func _has_fine_hand(s: SideSubject, side: int) -> bool:
	return s.is_lead and s.v[SidePose.OPEN + side] > 0.35 and not SidePropHand.is_mine(s, side)


static func _has_wide_sleeves(s: SideSubject) -> bool:
	return s.look.costume != null and s.look.costume.has_wide_sleeves


static func _has_bare_forearms(s: SideSubject) -> bool:
	return s.look.costume != null and s.look.costume.has_short_sleeves


## A knitted sleeve hanging down is drawn whole even from front and back.
static func is_straight(s: SideSubject, side: int) -> bool:
	return s.has_plain_sleeves and s.joint(SideRig.WR, side).y > s.joint(SideRig.EL, side).y + 6.0


## Forearm and hand as one shadow caster.
static func get_fore_shapes(s: SideSubject, side: int) -> Array[PackedVector2Array]:
	var wrist := s.joint(SideRig.WR, side)
	var hand := s.joint(SideRig.HA, side)
	var fingers := hand.lerp(s.joint(SideRig.FI, side), s.v[SidePose.OPEN + side])
	return [SideBrush.limb(s.joint(SideRig.EL, side), wrist, 2.45, 1.9), SideBrush.limb(wrist, hand, 1.8, 2.2), SideBrush.limb(hand, fingers, 2.3, 2.0)]


## Upper arm outline as drawn from front or back.
static func get_upper_shape(s: SideSubject, side: int) -> PackedVector2Array:
	var slim := s.arm_width
	return SideBrush.limb(s.joint(SideRig.SH, side), s.joint(SideRig.EL, side), 4.1 - 1.2 * slim, 3.2 - 1.05 * slim, 0.2 - 1.7 * slim)


## The dark side of the upper arm; the arm on the lit side grows it only
## below the shoulder, so shoulder and body stay one.
static func get_upper_shade(s: SideSubject, side: int) -> PackedVector2Array:
	var shoulder := s.joint(SideRig.SH, side)
	return SideSubject.form(shoulder, s.joint(SideRig.EL, side), 2.9, 2.45, 0.3 if shoulder.x > s.at[SideRig.NECK].x else 0.0)


## Sleeve colour at the elbow; at the shoulder it is the coat's.
static func get_sleeve_end(s: SideSubject, side: int) -> Color:
	var coat := s.colors[SidePalette.COAT]
	if not s.is_full or s.has_plain_sleeves:
		return coat
	return coat.lerp(s.colors[SidePalette.COAT_FAR], clampf(-s.get_lead(SideRig.SH, SideRig.EL, side) / 14.0, 0.0, 0.6))


static func _get_dimness(s: SideSubject, side: int) -> float:
	return clampf(-s.get_lead(SideRig.SH, SideRig.WR, side) / 22.0, 0.0, 0.7)


static func _get_skin(s: SideSubject, side: int, is_far: bool) -> Color:
	if is_far:
		return s.colors[SidePalette.SKIN_FAR]
	if not s.is_full:
		return s.colors[SidePalette.SKIN]
	return s.colors[SidePalette.SKIN].lerp(s.colors[SidePalette.SKIN_SHADE], _get_dimness(s, side))


static func _add_upper(brush: SideBrush, s: SideSubject, side: int, is_far: bool) -> void:
	var shoulder := s.joint(SideRig.SH, side)
	var elbow := s.joint(SideRig.EL, side)
	brush.add(get_upper_shape(s, side), s.colors[SidePalette.COAT_FAR if is_far else SidePalette.COAT])
	if s.is_full:
		if not is_far:
			brush.fade_piece(shoulder, elbow, get_sleeve_end(s, side))
		brush.shade_area(get_upper_shade(s, side), s.colors[SidePalette.COAT_DARK])
	else:
		brush.shade_under(shoulder, elbow, 3.6 - 1.1 * s.arm_width, s.colors[SidePalette.COAT_DARK], s.frame.face)


# Bracers go with the sash; under armour they are of leather. Below a short
# sleeve there is skin in their place.
static func _get_leather(s: SideSubject, sash_id: int) -> Color:
	const SHADE: float = 0.35
	const BARE: Dictionary[int, int] = {SidePalette.SASH: SidePalette.SKIN, SidePalette.SASH_DARK: SidePalette.SKIN_DARK, SidePalette.SASH_SHADE: SidePalette.SKIN_DARK, SidePalette.SASH_FAR: SidePalette.SKIN_FAR}
	if _has_bare_forearms(s) or s.has_bare_chest:
		return s.colors[BARE[sash_id]]
	if not s.look.has_armor:
		return s.colors[sash_id]
	return s.colors[SidePalette.GUARD].lerp(SideBrush.INK, 0.0 if s.is_plain or sash_id == SidePalette.SASH else SHADE)


static func _add_fore(brush: SideBrush, s: SideSubject, side: int, is_far: bool) -> void:
	var slim := s.arm_width
	var elbow := s.joint(SideRig.EL, side)
	var wrist := s.joint(SideRig.WR, side)
	if not _has_fine_hand(s, side):
		brush.add(SideBrush.limb(wrist, s.joint(SideRig.HA, side), 1.9 - 0.2 * slim, 2.3 - 0.2 * slim), _get_skin(s, side, is_far))
	brush.add(SideBrush.limb(elbow, wrist, 3.0 - 0.8 * slim, 2.2 - 0.35 * slim, 0.3), _get_bracer(s, side, is_far))
	if s.is_full:
		brush.shade_area(SideSubject.form(elbow, wrist, 2.45, 1.9), _get_leather(s, SidePalette.SASH_SHADE))
	else:
		brush.shade_under(elbow, wrist, 2.6 - 0.5 * slim, _get_leather(s, SidePalette.SASH_DARK), s.frame.face)


static func _get_bracer(s: SideSubject, side: int, is_far: bool) -> Color:
	if s.has_plain_sleeves:
		return s.colors[SidePalette.COAT_FAR] if is_far else get_sleeve_end(s, side)
	if not s.is_full:
		return _get_leather(s, SidePalette.SASH)
	return _get_leather(s, SidePalette.SASH).lerp(_get_leather(s, SidePalette.SASH_FAR), _get_dimness(s, side))


static func _paint_fore(brush: SideBrush, s: SideSubject, side: int, is_far: bool) -> void:
	_add_fore(brush, s, side, is_far)
	brush.flush()
	_trim_cuffs(brush, s, side, is_far)


static func _trim_cuffs(brush: SideBrush, s: SideSubject, side: int, is_far: bool) -> void:
	if s.is_plain:
		return
	var elbow := s.joint(SideRig.EL, side)
	var wrist := s.joint(SideRig.WR, side)
	if s.has_plain_sleeves and s.is_full:
		var color := s.colors[SidePalette.COAT_FAR] if is_far else get_sleeve_end(s, side)
		brush.fill(SideBrush.limb(s.joint(SideRig.SH, side).lerp(elbow, 0.62), elbow, 2.1, 2.1), color)
	if s.has_bare_chest:
		return
	var gold := s.colors[SidePalette.GOLD]
	# Its round ends stay within the sleeve's line.
	var narrow := 0.45 * s.arm_width + (0.8 if s.has_plain_sleeves else 0.5) * (1.0 - SideLine.share)
	if not s.has_plain_sleeves:
		brush.trim(SideBrush.across(elbow.lerp(wrist, 0.24), elbow, wrist, 2.8 - narrow), gold, 1.1)
	if _has_bare_forearms(s):
		return
	brush.trim(SideBrush.across(elbow.lerp(wrist, 0.94), elbow, wrist, 2.2 - narrow), gold, 1.5 if s.has_plain_sleeves else 1.1)


static func _paint_soft(brush: SideBrush, s: SideSubject, side: int, is_far: bool) -> void:
	const ELBOW_AT: int = 11
	var shoulder := s.joint(SideRig.SH, side)
	var elbow := s.joint(SideRig.EL, side)
	var wrist := s.joint(SideRig.WR, side)
	var coat := s.colors[SidePalette.COAT_FAR if is_far else SidePalette.COAT]
	var bend := elbow.lerp(shoulder.lerp(wrist, 0.5), 0.16)
	var sleeve := SideBrush.band(PackedVector2Array([shoulder, shoulder.lerp(bend, 0.55), bend, bend.lerp(wrist, 0.45), wrist]), _sleeve_width, _sleeve_width)
	var dark_by := Vector2(-2.4 * s.frame.face, 1.2)
	if not _has_fine_hand(s, side):
		brush.add(SideBrush.limb(wrist, s.joint(SideRig.HA, side), 1.7, 2.1), _get_skin(s, side, is_far))
	brush.add(SideBrush.dot(shoulder, 3.0), coat)
	brush.add(SideBrush.dot(wrist, 1.85), coat)
	brush.add(sleeve.get_outline(), coat)
	brush.shade_line(SideBrush.shifted(sleeve.spine, dark_by), 2.1, s.colors[SidePalette.COAT_FAR if is_far else SidePalette.COAT_DARK])
	brush.flush()
	if s.has_plain_sleeves:
		_trim_cuffs(brush, s, side, is_far)
		return
	var spine := sleeve.spine.slice(ELBOW_AT)
	var bracer := SideBrush.band(spine, _bracer_width, _bracer_width)
	brush.add(bracer.get_outline(), _get_leather(s, SidePalette.SASH))
	brush.shade_line(SideBrush.shifted(spine, dark_by), 1.6, _get_leather(s, SidePalette.SASH_DARK))
	brush.flush()
	var last := spine.size() - 2
	brush.trim(SideBrush.across(spine[0], spine[0], spine[1], 2.3), s.colors[SidePalette.GOLD], 1.2)
	if _has_bare_forearms(s):
		return
	brush.trim(SideBrush.across(spine[last], spine[last], spine[last + 1], 1.8), s.colors[SidePalette.GOLD], 1.2)


static func _sleeve_width(t: float) -> float:
	return 3.0 - 1.15 * t


static func _bracer_width(t: float) -> float:
	return 2.45 - 0.5 * t
