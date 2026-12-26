class_name SidePuffFx
extends RefCounted
## Dust off the ground: little clouds that roll apart and shrink away.
## [codeblock]
## SidePuffFx.paint(canvas, SideFx.new(&"dust", Vector2.ZERO), false)
## [/codeblock]

const _COOL := Color("c3b6d8")
const _WARM := Color("fbf1dd")


class Look:
	extends RefCounted
	var count: int
	## How far from the middle clouds start and spread, how high they rise,
	## the first one's radius and how much smaller each next one is.
	var start: float
	var spread: float
	var rise: float
	var radius: float
	var shrink: float
	var life: float
	var color: Color

	func _init(clouds: int, shape: PackedFloat32Array, frames: float, tint: Color) -> void:
		count = clouds
		start = shape[0]
		spread = shape[1]
		rise = shape[2]
		radius = shape[3]
		shrink = shape[4]
		life = frames
		color = tint


static var _looks: Dictionary[StringName, Look] = {
	&"dust": Look.new(6, [5.0, 4.0, 3.0, 4.2, 0.35], 20.0, _COOL),
	&"puff": Look.new(6, [4.0, 2.4, 2.0, 2.6, 0.2], 20.0, _WARM),
	&"gust": Look.new(8, [5.0, 4.0, 5.0, 3.6, 0.25], 18.0, _WARM),
	&"stomp": Look.new(5, [3.0, 4.0, 3.0, 3.2, 0.35], 16.0, _WARM),
}


static func paint(canvas: ShapeCanvas, fx: SideFx, is_front: bool) -> void:
	if is_front:
		return
	var look := _looks[fx.kind]
	for index: int in look.count:
		_paint_cloud(canvas, look, index, fx.age / look.life, 1.0, Vector2(1.0 if index % 2 == 1 else -1.0, 0.0))


## The front foot comes down and the back one pushes off.
static func paint_stomp(canvas: ShapeCanvas, fx: SideFx, is_front: bool) -> void:
	if is_front:
		return
	var look := _looks[fx.kind]
	for index: int in look.count:
		_paint_cloud(canvas, look, index, fx.age / look.life, fx.size, Vector2(1.0, 0.0))
		_paint_cloud(canvas, look, index, fx.age / look.life, fx.size, Vector2(-1.0, fx.other_foot))


# `side`: x which way it rolls, y from where.
static func _paint_cloud(canvas: ShapeCanvas, look: Look, index: int, part: float, size: float, side: Vector2) -> void:
	var out := look.start + (index + 1) * look.spread * size * sqrt(part)
	var up := 1.0 + (index % 3) * look.rise * size * part
	var radius := (look.radius - index * look.shrink) * size * (1.0 - part)
	if radius > 0.1:
		canvas.fill(SideBrush.dot(Vector2(side.y + side.x * out, -up), radius), look.color)
