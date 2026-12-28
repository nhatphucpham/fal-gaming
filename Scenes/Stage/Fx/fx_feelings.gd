class_name FxFeelings
extends RefCounted
## Paints feelings around the crown of a head: with the signs of comics when
## a script asks for them by name, and quieter (`FxShot.is_quiet`), as breath,
## a drop, a shadow, when they come by themselves. Each has three forms.

const _GLOOM := Color(0.24, 0.2, 0.47, 0.75)
const _HEARTS: Array[Color] = [Color("ff5f86"), Color("ff8fab"), Color("e8365f")]
const _HEART := "M0 7Q-10.5-0.6-7-6.2Q-3-10 0-5Q3-10 7-6.2Q10.5-0.6 0 7Z"
const _DROP := "M0-8Q5.4-0.6 4.4 3Q3.4 7.6 0 7.6Q-3.4 7.6-4.4 3Q-5.4-0.6 0-8Z"


## Swollen veins and steam to both sides, or one of the two.
func anger(pen: FxPen, p: FxShot) -> void:
	var form := p.get_form(3)
	if p.is_quiet:
		match form:
			0:
				_breathe(pen, p, Color(0.93, 0.9, 0.93, 0.7), 2)
			1:
				_paint_vein(pen, p, 0.38)
			_:
				_paint_heat(pen, p)
		return
	if form < 2:
		_paint_vein(pen, p, 1.0)
	if form != 1:
		_paint_steam(pen, p)


# Breath out of the nose, `times` in all.
func _breathe(pen: FxPen, p: FxShot, color: Color, times: int) -> void:
	const NOSE := Vector2(14, 10)
	for breath: int in times:
		var u := (p.time - breath * 0.7) / 0.9
		if u <= 0.0 or u >= 1.0:
			continue
		for index: int in 5:
			var far := (6.0 + 5.0 * index) * FxPen.out(u)
			pen.haze(NOSE + Vector2(far, far * 0.25 - 5.0 * u * u + 1.5 * (FxPen.rnd(index) - 0.5)), 4.0 + 6.0 * u + index * 0.7, color, color.a * FxPen.swell(u))


# Thin dark red wisps climbing off the shoulders.
func _paint_heat(pen: FxPen, p: FxShot) -> void:
	const STEPS: int = 10
	var t := p.time
	var shown := FxPen.swell(t / p.seconds)
	for index: int in 6:
		var s := fposmod(t * 0.8 + FxPen.rnd(index), 1.0)
		var root := Vector2((1.0 if index % 2 else -1.0) * (15.0 + 4.0 * (index / 2)), 34.0 - 34.0 * s)
		var left := PackedVector2Array()
		var right := PackedVector2Array()
		for step: int in STEPS + 1:
			var u := float(step) / STEPS
			var x := root.x + sin(u * 4.0 + t * 5.0 + index * 2.0) * 2.6
			var half := 1.1 * FxPen.swell(u)
			left.append(Vector2(x - half, root.y - 20.0 * u))
			right.append(Vector2(x + half, root.y - 20.0 * u))
		pen.strip(left, right, Color(p.colors[2], 0.6 * shown * FxPen.swell(s)))


func _paint_vein(pen: FxPen, p: FxShot, size: float) -> void:
	var t := p.time
	var grown := FxPen.spring(t / 0.22) * (1.0 + 0.1 * sin(t * 16.0)) * (1.0 - FxPen.part(t, 1.55, 1.8)) * size
	if grown > 0.02:
		pen.at(Vector2(13, -7).lerp(Vector2(-12, 0), 1.0 - size), 0.15 + 0.5 * FxPen.rnd(1), Vector2(grown, grown))
		for layer: Array in [[6.0, FxPen.INK], [3.4, p.colors[2]]]:
			for index: int in 4:
				var vein := PackedVector2Array([Vector2(2.4, 9)])
				SideOutline.add_curve(vein, Vector2(2.6, 2.6), Vector2(9, 2.4))
				pen.line(Transform2D(index * PI / 2.0, Vector2.ZERO) * vein, layer[1], layer[0])
		pen.home()


func _paint_steam(pen: FxPen, p: FxShot) -> void:
	var t := p.time
	for side: float in [-1.0, 1.0]:
		var puffs := PackedVector3Array()
		for index: int in 6:
			var s := fposmod(t * 1.6 + index / 6.0, 1.0)
			puffs.append(Vector3(side * (15.0 + 22.0 * s) - 2.0, 12.0 - 13.0 * s, 5.0 * FxPen.swell(s) * (1.0 - FxPen.part(t, 1.4, 1.8))))
		pen.heap(puffs, FxPen.INK, Color("d9d0d6"), Color.WHITE, 1.8)


## An exclamation mark, two of them, or only what flies off.
func startle(pen: FxPen, p: FxShot) -> void:
	var t := p.time
	var form := p.get_form(3)
	if p.is_quiet:
		var shown := FxPen.swell(t / 0.6)
		match form:
			0:
				for index: int in 3:
					var way := Vector2.from_angle(-1.15 + index * 0.4)
					pen.streak(Vector2(0, 14) + way * (25.0 + 5.0 * FxPen.out(t / 0.2)), way * 8.0 * shown, 1.1, Color(1, 1, 1, 0.85))
			1:
				pen.hoop(Vector2(2, 9), Vector2.ONE * (15.0 + 8.0 * FxPen.out(t / 0.5)), 1.0 * (1.0 - FxPen.part(t, 0.1, 0.6)), Color(1, 1, 1, 0.45))
			_:
				pen.star(Vector2(15, 4), 9.0 * shown, 4, 0.14, 0.2, Color.WHITE)
		return
	var left := 1.0 - FxPen.part(t, 0.2, 0.5)
	for index: int in 9:
		var way := Vector2.from_angle(-PI + index / 8.0 * PI)
		pen.streak(Vector2(0, 6) + way * (20.0 + 12.0 * FxPen.out(t / 0.25)), way * 9.0 * left, 1.5, Color.WHITE)
	if form < 2:
		_paint_mark(pen, p, Vector2(0 if form == 0 else -5, -12), 1.0)
	if form == 1:
		_paint_mark(pen, p, Vector2(8, -10), 0.7)


func _paint_mark(pen: FxPen, p: FxShot, spot: Vector2, size: float) -> void:
	var t := p.time
	var grown := FxPen.spring(t / 0.18) * (1.0 - FxPen.part(t, 1.1, 1.3)) * size
	if grown > 0.02:
		pen.at(spot, (spot.x + 2.0) * 0.02 + 0.08 * sin(t * 30.0) * (1.0 - FxPen.part(t, 0.0, 0.5)), Vector2(grown, grown))
		pen.path("M-3.6-22Q0-24 3.6-22L1.9-7Q0-6-1.9-7Z", p.colors[2], 3.4)
		pen.dot(Vector2(0, -1.4), 4.4, FxPen.INK)
		pen.dot(Vector2(0, -1.4), 2.7, p.colors[2])
		pen.home()


## Drops that fly off and one that runs down; or only one of these.
func sweat(pen: FxPen, p: FxShot) -> void:
	var t := p.time
	var form := p.get_form(3)
	if p.is_quiet:
		match form:
			0:
				_paint_drop(pen, p, Vector2(2, 1.0 + 9.0 * FxPen.ease_in(FxPen.part(t, 0.4, 1.9))), 0.3 * FxPen.spring(t / 0.25) * (1.0 - FxPen.part(t, 1.7, 2.0)))
			1:
				_breathe(pen, p, Color(0.8, 0.9, 1.0, 0.75), 3)
			_:
				_paint_shivers(pen, p)
		return
	if form != 2:
		_paint_drop(pen, p, Vector2(-13, 4.0 + 15.0 * FxPen.ease_in(FxPen.part(t, 0.4, 2.0))), 0.95 * FxPen.spring(t / 0.25) * (1.0 - FxPen.part(t, 1.9, 2.2)))
	for index: int in (0 if form == 1 else 6):
		var s := fposmod(t * 1.3 + index / 6.0, 1.0)
		var angle := -PI * (0.12 + 0.76 * index / 5.0)
		_paint_drop(pen, p, Vector2(0, 7) + Vector2.from_angle(angle) * (17.0 + 17.0 * s), 0.42 * FxPen.swell(s) * (1.0 - FxPen.part(t, 1.8, 2.2)), angle + PI / 2.0)


# Short waves on both sides of someone who trembles.
func _paint_shivers(pen: FxPen, p: FxShot) -> void:
	var shown := FxPen.swell(p.time / p.seconds)
	for index: int in 4:
		var side := 1.0 if index % 2 else -1.0
		var x := side * (17.0 + 5.0 * (index / 2)) + sin(p.time * 40.0) * 0.6
		var wave := PackedVector2Array()
		for step: int in 9:
			wave.append(Vector2(x + sin(step * 1.6) * 1.5, 14.0 + step * (3.4 - index / 2)))
		pen.line(wave, Color(1, 1, 1, 0.6 * shown), 1.1)


func _paint_drop(pen: FxPen, p: FxShot, spot: Vector2, size: float, turn: float = 0.0) -> void:
	if size > 0.03:
		pen.at(spot, turn, Vector2(size, size))
		pen.path(_DROP, p.colors[2], 2.4)
		pen.oval(Vector2(-1.6, 1.6), Vector2(0.9, 1.9), Color.WHITE)
		pen.home()


func hearts_behind(pen: FxPen, p: FxShot) -> void:
	pen.glow(Vector2(0, 20), 70.0, Color("ff8fb0"), (0.3 if p.is_quiet else 0.6) * FxPen.swell(p.time / 3.0))


func hearts(pen: FxPen, p: FxShot) -> void:
	var form := p.get_form(3)
	if p.is_quiet and form == 1:
		for index: int in 6:
			pen.star(Vector2((FxPen.rnd(index) - 0.5) * 50.0, 24.0 - 34.0 * FxPen.rnd(index + 3)), 3.6 * FxPen.swell(p.time * 0.8 - index * 0.25), 4, 0.2, 0.0, Color("ffd6e2"))
		return
	var count := 9 if not p.is_quiet else (2 if form == 0 else 0)
	var share := 0.45 if p.is_quiet else 1.0
	for index: int in count:
		var u := (p.time - index * 0.2) / 1.4
		var size := FxPen.spring(u * 5.0) * (1.0 - FxPen.part(u, 0.75, 1.0)) * (0.45 + 0.6 * FxPen.rnd(index)) * share
		if u < 0.0 or u > 1.0 or size < 0.03:
			continue
		pen.at(Vector2((FxPen.rnd(index + 5) - 0.5) * 46.0 + 5.0 * sin(u * 8.0 + index), 6.0 - 46.0 * u) * share + Vector2(20.0 * (1.0 - share), 0), 0.25 * sin(u * 7.0 + index), Vector2(size, size))
		pen.path(_HEART, _HEARTS[index % 3], 2.6)
		pen.oval(Vector2(-4, -4.4), Vector2(1.3, 1.7), Color.WHITE)
	pen.home()


func gloom_behind(pen: FxPen, p: FxShot) -> void:
	pen.haze(Vector2(0, 13), 75.0, Color("171635"), 0.45 if p.is_quiet else 0.7)


## A cloud with its rain of lines, or one of the two.
func gloom(pen: FxPen, p: FxShot) -> void:
	var form := p.get_form(3)
	if p.is_quiet:
		match form:
			0:
				_fall(pen, p, 7)
			1:
				_paint_lines(pen, p)
			_:
				_drop_leaf(pen, p)
		return
	if form != 2:
		_paint_lines(pen, p)
	if form != 1:
		_paint_cloud(pen, p)


# Motes of cold light sinking past.
func _fall(pen: FxPen, p: FxShot, count: int) -> void:
	for index: int in count:
		var s := fposmod(p.time * (0.2 + 0.12 * FxPen.rnd(index)) + FxPen.rnd(index + 5), 1.0)
		pen.dot(Vector2((FxPen.rnd(index + 9) - 0.5) * 84.0 + 4.0 * sin(s * 6.0 + index), -26.0 + 84.0 * s), 0.9 + 0.8 * FxPen.rnd(index + 2), Color(0.78, 0.82, 1.0, 0.9 * FxPen.swell(s)))


func _drop_leaf(pen: FxPen, p: FxShot) -> void:
	var u := p.time / p.seconds
	FxSky.paint_petal(pen, Vector2(18.0 + 13.0 * sin(u * 8.0), -34.0 + 96.0 * u), 0.9 * sin(u * 8.0 + 1.0), 3.4, Color("8d84b8"), 1)


func _paint_lines(pen: FxPen, p: FxShot) -> void:
	var color := Color(0.6, 0.62, 0.9, 0.4) if p.is_quiet else _GLOOM
	for index: int in 11:
		var tall := (18.0 + 15.0 * FxPen.rnd(index + 2) - absf(index - 5) * 1.4) * (0.86 + 0.14 * sin(p.time * 2.0 + index)) * 0.72
		pen.rect(Rect2((index - 5) * 5.6 - 0.65, -26.0, 1.3, tall), color)


func _paint_cloud(pen: FxPen, p: FxShot) -> void:
	var t := p.time
	var puffs := PackedVector3Array()
	for index: int in 9:
		puffs.append(Vector3((index - 4) * 8.0 + 2.0 * sin(t + index), -30.0 + 2.0 * sin(t * 1.3 + index * 2) + absf(index - 4) * 0.7, 6.5 + 2.4 * FxPen.rnd(index)))
	pen.heap(puffs, FxPen.INK, Color("4b4478"), Color("6a62a0"), 2.0)
