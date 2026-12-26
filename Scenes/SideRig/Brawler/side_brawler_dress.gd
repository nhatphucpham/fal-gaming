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


func _paint_side() -> void:
	var s := _s
	var holds := SideSpearPainter.has_far_hand(s)
	var far := SideBrawlerArm.new(_brush, s, s.far, true)
	if not s.is_front:
		_paint_arm(far, holds)
	if s.is_back:
		_paint_arm(SideBrawlerArm.new(_brush, s, SideRig.NEAR, false), false)
	else:
		SideClothPainter.paint_headband(_brush, s)
	SideBrawlerLeg.new(_brush, s, s.far, true).paint()
	SideBrawlerLeg.new(_brush, s, s.near, false).paint()
	var trunk := SideBrawlerTrunk.new(_brush, s)
	trunk.paint()
	trunk.paint_sash()
	if s.is_front:
		_paint_arm(far, false)
	SideHeads.paint(_brush, s)
	if s.is_back:
		SideClothPainter.paint_headband(_brush, s)
		return
	if s.has_spear:
		if holds:
			far.paint_palm()
		SideSpearPainter.paint(_brush, s)
		if holds:
			far.paint_fingers()
	var near := SideBrawlerArm.new(_brush, s, s.near, false)
	_paint_sword()
	near.paint()
	trunk.blend_shoulder(near)
	near.paint_hand()


# Seen from behind the wrist may lie over the shaft: palm later.
func _paint_arm(arm: SideBrawlerArm, is_holding: bool) -> void:
	arm.paint()
	if is_holding:
		arm.paint_palm()
	else:
		arm.paint_hand()


func _paint_sword() -> void:
	if _s.look.has_sword() and _s.v[SidePose.SHEATHED] <= 0.0 and not SideGearPainter.is_at_hip(_s):
		SideGearPainter.paint_sword(_brush, _s)
		SideGearPainter.paint_hilt(_brush, _s)


func _paint_full() -> void:
	var s := _s
	if s.is_front:
		SideClothPainter.paint_headband(_brush, s)
	var arms: Array[SideBrawlerArm] = [SideBrawlerArm.new(_brush, s, SideRig.FAR, false), SideBrawlerArm.new(_brush, s, SideRig.NEAR, false)]
	for arm: SideBrawlerArm in arms:
		_paint_arm_behind(arm)
	var torso := SideBrawlerTorso.new(_brush, s)
	SideBrawlerHips.new(_brush, s, torso).paint()
	torso.paint(arms)
	if s.is_front:
		SideClothPainter.paint_sash_end(_brush, s)
	torso.paint_sash()
	if s.has_spear:
		SideSpearPainter.paint(_brush, s)
	for arm: SideBrawlerArm in arms:
		if arm.get_lead() > _AHEAD:
			_paint_arm_ahead(arm, torso)
	SideHeads.paint(_brush, s)
	if s.is_back:
		SideClothPainter.paint_headband(_brush, s)


func _paint_arm_behind(arm: SideBrawlerArm) -> void:
	if arm.get_lead() > _AHEAD:
		arm.paint_upper()
	elif arm.get_lead() < _BEHIND and arm.wrist.y - arm.elbow.y < _RAISED:
		arm.paint_fore()
		arm.paint_upper()
	else:
		arm.paint_fore(true)


# Hands before the body throw a shadow on it, the further out the lower.
func _paint_arm_ahead(arm: SideBrawlerArm, torso: SideBrawlerTorso) -> void:
	const FAR_OUT: float = 10.0
	var out := _s.depth[SideRig.WR + arm.side] - _s.depth[SideRig.NECK]
	_brush.cast([torso.outline, torso.sash], [arm.get_fore()], Vector2(3.0 + clampf(out * 0.25, 0.0, 3.0), 2.4), clampf(out / FAR_OUT, 0.0, 1.0))
	if arm.wrist.y - arm.elbow.y <= _RAISED:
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


static func _get_strip(around: Vector2, top: float, bottom: float) -> PackedVector2Array:
	return SideBrush.shifted(PackedVector2Array([Vector2(-40.0, top), Vector2(40.0, top), Vector2(40.0, bottom), Vector2(-40.0, bottom)]), around)
