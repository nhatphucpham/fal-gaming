class_name BeastTube
extends RefCounted
## A limb, neck or tail: a smooth chain with its own thickness at every
## point and round ends. Its left side is the back of a leg and the underside
## of a neck, away from the light.
## [codeblock]
## var neck := BeastTube.new(points, [16.0, 11.0, 8.0], 6)
## pen.fill(neck.outline, coat.base)
## [/codeblock]

const _CAP: PackedFloat32Array = [PI / 6.0, PI / 3.0, PI / 2.0, PI * 2.0 / 3.0, PI * 5.0 / 6.0]
const _THINNEST: float = 0.2

var spine: PackedVector2Array
var radii := PackedFloat32Array()
var left: PackedVector2Array
var right: PackedVector2Array
var outline: PackedVector2Array


## `steps`: points per span of `points`.
func _init(points: PackedVector2Array, thickness: PackedFloat32Array, steps: int = 5) -> void:
	spine = ShapeCanvas.smooth(points, steps) if steps > 1 else points
	radii = _smooth_radii(thickness, steps) if steps > 1 else thickness
	left = ShapeCanvas.offset(spine, radii)
	right = left.duplicate()
	for index: int in spine.size():
		right[index] = spine[index] * 2.0 - left[index]
	outline = left.duplicate()
	_add_cap(-1, left[-1])
	var back := right.duplicate()
	back.reverse()
	outline.append_array(back)
	_add_cap(0, right[0])


func size() -> int:
	return spine.size()


## Beside point `index`: `share` 1 is the left edge, -1 the right one.
func at(index: int, share: float) -> Vector2:
	index = clampi(index, 0, spine.size() - 1)
	return spine[index].lerp(left[index], share)


## The same between two points.
func between(index: float, share: float) -> Vector2:
	var whole := floori(index)
	return at(whole, share).lerp(at(whole + 1, share), index - whole)


## Along the tube at one side, from point `first` to `last`.
func edge(share: float, first: int, last: int) -> PackedVector2Array:
	var out := PackedVector2Array()
	for index: int in range(first, last + 1):
		out.append(at(index, share))
	return out


## The part between two sides.
func strip(from_share: float, to_share: float, first: int = 0, last: int = -1) -> PackedVector2Array:
	last = spine.size() - 1 if last < 0 else last
	var back := edge(to_share, first, last)
	back.reverse()
	return edge(from_share, first, last) + back


## Shade along the left side, up to `share`, pointed at both ends over
## `lead` and `trail` points; it starts at `rim`.
func taper(share: float, first: int, last: int, lead: float = 6.0, trail: float = 1.0, rim: float = 1.15) -> PackedVector2Array:
	var inner := PackedVector2Array()
	for index: int in range(last, first - 1, -1):
		var weight := minf(smoothstep(0.0, 1.0, (index - first) / lead), smoothstep(0.0, 1.0, (last - index + trail * 0.4) / trail))
		inner.append(at(index, lerpf(rim, share, weight)))
	return edge(1.5, first, last) + inner


## A slice of this tube, thicker by `by`.
func grown(first: int, last: int, by: PackedFloat32Array) -> BeastTube:
	var thick := PackedFloat32Array()
	for index: int in range(first, last):
		thick.append(radii[index] + by[index - first])
	return BeastTube.new(spine.slice(first, last), thick, 1)


## Rounds the outline's sharp bends and resolves where it crosses itself, so
## it can be used to clip.
func round_off() -> void:
	const STEPS: int = 2
	const HAIR: float = 0.02
	var ring := outline.duplicate()
	ring.append_array(outline.slice(0, 2))
	ring.insert(0, outline[-1])
	var curve := ShapeCanvas.smooth(ring, STEPS)
	var largest := PackedVector2Array()
	for part: PackedVector2Array in Geometry2D.offset_polygon(curve.slice(STEPS, curve.size() - STEPS - 1), HAIR):
		if part.size() > largest.size():
			largest = part
	outline = largest


static func _smooth_radii(thickness: PackedFloat32Array, steps: int) -> PackedFloat32Array:
	var raw := PackedVector2Array()
	for radius: float in thickness:
		raw.append(Vector2(radius, 0.0))
	var out := PackedFloat32Array()
	for point: Vector2 in ShapeCanvas.smooth(raw, steps):
		out.append(maxf(_THINNEST, point.x))
	return out


# A round end from `from`, a point on the outline, to the other side.
func _add_cap(index: int, from: Vector2) -> void:
	var center := spine[index]
	var arm := from - center
	for angle: float in _CAP:
		outline.append(center + arm.rotated(-angle))
