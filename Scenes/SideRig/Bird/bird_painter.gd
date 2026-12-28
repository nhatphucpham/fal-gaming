class_name BirdPainter
extends RefCounted
## Paints a bird from a solved frame: far wing and leg, tail, near leg, then
## body, neck and head as one outline with their feathers, and the near wing.
## [codeblock]
## painter.pen.place = place
## painter.paint(frame, coat, clock)
## [/codeblock]

## Rows of small feathers on the body, in half lengths and heights: [x of
## first, x of last, y, count].
const _SCALES: Array[Vector4] = [Vector4(0.86, 0.3, 0.3, 3.0), Vector4(0.76, 0.0, 0.52, 4.0), Vector4(0.6, -0.4, 0.74, 5.0)]
const _BODY: PackedVector2Array = [
	Vector2(-1.02, -0.42), Vector2(-0.6, -0.86), Vector2(0.0, -0.98), Vector2(0.62, -0.92), Vector2(1.0, -0.36), Vector2(0.98, 0.3), Vector2(0.56, 0.86),
	Vector2(0.0, 1.04), Vector2(-0.52, 0.74), Vector2(-0.92, 0.12),
]
const _SHADE: PackedVector2Array = [Vector2(-1.2, 0.1), Vector2(-0.4, 0.42), Vector2(0.3, 0.46), Vector2(1.2, 0.02), Vector2(1.3, 1.6), Vector2(-1.3, 1.6)]
const _RUMP: PackedVector2Array = [Vector2(-1.2, -1.0), Vector2(-0.72, -0.8), Vector2(-0.66, 0.0), Vector2(-0.8, 1.0), Vector2(-1.3, 1.0)]

var pen := BeastPen.new()

var _frame: BirdFrame
var _coat: BirdCoat
var _neck: BeastTube
## From the egg's rim space, breathing, to the rig's.
var _egg: Transform2D


## `clock`: radians of breath and sway.
func paint(frame: BirdFrame, coat: BirdCoat, clock: float) -> void:
	_frame = frame
	_coat = coat
	var kind := frame.kind
	var v := frame.pose.v
	_egg = frame.body * Transform2D(0.0, Vector2(kind.half.x, kind.half.y * (1.0 + 0.02 * sin(clock) + 0.12 * v[BirdPose.PUFF])), 0.0, Vector2.ZERO)
	_neck = _get_neck()
	var body := BeastCurve.soft(_egg * _BODY)
	var head := BirdHead.make(frame, coat, sin(clock * 2.0) * 0.12 * v[BirdPose.SWAY])
	var is_spread := v[BirdPose.WING] > BirdWing.SPREAD_FROM
	var is_ashore := v[BirdPose.AFLOAT] < 0.5
	pen.leave()
	if is_spread:
		BirdWing.paint_spread(pen, frame, coat, true)
	if is_ashore:
		BirdLegPainter.paint(pen, frame, frame.legs[1], coat)
	BirdTailPainter.paint(pen, frame, coat, sin(clock) * v[BirdPose.SWAY])
	if is_ashore:
		BirdLegPainter.paint(pen, frame, frame.legs[0], coat)
	_paint_body(body, head)
	_paint_plumes(body)
	if is_spread:
		BirdWing.paint_spread(pen, frame, coat, false)
	else:
		BirdWing.paint_folded(pen, frame, coat)
		if coat.has_long_plumes:
			_paint_back_plumes()
	pen.enter(frame.head)
	head.paint_front(pen)
	pen.leave()


func _get_neck() -> BeastTube:
	const STEPS: int = 5
	const LONG_STEPS: int = 2
	const FOLDED: float = -1.0
	var radii := _frame.kind.neck_radii
	if not _frame.kind.is_wader:
		var tube := BeastTube.new(_frame.neck, [radii[0], lerpf(radii[0], radii[1], 0.75), radii[1], radii[2]], STEPS)
		if _frame.pose.v[BirdPose.NECK] < FOLDED:
			tube.round_off()
		return tube
	var thickness := PackedFloat32Array()
	for index: int in _frame.neck.size():
		var along := float(index) / (_frame.neck.size() - 1)
		thickness.append(lerpf(radii[0], lerpf(radii[1], radii[2], along), smoothstep(0.06, 0.58, along)))
	return BeastTube.new(_frame.neck, thickness, LONG_STEPS)


func _paint_body(body: PackedVector2Array, head: BirdHead) -> void:
	var line := _frame.kind.line
	pen.enter(_frame.head)
	head.paint_back(pen)
	pen.leave()
	pen.ink(body, line)
	pen.ink(_neck.outline, line)
	pen.enter(_frame.head)
	pen.ink(head.skull, head.line)
	pen.leave()
	pen.fill(body, _coat.base)
	pen.clip(body)
	pen.fill(BeastCurve.soft(_egg * _SHADE), _coat.shade)
	if BeastCoat.has(_coat.breast):
		pen.fill(BeastPen.oval(_egg * Vector2(0.74, 0.12), _egg.get_scale() * Vector2(0.5, 0.95)), _coat.breast)
	if BeastCoat.has(_coat.rump):
		pen.fill(BeastCurve.soft(_egg * _RUMP), _coat.rump)
	_paint_scales()
	pen.unclip()
	pen.fill(_neck.outline, _coat.neck)


func _paint_scales() -> void:
	const SIZE: float = 0.13
	for row: Vector4 in _SCALES:
		for index: int in int(row.w):
			var at := Vector2(lerpf(row.x, row.y, index / (row.w - 1.0)), row.z)
			var arc := PackedVector2Array([at + Vector2(0.35, -1.0) * SIZE, at + Vector2(-0.75, -0.55) * SIZE, at + Vector2(-0.75, 0.55) * SIZE, at + Vector2(0.35, 1.0) * SIZE])
			pen.line(ShapeCanvas.smooth(_egg * arc, 4), _coat.scale, 0.45)


# What lies over neck and body.
func _paint_plumes(body: PackedVector2Array) -> void:
	if not _coat.has_hackle:
		pen.clip(_neck.outline)
		pen.fill(_neck.taper(0.3, 0, _neck.size() - 1, 3.0), _coat.neck_shade)
		if _coat.has_ring:
			_paint_ring()
		pen.unclip()
	if _coat.has_hackle or BeastCoat.has(_coat.neck_down):
		pen.clip(_get_union(body, _neck.outline))
		if _coat.has_hackle:
			_paint_hackle()
		else:
			_paint_neck_down()
		pen.unclip()
	if _coat.has_saddle:
		_paint_saddle(body)


static func _get_union(body: PackedVector2Array, neck: PackedVector2Array) -> PackedVector2Array:
	var largest := body
	for part: PackedVector2Array in Geometry2D.merge_polygons(body, neck):
		if part.size() > largest.size() and not Geometry2D.is_polygon_clockwise(part):
			largest = part
	return largest


# The white ring between a drake's green neck and brown breast.
func _paint_ring() -> void:
	const JOINT: int = 6
	const FAR: float = 20.0
	var place := Transform2D((_neck.spine[JOINT + 1] - _neck.spine[JOINT]).angle(), _neck.spine[JOINT])
	pen.fill(place * PackedVector2Array([Vector2(0.0, -FAR), Vector2(0.0, FAR), Vector2(-30.0, FAR), Vector2(-30.0, -FAR)]), _coat.breast)
	pen.fill(place * PackedVector2Array([Vector2(0.9, -FAR), Vector2(0.9, FAR), Vector2(-0.7, FAR), Vector2(-0.7, -FAR)]), Color.WHITE)


# Long pointed feathers from the nape over the shoulders, in two layers.
func _paint_hackle() -> void:
	## [count, joint they grow from, length].
	const LAYERS: PackedVector3Array = [Vector3(8.0, 7.0, 1.0), Vector3(7.0, 11.0, 0.62)]
	for layer: Vector3 in LAYERS:
		var count := int(layer.x)
		for index: int in count:
			var along := index / (count - 1.0)
			var root := _neck.at(mini(_neck.size() - 1, int(layer.y)), lerpf(-0.85, 0.85, along))
			var end := _egg * Vector2(lerpf(-0.1, 1.02, along), lerpf(-0.5, 0.42, along) + 0.12 * sin(along * PI))
			var feather := BirdPlume.leaf(root, root.lerp(end, layer.z), _frame.kind.neck_radii[0] * 0.27, 0.12, -0.03)
			BirdPlume.paint_one(pen, feather, _coat.neck if (index + count) % 2 == 1 else _coat.neck_middle, _coat.neck_shade)


func _paint_neck_down() -> void:
	const COUNT: int = 4
	for index: int in COUNT:
		var along := index / (COUNT - 1.0)
		var feather := BirdPlume.leaf(_neck.at(10, lerpf(0.1, 0.7, along)), _egg * Vector2(lerpf(0.62, 1.04, along), lerpf(0.72, 0.3, along)), 1.2, 0.15)
		BirdPlume.paint_one(pen, feather, _coat.base if index % 2 == 1 else _coat.neck_down, _coat.shade)


# Loose feathers down both sides of a cock's tail.
func _paint_saddle(body: PackedVector2Array) -> void:
	const COUNT: int = 6
	var feathers: Array[BeastTube] = []
	for index: int in COUNT:
		var along := index / (COUNT - 1.0)
		feathers.append(BeastTube.new(_egg * PackedVector2Array([
			Vector2(lerpf(-0.42, -0.84, along), -lerpf(0.62, 0.46, along)), Vector2(lerpf(-0.76, -1.06, along), -lerpf(0.42, 0.34, along)),
			Vector2(lerpf(-0.96, -1.42, along), lerpf(0.42, 0.24, along)),
		]), [0.9, 1.25, 0.12], 5))
	for feather: BeastTube in feathers:
		pen.ink(feather.outline, 0.4)
	pen.clip(body)
	for feather: BeastTube in feathers:
		pen.fill(feather.outline, _coat.neck_middle)
	pen.unclip()
	for index: int in range(COUNT - 1, -1, -1):
		BirdPlume.paint_one(pen, feathers[index], _coat.neck if index % 2 == 1 else _coat.neck_middle, _coat.neck_shade)


# A heron's long feathers from the shoulders over the folded wing.
func _paint_back_plumes() -> void:
	for index: int in 3:
		var feather := BeastTube.new(_egg * PackedVector2Array([
			Vector2(-0.3, -0.8 + index * 0.12), Vector2(-0.95, -0.62 + index * 0.24), Vector2(-1.62 + index * 0.12, 0.02 + index * 0.2),
		]), [0.5, 0.62, 0.12], 5).outline
		pen.shape(feather, _coat.shade if index % 2 == 1 else _coat.base, 0.32)
