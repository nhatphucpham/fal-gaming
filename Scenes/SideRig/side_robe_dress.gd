class_name SideRobeDress
extends SideDress
## The slender dresses: a long coat with sash and boots, or a sweater with
## jeans. Drawn for the woman's body, they follow the joints of any other.

## Behind (below) and ahead (above) of the elbow, how far a forearm goes
## before it passes the upper arm.
const _FORE_BEHIND: float = -4.0
const _FORE_AHEAD: float = 3.0
## How much of the near sleeve has no line, from the shoulder down.
const _BARE_LENGTH: float = 8.5


func _paint_side() -> void:
	var s := _s
	if not s.is_front:
		s.paint_far_arm(_brush, SideArmPainter.paint.bind(_brush, s, s.far, true))
	if s.is_back:
		_paint_sword_arm()
	if s.v[SidePose.BOW] > 0.0:
		SideGearPainter.paint_bow(_brush, s)
	var is_scabbard_near := s.near == SideRig.FAR
	if not is_scabbard_near:
		SideGearPainter.paint_scabbard(_brush, s)
	if s.v[SidePose.BOW] <= 0.0 and not s.is_front and not SideGrip.holds(s, s.far):
		s.paint_far_arm(_brush, SideArmPainter.paint_fist.bind(_brush, s, s.far, true))
	if not s.is_back:
		if s.is_front:
			SideHeads.paint_nape(_brush, s)
		SideClothPainter.paint_hair(_brush, s)
	SideLegPainter.paint(_brush, s, s.far, true)
	SideLegPainter.paint(_brush, s, s.near, false)
	var robe := SideClothPainter.cut_robe(s) if s.has_skirt else null
	if s.has_bare_legs:
		_brush.cast([SideLegPainter.get_bare_shape(s, s.near)], [robe.outline], Vector2(0.8, 2.6), 0.6)
	var torso := SideTorsoPainter.new(_brush, s)
	torso.paint(PackedVector2Array())
	if robe != null:
		SideClothPainter.paint_robe(_brush, s, robe)
	torso.paint_front()
	torso.paint_costume(robe)
	torso.paint_sash()
	SideArmorPainter.paint_chest(_brush, s, torso.outline)
	if s.is_front:
		SideArmPainter.paint(_brush, s, SideRig.FAR, true)
		SideArmPainter.paint_fist(_brush, s, SideRig.FAR, true)
	if is_scabbard_near:
		SideGearPainter.paint_scabbard(_brush, s)
	SideHeads.paint(_brush, s)
	if s.is_back:
		SideClothPainter.paint_hair(_brush, s)
		return
	if s.has_spear:
		SideSpearPainter.paint_with_far_hand(_brush, s, SideArmPainter.paint_fist.bind(_brush, s, s.far, true))
	_paint_near_arm(torso.outline)


# Seen from behind in a spin, the sword arm is on the far side.
func _paint_sword_arm() -> void:
	_paint_sword()
	SideArmPainter.paint(_brush, _s, SideRig.NEAR, false)
	_paint_hand(SideRig.NEAR)


func _paint_near_arm(torso: PackedVector2Array) -> void:
	var is_blended := _s.is_side and not _s.is_plain
	if is_blended:
		_shade_shoulder(torso)
	SideProps.paint_middle(_brush, _s)
	_paint_sword()
	if SideGrip.holds(_s, _s.far):
		SideGrip.paint_fist(_brush, _s, _s.far)
	if _s.v[SidePose.BOW] > 0.0:
		SideGearPainter.paint_string(_brush, _s)
	if is_blended:
		_bare_shoulder(torso)
	SideArmPainter.paint(_brush, _s, _s.near, false)
	_brush.bare_areas.clear()
	_paint_hand(_s.near)


# On a hilt the fingers close round it; the near fist lies over everything.
func _paint_hand(side: int) -> void:
	if SideGrip.holds(_s, side) or side == SideRig.NEAR and SideGrip.rests(_s):
		SideGrip.paint_fist(_brush, _s, side)
	else:
		SideArmPainter.paint_fist(_brush, _s, side, false)


# The shoulder is one with the body: a soft shade in place of ink. It is on
# the coat, so whatever is held before the chest covers it.
func _shade_shoulder(torso: PackedVector2Array) -> void:
	var shoulder := _s.joint(SideRig.SH, _s.near)
	var elbow := _s.joint(SideRig.EL, _s.near)
	var place := Transform2D((elbow - shoulder).angle(), shoulder)
	var dark := _s.colors[SidePalette.COAT_DARK]
	var arm := SideBrush.limb(shoulder, elbow, 3.0, 2.2)
	_brush.canvas.push_clip(torso)
	for pass_width: Vector2 in [Vector2(5.4, 0.45), Vector2(3.4, 1.0)]:
		_brush.canvas.stroke_gradient(arm, true, pass_width.x, place * Vector2(-1.5, 0.0), place * Vector2(_BARE_LENGTH + 5.0, 0.0), [0.0, 0.55, 1.0], [Color(dark, 0.0), Color(dark, 0.95 * pass_width.y), Color(dark, 0.0)])
	_brush.canvas.pop_clip(1)


# The sleeve's line grows from nothing at the armpit.
func _bare_shoulder(torso: PackedVector2Array) -> void:
	const GROWTH: float = 5.0
	var shoulder := _s.joint(SideRig.SH, _s.near)
	var place := Transform2D((_s.joint(SideRig.EL, _s.near) - shoulder).angle(), shoulder)
	_brush.bare_areas = [torso, SideBrush.dot(_s.at[SideRig.NECK], 5.4)]
	_brush.bare_from = place * Vector2(_BARE_LENGTH - GROWTH, 0.0)
	_brush.bare_to = place * Vector2(_BARE_LENGTH, 0.0)


func _paint_full() -> void:
	var s := _s
	if s.is_back:
		_paint_upright_spear()
	if s.is_front:
		SideHeads.paint_nape(_brush, s)
		SideClothPainter.paint_hair(_brush, s)
		SideGearPainter.paint_scabbard_end(_brush, s)
	for side: int in [SideRig.FAR, SideRig.NEAR]:
		_paint_arm_behind(side)
	var lap := SideLap.of(_brush, s)
	var robe := SideClothPainter.cut_robe(s) if s.has_skirt and lap == null else null
	var skirt := robe.outline if robe != null else PackedVector2Array()
	var yoke := PackedVector2Array()
	if lap == null:
		yoke = SideHipPainter.new(_brush, s, skirt).yoke
	else:
		lap.paint(SideLap.Place.BEHIND)
	var torso := SideTorsoPainter.new(_brush, s)
	torso.paint(yoke)
	if robe != null:
		SideClothPainter.paint_robe(_brush, s, robe)
	torso.paint_front()
	torso.paint_costume(robe)
	if lap != null:
		lap.paint(SideLap.Place.UNDER_SASH)
	if lap == null or not lap.hides_sash():
		torso.paint_sash()
	if lap != null:
		lap.paint(SideLap.Place.OVER_SASH)
	SideArmorPainter.paint_chest(_brush, s, torso.outline)
	_cast_on_body(torso.outline, skirt)
	if s.is_front:
		SideGearPainter.paint_front_hilt(_brush, s)
	elif s.has_scabbard:
		_paint_scabbard_behind()
	if s.is_front:
		SideProps.paint_before_arms(_brush, s)
		_paint_upright_spear()
	for side: int in [SideRig.FAR, SideRig.NEAR]:
		if s.is_front and SidePropHand.is_mine(s, side):
			_paint_arm_over_prop(side)
		elif _is_ahead(side) and not _is_raised(side) and (s.is_front or side == SideRig.NEAR or not s.has_scabbard):
			_brush.cast([SideBrush.limb(s.joint(SideRig.SH, side), s.joint(SideRig.EL, side), 2.9, 2.45)], SideArmPainter.get_fore_shapes(s, side), Vector2(1.8, 1.8), 1.0)
			_paint_fore(side)
	SideHeads.paint(_brush, s)
	for side: int in [SideRig.FAR, SideRig.NEAR]:
		if _is_raised(side) and _is_ahead(side) and not SidePropHand.is_mine(s, side):
			_paint_fore(side)
	if s.is_back:
		SideClothPainter.paint_hair(_brush, s)


# Before a carried thing and the chest: the whole arm, from the armpit down.
func _paint_arm_over_prop(side: int) -> void:
	const ARMPIT: float = 5.0
	const FAR_OFF: float = 90.0
	var top := _s.joint(SideRig.SH, side) + Vector2(0.0, ARMPIT)
	_brush.canvas.push_clip(PackedVector2Array([top + Vector2(-FAR_OFF, 0.0), top + Vector2(FAR_OFF, 0.0), top + Vector2(FAR_OFF, FAR_OFF), top + Vector2(-FAR_OFF, FAR_OFF)]))
	SideArmPainter.paint(_brush, _s, side, false)
	_brush.canvas.pop_clip(1)


# How far the hand is nearer to us than the elbow.
func _get_lead(side: int) -> float:
	return _s.get_lead(SideRig.EL, SideRig.HA, side)


func _is_ahead(side: int) -> bool:
	return _get_lead(side) > _FORE_AHEAD


# A hand held before the face is drawn over the head.
func _is_raised(side: int) -> bool:
	if not _s.is_front:
		return false
	var is_met := _s.joint(SideRig.HA, side).y < _s.at[SideRig.NECK].y + 4.0 and _s.v[SidePose.IN + side] > 0.0
	return is_met or _s.is_before_face(side)


func _paint_fore(side: int) -> void:
	SideArmPainter.paint(_brush, _s, side, false, SideArmPainter.Part.FORE)
	_paint_hand(side)


# Upper arms always lie behind the body's edge; a forearm comes before the
# body only when it bends towards us.
func _paint_arm_behind(side: int) -> void:
	var lead := _get_lead(side)
	if SideArmPainter.is_straight(_s, side) and lead <= _FORE_AHEAD:
		SideArmPainter.paint(_brush, _s, side, false)
		_paint_hand(side)
		return
	if lead < _FORE_BEHIND:
		_paint_fore(side)
	SideArmPainter.paint(_brush, _s, side, false, SideArmPainter.Part.UPPER)
	if lead >= _FORE_BEHIND and lead <= _FORE_AHEAD:
		_paint_fore(side)


# Hands held out before the body shade it, the further out the lower.
func _cast_on_body(torso: PackedVector2Array, skirt: PackedVector2Array) -> void:
	if _s.is_plain or _s.has_bare_chest or _s.is_lead:
		return
	var body: Array[PackedVector2Array] = [torso]
	if not skirt.is_empty():
		body.append(skirt)
	for side: int in [SideRig.FAR, SideRig.NEAR]:
		var out := _s.depth[SideRig.WR + side] - _s.depth[SideRig.NECK]
		var held := 1.0 - _s.frame.grab if side == SideRig.FAR else 1.0
		_brush.cast(body, SideArmPainter.get_fore_shapes(_s, side), Vector2(3.4 + clampf(out * 0.3, 0.0, 3.6), 2.0 + clampf(out * 0.12, 0.0, 1.6)), clampf((out + 3.0) / 7.0, 0.0, 1.0) * 0.8 * held)
	if _s.is_front and _s.has_scabbard:
		var mouth := _s.at[SideRig.MOUTH]
		_brush.cast(body, [SideBrush.limb(mouth, mouth.lerp(_s.at[SideRig.HILT], 2.7), 1.8, 1.8)], Vector2(1.9, 1.9), 1.0)


# From behind the scabbard hangs outside, and the arm swings outside of it.
func _paint_scabbard_behind() -> void:
	var s := _s
	SideGearPainter.paint_scabbard_end(_brush, s)
	_brush.cast([SideBrush.limb(s.at[SideRig.MOUTH], s.at[SideRig.SCABBARD_END], 1.9, 2.1)], SideArmPainter.get_fore_shapes(s, SideRig.FAR), Vector2(2.4, 2.0), 1.0)
	if _get_lead(SideRig.FAR) >= _FORE_BEHIND:
		_paint_lower_sleeve()
		_paint_fore(SideRig.FAR)
		return
	if s.at[SideRig.HA_B].y > s.at[SideRig.EL_B].y:
		_paint_fore(SideRig.FAR)
	_paint_lower_sleeve()


func _paint_lower_sleeve() -> void:
	var elbow := _s.at[SideRig.EL_B]
	var from := (_s.at[SideRig.SH_B].y + elbow.y) / 2.0
	var left := elbow.x - 40.0
	_brush.canvas.push_clip(PackedVector2Array([Vector2(left, from), Vector2(left + 80.0, from), Vector2(left + 80.0, from + 80.0), Vector2(left, from + 80.0)]))
	SideArmPainter.paint(_brush, _s, SideRig.FAR, false, SideArmPainter.Part.UPPER)
	_brush.canvas.pop_clip(1)
	if not _s.is_plain:
		# Hides the clip's soft edge.
		SideTorsoPainter.paint_sleeve_inside(_brush, _s, SideRig.FAR, PackedVector2Array([Vector2(left, from - 0.3), Vector2(left + 80.0, from - 0.3), Vector2(left + 80.0, from + 0.3), Vector2(left, from + 0.3)]))
