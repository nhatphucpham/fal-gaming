class_name SideStone
extends RefCounted
## The rocks stone effects are built from: a stone, a slab out of the
## ground, a glowing crack, flying debris. Ages are in frames.
## [codeblock]
## SideStone.paint_rock(canvas, Vector2(10.0, -4.0), 3.0, 7, 0.4)
## [/codeblock]

const BASE := Color("93806f")
const LIT := Color("bda88f")
const DARK := Color("5d4d4b")
const GLOW := Color("ff9a3d")
const CORE := Color("ffe3a6")
const SAND := Color("d79a58")
const DUST := Color("a58f9c")
const GRAVITY: float = 0.34


## Where one piece of debris starts and how it flies.
class Shard:
	extends RefCounted
	var from: Vector2
	var speed: Vector2
	var size: float = 1.0


static func paint_shape(canvas: ShapeCanvas, points: PackedVector2Array, color: Color, line: float = 2.4) -> void:
	canvas.stroke_behind(points, SideBrush.INK, line)
	canvas.fill(points, color)


## An angular stone with one lit side.
static func paint_rock(canvas: ShapeCanvas, at: Vector2, radius: float, seed_number: float, turn: float) -> void:
	if radius < 0.5:
		return
	var ring := PackedVector2Array()
	for index: int in 6:
		ring.append(at + Vector2.from_angle(turn + index * PI / 3.0) * radius * (0.78 + 0.4 * SideFx.scatter(seed_number + index)))
	paint_shape(canvas, ring, BASE, minf(2.4, radius * 0.8))
	canvas.fill([ring[3], ring[4], ring[5], at + Vector2(0.1, -0.1) * radius], LIT)


## Flies up, falls to `floor_y`, hops once and is gone.
static func paint_shard(canvas: ShapeCanvas, shard: Shard, age: float, floor_y: float, seed_number: float) -> void:
	var speed := shard.speed
	var landing := (-speed.y + sqrt(speed.y * speed.y + 2.0 * GRAVITY * maxf(0.0, floor_y - shard.from.y))) / GRAVITY
	var flown := minf(age, landing)
	var lain := maxf(0.0, age - landing)
	var radius := (1.5 + 3.0 * SideFx.scatter(seed_number + 2.0)) * shard.size * clampf(1.6 - lain / 12.0, 0.0, 1.0)
	var at := shard.from + speed * flown + Vector2(speed.x * 0.35 * minf(lain, 8.0), 0.5 * GRAVITY * flown * flown - sin(clampf(lain / 8.0, 0.0, 1.0) * PI) * 3.0)
	paint_rock(canvas, at, radius, seed_number, seed_number + flown * 0.16 * (-1.0 if speed.x < 0.0 else 1.0))


## A pointed slab bursts out of the ground at `x` and sinks back after
## `hold` frames. `size` is its width and height, `lean` its tilt.
static func paint_slab(canvas: ShapeCanvas, x: float, size: Vector2, lean: float, age: float, seed_number: float, hold: float = 22.0) -> void:
	var up := _get_slab_height(age, hold)
	if up <= 0.02:
		return
	var height := size.y * up
	var peak := 0.12 * (SideFx.scatter(seed_number) - 0.5)
	var place := Transform2D(Vector2(size.x, 0.0), Vector2(lean * height, -height), Vector2(x, 2.0))
	paint_shape(canvas, place * PackedVector2Array([Vector2(-0.5, 0.0), Vector2(-0.46, 0.45), Vector2(-0.2, 0.86), Vector2(peak, 1.0), Vector2(0.26, 0.74), Vector2(0.44, 0.38), Vector2(0.5, 0.0)]), BASE)
	canvas.fill(place * PackedVector2Array([Vector2(-0.5, 0.0), Vector2(-0.46, 0.45), Vector2(-0.2, 0.86), Vector2(peak, 1.0), Vector2(-0.1, 0.5), Vector2(-0.18, 0.0)]), DARK)
	canvas.fill(place * PackedVector2Array([Vector2(peak, 1.0), Vector2(0.26, 0.74), Vector2(0.12, 0.5)]), LIT)
	var cloud := 4.4 * clampf(1.0 - age / 16.0, 0.0, 1.0)
	if cloud > 0.1:
		for side: float in [-1.0, 1.0]:
			canvas.fill(SideBrush.dot(Vector2(x + side * (size.x * 0.5 + age * 0.7), -1.0), cloud), DUST)


static func _get_slab_height(age: float, hold: float) -> float:
	if age < 0.0:
		return 0.0
	if age < 4.0:
		return 1.12 * SideKeys.ease_value("o", age / 4.0)
	if age < hold:
		return 1.0 + 0.12 * maxf(0.0, 1.0 - (age - 4.0) / 4.0)
	return 1.0 - SideKeys.ease_value("i", clampf((age - hold) / 14.0, 0.0, 1.0))


## A crooked line of `steps` pieces along `way`.
static func make_crack(from: Vector2, way: Vector2, steps: int, seed_number: float, sway: float) -> PackedVector2Array:
	var points := PackedVector2Array()
	var side := way.normalized().orthogonal()
	for index: int in steps + 1:
		var out := 0.0 if index == 0 else (1.0 if index % 2 == 1 else -1.0) * sway * (0.4 + 0.6 * SideFx.scatter(seed_number + index))
		points.append(from + way * index / steps - side * out)
	return points


## `share` of the crack is open, glowing inside.
static func paint_crack(canvas: ShapeCanvas, points: PackedVector2Array, share: float, width: float) -> void:
	var reach := clampf(share, 0.0, 1.0) * (points.size() - 1)
	var open := points.slice(0, floori(reach) + 1)
	if reach < points.size() - 1:
		open.append(points[floori(reach)].lerp(points[floori(reach) + 1], fposmod(reach, 1.0)))
	if reach <= 0.05 or width <= 0.05:
		return
	canvas.stroke(open, false, SideBrush.INK, width * 2.6)
	canvas.stroke(open, false, GLOW, width * 1.4)
	canvas.stroke(open, false, CORE, width * 0.6)
