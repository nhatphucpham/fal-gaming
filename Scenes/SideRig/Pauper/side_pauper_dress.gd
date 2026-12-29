class_name SidePauperDress
extends SideDress
## What the poor wear: a thin shirt tied with a rope of straw, trousers and
## straw sandals, in rags or whole (HOMESPUN). Drawn for a thin body.

## How far hand and wrist are nearer than the shoulder before the forearm
## passes in front of the body.
const _AHEAD: float = 5.0


func _paint_side() -> void:
	var s := _s
	var far := SidePauperArm.new(_brush, s, s.far, true)
	if not s.is_front:
		s.paint_far_arm(_brush, func() -> void: SidePauperArm.new(_brush, s, s.far, true).paint())
	if s.is_back:
		_paint_sword()
		var sword_arm := SidePauperArm.new(_brush, s, SideRig.NEAR, false)
		sword_arm.paint()
		_paint_hand(sword_arm)
	else:
		SideHeads.paint_loose_hair(_brush, s)
	if s.v[SidePose.BOW] > 0.0:
		SideGearPainter.paint_bow(_brush, s)
	var is_scabbard_near := s.near == SideRig.FAR
	if not is_scabbard_near:
		SideGearPainter.paint_scabbard(_brush, s)
	if not s.is_front and not SideGrip.holds(s, s.far):
		s.paint_far_arm(_brush, func() -> void: SidePauperArm.new(_brush, s, s.far, true).paint_hand())
	var far_leg := SidePauperLeg.new(_brush, s, s.far, 1.0)
	far_leg.paint()
	var near_leg := SidePauperLeg.new(_brush, s, s.near, 0.0)
	near_leg.paint()
	var trunk := SidePauperTrunk.new(_brush, s)
	trunk.paint_hem([far_leg.trousers, near_leg.trousers])
	trunk.add()
	_brush.flush(SidePauperArm.LINE)
	trunk.paint_details()
	trunk.paint_belt()
	SideArmorPainter.paint_chest(_brush, s, trunk.outline)
	if s.is_front:
		far.paint()
		far.paint_hand()
	if is_scabbard_near:
		SideGearPainter.paint_scabbard(_brush, s)
	SideHeads.paint(_brush, s)
	if s.is_back:
		SideHeads.paint_loose_hair(_brush, s)
		return
	if s.has_spear:
		SideSpearPainter.paint_with_far_hand(_brush, s, far.paint_hand)
	_paint_near_arm(trunk, far)


func _paint_near_arm(trunk: SidePauperTrunk, far: SidePauperArm) -> void:
	var near := SidePauperArm.new(_brush, _s, _s.near, false)
	SideProps.paint_middle(_brush, _s)
	_paint_sword()
	if SideGrip.holds(_s, far.side):
		SideGrip.paint_fist(_brush, _s, far.side)
	if _s.v[SidePose.BOW] > 0.0:
		SideGearPainter.paint_string(_brush, _s)
	if _s.is_side and not _s.is_plain:
		trunk.blend_shoulder(near)
	near.paint()
	_brush.bare_areas.clear()
	_paint_hand(near)


# On a hilt the fingers close round it.
func _paint_hand(arm: SidePauperArm) -> void:
	if SideGrip.holds(_s, arm.side) or arm.side == SideRig.NEAR and SideGrip.rests(_s):
		SideGrip.paint_fist(_brush, _s, arm.side)
	else:
		arm.paint_hand()


func _paint_full() -> void:
	var s := _s
	if s.is_front:
		SideHeads.paint_loose_hair(_brush, s)
		SideGearPainter.paint_scabbard_end(_brush, s)
	else:
		_paint_upright_spear()
	var hips := SidePauperHips.new(_brush, s)
	var arms: Array[SidePauperArm] = [SidePauperArm.new(_brush, s, SideRig.FAR, false), SidePauperArm.new(_brush, s, SideRig.NEAR, false)]
	for arm: SidePauperArm in arms:
		if arm.get_lead() <= _AHEAD:
			_paint_hand(arm)
	var lap := SideLap.of(_brush, s)
	if lap == null:
		hips.paint()
	SideHeads.paint_nape(_brush, s)
	var trunk := SidePauperTrunk.new(_brush, s)
	if lap == null:
		trunk.paint_hem([hips.legs[0].trousers, hips.legs[1].trousers])
	else:
		# The shirt goes on over the lap.
		lap.paint(SideLap.Place.BEHIND)
		lap.paint(SideLap.Place.UNDER_SASH)
	# Sleeves and shirt in one group: a line only around all of it.
	for arm: SidePauperArm in arms:
		arm.paint_skin()
	for arm: SidePauperArm in arms:
		arm.add_sleeve()
	trunk.add()
	_brush.flush(SidePauperArm.LINE)
	for arm: SidePauperArm in arms:
		arm.finish_sleeve()
	trunk.paint_details()
	if lap == null or not lap.hides_sash():
		trunk.paint_belt()
	if lap != null:
		lap.paint(SideLap.Place.OVER_SASH)
	SideArmorPainter.paint_chest(_brush, s, trunk.outline)
	if s.is_front:
		SideGearPainter.paint_front_hilt(_brush, s)
	else:
		SideGearPainter.paint_scabbard_end(_brush, s)
		_paint_arms_ahead(arms, trunk)
	SideHeads.paint(_brush, s)
	if s.is_back:
		SideHeads.paint_loose_hair(_brush, s)
		return
	# Hands before the face are over it.
	_paint_arms_ahead(arms, trunk)


func _paint_arms_ahead(arms: Array[SidePauperArm], trunk: SidePauperTrunk) -> void:
	if _s.is_front:
		SideProps.paint_before_arms(_brush, _s)
		_paint_upright_spear()
	for arm: SidePauperArm in arms:
		if arm.get_lead() > _AHEAD or (_s.is_front and SidePropHand.is_mine(_s, arm.side)):
			_brush.cast([trunk.outline], arm.get_fore_shapes(), Vector2(2.6, 2.2), 0.7)
			arm.paint_fore()
			_paint_hand(arm)
		elif _s.has_spear and _s.is_front and arm.side == SideRig.NEAR:
			_paint_hand(arm)
