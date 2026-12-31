class_name SideBrawlerLeg
extends RefCounted
## A leg in knee trousers: bare calf, bandaged ankle and cloth shoe. From
## front and back it also remembers its thigh and hem, which
## SideBrawlerHips joins into one pair of trousers.

const HIP_WIDTH: float = 7.1
const _CALF: Array[Vector3] = [Vector3(-0.05, 4.8, 4.8), Vector3(0.16, 5.0, 6.2), Vector3(0.36, 5.0, 7.0), Vector3(0.62, 4.2, 5.0), Vector3(0.9, 3.7, 3.7), Vector3(1.02, 3.6, 3.6)]
const _THIGH: Array[Vector3] = [Vector3(-0.14, 5.6, 5.8), Vector3(0.06, 7.4, 7.6), Vector3(0.34, 8.3, 7.7), Vector3(0.7, 7.3, 6.5), Vector3(1.0, 6.4, 6.2)]
const _CUFF: Array[Vector3] = [Vector3(-0.14, 5.0, 5.0), Vector3(0.0, 6.5, 6.3), Vector3(0.16, 6.8, 6.9), Vector3(0.33, 6.9, 7.5)]
const _TROUSER: Array[Vector2] = [Vector2(0.0, 6.4), Vector2(0.14, 7.5), Vector2(0.32, 7.3), Vector2(0.54, 6.3), Vector2(0.8, 6.5), Vector2(1.0, 7.0)]
const _SHOE_EDGE := Color("cdb199")
const _SHOE_LENGTH: float = 7.5

var hip: Vector2
var knee: Vector2
var ankle: Vector2
var thigh: PackedVector2Array
## Trouser colours: at the hip, at the knee, and in the shade.
var cloth: Color
var knee_cloth: Color
var cloth_dark: Color

var _brush: SideBrush
var _s: SideSubject
var _side: int
var _tones: SideTones
var _down: float ## How much the shin leans away from us, 0..1.
var _dim: float
var _ankle_seen: Vector2 ## Lower than the joint when the foot hangs.


## `deep`: how far behind the other leg it is, 0..1.
func _init(brush: SideBrush, subject: SideSubject, side: int, is_far: bool, deep: float = 0.0) -> void:
	_brush = brush
	_s = subject
	_side = side
	_tones = SideTones.new(_s, is_far)
	hip = _s.joint(SideRig.HIP, side)
	knee = _s.joint(SideRig.KN, side)
	ankle = _s.joint(SideRig.AN, side)
	_down = _s.get_slope(SideRig.KN, SideRig.AN, side, _s.frame.body.shin)
	_dim = clampf(deep * 0.3 + _down * 0.45, 0.0, 0.6)
	cloth = _tones.get_color(SidePalette.PANTS)
	knee_cloth = _tones.get_dim(SidePalette.PANTS, deep * 0.28)
	cloth_dark = _tones.get_dim(SidePalette.PANTS_DARK, deep * 0.25)
	if _s.is_full:
		thigh = SideMuscle.even_flesh(hip, knee, _THIGH, 0.9)
		var fall := ankle.y - knee.y - 8.0
		_ankle_seen = ankle + Vector2(0.0, (sqrt(fall * fall + 9.0) - fall) / 2.0 if _s.is_front else 0.0)


# ---- Seen from the side ----

func paint() -> void:
	var skin_dark := _tones.get_color(SidePalette.SKIN_DARK)
	var way := _s.frame.face
	_brush.add(SideMuscle.flesh(knee, ankle, _CALF, way), _tones.get_color(SidePalette.SKIN))
	_brush.shade_area(SideSubject.form(knee, ankle, 6.4, 3.8), skin_dark)
	_brush.add(SideBrush.limb(knee.lerp(ankle, 0.78), ankle, 4.4, 4.0), _tones.get_color(SidePalette.WRAP))
	_brush.shade_area(SideSubject.form(knee.lerp(ankle, 0.72), ankle, 4.4, 4.0), _tones.get_color(SidePalette.WRAP_DARK))
	_brush.add(_get_shoe(), _tones.get_color(SidePalette.BOOT))
	_brush.flush()
	var hem := knee.lerp(ankle, 0.36)
	var leg := SideSeated.fill_leg(_s, SideMuscle.hose(hip.lerp(knee, -0.1), knee, hem, _TROUSER, 0.08), _side, 6.6)
	_brush.draw(leg, cloth)
	if _s.is_plain:
		return
	_brush.canvas.push_clip(leg)
	_brush.fill(SideSubject.form(hip, knee, 7.4, 6.0), cloth_dark)
	_brush.fill(SideSubject.form(knee, hem, 6.4, 6.8, 0.2), cloth_dark)
	_brush.trim(_across(0.27, 8.0), cloth_dark, 1.3)
	_brush.canvas.pop_clip(1)
	var side := (ankle - knee).normalized().orthogonal() * -way
	_brush.trim(SideBrush.curve(PackedVector2Array([knee.lerp(ankle, 0.44) + side * 2.6, knee.lerp(ankle, 0.56) + side * 1.4, knee.lerp(ankle, 0.66) + side * 1.8])), skin_dark, 0.9)
	for turn: float in [0.82, 0.92]:
		_brush.trim(_across(turn, 3.0, 0.05), _tones.get_color(SidePalette.WRAP_DARK), 0.8)


func _across(share: float, half: float, slant: float = 0.0) -> PackedVector2Array:
	var side := (ankle - knee).normalized().orthogonal() * -half
	return PackedVector2Array([knee.lerp(ankle, share) - side, knee.lerp(ankle, share + slant) + side])


func _get_shoe() -> PackedVector2Array:
	var height := _s.frame.body.ankle
	var along := _s.joint(SideRig.TOE, _side) - ankle
	if not _s.is_side and absf(along.x) < 4.0:
		along.x = 4.0 * (signf(along.x) if along.x != 0.0 else _s.frame.face)
	var place := Transform2D(along / _SHOE_LENGTH, (_s.joint(SideRig.SOLE, _side) - ankle) / height, ankle)
	return SideBrush.blob(place * PackedVector2Array([
		Vector2(-3.2, -1.5), Vector2(-3.6, 2.2), Vector2(-2.6, height), Vector2(4.0, height),
		Vector2(8.8, height - 0.1), Vector2(8.6, 1.3), Vector2(4.4, -0.8), Vector2(2.6, -2.6)]))


# ---- From front and back ----

func paint_full() -> void:
	const FOLDED_BACK: float = 9.0
	const FOOT_FIRST: float = -21.0
	var lead := _s.get_lead(SideRig.KN, SideRig.AN, _side)
	if _s.is_back and lead > FOLDED_BACK and ankle.y - knee.y < 15.0:
		_paint_trouser()
		_paint_shoe()
		return
	if _s.is_front and lead < FOOT_FIRST:
		_paint_shoe()
		_paint_shin()
	else:
		_paint_shin()
		_paint_shoe()
	_paint_trouser()


func _paint_shin() -> void:
	var at := _ankle_seen
	_brush.add(SideMuscle.even_flesh(knee, at, _CALF, 0.88), _tones.get_dim(SidePalette.SKIN, _dim))
	_brush.shade_area(SideSubject.form(knee, at, 5.4, 3.4), _tones.get_dim(SidePalette.SKIN_DARK, _dim))
	_brush.add(SideBrush.limb(knee.lerp(at, 0.72), at, 4.1, 3.3), _tones.get_dim(SidePalette.WRAP, _dim * 0.8))
	_brush.shade_area(SideSubject.form(knee.lerp(at, 0.66), at, 4.0, 3.3), _tones.get_dim(SidePalette.WRAP_DARK, _dim * 0.8))
	_brush.flush()
	if at.y - knee.y > 10.0:
		for turn: float in [0.8, 0.91]:
			var middle := knee.lerp(at, turn)
			_brush.trim(PackedVector2Array([middle + Vector2(-3.4, -0.7), middle + Vector2(3.4, 0.9)]), _s.colors[SidePalette.WRAP_DARK], 0.8)


# The toe points at us or away; a lifted heel shows the sole from behind.
func _paint_shoe() -> void:
	const LIFTED: float = 1.5
	var half := 4.5 if _s.is_front else 4.0
	var toe := _s.joint(SideRig.TOE, _side)
	var sole := _s.joint(SideRig.SOLE, _side)
	var top := _ankle_seen + Vector2(0.0, 0.2)
	var tip := maxf(_ankle_seen.y + 1.6, sole.y - 1.8)
	if _s.is_front:
		tip = maxf(_ankle_seen.y + 2.4, toe.y + _ankle_seen.y - ankle.y - 1.2)
	var length := tip - top.y
	var place := Transform2D(0.0, top)
	_brush.add(SideBrush.blob(place * PackedVector2Array([
		Vector2(0.0, -1.6), Vector2(-3.0, -0.4), Vector2(-half * 0.9, length * 0.55), Vector2(-half, length), Vector2(-half * 0.84, length + half * 0.62),
		Vector2(0.0, length + half * 0.76), Vector2(half * 0.84, length + half * 0.62), Vector2(half, length), Vector2(half * 0.9, length * 0.55), Vector2(3.0, -0.4)])),
		_tones.get_dim(SidePalette.BOOT, _down * 0.2))
	var shoe := _brush.get_last_piece()
	_brush.shade_line(place * PackedVector2Array([Vector2(-half, -3.0), Vector2(-half, length + 6.0)]), 3.0, _s.colors[SidePalette.BOOT_DARK])
	_brush.flush()
	if not _s.is_plain:
		_brush.canvas.push_clip(shoe)
		_brush.trim(place * PackedVector2Array([Vector2(-7.0, length + half * 0.76), Vector2(7.0, length + half * 0.76)]), _SHOE_EDGE.lerp(SideTones.DIM, _dim * 0.6), 2.4)
		_brush.canvas.pop_clip(1)
	if _s.is_back and toe.y - sole.y > LIFTED:
		_brush.draw(SideBrush.limb(Vector2(top.x, tip - 2.4), Vector2(top.x, toe.y - 1.4), 3.4, 3.6), _s.colors[SidePalette.BOOT] if _s.is_plain else _SHOE_EDGE)


# Thigh and hem are one tube of cloth, with no line at the knee.
func _paint_trouser() -> void:
	var at := _ankle_seen
	var end := knee.lerp(at, 0.42)
	var cuff := SideMuscle.even_flesh(knee, at, _CUFF, 0.9)
	var back := clampf((7.0 - end.distance_to(knee)) / maxf(hip.distance_to(knee), 0.01), 0.0, 0.38)
	_brush.add(SideBrush.limb(hip.lerp(knee, 0.62), knee.lerp(hip, back), 6.3, 6.1), knee_cloth)
	_brush.add(cuff, knee_cloth)
	_brush.shade_area(SideSubject.form(knee, end, 6.0, 6.0, 0.2), cloth_dark)
	_brush.add(thigh, cloth)
	if not _s.is_plain:
		_brush.fade_piece(hip, knee, knee_cloth)
	_brush.shade_area(SideSubject.form(hip, knee, 7.2, 5.8, 0.12), cloth_dark)
	_brush.flush()
	if _s.is_plain:
		return
	var step := at - knee
	var hem := knee + Vector2(step.x / maxf(10.0, step.length()) * 5.6, clampf(step.y * 0.22, 1.4, 5.6))
	_brush.canvas.push_clip(cuff)
	_brush.trim(SideBrush.curve(PackedVector2Array([hem + Vector2(-7.0, -0.5), hem + Vector2(0.0, 0.7), hem + Vector2(7.0, -0.5)])), cloth_dark, 1.2)
	_brush.canvas.pop_clip(1)
	var bow := 1.0 if _s.is_front else -1.0
	_brush.trim(SideBrush.curve(PackedVector2Array([knee + Vector2(-2.8, -0.55 * bow), knee + Vector2(0.0, 0.65 * bow), knee + Vector2(2.8, -0.55 * bow)])), cloth_dark, 0.9)


## Middle and half width of the thigh at height `y`.
func get_thigh_at(y: float) -> Vector2:
	var share := clampf((y - hip.y) / maxf(1.0, knee.y - hip.y), 0.0, 1.0)
	return Vector2(lerpf(hip.x, knee.x, share), HIP_WIDTH - 1.3 * share)
