class_name PlaceParts
extends RefCounted
## Things that several places share, drawn with a StageBrush on their feet at
## (x, y). Colours come in already lit.


## A thread, thin at both ends: a straw, a rope, a scratch.
static func sliver(b: StageBrush, from: Vector2, to: Vector2, width: float, color: Color) -> void:
	var out := (to - from).orthogonal().normalized() * width * 0.5
	b.poly(PackedVector2Array([from, from.lerp(to, 0.3) + out, from.lerp(to, 0.75) + out, to, from.lerp(to, 0.7) - out, from.lerp(to, 0.25) - out]), color)


## A spark or the tip of an incense stick: a hot point in its own light.
static func ember(b: StageBrush, at: Vector2, size: float, color: Color) -> void:
	b.blot(at, Vector2.ONE * size * 2.6, Color(color, 0.55), true)
	b.blot(at, Vector2.ONE * size * 0.8, color.lightened(0.35))


## A crack, a stream, a crease: along `path`, thin at both ends.
static func ribbon(b: StageBrush, path: PackedVector2Array, width: float, color: Color) -> void:
	var curve := ShapeCanvas.smooth(path, 5)
	var there := PackedVector2Array()
	var back := PackedVector2Array()
	for index: int in curve.size():
		var along := curve[mini(index + 1, curve.size() - 1)] - curve[maxi(index - 1, 0)]
		var out := along.orthogonal().normalized() * width * 0.5 * sin(PI * index / (curve.size() - 1.0))
		there.append(curve[index] + out)
		back.append(curve[index] - out)
	for index: int in curve.size() - 1:
		b.wash(PackedVector2Array([there[index], there[index + 1], back[index + 1], back[index]]), color)


## Light in the air around `at`.
static func glow(b: StageBrush, at: Vector2, radius: float, color: Color, strength: float = 0.05) -> void:
	b.blot(at, Vector2.ONE * radius, Color(color, minf(strength * 8.0, 1.0)), true)


## A flame with its light.
static func flame(b: StageBrush, at: Vector2, size: float) -> void:
	glow(b, at - Vector2(0, size * 0.8), size * 6.0, Color("ffa64d"), 0.035)
	b.poly(_tongue(at, size), Color("f07a2c"))
	b.poly(_tongue(at, size * 0.62), Color("ffc857"))
	b.poly(_tongue(at, size * 0.3), Color("fff0bd"))


static func _tongue(at: Vector2, size: float) -> PackedVector2Array:
	return ShapeCanvas.smooth(PackedVector2Array([at, at + Vector2(-0.52, -0.55) * size, at + Vector2(-0.18, -1.15) * size, at + Vector2(0.06, -1.9) * size, at + Vector2(0.28, -1.05) * size, at + Vector2(0.5, -0.5) * size, at]), 4)


## Heaped lobes on a flat base.
static func cloud(b: StageBrush, at: Vector2, size: float, color: Color) -> void:
	for lobe: Vector3 in [Vector3(-1.5, -0.1, 0.4), Vector3(-0.85, -0.32, 0.62), Vector3(0.0, -0.5, 0.86), Vector3(0.8, -0.3, 0.66), Vector3(1.45, -0.08, 0.42)]:
		b.disc(at + Vector2(lobe.x, lobe.y) * size, lobe.z * size, color)
	b.oval(at + Vector2(0, size * 0.12), Vector2(2.0, 0.34) * size, color)


static func boulder(b: StageBrush, x: float, y: float, half: float, tall: float, color: Color) -> void:
	var at := Vector2(x, y)
	b.poly(PackedVector2Array([at + Vector2(-half, 0), at + Vector2(-half * 0.86, -tall * 0.52), at + Vector2(-half * 0.4, -tall * 0.93), at + Vector2(half * 0.16, -tall), at + Vector2(half * 0.7, -tall * 0.66), at + Vector2(half, 0)]), color)
	b.poly(PackedVector2Array([at + Vector2(-half * 0.86, -tall * 0.52), at + Vector2(-half * 0.4, -tall * 0.93), at + Vector2(half * 0.16, -tall), at + Vector2(-half * 0.06, -tall * 0.6), at + Vector2(-half * 0.5, -tall * 0.36)]), color.lightened(0.11))
	b.poly(PackedVector2Array([at + Vector2(half * 0.16, -tall), at + Vector2(half * 0.7, -tall * 0.66), at + Vector2(half, 0), at + Vector2(half * 0.3, 0)]), color.darkened(0.13))


## Forked branches without a leaf.
static func bare_tree(b: StageBrush, x: float, y: float, tall: float, color: Color) -> void:
	_fork(b, Vector2(x, y), -PI / 2.0 + b.dice.randf_range(-0.12, 0.12), tall * 0.36, tall * 0.055, 5, color)
	b.poly(PackedVector2Array([Vector2(x - tall * 0.1, y + 1), Vector2(x - tall * 0.03, y - tall * 0.12), Vector2(x + tall * 0.03, y - tall * 0.12), Vector2(x + tall * 0.11, y + 1)]), color)


static func _fork(b: StageBrush, from: Vector2, angle: float, length: float, half: float, left: int, color: Color) -> void:
	var to := from + Vector2.from_angle(angle) * length
	var out := Vector2.from_angle(angle).orthogonal()
	if left == 0:
		b.poly(PackedVector2Array([from - out * half, from + out * half, to]), color)
		return
	b.poly(PackedVector2Array([from - out * half, from + out * half, to + out * half * 0.62, to - out * half * 0.62]), color)
	b.disc(to, half * 0.62, color)
	for side: float in [-1.0, 1.0]:
		_fork(b, to, angle + side * b.dice.randf_range(0.28, 0.72), length * b.dice.randf_range(0.6, 0.78), half * 0.6, left - 1, color)


## A bowed trunk with fronds that hang from its crown.
static func palm(b: StageBrush, x: float, y: float, tall: float, lean: float, trunk: Color, leaf: Color) -> void:
	const JOINTS: int = 12
	const FRONDS: int = 9
	var last := Vector2(x, y)
	for joint: int in range(1, JOINTS + 1):
		var s := float(joint) / JOINTS
		var at := Vector2(x + lean * s * s, y - tall * s)
		b.line(last, at, trunk.darkened(0.08 * (joint % 2)), lerpf(4.0, 2.2, s) * tall / 90.0)
		last = at
	for frond: int in FRONDS:
		var way := Vector2.from_angle(lerpf(-PI * 1.12, PI * 0.12, frond / float(FRONDS - 1)))
		var reach := tall * 0.42
		var middle := last + way * reach * 0.55 + Vector2(0, -reach * 0.1)
		var tip := last + way * reach + Vector2(0, reach * 0.42)
		var side := (tip - last).orthogonal().normalized() * reach * 0.1
		b.poly(ShapeCanvas.smooth(PackedVector2Array([last, middle + side, tip, middle - side, last]), 4), leaf.lightened(0.06 * (frond % 3)))
	for nut: int in 3:
		b.disc(last + Vector2(nut * 3.0 - 3.0, 3.0) * tall / 90.0, 2.4 * tall / 90.0, trunk.darkened(0.25))


## A clay jar with a cloth over its mouth.
## The same palm seen from above: a star of fronds over its shade.
static func palm_from_above(b: StageBrush, aerial: StageAerial, at: Vector2, tall: float, trunk: Color, leaf: Color) -> void:
	const FRONDS: int = 9
	aerial.shade(b, at, tall * 0.34)
	var top := at + Vector2(tall * 0.12, -tall * 0.8 * aerial.upright)
	b.line(at, top, trunk, tall * 0.05)
	for frond: int in FRONDS:
		var way := Vector2.from_angle(TAU * frond / FRONDS + 0.2) * Vector2(1.0, maxf(aerial.lying, 0.6))
		var tip := top + way * tall * 0.42 + Vector2(0, tall * 0.08 * aerial.upright)
		sliver(b, top, tip, tall * 0.13, leaf.darkened(0.12 * (frond % 2)))
	b.oval(top, Vector2.ONE * tall * 0.035, trunk.darkened(0.2))


static func jar(b: StageBrush, x: float, y: float, size: float, color: Color, cloth: Color) -> void:
	var at := Vector2(x, y)
	b.poly(ShapeCanvas.smooth(PackedVector2Array([at + Vector2(-0.34, 0) * size, at + Vector2(-0.56, -0.5) * size, at + Vector2(-0.34, -0.92) * size, at + Vector2(0.34, -0.92) * size, at + Vector2(0.56, -0.5) * size, at + Vector2(0.34, 0) * size, at + Vector2(-0.34, 0) * size]), 5), color)
	b.poly(ShapeCanvas.smooth(PackedVector2Array([at + Vector2(0.12, -0.05) * size, at + Vector2(0.36, -0.5) * size, at + Vector2(0.16, -0.9) * size, at + Vector2(0.34, -0.9) * size, at + Vector2(0.55, -0.5) * size, at + Vector2(0.33, -0.02) * size, at + Vector2(0.12, -0.05) * size]), 5), color.darkened(0.16))
	b.oval(at + Vector2(0, -0.98) * size, Vector2(0.36, 0.17) * size, cloth)
	b.quad(x - 0.32 * size, y - 0.95 * size, 0.64 * size, 0.09 * size, cloth.darkened(0.25))


static func table(b: StageBrush, x: float, y: float, half: float, tall: float, wood: Color) -> void:
	for side: float in [-1.0, 1.0]:
		b.quad(x + side * half * 0.84 - 1.2, y - tall, 2.4, tall, wood.darkened(0.2))
	b.quad(x - half * 0.84, y - tall + 3.5, half * 1.68, 2.0, wood.darkened(0.28))
	b.quad(x - half, y - tall - 1.0, half * 2.0, 3.0, wood)
	b.quad(x - half, y - tall - 1.0, half * 2.0, 0.9, wood.lightened(0.12))


## An opening with crossed bars; `inside` is the light behind them.
static func lattice(b: StageBrush, area: Rect2, columns: int, rows: int, wood: Color, inside: Color) -> void:
	const FRAME: float = 2.2
	b.quad(area.position.x - FRAME, area.position.y - FRAME, area.size.x + FRAME * 2.0, area.size.y + FRAME * 2.0, wood)
	b.quad(area.position.x, area.position.y, area.size.x, area.size.y, inside)
	for column: int in range(1, columns):
		b.quad(area.position.x + area.size.x * column / columns - 0.4, area.position.y, 0.8, area.size.y, wood)
	for row: int in range(1, rows):
		b.quad(area.position.x, area.position.y + area.size.y * row / rows - 0.4, area.size.x, 0.8, wood)


## What a window lets in: the day, or the dark.
static func get_window_light(b: StageBrush) -> Color:
	return b.light.sky_low.lerp(Color("fff1c9"), 0.4) if b.light.stars < 0.5 else b.light.sky_low.darkened(0.15)


## Light that falls through a window to the floor, by day.
static func paint_beam(b: StageBrush, top: Vector2, wide: float, lean: float) -> void:
	if b.light.stars > 0.5:
		return
	b.wash(PackedVector2Array([top, top + Vector2(wide, 0), Vector2(top.x + wide * 1.5 + lean, 30), Vector2(top.x + lean, 30)]), Color(b.light.disc, 0.09))


## Several roofs over each other, each smaller than the one below.
static func pagoda(b: StageBrush, x: float, y: float, half: float, tiers: int, wall: Color, roof: Color) -> void:
	var up := y
	var wide := half
	for tier: int in tiers:
		var high := half * (0.62 if tier > 0 else 0.8)
		b.quad(x - wide * 0.62, up - high, wide * 1.24, high, wall)
		for door: float in [-0.32, 0.0, 0.32]:
			b.quad(x + door * wide - wide * 0.08, up - high * 0.72, wide * 0.16, high * 0.72, wall.darkened(0.35))
		b.roof(x, up - high * 0.94, wide, half * 0.34, roof)
		up -= high + half * 0.24
		wide *= 0.8
	b.quad(x - 0.5, up - half * 0.42, 1.0, half * 0.5, roof)
	b.disc(Vector2(x, up - half * 0.2), half * 0.07, roof.lightened(0.2))


static func boat(b: StageBrush, x: float, y: float, half: float, wood: Color) -> void:
	b.poly(ShapeCanvas.smooth(PackedVector2Array([Vector2(x - half, y - half * 0.34), Vector2(x - half * 0.62, y), Vector2(x + half * 0.62, y), Vector2(x + half, y - half * 0.4)]), 5), wood)
	b.poly(PackedVector2Array([Vector2(x - half, y - half * 0.36), Vector2(x + half, y - half * 0.42), Vector2(x + half * 0.9, y - half * 0.26), Vector2(x - half * 0.9, y - half * 0.22)]), wood.lightened(0.14))


## A burning torch on a wall.
static func torch(b: StageBrush, x: float, y: float) -> void:
	b.poly(PackedVector2Array([Vector2(x - 2.2, y - 6), Vector2(x + 2.2, y - 6), Vector2(x + 1.0, y + 8), Vector2(x - 1.0, y + 8)]), b.light.lit(Palette.WOOD).darkened(0.25))
	b.quad(x - 2.8, y - 6.6, 5.6, 1.8, Color("4a4038"))
	flame(b, Vector2(x, y - 6), 5.4)
