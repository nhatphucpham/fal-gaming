class_name SideScholarArm
extends RefCounted
## An arm of the scholar's clothes: a wide sleeve whose corner hangs from
## the wrist (SideCuff), or a narrow one with a leather bracer. The thin
## hand comes out of it; SideGrip draws the fist round a hilt.

enum Part { ALL, FORE }

const _TOP: float = 3.7
const _ELBOW: float = 3.9
const _TOP_SLIM: float = 3.8
const _ELBOW_SLIM: float = 3.25
const _WRIST_SLIM: float = 2.5
## Of a leading man: at the shoulder, the elbow and the wrist.
const LEAD_TOP: float = 4.0
const _LEAD_SLIM := Vector3(LEAD_TOP, 3.15, 2.25)
const _LEAD_SWELL := Vector2(0.35, 0.5)
## A sleeve that hangs with its mouth closer than this is a bell.
const _BELL: float = 6.5
## How broad the shade on a leading part's sleeve is.
const LEAD_SHADE := Vector2(2.1, 0.0)

var side: int
var shoulder: Vector2
var elbow: Vector2
var wrist: Vector2
var is_slim: bool
## All of the sleeve, for shadows.
var outline: PackedVector2Array
## The upper arm by itself, as front and back draw it.
var upper: PackedVector2Array

var _brush: SideBrush
var _s: SideSubject
var _is_far: bool
var _dim: float
var _coat: Color
var _dark: Color
var _along: Vector2
var _out: Vector2 ## Across the forearm, towards the hanging corner.
var _corner: Vector2
var _open: float ## How far the sleeve's mouth opens.
var _mouth: PackedVector2Array
var _is_bell: bool = false
var _top: float
var _elbow: float
var _slim: Vector3


## `part`: the whole arm in one hose, or only what is below the elbow.
func _init(brush: SideBrush, subject: SideSubject, arm_side: int, is_far: bool, part: Part = Part.ALL) -> void:
	_brush = brush
	_s = subject
	side = arm_side
	_is_far = is_far
	shoulder = _s.joint(SideRig.SH, side)
	elbow = _s.joint(SideRig.EL, side)
	wrist = _s.joint(SideRig.WR, side)
	var costume := _s.look.costume
	is_slim = _s.look.outfit == SideLook.Outfit.TUNIC if costume == null else not costume.has_wide_sleeves
	_dim = 1.0 if is_far else (clampf((_s.depth[SideRig.SH + side] - _s.depth[SideRig.WR + side]) / 40.0, 0.0, 0.7) if _s.is_full else 0.0)
	_coat = _s.colors[SidePalette.COAT].lerp(_s.colors[SidePalette.COAT_FAR], _dim)
	_dark = _s.colors[SidePalette.COAT_DARK].lerp(SideBrush.INK, _dim * 0.16)
	_along = (wrist - elbow).normalized() if wrist != elbow else Vector2.DOWN
	_top = LEAD_TOP if _s.is_lead else _TOP
	_elbow = 3.5 if _s.is_lead else _ELBOW
	_slim = _LEAD_SLIM if _s.is_lead else Vector3(_TOP_SLIM, _ELBOW_SLIM, _WRIST_SLIM)
	upper = SideBrush.limb(shoulder, elbow, _slim.x if is_slim else _top, _slim.y if is_slim else _elbow, 0.1)
	if is_slim:
		_shape_slim(part)
	else:
		_shape_wide(part)


func is_behind() -> bool:
	return (_s.depth[SideRig.HA + side] + _s.depth[SideRig.WR + side]) / 2.0 < _s.depth[SideRig.NECK] - 1.6


func _shape_slim(part: Part) -> void:
	if part == Part.ALL:
		outline = SideTube.make(shoulder, elbow, wrist, _slim, 1.0, _LEAD_SWELL if _s.is_lead else Vector2.ZERO)
	else:
		outline = SideBrush.limb(elbow, wrist, _slim.y, _slim.z, 0.35 if _s.is_lead else 0.2)


func _shape_wide(part: Part) -> void:
	var corner := _s.strands[SideStrands.CUFF_F + side][1] - wrist
	var across := _along.cross(corner)
	_out = _along.orthogonal() * (-1.0 if across > 0.0 else 1.0)
	_open = absf(across)
	if _s.is_full and _open < _BELL and _along.y > 0.0:
		_shape_bell()
		return
	_open = clampf(_open * 0.72, 3.0, 4.2 if _s.is_full else 7.0) if _s.is_lead else clampf(_open, 3.0, 11.0)
	var fall := clampf(corner.dot(_along), -5.0, 1.2)
	_corner = _at(wrist, fall, _open)
	var lip := _at(wrist, 0.4, -3.0)
	_mouth = ShapeCanvas.smooth(PackedVector2Array([lip, _at(wrist, 1.9, -1.0), _at(wrist, 1.9 + fall * 0.35, _open * 0.45), _corner]), 8)
	var from := elbow.lerp(wrist, 0.25)
	var bag := PackedVector2Array([_at(from, 0.0, -2.8), _at(from.lerp(wrist, 0.6), 0.0, -3.0)])
	bag.append_array(_mouth)
	bag.append_array(ShapeCanvas.smooth(PackedVector2Array([_corner, _at(elbow.lerp(wrist, 0.6), 0.0, 3.0 + (_open - 3.0) * 0.5), _at(from, 0.0, 2.8)]), 8).slice(1))
	var hose := SideTube.make(shoulder, elbow, elbow.lerp(wrist, 0.9), Vector3(_top, 3.4 if _s.is_lead else 3.7, 3.0), 0.5 if _s.is_lead else 0.0) if part == Part.ALL else SideBrush.limb(elbow, elbow.lerp(wrist, 0.9), _elbow, 3.0)
	var joined := SideBrush.join([hose, bag])
	outline = joined[0]


# Hanging straight, seen from front or back: a bell, the hand below it.
func _shape_bell() -> void:
	var half := 3.9 if _s.is_lead else 5.6
	var middle := 3.4 if _s.is_lead else 4.5
	_is_bell = true
	var length := elbow.distance_to(wrist) + 2.2
	var place := Transform2D(_along.angle(), elbow)
	_mouth = ShapeCanvas.smooth(place * PackedVector2Array([Vector2(length, half), Vector2(length + 1.0, 2.0), Vector2(length + 1.0, -2.0), Vector2(length, -half)]), 8)
	outline = ShapeCanvas.smooth(place * PackedVector2Array([Vector2(0.0, _elbow), Vector2(length * 0.55, middle), Vector2(length, half)]), 8)
	outline.append_array(_mouth)
	outline.append_array(ShapeCanvas.smooth(place * PackedVector2Array([Vector2(length, -half), Vector2(length * 0.55, -middle), Vector2(0.0, -_elbow)]), 8))


func _at(from: Vector2, ahead: float, out: float) -> Vector2:
	return from + _along * ahead + _out * out


## `has_upper`: from front and back, the upper arm is drawn with it.
func paint(has_upper: bool = false) -> void:
	var is_hand_last := _s.is_full and (is_on_hilt() or is_slim and not _shows_back_of_hand())
	if not is_hand_last:
		paint_hand()
	_brush.add(outline, _coat)
	if _s.is_lead:
		_paint_lead_sleeve(has_upper)
	elif _s.is_full:
		_brush.shade_area(SideSubject.form(elbow, wrist, _ELBOW_SLIM, _WRIST_SLIM if is_slim else 5.0, 0.1), _dark)
	else:
		_brush.shade_area(SideSubject.form(shoulder, elbow, _TOP, _ELBOW, 0.3), _dark)
	if has_upper and not _s.is_lead:
		_brush.add(upper, _coat)
		_brush.shade_area(SideSubject.form(shoulder, elbow, _TOP, _ELBOW, 0.3), _dark)
	_brush.flush()
	if not _s.is_plain:
		_brush.canvas.push_clip(outline)
		if is_slim:
			_paint_bracer()
		else:
			_paint_mouth()
		_paint_creases()
		_brush.canvas.pop_clip(1)
	if is_hand_last:
		paint_hand()


# One shade down the whole sleeve.
func _paint_lead_sleeve(has_upper: bool) -> void:
	if has_upper:
		_brush.add(upper, _coat)
	_brush.flush()
	shade_part(outline)
	if has_upper:
		shade_part(upper)


func _shows_back_of_hand() -> bool:
	return _s.is_back and _s.depth[SideRig.HA + side] < _s.depth[SideRig.EL + side]


# The line round the elbow goes where the forearm meets the upper arm.
func blend_elbow(half: float = 3.4) -> void:
	if wrist.distance_to(shoulder) > 12.0 and not _s.is_plain:
		_brush.fill(SideBrush.limb(shoulder.lerp(elbow, 0.55), elbow, half, 3.0 if is_slim else minf(half + 0.4, 3.8)), _coat)


## Of a piece of the sleeve, the shade the whole sleeve has there.
func shade_part(part: PackedVector2Array) -> void:
	if _s.is_plain:
		return
	_brush.canvas.push_clip(part)
	_brush.shade_edge(SideBrush.join([outline, upper])[0], _dark, LEAD_SHADE)
	_brush.canvas.pop_clip(1)


## The sleeve's one shade once upper arm and forearm are joined; none on the
## body, `torso`.
func shade_whole(torso: PackedVector2Array) -> void:
	if not _s.is_lead or _s.is_plain:
		return
	var slope := _s.get_shoulder_slope(side, _TOP)
	_brush.canvas.push_cut(torso)
	_brush.canvas.push_cut(slope)
	_brush.shade_edge(SideBrush.join([outline, upper])[0], _dark, LEAD_SHADE)
	_brush.canvas.pop_clip(2)
	_brush.canvas.push_clip(outline)
	if is_slim:
		_paint_bracer()
	else:
		_paint_mouth()
	_brush.canvas.pop_clip(1)
	if _s.is_full and (is_on_hilt() or is_slim and not _shows_back_of_hand()):
		paint_hand()


func _paint_mouth() -> void:
	if not _is_bell:
		var low := clampf((_open - 3.0) / 5.0, 0.0, 1.0)
		var from := elbow.lerp(wrist, 0.25)
		var shade := ShapeCanvas.smooth(PackedVector2Array([_corner.lerp(wrist, 0.1), _corner.lerp(elbow.lerp(wrist, 0.6), 0.42), from + _out * 1.6]), 8)
		shade.append_array([from + _out * 9.0, _corner + _out * 9.0])
		if low > 0.05:
			_brush.fill(shade, Color(_dark, 0.85 * low))
	_brush.trim(_mouth, _s.colors[SidePalette.TRIM], 3.6 if _s.is_lead else 5.0)
	_brush.trim(SideBrush.shifted(_mouth, -_along * (2.5 if _s.is_lead else 1.5)), _s.colors[SidePalette.TRIM_LIGHT], 0.6)


# Cloth creases inside a bent elbow.
func _paint_creases() -> void:
	const BENT: float = 0.45
	var bend := (elbow - shoulder).angle_to(wrist - elbow)
	if not _s.is_lead or absf(bend) < BENT:
		return
	var inside := ((shoulder - elbow).normalized() + (wrist - elbow).normalized()).normalized()
	var from := elbow + inside * 3.0
	for way: Vector2 in [(shoulder - elbow).normalized(), (wrist - elbow).normalized()]:
		_brush.trim(SideBrush.curve(PackedVector2Array([from, from.lerp(elbow, 0.45) + way * 1.6, elbow + way * 3.4 - inside * 0.6])), _dark, 0.7)


func _paint_bracer() -> void:
	if _s.look.costume != null and not _s.look.costume.has_bracers:
		_paint_plain_cuff()
		return
	var top := elbow.lerp(wrist, 0.4)
	var end := wrist + _along * 4.0
	var out := _along.orthogonal() * 5.0
	_brush.fill(PackedVector2Array([top + out, end + out, end - out, top - out]), _s.colors[SidePalette.GUARD].lerp(SideBrush.INK, _dim * 0.25))
	for band: Vector2 in [Vector2(0.42, 0.9), Vector2(0.94, 0.9)]:
		_brush.trim(SideBrush.across(elbow.lerp(wrist, band.x), elbow, wrist, 5.0), _s.colors[SidePalette.TRIM_LIGHT], band.y)
	for band: float in [0.6, 0.76]:
		_brush.trim(SideBrush.across(elbow.lerp(wrist, band), elbow, wrist, 5.0), SideBrush.INK, 0.5)


# The end of a costume's narrow sleeve, or the skin below a short one.
func _paint_plain_cuff() -> void:
	var out := _along.orthogonal() * 5.0
	var end := wrist + _along * 4.0
	if _s.look.costume.has_short_sleeves:
		var top := elbow.lerp(wrist, 0.24)
		_brush.fill(PackedVector2Array([top + out, end + out, end - out, top - out]), _s.colors[SidePalette.SKIN].lerp(_s.colors[SidePalette.SKIN_FAR], _dim))
		_brush.trim(PackedVector2Array([top + out, top - out]), SideBrush.INK, 0.9)
		return
	_brush.trim(SideBrush.across(elbow.lerp(wrist, 0.94), elbow, wrist, 5.0), _s.colors[SidePalette.GOLD], 1.6)


## Its fist is round a hilt, drawn or put away.
func is_on_hilt() -> bool:
	return SideGrip.holds(_s, side) or side == SideRig.NEAR and SideGrip.rests(_s)


## A thin hand: open or a fist; closed while the other hand has a sword, on
## the scabbard or at the hip, never a finger stretched. A hand on a
## hilt is SideGrip's; seen from the side the dress draws it later, over the
## sleeve.
func paint_hand() -> void:
	if SidePropHand.is_mine(_s, side):
		return
	if is_on_hilt():
		if _s.is_full:
			SideGrip.paint_fist(_brush, _s, side)
		return
	var palm := _s.joint(SideRig.HA, side)
	var skin := _s.colors[SidePalette.SKIN].lerp(_s.colors[SidePalette.SKIN_FAR], _dim)
	var is_beside_sword := side == SideRig.FAR and _s.v[SidePose.SHEATHED] <= 0.0 and _s.has_scabbard and _s.v[SidePose.DUO] < 0.4
	var is_open := _s.v[SidePose.OPEN + side] > 0.35 and not is_beside_sword
	if _s.is_lead and is_open:
		SideFineHand.paint(_brush, _s, side, skin)
		return
	if _s.is_lead:
		SideFineHand.paint_closed(_brush, _s, side, skin)
		return
	var along := (palm - wrist).normalized()
	var turn := _s.frame.face
	if _s.is_full:
		turn = -(signf(_s.at[SideRig.NECK].x - shoulder.x) if _s.at[SideRig.NECK].x != shoulder.x else 1.0) * (1.0 if palm.y >= wrist.y else -1.0)
	var place := Transform2D(along, Vector2(along.y, -along.x) * turn, palm)
	var base := SideBrush.limb(wrist, palm, 1.75, 2.05)
	if is_open:
		_brush.add(SideBrush.limb(place * Vector2(-0.4, 0.7), place * Vector2(1.6, 2.7), 0.95, 0.75), skin)
		_brush.add(base, skin)
		_brush.add(SideBrush.limb(palm, _s.joint(SideRig.FI, side), 2.0, 1.15, 0.1), skin)
		_brush.flush()
	else:
		_brush.add(base, skin)
		_brush.add(SideBrush.limb(palm, place * Vector2(1.5, -0.2), 2.1, 2.0), skin)
		_brush.flush()
		_brush.trim(SideBrush.curve(place * PackedVector2Array([Vector2(0.4, 1.7), Vector2(1.6, 0.9), Vector2(1.6, -0.5)])), SideBrush.INK, 0.6)
