class_name FxFeelings
extends RefCounted
## Paints feelings as comics do, around the crown of a head.

const _GLOOM := Color(0.24, 0.2, 0.47, 0.75)
const _HEARTS: Array[Color] = [Color("ff5f86"), Color("ff8fab"), Color("e8365f")]
const _HEART := "M0 7Q-10.5-0.6-7-6.2Q-3-10 0-5Q3-10 7-6.2Q10.5-0.6 0 7Z"
const _DROP := "M0-8Q5.4-0.6 4.4 3Q3.4 7.6 0 7.6Q-3.4 7.6-4.4 3Q-5.4-0.6 0-8Z"


## Swollen veins, and steam to both sides.
func anger(pen: FxPen, p: FxShot) -> void:
	var t := p.time
	var grown := FxPen.spring(t / 0.22) * (1.0 + 0.1 * sin(t * 16.0)) * (1.0 - FxPen.part(t, 1.55, 1.8))
	if grown > 0.02:
		pen.at(Vector2(13, -7), 0.15, Vector2(grown, grown))
		for layer: Array in [[6.0, FxPen.INK], [3.4, p.colors[2]]]:
			for index: int in 4:
				var vein := PackedVector2Array([Vector2(2.4, 9)])
				SideOutline.add_curve(vein, Vector2(2.6, 2.6), Vector2(9, 2.4))
				pen.line(Transform2D(index * PI / 2.0, Vector2.ZERO) * vein, layer[1], layer[0])
		pen.home()
	for side: float in [-1.0, 1.0]:
		var puffs := PackedVector3Array()
		for index: int in 6:
			var s := fposmod(t * 1.6 + index / 6.0, 1.0)
			puffs.append(Vector3(side * (15.0 + 22.0 * s) - 2.0, 12.0 - 13.0 * s, 5.0 * FxPen.swell(s) * (1.0 - FxPen.part(t, 1.4, 1.8))))
		pen.heap(puffs, FxPen.INK, Color("d9d0d6"), Color.WHITE, 1.8)


func startle(pen: FxPen, p: FxShot) -> void:
	var t := p.time
	var left := 1.0 - FxPen.part(t, 0.2, 0.5)
	for index: int in 9:
		var way := Vector2.from_angle(-PI + index / 8.0 * PI)
		pen.streak(Vector2(0, 6) + way * (20.0 + 12.0 * FxPen.out(t / 0.25)), way * 9.0 * left, 1.5, Color.WHITE)
	var grown := FxPen.spring(t / 0.18) * (1.0 - FxPen.part(t, 1.1, 1.3))
	if grown > 0.02:
		pen.at(Vector2(0, -12), 0.08 * sin(t * 30.0) * (1.0 - FxPen.part(t, 0.0, 0.5)), Vector2(grown, grown))
		pen.path("M-3.6-22Q0-24 3.6-22L1.9-7Q0-6-1.9-7Z", p.colors[2], 3.4)
		pen.dot(Vector2(0, -1.4), 4.4, FxPen.INK)
		pen.dot(Vector2(0, -1.4), 2.7, p.colors[2])
		pen.home()


func sweat(pen: FxPen, p: FxShot) -> void:
	var t := p.time
	_paint_drop(pen, p, Vector2(-13, 4.0 + 15.0 * FxPen.ease_in(FxPen.part(t, 0.4, 2.0))), 0.95 * FxPen.spring(t / 0.25) * (1.0 - FxPen.part(t, 1.9, 2.2)))
	for index: int in 6:
		var s := fposmod(t * 1.3 + index / 6.0, 1.0)
		var angle := -PI * (0.12 + 0.76 * index / 5.0)
		_paint_drop(pen, p, Vector2(0, 7) + Vector2.from_angle(angle) * (17.0 + 17.0 * s), 0.42 * FxPen.swell(s) * (1.0 - FxPen.part(t, 1.8, 2.2)), angle + PI / 2.0)


func _paint_drop(pen: FxPen, p: FxShot, spot: Vector2, size: float, turn: float = 0.0) -> void:
	if size > 0.03:
		pen.at(spot, turn, Vector2(size, size))
		pen.path(_DROP, p.colors[2], 2.4)
		pen.oval(Vector2(-1.6, 1.6), Vector2(0.9, 1.9), Color.WHITE)
		pen.home()


func hearts_behind(pen: FxPen, p: FxShot) -> void:
	pen.glow(Vector2(0, 20), 70.0, Color("ff8fb0"), 0.6 * FxPen.swell(p.time / 3.0))


func hearts(pen: FxPen, p: FxShot) -> void:
	for index: int in 9:
		var u := (p.time - index * 0.2) / 1.4
		var size := FxPen.spring(u * 5.0) * (1.0 - FxPen.part(u, 0.75, 1.0)) * (0.45 + 0.6 * FxPen.rnd(index))
		if u < 0.0 or u > 1.0 or size < 0.03:
			continue
		pen.at(Vector2((FxPen.rnd(index + 5) - 0.5) * 46.0 + 5.0 * sin(u * 8.0 + index), 6.0 - 46.0 * u), 0.25 * sin(u * 7.0 + index), Vector2(size, size))
		pen.path(_HEART, _HEARTS[index % 3], 2.6)
		pen.oval(Vector2(-4, -4.4), Vector2(1.3, 1.7), Color.WHITE)
	pen.home()


func gloom_behind(pen: FxPen, _p: FxShot) -> void:
	pen.haze(Vector2(0, 13), 75.0, Color("171635"), 0.85)


func gloom(pen: FxPen, p: FxShot) -> void:
	var t := p.time
	for index: int in 11:
		var tall := (18.0 + 15.0 * FxPen.rnd(index + 2) - absf(index - 5) * 1.4) * (0.86 + 0.14 * sin(t * 2.0 + index)) * 0.72
		pen.rect(Rect2((index - 5) * 5.6 - 0.65, -26.0, 1.3, tall), _GLOOM)
	var puffs := PackedVector3Array()
	for index: int in 9:
		puffs.append(Vector3((index - 4) * 8.0 + 2.0 * sin(t + index), -30.0 + 2.0 * sin(t * 1.3 + index * 2) + absf(index - 4) * 0.7, 6.5 + 2.4 * FxPen.rnd(index)))
	pen.heap(puffs, FxPen.INK, Color("4b4478"), Color("6a62a0"), 2.0)
