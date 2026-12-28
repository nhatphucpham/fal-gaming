class_name FxSlash
extends RefCounted
## Paints the light a blade leaves. A plain cut, the last cut of a series
## and a thrust (FxShot.blow) have forms of their own, and blows that follow
## each other take turns among them.

const _RADIUS: float = 58.0


func slash(pen: FxPen, p: FxShot) -> void:
	match p.blow:
		FxShot.Blow.HEAVY:
			[_cross, _whirl, _split][p.get_form(3)].call(pen, p)
		FxShot.Blow.THRUST:
			[_needle, _flurry, _drill][p.get_form(3)].call(pen, p)
		_:
			[_falling_moon, _brush, _line, _rising_moon, _twins, _ribbon][p.get_form(6)].call(pen, p)
	pen.home()


# --- Cuts ---

func _falling_moon(pen: FxPen, p: FxShot) -> void:
	_moon(pen, p, p.time, Transform2D(0.0, Vector2(1.0, 0.82), 0.0, Vector2.ZERO), 1.0)
	_glitter(pen, p)


# With paler ones behind it, as if the blade were seen three times.
func _rising_moon(pen: FxPen, p: FxShot) -> void:
	var opacity := pen.alpha
	for ghost: int in [2, 1]:
		pen.alpha = opacity * (0.5 - 0.17 * ghost)
		_moon(pen, p, p.time - 0.04 * ghost, Transform2D(0.2 - 0.16 * ghost, Vector2(0.95 - 0.06 * ghost, -0.76), 0.0, Vector2.ZERO), 0.7)
	pen.alpha = opacity
	_moon(pen, p, p.time, Transform2D(0.2, Vector2(0.95, -0.76), 0.0, Vector2.ZERO), 0.8)


# A dry brush: many hairs, each of its own length.
func _brush(pen: FxPen, p: FxShot) -> void:
	const HAIRS: int = 9
	var t := p.time
	var turn := -0.35 + 0.5 * FxPen.rnd(1)
	pen.at(Vector2.ZERO, turn, Vector2(1.05, 0.7))
	for hair: int in HAIRS:
		var late := 0.05 * FxPen.rnd(hair + 3)
		var head := FxPen.out((t - late) / 0.13)
		var tail := FxPen.ease_in(FxPen.part(t, 0.1 + late, 0.34 + 0.14 * FxPen.rnd(hair + 8)))
		var from := -2.7 + 0.5 * FxPen.rnd(hair + 20)
		var to := 0.7 + 0.5 * FxPen.rnd(hair + 30)
		var color: Color = Color.WHITE if hair % 3 == 1 else p.colors[2 + hair % 2]
		pen.crescent(_RADIUS + 4.0 - hair * 2.6, from, to, 1.6 + 2.6 * FxPen.rnd(hair + 40), tail, head, color)


# Too fast to see: a hair of light right across, that opens and is gone.
func _line(pen: FxPen, p: FxShot) -> void:
	var angle: float = [-0.62, 0.5, -0.14][posmod(p.variant / 6, 3)]
	_stroke(pen, p, p.time, angle, 88.0, 1.0)


# Two short ones side by side, the second a moment later.
func _twins(pen: FxPen, p: FxShot) -> void:
	for index: int in 2:
		_moon(pen, p, p.time - 0.08 * index, Transform2D(-0.5, Vector2(0.72, 0.6), 0.0, Vector2(-8.0 + 20.0 * index, -13.0 + 24.0 * index)), 0.75)


# The blade turns over on its way: down, back and through.
func _ribbon(pen: FxPen, p: FxShot) -> void:
	const STEPS: int = 34
	var t := p.time
	var head := FxPen.out(0.1 + t / 0.17)
	var tail := FxPen.ease_in(FxPen.part(t, 0.12, 0.44))
	if head - tail < 0.02:
		return
	for layer: Array in [[1.35, p.colors[1]], [1.0, p.colors[2]], [0.5, Color.WHITE]]:
		var way := PackedVector2Array()
		for step: int in STEPS + 1:
			var s := lerpf(tail, head, float(step) / STEPS)
			way.append(Vector2(-50.0 + 112.0 * s + 9.0 * sin(s * TAU), -40.0 * cos(s * PI * 1.45)))
		var widths := PackedFloat32Array()
		for step: int in STEPS + 1:
			widths.append(6.5 * layer[0] * pow(sin(PI * step / STEPS), 0.8) * (1.0 - 0.5 * tail))
		var left := ShapeCanvas.offset(way, widths)
		for step: int in widths.size():
			widths[step] *= -1.0
		pen.strip(left, ShapeCanvas.offset(way, widths), layer[1])


# --- The last cut of a series ---

func _cross(pen: FxPen, p: FxShot) -> void:
	_stroke(pen, p, p.time, 0.72, 92.0, 1.25)
	_stroke(pen, p, p.time - 0.09, -0.72, 98.0, 1.5)
	if p.time > 0.09:
		var left := 1.0 - FxPen.part(p.time, 0.09, 0.3)
		pen.glow(Vector2.ZERO, 40.0, p.colors[2], 0.6 * left)


# All the way round, seen from a little above.
func _whirl(pen: FxPen, p: FxShot) -> void:
	for index: int in 2:
		var t := p.time - 0.06 * index
		var head := FxPen.out(t / 0.24)
		var tail := FxPen.ease_in(FxPen.part(t, 0.1, 0.45))
		pen.at(Vector2(0, 6.0 - 16.0 * index), -0.14, Vector2(1.25 - 0.3 * index, 0.42))
		var thick := 15.0 - 5.0 * index
		pen.crescent(_RADIUS + 1.0, -3.6, 2.4, thick * 1.2, tail, head, p.colors[1])
		pen.crescent(_RADIUS, -3.6, 2.4, thick, tail, head, p.colors[2])
		pen.crescent(_RADIUS - 0.8, -3.5, 2.3, thick * 0.55, tail, head, Color.WHITE)
	pen.home()
	_glitter(pen, p)


# From overhead to the ground, which it leaves splinters on.
func _split(pen: FxPen, p: FxShot) -> void:
	var t := p.time
	_moon(pen, p, t, Transform2D(0.35, Vector2(0.8, 1.15), 0.0, Vector2(-10, 2)), 1.25)
	pen.home()
	for index: int in 9:
		var age := t - 0.07
		if age > 0.0:
			var way := Vector2.from_angle(-0.15 - 1.5 * FxPen.rnd(index)) * (30.0 + 50.0 * FxPen.rnd(index + 5))
			pen.streak(Vector2(14, p.ground - 3.0) + way * FxPen.out(age / 0.3), way * 0.3 * (1.0 - age / 0.42), 1.5 * (1.0 - FxPen.part(age, 0.1, 0.42)), p.colors[2 + index % 3])


# --- Thrusts ---

func _needle(pen: FxPen, p: FxShot) -> void:
	_stroke(pen, p, p.time, 0.0, 94.0, 1.1)
	# The air it drives apart.
	for ring: int in 3:
		var age := p.time - 0.03 * ring
		if age > 0.0:
			var left := 1.0 - FxPen.part(age, 0.08, 0.36)
			pen.hoop(Vector2(-18.0 + 26.0 * ring, 0), Vector2(5.0, 17.0 - 3.5 * ring) * (0.4 + FxPen.out(age / 0.3)), 2.0 * left, Color(p.colors[3], left))


func _flurry(pen: FxPen, p: FxShot) -> void:
	for index: int in 5:
		var up := (index * 2 % 5 - 2) * 9.0
		var t := p.time - 0.045 * index
		if t > 0.0:
			var left := 1.0 - FxPen.part(t, 0.06, 0.24)
			var from := Vector2(-62.0 + 14.0 * FxPen.rnd(index), up * 1.2)
			var way := Vector2(112.0, -up * 0.5) * FxPen.out(0.3 + t / 0.08)
			pen.streak(from, way, 3.4 * left, p.colors[2])
			pen.streak(from, way, 1.7 * left, Color.WHITE)


# Two threads winding about a third.
func _drill(pen: FxPen, p: FxShot) -> void:
	const STEPS: int = 30
	var t := p.time
	var head := FxPen.out(0.2 + t / 0.12)
	var tail := FxPen.ease_in(FxPen.part(t, 0.12, 0.42))
	for thread: int in 2:
		var way := PackedVector2Array()
		for step: int in STEPS + 1:
			var s := lerpf(tail, head, float(step) / STEPS)
			way.append(Vector2(-64.0 + 124.0 * s, 15.0 * (1.0 - s) * sin(s * 13.0 + thread * PI - t * 14.0)))
		if head - tail > 0.03:
			pen.line(way, p.colors[2 + thread], 2.6 * (1.0 - tail))
	_stroke(pen, p, t, 0.0, 78.0, 0.6)


# --- What they are made of ---

func _moon(pen: FxPen, p: FxShot, t: float, way: Transform2D, thick: float) -> void:
	const FROM: float = -2.5
	const TO: float = 1.05
	if t < 0.0:
		return
	var head := FxPen.out(0.2 + t / 0.1)
	var tail := FxPen.ease_in(FxPen.part(t, 0.1, 0.42))
	var wide := _RADIUS * 0.25 * thick * (1.0 - FxPen.part(t, 0.14, 0.5))
	pen.at(way.origin, way.get_rotation(), way.get_scale())
	pen.crescent(_RADIUS + 1.0, FROM, TO, wide * 1.18, tail, head, p.colors[1])
	pen.crescent(_RADIUS, FROM, TO, wide, tail, head, p.colors[2])
	pen.crescent(_RADIUS - 0.6, FROM + 0.07, TO - 0.03, wide * 0.62, tail, head, Color.WHITE)


# A straight cut through the middle, `half` to either side.
func _stroke(pen: FxPen, p: FxShot, t: float, angle: float, half: float, thick: float) -> void:
	if t < 0.0:
		return
	pen.at(Vector2.ZERO, angle)
	var head := lerpf(-half, half, FxPen.out(0.25 + t / 0.07))
	var tail := lerpf(-half, half, FxPen.ease_in(FxPen.part(t, 0.12, 0.4)))
	var wide := thick * (1.4 + 4.2 * FxPen.swell(FxPen.part(t, 0.0, 0.4)))
	for layer: Array in [[1.5, p.colors[1]], [1.0, p.colors[2]], [0.5, Color.WHITE]]:
		var side: float = wide * layer[0]
		var middle := lerpf(tail, head, 0.55)
		pen.fill(PackedVector2Array([Vector2(tail, 0), Vector2(middle, -side), Vector2(head, 0), Vector2(middle, side)]), layer[1])
	pen.home()


func _glitter(pen: FxPen, p: FxShot) -> void:
	pen.home()
	for index: int in 6:
		var angle := lerpf(-2.5, 1.05, (index + 0.5) / 6.0)
		var far := _RADIUS + 3.0 + 26.0 * FxPen.out(p.time / 0.4) * FxPen.rnd(index + 2)
		pen.star(Vector2.from_angle(angle) * far * Vector2(1.0, 0.8), 3.4 * (1.0 - p.time / 0.5), 4, 0.25, angle, p.colors[4])
