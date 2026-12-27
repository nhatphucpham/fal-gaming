class_name SideRags
extends RefCounted
## What worn clothes have that others lack: torn edges and patches sewn on
## by hand.

## The three patches: ochre, brick and moss.
const PATCHES: Array[Color] = [Color("c08a4c"), Color("8d5648"), Color("6f7f5c")]


## The end of a sleeve or trouser leg at `at`, `half` wide to each side,
## torn into uneven teeth up to `long`. The same `seed` tears alike.
static func tear(at: Vector2, way: Vector2, half: float, seed: int, long: float) -> PackedVector2Array:
	const TEETH: int = 6
	const INSIDE: float = -3.2
	var place := Transform2D(way, way.orthogonal() * -1.0, at)
	var out := PackedVector2Array([Vector2(INSIDE, -half), Vector2(0.0, -half)])
	for index: int in TEETH + 1:
		out.append(Vector2(0.2 if index % 2 == 1 else 0.7 + long * noise(seed + index), lerpf(-half, half, float(index) / TEETH)))
	out.append_array([Vector2(0.0, half), Vector2(INSIDE, half)])
	return place * out


## A patch on `cloth`, `size` half its measures, along `way`, with stitches.
static func sew(brush: SideBrush, cloth: PackedVector2Array, at: Vector2, way: Vector2, size: Vector2, color: Color) -> void:
	const STITCHES: int = 3
	if brush.is_plain:
		return
	var box := Transform2D(way.orthogonal(), way, at) * PackedVector2Array([Vector2(-size.x, -size.y), Vector2(size.x * 1.1, -size.y * 0.9), Vector2(size.x * 0.9, size.y), Vector2(-size.x, size.y * 1.1)])
	brush.canvas.push_clip(cloth)
	brush.fill(box, color)
	for corner: int in box.size():
		var from := box[corner]
		var to := box[(corner + 1) % box.size()]
		for stitch: int in STITCHES:
			brush.trim(PackedVector2Array([from.lerp(to, (stitch + 0.15) / STITCHES), from.lerp(to, (stitch + 0.7) / STITCHES)]), SideBrush.INK, 0.6)
	brush.canvas.pop_clip(1)


## 0..1, always the same for the same number.
static func noise(number: float) -> float:
	var value := sin(number * 91.7 + 4.1) * 9371.3
	return value - floorf(value)
