class_name FxPalm
extends RefCounted
## Paints force without a weapon: what leaves an open palm and flies to
## whoever it is meant for, and what a chant calls down from the sky.

## Rig units a second: slower than a sword wave, so that it is seen to leave
## the hand.
const PALM_SPEED: float = 380.0
## How long after it begins what comes from the sky is down.
const FALL_SEC: float = 0.62
## Where it comes from, above the ground.
const SKY: float = 260.0
## A hand of about 2 x 2 seen from the front, its middle at (0, 0): the root
## and tip of each finger and half its width.
const _FINGERS: Array[Array] = [
	[Vector2(-0.42, -0.1), Vector2(-0.62, -0.86), 0.13], [Vector2(-0.16, -0.2), Vector2(-0.21, -1.14), 0.14],
	[Vector2(0.13, -0.2), Vector2(0.17, -1.18), 0.14], [Vector2(0.4, -0.1), Vector2(0.52, -1.0), 0.13],
	[Vector2(0.42, 0.4), Vector2(0.98, -0.18), 0.15],
]

static var _hands: Dictionary[float, PackedVector2Array] = {}


## A hand of light, a ball that winds up its own trail, waves of air or two
## twisted streams; each bursts where it arrives.
func palm(pen: FxPen, p: FxShot) -> void:
	var arrives := p.reach / PALM_SPEED
	var x := minf(PALM_SPEED * p.time, p.reach)
	var grown := lerpf(0.45, 1.0, FxPen.out(p.time / 0.22))
	var left := 1.0 - FxPen.part(p.time, arrives - 0.02, arrives + 0.1)
	# The hand it leaves shines for a moment.
	pen.glow(Vector2.ZERO, 26.0, p.colors[FxPalette.MAIN], 0.7 * (1.0 - FxPen.part(p.time, 0.05, 0.3)))
	if left > 0.0:
		var opacity := pen.alpha
		pen.alpha = opacity * left
		pen.glow(Vector2(x, 0), 44.0 * grown, p.colors[FxPalette.MAIN], 0.6)
		[_fly_hand, _fly_ball, _fly_waves, _fly_streams][p.get_form(4)].call(pen, p, x, grown)
		pen.home()
		pen.alpha = opacity
	if p.time > arrives:
		_burst(pen, p, p.time - arrives)


func _fly_hand(pen: FxPen, p: FxShot, x: float, grown: float) -> void:
	for index: int in 9:
		var y := (FxPen.rnd(index) - 0.5) * 40.0 * grown
		pen.streak(Vector2(x - 6.0, y), Vector2(-minf(x, 60.0) * (0.4 + 0.6 * FxPen.rnd(index + 5)), 0), 1.4, p.colors[FxPalette.LIGHT])
	var opacity := pen.alpha
	for ghost: int in [2, 1]:
		if x > ghost * 16.0:
			pen.at(Vector2(x - ghost * 16.0, 0), 0.12, Vector2(0.62, 1.0))
			pen.alpha = opacity * (0.34 - 0.1 * ghost)
			_hand(pen, 22.0 * grown, p.colors[FxPalette.MAIN], 0.0)
	pen.alpha = opacity * 0.92
	pen.at(Vector2(x, 0), 0.12, Vector2(0.62, 1.0))
	_hand(pen, 25.0 * grown, p.colors[FxPalette.DARK], 0.065)
	_hand(pen, 25.0 * grown, p.colors[FxPalette.MAIN], 0.0)
	_hand(pen, 25.0 * grown, p.colors[FxPalette.CORE], -0.08)


func _fly_ball(pen: FxPen, p: FxShot, x: float, grown: float) -> void:
	const TURNS: float = 0.09
	var left_side := PackedVector2Array()
	var right_side := PackedVector2Array()
	for step: int in 17:
		var back := step / 16.0
		var spot := Vector2(x - minf(x, 78.0) * back, sin(p.time * 16.0 - back * 78.0 * TURNS) * 9.0 * back * grown)
		var half := 9.0 * grown * (1.0 - back)
		left_side.append(spot - Vector2(0, half))
		right_side.append(spot + Vector2(0, half))
	pen.strip(left_side, right_side, Color(p.colors[FxPalette.MAIN], 0.6))
	var ball := Vector2(x, 0)
	pen.dot(ball, 15.0 * grown, p.colors[FxPalette.DARK])
	pen.dot(ball, 13.4 * grown, p.colors[FxPalette.MAIN])
	pen.dot(ball + Vector2(1.5, -1.5) * grown, 9.4 * grown, p.colors[FxPalette.LIGHT])
	pen.dot(ball + Vector2(2.5, -2.5) * grown, 5.2 * grown, p.colors[FxPalette.CORE])
	for index: int in 2:
		var from := fposmod(p.time * 2.6 + index * 0.5, 1.0)
		pen.hoop(ball, Vector2(20.0, 20.0) * grown, 1.8, p.colors[FxPalette.LIGHT], from, from + 0.26)


func _fly_waves(pen: FxPen, p: FxShot, x: float, grown: float) -> void:
	var opacity := pen.alpha
	for index: int in 4:
		var behind := index * 15.0
		if behind > x:
			break
		pen.at(Vector2(x - behind - 14.0, 0), 0.0, Vector2(0.5, 1.0))
		pen.alpha = opacity * (1.0 - 0.22 * index)
		var radius := (30.0 - 5.0 * index) * grown
		pen.crescent(radius + 0.8, -1.25, 1.25, (11.0 - 2.0 * index) * grown, 0.0, 1.0, p.colors[FxPalette.DARK])
		pen.crescent(radius, -1.2, 1.2, (9.0 - 1.8 * index) * grown, 0.0, 1.0, p.colors[FxPalette.LIGHT if index else FxPalette.CORE])
	pen.home()
	pen.alpha = opacity
	for index: int in 8:
		var y := (FxPen.rnd(index) - 0.5) * 46.0 * grown
		pen.streak(Vector2(x - 12.0 - 26.0 * FxPen.rnd(index + 3), y), Vector2(-minf(x, 44.0) * (0.4 + 0.6 * FxPen.rnd(index + 7)), 0), 1.0, p.colors[FxPalette.LIGHT])


func _fly_streams(pen: FxPen, p: FxShot, x: float, grown: float) -> void:
	var long := minf(x, 104.0)
	for strand: int in 2:
		for layer: Array in [[5.6, p.colors[FxPalette.DARK]], [4.4, p.colors[FxPalette.MAIN]], [1.9, p.colors[FxPalette.CORE]]]:
			var upper := PackedVector2Array()
			var lower := PackedVector2Array()
			for step: int in 25:
				var back := step / 24.0
				var spot := Vector2(x - long * back, sin(back * 8.0 - p.time * 15.0 + strand * PI) * 11.0 * grown * FxPen.out(back * 3.0))
				var half: float = layer[0] * grown * (1.0 - back) * minf(1.0, 0.35 + back * 6.0)
				upper.append(spot - Vector2(0, half))
				lower.append(spot + Vector2(0, half))
			pen.strip(upper, lower, layer[1])
	pen.dot(Vector2(x, 0), 6.5 * grown, p.colors[FxPalette.CORE])


# It goes on a little through whoever it met.
func _burst(pen: FxPen, p: FxShot, age: float) -> void:
	var left := 1.0 - FxPen.part(age, 0.06, 0.42)
	if left <= 0.0:
		return
	var grow := FxPen.out(age / 0.34)
	pen.glow(Vector2(p.reach, 0), 40.0, p.colors[FxPalette.MAIN], 0.65 * left)
	pen.dot(Vector2(p.reach, 0), 12.0 * (1.0 - FxPen.part(age, 0.0, 0.14)), Color.WHITE)
	pen.hoop(Vector2(p.reach + 8.0 * grow, 0), Vector2(0.5, 1.0) * (10.0 + 26.0 * grow), 3.4 * left, Color(p.colors[FxPalette.LIGHT], left))
	for index: int in 9:
		var way := Vector2.from_angle((FxPen.rnd(index) - 0.5) * 2.0)
		pen.streak(Vector2(p.reach, 0) + way * (10.0 + 34.0 * grow * (0.5 + 0.5 * FxPen.rnd(index + 6))), way * 13.0 * left, 1.6 * left, p.colors[FxPalette.LIGHT if index % 2 else FxPalette.MAIN])


## Behind whoever it falls on: the sky opens, then a hand or a pillar of
## light comes down.
func heaven_behind(pen: FxPen, p: FxShot) -> void:
	var opens := FxPen.out(p.time / 0.35) * (1.0 - FxPen.part(p.time, 1.0, 1.5))
	if opens > 0.0:
		var sky := Vector2(0, -SKY)
		pen.glow(sky, 90.0, p.colors[FxPalette.MAIN], 0.5 * opens, 0.35)
		for index: int in 3:
			var from := fposmod(p.time * (0.5 + 0.2 * index) + index * 0.37, 1.0)
			pen.hoop(sky, Vector2(74.0 - 20.0 * index, 17.0 - 4.5 * index) * opens, 2.6, Color(p.colors[FxPalette.LIGHT], opens), from, from + 0.62, true)
	var form := p.get_form(3)
	var fallen := FxPen.ease_in(FxPen.part(p.time, 0.24, FALL_SEC))
	var left := 1.0 - FxPen.part(p.time, FALL_SEC + 0.2, 1.4)
	if left <= 0.0 or p.time < 0.24:
		return
	var opacity := pen.alpha
	if form == 0:
		var at := Vector2(0, lerpf(-SKY, -52.0, fallen))
		pen.alpha = opacity * left * 0.8 * minf(1.0, fallen * 5.0)
		pen.glow(at, 84.0, p.colors[FxPalette.MAIN], 0.5)
		for index: int in 8:
			var x := (index - 3.5) * 13.0
			pen.streak(at + Vector2(x, -20.0), Vector2(0, -90.0 * (1.0 - fallen) - 6.0), 1.6, p.colors[FxPalette.LIGHT])
		# Its palm to the ground, the fingers spread upwards behind it.
		pen.at(at, -0.1, Vector2(1.0, 1.0 - 0.12 * FxPen.swell(FxPen.part(p.time, FALL_SEC, FALL_SEC + 0.2))))
		_hand(pen, 50.0, p.colors[FxPalette.DARK], 0.05)
		_hand(pen, 50.0, p.colors[FxPalette.MAIN], 0.0)
		_hand(pen, 50.0, p.colors[FxPalette.LIGHT], -0.08)
	elif form == 1:
		var foot := lerpf(-SKY, 0.0, fallen)
		var half := lerpf(7.0, 25.0, FxPen.out(FxPen.part(p.time, FALL_SEC - 0.05, FALL_SEC + 0.15))) * left
		pen.alpha = opacity * left
		for layer: Array in [[1.0, Color(p.colors[FxPalette.MAIN], 0.4)], [0.66, Color(p.colors[FxPalette.LIGHT], 0.6)], [0.3, p.colors[FxPalette.CORE]]]:
			var wide: float = half * layer[0]
			pen.fill(PackedVector2Array([Vector2(-wide * 0.8, -SKY), Vector2(wide * 0.8, -SKY), Vector2(wide, foot), Vector2(-wide, foot)]), layer[1])
	pen.home()
	pen.alpha = opacity


## Before them: blades of light that stay in the ground, and what is thrown
## up where it lands.
func heaven(pen: FxPen, p: FxShot) -> void:
	const BLADES: int = 7
	var opacity := pen.alpha
	if p.get_form(3) == 2:
		for index: int in BLADES:
			var lands := FALL_SEC + (absf(index - 3.0) * 0.07 if index != 3 else 0.0)
			var fallen := FxPen.ease_in(FxPen.part(p.time, lands - 0.34, lands))
			var left := 1.0 - FxPen.part(p.time, lands + 0.3, lands + 0.62)
			if fallen <= 0.0 or left <= 0.0:
				continue
			# The middle one is for whoever stands there.
			var foot := Vector2((index - 3) * 15.0 + 5.0 * (FxPen.rnd(index) - 0.5), 3.0 * FxPen.rnd(index + 4) - (34.0 if index == 3 else 0.0))
			var lean := 0.1 + 0.08 * (FxPen.rnd(index + 9) - 0.5)
			var tip := foot + Vector2(sin(lean), -cos(lean)) * SKY * (1.0 - fallen)
			pen.alpha = opacity * left
			pen.streak(tip - Vector2(0, 40.0), Vector2(sin(lean), -cos(lean)) * 90.0 * (1.0 - fallen), 1.6, p.colors[FxPalette.MAIN])
			_blade(pen, tip, lean, p)
		pen.home()
		pen.alpha = opacity
	var age := p.time - FALL_SEC
	if age <= 0.0:
		return
	var left := 1.0 - FxPen.part(age, 0.1, 0.6)
	if left > 0.0:
		var grow := FxPen.out(age / 0.45)
		pen.glow(Vector2(0, -4.0), 66.0, p.colors[FxPalette.MAIN], 0.6 * left, 0.4)
		pen.hoop(Vector2.ZERO, Vector2(18.0 + 52.0 * grow, 4.0 + 11.0 * grow), 4.0 * left, Color(p.colors[FxPalette.LIGHT], left), 0.0, 1.0, true)
	var earth := FxPalette.get_set(&"earth")
	var puffs := PackedVector3Array()
	for index: int in 12:
		var way := -1.0 if index % 2 else 1.0
		var far := 14.0 + 42.0 * FxPen.out(age / 0.6) * (0.5 + 0.5 * FxPen.rnd(index))
		puffs.append(Vector3(way * far, -3.0 - 13.0 * FxPen.out(age / 0.5) * FxPen.rnd(index + 5), (4.0 + 4.0 * FxPen.rnd(index + 9)) * minf(1.0, age * 18.0) * (1.0 - FxPen.part(age, 0.2, 0.75))))
	pen.heap(puffs, Color.TRANSPARENT, earth[FxPalette.MAIN], earth[FxPalette.LIGHT])


# Point down, its hilt to the sky.
static func _blade(pen: FxPen, tip: Vector2, lean: float, p: FxShot) -> void:
	pen.at(tip, lean)
	pen.fill(PackedVector2Array([Vector2.ZERO, Vector2(3.6, -9.0), Vector2(3.0, -46.0), Vector2(-3.0, -46.0), Vector2(-3.6, -9.0)]), p.colors[FxPalette.MAIN])
	pen.fill(PackedVector2Array([Vector2(0, -3.0), Vector2(1.5, -10.0), Vector2(1.2, -45.0), Vector2(-1.2, -45.0), Vector2(-1.5, -10.0)]), p.colors[FxPalette.CORE])
	pen.rect(Rect2(-7.5, -49.0, 15.0, 3.4), p.colors[FxPalette.DARK])
	pen.rect(Rect2(-1.5, -60.0, 3.0, 11.0), p.colors[FxPalette.LIGHT])
	pen.home()


# An open hand `size` from its middle to the wrist, `more` of that thicker
# all round, in the space the pen is in.
static func _hand(pen: FxPen, size: float, color: Color, more: float) -> void:
	if not _hands.has(more):
		_hands[more] = _make_hand(more)
	pen.fill(Transform2D(0.0, Vector2(size, size), 0.0, Vector2.ZERO) * _hands[more], color)


# In one piece, or light that lets see through would show where parts meet.
static func _make_hand(more: float) -> PackedVector2Array:
	const TIP_STEPS: int = 6
	var hand := PackedVector2Array([
		Vector2(-0.56, -0.2), Vector2(-0.3, -0.36), Vector2(0.3, -0.36), Vector2(0.56, -0.16),
		Vector2(0.55, 0.36), Vector2(0.36, 0.76), Vector2(-0.34, 0.76), Vector2(-0.56, 0.34),
	])
	for finger: Array in _FINGERS:
		var root: Vector2 = finger[0]
		var tip: Vector2 = finger[1]
		var half: float = finger[2]
		var side := (tip - root).normalized().orthogonal() * half
		var outline := PackedVector2Array([root - side, root + side])
		for step: int in TIP_STEPS + 1:
			outline.append(tip + side.rotated(PI * step / TIP_STEPS) * 0.8)
		if Geometry2D.is_polygon_clockwise(outline) != Geometry2D.is_polygon_clockwise(hand):
			outline.reverse()
		hand = _largest(Geometry2D.merge_polygons(hand, outline))
	return hand if is_zero_approx(more) else _largest(Geometry2D.offset_polygon(hand, more, Geometry2D.JOIN_ROUND))


static func _largest(pieces: Array[PackedVector2Array]) -> PackedVector2Array:
	var largest := PackedVector2Array()
	for piece: PackedVector2Array in pieces:
		if piece.size() > largest.size():
			largest = piece
	return largest
