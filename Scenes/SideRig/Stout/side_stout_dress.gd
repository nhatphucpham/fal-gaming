class_name SideStoutDress
extends SideDress
## The clothes of a stout man, painted back to front round his belly:
## trousers, a crossed coat to the thigh and what his outfit adds
## (SideStoutCoat). They lie on SideStoutShape, so they want his body.

const _DEEPEST: float = 22.0
const _HEM_SHADOW: float = 0.7

var _tones: SideStoutTones
var _coat: SideStoutCoat


## His trunk is round, so a spin shows front and back like a turn does.
func paint(brush: SideBrush, subject: SideSubject) -> void:
	_brush = brush
	_s = subject
	_tones = SideStoutTones.new(subject)
	_coat = SideStoutCoat.new(brush, subject, _tones)
	if _s.is_side:
		_paint_side()
	else:
		if _s.is_back:
			_paint_drawn_weapon()
		_paint_full()
		if not _s.is_back:
			_paint_drawn_weapon()
		_paint_clasped_staff()


func _paint_side() -> void:
	var s := _s
	var far := SideStoutArm.new(_brush, s, _tones, s.far, true)
	s.paint_far_arm(_brush, func() -> void: SideStoutArm.new(_brush, s, _tones, s.far, true).paint_far())
	if s.v[SidePose.BOW] > 0.0:
		SideGearPainter.paint_bow(_brush, s)
	var is_scabbard_near := s.near == SideRig.FAR
	if not is_scabbard_near:
		SideGearPainter.paint_scabbard(_brush, s)
		if s.has_scabbard:
			s.paint_far_arm(_brush, func() -> void: SideStoutArm.new(_brush, s, _tones, s.far, true).paint_hand())
	SideHeads.paint_hairdo_fall(_brush, s)
	_paint_legs([SideStoutLeg.new(_brush, s, _tones, s.far, 1.0), SideStoutLeg.new(_brush, s, _tones, s.near, 0.0)])
	for part: PackedVector2Array in _coat.neck:
		_brush.ink(part, SideBrush.LINE * 2.0)
	_brush.ink(_coat.outline, SideBrush.LINE * 2.0)
	_coat.fill()
	SideArmorPainter.paint_chest(_brush, _s, _coat.outline)
	if is_scabbard_near:
		SideGearPainter.paint_scabbard(_brush, s)
	SideHeads.paint(_brush, s)
	if s.has_spear:
		SideSpearPainter.paint_with_far_hand(_brush, s, far.paint_hand)
	_paint_near_arm(far)


func _paint_near_arm(far: SideStoutArm) -> void:
	var near := SideStoutArm.new(_brush, _s, _tones, _s.near, false)
	_brush.cast([_coat.outline], near.get_shadow(), Vector2(1.8, 2.6), 0.7)
	SideProps.paint_middle(_brush, _s)
	_paint_sword()
	if _s.v[SidePose.BOW] > 0.0:
		SideGearPainter.paint_string(_brush, _s)
	near.paint_near(_coat.outline)
	if SideGrip.holds(_s, _s.far):
		far.paint_hand()
	near.paint_hand()


func _paint_legs(legs: Array[SideStoutLeg]) -> void:
	for leg: SideStoutLeg in legs:
		leg.paint()
	if _s.is_full:
		SideStoutLeg.join_thighs(_brush, _s, legs)
	for leg: SideStoutLeg in legs:
		_brush.cast([leg.outline], [_coat.outline], Vector2(1.2, 3.4), _HEM_SHADOW)
	_coat.paint_skirt()


# A sword goes with its arm, see _paint_full.
func _paint_drawn_weapon() -> void:
	if _s.v[SidePose.BOW] > 0.0:
		super()


func _paint_full() -> void:
	var s := _s
	var arms: Array[SideStoutArm] = [SideStoutArm.new(_brush, s, _tones, SideRig.FAR, false), SideStoutArm.new(_brush, s, _tones, SideRig.NEAR, false)]
	var is_blade_behind := not arms[1].is_ahead()
	if s.is_front:
		SideGearPainter.paint_scabbard_end(_brush, s)
		SideHeads.paint_hairdo_fall(_brush, s)
	if is_blade_behind:
		_paint_sword()
	for arm: SideStoutArm in arms:
		if not arm.is_ahead():
			arm.paint_fore(false)
	var lap := SideLap.of(_brush, s)
	if lap == null:
		_paint_legs(_get_legs_in_order())
	else:
		# The belly lies on the thighs.
		lap.paint(SideLap.Place.BEHIND)
		lap.paint(SideLap.Place.UNDER_SASH)
	SideHeads.paint_nape(_brush, s)
	_paint_trunk(arms)
	if lap != null:
		lap.paint(SideLap.Place.OVER_SASH)
	if s.is_front:
		SideGearPainter.paint_front_hilt(_brush, s)
	else:
		SideGearPainter.paint_scabbard_end(_brush, s)
	_paint_upright_spear()
	if s.is_front:
		SideHeads.paint(_brush, s)
		SideProps.paint_before_arms(_brush, s)
	for arm: SideStoutArm in arms:
		if arm.is_ahead():
			if arm.side == SideRig.NEAR:
				_paint_sword()
			_brush.cast([_coat.outline], arm.get_shadow(), Vector2(2.0, 3.0), 0.7)
			arm.paint_fore(true)
	if s.is_back:
		SideHeads.paint(_brush, s)
		SideHeads.paint_hairdo_fall(_brush, s)


# Side by side the legs keep their order, so nothing flickers.
func _get_legs_in_order() -> Array[SideStoutLeg]:
	var apart := _s.depth[SideRig.AN] - _s.depth[SideRig.AN_B]
	var first := SideRig.FAR if apart > 0.5 else SideRig.NEAR
	return [
		SideStoutLeg.new(_brush, _s, _tones, first, clampf((absf(apart) - 3.0) / _DEEPEST, 0.0, 0.8)),
		SideStoutLeg.new(_brush, _s, _tones, 1 - first, 0.0),
	]


# Upper arms, neck and coat are one body: ink only round the outside, and a
# soft shade where the arm meets the trunk.
func _paint_trunk(arms: Array[SideStoutArm]) -> void:
	for arm: SideStoutArm in arms:
		var sleeves := 0 if arm.is_ahead() else 1
		if sleeves > 0:
			_brush.canvas.push_cut(arm.get_cuff())
		_brush.ink(arm.get_upper(), SideBrush.LINE * 2.0)
		_brush.canvas.pop_clip(sleeves)
	for part: PackedVector2Array in _coat.neck:
		_brush.ink(part, SideBrush.LINE * 2.0)
	_brush.ink(_coat.outline, SideBrush.LINE * 2.0)
	for arm: SideStoutArm in arms:
		var upper := arm.get_upper()
		_brush.fill(upper, _tones.coat)
		if _s.is_plain:
			continue
		_brush.canvas.push_clip(upper)
		_brush.fill(SideSubject.form(arm.shoulder, arm.elbow, SideStoutArm.UPPER.x, SideStoutArm.UPPER.y, 0.3), _tones.coat_dark)
		var dusk := Color(_tones.coat_dark, 0.6) if _s.has_bare_chest else Color(SidePalette.CAST, 0.28)
		_brush.canvas.stroke_gradient(_coat.outline, true, 6.0, arm.shoulder, arm.elbow, [0.15, 0.8], [Color(dusk, 0.0), dusk])
		_brush.canvas.pop_clip(1)
	_coat.fill()
	SideArmorPainter.paint_chest(_brush, _s, _coat.outline)
