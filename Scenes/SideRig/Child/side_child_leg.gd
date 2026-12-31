class_name SideChildLeg
extends RefCounted
## One leg of a child: a loose trouser leg to above the ankle, a bare ankle,
## and a cloth shoe with a light sole or a bare foot.

const _HIP: float = 3.7
const _KNEE: float = 2.55
const _HEM: float = 2.2
## Half of the trouser leg at hip, knee and hem.
const WIDTHS := Vector3(_HIP, _KNEE, _HEM)
## A shoe as short as fits these thin legs.
const _FOOT: float = 0.86
## Where the trousers end between knee and ankle.
const _CUFF: float = 0.66

## How far behind the other leg it is, 0..1: darker.
var deep: float
## The trouser leg's pieces, for shadows on it and to join both legs.
var cloth: Array[PackedVector2Array] = []
var thigh: PackedVector2Array
var hip: Vector2
var knee: Vector2

var _brush: SideBrush
var _s: SideSubject
var _ankle: Vector2
var _toe: Vector2
var _sole: Vector2
var _shin: PackedVector2Array
var _tube: SideChildTube
var _is_bare: bool


func _init(brush: SideBrush, subject: SideSubject, side: int, depth: float) -> void:
	_brush = brush
	_s = subject
	deep = depth
	hip = _s.joint(SideRig.HIP, side)
	knee = _s.joint(SideRig.KN, side)
	_ankle = _s.joint(SideRig.AN, side)
	_toe = _s.joint(SideRig.TOE, side)
	_sole = _s.joint(SideRig.SOLE, side)
	_is_bare = _s.look.outfit == SideLook.Outfit.CHILD_SHIRT and _s.look.costume == null
	_cut_trousers(side)


func paint() -> void:
	var skin := _tone(SidePalette.SKIN, SidePalette.SKIN_FAR)
	_brush.add(SideBrush.limb(knee.lerp(_ankle, 0.55), _ankle, 1.45, 1.3), skin)
	_brush.shade_area(SideSubject.form(knee, _ankle, 1.5, 1.4), _s.colors[SidePalette.SKIN_DARK])
	_brush.flush(SideChildDress.LINE)
	if _s.is_full:
		_paint_foot_full()
		_paint_trousers_full()
	else:
		_paint_foot_side()
		_paint_trousers_side()


func _cut_trousers(side: int) -> void:
	thigh = SideBrush.limb(hip, knee, _HIP, _KNEE, 0.15)
	if not _s.is_full:
		_tube = SideChildTube.new(SideChildTube.bend(hip, knee, _ankle, 0.42, 0.72), func(t: float) -> float: return 3.65 - 1.45 * t)
		cloth = [SideSeated.fill_leg(_s, SideBrush.dot(hip, 3.65, 30), side, 2.9), _tube.get_outline()]
		return
	_shin = SideBrush.limb(knee, knee.lerp(_ankle, _CUFF), _KNEE, _HEM)
	if _ankle.y > knee.y + 2.0:
		var straight := PackedVector2Array()
		for index: int in 5:
			straight.append(knee.lerp(_ankle, 0.18 * index))
		_shin = SideChildTube.new(straight, func(t: float) -> float: return _KNEE - 0.35 * t).get_outline()
	cloth = [thigh, _shin]
	if _ankle.y - knee.y > 4.0 and knee.y - hip.y > 4.0:
		_tube = SideChildTube.new(SideChildTube.bend(hip, knee, _ankle, 0.42, 0.72), func(t: float) -> float: return _HIP - 1.5 * t)


func _tone(id: int, far_id: int) -> Color:
	return _s.colors[id].lerp(_s.colors[far_id], deep)


func _paint_trousers_side() -> void:
	var color := _tone(SidePalette.PANTS, SidePalette.PANTS_FAR)
	_brush.add(cloth[0], color)
	_brush.add(cloth[1], color)
	_brush.shade_area(_tube.get_fold(0.12), _tone(SidePalette.PANTS_DARK, SidePalette.PANTS_FAR_DARK))
	_brush.flush(SideChildDress.LINE)
	_brush.canvas.push_clip(cloth[1])
	_brush.trim(_tube.get_end_line(4.0), _s.colors[SidePalette.COAT], 1.1)
	_brush.canvas.pop_clip(1)


# The thigh last: it covers the hem of a shin folded up behind it.
func _paint_trousers_full() -> void:
	var color := _tone(SidePalette.PANTS, SidePalette.PANTS_FAR)
	var dark := _tone(SidePalette.PANTS_DARK, SidePalette.PANTS_FAR_DARK)
	var cuff := knee.lerp(_ankle, _CUFF)
	var fold := _tube.get_fold(0.25) if _tube != null else PackedVector2Array()
	_brush.ink(_shin, SideChildDress.LINE)
	_brush.ink(thigh, SideChildDress.LINE)
	_brush.fill(_shin, color)
	_shade(_shin, fold if _tube != null else SideSubject.form(knee, cuff, _KNEE, _HEM), dark)
	if cuff.distance_to(knee) > 2.0:
		_brush.canvas.push_clip(_shin)
		_brush.trim(SideBrush.across(knee.lerp(_ankle, 0.69), knee, _ankle, 3.4), _s.colors[SidePalette.COAT], 1.1)
		_brush.canvas.pop_clip(1)
	_brush.fill(thigh, color)
	_shade(thigh, fold if _tube != null else SideSubject.form(hip, knee, _HIP, _KNEE, 0.4), dark)
	if _s.is_front:
		_brush.trim(SideBrush.curve(PackedVector2Array([knee + Vector2(-1.3, 1.7), knee + Vector2(0.0, 2.4), knee + Vector2(1.3, 1.7)])), dark, 0.8)


func _shade(area: PackedVector2Array, shade: PackedVector2Array, color: Color) -> void:
	if _s.is_plain:
		return
	_brush.canvas.push_clip(area)
	_brush.fill(shade, color)
	_brush.canvas.pop_clip(1)


func _paint_shoe(shoe: PackedVector2Array, shade: PackedVector2Array, edge: PackedVector2Array, sole_width: float) -> void:
	var id := SidePalette.SKIN if _is_bare else SidePalette.SHOE
	var dark := SidePalette.SKIN_FAR if _is_bare else SidePalette.SHOE_DARK
	_brush.add(shoe, _tone(id, dark))
	_brush.shade_area(shade, _s.colors[dark])
	_brush.flush(SideChildDress.LINE)
	if not _is_bare:
		_brush.canvas.push_clip(shoe)
		_brush.trim(edge, _s.colors[SidePalette.SOLE], sole_width)
		_brush.canvas.pop_clip(1)


func _paint_foot_side() -> void:
	var foot := Transform2D((_toe - _ankle) * _FOOT / _s.frame.body.foot, (_sole - _ankle) / _s.frame.body.ankle, _ankle)
	var shape := PackedVector2Array([Vector2(-2.3, -0.4), Vector2(-2.6, 1.6), Vector2(-1.8, 2.6), Vector2(3, 2.6), Vector2(6, 2.6), Vector2(6.2, 0.9), Vector2(3.4, -0.7), Vector2(1.8, -1)])
	if _is_bare:
		shape = PackedVector2Array([Vector2(-2, -0.8), Vector2(-2.3, 1.5), Vector2(-1.6, 2.6), Vector2(2.6, 2.5), Vector2(5.6, 2.6), Vector2(5.9, 1.3), Vector2(3.2, -0.2), Vector2(1.6, -1.2)])
	_paint_shoe(SideBrush.blob(foot * shape), foot * PackedVector2Array([Vector2(-5, 1.3), Vector2(1, 1.6), Vector2(8, 1.9), Vector2(8, 5), Vector2(-5, 5)]),
		foot * PackedVector2Array([Vector2(-6, 2.5), Vector2(9, 2.5)]), 1.3)


# From the front one sees the toe cap, from behind the heel, and the sole
# when it is lifted.
func _paint_foot_full() -> void:
	var top := _ankle.y + 0.2
	var end := maxf(_ankle.y + 1.7, _toe.y + 0.7) if _s.is_front else maxf(_ankle.y + 1.4, _sole.y - 0.7)
	var half := 2.6 if _s.is_front else 2.35
	var x := _ankle.x
	if _s.is_back and _toe.y - _sole.y > 1.2:
		_brush.draw(SideBrush.limb(Vector2(x, end + 0.6), Vector2(x, _toe.y - 0.2), 1.95, 2.0), _s.colors[SidePalette.SKIN_DARK if _is_bare else SidePalette.SOLE], SideChildDress.LINE)
	var middle := (top + end) / 2.0
	var shoe := SideBrush.blob(PackedVector2Array([
		Vector2(x - 1.35, top - 0.9), Vector2(x - half * 0.86, middle), Vector2(x - half, end + 0.6), Vector2(x - half * 0.7, end + 1.7),
		Vector2(x + half * 0.7, end + 1.7), Vector2(x + half, end + 0.6), Vector2(x + half * 0.86, middle), Vector2(x + 1.35, top - 0.9)]))
	_paint_shoe(shoe, PackedVector2Array([Vector2(x - 6.0, top - 2.0), Vector2(x - half * 0.35, top - 2.0), Vector2(x - half * 0.45, end + 3.0), Vector2(x - 6.0, end + 3.0)]),
		PackedVector2Array([Vector2(x - 5.0, end + 1.7), Vector2(x + 5.0, end + 1.7)]), 1.1)
	if _is_bare and _s.is_front:
		for toe: float in [-1.25, -0.42, 0.42, 1.25]:
			_brush.trim(PackedVector2Array([Vector2(x + toe, end + 0.5), Vector2(x + toe, end + 1.6)]), _s.colors[SidePalette.SKIN_DARK], 0.5)
