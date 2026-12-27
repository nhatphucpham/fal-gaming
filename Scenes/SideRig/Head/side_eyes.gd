class_name SideEyes
extends RefCounted
## Eyes that are no longer a person's: a beast's, a demon's, burning, the
## eight trigrams... Each paints its iris in a circle of radius 1, so the
## small eye on a figure and the close-up of the stage show the same one.
## A new kind is an entry in KINDS and a painter.
## [codeblock]
## canvas.transform = Transform2D(0.0, Vector2(1.3, 1.7), 0.0, eye)
## SideEyes.paint_iris(canvas, &"eyes.demon", seconds, true)
## [/codeblock]

const SOULLESS: StringName = &"eyes.soulless"
enum { WHITE, EDGE, MAIN, LIGHT, PUPIL, GLOW }
## By kind: the painter of what is inside the iris, and its colours.
const KINDS: Dictionary[StringName, Array] = {
	&"eyes.beast": [&"_beast", [Color("fff1b8"), Color("7a3d0a"), Color("f0a01c"), Color("ffe25e"), Color("1c1016"), Color("ffc23a")]],
	&"eyes.demon": [&"_demon", [Color("1b0d16"), Color("5e0716"), Color("d8152f"), Color("ff6a4d"), Color("ffe9d6"), Color("ff2b3f")]],
	&"eyes.fire": [&"_fire", [Color("fff0cf"), Color("8a1e12"), Color("f2541e"), Color("ffd23f"), Color("fff8dc"), Color("ff7a26")]],
	&"eyes.trigrams": [&"_trigrams", [Color("fff8e0"), Color("6b4310"), Color("e2aa2a"), Color("fff0a6"), Color("3a2208"), Color("ffd65a")]],
	&"eyes.blossom": [&"_blossom", [Color("fff4f6"), Color("8c1f4e"), Color("f0568c"), Color("ffc0d4"), Color("5c0f35"), Color("ff7fae")]],
	&"eyes.magic": [&"_magic", [Color("d8f6ff"), Color("1c5fae"), Color("48b8f5"), Color("b9f0ff"), Color("ffffff"), Color("5cc8ff")]],
	SOULLESS: [&"_soulless", [Color("f1eef2"), Color("8d8798"), Color("b9b4c4"), Color("d6d2de"), Color("a39dae"), Color("b8b2d0")]],
}
## Three lines each; a set bit is an unbroken line.
const _TRIGRAMS: PackedInt32Array = [7, 3, 5, 1, 0, 4, 2, 6]

static var _painter := SideEyes.new()

var _canvas: ShapeCanvas
var _colors: Array
var _time: float
var _place: Transform2D
var _is_detailed: bool


static func get_colors(eyes_id: StringName) -> Array:
	return KINDS[eyes_id][1]


## Fills the circle of radius 1 around the canvas's origin. `is_detailed`:
## big enough to see fine rays.
static func paint_iris(canvas: ShapeCanvas, eyes_id: StringName, time: float, is_detailed: bool) -> void:
	_painter._canvas = canvas
	_painter._colors = get_colors(eyes_id)
	_painter._time = time
	_painter._place = canvas.transform
	_painter._is_detailed = is_detailed
	_painter._disc(1.0, EDGE)
	_painter._disc(0.88, MAIN)
	Callable(_painter, KINDS[eyes_id][0]).call()
	canvas.transform = _painter._place


func _disc(radius: float, color: int, center := Vector2.ZERO) -> void:
	_canvas.fill(SideBrush.ellipse(center, Vector2(radius, radius), 0.0, 26 if _is_detailed else 12), _colors[color])


func _rays(count: int, from: float, to: float, half: float, color: int, turn: float = 0.0) -> void:
	if not _is_detailed:
		return
	for index: int in count:
		var angle := TAU * index / count + turn
		var reach := to * (0.8 + 0.4 * fposmod(sin((index + 5) * 127.1) * 43758.5453, 1.0))
		_canvas.fill(PackedVector2Array([Vector2.from_angle(angle - half) * from, Vector2.from_angle(angle) * minf(reach, 0.98), Vector2.from_angle(angle + half) * from]), _colors[color])


func _beast() -> void:
	_rays(22, 0.18, 0.84, 0.1, LIGHT)
	var half := 0.17 + 0.03 * sin(_time * 5.0)
	var slit := PackedVector2Array([Vector2(0, -0.86)])
	SideOutline.add_curve(slit, Vector2(half * 2.0, 0), Vector2(0, 0.86))
	SideOutline.add_curve(slit, Vector2(-half * 2.0, 0), Vector2(0, -0.86))
	slit.resize(slit.size() - 1)
	_canvas.fill(slit, _colors[PUPIL])


func _demon() -> void:
	_rays(16, 0.88, 0.36, 0.09, EDGE, _time * 0.3)
	_canvas.fill(SideBrush.dot(Vector2.ZERO, 0.46), Color("2a0410"))
	_disc(0.38, LIGHT)
	_disc(0.25 + 0.03 * sin(_time * 9.0), PUPIL)


func _fire() -> void:
	var count := 5 if _is_detailed else 3
	for layer: Array in [[1.0, Color("ff8a26")], [0.74, _colors[LIGHT]], [0.44, _colors[PUPIL]]]:
		var share: float = layer[0]
		for index: int in count:
			var aside := index - (count - 1) / 2.0
			var tall := (1.45 - absf(aside) * 0.3) * share * (1.0 + 0.12 * sin(_time * 9.0 + index * 2))
			_flame(Vector2(aside * 1.5 / count * share, 0.72), tall, 1.35 / count * share, _time * 9.0 + index * 1.7, layer[1])


func _flame(root: Vector2, tall: float, half: float, phase: float, color: Color) -> void:
	var left := PackedVector2Array([root + Vector2(-half * 0.45, half * 0.4)])
	var right := PackedVector2Array([root + Vector2(half * 0.45, half * 0.4)])
	for step: int in 8:
		var s := step / 7.0
		var middle := root + Vector2(sin(phase - s * 4.4) * half * 0.62 * s, -tall * s)
		var wide := Vector2(half * pow(1.0 - s, 0.8) * (0.62 + 1.2 * sqrt(s)), 0)
		left.append(middle - wide)
		right.append(middle + wide)
	_canvas.fill_strip(left, right, color)


func _trigrams() -> void:
	_canvas.transform = _place * Transform2D(_time * 0.9, Vector2.ZERO)
	if _is_detailed:
		for ring: Vector2 in [Vector2(0.8, 0.05), Vector2(0.42, 0.06)]:
			_canvas.stroke(SideBrush.dot(Vector2.ZERO, ring.x, 32), true, _colors[PUPIL], ring.y)
		for index: int in _TRIGRAMS.size():
			_canvas.transform = _place * Transform2D(_time * 0.9 + index * PI / 4.0, Vector2.ZERO)
			for bar: int in 3:
				var y := -0.73 + bar * 0.095
				for part: Vector2 in ([Vector2(-0.15, 0.15)] if _TRIGRAMS[index] >> bar & 1 else [Vector2(-0.15, -0.03), Vector2(0.03, 0.15)]):
					_canvas.fill(PackedVector2Array([Vector2(part.x, y), Vector2(part.y, y), Vector2(part.y, y + 0.06), Vector2(part.x, y + 0.06)]), _colors[PUPIL])
	_canvas.transform = _place * Transform2D(-_time * 1.6, Vector2.ZERO)
	_disc(0.34, LIGHT)
	var half := PackedVector2Array()
	for step: int in 13:
		half.append(Vector2.from_angle(lerpf(-PI / 2.0, PI / 2.0, step / 12.0)) * 0.34)
	for step: int in range(1, 9):
		half.append(Vector2(0, 0.17) + Vector2.from_angle(lerpf(PI / 2.0, -PI / 2.0, step / 8.0)) * 0.17)
	for step: int in range(1, 8):
		half.append(Vector2(0, -0.17) + Vector2.from_angle(lerpf(PI / 2.0, PI * 1.5, step / 8.0)) * 0.17)
	_canvas.fill(half, _colors[PUPIL])
	if _is_detailed:
		_disc(0.05, LIGHT, Vector2(0, 0.17))
		_disc(0.05, PUPIL, Vector2(0, -0.17))


func _blossom() -> void:
	const PETALS: Array[Vector2] = [Vector2(-0.75, -0.45), Vector2(-0.42, -1.12), Vector2(0.0, -0.88), Vector2(0.42, -1.12), Vector2(0.75, -0.45)]
	_rays(18, 0.88, 0.6, 0.07, EDGE)
	for layer: Array in [[0.68, PUPIL], [0.54, LIGHT]]:
		for index: int in 5:
			_canvas.transform = _place * Transform2D(_time * 0.5 + index * TAU / 5.0, Vector2.ONE * float(layer[0]), 0.0, Vector2.ZERO)
			var petal := PackedVector2Array([Vector2.ZERO])
			for step: int in range(1, 9):
				petal.append(Vector2.ZERO.bezier_interpolate(PETALS[0], PETALS[1], PETALS[2], step / 8.0))
			for step: int in range(1, 8):
				petal.append(PETALS[2].bezier_interpolate(PETALS[3], PETALS[4], Vector2.ZERO, step / 8.0))
			_canvas.fill(petal, _colors[layer[1]])
	_canvas.transform = _place
	_disc(0.17, PUPIL)


func _magic() -> void:
	_rays(20, 0.2, 0.95, 0.12, LIGHT, _time * 0.4)
	_disc(0.56, LIGHT)
	_disc(0.42 + 0.05 * sin(_time * 8.0), PUPIL)


func _soulless() -> void:
	_disc(0.72, LIGHT)
	_disc(0.36, PUPIL)
