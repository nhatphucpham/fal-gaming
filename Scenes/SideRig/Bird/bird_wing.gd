class_name BirdWing
extends RefCounted
## Paints one wing, folded or spread. A spread wing is laid out flat, `s`
## along it from the shoulder and `c` from its front edge back, and then
## seen from the side, so a level wing gets thin and nothing breaks.
## [codeblock]
## BirdWing.paint_spread(pen, frame, coat, false)
## [/codeblock]

## Poses with less than this have their wings folded.
const SPREAD_FROM: float = 0.3

const _SCALLOP_STEPS: int = 3
const _COVERT_LINE: float = 0.5
## Hand feathers: where they end.
const _HAND: PackedVector2Array = [Vector2(0.66, 0.62), Vector2(0.75, 0.6), Vector2(0.84, 0.55), Vector2(0.92, 0.46), Vector2(0.98, 0.34), Vector2(1.02, 0.2)]
const _FRONT: PackedVector2Array = [Vector2(0.76, 0.1), Vector2(0.64, 0.0), Vector2(0.45, -0.05), Vector2(0.22, -0.05), Vector2(0.0, 0.0)]
## Folded, from the lowest layer up: [root, tip, thickness].
const _FOLDED_HAND: Array[Vector4] = [Vector4(0.45, 0.62, 1.02, 0.74), Vector4(0.45, 0.5, 1.12, 0.56), Vector4(0.4, 0.4, 1.18, 0.38)]
const _FOLDED_ARM: Array[Vector4] = [
	Vector4(0.2, 0.74, 0.62, 0.98), Vector4(0.2, 0.66, 0.74, 0.86), Vector4(0.2, 0.54, 0.86, 0.7), Vector4(0.2, 0.4, 0.94, 0.5), Vector4(0.2, 0.24, 0.98, 0.29),
]
const _FOLDED_ARM_WIDTH: PackedFloat32Array = [1.0, 1.0, 1.05, 1.1, 1.15]


## A wing's flat surface as seen.
class Surface:
	extends RefCounted
	var shoulder: Vector2
	var along: Vector2
	var across: Vector2
	var droop: float

	func _init(frame: BirdFrame, is_far: bool) -> void:
		var kind := frame.kind
		var turn := frame.pose.v[BirdPose.FLAP] * 1.15 + (0.1 if is_far else 0.0)
		var rise := -cos(turn)
		var level := sin(turn)
		var length := kind.span * lerpf(0.45, 1.0, frame.pose.v[BirdPose.WING])
		var width := length * (0.62 if kind.is_wader else 0.8)
		shoulder = frame.body * (kind.wing_at + Vector2(1.6 if is_far else 0.0, 0.6))
		along = Vector2(-0.3 - 0.12 * level, rise * 0.96 + (-0.2 if is_far else 0.3) * level) * length
		across = Vector2(-0.98, 0.1 + 0.16 * level * (0.4 if is_far else 1.0)) * width
		droop = length * (-0.3 if rise < 0.0 else 0.3)

	func at(flat: Vector2) -> Vector2:
		var bent := maxf(0.0, flat.x - 0.5)
		return shoulder + along * flat.x + across * flat.y + Vector2(0.0, bent * bent * droop)


static func paint_spread(pen: BeastPen, frame: BirdFrame, coat: BirdCoat, is_far: bool) -> void:
	paint_surface(pen, Surface.new(frame, is_far), frame.kind.line, coat, is_far)


## Feathers on any wing's surface; `is_far` ones are darker.
static func paint_surface(pen: BeastPen, surface: Surface, line: float, coat: BirdCoat, is_far: bool) -> void:
	var dark := coat.far_shade if is_far else coat.wing_edge
	var cover := coat.far if is_far else coat.wing
	var layer := BirdPlume.new()
	for index: int in range(5, -1, -1):
		_add_flat_feather(layer, surface, Vector2(0.1 + index * 0.09, 0.06), Vector2(0.05 + index * 0.105, 0.56 + 0.014 * index), 0.066, coat.far_shade if is_far else coat.wing_shade)
	for index: int in _HAND.size():
		_add_flat_feather(layer, surface, Vector2(0.56 + 0.025 * index, 0.06), _HAND[index], 0.05, coat.far_shade if is_far else coat.wing_tip)
	layer.paint(pen, line, coat.far if is_far else coat.wing_light)
	var front := PackedVector2Array()
	for point: Vector2 in _FRONT:
		front.append(surface.at(point))
	var coverts := _get_spread_coverts(surface, front, 0.34)
	pen.line(ShapeCanvas.smooth(front, 4), BeastPen.INK, line * 2.0)
	if BeastCoat.has(coat.wing_bar):
		pen.fill(coverts, coat.far_shade if is_far else coat.wing_bar)
		if BeastCoat.has(coat.wing_bar_edge) and not is_far:
			pen.outline(coverts, coat.wing_bar_edge, 0.7)
		pen.fill(_get_spread_coverts(surface, front, 0.24), cover)
	else:
		pen.fill(coverts, cover)
		pen.outline(coverts, dark, _COVERT_LINE)
	pen.outline(_get_spread_coverts(surface, front, 0.14), dark, _COVERT_LINE)


static func paint_folded(pen: BeastPen, frame: BirdFrame, coat: BirdCoat) -> void:
	var line := frame.kind.line * 0.75
	var width := frame.kind.wing_size.y * 0.17
	var layer := BirdPlume.new()
	for place: Vector4 in _FOLDED_HAND:
		layer.add(_get_folded_feather(frame, place, width * 0.92), coat.wing_tip)
	for index: int in _FOLDED_ARM.size():
		var is_top := index == _FOLDED_ARM.size() - 1
		layer.add(_get_folded_feather(frame, _FOLDED_ARM[index], width * _FOLDED_ARM_WIDTH[index]), coat.wing if is_top else coat.wing_shade)
	layer.paint(pen, line, coat.wing_light)
	var top := _on_folded(frame, 0.06, 0.02)
	var edge := PackedVector2Array([_on_folded(frame, 0.5, -0.08)]) + BeastCurve.quad(_on_folded(frame, 0.5, -0.08), _on_folded(frame, 0.25, -0.1), top)
	pen.line(edge + BeastCurve.quad(top, _on_folded(frame, -0.1, 0.46), _on_folded(frame, 0.06, 0.92)), BeastPen.INK, line * 2.0)
	var low := _get_folded_coverts(frame, 0.62, 6)
	var middle := _get_folded_coverts(frame, 0.44, 5)
	if BeastCoat.has(coat.wing_bar):
		var has_edge := BeastCoat.has(coat.wing_bar_edge)
		pen.fill(low, coat.wing_bar)
		pen.outline(low, coat.wing_bar_edge if has_edge else coat.wing_edge, 0.75 if has_edge else _COVERT_LINE)
		pen.fill(middle, coat.wing)
	else:
		pen.fill(low, coat.wing)
		pen.outline(low, coat.wing_edge, _COVERT_LINE)
	pen.outline(middle, coat.wing_edge, _COVERT_LINE)
	pen.outline(_get_folded_coverts(frame, 0.26, 4), coat.wing_edge, _COVERT_LINE)


static func _add_flat_feather(layer: BirdPlume, surface: Surface, root: Vector2, tip: Vector2, radius: float, color: Color) -> void:
	var rim := BirdPlume.EDGE / surface.across.length()
	var way := (tip - root).normalized()
	layer.add_shape(_get_flat_feather(surface, root, tip, radius), _get_flat_feather(surface, root + way * rim, tip - way * rim, radius - rim), color)


static func _get_flat_feather(surface: Surface, root: Vector2, tip: Vector2, radius: float) -> PackedVector2Array:
	const WIDTHS: PackedVector2Array = [Vector2(0.0, 0.6), Vector2(0.45, 1.0), Vector2(0.82, 0.92), Vector2(0.96, 0.5)]
	var way := (tip - root).normalized()
	var side := Vector2(-way.y, way.x) * radius
	var points := PackedVector2Array()
	for step: Vector2 in WIDTHS:
		points.append(surface.at(root.lerp(tip, step.x) + side * step.y))
	points.append(surface.at(tip))
	for index: int in range(WIDTHS.size() - 1, -1, -1):
		points.append(surface.at(root.lerp(tip, WIDTHS[index].x) - side * WIDTHS[index].y))
	return BeastCurve.soft(points)


# Small feathers down to `depth` from the front edge, with a scalloped rim.
static func _get_spread_coverts(surface: Surface, front: PackedVector2Array, depth: float) -> PackedVector2Array:
	var rim: PackedVector2Array = [
		Vector2(0.76, 0.1), Vector2(0.68, 0.1 + depth * 0.42), Vector2(0.58, 0.04 + depth * 0.86), Vector2(0.46, depth), Vector2(0.34, depth * 1.03),
		Vector2(0.22, depth * 1.03), Vector2(0.1, depth), Vector2(0.0, depth * 0.9),
	]
	for index: int in rim.size():
		rim[index] = surface.at(rim[index])
	var back := front.duplicate()
	back.reverse()
	return _scallop(rim, surface.at(Vector2(0.3, 0.0)), 1.2) + back.slice(0, -1)


static func _scallop(rim: PackedVector2Array, middle: Vector2, height: float) -> PackedVector2Array:
	var out := PackedVector2Array([rim[0]])
	for index: int in range(1, rim.size()):
		var between := rim[index - 1].lerp(rim[index], 0.5)
		out.append_array(BeastCurve.quad(rim[index - 1], between + middle.direction_to(between) * height, rim[index], _SCALLOP_STEPS))
	return out


# A point of the folded wing: 0 to 1 from shoulder to tail, from its upper
# edge down.
static func _on_folded(frame: BirdFrame, along: float, down: float) -> Vector2:
	var kind := frame.kind
	return frame.body * (kind.wing_at + Vector2(1.8 - kind.wing_size.x * 1.06 * along, -0.4 + kind.wing_size.y * (down - 0.28 * along * along)))


static func _get_folded_feather(frame: BirdFrame, place: Vector4, radius: float) -> BeastTube:
	return BirdPlume.leaf(_on_folded(frame, place.x, place.y), _on_folded(frame, place.z, place.w), radius, 0.5)


static func _get_folded_coverts(frame: BirdFrame, length: float, count: int) -> PackedVector2Array:
	var start := _on_folded(frame, 0.06, 0.02)
	var rim := PackedVector2Array([_on_folded(frame, length, 0.08)])
	for index: int in range(1, count + 1):
		var t := float(index) / count
		rim.append(_on_folded(frame, length * (1.0 - t * t * 0.94), 0.08 + 0.86 * sin(t * PI / 2.0)))
	var out := PackedVector2Array([start]) + BeastCurve.quad(start, _on_folded(frame, length * 0.55, -0.1), rim[0], _SCALLOP_STEPS).slice(0, -1)
	out.append_array(_scallop(rim, _on_folded(frame, 0.1, 0.2), 1.1))
	return out + BeastCurve.quad(rim[-1], _on_folded(frame, -0.08, 0.5), start, _SCALLOP_STEPS).slice(0, -1)
