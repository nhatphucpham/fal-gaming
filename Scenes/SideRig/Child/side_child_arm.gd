class_name SideChildArm
extends RefCounted
## One arm of a child: a wide short sleeve to past the elbow, a plump bare
## forearm and a small open hand or fist.

const _SHOULDER: float = 2.3
const _ELBOW: float = 2.1
const _CUFF: float = 2.9
## Where the sleeve ends between elbow and wrist.
const _SLEEVE: float = 0.42
## A hand this far behind its shoulder's plane goes behind the body.
const _BEHIND: float = -1.2
const _SHADE := Color(0.227, 0.078, 0.22)

var _brush: SideBrush
var _s: SideSubject
var _side: int
var _is_far: bool
var _shoulder: Vector2
var _elbow: Vector2
var _wrist: Vector2
var _hand: Vector2
var _fingers: Vector2
## Seen from front or back: how far away the wrist is, 0..1.
var _dim: float = 0.0


func _init(brush: SideBrush, subject: SideSubject, side: int, is_far: bool) -> void:
	_brush = brush
	_s = subject
	_side = side
	_is_far = is_far
	_shoulder = _s.joint(SideRig.SH, side)
	_elbow = _s.joint(SideRig.EL, side)
	_wrist = _s.joint(SideRig.WR, side)
	_hand = _s.joint(SideRig.HA, side)
	_fingers = _s.joint(SideRig.FI, side)
	if _s.is_full:
		_dim = clampf((_s.depth[SideRig.SH + side] - _s.depth[SideRig.WR + side]) / 16.0, 0.0, 0.8)


func is_behind() -> bool:
	return (_s.depth[SideRig.HA + _side] + _s.depth[SideRig.WR + _side]) / 2.0 < _BEHIND


## Seen from the side, all of it; over `torso` the shoulder has no line,
## only a soft shade. Without `torso` it is inked all round.
func paint_side(torso: PackedVector2Array, is_forearm_only: bool = false) -> void:
	const CUT: int = 16
	var coat := _s.colors[SidePalette.COAT_FAR if _is_far else SidePalette.COAT]
	var dark := _s.colors[SidePalette.COAT_DARK]
	if _is_far:
		dark = dark.lerp(SidePalette.INK, 0.18)
	var way := SideChildTube.bend(_shoulder, _elbow, _wrist, 0.5, 1.0)
	var from := 10 if is_forearm_only else 0
	var sleeve := SideChildTube.new(way.slice(from, CUT + 1), func(t: float) -> float:
		var along := (from + t * (CUT - from)) / CUT
		return 2.35 - 0.25 * sin(PI * minf(1.0, along * 1.4)) + 0.4 * along * along)
	_paint_bare(SideChildTube.new(way.slice(CUT - 2), func(t: float) -> float: return 1.85 - 0.25 * t))
	var outline := sleeve.get_outline()
	var cap := SideBrush.dot(_shoulder, 2.35)
	if not torso.is_empty() and not _s.is_plain:
		_brush.canvas.push_clip(torso)
		for width: float in [5.2, 4.2, 3.2, 2.4]:
			_brush.trim(outline + PackedVector2Array([outline[0]]), Color(_SHADE, 0.065), width)
		_brush.canvas.pop_clip(1)
		_brush.bare_areas = [torso]
		_brush.bare_from = _shoulder.lerp(_elbow, 0.35)
		_brush.bare_to = _shoulder.lerp(_elbow, 0.95)
	if not is_forearm_only:
		_brush.add(cap, coat)
	_brush.add(outline, coat)
	_brush.shade_area(sleeve.get_fold(0.0 if is_forearm_only else 0.08), dark)
	_brush.flush(SideChildDress.LINE)
	_brush.bare_areas = []
	_brush.trim(sleeve.get_end_line(2.1), _s.colors[SidePalette.GOLD], 1.3)


func _paint_bare(forearm: SideChildTube) -> void:
	var skin := _s.colors[SidePalette.SKIN_FAR if _is_far else SidePalette.SKIN]
	_brush.add(forearm.get_outline(), skin)
	_brush.shade_area(forearm.get_fold(0.0), _s.colors[SidePalette.SKIN_DARK])
	_add_hand(skin, _s.frame.face)
	_brush.flush(SideChildDress.LINE)


func _add_hand(skin: Color, thumb_side: float) -> void:
	if SidePropHand.is_mine(_s, _side):
		return
	if _s.v[SidePose.OPEN + _side] < 0.5:
		_brush.add(SideBrush.limb(_wrist, _hand, 1.5, 1.85), skin)
		return
	var thumb := _hand + Vector2.from_angle((_fingers - _wrist).angle() - 1.1 * thumb_side) * 2.4
	_brush.add(SideBrush.limb(_wrist, _hand, 1.5, 1.6), skin)
	_brush.add(SideBrush.limb(_hand, _fingers, 1.7, 1.25, 0.2), skin)
	_brush.add(SideBrush.limb(_hand, thumb, 1.1, 0.8), skin)


## Seen from front or back: forearm, hand and cuff.
func paint_fore() -> void:
	var skin := _s.colors[SidePalette.SKIN].lerp(_s.colors[SidePalette.SKIN_FAR], _dim)
	_brush.add(SideBrush.limb(_elbow, _wrist, 1.9, 1.6, 0.3), skin)
	_brush.shade_area(SideSubject.form(_elbow, _wrist, 1.9, 1.6), _s.colors[SidePalette.SKIN_DARK])
	_add_hand(skin, signf(_s.at[SideRig.NECK].x - _shoulder.x) * (1.0 if _fingers.y > _wrist.y else -1.0))
	_brush.flush(SideChildDress.LINE)
	_brush.add(_get_cuff(), _s.colors[SidePalette.COAT].lerp(_s.colors[SidePalette.COAT_FAR], _dim))
	_brush.shade_area(_get_shade(true), _get_dark())
	_brush.flush(SideChildDress.LINE)
	var end := _elbow.lerp(_wrist, _SLEEVE)
	if end.distance_to(_elbow) > 0.8:
		_brush.trim(SideBrush.across(end + (end - _elbow).normalized() * 2.2, _elbow, end, 2.2), _s.colors[SidePalette.GOLD], 1.3)


## Its line, before the body is painted: upper arm, elbow and body are one
## piece with a line only around the outside.
func ink_upper() -> void:
	if is_behind():
		_brush.canvas.push_cut(_get_cuff())
	_brush.ink(_get_upper(), SideChildDress.LINE)
	if is_behind():
		_brush.canvas.pop_clip(1)


## The upper sleeve, darker where the body keeps the light away.
func fill_upper(torso: PackedVector2Array) -> void:
	var upper := _get_upper()
	_fill_sleeve(upper)
	if _s.is_plain:
		return
	var closed := torso + PackedVector2Array([torso[0]])
	_brush.canvas.push_clip(upper)
	for width: float in [3.4, 2.2, 1.1]:
		_brush.canvas.stroke_gradient(closed, false, width, _shoulder, _elbow, [0.25, 0.7], [Color(_SHADE, 0.0), Color(_SHADE, 0.17)])
	_brush.canvas.pop_clip(1)
	if is_behind():
		_shade_bent_elbow(upper)


## Wipes the line of the cuff off the elbow, once the forearm lies over it.
func fill_elbow() -> void:
	if _wrist.distance_to(_shoulder) > 7.0:
		_fill_sleeve(SideBrush.limb(_shoulder.lerp(_elbow, 0.5), _elbow, _ELBOW, 2.0))


# A soft shade in place of a line where a forearm folds behind.
func _shade_bent_elbow(upper: PackedVector2Array) -> void:
	var way := (_elbow - _shoulder).normalized()
	_brush.canvas.push_clip(_get_cuff())
	_brush.canvas.push_cut(upper)
	for ahead: float in [0.5, 1.1, 1.7]:
		_brush.fill(SideBrush.dot(_elbow + way * ahead, _SHOULDER), Color(_SHADE, 0.09))
	_brush.canvas.pop_clip(2)


# At the shoulder it has the body's colour, darker towards the elbow.
func _fill_sleeve(area: PackedVector2Array) -> void:
	var coat := _s.colors[SidePalette.COAT]
	_brush.fill_faded(area, _shoulder, _elbow, coat, coat.lerp(_s.colors[SidePalette.COAT_FAR], _dim))
	if _s.is_plain:
		return
	_brush.canvas.push_clip(area)
	_brush.fill(_get_shade(false), _s.colors[SidePalette.COAT_DARK])
	_brush.canvas.pop_clip(1)


func _get_dark() -> Color:
	return _s.colors[SidePalette.COAT_DARK].lerp(SidePalette.INK, _dim * 0.18)


func _get_upper() -> PackedVector2Array:
	return SideBrush.limb(_shoulder, _elbow, _SHOULDER, _ELBOW, 0.15)


func _get_cuff() -> PackedVector2Array:
	return SideBrush.limb(_elbow, _elbow.lerp(_wrist, _SLEEVE), _ELBOW, _CUFF)


# One strip from under the shoulder to the cuff; on an arm bent back, each
# bone has its own.
func _get_shade(is_cuff: bool) -> PackedVector2Array:
	var upper := _elbow - _shoulder
	var fore := _wrist - _elbow
	if upper.dot(fore) > 0.35 * upper.length() * fore.length() and fore.length() > 3.0:
		return SideChildTube.new(SideChildTube.bend(_shoulder, _elbow, _wrist, 0.5, 0.5), func(t: float) -> float: return 2.2 + 0.6 * t * t).get_fold(0.22)
	if is_cuff:
		return SideSubject.form(_elbow, _elbow.lerp(_wrist, _SLEEVE), _ELBOW, _CUFF)
	return SideSubject.form(_shoulder, _elbow, _SHOULDER, _ELBOW, 0.3)
