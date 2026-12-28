class_name BeastMarks
extends RefCounted
## Markings of a coat on one frame: stripes, saddle or patches along the
## flank, and what follows them on legs. The flank's shapes are worked out
## once, since legs melting into the body paint them again.
## [codeblock]
## var marks := BeastMarks.new(coat, frame, neck)
## marks.paint_body(pen)
## [/codeblock]

## Stripes of the flank: [along the back, from, to (0 back, 1 belly), half
## width, lean].
const _TIGER: Array[Array] = [
	[0.06, 0.0, 0.62, 0.02, 0.02], [0.15, 0.0, 0.42, 0.018, 0.03], [0.24, -0.02, 0.66, 0.02, 0.03], [0.33, 0.0, 0.44, 0.018, 0.02], [0.42, 0.0, 0.7, 0.02, 0.01],
	[0.51, 0.0, 0.46, 0.018, 0.0], [0.6, 0.0, 0.7, 0.02, -0.02], [0.69, 0.0, 0.44, 0.018, -0.02], [0.78, 0.0, 0.6, 0.02, -0.03], [0.88, 0.0, 0.4, 0.016, -0.02],
	[0.29, 0.98, 0.62, 0.014, 0.01], [0.47, 1.0, 0.66, 0.014, 0.01], [0.65, 1.0, 0.64, 0.014, 0.01],
]
const _TABBY: Array[Array] = [
	[0.1, 0.0, 0.6, 0.026, 0.01], [0.24, 0.0, 0.5, 0.026, 0.01], [0.38, 0.0, 0.6, 0.026, 0.01],
	[0.52, 0.0, 0.5, 0.026, 0.01], [0.66, 0.0, 0.58, 0.026, 0.01], [0.8, 0.0, 0.5, 0.026, 0.01],
]
const _EDGE_LOW: float = -0.05
const _EDGE_HIGH: float = 1.05

var _coat: BeastCoat
var _color: Color
var _body: Array[PackedVector2Array] = []


func _init(coat: BeastCoat, frame: BeastFrame, neck: BeastTube) -> void:
	_coat = coat
	_color = coat.stripe
	match coat.mark_id:
		&"tiger":
			for stripe: Array in _TIGER:
				_body.append(_get_stripe(frame, stripe))
			for index: int in [3, 7]:
				_body.append(PackedVector2Array([neck.at(index, -1.2), neck.at(index + 2, -1.2), neck.at(index + 1, 0.3)]))
		&"tabby":
			for stripe: Array in _TABBY:
				_body.append(_get_stripe(frame, stripe))
		&"saddle":
			_color = coat.saddle
			_body.append(_get_saddle(frame))
		&"patch":
			_color = coat.patch
			_body.append(_get_patch(frame, Vector2(0.1, 0.25), Vector2(0.2, 0.5), 0.0))
			_body.append(_get_patch(frame, Vector2(0.62, 0.12), Vector2(0.15, 0.4), 2.0))
		&"spots":
			_color = coat.spot
			_body = _get_spots(frame)


## Rows of light flecks along the flank of a deer.
static func _get_spots(frame: BeastFrame) -> Array[PackedVector2Array]:
	const ROWS: int = 3
	const IN_ROW: int = 9
	var spots: Array[PackedVector2Array] = []
	for row: int in ROWS:
		for index: int in IN_ROW - row:
			var along := 0.06 + (index + 0.5 * (row % 2) + 0.18 * sin(index * 7.0 + row * 3.0)) * 0.105
			var down := 0.17 + row * 0.16 + 0.03 * sin(index * 4.0 + row)
			spots.append(BeastPen.oval(frame.on(along, down), Vector2(1.7, 1.25) * frame.kind.unit * (1.0 - 0.12 * row)))
	return spots


func paint_body(pen: BeastPen) -> void:
	for shape: PackedVector2Array in _body:
		pen.fill(shape, _color)


## Rings round the lower leg, bars on the ham.
func paint_leg(pen: BeastPen, shape: BeastLegShape) -> void:
	var color := _coat.stripe_far if shape.leg.is_far else _coat.stripe
	var tube := shape.tube
	if _coat.mark_id == &"tiger":
		_paint_rings(pen, tube, color, 13 if shape.leg.is_hind else 9, tube.size() - 5, 5, 1.6)
		if shape.ham != null:
			for index: int in [4, 7]:
				var ham := shape.ham
				pen.fill([ham.at(index, 1.3), ham.at(index + 1, 1.3), ham.at(index + 1, 0.2), ham.at(index + 1, -0.7), ham.at(index, 0.0)], color)
	elif _coat.mark_id == &"tabby":
		_paint_rings(pen, tube, color, 14 if shape.leg.is_hind else 10, tube.size() - 7, 6, 1.5)


## Two stripes on the shoulder of a foreleg that covers the body.
func paint_arm(pen: BeastPen, tube: BeastTube) -> void:
	if not _coat.mark_id in [&"tiger", &"tabby"]:
		return
	for bar: Vector2 in [Vector2(1.0, -0.35), Vector2(4.0, -0.1)]:
		var points: PackedVector2Array = [
			tube.between(bar.x, 1.2), tube.between(bar.x + 0.25, 0.5), tube.between(bar.x + 0.9, bar.y), tube.between(bar.x + 0.95, 0.5), tube.between(bar.x + 0.9, 1.2),
		]
		pen.fill(ShapeCanvas.smooth(points, 4), _coat.stripe)


static func _paint_rings(pen: BeastPen, tube: BeastTube, color: Color, first: int, last: int, step: int, width: float) -> void:
	for index: int in range(first, last, step):
		var wide := roundi(index + width)
		pen.fill([tube.at(index, -1.2), tube.at(wide, -1.2), tube.at(roundi(index + width * 0.8), -0.2), tube.at(roundi(index + width * 1.1), 0.55), tube.at(index, -0.1)], color)
		var other := index + roundi(step / 2.0)
		var end := roundi(other + width)
		pen.fill([tube.at(other, 1.2), tube.at(end, 1.2), tube.at(end, 0.1), tube.at(other, 0.4)], color)


# Thickest near its middle, wavering a little.
static func _get_stripe(frame: BeastFrame, stripe: Array) -> PackedVector2Array:
	const STEPS: int = 8
	var place: float = stripe[0]
	var ahead := PackedVector2Array()
	var behind := PackedVector2Array()
	for index: int in STEPS + 1:
		var u := float(index) / STEPS
		var down := lerpf(stripe[1], stripe[2], u)
		var half := float(stripe[3]) * pow(maxf(0.0, sin(PI * minf(1.0, 0.18 + u * 0.82))), 0.8)
		var along := place + float(stripe[4]) * u + 0.012 * sin(u * 5.0 + place * 40.0)
		behind.append(frame.on(clampf(along - half, _EDGE_LOW, _EDGE_HIGH), down))
		ahead.append(frame.on(clampf(along + half, _EDGE_LOW, _EDGE_HIGH), down))
	ahead.reverse()
	return behind + ahead


static func _get_saddle(frame: BeastFrame) -> PackedVector2Array:
	const STEPS: int = 14
	const DOWN: float = 0.34
	var out := PackedVector2Array()
	for index: int in STEPS + 1:
		out.append(frame.on(float(index) / STEPS, -0.1))
	for index: int in range(STEPS, -1, -1):
		out.append(frame.on(float(index) / STEPS, DOWN + (0.09 if index % 2 == 1 else 0.0) - 0.1 * absf(index / 7.0 - 1.0)))
	return out


static func _get_patch(frame: BeastFrame, at: Vector2, size: Vector2, turn: float) -> PackedVector2Array:
	const STEPS: int = 14
	var ring := PackedVector2Array()
	for index: int in STEPS + 1:
		var angle := TAU * (index % STEPS) / STEPS
		var out := at + size * Vector2.from_angle(angle) * (1.0 + 0.12 * sin(angle * 3.0 + turn))
		ring.append(frame.on(clampf(out.x, _EDGE_LOW, _EDGE_HIGH), out.y))
	return ShapeCanvas.smooth(ring, 3)
