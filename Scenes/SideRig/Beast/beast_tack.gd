class_name BeastTack
extends RefCounted
## What a ridden horse wears: pad, girth and saddle on its back, bridle and
## reins on its head, and the stirrup under the rider's foot.
## [codeblock]
## BeastTack.paint_saddle(pen, frame)
## BeastTack.paint_bridle(pen, frame, hand)
## [/codeblock]

const PAD := Color("2f6f73")
const PAD_SHADE := Color(0.08, 0.08, 0.2, 0.2)
const GOLD := Color("f0b84a")
const LEATHER := Color("7a4032")
const LEATHER_LIGHT := Color("a8603f")
const STRAP := Color("5a3431")

const _LINE: float = 1.3
## Along the back and down the flank, see BeastFrame.on.
const _PAD: Array[Vector2] = [
	Vector2(0.34, -0.06), Vector2(0.52, -0.05), Vector2(0.7, -0.07), Vector2(0.715, 0.3), Vector2(0.7, 0.58), Vector2(0.52, 0.64), Vector2(0.35, 0.58), Vector2(0.325, 0.3), Vector2(0.34, -0.06),
]
const _TRIM: Array[Vector2] = [
	Vector2(0.355, 0.0), Vector2(0.35, 0.3), Vector2(0.375, 0.53), Vector2(0.52, 0.575), Vector2(0.678, 0.53), Vector2(0.69, 0.3), Vector2(0.68, 0.0),
]
## A start, then control and end of each curve, from the seat.
const _SADDLE: Array[Vector2] = [
	Vector2(-13.0, -5.6), Vector2(-10.0, -1.6), Vector2(0.0, -1.6), Vector2(9.0, -1.6), Vector2(11.0, -7.0), Vector2(14.0, -7.0), Vector2(13.6, -3.0),
	Vector2(13.0, 3.0), Vector2(7.0, 6.0), Vector2(8.0, 13.0), Vector2(3.0, 16.0), Vector2(-3.0, 15.0), Vector2(-4.0, 6.0), Vector2(-13.0, 4.0), Vector2(-15.0, -1.0), Vector2(-16.0, -6.0), Vector2(-13.0, -5.6),
]
const _SEAM: Array[Vector2] = [Vector2(-13.0, -3.0), Vector2(-8.0, 1.0), Vector2(1.0, 1.0), Vector2(10.0, 0.6), Vector2(12.0, -4.0)]
const _POMMEL := Vector2(12.0, -9.0)


## Where the middle of the saddle is, turned the way the back runs.
static func get_seat(frame: BeastFrame) -> Transform2D:
	return Transform2D(frame.get_seat_turn(), frame.on(0.52, 0.0))


static func get_pommel(frame: BeastFrame) -> Vector2:
	return get_seat(frame) * _POMMEL


static func paint_saddle(pen: BeastPen, frame: BeastFrame) -> void:
	var girth := PackedVector2Array([frame.on(0.6, 0.5), frame.on(0.605, 1.0)])
	pen.line(girth, BeastPen.INK, 4.6)
	pen.line(girth, STRAP, 2.2)
	var pad := _trace(frame, _PAD)
	pad.remove_at(pad.size() - 1)
	pen.shape(pad, PAD, _LINE)
	pen.clip(pad)
	pen.line(_trace(frame, _TRIM), GOLD, 1.7)
	pen.fill([frame.on(0.3, 0.42), frame.on(0.52, 0.5), frame.on(0.74, 0.42), frame.on(0.74, 0.8), frame.on(0.3, 0.8)], PAD_SHADE)
	pen.unclip()
	pen.enter(get_seat(frame))
	pen.shape(_curve(_SADDLE).slice(1), LEATHER, _LINE)
	pen.line(_curve(_SEAM), LEATHER_LIGHT, 1.2)
	pen.leave()


## The reins end in `hand`.
static func paint_bridle(pen: BeastPen, frame: BeastFrame, hand: Vector2) -> void:
	var drop: float = frame.pose.v[BeastPose.JAW] * 2.4
	var bit := Vector2(27.0, 6.6 + drop)
	pen.enter(frame.head)
	_strap(pen, [Vector2(26.6, -4.6), Vector2(27.6, 1.0), Vector2(26.4, 8.0)], 1.5)
	_strap(pen, [Vector2(1.6, -8.4), Vector2(5.0, 0.0), Vector2(16.0, 6.0), Vector2(26.8, 6.0 + drop)], 1.4)
	pen.leave()
	var ring := frame.head * bit
	_strap(pen, [ring, ring.lerp(hand, 0.55) + Vector2(0.0, 5.0), hand], 1.2)
	pen.enter(frame.head)
	pen.shape(BeastPen.oval(bit, Vector2(1.7, 1.7)), GOLD, 0.8)
	pen.leave()


## Everything on a horse that waits for its rider.
static func paint_waiting(pen: BeastPen, frame: BeastFrame) -> void:
	const HANGING := Vector2(8.0, 31.0)
	paint_saddle(pen, frame)
	paint_bridle(pen, frame, get_pommel(frame))
	paint_stirrup(pen, get_seat(frame) * HANGING)


## Under a foot whose ankle is at `ankle`.
static func paint_stirrup(pen: BeastPen, ankle: Vector2) -> void:
	var tread := PackedVector2Array([ankle + Vector2(-5.4, 4.8), ankle + Vector2(3.6, 4.8)])
	pen.line(tread, BeastPen.INK, 3.4)
	pen.line(tread, GOLD, 1.5)


static func _strap(pen: BeastPen, points: PackedVector2Array, width: float) -> void:
	var line := ShapeCanvas.smooth(points, 4)
	pen.line(line, BeastPen.INK, width + 1.6)
	pen.line(line, STRAP, width)


static func _trace(frame: BeastFrame, points: Array[Vector2]) -> PackedVector2Array:
	var on := PackedVector2Array()
	for point: Vector2 in points:
		on.append(frame.on(point.x, point.y))
	return ShapeCanvas.smooth(on, 4)


static func _curve(points: Array[Vector2]) -> PackedVector2Array:
	var out := PackedVector2Array([points[0]])
	for index: int in range(1, points.size(), 2):
		out.append_array(BeastCurve.quad(out[-1], points[index], points[index + 1]))
	return out
