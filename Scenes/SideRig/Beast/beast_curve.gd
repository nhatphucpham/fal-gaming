class_name BeastCurve
extends RefCounted
## The maths animals are built with: profiles along a body, joints, closed
## curves, and the short path notation their heads are written in.
## [codeblock]
## var skull := BeastCurve.trace("M-5-8Q2-11.4 9-10L25-5Z")
## [/codeblock]

const _QUAD_STEPS: int = 10
const _SOFT_STEPS: int = 3

static var _traced: Dictionary[String, PackedVector2Array] = {}
static var _tokens := RegEx.create_from_string("[A-Za-z]|-?(?:\\d+\\.\\d+|\\d+|\\.\\d+)")


static func ease_both(t: float) -> float:
	return smoothstep(0.0, 1.0, t)


## The value at `t` of a curve through `points` (x rising).
static func profile(points: PackedVector2Array, t: float) -> float:
	var last := points.size() - 1
	var index := 0
	while index < last - 1 and points[index + 1].x < t:
		index += 1
	var from := points[index]
	var to := points[index + 1]
	var share := clampf((t - from.x) / (to.x - from.x), 0.0, 1.0)
	return cubic_interpolate(from.y, to.y, points[maxi(index - 1, 0)].y, points[mini(index + 2, last)].y, share)


## The middle joint of two bones from `from` to `to`; `bend` 1 brings it
## ahead, -1 behind.
static func joint(from: Vector2, to: Vector2, upper: float, lower: float, bend: float) -> Vector2:
	var reach := clampf(from.distance_to(to), absf(upper - lower) + 0.01, upper + lower - 0.01)
	var open := acos(clampf((upper * upper + reach * reach - lower * lower) / (2.0 * upper * reach), -1.0, 1.0))
	return from + Vector2.from_angle((to - from).angle() - open * bend) * upper


## A step of `length`; `angle` 0 is down and grows ahead.
static func hang(from: Vector2, length: float, angle: float) -> Vector2:
	return from + Vector2(sin(angle), cos(angle)) * length


static func hang_angle(from: Vector2, to: Vector2) -> float:
	return atan2(to.x - from.x, to.y - from.y)


## A smooth value through keys of [time, value], flat at both ends.
static func through(keys: PackedVector2Array, t: float) -> float:
	t = clampf(t, 0.0, 1.0)
	var last := keys.size() - 1
	var index := 0
	while index < last - 1 and t > keys[index + 1].x:
		index += 1
	var span := keys[index + 1].x - keys[index].x
	return hermite(keys[index].y, _slope(keys, index) * span, keys[index + 1].y, _slope(keys, index + 1) * span, (t - keys[index].x) / span)


static func _slope(keys: PackedVector2Array, index: int) -> float:
	if index <= 0 or index >= keys.size() - 1:
		return 0.0
	return (keys[index + 1].y - keys[index - 1].y) / (keys[index + 1].x - keys[index - 1].x)


static func hermite(from: float, from_slope: float, to: float, to_slope: float, t: float) -> float:
	var t2 := t * t
	var t3 := t2 * t
	return (2.0 * t3 - 3.0 * t2 + 1.0) * from + (t3 - 2.0 * t2 + t) * from_slope + (3.0 * t2 - 2.0 * t3) * to + (t3 - t2) * to_slope


## The smallest shape without hollows around `points`.
static func hull(points: PackedVector2Array) -> PackedVector2Array:
	var ring := Geometry2D.convex_hull(points)
	ring.remove_at(ring.size() - 1)
	return ring


## `points` pushed `by` away from their middle.
static func grown(points: PackedVector2Array, by: float) -> PackedVector2Array:
	var middle := Vector2.ZERO
	for point: Vector2 in points:
		middle += point / points.size()
	var out := PackedVector2Array()
	for point: Vector2 in points:
		out.append(point + (point - middle).normalized() * by)
	return out


## A quadratic curve from `from` to `to`, without its first point.
static func quad(from: Vector2, control: Vector2, to: Vector2, steps: int = _QUAD_STEPS) -> PackedVector2Array:
	var out := PackedVector2Array()
	for index: int in range(1, steps + 1):
		var t := float(index) / steps
		out.append(from.lerp(control, t).lerp(control.lerp(to, t), t))
	return out


## The points of a path in SVG's notation, one line of M, L, Q, l, q, t and h.
static func trace(path: String) -> PackedVector2Array:
	if not _traced.has(path):
		_traced[path] = _trace(path)
	return _traced[path]


static func _trace(path: String) -> PackedVector2Array:
	var out := PackedVector2Array()
	var numbers := PackedFloat32Array()
	var command := ""
	var control := Vector2.ZERO
	for token: RegExMatch in _tokens.search_all(path):
		var text := token.get_string()
		if text.to_upper() != text.to_lower():
			command = text
			continue
		numbers.append(text.to_float())
		var pen := out[-1] if not out.is_empty() else Vector2.ZERO
		if command == "h":
			out.append(pen + Vector2(numbers[0], 0.0))
			numbers.clear()
		elif command in ["M", "L", "l"] and numbers.size() == 2:
			out.append(Vector2(numbers[0], numbers[1]) + (pen if command == "l" else Vector2.ZERO))
			numbers.clear()
		elif command == "t" and numbers.size() == 2:
			control = pen * 2.0 - control
			out.append_array(quad(pen, control, pen + Vector2(numbers[0], numbers[1])))
			numbers.clear()
		elif command in ["Q", "q"] and numbers.size() == 4:
			var origin := pen if command == "q" else Vector2.ZERO
			control = origin + Vector2(numbers[0], numbers[1])
			out.append_array(quad(pen, control, origin + Vector2(numbers[2], numbers[3])))
			numbers.clear()
	assert(numbers.is_empty(), "BeastCurve: %d numbers left over in path %s" % [numbers.size(), path])
	return out


## `points` turned by `angle` radians around `pivot`.
static func turned(points: PackedVector2Array, angle: float, pivot: Vector2) -> PackedVector2Array:
	return Transform2D(angle, pivot) * Transform2D(0.0, -pivot) * points


## A closed curve that `points` pull at without being touched. Points far
## apart need more `steps` than those of a curve already drawn finely.
static func soft(points: PackedVector2Array, steps: int = _QUAD_STEPS) -> PackedVector2Array:
	var out := PackedVector2Array()
	var before := points[-1].lerp(points[0], 0.5)
	for index: int in points.size():
		var after := points[index].lerp(points[(index + 1) % points.size()], 0.5)
		out.append_array(quad(before, points[index], after, steps))
		before = after
	return out


## A smooth closed curve near `points`: the outline of a body or a paw.
static func loop(points: PackedVector2Array) -> PackedVector2Array:
	return soft(SideBrush.blob(points, 4), _SOFT_STEPS)
