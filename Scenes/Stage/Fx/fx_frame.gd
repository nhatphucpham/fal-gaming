class_name FxFrame
extends RefCounted
## Paints effects that cover the picture: speed and focus lines, spreading
## ink, a whipping camera. The `_grade` functions say how the picture's own
## colours change under them.

const INK := Color("191022")
## When the ink, and the whipping camera, hide everything: the moment for
## the next scene.
const INK_FULL_SEC: float = 1.2
const WHIP_FULL_SEC: float = 0.4
const _WHIP_COLORS: Array[Color] = [Color("3b2a55"), Color("8d3b54"), Color("e8845c"), Color("ffd9a0"), Color("5c4a80"), Color("fff4e0")]
const _HEART_SEC: float = 0.95


## What a frame effect does to the colours of the picture under it.
class Grade:
	extends RefCounted
	## 0 as they are, 1 grey.
	var grey: float = 0.0
	## 1: a negative in hard light.
	var negative: float = 0.0
	## Multiplied and added.
	var tint := Color.WHITE
	var lift := Color.BLACK
	## The colour the rim fades to, and where that begins (0 middle, 1
	## corners).
	var rim := Color.TRANSPARENT
	var rim_from: float = 0.5
	## A second one over it.
	var edge := Color.TRANSPARENT
	var edge_from: float = 0.5
	## Above 0 the picture is a memory, by a shader of its own, and the rest
	## counts for nothing. `veil` 1: all light, as it comes and goes; `time`
	## and `shift` move its light and grain.
	var memory: float = 0.0
	var veil: float = 0.0
	var time: float = 0.0
	var shift: float = 0.0


	## Only `part` (0..1) of it.
	func fade(part: float) -> void:
		grey *= part
		negative *= part
		tint = Color.WHITE.lerp(tint, part)
		lift = Color.BLACK.lerp(lift, part)
		rim.a *= part
		edge.a *= part
		memory *= part


	func is_seen() -> bool:
		return memory > 0.0 or grey > 0.0 or negative > 0.0 or rim.a > 0.0 or lift != Color.BLACK or tint != Color.WHITE


func speed_lines_over(pen: FxPen, p: FxShot) -> void:
	var frame := p.frame
	for index: int in roundi(40.0 * maxf(1.0, frame.get_area() / 34000.0)):
		var turn := p.time * (1.7 + 1.6 * FxPen.rnd(index)) + FxPen.rnd(index + 4)
		var s := fposmod(turn, 1.0)
		var u := FxPen.rnd(index * 3 + floorf(turn) * 7.0)
		var length := 40.0 + 90.0 * FxPen.rnd(index + 9)
		var x := frame.end.x + length - s * (frame.size.x + 2.0 * length) if p.side > 0.0 else frame.position.x - length + s * (frame.size.x + 2.0 * length)
		# Fewer over the runner.
		var strength := 0.75 * (0.35 if absf(u - 0.6) < 0.2 else 1.0)
		pen.streak(Vector2(x, frame.position.y + frame.size.y * u), Vector2(p.side * length, 0), 0.6 + 1.1 * FxPen.rnd(index + 2), Color(Color.WHITE if index % 4 else Color("ffe7b8"), strength))


func focus_lines_over(pen: FxPen, p: FxShot) -> void:
	_paint_focus(pen, p, floorf(p.time * 12.0), 1.0)


func _paint_focus(pen: FxPen, p: FxShot, beat: float, strength: float) -> void:
	var far := p.frame.size.length()
	var clear := minf(p.frame.size.x, p.frame.size.y) * 0.4 / (0.6 + 0.4 * strength)
	for layer: Array in [[Color.WHITE, 0, 46], [FxPen.INK, 500, 54]]:
		var count: int = layer[2]
		for index: int in count:
			var angle := (index + FxPen.rnd(index + beat * 13.0 + layer[1])) / count * TAU
			var wide := (0.006 + 0.024 * FxPen.rnd(index + beat * 7.0 + layer[1])) * strength
			var from := clear * (1.0 + 0.5 * FxPen.rnd(index + beat * 3.0 + layer[1]))
			var tip := p.focus + Vector2.from_angle(angle) * from * Vector2(1.0, 1.15)
			pen.strip(PackedVector2Array([tip, p.focus + Vector2.from_angle(angle - wide) * far]), PackedVector2Array([tip, p.focus + Vector2.from_angle(angle + wide) * far]), layer[0])


const _NEGATIVE_SEC: float = 0.13


func impact_frame_over(pen: FxPen, p: FxShot) -> void:
	if p.time < _NEGATIVE_SEC:
		_paint_focus(pen, p, 1.0, 1.1)
	else:
		pen.rect(p.frame, Color(1, 1, 1, 0.85 * (1.0 - FxPen.part(p.time, _NEGATIVE_SEC, 0.5))))


func impact_frame_grade(p: FxShot) -> Grade:
	var grade := Grade.new()
	if p.time < _NEGATIVE_SEC:
		grade.grey = 1.0
		grade.negative = 1.0
	return grade


func ink_over(pen: FxPen, p: FxShot) -> void:
	const POOLS: PackedVector2Array = [Vector2(0.15, 0.2), Vector2(0.85, 0.12), Vector2(0.5, 0.55), Vector2(0.1, 0.85), Vector2(0.92, 0.75), Vector2(0.6, 0.98)]
	const STEPS: int = 72
	var spread := FxPen.ease_in(p.time / 1.05) if p.time < INK_FULL_SEC else 1.0 - FxPen.out((p.time - 1.3) / 1.05)
	if spread >= 1.0:
		pen.rect(p.frame, INK)
		return
	for pool: int in POOLS.size():
		var center := p.frame.position + p.frame.size * POOLS[pool]
		var radius := p.frame.size.length() * 0.44 * clampf(spread * 1.25 - 0.05 * pool, 0.0, 1.2)
		if radius <= 0.1:
			continue
		var outline := PackedVector2Array()
		for step: int in STEPS:
			var angle := TAU * step / STEPS
			outline.append(center + Vector2.from_angle(angle) * radius * (1.0 + 0.13 * sin(angle * 3.0 + pool * 2 + spread * 2.0) + 0.08 * sin(angle * 7.0 + pool) + 0.05 * sin(angle * 13.0 + pool * 3)))
		pen.fill(outline, INK)
		for index: int in 16:
			pen.dot(center + Vector2.from_angle(FxPen.rnd(index + pool * 20) * TAU) * radius * (1.06 + 0.28 * FxPen.rnd(index + pool * 9)), radius * 0.045 * FxPen.rnd(index + 3), INK)


func whip_pan_over(pen: FxPen, p: FxShot) -> void:
	const ROWS: int = 60
	var strength := pow(FxPen.swell(p.time / (2.0 * WHIP_FULL_SEC)), 1.6)
	var tall := p.frame.size.y / ROWS
	for row: int in ROWS:
		var y := p.frame.position.y + row * tall
		var color := _WHIP_COLORS[int(FxPen.rnd(row + 3) * _WHIP_COLORS.size())]
		var length := p.frame.size.x * (0.7 + 0.8 * FxPen.rnd(row + 8))
		var s := fposmod(p.time * 2.6 + FxPen.rnd(row), 1.0)
		var x := p.frame.position.x - length + (p.frame.size.x + length) * (1.0 - s if p.side > 0.0 else s)
		pen.rect(Rect2(x, y, length, tall + 0.6), Color(color, clampf(strength * 1.25 - 0.35 * FxPen.rnd(row), 0.0, 1.0)))
		pen.rect(Rect2(p.frame.position.x, y, p.frame.size.x, tall + 0.6), Color(color, clampf(strength * 1.1 - 0.4, 0.0, 1.0)))


## Dust in the light of a memory, near ones out of focus; the light itself is
## the grade.
func memory_over(pen: FxPen, p: FxShot) -> void:
	const MOTE := Color("ffe9bd")
	const NEAR: int = 7
	const PER_AREA: float = 1.0 / 2200.0
	for index: int in NEAR + roundi(p.frame.get_area() * PER_AREA):
		var is_near := index < NEAR
		var turn := p.time * (0.035 + 0.04 * FxPen.rnd(index + 5)) + FxPen.rnd(index + 60)
		var s := fposmod(turn, 1.0)
		var lap := floorf(turn) * 13.0
		var spot := p.frame.position + p.frame.size * Vector2(FxPen.rnd(index * 3 + lap), 1.05 - (0.35 + 0.5 * FxPen.rnd(index + 8 + lap)) * s - 0.6 * FxPen.rnd(index + 21 + lap))
		spot.x += 7.0 * sin(p.time * (0.25 + 0.3 * FxPen.rnd(index + 2)) + index)
		var shine := FxPen.swell(s) * (0.7 + 0.3 * sin(p.time * 1.4 + index * 2.3))
		if is_near:
			pen.haze(spot, 4.0 + 5.0 * FxPen.rnd(index + 12), MOTE, 0.2 * shine)
		else:
			pen.haze(spot, 0.8 + 0.9 * FxPen.rnd(index + 12), MOTE, 0.85 * shine)


## Comes and goes through a wash of light.
func memory_grade(p: FxShot) -> Grade:
	const VEIL_SEC: float = 1.3
	var grade := Grade.new()
	grade.memory = 1.0
	grade.veil = pow(1.0 - FxPen.part(minf(p.time, p.seconds - p.time), 0.0, VEIL_SEC), 2.0)
	grade.time = p.time
	grade.shift = FxPen.rnd(1.0) * 40.0
	return grade


## The rim beats like a heart.
func danger_grade(p: FxShot) -> Grade:
	var s := fposmod(p.time, _HEART_SEC) / _HEART_SEC
	var beat := exp(-pow((s - 0.12) / 0.07, 2.0)) + 0.65 * exp(-pow((s - 0.34) / 0.08, 2.0))
	var grade := Grade.new()
	grade.grey = 0.45
	grade.rim = Color(p.colors[0], minf(0.75 + 0.25 * beat, 1.0))
	grade.rim_from = 0.42 - 0.1 * beat
	grade.edge = Color(p.colors[1], minf(0.25 + 0.6 * beat, 1.0))
	grade.edge_from = 0.62 - 0.12 * beat
	return grade
