class_name FxSky
extends RefCounted
## Paints weather over the whole frame, and what of it lies behind the
## characters (the `_behind` painters). The ground runs near y 0 of the
## frame's units.

const PETALS: Array[Color] = [Color("ff9db5"), Color("ffc4d0"), Color("f47a9a"), Color("ffe1e6")]
const LEAVES: Array[Color] = [Color("f0a63a"), Color("d9622b"), Color("f6cf5e"), Color("a3422a")]
const _MIST := Color("dfe7f5")
## The frame area the counts below are for; wider frames get more.
const _AREA: float = 34000.0
const _GUST_SEC: float = 3.6
const _FIRST_GUST_SEC: float = 0.9


static func _count(p: FxShot, count: int) -> int:
	return roundi(count * p.size * maxf(1.0, p.frame.get_area() / _AREA))


func rain_over(pen: FxPen, p: FxShot) -> void:
	pen.rect(p.frame, Color(0.13, 0.2, 0.37, 0.2))
	_paint_rain(pen, p, p.time, 90, -0.16, 17.0)
	_paint_ripples(pen, p, p.time, 22)


func storm_behind(pen: FxPen, p: FxShot) -> void:
	pen.rect(p.frame, Color(0.08, 0.1, 0.23, 0.5))
	var strike := floorf((p.time - _FIRST_GUST_SEC) / _GUST_SEC)
	var age := p.time - _FIRST_GUST_SEC - strike * _GUST_SEC
	if strike < 0.0 or age > 0.4:
		return
	var left := 1.0 - age / 0.4
	var top := Vector2(p.frame.position.x + p.frame.size.x * (0.2 + 0.6 * FxPen.rnd(strike + 3)), p.frame.position.y)
	pen.glow(top + Vector2(0, 20), 110.0, Color("a9c8ff"), 0.9 * left)
	var colors := FxPalette.get_set(&"ice")
	var points := FxPen.jagged(top - Vector2(0, 5), Vector2(top.x + (FxPen.rnd(strike) - 0.5) * 50.0, top.y * 0.28), strike * 7.0 + floorf(age / 0.09), 20.0)
	pen.bolt(points, 3.2, colors, left)
	pen.bolt(FxPen.jagged(points[14], points[14] + Vector2(30, 34), strike + 5.0, 9.0, 4), 1.5, colors, left)


func storm_over(pen: FxPen, p: FxShot) -> void:
	var t := p.time
	_paint_rain(pen, p, t * 1.25, 150, -0.42, 24.0)
	_paint_ripples(pen, p, t * 1.2, 34)
	for index: int in 5:
		var s := fposmod(t * 0.8 + FxPen.rnd(index), 1.4)
		var spot := p.frame.position + p.frame.size * Vector2(1.15 - s, 0.2 + 0.6 * FxPen.rnd(index)) + Vector2(0, 14.0 * sin(s * 8.0 + index))
		_paint_leaf(pen, spot, t * 7.0 + index, 4.6, Color("4f7a52"), index)
	var light := get_storm_light(t)
	if light > 0.0:
		pen.rect(p.frame, Color(FxPalette.get_set(&"ice")[3], light))


## How bright the sky's own lightning makes the picture.
static func get_storm_light(t: float) -> float:
	if t < _FIRST_GUST_SEC:
		return 0.0
	var age := fposmod(t - _FIRST_GUST_SEC, _GUST_SEC)
	var light := 1.0 if age < 0.08 else (0.35 if age < 0.13 else 0.8 * (1.0 - FxPen.part(age, 0.13, 0.55)))
	return light * 0.33


# Three sheets, the nearest few, long and pale.
func _paint_rain(pen: FxPen, p: FxShot, t: float, count: int, slant: float, length: float) -> void:
	const SHEETS: Array[Array] = [[0.55, 0.45, Color(0.56, 0.69, 0.86, 0.5)], [0.8, 0.7, Color(0.72, 0.82, 0.95, 0.65)], [1.25, 1.1, Color(0.89, 0.94, 1.0, 0.8)]]
	var total := _count(p, count)
	for sheet: Array in SHEETS:
		var depth: float = sheet[0]
		var tall := length * depth
		for index: int in int(total / (3.0 if depth > 1.0 else 1.5)):
			var turn := t * (1.9 + 0.7 * FxPen.rnd(index + depth * 50.0)) * depth + FxPen.rnd(index * 3 + depth * 9.0)
			var fallen := fposmod(turn, 1.0) * (p.frame.size.y + 2.0 * tall) - tall
			var x := p.frame.position.x - 40.0 + FxPen.rnd(index + floorf(turn) * 17.0 + depth * 31.0) * (p.frame.size.x + 80.0 + p.frame.size.y * absf(slant)) + fallen * slant
			var foot := Vector2(x, p.frame.position.y + fallen)
			pen.line(PackedVector2Array([foot, foot + Vector2(-slant, -1.0) * tall]), sheet[2], sheet[1])


func _paint_ripples(pen: FxPen, p: FxShot, t: float, count: int) -> void:
	for index: int in _count(p, count):
		var turn := t * 2.4 + FxPen.rnd(index)
		var s := fposmod(turn, 1.0)
		var beat := floorf(turn)
		var spot := Vector2(p.frame.position.x + FxPen.rnd(index * 5 + beat) * p.frame.size.x, 2.0 + FxPen.rnd(index + beat * 3.0) * (p.frame.end.y - 4.0))
		var color := Color(0.84, 0.91, 1.0, 0.75 * (1.0 - s))
		pen.hoop(spot, Vector2(1.0 + 5.0 * s, 0.4 + 1.3 * s), 0.7, color)
		if s < 0.4:
			var tall := 5.0 * sin(s / 0.4 * PI)
			pen.streak(spot - Vector2(1, 0), Vector2(-1.6, -tall), 0.4, color)
			pen.streak(spot + Vector2(1, 0), Vector2(1.6, -tall * 0.8), 0.4, color)


func snow_over(pen: FxPen, p: FxShot) -> void:
	var t := p.time
	pen.rect(p.frame, Color(0.79, 0.86, 1.0, 0.12))
	for index: int in _count(p, 105):
		var is_near := index % 9 == 0
		var depth := 2.6 if is_near else 0.6 + 0.9 * FxPen.rnd(index)
		var s := fposmod(t * (0.07 + 0.06 * depth) + FxPen.rnd(index + 2), 1.0)
		var x := fposmod(FxPen.rnd(index + 8) * (p.frame.size.x + 20.0) + sin(t * 0.9 + index) * 6.0 * depth - t * 5.0 * depth, p.frame.size.x + 20.0)
		var spot := p.frame.position + Vector2(x - 10.0, s * (p.frame.size.y + 12.0) - 6.0)
		if is_near:
			pen.glow(spot, 6.5, Color.WHITE, 0.75)
		else:
			pen.dot(spot, 1.15 * depth, Color(1, 1, 1, 0.92))


func fog_behind(pen: FxPen, p: FxShot) -> void:
	_paint_banks(pen, p, 0.5, -28.0, 0)


func fog_over(pen: FxPen, p: FxShot) -> void:
	_paint_banks(pen, p, 0.6, -4.0, 9)
	pen.rect(p.frame, Color(0.8, 0.85, 0.92, 0.1))


func _paint_banks(pen: FxPen, p: FxShot, strength: float, y: float, seed: int) -> void:
	for index: int in 9:
		var half := 70.0 + 70.0 * FxPen.rnd(index + seed)
		var x := p.frame.position.x - half + fposmod(FxPen.rnd(index + seed + 20) * (p.frame.size.x + 2.0 * half) + p.time * (5.0 + 9.0 * FxPen.rnd(index + seed + 5)), p.frame.size.x + 2.0 * half)
		pen.haze(Vector2(x, y + (FxPen.rnd(index + seed + 9) - 0.5) * 44.0), half, _MIST, strength * (0.75 + 0.25 * sin(p.time * 0.7 + index)), 0.24)


func falling_petals_over(pen: FxPen, p: FxShot) -> void:
	_paint_flight(pen, p, 34, paint_petal, PETALS, 20.0, 0.14)


func falling_leaves_over(pen: FxPen, p: FxShot) -> void:
	_paint_flight(pen, p, 24, _paint_leaf, LEAVES, 34.0, 0.15)


func _paint_flight(pen: FxPen, p: FxShot, count: int, painter: Callable, colors: Array[Color], wind: float, fall: float) -> void:
	var t := p.time
	for index: int in _count(p, count):
		var depth := 2.0 if index % 11 == 0 else 0.7 + 0.6 * FxPen.rnd(index)
		var s := fposmod(t * fall * (0.7 + 0.6 * FxPen.rnd(index + 5)) + FxPen.rnd(index + 2), 1.0)
		var x := fposmod(FxPen.rnd(index + 8) * (p.frame.size.x + 28.0) - t * wind * depth + sin(t * 1.6 + index * 2) * 9.0, p.frame.size.x + 28.0)
		var spot := p.frame.position + Vector2(x - 14.0, s * (p.frame.size.y + 16.0) - 8.0 + 4.0 * sin(t * 2.2 + index))
		painter.call(pen, spot, t * (1.0 + FxPen.rnd(index)) * 1.5 + index * 2, 2.9 * depth, colors[index % colors.size()], index)


## A cherry petal turning over in the air.
static func paint_petal(pen: FxPen, spot: Vector2, turn: float, size: float, color: Color, index: int) -> void:
	pen.at(spot, turn, Vector2(size, size * (0.35 + 0.65 * absf(cos(turn * 1.7 + index)))))
	pen.path("M-1 0Q-0.6-0.72 0.1-0.74Q0.8-0.7 1-0.16L0.72 0L1 0.2Q0.75 0.68 0.1 0.72Q-0.6 0.7-1 0Z", color)
	pen.home()


static func _paint_leaf(pen: FxPen, spot: Vector2, turn: float, size: float, color: Color, index: int) -> void:
	pen.at(spot, turn, Vector2(size, size * (0.3 + 0.7 * absf(cos(turn * 1.3 + index)))))
	pen.path("M-1.3 0Q0-0.8 1.5 0Q0 0.8-1.3 0Z", color)
	pen.line(PackedVector2Array([Vector2(-1.3, 0), Vector2(1.1, 0)]), Color(0.12, 0.08, 0.16, 0.45), 0.14)
	pen.home()


func embers_over(pen: FxPen, p: FxShot) -> void:
	var t := p.time
	pen.glow(Vector2(p.frame.get_center().x, p.frame.end.y), p.frame.size.x * 0.7, p.colors[1], 0.35, 0.7)
	for index: int in roundi(46 * p.size * maxf(1.0, p.frame.size.x / 180.0)):
		var depth := 0.5 + FxPen.rnd(index) * 1.1
		var s := fposmod(t * (0.1 + 0.13 * FxPen.rnd(index + 5)) + FxPen.rnd(index + 9), 1.0)
		var x := fposmod(FxPen.rnd(index + 31) * p.frame.size.x * 1.3 + s * 60.0 * depth + sin(t * 1.4 + index) * 7.0, p.frame.size.x + 40.0)
		var spot := p.frame.position + Vector2(x - 20.0, p.frame.size.y * (1.04 - s * 1.1))
		var light := 0.6 + 0.4 * sin(t * 7.0 + index * 3)
		if index % 5 == 0:
			pen.glow(spot, 8.0 * depth, p.colors[2], 0.7 * light)
		pen.at(spot, t * 2.0 + index)
		pen.rect(Rect2(-0.9 * depth, -0.6 * depth, 1.8 * depth, 1.2 * depth), Color(p.colors[2 + index % 3], light * minf(1.0, (1.0 - s) * 5.0)))
		pen.home()


func fireflies_over(pen: FxPen, p: FxShot) -> void:
	var t := p.time
	for index: int in _count(p, 20):
		var share := Vector2(FxPen.rnd(index) + 0.09 * sin(t * 0.5 + index * 2) + 0.03 * sin(t * 1.7 + index), 0.3 + 0.62 * FxPen.rnd(index + 4) + 0.05 * sin(t * 0.8 + index * 3))
		var spot := p.frame.position + p.frame.size * share
		var light := pow(maxf(0.0, sin(t * 1.5 + index * 2.1)), 0.7)
		pen.glow(spot, 13.0, Color("c9f25a"), 0.95 * light)
		pen.dot(spot, 1.4 * light, Color("fbffd8"))


func sunbeams_over(pen: FxPen, p: FxShot) -> void:
	var t := p.time
	var top := p.frame.position.y
	var slope := p.frame.size.y * 0.42
	for index: int in 6:
		var x := p.frame.position.x + p.frame.size.x * (0.05 + index * 0.2) + 5.0 * sin(t * 0.3 + index)
		var wide := 6.0 + 17.0 * FxPen.rnd(index + 2)
		var strength := 0.5 * clampf(0.55 + 0.35 * sin(t * 0.6 + index * 1.9), 0.0, 1.0) * pen.alpha
		var beam := PackedVector2Array([Vector2(x, top - 5.0), Vector2(x + wide, top - 5.0), Vector2(x + wide * 2.0 - slope, p.frame.end.y), Vector2(x - wide * 0.6 - slope, p.frame.end.y)])
		pen.canvas.fill_gradient(beam, Vector2(0, top), Vector2(0, top + p.frame.size.y * 0.95), PackedFloat32Array([0.0, 1.0]), PackedColorArray([Color(FxPen.lit(p.colors[3]), strength), Color(FxPen.lit(p.colors[2]), 0.0)]))
	for index: int in _count(p, 26):
		var spot := p.frame.position + Vector2(fposmod(FxPen.rnd(index) * p.frame.size.x + t * 3.0 * FxPen.rnd(index + 5) + 6.0 * sin(t * 0.6 + index), p.frame.size.x), fposmod(FxPen.rnd(index + 3) * p.frame.size.y - t * 2.4, p.frame.size.y))
		pen.dot(spot, 0.5 + 0.7 * FxPen.rnd(index + 7), Color(p.colors[4], 0.25 + 0.6 * maxf(0.0, sin(t + index * 2))))
