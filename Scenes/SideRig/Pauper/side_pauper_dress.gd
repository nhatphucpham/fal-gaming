class_name SidePauperDress
extends SideDress
## What the poor wear: a thin shirt tied with a rope of straw, trousers and
## straw sandals, in rags or whole (HOMESPUN). Drawn for a thin body.

## How far hand and wrist are nearer than the shoulder before the forearm
## passes in front of the body.
const _AHEAD: float = 5.0
## From here on both hands are on the hilt.
const _DUO_GRIP: float = 0.6


func _paint_side() -> void:
	var s := _s
	var far := SidePauperArm.new(_brush, s, s.far, true)
	if not s.is_front:
		far.paint()
	if s.is_back:
		_paint_blade()
		var sword_arm := SidePauperArm.new(_brush, s, SideRig.NEAR, false)
		sword_arm.paint()
		_paint_hilt()
		sword_arm.paint_hand()
	else:
		_paint_loose()
	if s.v[SidePose.BOW] > 0.0:
		SideGearPainter.paint_bow(_brush, s)
	var is_scabbard_near := s.near == SideRig.FAR
	if not is_scabbard_near:
		SideGearPainter.paint_scabbard(_brush, s)
	if not s.is_front:
		far.paint_hand()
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
	if s.is_front:
		far.paint()
		far.paint_hand()
	if is_scabbard_near:
		SideGearPainter.paint_scabbard(_brush, s)
	SideHeads.paint(_brush, s)
	if s.is_back:
		_paint_loose()
		return
	if s.has_spear:
		SideSpearPainter.paint_with_far_hand(_brush, s, far.paint_hand)
	_paint_near_arm(trunk, far)


func _paint_near_arm(trunk: SidePauperTrunk, far: SidePauperArm) -> void:
	var near := SidePauperArm.new(_brush, _s, _s.near, false)
	_paint_blade()
	_paint_held()
	if _s.v[SidePose.BOW] > 0.0:
		SideGearPainter.paint_string(_brush, _s)
	if _s.is_side and not _s.is_plain:
		trunk.blend_shoulder(near)
	near.paint()
	_brush.bare_areas.clear()
	_paint_hilt()
	if _s.v[SidePose.DUO] > _DUO_GRIP:
		far.paint_hand()
	near.paint_hand()


func _paint_full() -> void:
	var s := _s
	if s.is_front:
		_paint_loose()
		SideGearPainter.paint_scabbard_end(_brush, s)
	var hips := SidePauperHips.new(_brush, s)
	var arms: Array[SidePauperArm] = [SidePauperArm.new(_brush, s, SideRig.FAR, false), SidePauperArm.new(_brush, s, SideRig.NEAR, false)]
	for arm: SidePauperArm in arms:
		if arm.get_lead() <= _AHEAD:
			arm.paint_hand()
	hips.paint()
	var trunk := SidePauperTrunk.new(_brush, s)
	trunk.paint_hem([hips.legs[0].trousers, hips.legs[1].trousers])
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
	trunk.paint_belt()
	if s.is_front:
		SideGearPainter.paint_front_hilt(_brush, s)
	else:
		SideGearPainter.paint_scabbard_end(_brush, s)
		_paint_arms_ahead(arms, trunk)
	SideHeads.paint(_brush, s)
	if s.is_back:
		_paint_loose()
		return
	# Hands before the face are over it.
	_paint_arms_ahead(arms, trunk)


func _paint_arms_ahead(arms: Array[SidePauperArm], trunk: SidePauperTrunk) -> void:
	if _s.has_spear:
		SideSpearPainter.paint(_brush, _s)
	_paint_held()
	for arm: SidePauperArm in arms:
		if arm.get_lead() > _AHEAD:
			_brush.cast([trunk.outline], arm.get_fore_shapes(), Vector2(2.6, 2.2), 0.7)
			arm.paint_fore()
			arm.paint_hand()
		elif _s.has_spear and arm.side == SideRig.NEAR:
			arm.paint_hand()


# Long hair and the ends of a headband.
func _paint_loose() -> void:
	SideClothPainter.paint_hair(_brush, _s)
	SideClothPainter.paint_headband(_brush, _s)
