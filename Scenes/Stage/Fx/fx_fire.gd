class_name FxFire
extends RefCounted
## Paints fire, explosions and smoke.

const _LOG := Color("7d4a35")


func fire_behind(pen: FxPen, p: FxShot) -> void:
	pen.glow(Vector2(0, -26), 105.0 * (1.0 + 0.05 * sin(p.time * 9.0)), p.colors[2], 0.55)
	pen.glow(Vector2(0, 2), 70.0, p.colors[2], 0.6, 0.2)


func fire(pen: FxPen, p: FxShot) -> void:
	const FLAMES: PackedVector3Array = [Vector3(0, 62, 11), Vector3(-10, 42, 8), Vector3(10, 46, 8), Vector3(-18, 25, 6), Vector3(18, 28, 6), Vector3(-5, 52, 7), Vector3(6, 36, 8)]
	var t := p.time
	var tongues: Array[PackedFloat32Array] = []
	for index: int in FLAMES.size():
		var flame := FLAMES[index]
		var tall := flame.y * (0.78 + 0.36 * FxPen.rnd(index + 31)) * (1.0 + 0.16 * sin(t * (6.2 + index) + index * 2) + 0.08 * sin(t * 13.0 + index))
		tongues.append(PackedFloat32Array([flame.x, tall, flame.z, t * 8.5 + index * 1.7, 0.1 * sin(t * 1.9 + index * 0.5) - flame.x * 0.006]))
	pen.blaze(tongues, 0.0, p.colors)
	for index: int in 4:
		var turn := t * 1.15 + index / 4.0
		var s := fposmod(turn, 1.0)
		var half := 4.4 * (1.0 - s) * minf(1.0, s * 5.0)
		if half > 0.4:
			var root := Vector2((FxPen.rnd(floorf(turn) * 5.0 + index) - 0.5) * 26.0 + sin(s * 6.0 + index) * 4.0, -(34.0 + 46.0 * s))
			pen.tongue(root, half * 3.0, half, t * 9.0 + index, 0.0, p.colors[0], 0.8)
			pen.tongue(root, half * 3.0, half, t * 9.0 + index, 0.0, p.colors[2])
	pen.embers(Vector2(0, -20), 16, Vector2(34, 95), t, p.colors)


func campfire_behind(pen: FxPen, p: FxShot) -> void:
	fire_behind(pen, p)


func campfire(pen: FxPen, p: FxShot) -> void:
	for wood: Vector2 in [Vector2(-1, 0.2), Vector2(1, -0.22)]:
		pen.at(Vector2(wood.x * 3.0, 1), wood.y)
		var length := PackedVector2Array([Vector2(-20, 0), Vector2(20, 0)])
		pen.line(length, FxPen.INK, 7.4)
		pen.line(length, _LOG, 5.0)
	pen.home()
	fire(pen, p)


func fire_trail_behind(pen: FxPen, p: FxShot) -> void:
	var strength := minf(1.0, p.time * 3.0) * (1.0 - FxPen.part(p.time, 2.5, 3.4))
	pen.glow(Vector2(65.0 * FxPen.out(p.time), -20), 130.0, p.colors[2], 0.6 * strength, 0.8)


func fire_trail(pen: FxPen, p: FxShot) -> void:
	const COUNT: int = 17
	var t := p.time
	var run := t / 0.95
	pen.oval(Vector2(66.0 * minf(1.0, run), 1.4), Vector2(74.0 * minf(1.0, run), 3.4), Color(0.12, 0.05, 0.09, 0.45 * (1.0 - FxPen.part(t, 2.8, 3.4))))
	var tongues: Array[PackedFloat32Array] = []
	for index: int in COUNT:
		var s := index / (COUNT - 1.0)
		var grow := FxPen.spring(FxPen.part(run, s * 0.85, s * 0.85 + 0.3)) * (1.0 - FxPen.ease_in(FxPen.part(t, 2.2 + 0.5 * FxPen.rnd(index), 3.3)))
		if grow > 0.02:
			var tall := (30.0 + 30.0 * FxPen.rnd(index + 2) + 16.0 * sin(t * 7.0 + index * 2.1)) * grow
			tongues.append(PackedFloat32Array([s * 132.0, tall, (5.5 + 3.5 * FxPen.rnd(index)) * minf(1.0, grow * 1.2), t * 9.0 + index * 1.9, -0.16 + 0.12 * sin(t * 2.4 + index)]))
	tongues.sort_custom(func(a: PackedFloat32Array, b: PackedFloat32Array) -> bool: return a[1] > b[1])
	pen.blaze(tongues, 0.0, p.colors)
	if tongues.size() > 3:
		pen.embers(Vector2(66, -14), 22, Vector2(130, 90), t, p.colors)


func explosion_behind(pen: FxPen, p: FxShot) -> void:
	pen.glow(Vector2(0, -30), 170.0, p.colors[2], 0.9 * (1.0 - FxPen.part(p.time, 0.1, 0.9)))


func explosion(pen: FxPen, p: FxShot) -> void:
	var t := p.time
	var wave := FxPen.out(t / 0.5)
	pen.hoop(Vector2(0, -2), Vector2(105.0 * wave + 1.0, 17.0 * wave + 0.2), 6.0 * (1.0 - FxPen.part(t, 0.0, 0.5)), Color(p.colors[3], 1.0 - FxPen.part(t, 0.05, 0.5)))
	_paint_ball(pen, p)
	_paint_debris(pen, p)
	if t < 0.15 and p.get_form(3) == 0:
		var flash := 1.0 - t / 0.15
		pen.star(Vector2(0, -26), 78.0 * (0.6 + 0.4 * flash), 9, 0.42, 0.2, p.colors[3])
		pen.star(Vector2(0, -26), 58.0 * (0.5 + 0.5 * flash), 9, 0.45, 0.2, Color.WHITE)


# The outer puffs make a dome, the inner ones fill it; each burns out on
# its own and leaves the smoke behind it.
func _paint_ball(pen: FxPen, p: FxShot) -> void:
	const OUTER: int = 18
	const COUNT: int = 30
	# Until then the fire covers its smoke.
	const HIDES_SMOKE: float = 0.1
	var t := p.time
	var smoke := FxPalette.get_set(&"smoke")
	# Round, a column, or low along the ground.
	var shape: Vector2 = [Vector2.ONE, Vector2(0.62, 1.4), Vector2(1.35, 0.6)][p.get_form(3)]
	var puffs := PackedVector3Array()
	var burning := PackedVector3Array()
	var burnt := PackedFloat32Array()
	for index: int in COUNT:
		var angle := PI * fposmod(index * 0.382 + 0.06 * FxPen.rnd(index), 1.0)
		var reach := (30.0 + 22.0 * FxPen.rnd(index + 9) if index < OUTER else 4.0 + 24.0 * FxPen.rnd(index + 9)) * FxPen.out(t / 0.42)
		var age := FxPen.part(t, 0.2 + 0.25 * FxPen.rnd(index + 5), 0.75 + 0.3 * FxPen.rnd(index + 5))
		var rise := 34.0 * FxPen.ease_in(FxPen.part(t, 0.3, 2.2)) * (0.7 + 0.6 * FxPen.rnd(index))
		var radius := (11.0 + 8.0 * FxPen.rnd(index + 20)) * FxPen.spring(t / 0.3) * (1.0 - pow(FxPen.part(t, 0.95 + 0.6 * FxPen.rnd(index + 2), 1.7 + 0.5 * FxPen.rnd(index + 2)), 1.4))
		var center := Vector2(-cos(angle), -sin(angle)) * reach * 1.1 * shape + Vector2(0, -7.0 - rise)
		if age > HIDES_SMOKE:
			puffs.append(Vector3(center.x, center.y, radius))
		if age < 1.0:
			burning.append(Vector3(center.x, center.y, radius * (1.0 - pow(age, 1.6))))
			burnt.append(age)
	pen.heap(puffs, FxPen.INK, smoke[1], smoke[2])
	pen.heap(burning, p.colors[0], p.colors[1], Color.TRANSPARENT, 2.8)
	for layer: Vector3 in [Vector3(0.78, 0.97, 2), Vector3(0.55, 0.9, 3), Vector3(0.34, 0.78, 4)]:
		for index: int in burning.size():
			pen.dot(Vector2(burning[index].x * layer.y, burning[index].y * layer.y - 2.0), burning[index].z * layer.x * (1.0 - burnt[index]), p.colors[int(layer.z)])


func _paint_debris(pen: FxPen, p: FxShot) -> void:
	var t := p.time
	var earth := FxPalette.get_set(&"earth")
	var opacity := pen.alpha
	pen.alpha = opacity * (1.0 - FxPen.part(t, 1.1, 1.6))
	if pen.alpha > 0.0:
		for index: int in 15:
			var angle := -PI * (0.08 + 0.84 * FxPen.rnd(index + 60))
			var speed := 95.0 + 110.0 * FxPen.rnd(index + 70)
			var center := Vector2(cos(angle) * speed * t, minf(-1.0, sin(angle) * speed * t + 190.0 * t * t - 6.0))
			if index % 3 == 0:
				pen.stone(center, 3.0 + 2.4 * FxPen.rnd(index), t * 9.0 + index, index * 9, earth)
				continue
			if t < 0.7:
				pen.streak(center, Vector2(-cos(angle) * 15.0, -(sin(angle) + 1.9 * t) * 13.0), 1.5, p.colors[3])
			pen.dot(center, 1.6 * (1.0 - t / 1.8), p.colors[3])
	pen.alpha = opacity


func smoke(pen: FxPen, p: FxShot) -> void:
	const COUNT: int = 20
	# The air draws it to one side or the other, or not at all.
	var drift: float = [31.0, -26.0, 5.0][p.get_form(3)]
	var puffs: Array[Vector4] = []
	for index: int in COUNT:
		var turn := p.time * 0.24 + float(index) / COUNT
		var s := fposmod(turn, 1.0)
		var x := (FxPen.rnd(index + floorf(turn) * 3.0) - 0.5) * 16.0 * (1.0 + 2.4 * s) + drift * s * s + sin(s * 7.0 + index) * 4.0
		var radius := (4.0 + 16.0 * sqrt(s)) * (1.0 - FxPen.ease_in(FxPen.part(s, 0.55, 1.0))) * minf(1.0, s * 9.0) * (0.75 + 0.5 * FxPen.rnd(index))
		# It takes a moment to climb when it has only begun.
		puffs.append(Vector4(x, -4.0 - 135.0 * s, radius * FxPen.part(p.time * 0.8, s - 0.12, s), s))
	puffs.sort_custom(func(a: Vector4, b: Vector4) -> bool: return a.w > b.w)
	var heap := PackedVector3Array()
	for puff: Vector4 in puffs:
		heap.append(Vector3(puff.x, puff.y, puff.z))
	pen.heap(heap, p.colors[0], p.colors[1], p.colors[2])


## Threads of smoke from something that smoulders, so thin that whoever is
## behind them stays in sight.
func thin_smoke(pen: FxPen, p: FxShot) -> void:
	const TALL: float = 46.0
	const STEPS: int = 24
	# How far aside each thread stands, how tall it is, how wide and how pale.
	const THREADS: Array[Vector4] = [Vector4(0.0, 1.0, 1.0, 0.5), Vector4(-1.2, 0.72, 0.7, 0.36), Vector4(1.4, 0.84, 0.8, 0.3)]
	var t := p.time
	# It takes a moment to climb.
	var risen := FxPen.out(t / 1.6)
	for index: int in THREADS.size():
		var thread := THREADS[index]
		var middle := PackedVector2Array()
		var widths := PackedFloat32Array()
		for step: int in STEPS + 1:
			var s := float(step) / STEPS
			var sway := sin(s * 5.6 - t * 1.7 + index * 2.1) * 4.6 * s + sin(s * 11.0 - t * 2.6 + index) * 1.3 * s
			middle.append(Vector2(thread.x * s + sway + 3.0 * s * s, -TALL * thread.y * risen * s))
			# From a point, wider as it spreads, to nothing.
			widths.append(thread.z * (0.35 + 2.6 * s) * pow(1.0 - s, 0.6) / 2.0)
		var right := widths.duplicate()
		for step: int in right.size():
			right[step] *= -1.0
		pen.strip(ShapeCanvas.offset(middle, widths), ShapeCanvas.offset(middle, right), Color(p.colors[FxPalette.CORE], thread.w))
	pen.glow(Vector2.ZERO, 4.0, Color("ff8a3c"), 0.55 + 0.15 * sin(t * 5.0))
	pen.dot(Vector2.ZERO, 0.9, Color("ff8a3c"))
