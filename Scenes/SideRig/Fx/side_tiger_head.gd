class_name SideTigerHead
extends RefCounted
## The head of the tiger that leaps out with a spear's last thrust, looking
## right, about 90 wide around (0, 0). `gape` opens its jaws, 0 shut to 1
## roaring. In the dark only its eye, fangs and stripes glow.
## [codeblock]
## SideTigerHead.paint(canvas, 1.0)
## SideTigerHead.paint_glow(canvas, 0.4, 0.8)
## [/codeblock]

const FUR := Color("f58a2c")
const LIT := Color("ffc061")
const DEEP := Color("c2501f")
const PALE := Color("fff0cf")
const _MAW := Color("6d1524")
const _TONGUE := Color("e0525a")
const _TOOTH := Color("fffaf0")
const _NOSE := Color("7d2230")
const _IRIS := Color("ffe14d")
const _INK := SidePalette.INK
const _LINE: float = 2.6
const _TOOTH_LINE: float = 1.1
## Skull and jaw turn round this place.
const _HINGE := Vector2(-9.0, 6.0)
const _SKULL_TURN: float = -0.3
const _JAW_TURN: float = 0.62

const _JAW: PackedVector2Array = [Vector2(-16, 4), Vector2(-2, 8), Vector2(14, 11), Vector2(27, 9), Vector2(33, 11), Vector2(33, 18), Vector2(26, 23), Vector2(10, 24), Vector2(-6, 24), Vector2(-20, 18)]
const _JAW_FUR: PackedVector2Array = [Vector2(-18, 6), Vector2(-4, 10), Vector2(2, 18), Vector2(-4, 23), Vector2(-18, 18)]
const _LOW_FANG: PackedVector2Array = [Vector2(24, 11), Vector2(27, -3), Vector2(30.5, 10.5)]
const _LOW_TEETH: PackedFloat32Array = [6.0, 12.0, 18.0]
## Of each upper tooth: its root and how long it is.
const _TEETH: PackedVector3Array = [Vector3(31, -1, 15), Vector3(21, 1.6, 6), Vector3(14.5, 2.4, 5.4), Vector3(8, 3, 5)]
const _EAR: PackedVector2Array = [Vector2(-27, -26), Vector2(-31, -38), Vector2(-24, -44), Vector2(-14, -39), Vector2(-11, -29)]
const _EAR_INSIDE: PackedVector2Array = [Vector2(-24, -30), Vector2(-26, -37), Vector2(-22, -39.6), Vector2(-16, -35), Vector2(-15, -29)]
## Skull, bridge of the nose and the ruff on its cheek.
const _SKULL: PackedVector2Array = [
	Vector2(-36, -22), Vector2(-26, -30), Vector2(-12, -34), Vector2(2, -31), Vector2(12, -25), Vector2(24, -22), Vector2(36, -21), Vector2(42.5, -17), Vector2(42.5, -11), Vector2(40, -4), Vector2(35, 1.4), Vector2(26, 2.6), Vector2(14, 2),
	Vector2(4, 4.6), Vector2(-6, 9), Vector2(-12, 17), Vector2(-16, 11), Vector2(-23, 21), Vector2(-26, 12), Vector2(-35, 18), Vector2(-34, 4), Vector2(-44, 6), Vector2(-38, -6), Vector2(-46, -10),
]
const _FOREHEAD: PackedVector2Array = [Vector2(-24, -28), Vector2(-10, -32.4), Vector2(4, -29), Vector2(14, -23), Vector2(30, -20), Vector2(36, -19), Vector2(24, -16), Vector2(10, -19), Vector2(-8, -25)]
const _MUZZLE: PackedVector2Array = [Vector2(14, -8), Vector2(24, -12), Vector2(36, -9), Vector2(39, -5), Vector2(34, 0), Vector2(24, 1.4), Vector2(13, 0.6)]
const _CHEEK: PackedVector2Array = [Vector2(-6, -5), Vector2(4, -4), Vector2(2, 3), Vector2(-7, 7.4), Vector2(-12, 13), Vector2(-15, 8), Vector2(-22, 15), Vector2(-24, 7), Vector2(-31, 11), Vector2(-28, 0), Vector2(-16, -3)]
const _BROW: PackedVector2Array = [Vector2(-3, -23.5), Vector2(5, -23), Vector2(12, -18.6), Vector2(6, -19.4)]
const _NOSE_TIP: PackedVector2Array = [Vector2(35, -20.4), Vector2(41, -18.6), Vector2(43, -14.6), Vector2(40, -12.6), Vector2(36.4, -15)]
## Three corners each.
const _STRIPES: PackedVector2Array = [
	Vector2(-20, -31), Vector2(-15, -32), Vector2(-10, -22), Vector2(-9, -33), Vector2(-4, -33), Vector2(-3, -26), Vector2(-38, -18), Vector2(-36, -22), Vector2(-20, -16),
	Vector2(-41, -9), Vector2(-39, -13), Vector2(-22, -8), Vector2(-36, 1), Vector2(-37, -3), Vector2(-22, -1), Vector2(-13, -11), Vector2(-14, -15), Vector2(-4, -9),
	Vector2(-14, 4), Vector2(-16, 0), Vector2(-5, 1.4), Vector2(15, -21.6), Vector2(19, -21.4), Vector2(20, -15.6), Vector2(22, -20.8), Vector2(25, -20.6), Vector2(25.4, -16.4),
]
const _LIPS: PackedVector2Array = [Vector2(40, -12.6), Vector2(37, -7), Vector2(30, -5)]
const _WHISKERS: PackedVector2Array = [Vector2(21, -6.4), Vector2(25, -3.4), Vector2(28, -8)]
const _SOCKET: PackedVector2Array = [Vector2(-4, -21.4), Vector2(6, -20.4), Vector2(16, -13), Vector2(7, -10), Vector2(-1, -13)]
const _EYE: PackedVector2Array = [Vector2(2, -17.6), Vector2(11, -13.2), Vector2(6, -12), Vector2(2.4, -14)]
const _GLOW: PackedVector2Array = [Vector2(0, -20), Vector2(13, -13.4), Vector2(6, -11.4), Vector2(1, -14)]
const _GLOW_COLOR := Color("ff9a3d")
const _BACK_EDGE: PackedVector2Array = [Vector2(-27, -27), Vector2(-31, -38), Vector2(-24, -44), Vector2(-14, -39), Vector2(-10, -33.6), Vector2(2, -31), Vector2(12, -25), Vector2(24, -22), Vector2(36, -21)]
const _RUFF_EDGE: PackedVector2Array = [Vector2(4, 4.6), Vector2(-6, 9), Vector2(-12, 17), Vector2(-16, 11), Vector2(-23, 21), Vector2(-26, 12), Vector2(-35, 18), Vector2(-34, 4), Vector2(-44, 6), Vector2(-38, -6), Vector2(-46, -10)]


static func paint(canvas: ShapeCanvas, gape: float) -> void:
	var before := canvas.transform
	_turn(canvas, before, gape * 0.08)
	_paint_maw(canvas, gape)
	_turn(canvas, before, gape * _JAW_TURN)
	_shape(canvas, SideBrush.blob(_JAW), PALE, _LINE)
	canvas.fill(SideBrush.blob(_JAW_FUR), LIT)
	_shape(canvas, _LOW_FANG, _TOOTH, _TOOTH_LINE)
	for x: float in _LOW_TEETH:
		_shape(canvas, _get_low_tooth(x), _TOOTH, 0.8)
	_turn(canvas, before, gape * _SKULL_TURN)
	for tooth: Vector3 in _TEETH:
		_shape(canvas, _get_tooth(tooth), _TOOTH, _TOOTH_LINE)
	_shape(canvas, SideBrush.blob(_EAR), FUR, _LINE)
	canvas.fill(SideBrush.blob(_EAR_INSIDE), DEEP)
	_shape(canvas, _SKULL, FUR, _LINE)
	canvas.fill(SideBrush.blob(_FOREHEAD), LIT)
	canvas.fill(SideBrush.blob(_MUZZLE), PALE)
	canvas.fill(_CHEEK, PALE)
	canvas.fill(SideBrush.blob(_BROW), PALE)
	_paint_stripes(canvas, _INK)
	canvas.fill(SideBrush.blob(_NOSE_TIP), _NOSE)
	canvas.stroke(SideBrush.curve(_LIPS), false, _INK, 1.6)
	for at: Vector2 in _WHISKERS:
		canvas.fill(SideBrush.dot(at, 0.8), _INK)
	canvas.fill(_SOCKET, _INK)
	canvas.fill(_EYE, _IRIS)
	canvas.fill(SideBrush.ellipse(Vector2(6.4, -14.4), Vector2(0.9, 1.7)), _INK)
	canvas.transform = before


## What shows of it in the dark.
static func paint_glow(canvas: ShapeCanvas, gape: float, alpha: float) -> void:
	var before := canvas.transform
	_turn(canvas, before, gape * _JAW_TURN)
	canvas.fill(_LOW_FANG, Color(PALE, alpha))
	for x: float in _LOW_TEETH:
		canvas.fill(_get_low_tooth(x), Color(PALE, alpha))
	_turn(canvas, before, gape * _SKULL_TURN)
	for tooth: Vector3 in _TEETH:
		canvas.fill(_get_tooth(tooth), Color(PALE, alpha))
	_paint_stripes(canvas, Color(FUR, alpha))
	canvas.fill(SideBrush.blob(_NOSE_TIP), Color(FUR, alpha))
	canvas.stroke(_BACK_EDGE, false, Color(FUR, alpha), 1.6)
	canvas.stroke(_RUFF_EDGE, false, Color(FUR, alpha), 1.6)
	canvas.fill(_GLOW, Color(_GLOW_COLOR, alpha))
	canvas.fill(_EYE, Color(PALE, alpha))
	canvas.transform = before


static func _turn(canvas: ShapeCanvas, before: Transform2D, angle: float) -> void:
	canvas.transform = before * Transform2D(angle, _HINGE) * Transform2D(0.0, -_HINGE)


static func _shape(canvas: ShapeCanvas, points: PackedVector2Array, color: Color, line: float) -> void:
	canvas.stroke_behind(points, _INK, line * 2.0)
	canvas.fill(points, color)


static func _paint_maw(canvas: ShapeCanvas, gape: float) -> void:
	canvas.fill(SideBrush.blob([Vector2(-14, -4), Vector2(4, -2), Vector2(22, -2), Vector2(22.0 - gape * 2.0, 10.0 + gape * 14.0), Vector2(6, 12.0 + gape * 10.0), Vector2(-12, 12)]), _MAW)
	canvas.fill(SideBrush.blob([
		Vector2(-6, 8), Vector2(6, 7.0 + gape * 4.0), Vector2(20, 6.0 + gape * 9.0), Vector2(24, 9.0 + gape * 11.0), Vector2(14, 12.0 + gape * 11.0), Vector2(-4, 13.0 + gape * 5.0),
	]), _TONGUE)


static func _paint_stripes(canvas: ShapeCanvas, color: Color) -> void:
	for index: int in range(0, _STRIPES.size(), 3):
		canvas.fill(_STRIPES.slice(index, index + 3), color)


static func _get_low_tooth(x: float) -> PackedVector2Array:
	return [Vector2(x, 11.4), Vector2(x + 2.2, 6.6), Vector2(x + 4.6, 11.6)]


static func _get_tooth(tooth: Vector3) -> PackedVector2Array:
	const FANG: float = 9.0
	return [Vector2(tooth.x - 2.8, tooth.y - 2.0), Vector2(tooth.x + 2.8, tooth.y - 2.4), Vector2(tooth.x + (-1.4 if tooth.z > FANG else 0.0), tooth.y + tooth.z)]
