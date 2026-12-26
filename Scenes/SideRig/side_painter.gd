class_name SidePainter
extends RefCounted
## Paints one moment of a side-view figure back to front on a ShapeCanvas.
## [codeblock]
## var painter := SidePainter.new()
## painter.paint(motion.frame, motion.strands.points, look, face)
## painter.canvas.commit(get_canvas_item())
## [/codeblock]

const _DUO_GRIP: float = 0.6
## Behind (below) and ahead (above) of the elbow, how far a forearm goes
## before it passes the upper arm.
const _FORE_BEHIND: float = -4.0
const _FORE_AHEAD: float = 3.0

var canvas: ShapeCanvas:
	get:
		return _brush.canvas

var _brush := SideBrush.new()
var _s: SideSubject


## With `ghost_age` 0 or more it paints an afterimage in few pale colours,
## `ahead` rig units from the figure.
func paint(frame: SideFrame, strands: Array[PackedVector2Array], look: SideLook, face: SideFace, ghost_age: int = -1, ahead: float = 0.0) -> void:
	var is_plain := ghost_age >= 0
	_brush.place = Transform2D(0.0, Vector2(ahead, 0.0))
	canvas.transform = _brush.place
	_brush.is_plain = is_plain
	_s = SideSubject.new(frame, strands, look, face, look.get_faded(ghost_age) if is_plain else look.palette, is_plain)
	if _s.is_full:
		_paint_full()
	else:
		_paint_side()


func _paint_side() -> void:
	var s := _s
	if not s.is_front:
		SideArmPainter.paint(_brush, s, s.far, true)
	if s.is_back:
		_paint_sword_arm()
	if s.v[SidePose.BOW] > 0.0:
		SideGearPainter.paint_bow(_brush, s)
	var is_scabbard_near := s.near == SideRig.FAR
	if not is_scabbard_near:
		SideGearPainter.paint_scabbard(_brush, s)
	if s.v[SidePose.BOW] <= 0.0 and not s.is_front:
		SideArmPainter.paint_fist(_brush, s, s.far, true)
	if not s.is_back:
		if s.is_front:
			_paint_nape()
		SideClothPainter.paint_hair(_brush, s)
	SideLegPainter.paint(_brush, s, s.far, true)
	SideClothPainter.paint_tail(_brush, s, SideStrands.TAIL_F if s.is_back else SideStrands.TAIL_B, -1.0 if s.is_back else 1.0)
	SideLegPainter.paint(_brush, s, s.near, false)
	var torso := SideTorsoPainter.new(_brush, s)
	torso.paint(PackedVector2Array())
	SideClothPainter.paint_tail(_brush, s, SideStrands.TAIL_B if s.is_back else SideStrands.TAIL_F, 1.0 if s.is_back else -1.0)
	torso.paint_front()
	torso.paint_sash()
	if s.is_front:
		SideArmPainter.paint(_brush, s, SideRig.FAR, true)
		SideArmPainter.paint_fist(_brush, s, SideRig.FAR, true)
	if is_scabbard_near:
		SideGearPainter.paint_scabbard(_brush, s)
	SideHeadPainter.paint(_brush, s)
	if s.is_back:
		SideClothPainter.paint_hair(_brush, s)
		return
	_paint_near_arm(torso.outline)


# Seen from behind in a spin, the sword arm is on the far side.
func _paint_sword_arm() -> void:
	_paint_sword()
	SideArmPainter.paint(_brush, _s, SideRig.NEAR, false)
	if _s.v[SidePose.SHEATHED] <= 0.0:
		SideGearPainter.paint_hilt(_brush, _s)
	SideArmPainter.paint_fist(_brush, _s, SideRig.NEAR, false)


func _paint_sword() -> void:
	if not _s.is_bare and _s.v[SidePose.SHEATHED] <= 0.0 and not SideGearPainter.is_at_hip(_s):
		SideGearPainter.paint_sword(_brush, _s)


func _paint_near_arm(torso: PackedVector2Array) -> void:
	_paint_sword()
	if _s.v[SidePose.BOW] > 0.0:
		SideGearPainter.paint_string(_brush, _s)
	if _s.is_side and not _s.is_plain:
		_blend_shoulder(torso)
	SideArmPainter.paint(_brush, _s, _s.near, false)
	_brush.bare_areas.clear()
	if _s.v[SidePose.SHEATHED] <= 0.0:
		SideGearPainter.paint_hilt(_brush, _s)
	if _s.v[SidePose.DUO] > _DUO_GRIP:
		SideArmPainter.paint_fist(_brush, _s, _s.far, true)
	SideArmPainter.paint_fist(_brush, _s, _s.near, false)


# The shoulder is one with the body: a soft shade in place of ink, and the
# sleeve's line grows from nothing at the armpit.
func _blend_shoulder(torso: PackedVector2Array) -> void:
	const BARE_LENGTH: float = 8.5
	const GROWTH: float = 5.0
	var shoulder := _s.joint(SideRig.SH, _s.near)
	var elbow := _s.joint(SideRig.EL, _s.near)
	var place := Transform2D((elbow - shoulder).angle(), shoulder)
	var dark := _s.colors[SidePalette.COAT_DARK]
	var arm := SideBrush.limb(shoulder, elbow, 3.0, 2.2)
	canvas.push_clip(torso)
	for pass_width: Vector2 in [Vector2(5.4, 0.45), Vector2(3.4, 1.0)]:
		canvas.stroke_gradient(arm, true, pass_width.x, place * Vector2(-1.5, 0.0), place * Vector2(BARE_LENGTH + 5.0, 0.0), [0.0, 0.55, 1.0], [Color(dark, 0.0), Color(dark, 0.95 * pass_width.y), Color(dark, 0.0)])
	canvas.pop_clip(1)
	_brush.bare_areas = [torso, SideBrush.dot(_s.at[SideRig.NECK], 5.4)]
	_brush.bare_from = place * Vector2(BARE_LENGTH - GROWTH, 0.0)
	_brush.bare_to = place * Vector2(BARE_LENGTH, 0.0)


func _paint_full() -> void:
	var s := _s
	if s.is_front:
		_paint_nape()
		SideClothPainter.paint_hair(_brush, s)
		SideGearPainter.paint_scabbard_end(_brush, s)
	for side: int in [SideRig.FAR, SideRig.NEAR]:
		_paint_arm_behind(side)
	var skirt := PackedVector2Array()
	if s.has_tails:
		skirt = SideClothPainter.get_tail(s, SideStrands.TAIL_F if s.is_front else SideStrands.TAIL_B, 1.0).get_outline()
	SideClothPainter.paint_tail(_brush, s, SideStrands.TAIL_F if s.is_back else SideStrands.TAIL_B, 1.0)
	var hips := SideHipPainter.new(_brush, s, skirt)
	var torso := SideTorsoPainter.new(_brush, s)
	torso.paint(hips.yoke)
	SideClothPainter.paint_tail(_brush, s, SideStrands.TAIL_B if s.is_back else SideStrands.TAIL_F, 1.0 if s.is_back else -1.0)
	torso.paint_front()
	torso.paint_sash()
	_cast_on_body(torso.outline, skirt)
	if s.is_front:
		SideGearPainter.paint_front_hilt(_brush, s)
	elif not s.is_bare:
		_paint_scabbard_behind()
	for side: int in [SideRig.FAR, SideRig.NEAR]:
		if _is_ahead(side) and not _is_raised(side) and (s.is_front or side == SideRig.NEAR or s.is_bare):
			_brush.cast([SideBrush.limb(s.joint(SideRig.SH, side), s.joint(SideRig.EL, side), 2.9, 2.45)], SideArmPainter.get_fore_shapes(s, side), Vector2(1.8, 1.8), 1.0)
			_paint_fore(side)
	SideHeadPainter.paint(_brush, s)
	for side: int in [SideRig.FAR, SideRig.NEAR]:
		if _is_raised(side) and _is_ahead(side):
			_paint_fore(side)
	if s.is_back:
		SideClothPainter.paint_hair(_brush, s)


# Short hair at the nape, seen past the neck from the front.
func _paint_nape() -> void:
	if _s.is_short_haired:
		var neck := _s.at[SideRig.NECK]
		_brush.draw(SideBrush.limb(neck + Vector2(-4.6, -2.2), neck + Vector2(4.6, -2.2), 2.6, 2.6), _s.colors[SidePalette.HAIR])


# How far the hand is nearer to us than the elbow.
func _get_lead(side: int) -> float:
	return _s.get_lead(SideRig.EL, SideRig.HA, side)


func _is_ahead(side: int) -> bool:
	return _get_lead(side) > _FORE_AHEAD


# A hand held before the face is drawn over the head.
func _is_raised(side: int) -> bool:
	return _s.is_front and _s.joint(SideRig.HA, side).y < _s.at[SideRig.NECK].y + 4.0 and _s.v[SidePose.IN + side] > 0.0


func _paint_fore(side: int) -> void:
	SideArmPainter.paint(_brush, _s, side, false, SideArmPainter.Part.FORE)
	SideArmPainter.paint_fist(_brush, _s, side, false)


# Upper arms always lie behind the body's edge; a forearm comes before the
# body only when it bends towards us.
func _paint_arm_behind(side: int) -> void:
	var lead := _get_lead(side)
	if SideArmPainter.is_straight(_s, side) and lead <= _FORE_AHEAD:
		SideArmPainter.paint(_brush, _s, side, false)
		SideArmPainter.paint_fist(_brush, _s, side, false)
		return
	if lead < _FORE_BEHIND:
		_paint_fore(side)
	SideArmPainter.paint(_brush, _s, side, false, SideArmPainter.Part.UPPER)
	if lead >= _FORE_BEHIND and lead <= _FORE_AHEAD:
		_paint_fore(side)


# Hands held out before the body shade it, the further out the lower.
func _cast_on_body(torso: PackedVector2Array, skirt: PackedVector2Array) -> void:
	if _s.is_plain:
		return
	var body: Array[PackedVector2Array] = [torso]
	if not skirt.is_empty():
		body.append(skirt)
	for side: int in [SideRig.FAR, SideRig.NEAR]:
		var out := _s.depth[SideRig.WR + side] - _s.depth[SideRig.NECK]
		var held := 1.0 - _s.frame.grab if side == SideRig.FAR else 1.0
		_brush.cast(body, SideArmPainter.get_fore_shapes(_s, side), Vector2(3.4 + clampf(out * 0.3, 0.0, 3.6), 2.0 + clampf(out * 0.12, 0.0, 1.6)), clampf((out + 3.0) / 7.0, 0.0, 1.0) * 0.8 * held)
	if _s.is_front and not _s.is_bare:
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
	canvas.push_clip(PackedVector2Array([Vector2(left, from), Vector2(left + 80.0, from), Vector2(left + 80.0, from + 80.0), Vector2(left, from + 80.0)]))
	SideArmPainter.paint(_brush, _s, SideRig.FAR, false, SideArmPainter.Part.UPPER)
	canvas.pop_clip(1)
	if not _s.is_plain:
		# Hides the clip's soft edge.
		SideTorsoPainter.paint_sleeve_inside(_brush, _s, SideRig.FAR, PackedVector2Array([Vector2(left, from - 0.3), Vector2(left + 80.0, from - 0.3), Vector2(left + 80.0, from + 0.3), Vector2(left, from + 0.3)]))
