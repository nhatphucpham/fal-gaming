class_name FxHand
extends RefCounted
## An open hand made of light, as a solid thing in space: a flat palm with a
## thickness, laid along three directions the caller has already seen in
## perspective. So the same hand pushes ahead, seen nearly from its edge, or
## presses down from the sky, seen from underneath.
## [codeblock]
## FxHand.draw(pen, at, across, to_wrist, back, colors)
## [/codeblock]

## About 2 x 2, its middle at (0, 0), the wrist down: root and tip of each
## finger and half its width.
const _FINGERS: Array[Array] = [
	[Vector2(-0.42, -0.1), Vector2(-0.62, -0.86), 0.13], [Vector2(-0.16, -0.2), Vector2(-0.21, -1.14), 0.14],
	[Vector2(0.13, -0.2), Vector2(0.17, -1.18), 0.14], [Vector2(0.4, -0.1), Vector2(0.52, -1.0), 0.13],
	[Vector2(0.42, 0.4), Vector2(0.98, -0.18), 0.15],
]
const _LINES: Array[Array] = [
	[Vector2(-0.44, -0.02), Vector2(-0.1, 0.1), Vector2(0.3, -0.08)],
	[Vector2(-0.4, 0.2), Vector2(0.0, 0.26), Vector2(0.34, 0.12)],
	[Vector2(0.3, 0.1), Vector2(0.12, 0.3), Vector2(0.1, 0.62)],
]
const _CREASE: PackedFloat32Array = [0.0, 0.045, 0.015]
const _OTHER_SIDE: PackedFloat32Array = [0.0, -0.045, -0.015]
## Slabs lie this close, or its edge would show steps.
const _SLAB: float = 1.3

static var _outlines: Dictionary[float, PackedVector2Array] = {}


## `across` leads from the middle to the thumb's side, `to_wrist` to the
## wrist, `back` from the palm to the back of the hand.
static func draw(pen: FxPen, at: Vector2, across: Vector2, to_wrist: Vector2, back: Vector2, colors: PackedColorArray) -> void:
	var slabs := ceili(back.length() / _SLAB)
	for slab: int in slabs + 1:
		pen.fill(Transform2D(across, to_wrist, at + back * (1.0 - float(slab) / slabs)) * _get_outline(0.06), colors[FxPalette.EDGE])
	for slab: int in slabs:
		pen.fill(Transform2D(across, to_wrist, at + back * (1.0 - float(slab) / slabs)) * _get_outline(0.0), colors[FxPalette.DARK])
	var palm := Transform2D(across, to_wrist, at)
	pen.fill(palm * _get_outline(0.0), colors[FxPalette.MAIN])
	pen.fill(palm * _get_outline(-0.055), colors[FxPalette.LIGHT])
	for line: Array in _LINES:
		var crease := PackedVector2Array(line)
		# Made in the palm and then laid down with it, so it is foreshortened too.
		pen.strip(palm * ShapeCanvas.offset(crease, _CREASE), palm * ShapeCanvas.offset(crease, _OTHER_SIDE), colors[FxPalette.MAIN])


## Only its shape, for a trace of it.
static func trace(pen: FxPen, at: Vector2, across: Vector2, to_wrist: Vector2, color: Color) -> void:
	pen.fill(Transform2D(across, to_wrist, at) * _get_outline(0.0), color)


static func _get_outline(more: float) -> PackedVector2Array:
	if not _outlines.has(more):
		_outlines[more] = _make_outline(more)
	return _outlines[more]


# In one piece, or light that lets see through would show where parts meet.
static func _make_outline(more: float) -> PackedVector2Array:
	const TIP_STEPS: int = 6
	var hand := PackedVector2Array([
		Vector2(-0.56, -0.2), Vector2(-0.3, -0.36), Vector2(0.3, -0.36), Vector2(0.56, -0.16),
		Vector2(0.55, 0.36), Vector2(0.36, 0.76), Vector2(-0.34, 0.76), Vector2(-0.56, 0.34),
	])
	for finger: Array in _FINGERS:
		var root: Vector2 = finger[0]
		var tip: Vector2 = finger[1]
		var half: float = finger[2]
		var side := (tip - root).normalized().orthogonal() * half
		var outline := PackedVector2Array([root - side, root + side])
		for step: int in TIP_STEPS + 1:
			outline.append(tip + side.rotated(PI * step / TIP_STEPS) * 0.8)
		if Geometry2D.is_polygon_clockwise(outline) != Geometry2D.is_polygon_clockwise(hand):
			outline.reverse()
		hand = _get_largest(Geometry2D.merge_polygons(hand, outline))
	return hand if is_zero_approx(more) else _get_largest(Geometry2D.offset_polygon(hand, more, Geometry2D.JOIN_ROUND))


static func _get_largest(pieces: Array[PackedVector2Array]) -> PackedVector2Array:
	var largest := PackedVector2Array()
	for piece: PackedVector2Array in pieces:
		if piece.size() > largest.size():
			largest = piece
	return largest
