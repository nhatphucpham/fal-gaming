class_name SideStoutArm
extends RefCounted
## A plump arm in a wide sleeve and a chubby hand. From the side sleeve and
## elbow are one curved tube that grows out of the body without a line at
## the shoulder; from front and back the upper arm is the body's
## (SideStoutDress inks them together) and the forearm a piece of its own.

const UPPER := Vector2(5.3, 4.7)
## Fingers open further than this are drawn as an easy hand.
const _OPEN: float = 0.25
## How much of the forearm a sleeve covers.
const _SLEEVES: Dictionary[SideLook.Outfit, float] = {
	SideLook.Outfit.APRON: 0.4, SideLook.Outfit.PLAIN_COAT: 0.62, SideLook.Outfit.SILK: 0.86, SideLook.Outfit.KASAYA: 0.7,
}
## A hand this much nearer than the neck, or a wrist than its shoulder, is
## before the body.
const _HAND_AHEAD: float = 7.0
const _WRIST_AHEAD: float = 5.0

var side: int
var shoulder: Vector2
var elbow: Vector2
var wrist: Vector2
var hand: Vector2

var _brush: SideBrush
var _s: SideSubject
var _tones: SideStoutTones
var _is_far: bool
var _dim: float ## 0..1, how far the arm reaches away from us.
var _sleeve_end: Vector2
var _cuff: float


func _init(brush: SideBrush, subject: SideSubject, tones: SideStoutTones, of_side: int, is_far: bool) -> void:
	_brush = brush
	_s = subject
	_tones = tones
	side = of_side
	_is_far = is_far and not subject.is_plain
	shoulder = _s.joint(SideRig.SH, side)
	elbow = _s.joint(SideRig.EL, side)
	wrist = _s.joint(SideRig.WR, side)
	hand = _s.joint(SideRig.HA, side)
	var covered: float = _SLEEVES.get(_s.look.outfit, 0.62)
	_sleeve_end = elbow.lerp(wrist, covered)
	_cuff = 4.9 + covered * 0.7
	if _s.has_bare_chest:
		_sleeve_end = elbow.lerp(wrist, 0.94)
		_cuff = 3.1
	_dim = 1.0 if _is_far else (0.0 if _s.is_side else clampf(-_s.get_lead(SideRig.SH, SideRig.WR, side) / 24.0, 0.0, 0.7))


## Before the body, seen from front or back.
func is_ahead() -> bool:
	return _s.depth[SideRig.HA + side] - _s.depth[SideRig.NECK] > _HAND_AHEAD or _s.get_lead(SideRig.SH, SideRig.WR, side) > _WRIST_AHEAD


func get_upper() -> PackedVector2Array:
	return SideBrush.limb(shoulder, elbow, UPPER.x, UPPER.y, 0.3)


## What throws a shadow on the body.
func get_shadow() -> Array[PackedVector2Array]:
	return [get_cuff(), SideBrush.limb(elbow, hand, 4.0, 3.0)]


func _get_skin() -> Color:
	return _tones.get_mix(SidePalette.SKIN, SidePalette.SKIN_FAR, _dim)


func _get_coat() -> Color:
	return _tones.coat.lerp(_tones.coat_dark, _dim * 0.6)


## The sleeve from the elbow down.
func get_cuff() -> PackedVector2Array:
	return SideBrush.limb(elbow, _sleeve_end, UPPER.y, _cuff)


func _paint_skin() -> void:
	_brush.add(SideBrush.limb(elbow, wrist, 4.2, 2.9, 0.4), _get_skin())
	_brush.shade_area(SideSubject.form(elbow, wrist, 4.2, 2.9), _s.colors[SidePalette.SKIN_DARK])
	_brush.flush()


# ---- Seen from the side ----

## The arm away from us, with its hand unless that is painted later.
func paint_far(has_hand: bool = true) -> void:
	_paint_skin()
	if has_hand:
		paint_hand()
	var sleeve := _get_sleeve()
	_brush.draw(sleeve, _get_coat())
	_shade_round(sleeve, _get_coat(), SideStoutTones.deepen(_tones.coat_dark, 0.15))
	_trim_cuff(sleeve)


## The near arm over `body`: its line grows from nothing at the armpit and
## a soft shade stands in for it on the body.
func paint_near(body: PackedVector2Array) -> void:
	_paint_skin()
	var sleeve := _get_sleeve()
	if _s.is_plain:
		_brush.fill(sleeve, _tones.coat)
		return
	_blend_shoulder(body)
	_brush.ink(sleeve, SideBrush.LINE * 2.0)
	_brush.bare_areas.clear()
	_brush.fill(sleeve, _tones.coat)
	var inner := SideBrush.shifted(sleeve, Vector2(1.9, -1.3))
	_brush.canvas.push_clip(sleeve)
	_brush.canvas.push_cut(inner)
	_brush.fill_faded(sleeve, shoulder, shoulder.lerp(elbow, 0.9), Color(_tones.coat_dark, 0.0), _tones.coat_dark)
	_brush.canvas.pop_clip(2)
	_trim_cuff(sleeve)


func _blend_shoulder(body: PackedVector2Array) -> void:
	const BARE: float = 11.5
	const GROWTH: float = 7.0
	var place := Transform2D((elbow - shoulder).angle(), shoulder)
	var edge := SideBrush.limb(shoulder, elbow, UPPER.x - 0.3, UPPER.y - 0.3)
	_brush.canvas.push_clip(body)
	for layer: Vector2 in [Vector2(5.4, 0.35), Vector2(3.2, 0.75)]:
		_brush.canvas.stroke_gradient(edge, true, layer.x, place * Vector2(-1.0, 0.0), place * Vector2(BARE + 6.0, 0.0), [0.0, 0.6, 1.0],
			[Color(_tones.coat_dark, 0.0), Color(_tones.coat_dark, layer.y), Color(_tones.coat_dark, 0.0)])
	_brush.canvas.pop_clip(1)
	# Turned away from the side, the arm stands out from the body and has a
	# line from the shoulder on.
	var share := 1.0 - minf(1.0, absf(_s.frame.sine) * 1.5)
	_brush.bare_areas = [body]
	if share > 0.8:
		_brush.bare_areas.append(SideBrush.dot(shoulder, UPPER.x + 2.0))
	_brush.bare_from = place * Vector2((BARE - GROWTH) * share, 0.0)
	_brush.bare_to = place * Vector2(BARE * share, 0.0)


func _get_sleeve() -> PackedVector2Array:
	var start := shoulder.lerp(elbow, 0.16)
	var end := _sleeve_end + (wrist - elbow).normalized() * _cuff * 0.6
	var widths: Array[Vector2] = [Vector2(0.0, 5.0), Vector2(0.5, 4.8), Vector2(1.0, _cuff)]
	return SideBrush.join([SideMuscle.hose(start, elbow, end, widths), SideBrush.dot(start, 5.0)])[0]


# Darker along the whole edge away from the light, as round things are.
func _shade_round(area: PackedVector2Array, color: Color, dark: Color) -> void:
	if _s.is_plain:
		return
	_brush.canvas.push_clip(area)
	_brush.fill(area, dark)
	_brush.fill(SideBrush.shifted(area, Vector2(1.9, -1.3)), color)
	_brush.canvas.pop_clip(1)


# The border of the sleeve's mouth.
func _trim_cuff(area: PackedVector2Array) -> void:
	if _s.has_bare_chest:
		_brush.fill(SideBrush.limb(elbow.lerp(wrist, 0.6), hand, 2.8, 2.8), _get_coat())
		return
	if _s.is_plain or elbow.distance_to(wrist) < 1.0:
		return
	var along := (wrist - elbow).normalized()
	var end := _sleeve_end + along * (_cuff * 0.6 - 1.4)
	var across := along.orthogonal() * (_cuff + 1.0)
	_brush.canvas.push_clip(area)
	_brush.trim(PackedVector2Array([end + across, end - across]), _tones.trim.lerp(_s.colors[SidePalette.GOLD_SHADE], _dim), 1.7)
	_brush.canvas.pop_clip(1)


# ---- From front and back ----

## From the elbow down. `with_elbow`: the sleeve goes on up the arm without
## a line, over the body's own upper arm.
func paint_fore(with_elbow: bool) -> void:
	var is_towards_us := _s.get_lead(SideRig.EL, SideRig.WR, side) > _WRIST_AHEAD
	var cuff := get_cuff()
	_paint_skin()
	if not is_towards_us:
		paint_hand()
	_brush.add(cuff, _get_coat())
	_brush.shade_area(SideSubject.form(elbow, _sleeve_end, UPPER.y, _cuff), SideStoutTones.deepen(_tones.coat_dark, _dim * 0.15))
	_brush.flush()
	if with_elbow:
		var bend := SideBrush.limb(shoulder.lerp(elbow, 0.5), elbow, 4.95, UPPER.y)
		_brush.fill(bend, _tones.coat)
		if not _s.is_plain:
			_brush.canvas.push_clip(bend)
			_brush.fill(SideSubject.form(shoulder, elbow, UPPER.x, UPPER.y, 0.3), _tones.coat_dark)
			_brush.canvas.pop_clip(1)
	_trim_cuff(cuff)
	if is_towards_us:
		paint_hand()


# ---- The hand ----

func paint_hand() -> void:
	if SidePropHand.is_mine(_s, side):
		return
	if SideGrip.holds(_s, side) or side == SideRig.NEAR and SideGrip.rests(_s):
		SideGrip.paint_fist(_brush, _s, side)
	elif _s.v[SidePose.OPEN + side] > _OPEN:
		_paint_easy_hand()
	else:
		_paint_fist()


func _paint_easy_hand() -> void:
	var skin := _get_skin()
	var tips := hand.lerp(_s.joint(SideRig.FI, side), _s.v[SidePose.OPEN + side])
	var way := _s.frame.face
	if _s.is_full:
		way = signf(_s.at[SideRig.NECK].x - shoulder.x) * (1.0 if tips.y > wrist.y else -1.0)
	var thumb := hand + (tips - wrist).normalized().rotated(-1.05 * way) * 3.7
	_brush.add(SideBrush.limb(hand, tips, 3.3, 2.3, 0.3), skin)
	_brush.add(SideBrush.limb(hand, thumb, 1.8, 1.4), skin)
	_brush.flush()
	_brush.fill(SideBrush.limb(wrist, hand, 2.8, 3.0), skin)


func _paint_fist() -> void:
	_brush.draw(SideBrush.limb(wrist, hand, 3.0, 3.7), _get_skin())
	var place := Transform2D((hand - wrist).angle(), hand)
	for knuckle: float in [-1.4, 0.2, 1.7]:
		_brush.trim(place * PackedVector2Array([Vector2(1.4, knuckle), Vector2(3.0, knuckle)]), _s.colors[SidePalette.SKIN_DARK], 0.7)
