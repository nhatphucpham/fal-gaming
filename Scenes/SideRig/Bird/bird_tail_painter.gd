class_name BirdTailPainter
extends RefCounted
## Paints a bird's tail: a cock's sickles, a hen's fan or a short wedge, and
## a drake's curls.
## [codeblock]
## BirdTailPainter.paint(pen, frame, coat, sin(clock))
## [/codeblock]

## A cock's feathers from the lowest up: [angle, length, bend, thickness].
const _SICKLES: Array[Vector4] = [
	Vector4(2.75, 12.0, 0.4, 0.8), Vector4(3.0, 14.0, 0.5, 0.85), Vector4(3.3, 15.0, 0.55, 0.9), Vector4(3.75, 19.0, 0.95, 1.0), Vector4(4.12, 21.0, 1.25, 1.0),
	Vector4(4.45, 22.5, 1.5, 1.08), Vector4(4.75, 18.0, 1.75, 0.9),
]
const _SICKLE_JOINTS: int = 8


## `sway` from -1 to 1.
static func paint(pen: BeastPen, frame: BirdFrame, coat: BirdCoat, sway: float) -> void:
	var is_wader := frame.kind.is_wader
	var root := frame.on(-0.66 if is_wader else -0.82, -0.2 if is_wader else -0.35)
	var turn := frame.pose.v[BirdPose.TAIL]
	if frame.kind.tail_id == &"sickle":
		for index: int in _SICKLES.size():
			_paint_sickle(pen, root, _SICKLES[index], turn + frame.tilt * 0.6, sway, coat, coat.tail_shade if index % 2 == 0 else coat.tail, frame.kind.line)
		return
	var is_fan := frame.kind.tail_id == &"fan"
	var count := 6 if is_fan else 4
	var length := 10.4 if is_fan else (11.0 if is_wader else 8.4)
	var angle := (3.78 if is_fan else (3.02 if is_wader else 3.3)) + frame.tilt * 0.8 + turn + sway * 0.05
	var layer := BirdPlume.new()
	for index: int in count:
		var off := index - (count - 1) / 2.0
		var tip := root + Vector2.from_angle(angle + off * (0.17 if is_fan else 0.15)) * length * (1.0 - 0.05 * absf(off))
		layer.add(BirdPlume.leaf(root, tip, 1.9 if is_fan else 1.6, 0.6 if is_fan else 0.3), coat.tail if index % 2 == 1 else coat.tail_shade)
	layer.paint(pen, frame.kind.line, coat.tail_edge)
	if BeastCoat.has(coat.tail_curl):
		_paint_curl(pen, frame, coat, Vector2.ZERO, 3.0, sway)
		_paint_curl(pen, frame, coat, Vector2(1.9, 0.0), 2.4, sway)


static func _paint_sickle(pen: BeastPen, root: Vector2, shape: Vector4, turn: float, sway: float, coat: BirdCoat, color: Color, line: float) -> void:
	var points := PackedVector2Array()
	var radii := PackedFloat32Array()
	var at := root
	for joint: int in _SICKLE_JOINTS + 1:
		var along := float(joint) / _SICKLE_JOINTS
		points.append(at)
		radii.append(shape.w * (0.5 + 1.9 * sin(PI * minf(1.0, 0.14 + along * 0.84))))
		at += Vector2.from_angle(shape.x + turn - shape.z * along * 1.55 + sway * 0.12 * along) * shape.y / _SICKLE_JOINTS
	var tube := BeastTube.new(points, radii, 3)
	pen.shape(tube.outline, color, line)
	pen.line(tube.edge(-0.5, 3, tube.size() - 5), coat.tail_light, 0.7)
	pen.line(tube.edge(0.0, 3, tube.size() - 5), BeastPen.INK, 0.3)


static func _paint_curl(pen: BeastPen, frame: BirdFrame, coat: BirdCoat, shift: Vector2, radius: float, sway: float) -> void:
	const WIDTH: float = 1.2
	var half := frame.kind.half
	var root := frame.body * (Vector2(-half.x * 0.78, -half.y * 0.62) + shift)
	var points := PackedVector2Array()
	for index: int in range(5, -1, -1):
		var angle := 0.5 + index * 0.86 + sway * 0.05
		points.append(root + Vector2(-0.9 + cos(angle) * (1.0 - index * 0.08), -0.5 + sin(angle) * 0.9) * radius - Vector2(0.0, index * 0.12))
	var curl := ShapeCanvas.smooth(points, 4)
	pen.line(curl, BeastPen.INK, WIDTH + frame.kind.line * 1.4)
	pen.line(curl, coat.tail_curl, WIDTH)
