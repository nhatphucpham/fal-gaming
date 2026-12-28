class_name FxFight
extends RefCounted
## Paints what blows leave behind: hits, sparks, dust, broken
## ground, and what flies.

## The sword wave, in rig units a second. Phúc asked for a fast one.
const WAVE_SPEED: float = 650.0
const _CRACK := Color("1d1220")


## The whole way is flown at WAVE_SPEED; the dust it raised settles later.
func sword_wave(pen: FxPen, p: FxShot) -> void:
	var x := WAVE_SPEED * p.time
	var s := x / p.reach
	var left := 1.0 - FxPen.part(s, 0.8, 1.15)
	var opacity := pen.alpha
	if left > 0.0:
		var tall := 1.0 + 0.25 * clampf(s, 0.0, 1.0)
		pen.glow(Vector2(x + 14, 0), 70.0, p.colors[2], 0.75 * left)
		for ghost: int in range(4, -1, -1):
			if ghost * 17.0 > x + 6.0:
				continue
			pen.at(Vector2(x - 26.0 - ghost * 17.0, 0), 0.0, Vector2(0.72, tall * (1.0 - 0.05 * ghost)))
			pen.alpha = opacity * left * (0.42 - ghost * 0.08 if ghost > 0 else 1.0)
			if ghost > 0:
				pen.crescent(46.0, -1.25, 1.25, 20.0, 0.0, 1.0, p.colors[2])
			else:
				pen.crescent(48.0, -1.32, 1.32, 27.0, 0.0, 1.0, p.colors[0])
				pen.crescent(47.0, -1.28, 1.28, 23.0, 0.0, 1.0, p.colors[2])
				pen.crescent(46.4, -1.2, 1.2, 14.0, 0.0, 1.0, Color.WHITE)
		pen.home()
		pen.alpha = opacity * left
		for index: int in 14:
			var y := (FxPen.rnd(index) - 0.5) * 84.0 * tall
			pen.streak(Vector2(x - 4.0 - 20.0 * FxPen.rnd(index + 8) - absf(y) * 0.3, y), Vector2(-minf(x, 110.0) * (0.45 + 0.55 * FxPen.rnd(index + 4)), 0), 1.0, p.colors[3])
		pen.alpha = opacity
	var earth := FxPalette.get_set(&"earth")
	var puffs := PackedVector3Array()
	for index: int in 14:
		var from := index / 14.0 * p.reach
		var age := p.time - from / WAVE_SPEED
		if age > 0.0:
			puffs.append(Vector3(from + 26.0 * FxPen.out(age / 0.4), p.ground - 2.0 - 20.0 * FxPen.out(age / 0.5) * FxPen.rnd(index), 6.5 * minf(1.0, age * 20.0) * (1.0 - FxPen.part(age, 0.12, 0.6))))
	pen.heap(puffs, Color.TRANSPARENT, earth[2], earth[3])


## A blunt blow: a star, waves going through, crossed splinters, a thud, or
## a ring that breaks.
func hit(pen: FxPen, p: FxShot) -> void:
	[_hit_star, _hit_waves, _hit_cross, _hit_thud, _hit_ring][p.get_form(5)].call(pen, p)


# The force goes on through the body.
func _hit_waves(pen: FxPen, p: FxShot) -> void:
	var t := p.time
	pen.dot(Vector2.ZERO, 13.0 * (1.0 - FxPen.part(t, 0.0, 0.12)), Color.WHITE)
	for index: int in 3:
		var age := t - 0.06 * index
		if age > 0.0:
			var left := 1.0 - FxPen.part(age, 0.06, 0.36)
			pen.at(Vector2(-14.0 + 52.0 * FxPen.out(age / 0.34), 0), 0.0, Vector2(0.55, 1.0))
			pen.crescent(24.0 + 5.0 * index, -1.2, 1.2, 8.0 * left, 0.0, 1.0, p.colors[4 if index == 0 else 3])
	pen.home()


# Dull: dust out of the clothes, and lines that close in on it.
func _hit_thud(pen: FxPen, p: FxShot) -> void:
	var t := p.time
	var left := 1.0 - FxPen.part(t, 0.05, 0.28)
	for index: int in 9:
		var way := Vector2.from_angle(index * TAU / 9.0 + 0.5 * FxPen.rnd(index))
		pen.streak(way * (48.0 + 14.0 * FxPen.rnd(index + 3)), -way * 24.0 * FxPen.out(0.3 + t / 0.12), 2.2 * left, p.colors[4])
	var earth := FxPalette.get_set(&"earth")
	var puffs := PackedVector3Array()
	for index: int in 9:
		var way := Vector2.from_angle(-1.2 + 2.0 * FxPen.rnd(index + 9)) * (10.0 + 34.0 * FxPen.rnd(index + 15)) * FxPen.out(t / 0.4)
		puffs.append(Vector3(way.x, way.y, (4.0 + 5.0 * FxPen.rnd(index + 21)) * minf(1.0, t * 20.0) * (1.0 - FxPen.part(t, 0.12, 0.55))))
	pen.heap(puffs, earth[0], earth[3], earth[4], 1.8)


func _hit_cross(pen: FxPen, p: FxShot) -> void:
	var t := p.time
	var left := 1.0 - FxPen.part(t, 0.08, 0.4)
	pen.glow(Vector2.ZERO, 46.0, p.colors[2], 0.7 * left)
	for index: int in 2:
		var way := Vector2.from_angle(-0.7 + index * 1.75 + (FxPen.rnd(index) - 0.5) * 0.5) * (52.0 - 16.0 * index) * FxPen.out(0.4 + t / 0.12)
		for layer: Array in [[5.0, p.colors[2]], [2.6, Color.WHITE]]:
			var half: float = layer[0] * left
			var side := way.normalized().orthogonal() * half
			if half > 0.1:
				pen.fill(PackedVector2Array([-way, side, way, -side]), layer[1])
	for index: int in 7:
		var way := Vector2.from_angle(TAU * FxPen.rnd(index + 3)) * (14.0 + 50.0 * FxPen.out(t / 0.45) * FxPen.rnd(index + 11))
		pen.dot(way + Vector2(0, 60.0 * t * t), 2.2 * (1.0 - t / 0.55), p.colors[3])


func _hit_ring(pen: FxPen, p: FxShot) -> void:
	var t := p.time
	var grow := FxPen.out(t / 0.35)
	var left := 1.0 - FxPen.part(t, 0.1, 0.5)
	pen.dot(Vector2.ZERO, 15.0 * (1.0 - FxPen.part(t, 0.0, 0.14)), Color.WHITE)
	for index: int in 5:
		var from := (index + 0.5 * FxPen.rnd(index)) / 5.0
		pen.hoop(Vector2.ZERO, Vector2.ONE * (12.0 + 34.0 * grow), 5.0 * left, Color(p.colors[3], left), from, from + 0.05 + 0.08 * FxPen.rnd(index + 6))
	for index: int in 6:
		var way := Vector2.from_angle(index * 1.05 + FxPen.rnd(index + 9))
		pen.streak(way * (16.0 + 42.0 * grow), way * 12.0 * left, 1.6 * left, p.colors[4])


func _hit_star(pen: FxPen, p: FxShot) -> void:
	const TURN: float = 0.25
	var t := p.time
	var left := 1.0 - t / 0.55
	if t < 0.42:
		var radius := 40.0 * (0.7 if t < 0.05 else 1.0) * (1.0 - FxPen.part(t, 0.12, 0.42))
		pen.star(Vector2.ZERO, radius + 3.0, 9, 0.46, TURN, p.colors[0])
		pen.star(Vector2.ZERO, radius, 9, 0.45, TURN, p.colors[1])
		pen.star(Vector2.ZERO, radius * 0.78, 9, 0.46, TURN, p.colors[3])
		pen.star(Vector2.ZERO, radius * 0.52, 9, 0.5, TURN, Color.WHITE)
	for index: int in 15:
		var way := Vector2.from_angle(index * 0.42 + FxPen.rnd(index) * 0.3)
		pen.streak(way * (22.0 + 56.0 * FxPen.out(t / 0.4) * (0.6 + 0.6 * FxPen.rnd(index + 4))), -way * 22.0 * left, 1.9 * left, p.colors[4 if index % 3 else 2])
	pen.hoop(Vector2.ZERO, Vector2.ONE * (14.0 + 46.0 * FxPen.out(t / 0.4)), 3.4 * (1.0 - t / 0.5), Color(p.colors[4], clampf(1.0 - t / 0.45, 0.0, 1.0)))


## They fall and bounce once off the ground.
func sparks(pen: FxPen, p: FxShot) -> void:
	const GRAVITY: float = 460.0
	var t := p.time
	pen.glow(Vector2.ZERO, 60.0, p.colors[2], 1.0 - FxPen.part(t, 0.0, 0.35))
	# All about, onwards, or back from the blade.
	var fan: Vector2 = [Vector2(-PI / 2.0, 4.4), Vector2(-0.6, 1.5), Vector2(-2.3, 1.7)][p.get_form(3)]
	for index: int in 24:
		var radius := 1.5 * (1.0 - FxPen.part(t, 0.35 + 0.4 * FxPen.rnd(index + 9), 0.95))
		if radius <= 0.05:
			continue
		var speed := Vector2.from_angle(fan.x + (FxPen.rnd(index) - 0.5) * fan.y) * (60.0 + 190.0 * FxPen.rnd(index + 4)) * Vector2(1.0, 0.8)
		var lands := (-speed.y + sqrt(speed.y * speed.y + 2.0 * GRAVITY * p.ground)) / GRAVITY
		var spot := Vector2(speed.x * t, speed.y * t + GRAVITY * t * t / 2.0)
		var now := Vector2(speed.x, speed.y + GRAVITY * t)
		if t >= lands:
			var age := t - lands
			var up := -(speed.y + GRAVITY * lands) * 0.35
			spot = Vector2(speed.x * (lands + 0.5 * age), minf(p.ground, p.ground + up * age + GRAVITY * age * age / 2.0))
			now = Vector2(speed.x * 0.5, up + GRAVITY * age)
		pen.streak(spot, -now * 0.045, radius, p.colors[2 + index % 3])
	if t < 0.16:
		var left := 1.0 - t / 0.16
		pen.star(Vector2.ZERO, 34.0 * left, 4, 0.16, 0.5, p.colors[3])
		pen.star(Vector2.ZERO, 22.0 * left, 4, 0.22, 0.5, Color.WHITE)
		pen.star(Vector2.ZERO, 14.0 * left, 8, 0.4, 0.0, Color.WHITE)


func quake_behind(pen: FxPen, p: FxShot) -> void:
	const FLAT := Vector2(1.0, 0.24)
	var opacity := pen.alpha
	var grow := FxPen.out(p.time / 0.16)
	pen.alpha = opacity * (1.0 - FxPen.part(p.time, 1.7, 2.2))
	for index: int in 11:
		var angle := index / 11.0 * TAU + FxPen.rnd(index) * 0.35
		var way := Vector2.from_angle(angle)
		var points := FxPen.jagged(Vector2.ZERO, way * (52.0 + 42.0 * FxPen.rnd(index + 5)) * grow, index * 13, 11.0, 4)
		var left := PackedVector2Array()
		var right := PackedVector2Array()
		for step: int in points.size():
			var side := way.orthogonal() * (5.2 * (1.0 - step / (points.size() - 1.0)) + 0.4)
			left.append((points[step] + side) * FLAT)
			right.append((points[step] - side) * FLAT)
		pen.at(Vector2(0, 1.2))
		pen.strip(left, right, p.colors[3])
		pen.home()
		pen.strip(left, right, _CRACK)
	pen.oval(Vector2.ZERO, FLAT * 17.0 * grow, _CRACK)
	pen.alpha = opacity


func quake(pen: FxPen, p: FxShot) -> void:
	const GRAVITY: float = 420.0
	var t := p.time
	_paint_dust(pen, p, 24, 72.0)
	var chunk := PackedColorArray([p.colors[0], p.colors[1], p.colors[3]])
	for index: int in 18:
		var angle := -PI / 2.0 + (FxPen.rnd(index + 30) - 0.5) * 2.2
		var speed := Vector2.from_angle(angle) * (110.0 + 130.0 * FxPen.rnd(index + 31))
		var fall := minf(t, -2.0 * speed.y / GRAVITY)
		var radius := (2.0 + 4.4 * pow(FxPen.rnd(index + 32), 2.0)) * (1.0 - FxPen.part(t, 1.5, 2.1))
		pen.stone(speed * fall + Vector2(0, GRAVITY * fall * fall / 2.0 - radius * 0.4), radius, fall * 8.0 * (FxPen.rnd(index) - 0.5) + index, index * 11, chunk)


## A wave of force along the ground, with the dust it drives before it.
func shockwave(pen: FxPen, p: FxShot) -> void:
	for lag: float in [0.0, 0.14]:
		var s := FxPen.part(p.time, lag, lag + 0.6)
		pen.hoop(Vector2.ZERO, Vector2(150, 34) * FxPen.out(s), 6.0 * (1.0 - s), Color(p.colors[4], 0.8 * (1.0 - s)))
	_paint_dust(pen, p, 18, 84.0)


## A body or a foot comes down.
func dust(pen: FxPen, p: FxShot) -> void:
	_paint_dust(pen, p, 14, 40.0)


func _paint_dust(pen: FxPen, p: FxShot, count: int, reach: float) -> void:
	var t := p.time
	# To both sides, or most of it to one.
	var form := p.get_form(3)
	var puffs := PackedVector3Array()
	for index: int in count:
		var side := 1.0 if index % 2 else -1.0
		if form > 0 and index % 4 < 2:
			side = 1.0 if form == 1 else -1.0
		var near := FxPen.rnd(index)
		var radius := (6.0 + 7.0 * FxPen.rnd(index + 7)) * sqrt(reach / 72.0) * minf(1.0, t * 14.0) * (1.0 - FxPen.part(t, 0.25 + 0.3 * near, 1.1 + 0.4 * near))
		puffs.append(Vector3(side * (12.0 + reach * near) * FxPen.out(t / 0.7), -3.0 - (22.0 * (1.0 - near) + 6.0) * FxPen.out(t / 0.6) * FxPen.rnd(index + 4), radius))
	pen.heap(puffs, p.colors[0], p.colors[2], p.colors[3])


## Kicked up behind someone who darts off or stops short.
func kicked_dust(pen: FxPen, p: FxShot) -> void:
	var t := p.time
	var puffs := PackedVector3Array()
	for index: int in 13:
		var age := t - 0.02 * index
		var u := clampf(age / 0.8, 0.0, 1.0)
		if age > 0.0:
			puffs.append(Vector3(-(4.0 + (18.0 + 44.0 * FxPen.rnd(index)) * FxPen.out(u)), -2.0 - (5.0 + 24.0 * FxPen.rnd(index + 3)) * FxPen.out(u) * (0.4 + 0.6 * FxPen.rnd(index + 6)), (3.5 + 5.5 * FxPen.rnd(index + 8)) * minf(1.0, age * 16.0) * (1.0 - u * u)))
	pen.heap(puffs, p.colors[0], p.colors[2], p.colors[4], 2.0)
	for index: int in 6:
		var speed := 60.0 + 60.0 * FxPen.rnd(index)
		pen.dot(Vector2(-speed * t * 0.8, minf(0.0, -speed * 0.9 * t * (0.5 + FxPen.rnd(index + 4)) + 180.0 * t * t)), 1.3 * (1.0 - t / 0.9), p.colors[1])


func glint(pen: FxPen, p: FxShot) -> void:
	var s := FxPen.swell(p.time / 0.75)
	var turn := 0.5 * p.time
	pen.glow(Vector2.ZERO, 44.0 * s, p.colors[2], 0.9)
	pen.star(Vector2.ZERO, 34.0 * s, 4, 0.07, turn, p.colors[2])
	pen.star(Vector2.ZERO, 28.0 * s, 4, 0.1, turn, Color.WHITE)
	pen.star(Vector2.ZERO, 14.0 * s, 4, 0.2, turn + PI / 4.0, Color.WHITE)


func splash_behind(pen: FxPen, p: FxShot) -> void:
	var t := p.time
	pen.oval(Vector2(0, 2), Vector2(10.0 + 34.0 * FxPen.out(t / 0.5), 2.0 + 6.0 * FxPen.out(t / 0.5)), Color(p.colors[2], 0.5 * (1.0 - FxPen.part(t, 0.7, 1.4))))
	for ring: int in 3:
		var age := t - ring * 0.16
		if age >= 0.0:
			var left := 1.0 - FxPen.part(age, 0.5, 1.2)
			var s := FxPen.out(age / 1.2)
			pen.hoop(Vector2(0, 2), Vector2(10.0 + 62.0 * s, 2.0 + 11.0 * s), 2.4 * left, Color(p.colors[3 if ring > 0 else 4], left))


func splash(pen: FxPen, p: FxShot) -> void:
	var t := p.time
	var up := pow(FxPen.swell(t / 0.62), 0.8)
	var sheets: Array[PackedVector2Array] = []
	for index: int in 11:
		var u := (index - 5) / 5.0
		var x := u * (14.0 + 14.0 * FxPen.out(t / 0.5))
		var tall := (30.0 + 26.0 * (1.0 - absf(u)) + 12.0 * FxPen.rnd(index)) * up
		if tall > 1.0:
			sheets.append(SideBrush.blob(PackedVector2Array([Vector2(x - 4, 2), Vector2(x - 3.4 + u * tall * 0.2, -tall * 0.55), Vector2(x + u * tall * 0.55, -tall * 0.86), Vector2(x + 3.4 + u * tall * 0.3, -tall * 0.5), Vector2(x + 4, 2)])))
	for sheet: PackedVector2Array in sheets:
		pen.canvas.stroke_behind(sheet, Color(p.colors[0], pen.alpha), 2.4)
	for sheet: PackedVector2Array in sheets:
		pen.fill(sheet, p.colors[2])
	pen.at(Vector2.ZERO, 0.0, Vector2(0.8, 0.78))
	for index: int in range(1, sheets.size(), 2):
		pen.fill(sheets[index], p.colors[3])
	pen.home()
	for index: int in 20:
		var way := Vector2.from_angle(-PI / 2.0 + (FxPen.rnd(index + 2) - 0.5) * 1.7) * (90.0 + 85.0 * FxPen.rnd(index + 3)) * t
		var drop := way + Vector2(0, 175.0 * t * t)
		var radius := (1.2 + 1.9 * FxPen.rnd(index + 6)) * minf(1.0, t * 20.0)
		if drop.y < 2.0:
			pen.dot(drop, radius + 0.9, p.colors[0])
			pen.dot(drop, radius, p.colors[3])
			pen.dot(drop - Vector2(0.3, 0.3) * radius, radius * 0.4, Color.WHITE)


# --- From hand to chest: `p.reach` ahead, turned that way by StageFx ---

func arrow(pen: FxPen, p: FxShot) -> void:
	pen.at(Vector2(p.reach * p.time / p.effect.seconds, 0))
	pen.line(PackedVector2Array([Vector2(-43, 0), Vector2(-15, 0)]), Color(1, 1, 1, 0.3), 4.0)
	pen.line(PackedVector2Array([Vector2(-18, 0), Vector2(13, 0)]), Color("6e4527"), 2.2)
	pen.fill(PackedVector2Array([Vector2(22, 0), Vector2(12, 3.4), Vector2(12, -3.4)]), Color("d8dde2"))
	pen.home()


func bolt(pen: FxPen, p: FxShot) -> void:
	var x := p.reach * p.time / p.effect.seconds
	pen.glow(Vector2(x, 0), 34.0, p.colors[2], 0.8)
	for index: int in range(5, -1, -1):
		pen.dot(Vector2(x - index * 8.3, 0), 10.0 - index * 1.3, Color(p.colors[2], 0.5 - index * 0.07))
	pen.dot(Vector2(x, 0), 6.6, p.colors[4])


## Reaches its goal at once, holds and dies away thinner and thinner.
func beam(pen: FxPen, p: FxShot) -> void:
	const STEPS: int = 24
	var t := p.time
	var along := p.reach * FxPen.out(t / 0.12)
	var half := 10.8 * minf(1.0, t / 0.06) * (1.0 - FxPen.part(t, 0.6, 0.8)) * (1.0 + 0.08 * sin(t * 96.0))
	if half < 0.15 or along < 1.0:
		return
	for layer: Array in [[1.25, p.colors[1]], [1.0, p.colors[2]], [0.55, Color.WHITE]]:
		var upper := PackedVector2Array()
		var lower := PackedVector2Array()
		for step: int in STEPS + 1:
			var u := float(step) / STEPS
			var wide: float = half * layer[0] * minf(1.0, sqrt(u * 8.0)) + 0.3
			var wave := 0.09 * half * sin(u * 22.0 - t * 54.0)
			upper.append(Vector2(along * u, -wide - wave))
			lower.append(Vector2(along * u, wide - wave))
		pen.strip(upper, lower, layer[1])
	pen.glow(Vector2(along, 0), 34.0, p.colors[2], 0.7 * (1.0 - t / p.effect.seconds))


# --- Petals around someone ---

func petals(pen: FxPen, p: FxShot) -> void:
	var opacity := pen.alpha
	for index: int in 34:
		var angle := TAU * FxPen.rnd(index) + p.time * (2.0 + FxPen.rnd(index + 3))
		var s := fposmod(FxPen.rnd(index + 11) + p.time * 0.35, 1.0)
		pen.alpha = opacity * minf(1.0, minf(s, 1.0 - s) * 6.0)
		FxSky.paint_petal(pen, Vector2(cos(angle) * (25.0 + 57.0 * s), -8.0 - 130.0 * s + sin(angle) * 10.0), angle * 2.0, 4.0, FxSky.PETALS[index % 4], index)
	pen.alpha = opacity
