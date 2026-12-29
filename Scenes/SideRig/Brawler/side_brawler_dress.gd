class_name SideBrawlerDress
extends SideDress
## What strong men fight in: knee trousers with a sash, bandaged shins and
## forearms, above it a bare chest or a jacket with crossed collar. Every
## arm and chest muscle is drawn, so it wants a broad body.

## How far a hand is nearer than its elbow before the forearm passes in
## front of the body, and how far behind it is before the upper arm covers
## it.
const _AHEAD: float = 11.0
const _BEHIND: float = -6.0
const _RAISED: float = 7.0
## From here on both hands are on the hilt.
const _DUO_GRIP: float = 0.6


func _paint_side() -> void:
	var s := _s
	var holds := SideSpearPainter.has_far_hand(s)
	var far := SideBrawlerArm.new(_brush, s, s.far, true)
	if not s.is_front:
		s.paint_far_arm(_brush, func() -> void: _paint_arm(SideBrawlerArm.new(_brush, s, s.far, true), holds))
	if s.is_back:
		_paint_sword()
		_paint_arm(SideBrawlerArm.new(_brush, s, SideRig.NEAR, false), false)
	else:
		SideClothPainter.paint_headband(_brush, s)
	if s.v[SidePose.BOW] > 0.0:
		SideGearPainter.paint_bow(_brush, s)
	var is_scabbard_near := s.near == SideRig.FAR
	if not is_scabbard_near:
		SideGearPainter.paint_scabbard(_brush, s)
		if not s.is_front and s.has_scabbard:
			s.paint_far_arm(_brush, func() -> void: SideBrawlerArm.new(_brush, s, s.far, true).paint_hand())
	if not s.is_back:
		SideHeads.paint_hairdo_fall(_brush, s)
	SideBrawlerLeg.new(_brush, s, s.far, true).paint()
	SideBrawlerLeg.new(_brush, s, s.near, false).paint()
	var trunk := SideBrawlerTrunk.new(_brush, s)
	trunk.paint()
	trunk.paint_sash()
	SideArmorPainter.paint_chest(_brush, s, trunk.outline)
	if s.is_front:
		_paint_arm(far, false)
	if is_scabbard_near:
		SideGearPainter.paint_scabbard(_brush, s)
	SideHeads.paint(_brush, s)
	if s.is_back:
		SideHeads.paint_hairdo_fall(_brush, s)
		SideClothPainter.paint_headband(_brush, s)
	else:
		_paint_near_side(trunk, far, holds)


# What lies over the trunk: the weapon and the arm nearest to the viewer.
func _paint_near_side(trunk: SideBrawlerTrunk, far: SideBrawlerArm, holds: bool) -> void:
	var s := _s
	if s.has_spear:
		if holds:
			far.paint_palm()
		SideSpearPainter.paint(_brush, s)
		if holds:
			far.paint_fingers()
	SideProps.paint_middle(_brush, s)
	var near := SideBrawlerArm.new(_brush, s, s.near, false)
	_paint_sword()
	if s.v[SidePose.BOW] > 0.0:
		SideGearPainter.paint_string(_brush, s)
	near.paint()
	trunk.blend_shoulder(near)
	if s.v[SidePose.DUO] > _DUO_GRIP:
		far.paint_hand()
	near.paint_hand()


# Seen from behind the wrist may lie over the shaft: palm later.
func _paint_arm(arm: SideBrawlerArm, is_holding: bool) -> void:
	arm.paint()
	if is_holding:
		arm.paint_palm()
	else:
		arm.paint_hand()


func _paint_full() -> void:
	var s := _s
	if s.is_front:
		SideHeads.paint_nape(_brush, s)
		SideHeads.paint_hairdo_fall(_brush, s)
		SideGearPainter.paint_scabbard_end(_brush, s)
		SideClothPainter.paint_headband(_brush, s)
	else:
		_paint_upright_spear()
	var arms: Array[SideBrawlerArm] = [SideBrawlerArm.new(_brush, s, SideRig.FAR, false), SideBrawlerArm.new(_brush, s, SideRig.NEAR, false)]
	for arm: SideBrawlerArm in arms:
		_paint_arm_behind(arm)
	var torso := SideBrawlerTorso.new(_brush, s)
	var lap := SideLap.of(_brush, s)
	if lap == null:
		SideBrawlerHips.new(_brush, s, torso).paint()
	else:
		lap.paint(SideLap.Place.BEHIND)
	torso.paint(arms)
	if lap != null:
		lap.paint(SideLap.Place.UNDER_SASH)
	if lap == null or not lap.hides_sash():
		if s.is_front:
			SideClothPainter.paint_sash_end(_brush, s)
		torso.paint_sash()
	if lap != null:
		lap.paint(SideLap.Place.OVER_SASH)
	SideArmorPainter.paint_chest(_brush, s, torso.outline)
	if s.is_front:
		SideGearPainter.paint_front_hilt(_brush, s)
	else:
		SideGearPainter.paint_scabbard_end(_brush, s)
	if s.is_front:
		SideProps.paint_before_arms(_brush, s)
		_paint_upright_spear()
	for arm: SideBrawlerArm in arms:
		if _is_ahead(arm) and not s.is_before_face(arm.side):
			_paint_arm_ahead(arm, torso)
	SideHeads.paint(_brush, s)
	for arm: SideBrawlerArm in arms:
		if _is_ahead(arm) and s.is_before_face(arm.side):
			_paint_arm_ahead(arm, torso)
	if s.is_back:
		SideHeads.paint_hairdo_fall(_brush, s)
		SideClothPainter.paint_headband(_brush, s)


func _paint_clasp() -> void:
	for side: int in [SideRig.FAR, SideRig.NEAR]:
		if SideGrip.holds(_s, side):
			SideBrawlerArm.new(_brush, _s, side, false).paint_hand()


# A hand at the scabbard passes before the body, however little it leads.
func _is_ahead(arm: SideBrawlerArm) -> bool:
	return arm.get_lead() > _AHEAD or (_s.is_front and SidePropHand.is_mine(_s, arm.side)) or (_s.is_front and arm.side == SideRig.NEAR and _s.v[SidePose.ACROSS] > 0.5)


func _paint_arm_behind(arm: SideBrawlerArm) -> void:
	if _is_ahead(arm):
		arm.paint_upper()
	elif arm.get_lead() < _BEHIND and arm.wrist.y - arm.elbow.y < _RAISED:
		arm.paint_fore()
		arm.paint_upper()
	else:
		arm.paint_fore(true)


# Hands before the body throw a shadow on it, the further out the lower.
func _paint_arm_ahead(arm: SideBrawlerArm, torso: SideBrawlerTorso) -> void:
	const FAR_OUT: float = 10.0
	if SidePropHand.is_mine(_s, arm.side):
		_paint_arm_over_prop(arm)
		return
	var out := _s.depth[SideRig.WR + arm.side] - _s.depth[SideRig.NECK]
	_brush.cast([torso.outline, torso.sash], [arm.get_fore()], Vector2(3.0 + clampf(out * 0.25, 0.0, 3.0), 2.4), clampf(out / FAR_OUT, 0.0, 1.0))
	if arm.wrist.y - arm.elbow.y <= _RAISED or _s.is_before_face(arm.side):
		_brush.cast([arm.get_upper()], [arm.get_fore()], Vector2(1.6, 1.8), 1.0)
		arm.paint_fore()
		return
	# Hanging: the whole arm, shown from the elbow down, so skin runs on.
	_brush.canvas.push_clip(_get_strip(arm.elbow, -3.0, 87.0))
	arm.paint_fore(true)
	_brush.canvas.pop_clip(1)
	_brush.canvas.push_clip(_get_strip(arm.elbow, -4.0, -2.0))
	_brush.fill(arm.get_upper(), _s.colors[SidePalette.COAT if _s.look.outfit == SideLook.Outfit.WRAP else SidePalette.SKIN])
	arm.tone_upper()
	_brush.canvas.pop_clip(1)


# Before a carried thing and the chest: open from the armpit down.
func _paint_arm_over_prop(arm: SideBrawlerArm) -> void:
	const ARMPIT: float = 8.0
	if arm.wrist.y - arm.elbow.y <= _RAISED:
		arm.paint_fore()
		return
	_brush.canvas.push_clip(_get_strip(arm.shoulder, ARMPIT, 90.0))
	arm.paint_fore(true)
	_brush.canvas.pop_clip(1)


static func _get_strip(around: Vector2, top: float, bottom: float) -> PackedVector2Array:
	return SideBrush.shifted(PackedVector2Array([Vector2(-40.0, top), Vector2(40.0, top), Vector2(40.0, bottom), Vector2(-40.0, bottom)]), around)
