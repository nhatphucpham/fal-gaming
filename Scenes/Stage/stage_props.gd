class_name StageProps
extends RefCounted
## Things that stand in the places of the stage, drawn with a StageBrush on
## the feet line at `x`: StagePlaces sets them side by side, StageAvenue
## along a road that runs away from us.

const STONE := Color("8a867d")


static func tent(b: StageBrush, x: float) -> void:
	var canvas := b.light.lit(Palette.PAPER_DARK)
	b.poly(PackedVector2Array([Vector2(x - 31, -4), Vector2(x - 5, -50), Vector2(x + 5, -50), Vector2(x + 31, -4)]), canvas)
	b.poly(PackedVector2Array([Vector2(x + 5, -50), Vector2(x + 31, -4), Vector2(x + 13, -4)]), canvas.darkened(0.14))
	b.poly(PackedVector2Array([Vector2(x - 8, -4), Vector2(x, -36), Vector2(x + 8, -4)]), b.light.near.darkened(0.4))
	b.line(Vector2(x, -50), Vector2(x, -74), b.light.lit(Palette.WOOD), 1.4)
	b.poly(PackedVector2Array([Vector2(x, -74), Vector2(x + 17, -69), Vector2(x + 12, -65), Vector2(x + 16, -60), Vector2(x, -62)]), b.light.lit(Palette.VERMILION))


static func house(b: StageBrush, x: float) -> void:
	b.quad(x - 24, -38, 48, 38, b.light.lit(Color("c9ae84")))
	for beam: float in [-24.0, -9.0, 9.0, 22.5]:
		b.quad(x + beam, -38, 1.8, 38, b.light.lit(Palette.WOOD).darkened(0.2))
	b.quad(x - 7, -28, 14, 28, b.light.near.darkened(0.3))
	b.quad(x + 12, -28, 8, 9, Color("ffcf7a") if b.light.stars > 0.2 else b.light.near)
	b.roof(x, -34, 36, 22, b.light.lit(Color("7d5a3c")))


static func broken_column(b: StageBrush, x: float, tall: float) -> void:
	var stone := b.light.lit(STONE)
	b.quad(x - 7, -tall, 14, tall, stone)
	b.quad(x + 2, -tall, 5, tall, stone.darkened(0.16))
	b.quad(x - 10, -6, 20, 6, stone.darkened(0.1))
	b.poly(PackedVector2Array([Vector2(x - 7, -tall + 1), Vector2(x - 2, -tall - 6), Vector2(x + 2, -tall - 1), Vector2(x + 7, -tall + 1)]), stone)


static func palace_column(b: StageBrush, x: float) -> void:
	b.quad(x - 10, -330, 20, 332, b.light.lit(Color("a8382a")))
	b.quad(x + 3, -330, 7, 332, b.light.lit(Color("842a20")))
	b.quad(x - 12, -10, 24, 12, b.light.lit(Color("bfa77c")))


## A lantern on a post, for the side of a road.
static func road_lantern(b: StageBrush, x: float) -> void:
	b.quad(x - 0.9, -46, 1.8, 46, b.light.lit(Palette.WOOD))
	b.line(Vector2(x, -45), Vector2(x + 7, -45), b.light.lit(Palette.WOOD), 1.4)
	b.lantern(x + 7, -35)


static func banner(b: StageBrush, x: float) -> void:
	b.quad(x - 0.8, -92, 1.6, 92, b.light.lit(Palette.WOOD))
	b.poly(PackedVector2Array([Vector2(x + 1, -90), Vector2(x + 17, -90), Vector2(x + 17, -44), Vector2(x + 9, -50), Vector2(x + 1, -44)]), b.light.lit(Palette.VERMILION))
	b.quad(x + 1, -88, 16, 2, b.light.lit(Palette.GOLD))


static func fence(b: StageBrush, x: float) -> void:
	for post: float in [-16.0, 0.0, 16.0]:
		b.quad(x + post - 0.8, -13, 1.6, 13, b.light.lit(Palette.WOOD))
	b.quad(x - 18, -10.5, 36, 1.2, b.light.lit(Palette.WOOD))


static func bush(b: StageBrush, x: float, size: float, color: Color) -> void:
	for lobe: Vector3 in [Vector3(-0.7, -0.5, 0.62), Vector3(0.7, -0.45, 0.58), Vector3(0.0, -0.8, 0.8)]:
		b.disc(Vector2(x + lobe.x * size, lobe.y * size), lobe.z * size, color)
	b.disc(Vector2(x - 0.15 * size, -1.05 * size), 0.42 * size, color.lightened(0.08))


static func rock(b: StageBrush, x: float, size: float, color: Color) -> void:
	b.poly(PackedVector2Array([Vector2(x - size, 0), Vector2(x - size * 0.7, -size * 0.7), Vector2(x - size * 0.1, -size), Vector2(x + size * 0.6, -size * 0.75), Vector2(x + size, 0)]), color)
	b.poly(PackedVector2Array([Vector2(x - size * 0.7, -size * 0.7), Vector2(x - size * 0.1, -size), Vector2(x + size * 0.1, -size * 0.55), Vector2(x - size * 0.4, -size * 0.35)]), color.lightened(0.12))


static func reeds(b: StageBrush, x: float) -> void:
	for index: int in 9:
		var foot := x + b.dice.randf_range(-13, 13)
		var tip := Vector2(foot + b.dice.randf_range(-5, 7), -b.dice.randf_range(16, 38))
		b.line(Vector2(foot, 1), tip, b.light.near, 0.9)
		b.oval(tip, Vector2(1.2, 3.6), b.light.lit(Color("a07a4c")))


static func bamboo(b: StageBrush, x: float, y: float, width: float, color: Color) -> void:
	var lean := b.dice.randf_range(-10, 10)
	var from := Vector2(x, y)
	for joint: int in 13:
		var to := Vector2(x + lean * pow((joint + 1) / 13.0, 2.0) * 2.0, y - (joint + 1) * 24.0)
		b.line(from + Vector2(0, -0.6), to, color, width)
		b.line(to + Vector2(-width * 0.7, 0), to + Vector2(width * 0.7, 0), color.darkened(0.25), 0.8)
		if joint > 2 and joint % 2 == 0:
			for leaf: int in 3:
				var tip := to + Vector2.from_angle(b.dice.randf_range(0.2, 2.9)) * b.dice.randf_range(9, 17)
				var side := (tip - to).orthogonal().normalized() * 1.5
				b.poly(PackedVector2Array([to, to.lerp(tip, 0.4) + side, tip, to.lerp(tip, 0.4) - side]), color.lightened(0.06))
		from = to
