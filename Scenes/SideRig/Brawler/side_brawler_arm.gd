class_name SideBrawlerArm
extends RefCounted
## A muscular arm: bare with a bandaged forearm, or in a wide sleeve; and
## its hand, a square fist or an easy one with a thumb.

const RADIUS: float = 6.9
const _SLEEVE: Array[Vector3] = [Vector3(-0.32, 3.5, 4.5), Vector3(-0.12, 8.6, 9.0), Vector3(0.2, 9.8, 10.2), Vector3(0.6, 8.6, 8.6), Vector3(0.98, 7.4, 7.4)]
const _FORE: Array[Vector3] = [Vector3(-0.14, 3.0, 3.5), Vector3(0.02, 4.4, 4.5), Vector3(0.24, 5.4, 5.5), Vector3(0.55, 4.5, 4.3), Vector3(0.85, 3.4, 3.4), Vector3(1.04, 3.1, 3.1)]
const _WRAP: Array[Vector3] = [Vector3(0.42, 5.3, 5.2), Vector3(0.7, 4.3, 4.1), Vector3(1.04, 3.5, 3.5)]
## From front and back both sides are alike.
const _UPPER: Array[Vector3] = [Vector3(-0.28, 3.0, 3.0), Vector3(-0.1, 5.3, 5.3), Vector3(0.12, 5.9, 5.9), Vector3(0.4, 4.7, 4.7), Vector3(0.62, 5.0, 5.0), Vector3(0.86, 3.9, 3.9), Vector3(1.08, 3.2, 3.2)]
const _TUBE: Array[Vector2] = [Vector2(0.0, 6.6), Vector2(0.1, 7.1), Vector2(0.3, 5.5), Vector2(0.4, 5.2), Vector2(0.52, 4.5), Vector2(0.64, 5.0), Vector2(0.84, 3.7), Vector2(1.0, 3.2)]
## How far from its shoulder a forearm must be to be tinted by the air.
const _DIM_DEPTH: float = 26.0
## Fingers open further than this are drawn as an easy hand.
const _OPEN: float = 0.25

var side: int
var shoulder: Vector2
var elbow: Vector2
var wrist: Vector2
var hand: Vector2
## The whole arm as seen from the side.
var outline: PackedVector2Array

var _brush: SideBrush
var _s: SideSubject
var _tones: SideTones
var _is_sleeved: bool


func _init(brush: SideBrush, subject: SideSubject, of_side: int, is_far: bool) -> void:
	_brush = brush
	_s = subject
	side = of_side
	shoulder = _s.joint(SideRig.SH, side)
	elbow = _s.joint(SideRig.EL, side)
	wrist = _s.joint(SideRig.WR, side)
	hand = _s.joint(SideRig.HA, side)
	_is_sleeved = _s.look.outfit == SideLook.Outfit.WRAP
	_tones = SideTones.new(_s, is_far)
	if not _s.is_full and not _is_sleeved:
		outline = SideBrush.join([SideMuscle.hose(shoulder, elbow, wrist, _TUBE), SideBrush.dot(shoulder, RADIUS)])[0]


## Seen from the side.
func paint() -> void:
	if _is_sleeved:
		_paint_sleeved()
	else:
		_brush.draw(outline, _tones.get_color(SidePalette.SKIN))
		var bandage := SideBrush.band(PackedVector2Array([elbow.lerp(wrist, 0.42), elbow.lerp(wrist, 0.7), wrist]), _bandage_width, _bandage_width).get_outline()
		_brush.canvas.push_clip(outline)
		SideMuscle.shade(_brush, elbow, wrist, _get_fore(1.0), Vector2(5.0, 3.4), SideMuscle.FORE, _tones.get_color(SidePalette.SKIN), _tones.get_color(SidePalette.SKIN_DARK))
		_brush.fill(bandage, _tones.get_color(SidePalette.WRAP))
		if not _s.is_plain:
			_brush.canvas.push_clip(bandage)
			_brush.fill(SideSubject.form(elbow.lerp(wrist, 0.36), wrist, 5.0, 3.4), _tones.get_color(SidePalette.WRAP_DARK))
			_brush.canvas.pop_clip(1)
		_brush.canvas.pop_clip(1)
		shade_upper()
	_trim_bandage(SideMuscle.flesh(elbow, wrist, _WRAP, _s.frame.face) if _is_sleeved else outline, [0.5, 0.66, 0.82], 0.1)


func shade_upper() -> void:
	if _is_sleeved or _s.is_plain:
		return
	_brush.canvas.push_clip(outline)
	SideMuscle.shade(_brush, shoulder, elbow, SideBrush.limb(shoulder.lerp(elbow, -0.3), elbow, 9.0, 6.4), Vector2(7.0, 4.0), SideMuscle.UPPER, _tones.get_color(SidePalette.SKIN), _tones.get_color(SidePalette.SKIN_DARK))
	_brush.canvas.pop_clip(1)


func _paint_sleeved() -> void:
	var way := _s.frame.face
	_brush.add(SideMuscle.flesh(elbow, wrist, _FORE, way), _tones.get_color(SidePalette.SKIN))
	_brush.add(SideMuscle.flesh(elbow, wrist, _WRAP, way), _tones.get_color(SidePalette.WRAP))
	_brush.add(SideMuscle.flesh(shoulder, elbow, _SLEEVE, way), _tones.get_color(SidePalette.COAT))
	_brush.shade_area(SideSubject.form(shoulder, elbow, 9.0, 6.0), _tones.get_color(SidePalette.COAT_DARK))
	_brush.flush()


static func _bandage_width(t: float) -> float:
	return 5.6 - 1.6 * t


# Turns of the bandage, slanting across the forearm.
func _trim_bandage(area: PackedVector2Array, turns: Array, slant: float) -> void:
	const HALF: float = 6.0
	if _s.is_plain:
		return
	var across := (wrist - elbow).normalized().orthogonal() * -HALF
	_brush.canvas.push_clip(area)
	for turn: float in turns:
		_brush.trim(PackedVector2Array([elbow.lerp(wrist, turn) - across, elbow.lerp(wrist, turn + slant) + across]), _s.colors[SidePalette.WRAP_DARK], 0.8)
	_brush.canvas.pop_clip(1)


# ---- From front and back ----

## How far the hand is nearer to us than the elbow.
func get_lead() -> float:
	return _s.get_lead(SideRig.EL, SideRig.HA, side)


func get_upper() -> PackedVector2Array:
	return SideMuscle.flesh(shoulder, elbow, _SLEEVE if _is_sleeved else _UPPER, 1.0, 0.8 if _is_sleeved else 1.0)


func get_fore() -> PackedVector2Array:
	return _get_fore(0.86)


func _get_fore(girth: float) -> PackedVector2Array:
	if girth == 1.0:
		return SideMuscle.flesh(elbow, wrist, _FORE, _s.frame.face)
	return SideMuscle.even_flesh(elbow, wrist, _FORE, girth)


func paint_upper() -> void:
	_brush.draw(get_upper(), _get_upper_color())
	tone_upper()


func tone_upper() -> void:
	if _s.is_plain:
		return
	var is_lit := shoulder.x > _s.at[SideRig.NECK].x
	if _is_sleeved:
		_brush.canvas.push_clip(get_upper())
		_brush.fill(SideSubject.form(shoulder, elbow, 7.4, 5.4, 0.3 if is_lit else 0.0), _s.colors[SidePalette.COAT_DARK])
		_brush.canvas.pop_clip(1)
		return
	SideMuscle.shade(_brush, shoulder, elbow, get_upper(), Vector2(5.9, 3.9), SideMuscle.UPPER, _s.colors[SidePalette.SKIN], _s.colors[SidePalette.SKIN_DARK], 0.3 if is_lit else -1.0)


func _get_upper_color() -> Color:
	return _s.colors[SidePalette.COAT if _is_sleeved else SidePalette.SKIN]


## Forearm and hand; `with_upper`: the whole arm in one layer, so the elbow
## has no line across it.
func paint_fore(with_upper: bool = false) -> void:
	var away := clampf(-_s.get_lead(SideRig.SH, SideRig.WR, side) / _DIM_DEPTH, 0.0, 0.6)
	var skin := _tones.get_dim(SidePalette.SKIN, away * 0.7)
	var cloth := _tones.get_dim(SidePalette.WRAP, away * 0.6)
	var wrap := SideMuscle.even_flesh(elbow, wrist, _WRAP, 0.9)
	_brush.add(get_fore(), skin)
	_brush.add(wrap, cloth)
	if with_upper:
		_brush.add(get_upper(), _get_upper_color())
	_brush.flush()
	if not _s.is_plain:
		SideMuscle.shade(_brush, elbow, wrist, get_fore(), Vector2(4.7, 3.0), SideMuscle.FORE, skin, _tones.get_dim(SidePalette.SKIN_DARK, away * 0.6))
		if with_upper:
			_brush.fill(get_upper(), _get_upper_color())
			tone_upper()
		_brush.fill(wrap, cloth)
		_brush.canvas.push_clip(wrap)
		_brush.fill(SideSubject.form(elbow.lerp(wrist, 0.4), wrist, 3.8, 3.0), _s.colors[SidePalette.WRAP_DARK])
		_brush.canvas.pop_clip(1)
		if elbow.distance_to(wrist) > RADIUS:
			_trim_bandage(wrap, [0.56, 0.72], 0.12)
	_paint_hand(skin, cloth)


# ---- The hand ----

func paint_hand() -> void:
	_paint_hand(_tones.get_color(SidePalette.SKIN), _tones.get_color(SidePalette.WRAP))


func _paint_hand(skin: Color, cloth: Color) -> void:
	if SidePropHand.is_mine(_s, side):
		_bind_wrist(cloth)
		return
	if _s.v[SidePose.OPEN + side] > _OPEN:
		_paint_easy_hand(skin)
		_bind_wrist(cloth)
	else:
		_paint_fist(skin, cloth)


func _paint_easy_hand(skin: Color) -> void:
	var open := _s.v[SidePose.OPEN + side]
	var tips := hand.lerp(_s.joint(SideRig.FI, side), open)
	var along := (tips - hand).normalized()
	var way := _s.frame.face
	if _s.is_full:
		way = -1.0 if _s.at[SideRig.PELVIS].x < hand.x else 1.0
	var thumb := Vector2(absf(along.y), -along.x * (-1.0 if along.y < 0.0 else 1.0)) * way
	_brush.add(SideBrush.limb(wrist, hand, 2.9, 3.5), skin)
	_brush.add(SideBrush.limb(hand, tips, 3.6, 3.4 - open * 1.3), skin)
	_brush.add(SideBrush.limb(hand - along * 0.6 + thumb * 2.0, hand + along * 3.4 + thumb * 3.5, 1.6, 1.15), skin)
	_brush.flush()
	_brush.trim(PackedVector2Array([hand + along * 0.8 + thumb * 1.7, hand + along * 3.4 + thumb * 2.1]), _tones.get_color(SidePalette.SKIN_DARK), 0.8)


# Square, knuckles ahead and the thumb across them.
func _paint_fist(skin: Color, cloth: Color) -> void:
	const SIZE: float = 1.2
	var along := (hand - wrist).normalized() * SIZE
	var place := Transform2D(along, along.orthogonal() * -_s.frame.face, hand)
	var fist := SideBrush.blob(place * PackedVector2Array([Vector2(-1.6, -3.7), Vector2(2.4, -3.9), Vector2(4.6, -2.8), Vector2(4.9, 0.4), Vector2(4.2, 3.2), Vector2(1.4, 3.9), Vector2(-1.8, 3.4)]))
	_brush.add(SideBrush.limb(wrist, hand, 3.0, 3.6), skin)
	_brush.add(fist, skin)
	_brush.flush()
	_bind_wrist(cloth)
	if _s.is_plain:
		return
	_brush.canvas.push_clip(fist)
	_brush.fill(place * PackedVector2Array([Vector2(-5.0, -6.0), Vector2(0.7, -6.0), Vector2(0.4, 6.0), Vector2(-5.0, 6.0)]), cloth)
	_brush.trim(place * PackedVector2Array([Vector2(-1.2, -6.0), Vector2(-1.5, 6.0)]), _s.colors[SidePalette.WRAP_DARK], 0.8)
	_brush.canvas.pop_clip(1)
	var shown := SideGrip.get_shown(_s, side)
	if shown <= 0.12:
		return
	for knuckle: float in [-1.7, 0.3, 2.1]:
		_brush.trim(place * PackedVector2Array([Vector2(lerpf(3.6, 2.4, shown), knuckle), Vector2(4.5, knuckle)]), _s.colors[SidePalette.SKIN_DARK], 0.7)
	if shown > 0.5:
		_brush.trim(SideBrush.curve(place * PackedVector2Array([Vector2(0.8, 2.6), Vector2(2.3, 1.6), Vector2(2.9, -0.6)])), SideBrush.INK, 0.7)


# The bandage runs on from the forearm over the wrist, with no line there.
func _bind_wrist(cloth: Color) -> void:
	var start := clampf(1.0 - 5.4 / maxf(elbow.distance_to(wrist), 0.01), 0.0, 0.72)
	var half := func(_t: float) -> float: return 6.0
	var end := wrist.lerp(hand, 0.12)
	var bandage := SideBrush.band(PackedVector2Array([elbow.lerp(wrist, start), elbow.lerp(wrist, (start + 1.0) / 2.0), end]), half, half).get_outline()
	var width := Vector2(3.3, 3.0) if _s.is_full else Vector2(3.7, 3.25)
	for part: PackedVector2Array in SideBrush.join([SideBrush.limb(elbow.lerp(wrist, start), wrist, width.x, width.y), SideBrush.limb(wrist, hand, 3.1, 3.6)]):
		_brush.canvas.push_clip(part)
		_brush.fill(bandage, cloth)
		_brush.canvas.pop_clip(1)
	var along := (wrist - elbow).normalized()
	var across := along.orthogonal() * -1.0
	var dark := across * (-2.3 if across.x * 0.8 - across.y * 0.6 > 0.0 else 2.3)
	_brush.trim(PackedVector2Array([wrist + dark - along * 3.0, end + dark]), _s.colors[SidePalette.WRAP_DARK], 1.4)
	_brush.trim(PackedVector2Array([end + across * 2.7, end - across * 2.7]), _s.colors[SidePalette.WRAP_DARK], 0.8)


# ---- The far hand on a spear ----

## The palm behind and under the shaft.
func paint_palm() -> void:
	var place := _get_grip()
	var skin := _tones.get_color(SidePalette.SKIN)
	_brush.add(SideBrush.limb(wrist, place * Vector2(0.0, 1.6), 3.0, 3.0), skin)
	_brush.add(SideBrush.blob(place * PackedVector2Array([Vector2(-3.9, -0.6), Vector2(0.0, -1.0), Vector2(3.9, -0.6), Vector2(4.3, 2.0), Vector2(2.6, 4.3), Vector2(-2.4, 4.4), Vector2(-4.3, 2.2)])), skin)
	_brush.shade_area(place * PackedVector2Array([Vector2(-6.0, 2.8), Vector2(6.0, 2.8), Vector2(6.0, 7.0), Vector2(-6.0, 7.0)]), _tones.get_color(SidePalette.SKIN_DARK))
	_brush.flush()


## Four fingers round it.
func paint_fingers() -> void:
	var place := _get_grip()
	for finger: float in [-3.0, -1.0, 1.0, 3.0]:
		_brush.add(SideBrush.limb(place * Vector2(finger, 2.3), place * Vector2(finger + 0.25, -1.1), 1.15, 1.05), _tones.get_color(SidePalette.SKIN))
	_brush.flush()
	for gap: float in [-2.0, 0.0, 2.0]:
		_brush.trim(place * PackedVector2Array([Vector2(gap, 2.4), Vector2(gap + 0.25, -1.6)]), SideBrush.INK, 0.6)


func _get_grip() -> Transform2D:
	var along := (_s.at[SideRig.TIP] - _s.at[SideRig.BUTT]).normalized()
	return Transform2D(along, along.orthogonal() * -_s.frame.face, hand)
