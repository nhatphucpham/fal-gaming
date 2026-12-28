class_name FxHeaven
extends RefCounted
## Paints what a chant calls down from the sky. The ground is seen from a
## little above and the sky from below: whatever lies flat is a narrow oval,
## a column is round, and what stands round somebody is half behind and half
## before them. It is cast towards +x.

## How long after it begins it is down.
const FALL_SEC: float = 0.62
## Where it comes from, above the ground.
const SKY: float = 260.0
## How flat a circle on the ground is seen, and one in the sky.
const GROUND: float = 0.24
const _CROWN: float = 98.0
const _MIDDLE: float = 60.0

enum Body { HAND, PILLAR, BLADES, BOLT, METEOR, ICICLES, TWISTER, CASCADE, BOULDERS }

## What an element sends first; then the others by turns, in its colours.
const OWN: Dictionary[StringName, Body] = {
	FxElement.FIRE: Body.METEOR, FxElement.ICE: Body.ICICLES, FxElement.LIGHTNING: Body.BOLT, FxElement.WIND: Body.TWISTER, FxElement.WATER: Body.CASCADE,
	FxElement.EARTH: Body.BOULDERS, FxElement.POISON: Body.CASCADE, FxElement.LIGHT: Body.PILLAR, FxElement.DARK: Body.HAND,
}


static func get_body(p: FxShot) -> Body:
	if p.element_id == &"":
		return p.get_form(Body.size()) as Body
	var others: Array[Body] = [OWN[p.element_id]]
	for body: Body in [Body.BLADES, Body.HAND, Body.PILLAR]:
		if not others.has(body):
			others.append(body)
	return others[p.get_form(others.size())]


## The far half: the sky opens, and what stands behind whoever it falls on.
func heaven_behind(pen: FxPen, p: FxShot) -> void:
	_draw_gate(pen, p, 0.5, 1.0)
	match get_body(p):
		Body.PILLAR:
			_draw_pillar(pen, p, false)
		Body.TWISTER:
			_draw_twister(pen, p, false)
		Body.CASCADE:
			_draw_cascade(pen, p, false)
		Body.BLADES:
			_draw_blades(pen, p, false)
		Body.ICICLES:
			_draw_icicles(pen, p, false)
	_draw_ring(pen, p, 0.5, 1.0)


func heaven(pen: FxPen, p: FxShot) -> void:
	match get_body(p):
		Body.HAND:
			_draw_hand(pen, p)
		Body.PILLAR:
			_draw_pillar(pen, p, true)
		Body.BLADES:
			_draw_blades(pen, p, true)
		Body.BOLT:
			_draw_bolts(pen, p)
		Body.METEOR:
			_draw_meteor(pen, p)
		Body.ICICLES:
			_draw_icicles(pen, p, true)
		Body.TWISTER:
			_draw_twister(pen, p, true)
		Body.CASCADE:
			_draw_cascade(pen, p, true)
		Body.BOULDERS:
			_draw_boulders(pen, p)
	_draw_gate(pen, p, 0.0, 0.5)
	var age := p.time - FALL_SEC
	if age <= 0.0:
		return
	_draw_ring(pen, p, 0.0, 0.5)
	if p.element_id != &"":
		FxElement.burst(pen, p.element_id, Vector2(0, -_MIDDLE), 32.0, age, _MIDDLE, Vector2.ZERO, p.colors)
	var earth := FxPalette.get_set(&"earth")
	var puffs := PackedVector3Array()
	for index: int in 16:
		var way := -1.0 if index % 2 else 1.0
		var far := 8.0 + 26.0 * FxPen.rnd(index + 2) + 34.0 * FxPen.out(age / 0.6) * FxPen.rnd(index)
		puffs.append(Vector3(way * far, 1.0 - 11.0 * FxPen.out(age / 0.5) * FxPen.rnd(index + 5), (2.2 + 3.2 * FxPen.rnd(index + 9)) * minf(1.0, age * 12.0) * (1.0 - FxPen.part(age, 0.15, 0.7))))
	pen.heap(puffs, Color.TRANSPARENT, Color(earth[FxPalette.MAIN], 0.75), Color(earth[FxPalette.LIGHT], 0.5))


# A whirl in the sky, seen from underneath; `from` and `to` are the parts of
# the turn, its far half first.
func _draw_gate(pen: FxPen, p: FxShot, from: float, to: float) -> void:
	var opens := FxPen.out(p.time / 0.35) * (1.0 - FxPen.part(p.time, 1.0, 1.5))
	if opens <= 0.0:
		return
	var sky := Vector2(0, -SKY)
	if from > 0.0:
		pen.glow(sky, 90.0, p.colors[FxPalette.MAIN], 0.5 * opens, 0.35)
	for index: int in 4:
		var turn := fposmod(p.time * (0.5 + 0.2 * index) + index * 0.37, 1.0)
		var radius := Vector2(80.0 - 18.0 * index, (80.0 - 18.0 * index) * GROUND) * opens
		# The gap in each ring goes round with it.
		for piece: Vector2 in [Vector2(turn, turn + 0.66), Vector2(turn - 1.0, turn - 0.34)]:
			pen.hoop(sky, radius, 2.6, Color(p.colors[FxPalette.LIGHT], opens), maxf(piece.x, from), minf(piece.y, to), true)


func _draw_ring(pen: FxPen, p: FxShot, from: float, to: float) -> void:
	var age := p.time - FALL_SEC
	var left := 1.0 - FxPen.part(age, 0.1, 0.6)
	if age <= 0.0 or left <= 0.0:
		return
	if from > 0.0:
		pen.glow(Vector2(0, -4.0), 66.0, p.colors[FxPalette.MAIN], 0.6 * left, 0.4)
	for index: int in 2:
		var radius := 18.0 + (56.0 - 22.0 * index) * FxPen.out(age / 0.45)
		pen.hoop(Vector2.ZERO, Vector2(radius, radius * GROUND), 4.0 * left, Color(p.colors[FxPalette.LIGHT], left), from, to, true)


# How much is left of what has come down.
static func _fade(p: FxShot, stays: float = 0.2) -> float:
	return 1.0 - FxPen.part(p.time, FALL_SEC + stays, FALL_SEC + stays + 0.55)


# Its palm to the ground: from underneath it is wide while it is high, and
# nearly edge on by the time it is at eye level.
func _draw_hand(pen: FxPen, p: FxShot) -> void:
	const SIZE: float = 48.0
	var fallen := FxPen.ease_in(FxPen.part(p.time, 0.22, FALL_SEC))
	var left := _fade(p)
	if fallen <= 0.0 or left <= 0.0:
		return
	var at := Vector2(-6.0, lerpf(-SKY - 10.0, -_CROWN - 54.0, fallen) + 7.0 * FxPen.swell(FxPen.part(p.time, FALL_SEC, FALL_SEC + 0.25)))
	var tilt := lerpf(0.68, 0.36, fallen)
	var opacity := pen.alpha
	pen.alpha = opacity * left * minf(1.0, fallen * 6.0)
	pen.glow(at, 84.0, p.colors[FxPalette.MAIN], 0.5)
	var rises := 100.0 * (1.0 - fallen) + 16.0
	for index: int in 9:
		pen.streak(at + Vector2((index - 4) * 11.0, -14.0), Vector2(0, -rises * (0.5 + 0.5 * FxPen.rnd(index))), 1.6, p.colors[FxPalette.LIGHT])
	if p.element_id != &"":
		FxElement.trail(pen, p.element_id, at - Vector2(0, 8.0), Vector2(0, -rises), 34.0, p.time, p.colors)
	FxHand.draw(pen, at, Vector2(0.3, tilt) * SIZE, Vector2(-1.0, 0.05) * SIZE, Vector2(0.0, -0.3) * SIZE, p.colors)
	# What it presses down goes before it.
	for index: int in 2:
		var below := at + Vector2(0, 13.0 + 11.0 * index)
		pen.hoop(below, Vector2(44.0 - 9.0 * index, (44.0 - 9.0 * index) * GROUND), 2.0, Color(p.colors[FxPalette.LIGHT], 0.8), 0.04, 0.46, true)
	pen.alpha = opacity


# A round column: the far side and the light within it behind whoever stands
# there, a thin near side over them.
func _draw_pillar(pen: FxPen, p: FxShot, is_near: bool) -> void:
	var fallen := FxPen.ease_in(FxPen.part(p.time, 0.24, FALL_SEC))
	var left := _fade(p, 0.25)
	if fallen <= 0.0 or left <= 0.0:
		return
	var foot := lerpf(-SKY, 0.0, fallen)
	var half := lerpf(8.0, 29.0, FxPen.out(FxPen.part(p.time, FALL_SEC - 0.05, FALL_SEC + 0.15))) * left
	var layers: Array[Array] = [[0.92, Color(p.colors[FxPalette.LIGHT], 0.16)]]
	if not is_near:
		layers = [[1.0, Color(p.colors[FxPalette.MAIN], 0.45)], [0.7, Color(p.colors[FxPalette.LIGHT], 0.6)], [0.36, p.colors[FxPalette.CORE]]]
	for layer: Array in layers:
		var wide: float = half * layer[0]
		var column := PackedVector2Array([Vector2(-wide * 0.86, -SKY), Vector2(wide * 0.86, -SKY)])
		for step: int in 13:
			column.append(Vector2(0, foot) + Vector2.from_angle(PI * step / 12.0) * Vector2(wide, wide * GROUND))
		pen.fill(column, layer[1])
	for index: int in 5:
		var y := lerpf(-SKY, foot, fposmod(p.time * 1.5 + index * 0.2, 1.0))
		pen.hoop(Vector2(0, y), Vector2(half, half * GROUND) * 1.12, 1.8, Color(p.colors[FxPalette.LIGHT], left), 0.02 if is_near else 0.5, 0.48 if is_near else 1.0, true)
	if is_near:
		for index: int in 8:
			var s := fposmod(p.time * 1.7 + FxPen.rnd(index), 1.0)
			pen.star(Vector2((FxPen.rnd(index + 3) - 0.5) * half * 2.0, lerpf(foot, -SKY * 0.7, s)), 4.0 * (1.0 - s) * left, 4, 0.22, 0.0, p.colors[FxPalette.CORE])


# In a ring round whoever stands there, all leaning the way they were cast.
func _draw_blades(pen: FxPen, p: FxShot, is_near: bool) -> void:
	const BLADES: int = 9
	const LEAN: float = -0.2
	var up := Vector2(sin(LEAN), -cos(LEAN))
	var opacity := pen.alpha
	for index: int in BLADES:
		var place := Vector2.from_angle(TAU * index / BLADES + 0.35) * Vector2(38.0, 38.0 * GROUND)
		if (place.y > 0.0) != is_near:
			continue
		var lands := FALL_SEC + 0.05 * ((index * 4) % BLADES) - 0.1
		var fallen := FxPen.ease_in(FxPen.part(p.time, lands - 0.32, lands))
		var left := 1.0 - FxPen.part(p.time, lands + 0.35, lands + 0.7)
		if fallen <= 0.0 or left <= 0.0:
			continue
		# The nearer, the larger.
		var size := 0.95 + place.y * 0.02
		var tip := place + up * SKY * (1.0 - fallen)
		pen.alpha = opacity * left
		if fallen < 1.0:
			pen.streak(tip + up * 34.0, up * 90.0 * (1.0 - fallen), 1.6, p.colors[FxPalette.MAIN])
			if p.element_id != &"":
				FxElement.trail(pen, p.element_id, tip + up * 40.0, up * 46.0, 7.0, p.time, p.colors)
		else:
			pen.hoop(place, Vector2(9.0, 9.0 * GROUND) * (0.6 + p.time - lands), 1.4, p.colors[FxPalette.LIGHT], 0.0, 1.0, true)
		_draw_blade(pen, tip, LEAN, size, p.colors)
	pen.home()
	pen.alpha = opacity


# Its point in the ground, one side lit, the hilt to the sky.
static func _draw_blade(pen: FxPen, tip: Vector2, lean: float, size: float, colors: PackedColorArray) -> void:
	pen.at(tip, lean, Vector2.ONE * size)
	pen.fill(PackedVector2Array([Vector2(0, 1.6), Vector2(4.8, -9.0), Vector2(4.2, -47.0), Vector2(-4.2, -47.0), Vector2(-4.8, -9.0)]), colors[FxPalette.EDGE])
	pen.fill(PackedVector2Array([Vector2.ZERO, Vector2(3.6, -9.0), Vector2(3.0, -46.0), Vector2(-3.0, -46.0), Vector2(-3.6, -9.0)]), colors[FxPalette.MAIN])
	pen.fill(PackedVector2Array([Vector2.ZERO, Vector2(-3.6, -9.0), Vector2(-3.0, -46.0), Vector2(0, -46.0)]), colors[FxPalette.CORE])
	pen.rect(Rect2(-7.5, -49.0, 15.0, 3.6), colors[FxPalette.DARK])
	pen.rect(Rect2(-1.6, -60.0, 3.2, 11.0), colors[FxPalette.LIGHT])
	pen.dot(Vector2(0, -61.0), 2.4, colors[FxPalette.DARK])
	pen.home()


# Three strokes, the middle one the strongest, that crawl on over the ground.
func _draw_bolts(pen: FxPen, p: FxShot) -> void:
	for stroke: Array in [[-0.16, -27.0, 1.7, 3.0], [0.0, 0.0, 3.6, -4.0], [0.13, 25.0, 2.0, 4.0]]:
		var age: float = p.time - FALL_SEC - float(stroke[0])
		if age < 0.0 or age > 0.34:
			continue
		var left := 1.0 - FxPen.part(age, 0.1, 0.34)
		var seed := floorf(age * 18.0) + float(stroke[1])
		var foot := Vector2(stroke[1], stroke[3])
		pen.glow(foot, 46.0, p.colors[FxPalette.MAIN], 0.8 * left, 0.5)
		var way := FxPen.jagged(Vector2(-22.0, -SKY), foot, seed, 34.0)
		pen.bolt(way, stroke[2], p.colors, left)
		for branch: int in 3:
			var from := way[way.size() * (branch + 2) / 6]
			pen.bolt(FxPen.jagged(from, from + Vector2((-1.0 if branch % 2 else 1.0) * (18.0 + 12.0 * branch), 38.0), seed + branch, 12.0, 3), float(stroke[2]) * 0.45, p.colors, left)
		for crawl: int in 4:
			var along := Vector2.from_angle(crawl * 1.7 + float(stroke[1])) * Vector2(34.0, 34.0 * GROUND) * FxPen.out(age / 0.15)
			pen.bolt(FxElement.jag(foot, foot + along, seed + crawl), 1.3, p.colors, left)


# Comes in slanting from behind the caster, turning, its tail along its way.
func _draw_meteor(pen: FxPen, p: FxShot) -> void:
	const FROM := Vector2(-96.0, -SKY)
	var fallen := FxPen.ease_in(FxPen.part(p.time, 0.16, FALL_SEC))
	if fallen <= 0.0:
		return
	var age := p.time - FALL_SEC
	if age <= 0.0:
		var at := FROM.lerp(Vector2(0, -_MIDDLE), fallen)
		var size := lerpf(12.0, 21.0, fallen)
		pen.glow(at, 62.0, p.colors[FxPalette.MAIN], 0.7)
		FxElement.trail(pen, p.element_id if p.element_id != &"" else FxElement.FIRE, at + FROM.normalized() * 2.0, FROM.normalized() * 88.0 * minf(1.0, fallen * 3.0), size, p.time, p.colors)
		pen.stone(at, size, p.time * 5.0, 3.0, p.colors)
		pen.dot(at + Vector2(0.3, 0.4) * size, size * 0.4, Color(p.colors[FxPalette.CORE], 0.8))
	else:
		var left := 1.0 - FxPen.part(age, 0.06, 0.4)
		pen.star(Vector2(0, -_MIDDLE), 46.0 * left, 11, 0.5, 0.2, p.colors[FxPalette.LIGHT])
		pen.star(Vector2(0, -_MIDDLE), 30.0 * left, 11, 0.5, 0.2, p.colors[FxPalette.CORE])
		FxElement.burst(pen, FxElement.EARTH, Vector2(0, -_MIDDLE), 26.0, age, _MIDDLE, Vector2(0.5, 0), p.colors)


# They fall point first, stand for a moment and break.
func _draw_icicles(pen: FxPen, p: FxShot, is_near: bool) -> void:
	const COUNT: int = 7
	for index: int in COUNT:
		var place := Vector2.from_angle(TAU * index / COUNT + 0.8) * Vector2(33.0, 33.0 * GROUND)
		if (place.y > 0.0) != is_near:
			continue
		var lands := FALL_SEC + 0.045 * ((index * 3) % COUNT) - 0.08
		var fallen := FxPen.ease_in(FxPen.part(p.time, lands - 0.3, lands))
		var age := p.time - lands
		var tall := (52.0 + 26.0 * FxPen.rnd(index)) * (1.0 + place.y * 0.02)
		if fallen <= 0.0:
			continue
		if age < 0.42:
			var tip := place + Vector2(-0.16, -1.0) * SKY * (1.0 - fallen)
			FxElement.draw_shard(pen, tip + Vector2(-0.16, -1.0) * tall, Vector2(0.16, 1.0) * tall, 7.5, p.colors, 0.92)
			pen.streak(tip + Vector2(-0.16, -1.0) * tall, Vector2(-0.16, -1.0) * 60.0 * (1.0 - fallen), 1.6, p.colors[FxPalette.LIGHT])
		else:
			var left := 1.0 - FxPen.part(age, 0.42, 0.85)
			for piece: int in 5:
				var speed := Vector2((FxPen.rnd(index * 5 + piece) - 0.5) * 90.0, -40.0 - 60.0 * FxPen.rnd(index + piece * 3))
				var time := age - 0.42
				var spot := place - Vector2(0, tall * (0.15 + 0.17 * piece)) + speed * time + Vector2(0, 240.0 * time * time)
				pen.streak(Vector2(spot.x, minf(spot.y, place.y)), Vector2.from_angle(piece + time * 9.0) * 10.0 * left, 3.0 * left, p.colors[FxPalette.CORE if piece % 2 else FxPalette.MAIN])


# A funnel that reaches down, wider above, and goes round whoever stands in
# it.
func _draw_twister(pen: FxPen, p: FxShot, is_near: bool) -> void:
	const RINGS: int = 15
	var fallen := FxPen.out(FxPen.part(p.time, 0.2, FALL_SEC))
	var left := _fade(p, 0.4)
	if fallen <= 0.0 or left <= 0.0:
		return
	for index: int in RINGS:
		var high := 1.0 - float(index) / (RINGS - 1)
		if 1.0 - high > fallen:
			continue
		var radius := lerpf(19.0, 66.0, pow(high, 1.3)) * (0.9 + 0.1 * sin(p.time * 9.0 + index))
		var at := Vector2(sin(p.time * 5.0 + index * 0.5) * 7.0 * high, -SKY * 0.92 * high)
		var turn := fposmod(p.time * (2.2 - high) + index * 0.29, 0.5)
		var from := 0.0 if is_near else 0.5
		pen.hoop(at, Vector2(radius, radius * GROUND), 7.0, Color(p.colors[FxPalette.DARK if not is_near else FxPalette.MAIN], 0.42 * left), from, from + 0.5, true)
		pen.hoop(at, Vector2(radius, radius * GROUND), 3.0, Color(p.colors[FxPalette.LIGHT], 0.95 * left), maxf(from, from + turn - 0.3), minf(from + 0.5, from + turn + 0.12), true)
	for index: int in 9:
		# What it picked up: before them on its way one way, behind on the other.
		var angle := p.time * 8.0 + index * 2.3
		if (sin(angle) > 0.0) != is_near:
			continue
		var high := fposmod(FxPen.rnd(index) + p.time * 0.5, 1.0) * fallen
		var radius := lerpf(22.0, 60.0, high)
		pen.stone(Vector2(cos(angle) * radius, sin(angle) * radius * GROUND - SKY * 0.8 * high), 3.4 * left, angle, index, FxPalette.get_set(&"earth"))


# A fall of water, round like the pillar, foaming where it lands.
func _draw_cascade(pen: FxPen, p: FxShot, is_near: bool) -> void:
	var fallen := FxPen.ease_in(FxPen.part(p.time, 0.2, FALL_SEC))
	# Its end comes down after it.
	var ends := FxPen.ease_in(FxPen.part(p.time, FALL_SEC + 0.35, FALL_SEC + 0.75))
	if fallen <= 0.0 or ends >= 1.0:
		return
	var top := lerpf(-SKY, 0.0, ends)
	var foot := lerpf(-SKY, 0.0, fallen)
	var streams := 5 if is_near else 9
	if not is_near:
		pen.fill(_make_fall(26.0, top, foot, p.time), Color(p.colors[FxPalette.DARK], 0.8))
		pen.fill(_make_fall(21.0, top, foot, p.time + 0.4), Color(p.colors[FxPalette.MAIN], 0.85))
	for index: int in streams:
		var x := (FxPen.rnd(index + (20 if is_near else 0)) - 0.5) * 44.0
		var s := fposmod(p.time * 2.6 + FxPen.rnd(index + 7), 1.0)
		var y := lerpf(top, foot, s)
		pen.streak(Vector2(x, y), Vector2(0, -minf(y - top, 52.0)), 2.6 if is_near else 3.4, Color(p.colors[FxPalette.LIGHT if index % 2 else FxPalette.CORE], 0.75))
	if p.time > FALL_SEC and is_near:
		var foam := PackedVector3Array()
		for index: int in 11:
			var beat := fposmod(p.time * 3.0 + FxPen.rnd(index), 1.0)
			foam.append(Vector3((index - 5) * 6.4, 3.0 - 13.0 * sin(beat * PI) * (0.5 + FxPen.rnd(index)), 6.0 * (1.0 - ends)))
		pen.heap(foam, Color.TRANSPARENT, p.colors[FxPalette.LIGHT], p.colors[FxPalette.CORE])


static func _make_fall(half: float, top: float, foot: float, time: float) -> PackedVector2Array:
	var fall := PackedVector2Array()
	for step: int in 9:
		fall.append(Vector2(half * (0.8 + 0.2 * step / 8.0) + 1.8 * sin(step * 1.9 - time * 20.0), lerpf(top, foot, step / 8.0)))
	for step: int in range(1, 9):
		fall.append(Vector2(0, foot) + Vector2.from_angle(PI * step / 9.0) * Vector2(half, half * GROUND))
	for step: int in 9:
		fall.append(Vector2(-half * (1.0 - 0.2 * step / 8.0) + 1.8 * sin(step * 2.3 + time * 20.0), lerpf(foot, top, step / 8.0)))
	return fall


# A few small ones first, then a great one; they roll off.
func _draw_boulders(pen: FxPen, p: FxShot) -> void:
	for rock: Array in [[-0.14, -30.0, 9.0], [-0.06, 27.0, 10.5], [0.0, 0.0, 22.0], [0.09, -16.0, 8.0], [0.15, 38.0, 7.0]]:
		var age: float = p.time - FALL_SEC - float(rock[0])
		var size: float = rock[2]
		var fallen := FxPen.ease_in(FxPen.part(age, -0.4, 0.0))
		var left := 1.0 - FxPen.part(age, 0.4, 0.8)
		if fallen <= 0.0 or left <= 0.0:
			continue
		var side := 1.0 if float(rock[1]) >= 0.0 else -1.0
		var after := maxf(age, 0.0)
		# The great one lands on them, bounces off and lies beside.
		var land := Vector2(rock[1], -size * 0.8 - (_CROWN * 0.62 if size > 20.0 and age < 0.0 else 0.0))
		var at := land + Vector2(-40.0, -SKY) * (1.0 - fallen)
		if age > 0.0:
			at = Vector2(float(rock[1]) + side * 46.0 * FxPen.out(after / 0.6), -size * 0.8 - absf(sin(minf(after / 0.36, 1.6) * PI)) * 22.0 * (1.0 - minf(after / 0.6, 1.0)) - (_CROWN * 0.6 * (1.0 - FxPen.out(after / 0.22)) if size > 20.0 else 0.0))
		else:
			pen.streak(at, Vector2(-12.0, -78.0) * (1.0 - fallen), size * 0.3, Color(p.colors[FxPalette.LIGHT], 0.7))
		pen.alpha *= left
		pen.oval(Vector2(at.x, 1.0), Vector2(size, size * GROUND), Color(0.1, 0.07, 0.14, 0.25 * fallen))
		pen.stone(at, size, (age + side) * 3.0 * side * left, size, p.colors)
		pen.alpha /= left
