class_name SideStoutLeg
extends RefCounted
## A thick thigh in loose trousers gathered above the ankle, and a cloth
## shoe with a light sole. The trouser leg is one curved tube through the
## knee.

const _WIDTHS: Array[Vector2] = [Vector2(0.0, 7.4), Vector2(0.5, 5.7), Vector2(1.0, 5.1)]
const _CUFF: float = 0.88
const _SHOE_LENGTH: float = 7.0
## Shin folded back further than this: the foot is behind the trouser leg.
const _TUCKED: float = -9.0

var outline: PackedVector2Array
var cloth: Color

var _brush: SideBrush
var _s: SideSubject
var _side: int
var _tones: SideStoutTones
var _deep: float
var _hip: Vector2
var _knee: Vector2
var _ankle: Vector2
var _cuff: Vector2


## `deep`: how far behind the other leg it is, 0..1.
func _init(brush: SideBrush, subject: SideSubject, tones: SideStoutTones, side: int, deep: float) -> void:
	_brush = brush
	_s = subject
	_tones = tones
	_side = side
	_deep = deep
	_hip = _s.joint(SideRig.HIP, side)
	_knee = _s.joint(SideRig.KN, side)
	_ankle = _s.joint(SideRig.AN, side)
	_cuff = _knee.lerp(_ankle, _CUFF)
	outline = SideBrush.join([SideMuscle.hose(_hip, _knee, _cuff, _WIDTHS), SideBrush.dot(_hip, 7.4)])[0]
	cloth = tones.get_mix(SidePalette.PANTS, SidePalette.PANTS_DARK, deep * 0.55)


func paint() -> void:
	var is_tucked := _s.is_front and _s.get_lead(SideRig.KN, SideRig.AN, _side) < _TUCKED
	if is_tucked:
		_paint_shoe()
	_brush.draw(SideBrush.limb(_knee.lerp(_ankle, 0.66), _ankle, 3.3, 2.9), _tones.get_mix(SidePalette.SKIN, SidePalette.SKIN_FAR, _deep))
	if not is_tucked:
		_paint_shoe()
	_brush.ink(outline, SideBrush.LINE * 2.0)
	_brush.fill(outline, cloth)
	if _s.is_plain:
		return
	var dark := SideStoutTones.deepen(_s.colors[SidePalette.PANTS_DARK], _deep * 0.3)
	_brush.canvas.push_clip(outline)
	if _s.is_side:
		_brush.fill(outline, dark)
		_brush.fill(SideBrush.shifted(outline, Vector2(2.1, -1.4)), cloth)
	else:
		_brush.fill(SideSubject.form(_hip, _knee, 7.4, 5.7, 0.35), dark)
		_brush.fill(SideSubject.form(_knee, _cuff, 5.7, 5.1, 0.12), dark)
	_brush.trim(_get_hem(), dark, 1.2)
	_brush.canvas.pop_clip(1)
	if _s.is_front:
		_brush.trim(SideBrush.curve(PackedVector2Array([_knee + Vector2(-2.6, 1.8), _knee + Vector2(0.0, 2.8), _knee + Vector2(2.6, 1.8)])), dark, 0.9)


func _get_hem() -> PackedVector2Array:
	var along := (_cuff - _knee).normalized()
	return PackedVector2Array([_cuff - along * 1.6 + along.orthogonal() * 6.0, _cuff - along * 1.6 - along.orthogonal() * 6.0])


func _paint_shoe() -> void:
	var shoe := _get_side_shoe() if _s.is_side else _get_full_shoe()
	_brush.add(shoe[0], _tones.get_mix(SidePalette.BOOT, SidePalette.BOOT_DARK, _deep * 0.6))
	_brush.shade_area(shoe[1], _s.colors[SidePalette.BOOT_DARK])
	_brush.flush()
	if _s.is_plain:
		return
	_brush.canvas.push_clip(shoe[0])
	_brush.trim(shoe[2], _s.colors[SidePalette.SOLE], 1.6)
	_brush.canvas.pop_clip(1)


# Outline, shade and sole line.
func _get_side_shoe() -> Array[PackedVector2Array]:
	var height := _s.frame.body.ankle
	var place := Transform2D((_s.joint(SideRig.TOE, _side) - _ankle) / _SHOE_LENGTH, (_s.joint(SideRig.SOLE, _side) - _ankle) / height, _ankle)
	return [
		SideBrush.blob(place * PackedVector2Array([Vector2(-3.2, -1.2), Vector2(-3.7, 1.6), Vector2(-2.8, height), Vector2(4.0, height), Vector2(8.4, height), Vector2(8.7, 1.2), Vector2(5.0, -0.8), Vector2(2.6, -1.8)])),
		place * PackedVector2Array([Vector2(-7.0, 1.4), Vector2(1.0, 1.9), Vector2(11.0, 2.3), Vector2(11.0, 7.0), Vector2(-7.0, 7.0)]),
		place * PackedVector2Array([Vector2(-8.0, height - 0.1), Vector2(12.0, height - 0.1)]),
	]


# The toe from the front, the heel from behind, and the sole of a lifted
# one.
func _get_full_shoe() -> Array[PackedVector2Array]:
	const LIFTED: float = 1.4
	var toe := _s.joint(SideRig.TOE, _side)
	var sole := _s.joint(SideRig.SOLE, _side)
	var top := _ankle.y - 0.6
	var end := maxf(_ankle.y + 1.6, toe.y + 0.4) if _s.is_front else maxf(_ankle.y + 1.3, sole.y - 1.0)
	var half := 4.4 if _s.is_front else 3.9
	var x := _ankle.x
	if _s.is_back and toe.y - sole.y > LIFTED:
		_brush.draw(SideBrush.limb(Vector2(x, end + 0.8), Vector2(x, toe.y - 0.4), 3.2, 3.3), _s.colors[SidePalette.SOLE])
	return [
		SideBrush.blob(PackedVector2Array([
			Vector2(x - 2.6, top), Vector2(x - half * 0.9, (top + end) / 2.0), Vector2(x - half, end + 0.7), Vector2(x - half * 0.76, end + 2.2),
			Vector2(x + half * 0.76, end + 2.2), Vector2(x + half, end + 0.7), Vector2(x + half * 0.9, (top + end) / 2.0), Vector2(x + 2.6, top)])),
		PackedVector2Array([Vector2(x - 8.0, top - 3.0), Vector2(x - half * 0.35, top - 3.0), Vector2(x - half * 0.45, end + 4.0), Vector2(x - 8.0, end + 4.0)]),
		PackedVector2Array([Vector2(x - 7.0, end + 2.1), Vector2(x + 7.0, end + 2.1)]),
	]


## From front and back the thighs are one piece of cloth: no line at the
## crotch, the seam comes in where the legs part.
static func join_thighs(brush: SideBrush, s: SideSubject, legs: Array[SideStoutLeg]) -> void:
	var pelvis := s.at[SideRig.PELVIS]
	for leg: SideStoutLeg in legs:
		brush.canvas.fill_gradient(leg.outline, pelvis + Vector2(0.0, -6.0), pelvis + Vector2(0.0, 13.0), [0.55, 1.0], [leg.cloth, Color(leg.cloth, 0.0)])
