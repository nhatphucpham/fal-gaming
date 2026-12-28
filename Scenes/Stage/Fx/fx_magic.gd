class_name FxMagic
extends RefCounted
## Paints spells: sigils, auras, lightning, ice, shields, healing.

## The eight trigrams, three lines each; a set bit is an unbroken line.
const TRIGRAMS: PackedInt32Array = [7, 3, 5, 1, 0, 4, 2, 6]
## When the barrier is struck.
const BARRIER_HITS: PackedFloat32Array = [1.1, 1.8]
const _GONE_UP: float = 126.0


# --- Sigil ---

func sigil_behind(pen: FxPen, p: FxShot) -> void:
	const FLAT := Vector2(1.0, 0.25)
	var t := p.time
	var grow := FxPen.out(t / 0.6)
	var fade := 1.0 - FxPen.part(t, 2.9, 3.4)
	var radius := 58.0 * grow
	var opacity := pen.alpha
	pen.alpha = opacity * fade
	pen.glow(Vector2.ZERO, 95.0 * grow, p.colors[2], 0.75, 0.32)
	pen.oval(Vector2.ZERO, FLAT * radius, Color(p.colors[1], 0.28))
	var drawn := FxPen.part(t, 0.1, 0.8)
	for ring: Array in [[1.0, 6.0, 1], [1.0, 3.0, 4], [0.74, 2.4, 3], [0.4, 2.4, 3]]:
		pen.hoop(Vector2.ZERO, FLAT * radius * float(ring[0]), ring[1], p.colors[ring[2]], -0.25, -0.25 + drawn, true)
	pen.alpha = opacity * fade * FxPen.part(t, 0.45, 0.9)
	for layer: int in 2:
		var square := PackedVector2Array()
		for corner: int in 4:
			square.append(Vector2.from_angle(t * 0.7 + (layer * 0.5 + corner) * PI / 2.0) * radius * 0.74 * FLAT)
		pen.line(square, p.colors[4], 1.1, true)
	_paint_trigrams(pen, -t * 0.8, radius, FLAT, p.colors[4])
	pen.alpha = opacity * fade
	pen.glow(Vector2(0, -35), radius * 1.05, p.colors[2], 0.9 * FxPen.part(t, 0.5, 0.95), 2.2)
	pen.alpha = opacity


func _paint_trigrams(pen: FxPen, turn: float, radius: float, flat: Vector2, color: Color) -> void:
	for index: int in TRIGRAMS.size():
		var spin := Transform2D(turn + index * PI / 4.0, Vector2.ZERO)
		for bar: int in 3:
			var from := Vector2(-0.1, -0.8 - bar * 0.055) * radius
			for part: Vector2 in ([Vector2(0.0, 0.2)] if TRIGRAMS[index] >> bar & 1 else [Vector2(0.0, 0.085), Vector2(0.115, 0.2)]):
				var points := spin * PackedVector2Array([from + Vector2(part.x, 0) * radius, from + Vector2(part.y, 0) * radius, from + Vector2(part.y, 0.032) * radius, from + Vector2(part.x, 0.032) * radius])
				pen.fill(Transform2D(0.0, flat, 0.0, Vector2.ZERO) * points, color)


func sigil(pen: FxPen, p: FxShot) -> void:
	var t := p.time
	var opacity := pen.alpha
	var shown := FxPen.part(t, 0.5, 0.9) * (1.0 - FxPen.part(t, 2.8, 3.4))
	for index: int in 26:
		var s := fposmod(t * (0.5 + 0.5 * FxPen.rnd(index)) + FxPen.rnd(index + 8), 1.0)
		var angle := FxPen.rnd(index + 20) * TAU
		var spot := Vector2(cos(angle) * 55.0, sin(angle) * 13.0 - 105.0 * s)
		if shown <= 0.0 or (sin(angle) < 0.0 and absf(spot.x) < 14.0):
			continue
		pen.alpha = opacity * shown * FxPen.swell(s)
		if index % 4 == 0:
			pen.star(spot, 3.4, 4, 0.25, 0.0, p.colors[4])
		else:
			pen.rect(Rect2(spot, Vector2(1.2, 9.0 * (0.6 + FxPen.rnd(index)))), p.colors[3 + index % 2])
	pen.alpha = opacity


# --- Auras ---

func aura_behind(pen: FxPen, p: FxShot) -> void:
	const LAYERS: PackedVector2Array = [Vector2(1.0, 1), Vector2(0.86, 2), Vector2(0.66, 3)]
	var t := p.time
	pen.glow(Vector2(0, -52), 100.0 + 5.0 * sin(t * 11.0), p.colors[2], 0.55, 1.15)
	if p.get_form(3) != 0:
		return
	for layer: Vector2 in LAYERS:
		for index: int in 11:
			var u := (index - 5) / 5.0
			var tall := (138.0 - 74.0 * u * u) * (0.86 + 0.13 * sin(t * 9.0 + index * 2.3))
			pen.tongue(Vector2(u * 27.0 * (0.55 + 0.45 * layer.x), 2), tall * layer.x, (12.5 - 4.0 * absf(u)) * (0.4 + 0.6 * layer.x), t * 11.0 + index * 1.3, -u * 0.05, Color(p.colors[int(layer.y)], 0.8))


## Flames around the body, light rising from the ground, or motes drawn in.
func aura(pen: FxPen, p: FxShot) -> void:
	var t := p.time
	if p.get_form(3) == 2:
		_gather_motes(pen, p)
		return
	var earth := FxPalette.get_set(&"earth")
	for index: int in 16:
		var turn := t * (1.0 + FxPen.rnd(index)) + FxPen.rnd(index + 4)
		var s := fposmod(turn, 1.0)
		var x := (FxPen.rnd(index + floorf(turn) * 5.0) - 0.5) * 84.0
		if absf(x) >= 13.0:
			pen.streak(Vector2(x, -8.0 - 118.0 * s), Vector2(0, 14.0 + 16.0 * FxPen.rnd(index)), 1.0, Color(p.colors[4], 0.95 * FxPen.swell(s)))
	for index: int in 8:
		var s := fposmod(t * 0.42 + FxPen.rnd(index + 50), 1.0)
		var spot := Vector2((index - 3.5) * 13.0 + 4.0 * FxPen.rnd(index), -46.0 * s * s - 1.0)
		pen.stone(spot, (1.6 + 1.8 * FxPen.rnd(index + 3)) * (1.0 - FxPen.part(s, 0.8, 1.0)), t * 2.0 + index, index * 5, earth)
	for ring: int in 2:
		var s := fposmod(t * 1.3 + ring / 2.0, 1.0)
		pen.hoop(Vector2(0, 1), Vector2(22.0 + 48.0 * s, 4.0 + 9.0 * s), 2.4 * (1.0 - s), Color(p.colors[4], (1.0 - s) * 0.9))


func _gather_motes(pen: FxPen, p: FxShot) -> void:
	const HEART := Vector2(0, -52)
	for index: int in 30:
		var turn := p.time * (0.55 + 0.4 * FxPen.rnd(index)) + FxPen.rnd(index + 4)
		var s := fposmod(turn, 1.0)
		var angle := TAU * FxPen.rnd(index + floorf(turn) * 5.0) + s * 2.2
		var way := Vector2.from_angle(angle) * Vector2(1.0, 0.9)
		var far := 14.0 + 62.0 * pow(1.0 - s, 1.4)
		pen.streak(HEART + way * far, way.orthogonal() * -7.0 * (1.0 - s) + way * 5.0, 1.1, Color(p.colors[3 + index % 2], FxPen.swell(s)))
	pen.hoop(Vector2(0, 1), Vector2(34, 6) * (1.0 + 0.06 * sin(p.time * 6.0)), 1.6, Color(p.colors[3], 0.6), 0.0, 1.0, true)


func dark_aura_behind(pen: FxPen, p: FxShot) -> void:
	pen.haze(Vector2(0, -55), 120.0, Color("120c26"), 0.5, 0.8)
	_paint_tentacles(pen, p.time, p.colors, 1.0, 9, false)


func dark_aura(pen: FxPen, p: FxShot) -> void:
	const PUFFS: int = 16
	var t := p.time
	_paint_tentacles(pen, t + 7.0, p.colors, 0.55, 5, true)
	var puffs := PackedVector3Array()
	for index: int in PUFFS:
		var s := fposmod(t * 0.35 + float(index) / PUFFS, 1.0)
		var side := 1.0 if index % 2 else -1.0
		puffs.append(Vector3(side * (10.0 + 52.0 * s), -2.0 - 7.0 * sin(s * PI) * (1.0 + FxPen.rnd(index)), 7.0 * FxPen.swell(s) * (0.7 + 0.5 * FxPen.rnd(index + 3))))
	pen.heap(puffs, p.colors[0], p.colors[1], p.colors[2], 1.6)
	for index: int in 14:
		var s := fposmod(t * (0.4 + 0.3 * FxPen.rnd(index)) + FxPen.rnd(index + 6), 1.0)
		pen.dot(Vector2((FxPen.rnd(index + 17) - 0.5) * 90.0 + sin(s * 6.0 + index) * 6.0, -4.0 - 120.0 * s), 1.5 * FxPen.swell(s), p.colors[4])


func _paint_tentacles(pen: FxPen, t: float, colors: PackedColorArray, strength: float, count: int, is_front: bool) -> void:
	const STEPS: int = 12
	var arms: Array[Array] = []
	for index: int in count:
		var u := index / (count - 1.0) * 2.0 - 1.0
		var tall := (52.0 if is_front else 118.0 - 46.0 * absf(u)) * strength * (0.82 + 0.18 * sin(t * 1.7 + index * 2))
		var spine := PackedVector2Array()
		var wide := PackedFloat32Array()
		for step: int in STEPS + 1:
			var s := float(step) / STEPS
			spine.append(Vector2(u * (44.0 if is_front else 33.0) + sin(t * 2.6 - s * 5.0 + index * 1.8) * 13.0 * s + u * 13.0 * s, 2.0 - tall * s))
			wide.append((5.0 if is_front else 9.5) * pow(1.0 - s, 0.75) * (0.7 + 0.5 * sin(s * 3.0)))
		arms.append([spine, wide])
	for layer: Array in [[1.1, 1.0, 0], [0.0, 1.0, 1], [0.0, 0.0, 2]]:
		for arm: Array in arms:
			var left := PackedVector2Array()
			var right := PackedVector2Array()
			var spine: PackedVector2Array = arm[0]
			for step: int in STEPS + 1:
				var half: float = arm[1][step] + float(layer[0])
				left.append(spine[step] - Vector2(half, 0))
				# The lit side ends short of the middle.
				right.append(spine[step] + Vector2(half if layer[1] > 0.0 else -half * 0.3, 0))
			pen.strip(left, right, colors[layer[2]])


# --- Lightning ---

func lightning_behind(pen: FxPen, p: FxShot) -> void:
	pen.rect(p.frame.grow(20.0), Color(0.05, 0.06, 0.19, 0.28 * (1.0 - FxPen.part(p.time, 0.5, 1.1))))
	pen.glow(Vector2(0, -10), 100.0, p.colors[2], 0.7 * (1.0 - FxPen.part(p.time, 0.1, 0.9)))


func lightning(pen: FxPen, p: FxShot) -> void:
	var t := p.time
	var strength := 1.0 - FxPen.part(t, 0.3, 0.55)
	var beat := floori(t / 0.07)
	var form := p.get_form(3)
	if strength > 0.0:
		match form:
			0:
				_paint_strike(pen, p, strength, beat, Vector2(34, 0), 1.0)
			1:
				# Twice, from the other side.
				if t < 0.16 or t > 0.27:
					_paint_strike(pen, p, strength, beat, Vector2(-58, 0), 0.75)
			_:
				for index: int in 3:
					if t > index * 0.09:
						_paint_strike(pen, p, strength, beat + index * 5, Vector2(index * 24.0 - 10.0, index * 30.0 - 30.0), 0.5)
	if t < 0.3 and form == 0:
		pen.star(Vector2(0, -2), 44.0 * (1.0 - t / 0.36), 8, 0.32, t * 2.0, p.colors[3])
		pen.star(Vector2(0, -2), 30.0 * (1.0 - t / 0.34), 8, 0.36, t * 2.0, Color.WHITE)
	var wave := FxPen.out(t / 0.45)
	pen.hoop(Vector2.ZERO, Vector2(70, 11) * wave, 3.4 * (1.0 - FxPen.part(t, 0.0, 0.5)), Color(p.colors[3], 1.0 - FxPen.part(t, 0.2, 0.5)))
	for index: int in 6:
		var left := 1.0 - FxPen.part(t, 0.6 + 0.1 * index, 0.75 + 0.1 * index)
		if left > 0.0 and FxPen.rnd(beat * 3 + index) > 0.35:
			var from := Vector2((FxPen.rnd(beat + index * 5) - 0.5) * 84.0, -1)
			var side := 1.0 if FxPen.rnd(beat * 7 + index) > 0.5 else -1.0
			pen.bolt(FxPen.jagged(from, from + Vector2(side * 20.0, -2.0 - 16.0 * FxPen.rnd(beat + index)), beat * 9 + index, 6.0, 3), 1.7, p.colors, left)
	for index: int in 14:
		var way := Vector2.from_angle(-PI * FxPen.rnd(index + 3)) * (90.0 + 110.0 * FxPen.rnd(index + 8)) * t
		pen.dot(Vector2(way.x, minf(0.0, way.y + 210.0 * t * t)), 1.9 * (1.0 - t / 0.9), p.colors[4])


# `ends`: the x it comes from and the x it strikes.
func _paint_strike(pen: FxPen, p: FxShot, strength: float, beat: int, ends: Vector2, thick: float) -> void:
	var top := p.frame.position.y - 10.0
	var seed := 40.0 + beat * 13
	var points := FxPen.jagged(Vector2(ends.x, top), Vector2(ends.y, 0), seed, 32.0)
	var width := (3.4 if beat % 2 else 5.4) * thick
	pen.glow(Vector2((ends.x + ends.y) / 3.0, top / 2.0), -top * 0.6, p.colors[2], 0.4 * strength * thick)
	for where: float in [0.3, 0.48, 0.66]:
		var from := points[int(points.size() * where)]
		var side := 1.0 if FxPen.rnd(seed + where * 10.0) > 0.5 else -1.0
		var tip := from + Vector2(side * (26.0 + 26.0 * FxPen.rnd(seed + where)), 30.0 + 20.0 * FxPen.rnd(seed + where * 3.0))
		pen.bolt(FxPen.jagged(from, tip, seed + where * 50.0, 10.0, 4), width * 0.45, p.colors, strength)
	pen.bolt(points, width, p.colors, strength)


# --- Ice ---

const _SHATTER: float = 2.05


func ice_behind(pen: FxPen, p: FxShot) -> void:
	pen.glow(Vector2(62, -14), 105.0, p.colors[2], 0.55 * minf(1.0, p.time * 2.0) * (1.0 - FxPen.part(p.time, 2.1, 2.7)), 0.7)


func ice(pen: FxPen, p: FxShot) -> void:
	const COUNT: int = 15
	var t := p.time
	var spread := FxPen.out(t / 0.6)
	pen.oval(Vector2(60.0 * spread, 1.5), Vector2(72.0 * spread, 5.5), Color(p.colors[3], 0.55 * (1.0 - FxPen.part(t, _SHATTER, 2.7))))
	# Each: x, tall, half width, lean, when it starts.
	var spikes: Array[PackedFloat32Array] = []
	for index: int in COUNT:
		var s := index / (COUNT - 1.0)
		var tall := 18.0 + 46.0 * pow(s, 1.2) * (0.7 + 0.5 * FxPen.rnd(index + 5)) + (22.0 if index == 12 else 0.0)
		spikes.append(PackedFloat32Array([s * 118.0 + (FxPen.rnd(index) - 0.5) * 7.0, tall, 4.0 + tall * 0.125, 0.1 + (FxPen.rnd(index + 9) - 0.42) * 0.65, s * 0.5 + 0.04 * FxPen.rnd(index)]))
	spikes.sort_custom(func(a: PackedFloat32Array, b: PackedFloat32Array) -> bool: return a[1] > b[1])
	for index: int in COUNT:
		if t < _SHATTER:
			_paint_spike(pen, spikes[index], FxPen.spring(FxPen.part(t, spikes[index][4], spikes[index][4] + 0.2)), p.colors)
		else:
			_paint_shards(pen, spikes[index], index, t - _SHATTER, p.colors)
	for index: int in 12:
		var s := FxPen.swell(fposmod(t * 0.7 + FxPen.rnd(index), 1.0))
		pen.star(Vector2(FxPen.rnd(index + 2) * 130.0, -8.0 - 60.0 * FxPen.rnd(index + 5)), 4.4 * s, 4, 0.2, 0.0, Color(1, 1, 1, s * (1.0 - FxPen.part(t, 2.2, 2.7)) * minf(1.0, t * 2.0)))


func _paint_spike(pen: FxPen, spike: PackedFloat32Array, grown: float, colors: PackedColorArray) -> void:
	if grown <= 0.02:
		return
	var x := spike[0]
	var half := spike[2]
	var tall := spike[1] * grown
	var lean := spike[3] * tall
	var tip := Vector2(x + lean, -tall)
	var left := Vector2(x - half, 2)
	var right := Vector2(x + half, 2)
	var left_shoulder := Vector2(x - half * 0.92 + lean * 0.68, -tall * 0.68)
	var right_shoulder := Vector2(x + half * 0.92 + lean * 0.6, -tall * 0.6)
	var ridge := Vector2(x + half * 0.1 + lean * 0.62, -tall * 0.6)
	pen.inked(PackedVector2Array([left, left_shoulder, tip, right_shoulder, right]), colors[2], 2.4, colors[0])
	pen.fill(PackedVector2Array([Vector2(x + half * 0.12, 2), ridge, tip, right_shoulder, right]), colors[1])
	pen.fill(PackedVector2Array([left, left_shoulder, Vector2(lerpf(left_shoulder.x, ridge.x, 0.45), left_shoulder.y), Vector2(x - half * 0.45, 2)]), colors[3])
	pen.fill(PackedVector2Array([left_shoulder, tip, ridge]), colors[4])


func _paint_shards(pen: FxPen, spike: PackedFloat32Array, index: int, age: float, colors: PackedColorArray) -> void:
	for piece: int in 5:
		var seed := index * 9 + piece
		var radius := (2.0 + spike[2] * 0.42) * (1.0 - FxPen.part(age, 0.25, 0.7))
		if radius <= 0.2:
			return
		var way := Vector2.from_angle(-PI * FxPen.rnd(seed)) * (26.0 + 70.0 * FxPen.rnd(seed + 3)) * age
		var center := Vector2(spike[0] + spike[3] * spike[1] * piece / 5.0 + way.x, minf(0.0, -spike[1] * (piece + 0.5) / 5.0 + way.y + 150.0 * age * age))
		var turn := age * 9.0 * (FxPen.rnd(seed) - 0.5) + seed
		var points := PackedVector2Array()
		for corner: float in [0.0, 2.2, 4.1]:
			points.append(center + Vector2.from_angle(turn + corner) * radius * Vector2(1.0, 1.3))
		pen.inked(points, colors[2 + piece % 3], 1.2, colors[0])


# --- Orb ---

const _ORB_FLIES: float = 0.72
const _ORB_LANDS: float = 1.05


func orb(pen: FxPen, p: FxShot) -> void:
	if p.time < _ORB_LANDS:
		_paint_orb(pen, p)
	else:
		_paint_orb_burst(pen, p, p.time - _ORB_LANDS)


func _paint_orb(pen: FxPen, p: FxShot) -> void:
	var t := p.time
	var flown := FxPen.part(t, _ORB_FLIES, _ORB_LANDS)
	var center := Vector2(p.reach * flown, 0)
	var radius := 8.5 * (FxPen.out(t / 0.7) * (1.0 + 0.08 * sin(t * 40.0)) if t < 0.7 else 1.0)
	pen.glow(center, radius * 6.0, p.colors[2], 0.9)
	if t < _ORB_FLIES:
		for index: int in 18:
			var s := fposmod(t * 2.0 + index / 18.0, 1.0)
			var angle := index * 2.4 + s * 2.4
			pen.streak(center + Vector2.from_angle(angle) * (42.0 * pow(1.0 - s, 1.3) + radius), Vector2.from_angle(angle - 0.35) * 9.0 * (1.0 - s), 0.9, Color(p.colors[3], minf(1.0, s * 3.0)))
	else:
		for layer: Vector2 in [Vector2(1.25, 0), Vector2(1.0, 1), Vector2(0.72, 2), Vector2(0.4, 4)]:
			var length := minf(62.0, center.x) * (0.6 + 0.4 * layer.x)
			var upper := PackedVector2Array()
			var lower := PackedVector2Array()
			for step: int in 11:
				var s := step / 10.0
				var middle := center + Vector2(-length * s, sin(s * 9.0 - t * 40.0) * 1.8 * s)
				var half := Vector2(0, radius * layer.x * pow(1.0 - s, 0.8))
				upper.append(middle - half)
				lower.append(middle + half)
			pen.strip(upper, lower, p.colors[int(layer.y)])
	pen.dot(center, radius + 1.5, p.colors[0])
	pen.dot(center, radius, p.colors[1])
	pen.dot(center + Vector2(0.08, -0.05) * radius, radius * 0.76, p.colors[2])
	pen.dot(center + Vector2(0.14, -0.1) * radius, radius * 0.46, p.colors[4])
	for ring: int in 2:
		pen.at(center, t * 9.0 + ring * 1.6)
		pen.hoop(Vector2.ZERO, Vector2(1.65, 0.5) * radius, 1.3, p.colors[3], 0.0, 0.7)
	pen.home()


func _paint_orb_burst(pen: FxPen, p: FxShot, age: float) -> void:
	var grow := FxPen.out(age / 0.4)
	var left := 1.0 - FxPen.part(age, 0.35, 0.95)
	pen.at(Vector2(p.reach, 0))
	pen.glow(Vector2.ZERO, 90.0, p.colors[2], left)
	var puffs := PackedVector3Array()
	for index: int in 13:
		var way := Vector2.from_angle(index * 0.483 + FxPen.rnd(index)) * (12.0 + 26.0 * FxPen.rnd(index + 4)) * grow
		puffs.append(Vector3(way.x, way.y, 11.0 * (1.0 - FxPen.part(age, 0.12, 0.65)) * (0.7 + 0.5 * FxPen.rnd(index))))
	pen.heap(puffs, p.colors[0], p.colors[1], p.colors[2])
	pen.hoop(Vector2.ZERO, Vector2.ONE * 56.0 * grow, 5.0 * left * (1.0 - grow * 0.7), p.colors[3])
	pen.hoop(Vector2.ZERO, Vector2.ONE * 46.0 * grow, 3.0 * left * (1.0 - grow * 0.7), p.colors[4])
	for index: int in 16:
		var way := Vector2.from_angle(index * 0.393 + FxPen.rnd(index + 2) * 0.3)
		pen.streak(way * (16.0 + 62.0 * grow * (0.5 + 0.5 * FxPen.rnd(index + 7))) + Vector2(0, 26.0 * age * age), -way * 12.0 * left, 1.7 * left, p.colors[3 + index % 2])
	if age < 0.16:
		pen.star(Vector2.ZERO, 46.0 * (1.0 - age / 0.2), 8, 0.35, 0.3, Color.WHITE)
	pen.home()


# --- Barrier ---

const _DOME := Vector2(62, 68)
const _DOME_Y: float = -46.0


static func _get_dome(t: float) -> float:
	return FxPen.spring(t / 0.4) * (1.0 + 0.12 * FxPen.part(t, 2.8, 3.15))


func barrier_behind(pen: FxPen, p: FxShot) -> void:
	pen.glow(Vector2(0, -48), 100.0 * maxf(0.0, _get_dome(p.time)), p.colors[2], 0.45 * (1.0 - FxPen.part(p.time, 2.8, 3.15)))


func barrier(pen: FxPen, p: FxShot) -> void:
	var t := p.time
	var breaking := FxPen.part(t, 2.8, 3.15)
	var grown := _get_dome(t)
	if grown <= 0.05 or breaking >= 1.0:
		return
	var opacity := pen.alpha
	pen.alpha = opacity * (1.0 - breaking)
	var radius := _DOME * grown
	pen.oval(Vector2(0, 1.5), Vector2(radius.x * 0.74, 6), Color(p.colors[2], 0.28))
	pen.hoop(Vector2(0, 1.5), Vector2(radius.x * 0.74, 6), 2.0, p.colors[4])
	# The dome stands on the ground.
	var dome := PackedVector2Array()
	var foot := asin(clampf((1.5 - _DOME_Y) / radius.y, -1.0, 1.0))
	for step: int in 41:
		dome.append(Vector2(0, _DOME_Y) + Vector2.from_angle(lerpf(-PI - foot, foot, step / 40.0)) * radius)
	pen.fill(dome, Color(p.colors[2], 0.08))
	for rim: float in [0.96, 0.91, 0.85]:
		pen.hoop(Vector2(0, _DOME_Y), radius * rim, radius.x * (1.0 - rim) * 2.0, Color(p.colors[2], 0.13), -0.5 - foot / TAU, foot / TAU)
	pen.canvas.push_clip(dome)
	_paint_cells(pen, p, grown)
	pen.canvas.pop_clip()
	pen.line(dome, p.colors[1], 4.4)
	pen.line(dome, p.colors[4], 2.0)
	pen.hoop(Vector2(0, _DOME_Y), radius * 0.88, 3.4, Color(1, 1, 1, 0.85), -0.414, -0.326)
	for hit: Vector3 in _get_hits(t, grown):
		var spot := Vector2(hit.x, hit.y)
		var left := 1.0 - hit.z / 0.6
		pen.star(spot, 24.0 * (1.0 - hit.z / 0.22), 6, 0.3, 0.3, Color.WHITE)
		for index: int in 9:
			var way := Vector2.from_angle(-1.4 + index * 0.35)
			pen.streak(spot + way * (10.0 + 90.0 * hit.z) + Vector2(0, 60.0 * hit.z * hit.z), -way * 9.0 * left, 1.4 * left, p.colors[4])
	if breaking > 0.0:
		for index: int in 22:
			pen.star(Vector2(0, _DOME_Y) + Vector2.from_angle(-PI * index / 21.0) * (62.0 + 26.0 * breaking), 5.0 * (1.0 - breaking), 3, 0.5, index, p.colors[3])
	pen.alpha = opacity


# Where the dome was struck of late (x, y) and how long ago (z).
static func _get_hits(t: float, grown: float) -> PackedVector3Array:
	var hits := PackedVector3Array()
	for index: int in BARRIER_HITS.size():
		var age := t - BARRIER_HITS[index]
		if age >= 0.0 and age < 0.6:
			hits.append(Vector3(_DOME.x * grown * 0.9, _DOME_Y - 14.0 + index * 30.0, age))
	return hits


# Six-sided cells, brighter to the rim and where a wave runs through them.
func _paint_cells(pen: FxPen, p: FxShot, grown: float) -> void:
	const CELL: float = 10.5
	var hits := _get_hits(p.time, grown)
	for row: int in range(-7, 8):
		for column: int in range(-4, 5):
			var flat := Vector2((column + (row & 1) / 2.0) * CELL * 1.732, row * CELL * 1.5)
			var away := (flat / _DOME).length()
			var bulge := (1.0 + 0.18 * (1.0 - away * away)) * grown
			var center := Vector2(0, _DOME_Y) + flat * bulge * 0.95
			if away > 1.15 or center.y > 10.0:
				continue
			var light := 0.1 + 0.5 * away * away * away + 0.3 * pow(maxf(0.0, sin(p.time * 3.0 - flat.y * 0.06)), 6.0)
			for hit: Vector3 in hits:
				light += 1.4 * maxf(0.0, 1.0 - absf(center.distance_to(Vector2(hit.x, hit.y)) - hit.z * 190.0) / 22.0) * (1.0 - hit.z / 0.6)
			var points := PackedVector2Array()
			for corner: int in 6:
				points.append(center + Vector2.from_angle(corner * PI / 3.0 + PI / 6.0) * CELL * 0.94 * bulge)
			if light > 0.45:
				pen.fill(points, Color(p.colors[3], minf(0.6, (light - 0.45) * 0.6)))
			pen.line(points, Color(p.colors[4], minf(1.0, light)), 0.9, true)


# --- Healing ---

func heal_behind(pen: FxPen, p: FxShot) -> void:
	var strength := minf(1.0, p.time * 3.0) * (1.0 - FxPen.part(p.time, 2.4, 3.0))
	pen.glow(Vector2(0, -46), 88.0, p.colors[2], 0.7 * strength, 1.1)
	pen.glow(Vector2(0, 1), 66.0, p.colors[3], 0.8 * strength, 0.22)
	_paint_ribbons(pen, p, strength * 0.6, -1.0)


func heal(pen: FxPen, p: FxShot) -> void:
	var t := p.time
	var strength := minf(1.0, t * 3.0) * (1.0 - FxPen.part(t, 2.4, 3.0))
	_paint_ribbons(pen, p, strength * 0.95, 1.0)
	var opacity := pen.alpha
	for index: int in 22:
		var s := fposmod(t * (0.38 + 0.25 * FxPen.rnd(index)) + FxPen.rnd(index + 3), 1.0)
		var spot := Vector2((FxPen.rnd(index + 12) - 0.5) * 92.0 + sin(s * 5.0 + index) * 7.0, 2.0 - 122.0 * s)
		pen.alpha = opacity * strength * FxPen.swell(s)
		if index % 3 == 0:
			pen.at(spot, sin(t * 2.0 + index) + index)
			pen.path("M0-5.4Q4.4-1 0 5.4Q-4.4-1 0-5.4Z", p.colors[2], 1.6, p.colors[0])
			pen.home()
		else:
			pen.star(spot, 2.4 + 2.6 * FxPen.rnd(index), 4, 0.26, 0.0, p.colors[4 if index % 2 else 3])
	pen.alpha = opacity


# Two ribbons winding up around the body: the half before it, or behind.
func _paint_ribbons(pen: FxPen, p: FxShot, strength: float, half: float) -> void:
	const STEPS: int = 44
	var opacity := pen.alpha
	pen.alpha = opacity * strength
	var head := FxPen.out(p.time / 1.1)
	var tail := FxPen.part(p.time, 1.7, 2.7)
	for ribbon: int in 2:
		var run := PackedVector3Array()
		for step: int in STEPS + 1:
			var s := lerpf(tail, head, float(step) / STEPS)
			var angle := ribbon * PI + s * 9.0 + p.time * 1.6
			var is_shown := sin(angle) * half >= -0.06
			if is_shown:
				run.append(Vector3(cos(angle) * (33.0 - 8.0 * s), 2.0 - 108.0 * s + sin(angle) * 6.0, 3.4 * FxPen.swell(float(step) / STEPS) + 0.1))
			if (not is_shown or step == STEPS) and run.size() > 1:
				_paint_band(pen, run, 1.0, p.colors[2])
				_paint_band(pen, run, 0.42, p.colors[4])
			if not is_shown:
				run.clear()
	pen.alpha = opacity


func _paint_band(pen: FxPen, run: PackedVector3Array, share: float, color: Color) -> void:
	var upper := PackedVector2Array()
	var lower := PackedVector2Array()
	for spot: Vector3 in run:
		upper.append(Vector2(spot.x, spot.y - spot.z * share))
		lower.append(Vector2(spot.x, spot.y + spot.z * share))
	pen.strip(upper, lower, color)


# --- Dissolving ---

## How much of the figure is gone, from the feet up.
static func get_gone(time: float, is_for_good: bool) -> float:
	return FxPen.part(time, 0.3, 1.35) if is_for_good or time < 1.6 else 1.0 - FxPen.part(time, 2.2, 3.2)


func dissolve(pen: FxPen, p: FxShot) -> void:
	_paint_ashes(pen, p, false)


func ashes(pen: FxPen, p: FxShot) -> void:
	_paint_ashes(pen, p, true)


func _paint_ashes(pen: FxPen, p: FxShot, is_for_good: bool) -> void:
	const LIFE: float = 1.1
	var t := p.time
	var gone := get_gone(t, is_for_good)
	if gone > 0.0 and gone < 1.0:
		pen.glow(Vector2(0, 6.0 - _GONE_UP * gone), 46.0, p.colors[2], 0.85, 0.4)
	var is_back := t > 1.9 and not is_for_good
	for index: int in 120:
		var s := FxPen.rnd(index)
		var age := 2.2 + s - t if is_back else t - (0.3 + 1.05 * s)
		if age < 0.0 or age > LIFE:
			continue
		var u := age / LIFE
		var x := (FxPen.rnd(index + 99) - 0.5) * (30.0 + 14.0 * sin(s * 3.0)) + (18.0 + 58.0 * FxPen.rnd(index + 200)) * pow(u, 1.4)
		var y := 4.0 - 120.0 * s - (8.0 + 46.0 * FxPen.rnd(index + 5)) * u + sin(u * 7.0 + index) * 4.0
		var half := (1.0 + 2.0 * FxPen.rnd(index + 7)) * (1.0 - u) * minf(1.0, age * 14.0)
		if half < 0.1:
			continue
		pen.at(Vector2(x, y), index + u * 6.0)
		pen.rect(Rect2(-half, -half * 0.7, 2.0 * half, 1.4 * half), p.colors[1 + index % 3] if index % 4 else FxPen.INK)
	pen.home()


# --- Light from above ---

func rays(pen: FxPen, p: FxShot) -> void:
	var t := p.time
	pen.glow(Vector2(0, -56), 84.0, p.colors[3], 0.45, 1.2)
	for index: int in 7:
		var x := (index - 3) * 21.0
		var strength := 0.16 * (0.4 + 0.5 + 0.5 * sin(t * 2.0 + index * 1.9))
		var beam := PackedVector2Array([Vector2(x * 0.4 - 8, -380), Vector2(x * 0.4 + 8, -380), Vector2(x + 17, 10), Vector2(x - 17, 10)])
		pen.canvas.fill_gradient(beam, Vector2(0, -230), Vector2(0, 10), PackedFloat32Array([0.0, 1.0]), PackedColorArray([Color(p.colors[3], strength * pen.alpha), Color(p.colors[3], 0.0)]))
	pen.embers(Vector2(0, 0), 14, Vector2(84, 120), t, p.colors)
