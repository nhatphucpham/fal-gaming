class_name SideElderDress
extends SideDress
## An old couple's clothes: a wrapped coat with a sash, short or long, over
## wide straight trousers and cloth shoes. It measures cloth by the thickness
## a SideElderBody gives, so it is worn by those bodies only.

var _body: SideElderBody


func paint(brush: SideBrush, subject: SideSubject) -> void:
	_body = subject.frame.body as SideElderBody
	assert(_body != null, "SideRig: an old man's coat is cut for old bodies only")
	super(brush, subject)


func _paint_side() -> void:
	var s := _s
	var far := SideElderArm.new(_brush, s, _body, s.far, true)
	var near := SideElderArm.new(_brush, s, _body, s.near, false)
	var holds := SideSpearPainter.has_far_hand(s)
	var is_scabbard_near := s.near == SideRig.FAR
	s.paint_far_arm(_brush, func() -> void: SideElderArm.new(_brush, s, _body, s.far, true).paint_far())
	if s.v[SidePose.BOW] > 0.0:
		SideGearPainter.paint_bow(_brush, s)
	if not is_scabbard_near:
		SideGearPainter.paint_scabbard(_brush, s)
	SideHeads.paint_hairdo_fall(_brush, s)
	var legs: Array[SideElderLeg] = [SideElderLeg.new(_brush, s, _body, s.far, 1.0), SideElderLeg.new(_brush, s, _body, s.near, 0.0)]
	var flaps := SideElderFlaps.new(_brush, s, _body)
	for leg: SideElderLeg in legs:
		leg.paint()
		_brush.cast(leg.cloth, [flaps.outline], Vector2(0.8, 2.8), 0.6)
	flaps.paint(PackedVector2Array() if flaps.is_closed else _get_lap(legs[1]))
	var torso := SideElderTorso.new(_brush, s, _body)
	torso.paint_side()
	torso.paint_collar(near.sleeve)
	flaps.paint_costume(torso.outline)
	torso.paint_sash()
	SideArmorPainter.paint_chest(_brush, s, torso.outline)
	if is_scabbard_near:
		SideGearPainter.paint_scabbard(_brush, s)
	SideHeads.paint(_brush, s)
	if s.v[SidePose.OVER] > 0.0:
		s.paint_far_arm(_brush, func() -> void: SideElderArm.new(_brush, s, _body, s.far, true).paint_fore())
	_paint_sword()
	if SideGrip.holds(s, s.far):
		far.paint_fore()
	if s.has_spear:
		SideSpearPainter.paint(_brush, s)
		if holds:
			far.paint_fore()
	if s.v[SidePose.BOW] > 0.0:
		SideGearPainter.paint_string(_brush, s)
	SideProps.paint_middle(_brush, s)
	near.paint_near(torso.outline)


# Seated the coat covers hip and thigh.
func _get_lap(leg: SideElderLeg) -> PackedVector2Array:
	const LYING: float = 9.0
	if absf(leg.knee.x - leg.hip.x) < LYING or _s.v[SidePose.SET] <= 0.0:
		return PackedVector2Array()
	return SideBrush.limb(leg.hip, leg.hip.lerp(leg.knee, 0.6), _body.thigh_width.x + 0.7, _body.thigh_width.y + 0.5)


func _paint_full() -> void:
	var s := _s
	var arms: Array[SideElderArm] = [SideElderArm.new(_brush, s, _body, SideRig.FAR, false), SideElderArm.new(_brush, s, _body, SideRig.NEAR, false)]
	SideGearPainter.paint_scabbard_end(_brush, s) if s.is_front else _paint_upright_spear()
	if s.is_front:
		SideHeads.paint_hairdo_fall(_brush, s)
	for arm: SideElderArm in arms:
		if arm.is_behind():
			arm.paint_fore()
	var flaps := SideElderFlaps.new(_brush, s, _body)
	var lap := SideLap.of(_brush, s)
	if lap == null:
		_paint_legs(flaps)
		flaps.paint(PackedVector2Array())
	else:
		lap.paint(SideLap.Place.BEHIND)
	var torso := SideElderTorso.new(_brush, s, _body)
	# The neck juts ahead, so from behind the back hides some of the head.
	if s.is_back:
		SideHeads.paint(_brush, s)
	SideHeads.paint_nape(_brush, s)
	torso.paint_full(arms)
	torso.paint_collar(PackedVector2Array())
	flaps.paint_costume(torso.outline, lap == null)
	if lap != null:
		lap.paint(SideLap.Place.UNDER_SASH)
	if lap == null or not lap.hides_sash():
		torso.paint_sash()
	if lap != null:
		lap.paint(SideLap.Place.OVER_SASH)
	SideArmorPainter.paint_chest(_brush, s, torso.outline)
	if s.is_front:
		SideGearPainter.paint_front_hilt(_brush, s)
		SideHeads.paint(_brush, s)
		SideProps.paint_before_arms(_brush, s)
	else:
		SideGearPainter.paint_scabbard_end(_brush, s)
		SideHeads.paint_hairdo_fall(_brush, s)
	for arm: SideElderArm in arms:
		if s.is_front and arm.side == SideRig.NEAR:
			_paint_upright_spear()
		if not arm.is_behind():
			arm.paint_fore()
			arm.paint_elbow()


# Side by side the legs keep their order, so the seam does not flicker. The
# trousers are one cloth: no line between the thighs until they part.
func _paint_legs(flaps: SideElderFlaps) -> void:
	const CLEARLY_APART: float = 0.5
	var apart := _s.depth[SideRig.AN] - _s.depth[SideRig.AN_B]
	var first := SideRig.FAR if apart > CLEARLY_APART else SideRig.NEAR
	var behind := SideElderLeg.new(_brush, _s, _body, first, clampf((absf(apart) - 2.0) / 18.0, 0.0, 0.8))
	var front := SideElderLeg.new(_brush, _s, _body, SideRig.FAR - first, 0.0)
	behind.paint()
	_brush.cast(behind.cloth, [flaps.outline], Vector2(0.8, 3.0), 0.6)
	front.paint()
	_join_thighs(behind, front)
	_brush.cast(front.cloth, [flaps.outline], Vector2(0.7, 2.6), 0.6)


func _join_thighs(behind: SideElderLeg, front: SideElderLeg) -> void:
	const GAP: float = 1.6
	const STEP: float = 0.4
	var right := behind if behind.hip.x > front.hip.x else front
	var left := front if right == behind else behind
	var top := minf(behind.hip.y, front.hip.y) - 1.5
	var end := minf(behind.knee.y, front.knee.y)
	var y := top + 3.0
	while y < end:
		var a := right.get_thigh_at(y)
		var b := left.get_thigh_at(y)
		if a.x - a.y - b.x - b.y >= GAP:
			break
		y += STEP
	y = top + (y - top) * 0.7 + 1.5
	for leg: SideElderLeg in [behind, front]:
		var color := leg.get_color()
		_brush.canvas.fill_gradient(leg.cloth[1], Vector2(0.0, top), Vector2(0.0, y), [0.5, 1.0], [color, Color(color, 0.0)])
