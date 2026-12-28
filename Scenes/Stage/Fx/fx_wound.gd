class_name FxWound
extends RefCounted
## Paints what a blade does to a body: red ink rather than gore. It runs
## the way the blow went, and its colour is up to who is struck (stone
## chips, wood bleeds sap).

const FORMS: int = 5
const _GRAVITY: float = 420.0


func wound(pen: FxPen, p: FxShot) -> void:
	if p.blow == FxShot.Blow.DRIP:
		_drip(pen, p)
		return
	[_spurt, _slit, _splash, _scraps, _mist][p.get_form(FORMS)].call(pen, p)
	_flash(pen, p)


# The moment of contact, whatever follows.
func _flash(pen: FxPen, p: FxShot) -> void:
	var left := 1.0 - p.time / 0.13
	if left > 0.0:
		pen.star(Vector2.ZERO, 25.0 * left, 4, 0.14, -0.5 + FxPen.rnd(2), Color.WHITE)


# A fan of drops, long while they fly; they leave spots on the ground.
func _spurt(pen: FxPen, p: FxShot) -> void:
	_throw_drops(pen, p, 24, -0.75, 1.3, 1.5)


# The cut itself opens across the chest.
func _slit(pen: FxPen, p: FxShot) -> void:
	var t := p.time
	var angle := 0.9 if FxPen.rnd(4) > 0.5 else -0.8
	var along := Vector2.from_angle(angle) * 21.0
	var side := along.normalized().orthogonal()
	var grown := FxPen.out(t / 0.1)
	# Gone before the body has moved away from under it.
	var left := 1.0 - FxPen.part(t, 0.08, 0.24)
	var wide := (1.0 + 3.2 * FxPen.swell(t / 0.24)) * left
	for layer: Array in [[1.7, p.colors[0]], [1.0, p.colors[2]], [0.35, p.colors[4]]]:
		var half: float = wide * layer[0]
		pen.fill(PackedVector2Array([-along * grown, side * half, along * grown, -side * half]), layer[1])
	_throw_drops(pen, p, 14, -0.3, 0.7, 1.1)


# One flick of a full brush: a stroke, blots, and specks beyond.
func _splash(pen: FxPen, p: FxShot) -> void:
	var t := p.time
	var angle := -0.75 + 0.5 * FxPen.rnd(3)
	var left := 1.0 - FxPen.part(t, 0.4, 0.95)
	var reach := FxPen.out(t / 0.14)
	# The stroke flies off after its tip; the specks hang on a little.
	var gone := FxPen.part(t, 0.1, 0.42)
	pen.at(Vector2.ZERO, angle)
	for index: int in 7:
		var y := (FxPen.rnd(index + 30) - 0.5) * 15.0
		var far := (18.0 + 40.0 * FxPen.rnd(index)) * reach
		pen.streak(Vector2(-8.0 + 12.0 * FxPen.rnd(index + 36) + far * gone, y * (0.35 + gone)), Vector2(far, y) * (1.0 - 0.6 * gone), (1.0 + 1.5 * FxPen.rnd(index + 40)) * (1.0 - gone), p.colors[1 if index % 2 else 2])
	for index: int in 18:
		var far := (20.0 + 66.0 * FxPen.rnd(index + 6)) * (reach + 0.12 * t)
		var radius := (0.7 + 2.0 * pow(FxPen.rnd(index + 12), 3.0)) * left
		pen.oval(Vector2(far, (FxPen.rnd(index + 18) - 0.5) * far * 0.6), Vector2(radius * 1.5, radius), p.colors[1 if index % 3 else 2])
	pen.home()


# The sleeve took most of it: rags of the coat whirl off.
func _scraps(pen: FxPen, p: FxShot) -> void:
	var t := p.time
	var left := 1.0 - FxPen.part(t, 0.65, 1.1)
	for index: int in 7:
		var speed := Vector2.from_angle(-0.7 + (FxPen.rnd(index) - 0.5) * 1.6) * (70.0 + 80.0 * FxPen.rnd(index + 4))
		# Cloth soon loses its way and sinks.
		var spot := speed * 0.35 * (1.0 - exp(-t / 0.35)) + Vector2(5.0 * sin(t * 9.0 + index), 46.0 * t * t)
		var size := (3.0 + 3.4 * FxPen.rnd(index + 8)) * left
		pen.at(spot, t * (5.0 + 5.0 * FxPen.rnd(index + 2)) + index, Vector2(size, size * (0.35 + 0.65 * absf(cos(t * 8.0 + index)))))
		pen.inked(PackedVector2Array([Vector2(-1.0, -0.5), Vector2(0.3, -0.9), Vector2(1.1, 0.2), Vector2(0.1, 0.4), Vector2(-0.5, 0.9)]), p.cloth if index % 2 else p.cloth.darkened(0.22), 0.4)
	pen.home()
	_throw_drops(pen, p, 7, -0.5, 1.0, 0.85)


# So quick that it hangs in the air, with one arc of drops through it.
func _mist(pen: FxPen, p: FxShot) -> void:
	var t := p.time
	var left := 1.0 - FxPen.part(t, 0.1, 0.8)
	for index: int in 5:
		var spot := Vector2(6.0 + 11.0 * index, -4.0 - 5.0 * index) * FxPen.out(t / 0.35)
		pen.haze(spot + Vector2(0, 7.0 * (FxPen.rnd(index) - 0.5)), 10.0 + 4.0 * index + 12.0 * t, p.colors[2], 0.5 * left)
	for index: int in 13:
		var s := index / 12.0
		var spot := Vector2.from_angle(-2.0 + 2.5 * s) * Vector2(44.0, 34.0) * FxPen.out(t / 0.2) + Vector2(12.0, 14.0 + 120.0 * t * t)
		pen.dot(spot, 2.5 * FxPen.swell(0.12 + 0.8 * s) * left, p.colors[1])


# Drop by drop, from a wound that is held.
func _drip(pen: FxPen, p: FxShot) -> void:
	const FALL_SEC: float = 0.34
	for index: int in 6:
		var age := p.time - 0.12 - 0.22 * index
		if age <= 0.0:
			continue
		var x := 5.0 + 5.0 * (FxPen.rnd(index) - 0.5)
		var spot := Vector2(x, minf(p.ground, p.ground * pow(age / FALL_SEC, 2.0)))
		if age < FALL_SEC:
			pen.streak(spot - Vector2(0, 6), Vector2(0, 8), 1.8, p.colors[1])
		else:
			_paint_spot(pen, p, Vector2(x * 1.6, p.ground), 2.2 + FxPen.rnd(index + 3), age - FALL_SEC)


func _throw_drops(pen: FxPen, p: FxShot, count: int, angle: float, fan: float, power: float) -> void:
	var t := p.time
	for index: int in count:
		var speed := Vector2.from_angle(angle + (FxPen.rnd(index + 50) - 0.5) * fan) * (50.0 + 130.0 * FxPen.rnd(index + 60)) * power
		var radius := 0.9 + 1.7 * pow(FxPen.rnd(index + 70), 2.0)
		var lands := (-speed.y + sqrt(speed.y * speed.y + 2.0 * _GRAVITY * p.ground)) / _GRAVITY
		if t < lands:
			var now := speed + Vector2(0, _GRAVITY * t)
			var spot := speed * t + Vector2(0, _GRAVITY * t * t / 2.0)
			pen.streak(spot - now * 0.035, now * 0.045, radius, p.colors[1 if index % 3 else 2])
		else:
			_paint_spot(pen, p, Vector2(speed.x * lands, p.ground), radius, t - lands)


func _paint_spot(pen: FxPen, p: FxShot, at: Vector2, radius: float, age: float) -> void:
	var left := 1.0 - FxPen.part(p.time, p.seconds - 0.35, p.seconds)
	pen.oval(at, Vector2(2.4, 0.7) * radius * FxPen.out(0.4 + age / 0.12), Color(p.colors[1], left))
