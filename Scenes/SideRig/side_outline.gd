class_name SideOutline
extends RefCounted
## Reads the head's outlines, kept as short vector paths ("M0-3Q2-1 4 0Z",
## absolute M, L, Q and Z only), into points. Each path is read once.
## [codeblock]
## for part: PackedVector2Array in SideOutline.read("M-6-19Q-3.4-21 0-20.8"):
##     brush.trim(part, color, 1.1)
## [/codeblock]

const _CURVE_STEPS: int = 6

static var _cache: Dictionary[String, Array] = {}


## Every piece of `path`, one array of points per M.
static func read(path: String) -> Array[PackedVector2Array]:
	if not _cache.has(path):
		_cache[path] = _parse(path)
	return _cache[path]


## The only piece of a closed path.
static func read_shape(path: String) -> PackedVector2Array:
	return read(path)[0]


## A shape with the same commands as another one, `share` of the way to it.
static func blend(from: PackedVector2Array, to: PackedVector2Array, share: float) -> PackedVector2Array:
	var out := from.duplicate()
	for index: int in out.size():
		out[index] = from[index].lerp(to[index], share)
	return out


static func _parse(path: String) -> Array[PackedVector2Array]:
	var token := RegEx.create_from_string("[MLQZ]|-?(?:\\d+\\.?\\d*|\\.\\d+)")
	var out: Array[PackedVector2Array] = []
	var command := ""
	var numbers := PackedFloat32Array()
	var points := PackedVector2Array()
	for found: RegExMatch in token.search_all(path):
		var text := found.get_string()
		if text in "MLQZ":
			command = text
			if command == "M" and not points.is_empty():
				out.append(points)
				points = PackedVector2Array()
			continue
		numbers.append(text.to_float())
		if numbers.size() < (4 if command == "Q" else 2):
			continue
		if command == "Q":
			add_curve(points, Vector2(numbers[0], numbers[1]), Vector2(numbers[2], numbers[3]))
		else:
			points.append(Vector2(numbers[0], numbers[1]))
		numbers.clear()
	out.append(points)
	return out


## Goes on from the last point to `to`, bent towards `control`.
static func add_curve(points: PackedVector2Array, control: Vector2, to: Vector2) -> void:
	var from := points[-1]
	for index: int in range(1, _CURVE_STEPS + 1):
		var t := float(index) / _CURVE_STEPS
		points.append(from.lerp(control, t).lerp(control.lerp(to, t), t))
