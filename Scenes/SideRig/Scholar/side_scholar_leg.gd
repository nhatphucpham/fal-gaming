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
var side: int
## Shapes that lie in the gown's shadow.
var shapes: Array[PackedVector2Array] = []

var _brush: SideBrush
var _s: SideSubject
var _deep: float
var _has_boots: bool
var _is_fine: bool ## Boots of a leading man, cut in one with the foot.
var _shoe: PackedVector2Array
var _sole_line: PackedVector2Array
var _shoe_shade: PackedVector2Array


## `deep`: how far behind the other leg it is, 0..1.
func _init(brush: SideBrush, subject: SideSubject, of_side: int, deep: float) -> void:
	_brush = brush
	_s = subject
	side = of_side
	_deep = deep
	_has_boots = _s.look.outfit == SideLook.Outfit.TUNIC if _s.look.costume == null else _s.look.costume.has_boots
	if _s.is_lead and _s.look.costume == null:
		_has_boots = true
	hip = _s.joint(SideRig.HIP, side)
	knee = _s.joint(SideRig.KN, side)
	ankle = _s.joint(SideRig.AN, side)
	_is_fine = _s.is_lead and _has_boots
	var cuff := knee.lerp(ankle, 1.0 if _is_fine else _CUFF)
	if _s.is_full:
		_shape_shoe_ahead()
		shapes = [SideTube.make(knee.lerp(hip, 0.2), knee.lerp(ankle, 0.3), cuff, Vector3(4.2, 4.4, 3.1), 0.0) if _s.is_lead else SideBrush.limb(knee, cuff, 4.1, 3.7, 0.4), SideBrush.limb(hip.lerp(knee, 0.2 if _is_fine else _FROM), knee,  4.6 if not _is_fine else 3.9, 4.1 if not _is_fine else 4.4, 0.2)]
	else:
		_shape_shoe()
		shapes = [SideTube.make(hip.lerp(knee, 0.2 if _is_fine else _FROM), knee, cuff, Vector3( 4.6, 4.4, 3.1), 0.4, Vector2(0.2, 0.75)) if _s.is_lead else SideTube.make(hip.lerp(knee, 0.2 if _is_fine else _FROM), knee, cuff, Vector3(4.7, 3.6, 3.0))]


func paint() -> void:
	var cloth := _s.colors[SidePalette.PANTS].lerp(_s.colors[SidePalette.PANTS_FAR], _deep)
	var dark := _s.colors[SidePalette.PANTS_DARK].lerp(_s.colors[SidePalette.PANTS_FAR_DARK], _deep)
	if not _is_fine:
		_paint_shoe()
	if _is_fine:
		cloth = cloth.lerp(_s.colors[SidePalette.COAT_DARK], 0.5)
		dark = dark.lerp(_s.colors[SidePalette.COAT_DARK], 0.65)
	for index: int in shapes.size():
		_brush.add(shapes[index], cloth)
		if index == 0:
			_brush.shade_area(SideSubject.form(knee, knee.lerp(ankle, _CUFF), 4.0, 3.4), dark)
	_brush.flush()
	if _is_fine:
		_paint_fine_boot()
		return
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


# Shaft and foot in one piece, a folded cuff on top, a thin sole.
func _paint_fine_boot() -> void:
	const TOP: float = 0.3
	const CUFF: float = 0.12
	var along := (ankle - knee).normalized()
	var out := along.orthogonal() * 9.0
	var top := knee.lerp(ankle, TOP)
	var leather := _s.colors[SidePalette.BOOT].lerp(_s.colors[SidePalette.COAT_DARK], 0.55).darkened(0.18).lerp(SideBrush.INK, _deep * 0.35)
	var shaft := Geometry2D.intersect_polygons(shapes[0], PackedVector2Array([top + out, ankle + along * 4.0 + out, ankle + along * 4.0 - out, top - out]))
	if shaft.is_empty():
		_paint_shoe()
		return
	var boot := SideBrush.join([shaft[0], _shoe])[0]
	_brush.draw(boot, leather)
	if _s.is_plain:
		return
	_brush.shade_edge(boot, leather.lerp(SideBrush.INK, 0.4), Vector2(1.7, -0.4))
	_brush.canvas.push_clip(boot)
	_brush.trim(_sole_line, _s.colors[SidePalette.SOLE].darkened(0.35), 0.9)
	var fold := knee.lerp(ankle, TOP + CUFF)
	_brush.trim(PackedVector2Array([fold + out, fold - out]), SideBrush.INK, 0.7)
	_brush.trim(PackedVector2Array([fold - along * 0.8 + out, fold - along * 0.8 - out]), _s.colors[SidePalette.TRIM_LIGHT], 0.5)
	if not _s.is_full:
		var ahead := Vector2(_s.frame.face, 0.0)
		for line: float in [0.86, 0.94]:
			var at := knee.lerp(ankle, line)
			_brush.trim(SideBrush.curve(PackedVector2Array([at + ahead * 3.2, at + ahead * 1.2 + along * 0.9, at - ahead * 0.8 + along * 0.5])), leather.lerp(SideBrush.INK, 0.5), 0.55)
	_brush.canvas.pop_clip(1)


func _shape_shoe() -> void:
	var body := _s.frame.body
	var place := Transform2D((_s.joint(SideRig.TOE, side) - ankle) / body.foot, (_s.joint(SideRig.SOLE, side) - ankle) / body.ankle, ankle)
	var low := body.ankle
	_shoe = SideBrush.blob(place * PackedVector2Array([Vector2(-2.6, -1), Vector2(-3, 1.8), Vector2(-2.2, low), Vector2(3.4, low), Vector2(7.6, low - 0.1), Vector2(8.2, 0.7), Vector2(5, -0.2), Vector2(2.4, -1.4)]))
	if _is_fine:
		_shoe = SideBrush.blob(place * PackedVector2Array([Vector2(-3.2, -2.0), Vector2(-3.7, 1.2), Vector2(-3.4, low), Vector2(3.6, low), Vector2(9.2, low), Vector2(10.4, 1.7), Vector2(7.8, 0.1), Vector2(4.2, -1.6), Vector2(3.0, -3.0)]))
	_sole_line = place * PackedVector2Array([Vector2(-7, low - 0.2), Vector2(11, low - 0.2)])
	_shoe_shade = place * PackedVector2Array([Vector2(-6, 1.3), Vector2(1, 1.7), Vector2(10, 2), Vector2(10, 6), Vector2(-6, 6)])


# From front and back: round, longer when the toes point at us.
func _shape_shoe_ahead() -> void:
	var top := ankle.y - 1.0
	var end := maxf(ankle.y + 1.9, _s.joint(SideRig.TOE, side).y + 0.9) if _s.is_front else maxf(ankle.y + 1.5, _s.joint(SideRig.SOLE, side).y - 1.0)
	var half := (3.5 if _s.is_front else 3.1) * (1.24 if _is_fine else 1.0)
	var x := ankle.x
	var middle := (top + end) / 2.0
	_shoe = SideBrush.blob(PackedVector2Array([
		Vector2(x - 2, top), Vector2(x - half * 0.88, middle), Vector2(x - half, end + 0.6), Vector2(x - half * 0.7, end + 2),
		Vector2(x + half * 0.7, end + 2), Vector2(x + half, end + 0.6), Vector2(x + half * 0.88, middle), Vector2(x + 2, top)]))
	if _is_fine:
		_shoe = SideBrush.join([_shoe, SideBrush.limb(Vector2(x, top - 1.0), Vector2(x, middle), 3.1, half * 0.85)])[0]
	_sole_line = PackedVector2Array([Vector2(x - 6, end + 1.8), Vector2(x + 6, end + 1.8)])
	_shoe_shade = PackedVector2Array([Vector2(x - 7, top - 2), Vector2(x - half * 0.35, top - 2), Vector2(x - half * 0.45, end + 3), Vector2(x - 7, end + 3)])
