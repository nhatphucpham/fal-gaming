class_name SideScholarDress
extends SideDress
## A gown to the ankles with wide sleeves, or a tunic to the knees with
## bracers and boots, both over straight trousers. Cut for a slim body.

const _OVER_BODY := Vector2(1.4, 1.6)


func _paint_side() -> void:
	var s := _s
	var far := SideScholarArm.new(_brush, s, s.far, true)
	var holds := SideSpearPainter.has_far_hand(s)
	if not s.is_front:
		s.paint_far_arm(_brush, func() -> void: SideScholarArm.new(_brush, s, s.far, true).paint())
	if s.is_back:
		_paint_sword()
		SideScholarArm.new(_brush, s, SideRig.NEAR, false).paint()
		_paint_fists()
	if s.v[SidePose.BOW] > 0.0:
		SideGearPainter.paint_bow(_brush, s)
	var is_scabbard_near := s.near == SideRig.FAR
	if not is_scabbard_near:
		SideGearPainter.paint_scabbard(_brush, s)
		if not s.is_front and s.has_scabbard:
			s.paint_far_arm(_brush, func() -> void: SideScholarArm.new(_brush, s, s.far, true).paint_hand())
	SideHeads.paint_loose_hair(_brush, s)
	var gown := _paint_below()
	var torso := SideScholarTorso.new(_brush, s)
	torso.paint([])
	_finish_waist(gown, torso)
	if s.is_front:
		far.paint()
	if is_scabbard_near:
		SideGearPainter.paint_scabbard(_brush, s)
	SideHeads.paint(_brush, s)
	_paint_front_ribbon()
	if s.is_back:
		return
	if s.has_spear:
		SideSpearPainter.paint_with_far_hand(_brush, s, far.paint_hand if holds else Callable())
	_paint_near_arm(torso)


func _paint_near_arm(torso: SideScholarTorso) -> void:
	var near := SideScholarArm.new(_brush, _s, _s.near, false)
	_brush.cast([torso.outline, torso.sash], [near.outline], _OVER_BODY, 0.55)
	SideProps.paint_middle(_brush, _s)
	# At the far hip the body is before the guard.
	var is_behind := SideGrip.is_round_waist(_s)
	if is_behind:
		_brush.canvas.push_cut(torso.outline)
		_brush.canvas.push_cut(torso.sash)
	_paint_sword()
	if is_behind:
		_brush.canvas.pop_clip(2)
	if _s.v[SidePose.BOW] > 0.0:
		SideGearPainter.paint_string(_brush, _s)
	if SideGrip.holds(_s, SideRig.FAR):
		SideGrip.paint_fist(_brush, _s, SideRig.FAR)
	near.paint()
	torso.blend_shoulder(near)
	if SideGrip.holds(_s, SideRig.NEAR) or SideGrip.rests(_s):
		SideGrip.paint_fist(_brush, _s, SideRig.NEAR)


func _paint_fists() -> void:
	for side: int in [SideRig.FAR, SideRig.NEAR]:
		if SideGrip.holds(_s, side) or side == SideRig.NEAR and SideGrip.rests(_s):
			SideGrip.paint_fist(_brush, _s, side)


# Legs, then the gown over them with its shadow on both.
func _paint_below() -> SideGown:
	const APART: float = 0.5
	var s := _s
	var gap := s.depth[SideRig.AN] - s.depth[SideRig.AN_B]
	var first := s.far
	if s.is_full:
		# Side by side the order stays, or tiny errors would swap them.
		first = SideRig.FAR if gap > APART else SideRig.NEAR
	var deep := clampf((absf(gap) - 3.0) / 26.0, 0.0, 0.8) if s.is_full else 1.0
	var legs: Array[SideScholarLeg] = [SideScholarLeg.new(_brush, s, first, deep), SideScholarLeg.new(_brush, s, SideRig.FAR - first, 0.0)]
	if s.is_lead and s.look.costume == null:
		return _paint_split(legs, deep)
	var gown := SideGown.new(_brush, s, legs)
	for leg: SideScholarLeg in legs:
		leg.paint()
		_brush.cast(leg.shapes, gown.area, Vector2(0.75, 2.8), 0.65)
	gown.paint()
	return gown


# Each leg with its own flap over it, the far one first.
func _paint_split(legs: Array[SideScholarLeg], deep: float) -> SideGown:
	var gown := SideSplitGown.new(_brush, _s, legs)
	if _s.is_full:
		for index: int in 2:
			legs[index].paint()
			_brush.cast(legs[index].shapes, gown.area, Vector2(0.75, 2.8), 0.65)
		var lower := gown.get_lower()
		gown.paint_flap(lower, 0.0)
		if not _s.is_back:
			_brush.cast([gown.area[lower]], [gown.area[1 - lower]], Vector2(1.3, 0.6), 0.5)
		gown.paint_flap(1 - lower, 0.0)
		return gown
	for index: int in 2:
		legs[index].paint()
		_brush.cast(legs[index].shapes, [gown.area[index]], Vector2(0.75, 2.8), 0.65)
		if index == 1:
			_brush.cast([gown.area[0]], [gown.area[1]], Vector2(1.6, 0.8), 0.5)
		gown.paint_flap(index, deep if index == 0 else 0.0)
	return gown


func _finish_waist(gown: SideGown, torso: SideScholarTorso) -> void:
	_brush.cast(gown.area, [torso.sash], Vector2(0.8, 2.2), 0.6)
	gown.paint_costume(torso)
	if _s.has_sash:
		torso.paint_sash()
	SideArmorPainter.paint_chest(_brush, _s, torso.outline)
	gown.paint_jade()


func _finish_lap(lap: SideLap, torso: SideScholarTorso) -> void:
	if _s.look.costume != null:
		SideCostumePainter.paint(_brush, _s, SideClothChart.on_trunk(_s, torso.outline, 1.7), null)
	lap.paint(SideLap.Place.UNDER_SASH)
	if _s.has_sash and not lap.hides_sash():
		torso.paint_sash()
	lap.paint(SideLap.Place.OVER_SASH)
	SideArmorPainter.paint_chest(_brush, _s, torso.outline)


func _paint_full() -> void:
	var s := _s
	var arms: Array[SideScholarArm] = [SideScholarArm.new(_brush, s, SideRig.FAR, false, SideScholarArm.Part.FORE), SideScholarArm.new(_brush, s, SideRig.NEAR, false, SideScholarArm.Part.FORE)]
	if s.is_back:
		_paint_upright_spear()
	for arm: SideScholarArm in arms:
		if arm.is_behind():
			arm.paint()
	if s.is_front:
		SideHeads.paint_nape(_brush, s)
		SideGearPainter.paint_scabbard_end(_brush, s)
		SideHeads.paint_loose_hair(_brush, s)
		_paint_front_ribbon()
	var lap := SideLap.of(_brush, s)
	var gown: SideGown = null
	if lap == null:
		gown = _paint_below()
	else:
		lap.paint(SideLap.Place.BEHIND)
	var torso := SideScholarTorso.new(_brush, s)
	torso.paint(arms)
	if lap == null:
		_finish_waist(gown, torso)
	else:
		_finish_lap(lap, torso)
	if s.is_front:
		SideGearPainter.paint_front_hilt(_brush, s)
	else:
		if s.has_sash:
			torso.paint_knot()
		_paint_arms_ahead(arms, torso)
		SideGearPainter.paint_scabbard_end(_brush, s)
	SideHeads.paint(_brush, s)
	if s.is_back:
		SideHeads.paint_loose_hair(_brush, s)
		_paint_front_ribbon()
	if s.is_front:
		SideProps.paint_before_arms(_brush, s)
		_paint_upright_spear()
		_paint_arms_ahead(arms, torso)


func _paint_arms_ahead(arms: Array[SideScholarArm], torso: SideScholarTorso) -> void:
	for arm: SideScholarArm in arms:
		if not arm.is_behind():
			_brush.cast([torso.outline, torso.sash], [arm.outline], Vector2(1.2, 2.4), 0.5)
			arm.paint()
			arm.blend_elbow()
			arm.shade_whole(torso.outline)


func _paint_front_ribbon() -> void:
	if _s.frame.body.head == SideBody.Head.SCHOLAR:
		SideScholarHair.paint_ribbon(_brush, _s, SideStrands.RIBBON_A)
