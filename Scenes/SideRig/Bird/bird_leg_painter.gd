class_name BirdLegPainter
extends RefCounted
## Paints a bird's leg: a feathered thigh, a scaled shank and toes with
## claws or a web.
## [codeblock]
## BirdLegPainter.paint(pen, frame, frame.legs[0], coat)
## [/codeblock]

## Hind, far, middle and near toe: where they end in toe lengths, thickness.
const _TOES: PackedVector3Array = [Vector3(-0.5, 0.02, 0.75), Vector3(0.74, -0.2, 0.8), Vector3(1.06, 0.02, 1.0), Vector3(0.8, 0.25, 0.95)]
const _WEB: PackedVector2Array = [
	Vector2(-0.34, -0.06), Vector2(0.06, -0.34), Vector2(0.62, -0.2), Vector2(1.12, -0.02), Vector2(0.98, 0.09), Vector2(0.92, 0.22), Vector2(0.7, 0.2),
	Vector2(0.52, 0.32), Vector2(0.1, 0.2),
]
const _WEB_TOES: PackedVector2Array = [Vector2(1.02, 0.0), Vector2(0.86, 0.17), Vector2(0.46, 0.26)]
## Feathers on the thigh: along it, across it.
const _DOWN: PackedVector2Array = [Vector2(0.42, -0.35), Vector2(0.42, 0.35), Vector2(0.62, 0.0), Vector2(0.8, -0.3)]


static func paint(pen: BeastPen, frame: BirdFrame, leg: BirdFrame.Leg, coat: BirdCoat) -> void:
	var kind := frame.kind
	var color := coat.leg_far if leg.is_far else coat.leg
	var foot := Transform2D(leg.turn, leg.toe).scaled_local(Vector2.ONE * kind.toe)
	var shank := PackedVector2Array([leg.knee, leg.toe])
	var width := kind.shank_radius * 2.0
	var ink_width := width + kind.line * 1.7
	if kind.is_webbed:
		var web := foot * _WEB
		pen.ink(web, kind.line * 0.9)
		pen.line(shank, BeastPen.INK, ink_width)
		pen.fill(web, color)
		for toe: Vector2 in _WEB_TOES:
			pen.line([foot * Vector2(0.02, -0.06), foot * toe], coat.far if leg.is_far else coat.leg_line, 0.5)
	else:
		_paint_toes(pen, foot, color, kind.shank_radius * 1.35, kind.line * 1.5)
		pen.line(shank, BeastPen.INK, ink_width)
	pen.line(shank, color, width)
	pen.dot(leg.knee, kind.shank_radius * 1.3, color)
	if not leg.is_far:
		_paint_scales(pen, leg, coat, kind)
	_paint_thigh(pen, leg, coat, kind)


static func _paint_toes(pen: BeastPen, foot: Transform2D, color: Color, thickness: float, line: float) -> void:
	for toe: Vector3 in _TOES:
		var end := Vector2(toe.x, toe.y)
		var claw := end + Vector2(signf(toe.x) * 0.17, 0.05)
		var bone := foot * ShapeCanvas.smooth([Vector2.ZERO, end * 0.5 - Vector2(0.0, 0.09), end], 4)
		pen.line([foot * end, foot * claw], BeastPen.INK, line)
		pen.line(bone, BeastPen.INK, thickness * toe.z + line)
		pen.line(bone, color, thickness * toe.z)


static func _paint_scales(pen: BeastPen, leg: BirdFrame.Leg, coat: BirdCoat, kind: BirdKind) -> void:
	var way := leg.knee.direction_to(leg.toe)
	var side := Vector2(-way.y, way.x) * kind.shank_radius
	for index: int in range(1, 5):
		var at := leg.knee.lerp(leg.toe, index / 5.2)
		pen.line([at - side * 0.9, at + side * 0.1], coat.leg_line, 0.4)
	if coat.has_spur:
		const THICK := Vector2(0.0, 0.6)
		var at := leg.knee.lerp(leg.toe, 0.62)
		pen.shape([at + side * 0.7 - THICK, at + side * 3.2 - THICK * 0.5, at + side * 0.7 + THICK], coat.beak, kind.line * 0.6)


static func _paint_thigh(pen: BeastPen, leg: BirdFrame.Leg, coat: BirdCoat, kind: BirdKind) -> void:
	var height := kind.half.y
	var ankle := kind.shank_radius * (1.35 if kind.is_wader else 1.45)
	var radii := PackedFloat32Array([height * (0.5 if kind.is_wader else 0.56), height * (0.28 if kind.is_wader else 0.38), ankle])
	var tube := BeastTube.new([leg.hip - Vector2(0.0, height * 0.1), leg.hip.lerp(leg.knee, 0.5), leg.hip.lerp(leg.knee, 0.94)], radii, 5)
	pen.shape(tube.outline, coat.far if leg.is_far else coat.thigh, kind.line)
	if leg.is_far:
		return
	pen.clip(tube.outline)
	for place: Vector2 in _DOWN:
		var index := roundi(place.x * (tube.size() - 1))
		pen.line(ShapeCanvas.smooth([tube.at(index - 1, place.y - 0.32), tube.at(index + 1, place.y), tube.at(index - 1, place.y + 0.32)], 4), coat.thigh_line, 0.45)
	pen.unclip()
