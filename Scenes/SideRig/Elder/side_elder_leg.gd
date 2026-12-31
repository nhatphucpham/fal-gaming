class_name SideElderLeg
extends RefCounted
## One leg in wide trousers that hang straight over a thin shin, with a bare
## ankle and a cloth shoe on a light sole.

## Where the trouser ends between knee and ankle.
const _CUFF: float = 0.84

var hip: Vector2
var knee: Vector2
var ankle: Vector2
## The cloth: one tube from the side, two pieces from front and back.
var cloth: Array[PackedVector2Array] = []

var _brush: SideBrush
var _s: SideSubject
var _body: SideElderBody
var _side: int
## 0 near, 1 in the shade of distance.
var _deep: float
var _cuff: Vector2


func _init(brush: SideBrush, subject: SideSubject, body: SideElderBody, side: int, deep: float) -> void:
	_brush = brush
	_s = subject
	_body = body
	_side = side
	_deep = deep
	hip = subject.joint(SideRig.HIP, side)
	knee = subject.joint(SideRig.KN, side)
	ankle = subject.joint(SideRig.AN, side)
	_cuff = knee.lerp(ankle, _CUFF)
	var thigh := body.thigh_width
	var shin := body.shin_width
	if subject.is_full:
		cloth = [SideBrush.limb(knee, _cuff, shin.x, shin.y, 0.2), SideBrush.limb(hip, knee, thigh.x, thigh.y, 0.2)]
	else:
		cloth = [SideMuscle.hose(hip, knee, _cuff, [Vector2(0.0, thigh.x), Vector2(0.5, (thigh.y + shin.x) / 2.0 + 0.1), Vector2(1.0, shin.y)])]
		cloth[0] = SideSeated.fill_leg(subject, cloth[0], side, thigh.y)


func paint() -> void:
	const TOWARDS_US: float = 7.0
	# Stepping back from us the shoe is behind its trouser.
	var is_tucked := _s.is_full and _s.is_front and _s.depth[SideRig.KN + _side] - _s.depth[SideRig.AN + _side] > TOWARDS_US
	if is_tucked:
		_paint_shoe()
	_brush.add(SideBrush.limb(knee.lerp(ankle, 0.7), ankle, 2.0, 1.8), _tone(SidePalette.SKIN, SidePalette.SKIN_FAR))
	_brush.shade_area(SideSubject.form(knee, ankle, 2.0, 1.8), _s.colors[SidePalette.SKIN_DARK])
	_brush.flush()
	if not is_tucked:
		_paint_shoe()
	var color := _tone(SidePalette.PANTS, SidePalette.PANTS_FAR)
	var dark := _tone(SidePalette.PANTS_DARK, SidePalette.PANTS_FAR_DARK)
	if not _s.is_full:
		_brush.ink(cloth[0], SideBrush.LINE * 2.0)
		SideElderArm.paint_round(_brush, cloth[0], color, dark, _body.thigh_width.y * 0.46)
		var back := Vector2(-_s.frame.face, 0.0)
		_brush.trim(PackedVector2Array([knee.lerp(_cuff, 0.7) + back * 0.6, knee.lerp(_cuff, 0.98) + back * 1.2]), dark, 0.8)
		return
	_brush.add(cloth[0], color)
	_brush.shade_area(SideSubject.form(knee, _cuff, _body.shin_width.x, _body.shin_width.y), dark)
	_brush.add(cloth[1], color)
	_brush.shade_area(SideSubject.form(hip, knee, _body.thigh_width.x, _body.thigh_width.y, 0.4), dark)
	_brush.flush()
	if _s.is_front:
		_brush.trim(SideBrush.curve(PackedVector2Array([knee + Vector2(-2.0, 1.8), knee + Vector2(0.0, 2.5), knee + Vector2(2.0, 1.8)])), dark, 0.9)


func get_color() -> Color:
	return _tone(SidePalette.PANTS, SidePalette.PANTS_FAR)


## Seen from front or back: where the thigh is at height `y`, and how wide.
func get_thigh_at(y: float) -> Vector2:
	var t := clampf((y - hip.y) / maxf(1.0, knee.y - hip.y), 0.0, 1.0)
	return Vector2(lerpf(hip.x, knee.x, t), lerpf(_body.thigh_width.x, _body.thigh_width.y, t))


func _tone(id: int, far_id: int) -> Color:
	return _s.colors[id].lerp(_s.colors[far_id], _deep)


func _paint_shoe() -> void:
	if _s.is_full:
		_paint_full_shoe()
		return
	var toe := _s.joint(SideRig.TOE, _side)
	var sole := _s.joint(SideRig.SOLE, _side)
	var along := (toe - ankle) / _body.foot
	var down := (sole - ankle) / _body.ankle
	var place := Transform2D(along, down, ankle)
	var tall := _body.ankle
	var reach := _body.foot
	var shoe := place * SideBrush.blob(PackedVector2Array([Vector2(-2.4, -0.4), Vector2(-2.9, 1.8), Vector2(-2.0, tall), Vector2(reach * 0.5, tall), Vector2(reach + 1.0, tall),
		Vector2(reach + 1.3, tall - 1.9), Vector2(reach * 0.62, -0.3), Vector2(2.0, -0.9)]))
	var shade := place * PackedVector2Array([Vector2(-5.0, tall * 0.5), Vector2(1.0, tall * 0.58), Vector2(reach + 3.0, tall * 0.72), Vector2(reach + 3.0, tall + 3.0), Vector2(-5.0, tall + 3.0)])
	_paint_shoe_shape(shoe, shade, place * PackedVector2Array([Vector2(-6.0, tall - 0.1), Vector2(reach + 5.0, tall - 0.1)]), 1.4)


# From before the toe, from behind the heel; lifted it shows the sole.
func _paint_full_shoe() -> void:
	const LIFTED: float = 1.6
	var toe := _s.joint(SideRig.TOE, _side)
	var sole := _s.joint(SideRig.SOLE, _side)
	var top := ankle.y + 0.2
	var end := maxf(ankle.y + 2.0, toe.y + 0.7) if _s.is_front else maxf(ankle.y + 1.8, sole.y - 0.8)
	var half := 3.4 if _s.is_front else 3.0
	var x := ankle.x
	var middle := (top + end) / 2.0
	if _s.is_back and toe.y - sole.y > LIFTED:
		_brush.draw(SideBrush.limb(Vector2(x, end + 0.6), Vector2(x, toe.y - 0.2), 2.5, 2.6), _s.colors[SidePalette.SOLE])
	var shoe := SideBrush.blob(PackedVector2Array([Vector2(x - 1.8, top - 1.0), Vector2(x - half * 0.86, middle), Vector2(x - half, end + 0.6), Vector2(x - half * 0.7, end + 1.8),
		Vector2(x + half * 0.7, end + 1.8), Vector2(x + half, end + 0.6), Vector2(x + half * 0.86, middle), Vector2(x + 1.8, top - 1.0)]))
	var shade := PackedVector2Array([Vector2(x - 6.0, top - 2.0), Vector2(x - half * 0.35, top - 2.0), Vector2(x - half * 0.45, end + 3.0), Vector2(x - 6.0, end + 3.0)])
	_paint_shoe_shape(shoe, shade, PackedVector2Array([Vector2(x - 5.0, end + 1.8), Vector2(x + 5.0, end + 1.8)]), 1.2)


func _paint_shoe_shape(shoe: PackedVector2Array, shade: PackedVector2Array, edge: PackedVector2Array, width: float) -> void:
	_brush.add(shoe, _tone(SidePalette.SHOE, SidePalette.SHOE_DARK))
	_brush.shade_area(shade, _s.colors[SidePalette.SHOE_DARK])
	_brush.flush()
	_brush.canvas.push_clip(shoe)
	_brush.trim(edge, _s.colors[SidePalette.SOLE], width)
	_brush.canvas.pop_clip(1)
