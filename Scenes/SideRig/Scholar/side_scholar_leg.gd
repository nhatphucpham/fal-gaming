class_name SideScholarLeg
extends RefCounted
## A leg under a gown: straight silk trousers and a cloth shoe with a pale
## sole, or tall boots. What the gown covers is not drawn, so the thigh
## never shows past it.

const _FROM: float = 0.35 ## Of the thigh, from here on it is drawn.
const _CUFF: float = 0.88 ## Of the shin, where trousers end.
const _BOOT: float = 0.36

var hip: Vector2
var knee: Vector2
var ankle: Vector2
## Shapes that lie in the gown's shadow.
var shapes: Array[PackedVector2Array] = []

var _brush: SideBrush
var _s: SideSubject
var _side: int
var _deep: float
var _has_boots: bool
var _shoe: PackedVector2Array
var _sole_line: PackedVector2Array
var _shoe_shade: PackedVector2Array


## `deep`: how far behind the other leg it is, 0..1.
func _init(brush: SideBrush, subject: SideSubject, side: int, deep: float) -> void:
	_brush = brush
	_s = subject
	_side = side
	_deep = deep
	_has_boots = _s.look.outfit == SideLook.Outfit.TUNIC if _s.look.costume == null else _s.look.costume.has_boots
	hip = _s.joint(SideRig.HIP, side)
	knee = _s.joint(SideRig.KN, side)
	ankle = _s.joint(SideRig.AN, side)
	var cuff := knee.lerp(ankle, _CUFF)
	if _s.is_full:
		_shape_shoe_ahead()
		shapes = [SideBrush.limb(knee, cuff, 4.1, 3.7, 0.4), SideBrush.limb(hip.lerp(knee, _FROM), knee, 4.6, 4.1, 0.2)]
	else:
		_shape_shoe()
		shapes = [SideTube.make(hip.lerp(knee, _FROM), knee, cuff, Vector3(4.7, 3.6, 3.0))]


func paint() -> void:
	var cloth := _s.colors[SidePalette.PANTS].lerp(_s.colors[SidePalette.PANTS_FAR], _deep)
	var dark := _s.colors[SidePalette.PANTS_DARK].lerp(_s.colors[SidePalette.PANTS_FAR_DARK], _deep)
	_paint_shoe()
	for index: int in shapes.size():
		_brush.add(shapes[index], cloth)
		if index == 0:
			_brush.shade_area(SideSubject.form(knee, knee.lerp(ankle, _CUFF), 4.0, 3.4), dark)
	_brush.flush()
	if _has_boots:
		_paint_boot()
	if not _s.is_full:
		# The shoe comes over the trouser's end.
		_brush.canvas.push_clip(PackedVector2Array([ankle + Vector2(-30.0, -0.4), ankle + Vector2(30.0, -0.4), ankle + Vector2(30.0, 30.0), ankle + Vector2(-30.0, 30.0)]))
		_paint_shoe()
		_brush.canvas.pop_clip(1)


func _paint_shoe() -> void:
	_brush.draw(_shoe, _s.colors[SidePalette.SHOE].lerp(_s.colors[SidePalette.SHOE_DARK], _deep))
	if _s.is_plain:
		return
	_brush.canvas.push_clip(_shoe)
	_brush.fill(_shoe_shade, _s.colors[SidePalette.SHOE_DARK])
	_brush.trim(_sole_line, _s.colors[SidePalette.SOLE], 1.7)
	_brush.canvas.pop_clip(1)


func _paint_boot() -> void:
	var along := (ankle - knee).normalized()
	var side := along.orthogonal() * 6.0
	var top := knee.lerp(ankle, _BOOT)
	var end := ankle + along * 5.0
	var color := _s.colors[SidePalette.BOOT].lerp(SideBrush.INK, _deep * 0.35)
	_brush.canvas.push_clip(shapes[0])
	_brush.fill(PackedVector2Array([top + side, end + side, end - side, top - side]), color)
	_brush.trim(PackedVector2Array([top + side, top - side]), _s.colors[SidePalette.TRIM_LIGHT], 1.0)
	_brush.canvas.pop_clip(1)


func _shape_shoe() -> void:
	var body := _s.frame.body
	var place := Transform2D((_s.joint(SideRig.TOE, _side) - ankle) / body.foot, (_s.joint(SideRig.SOLE, _side) - ankle) / body.ankle, ankle)
	var low := body.ankle
	_shoe = SideBrush.blob(place * PackedVector2Array([Vector2(-2.6, -1), Vector2(-3, 1.8), Vector2(-2.2, low), Vector2(3.4, low), Vector2(7.6, low - 0.1), Vector2(8.2, 0.7), Vector2(5, -0.2), Vector2(2.4, -1.4)]))
	_sole_line = place * PackedVector2Array([Vector2(-7, low - 0.2), Vector2(11, low - 0.2)])
	_shoe_shade = place * PackedVector2Array([Vector2(-6, 1.3), Vector2(1, 1.7), Vector2(10, 2), Vector2(10, 6), Vector2(-6, 6)])


# From front and back: round, longer when the toes point at us.
func _shape_shoe_ahead() -> void:
	var top := ankle.y - 1.0
	var end := maxf(ankle.y + 1.9, _s.joint(SideRig.TOE, _side).y + 0.9) if _s.is_front else maxf(ankle.y + 1.5, _s.joint(SideRig.SOLE, _side).y - 1.0)
	var half := 3.5 if _s.is_front else 3.1
	var x := ankle.x
	var middle := (top + end) / 2.0
	_shoe = SideBrush.blob(PackedVector2Array([
		Vector2(x - 2, top), Vector2(x - half * 0.88, middle), Vector2(x - half, end + 0.6), Vector2(x - half * 0.7, end + 2),
		Vector2(x + half * 0.7, end + 2), Vector2(x + half, end + 0.6), Vector2(x + half * 0.88, middle), Vector2(x + 2, top)]))
	_sole_line = PackedVector2Array([Vector2(x - 6, end + 1.8), Vector2(x + 6, end + 1.8)])
	_shoe_shade = PackedVector2Array([Vector2(x - 7, top - 2), Vector2(x - half * 0.35, top - 2), Vector2(x - half * 0.45, end + 3), Vector2(x - 7, end + 3)])
