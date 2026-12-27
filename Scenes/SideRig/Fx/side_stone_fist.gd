class_name SideStoneFist
extends RefCounted
## A fist of rock taller than a man that follows the fighter's last blow,
## stops, cracks and falls to pieces.
## [codeblock]
## SideStoneFist.paint(canvas, SideFx.new(&"giant", Vector2(-88.0, -62.0)), false)
## [/codeblock]

const ZOOM: float = 1.6
const BREAK: float = 21.0
const _WRIST: PackedVector2Array = [Vector2(-40, -12), Vector2(-28, -14), Vector2(-14, -15), Vector2(-14, 15), Vector2(-27, 13), Vector2(-38, 15), Vector2(-35, 4)]
const _FIST: PackedVector2Array = [Vector2(-19, -16), Vector2(-6, -21), Vector2(8, -22), Vector2(12, -10), Vector2(12, 10), Vector2(8, 20), Vector2(-6, 20), Vector2(-16, 16), Vector2(-21, 4)]
const _FIST_LIT: PackedVector2Array = [Vector2(-19, -16), Vector2(-6, -21), Vector2(8, -22), Vector2(2, -14), Vector2(-13, -10)]
const _FIST_DARK: PackedVector2Array = [Vector2(-20, 6), Vector2(-6, 11), Vector2(8, 20), Vector2(-6, 20), Vector2(-16, 16)]
const _THUMB: PackedVector2Array = [Vector2(-16, 8), Vector2(-8, 1), Vector2(2, 2.6), Vector2(12, -1), Vector2(17, 2.6), Vector2(16, 8), Vector2(8, 11.4), Vector2(-2, 14.6), Vector2(-12, 15)]
## Of each bent finger: how far it reaches and where it begins.
const _FINGERS: Array[Vector2] = [Vector2(21, -22), Vector2(24.5, -11.4), Vector2(24, -0.8), Vector2(20, 9.6)]
## Start and way of the cracks.
const _CRACKS: Array[Vector4] = [Vector4(22, -4, -34, -10), Vector4(19, 13, -36, 2), Vector4(-4, -21, -8, 30)]


static func paint(canvas: ShapeCanvas, fx: SideFx, is_front: bool) -> void:
	if is_front:
		return
	var side := -1.0 if fx.towards < 0.0 else 1.0
	var gone := -46.0 * (1.0 - SideKeys.ease_value("o", (fx.age + 1.0) / 4.0)) if fx.age < 3.0 else (fx.age - 3.0) * 0.3
	if fx.age >= BREAK:
		_paint_rubble(canvas, fx, side, gone)
		return
	var before := canvas.transform
	var shiver := sin(fx.age * 2.7) * 0.9 if fx.age > 14.0 else 0.0
	canvas.transform = before * Transform2D(Vector2(side * ZOOM, 0.0), Vector2(0.0, ZOOM), Vector2(side * gone, shiver))
	SideStone.paint_shape(canvas, _WRIST, SideStone.DARK)
	SideStone.paint_shape(canvas, _FIST, SideStone.BASE, 3.0)
	canvas.fill(_FIST_LIT, SideStone.LIT)
	canvas.fill(_FIST_DARK, SideStone.DARK)
	for finger: Vector2 in _FINGERS:
		_paint_finger(canvas, finger.x, finger.y)
	SideStone.paint_shape(canvas, _THUMB, SideStone.LIT, 2.2)
	for index: int in _CRACKS.size():
		var crack := _CRACKS[index]
		var points := SideStone.make_crack(Vector2(crack.x, crack.y), Vector2(crack.z, crack.w), 6, index * 9 + 2, 2.4)
		SideStone.paint_crack(canvas, points, (fx.age - 8.0) / 11.0, 0.9)
	canvas.transform = before


static func _paint_finger(canvas: ShapeCanvas, x: float, y: float) -> void:
	SideStone.paint_shape(canvas, [Vector2(4, y + 1), Vector2(8, y), Vector2(x - 4, y), Vector2(x, y + 3.4), Vector2(x - 0.4, y + 7.4), Vector2(x - 4, y + 10.4), Vector2(6, y + 10.4), Vector2(4, y + 8)], SideStone.BASE, 2.0)
	canvas.fill([Vector2(8, y), Vector2(x - 4, y), Vector2(x, y + 3.4), Vector2(x - 5, y + 3.6), Vector2(7, y + 3.2)], SideStone.LIT)


static func _paint_rubble(canvas: ShapeCanvas, fx: SideFx, side: float, gone: float) -> void:
	for index: int in 22:
		var number := 300.0 + index * 3.7
		var shard := SideStone.Shard.new()
		shard.from = Vector2(side * (gone + 4.0 + (SideFx.scatter(number) - 0.5) * 62.0), (SideFx.scatter(number + 1.0) - 0.5) * 60.0)
		shard.speed = Vector2(side * (0.3 + SideFx.scatter(number + 3.0) * 2.4), -3.4 * SideFx.scatter(number + 4.0))
		shard.size = 1.75
		SideStone.paint_shard(canvas, shard, fx.age - BREAK, -fx.at.y, number)
