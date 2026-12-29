class_name SideElderArm
extends RefCounted
## One arm: a sleeve that widens to the cuff, a thin wrist and hand. From the
## side sleeve and shoulder are one curved tube that grows out of the coat
## without a line; from front and back the forearm lies before the body or
## behind it.

const _CUFF: float = 0.74
## An arm without a sleeve is drawn as one of skin that ends at the wrist.
const _BARE_CUFF: float = 0.96
const _DUSK := SidePalette.CAST

var side: int
var shoulder: Vector2
var elbow: Vector2
var wrist: Vector2
var hand: Vector2
var finger: Vector2
## The sleeve: from the side in one, else its two parts.
var sleeve: PackedVector2Array
var upper: PackedVector2Array
var fore: PackedVector2Array

var _brush: SideBrush
var _s: SideSubject
var _body: SideElderBody
var _cuff: Vector2
## Half the sleeve at shoulder, elbow and cuff.
var _width: Vector3
## 0 lit, 1 the far arm's colours.
var _dim: float


func _init(brush: SideBrush, subject: SideSubject, body: SideElderBody, of_side: int, is_far: bool) -> void:
	_brush = brush
	_s = subject
	_body = body
	side = of_side
	shoulder = subject.joint(SideRig.SH, side)
	elbow = subject.joint(SideRig.EL, side)
	wrist = subject.joint(SideRig.WR, side)
	hand = subject.joint(SideRig.HA, side)
	finger = subject.joint(SideRig.FI, side)
	_cuff = elbow.lerp(wrist, _BARE_CUFF if subject.has_bare_chest else _CUFF)
	_width = Vector3(body.sleeve.x * 0.92, body.wrist.x + 0.5, body.wrist.y + 0.1) if subject.has_bare_chest else body.sleeve
	var width := _width
	fore = SideBrush.limb(elbow, _cuff, width.y, width.z)
	upper = SideBrush.limb(shoulder, elbow, width.x, width.y, 0.1)
	if subject.is_full:
		_dim = clampf(-subject.get_lead(SideRig.SH, SideRig.WR, side) / 22.0, 0.0, 0.8)
	else:
		_dim = 1.0 if is_far else 0.0
		sleeve = SideMuscle.hose(shoulder, elbow, _cuff, [Vector2(0.0, width.x), Vector2(0.5, width.y), Vector2(1.0, width.z)])


## A rounded limb: its lower back edge, `width` wide, stays in the shade.
static func paint_round(brush: SideBrush, shape: PackedVector2Array, color: Color, dark: Color, width: float) -> void:
	if brush.is_plain:
		brush.fill(shape, color)
		return
	brush.fill(shape, dark)
	brush.canvas.push_clip(shape)
	brush.fill(SideBrush.shifted(shape, Vector2(width, -width * 0.35)), color)
	brush.canvas.pop_clip(1)


## Hand and forearm are behind the shoulder, seen from front or back.
func is_behind() -> bool:
	const BACK: float = -2.0
	return (_s.depth[SideRig.HA + side] + _s.depth[SideRig.WR + side]) / 2.0 < BACK


## The far arm from the side.
func paint_far() -> void:
	_paint_hand()
	_brush.ink(sleeve, SideBrush.LINE * 2.0)
	paint_round(_brush, sleeve, _coat(), _coat_dark(), _width.x * 0.6)
	_paint_trim()


## The near arm from the side, lying on `torso`.
func paint_near(torso: PackedVector2Array) -> void:
	_paint_hand()
	var canvas := _brush.canvas
	var width := _width.x * 0.6
	if _brush.is_plain:
		_brush.fill(sleeve, _coat())
		return
	canvas.push_clip(torso)
	canvas.stroke_gradient(sleeve, true, 6.0, shoulder, elbow, [0.0, 0.4], [Color(_DUSK, 0.0), Color(_DUSK, 0.2)])
	canvas.pop_clip(1)
	_brush.bare_areas = [torso]
	_brush.bare_from = shoulder.lerp(elbow, 0.45)
	_brush.bare_to = elbow
	_brush.ink(sleeve, SideBrush.LINE * 2.0)
	_brush.bare_areas = []
	canvas.push_cut(torso)
	paint_round(_brush, sleeve, _coat(), _coat_dark(), width)
	canvas.pop_clip(1)
	# On the body cloth runs into cloth.
	canvas.push_clip(sleeve)
	canvas.fill_gradient(sleeve, shoulder, elbow, [0.2, 0.6], [Color(_coat_dark(), 0.0), _coat_dark()])
	canvas.fill_gradient(SideBrush.shifted(sleeve, Vector2(width, -width * 0.35)), shoulder, elbow, [0.0, 0.18], [Color(_coat(), 0.0), _coat()])
	canvas.pop_clip(1)
	_paint_trim()


## Forearm and hand alone, on top of whatever is there.
func paint_fore() -> void:
	_paint_hand()
	_brush.add(fore, _coat())
	_brush.shade_area(SideSubject.form(elbow, _cuff, _width.y, _width.z), _coat_dark())
	_brush.flush()
	_paint_trim()


## Takes away the forearm's line across the elbow.
func paint_elbow() -> void:
	const SHORTEST: float = 10.0
	if wrist.distance_to(shoulder) < SHORTEST or _brush.is_plain:
		return
	var from := shoulder.lerp(elbow, 0.5)
	var patch := SideBrush.limb(from, elbow, _width.x + 0.1, _width.x - 0.1)
	_paint_faded(patch)
	_shade_upper(patch)


## Upper arm of front and back views: the colour of the body at the
## shoulder, `torso` shades it where they meet.
func paint_upper(torso: PackedVector2Array) -> void:
	_paint_faded(upper)
	if _brush.is_plain:
		return
	_shade_upper(upper)
	_brush.canvas.push_clip(upper)
	_brush.canvas.stroke_gradient(torso, true, 4.0, shoulder, elbow, [0.25, 0.7], [Color(_DUSK, 0.0), Color(_DUSK, 0.24)])
	_brush.canvas.pop_clip(1)


func _paint_faded(shape: PackedVector2Array) -> void:
	_brush.canvas.fill_gradient(shape, shoulder, elbow, [0.3, 1.0], [_s.colors[SidePalette.COAT], _coat()])


func _shade_upper(shape: PackedVector2Array) -> void:
	_brush.canvas.push_clip(shape)
	_brush.fill(SideSubject.form(shoulder, elbow, _width.x, _width.y, 0.3), _s.colors[SidePalette.COAT_DARK])
	_brush.canvas.pop_clip(1)


func _coat() -> Color:
	return _s.colors[SidePalette.COAT].lerp(_s.colors[SidePalette.COAT_FAR], _dim)


func _coat_dark() -> Color:
	return _s.colors[SidePalette.COAT_DARK].lerp(SidePalette.INK, _dim * 0.18)


# On a hilt the fingers close round it, as SideGrip draws them.
func _is_on_hilt() -> bool:
	if _s.is_full and not _s.has_light:
		return false
	return SideGrip.holds(_s, side) or side == SideRig.NEAR and SideGrip.rests(_s)


func _paint_hand() -> void:
	var skin := _s.colors[SidePalette.SKIN].lerp(_s.colors[SidePalette.SKIN_FAR], _dim)
	var size := _body.hand
	var thin := _body.wrist
	var is_open := _s.v[SidePose.OPEN + side] > 0.5
	_brush.add(SideBrush.limb(elbow, wrist, thin.x, thin.y), skin)
	_brush.shade_area(SideSubject.form(elbow, wrist, thin.x, thin.y), _s.colors[SidePalette.SKIN_DARK])
	if SidePropHand.is_mine(_s, side):
		_brush.flush()
		return
	if _is_on_hilt():
		_brush.flush()
		SideGrip.paint_fist(_brush, _s, side)
		return
	_brush.add(SideBrush.limb(hand, finger, size * 0.95, size * 0.62, 0.15) if is_open else SideBrush.limb(wrist, hand, thin.y, size * 1.08), skin)
	_brush.flush()
	if _brush.is_plain:
		return
	if is_open:
		_paint_thumb(skin)
		return
	var along := (hand - wrist).normalized()
	for row: float in [-0.75, 0.75]:
		var knuckle := hand + along.orthogonal() * row
		_brush.trim(PackedVector2Array([knuckle + along * 0.3, knuckle + along * 1.9]), _s.colors[SidePalette.SKIN_DARK], 0.6)


func _paint_thumb(skin: Color) -> void:
	var turn := (finger - wrist).angle()
	var way := _s.frame.face
	if _s.is_full:
		way = signf(_s.at[SideRig.NECK].x - shoulder.x) * (1.0 if finger.y > wrist.y else -1.0)
	var tip := hand + Vector2.from_angle(turn - way) * 2.7
	_brush.draw(SideBrush.limb(hand, tip, 1.1, 0.8), skin)
	_brush.fill(SideBrush.limb(hand, finger, _body.hand * 0.95, _body.hand * 0.62, 0.15), skin)
	_brush.fill(SideBrush.limb(wrist, hand, _body.wrist.y, _body.hand * 0.9), skin)


# The light band along the cuff.
func _paint_trim() -> void:
	const SHORTEST: float = 1.0
	if _s.has_bare_chest:
		_brush.fill(SideBrush.limb(elbow.lerp(wrist, 0.6), hand, _width.z - 0.3, _width.z - 0.3), _coat())
		return
	if _cuff.distance_to(elbow) < SHORTEST:
		return
	var width := _width.z
	var along := (_cuff - elbow).normalized()
	# From the side the sleeve ends flat, else it is as round as a limb.
	var at := _cuff + along * (width - 1.0 if sleeve.is_empty() else -0.75)
	var out := along.orthogonal() * (width + 1.0)
	_brush.canvas.push_clip(fore if sleeve.is_empty() else sleeve)
	_brush.trim(PackedVector2Array([at - out, at + out]), _s.colors[SidePalette.GOLD].lerp(_s.colors[SidePalette.COAT_FAR], _dim * 0.4), 1.5)
	_brush.canvas.pop_clip(1)
