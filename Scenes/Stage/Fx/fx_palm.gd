class_name FxPalm
extends RefCounted
## Paints force that leaves an open palm and flies to whoever it is meant
## for. It goes along +x, across the picture: whatever faces the target is
## seen nearly from its edge, so rings are narrow and the hand is a thing
## with a thickness, not a sign turned to us.

## Rig units a second: slower than a sword wave, so that it is seen to leave
## the hand.
const PALM_SPEED: float = 380.0
## How wide a disc that faces the target is seen.
const EDGE_ON: float = 0.36


## One of eight bodies, with the trail and the burst of its element.
func palm(pen: FxPen, p: FxShot) -> void:
	var arrives := p.reach / PALM_SPEED
	var x := minf(PALM_SPEED * p.time, p.reach)
	var grown := lerpf(0.45, 1.0, FxPen.out(p.time / 0.22))
	var left := 1.0 - FxPen.part(p.time, arrives - 0.02, arrives + 0.1)
	# The hand it leaves shines, and pushes a ring of air ahead.
	var leaving := 1.0 - FxPen.part(p.time, 0.05, 0.3)
	pen.glow(Vector2.ZERO, 26.0, p.colors[FxPalette.MAIN], 0.7 * leaving)
	pen.hoop(Vector2(4.0 + 16.0 * FxPen.out(p.time / 0.25), 0), Vector2(EDGE_ON, 1.0) * (8.0 + 18.0 * FxPen.out(p.time / 0.25)), 2.4 * leaving, Color(p.colors[FxPalette.LIGHT], leaving))
	if left > 0.0:
		var opacity := pen.alpha
		pen.alpha = opacity * left
		pen.glow(Vector2(x, 0), 44.0 * grown, p.colors[FxPalette.MAIN], 0.6)
		if p.element_id != &"":
			FxElement.trail(pen, p.element_id, Vector2(x - 4.0, 0), Vector2(-minf(x, 84.0), 0), 19.0 * grown, p.time, p.colors)
		[_fly_hand, _fly_ball, _fly_waves, _fly_streams, _fly_many, _fly_drill, _fly_dragon, _fly_beam][p.get_form(8)].call(pen, p, x, grown)
		pen.home()
		pen.alpha = opacity
	if p.time > arrives:
		_burst(pen, p, p.time - arrives)


func _fly_hand(pen: FxPen, p: FxShot, x: float, grown: float) -> void:
	_draw_wind(pen, p, x, 22.0 * grown, 9)
	var opacity := pen.alpha
	for ghost: int in [2, 1]:
		if x > ghost * 17.0:
			pen.alpha = opacity * (0.34 - 0.1 * ghost)
			FxHand.trace(pen, Vector2(x - ghost * 17.0, 0), Vector2(0.4, 0.06) * 24.0 * grown, Vector2(0.2, 1.0) * 24.0 * grown, p.colors[FxPalette.MAIN])
	pen.alpha = opacity
	_push_hand(pen, p, Vector2(x, 0), 26.0 * grown)


# The palm to the target, the fingers bent back by the push.
func _push_hand(pen: FxPen, p: FxShot, at: Vector2, size: float) -> void:
	FxHand.draw(pen, at, Vector2(0.4, 0.06) * size, Vector2(0.2, 1.0) * size, Vector2(-0.3, 0.02) * size, p.colors)


func _fly_ball(pen: FxPen, p: FxShot, x: float, grown: float) -> void:
	const TURNS: float = 0.09
	var upper := PackedVector2Array()
	var lower := PackedVector2Array()
	for step: int in 17:
		var back := step / 16.0
		var spot := Vector2(x - minf(x, 78.0) * back, sin(p.time * 16.0 - back * 78.0 * TURNS) * 9.0 * back * grown)
		var half := 9.0 * grown * (1.0 - back)
		upper.append(spot - Vector2(0, half))
		lower.append(spot + Vector2(0, half))
	pen.strip(upper, lower, Color(p.colors[FxPalette.MAIN], 0.6))
	var ball := Vector2(x, 0)
	_draw_ball(pen, p, ball, 15.0 * grown)
	# Two rings that turn round it in space, each half behind the ball.
	for index: int in 2:
		var from := fposmod(p.time * 2.6 + index * 0.5, 1.0)
		pen.at(ball, 0.5 - index * 1.0)
		pen.hoop(Vector2.ZERO, Vector2(23.0, 7.0) * grown, 1.8, p.colors[FxPalette.LIGHT], from * 0.2, 0.5, true)
	pen.home()


func _draw_ball(pen: FxPen, p: FxShot, ball: Vector2, radius: float) -> void:
	pen.dot(ball, radius, p.colors[FxPalette.DARK])
	pen.dot(ball, 0.9 * radius, p.colors[FxPalette.MAIN])
	pen.dot(ball + Vector2(0.1, -0.1) * radius, 0.63 * radius, p.colors[FxPalette.LIGHT])
	pen.dot(ball + Vector2(0.17, -0.17) * radius, 0.35 * radius, p.colors[FxPalette.CORE])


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
	_draw_wind(pen, p, x - 12.0, 23.0 * grown, 8)


# Two strands wound round one line; the one in front hides the other.
func _fly_streams(pen: FxPen, p: FxShot, x: float, grown: float) -> void:
	const STEPS: int = 26
	var long := minf(x, 104.0)
	for is_front: bool in [false, true]:
		for strand: int in 2:
			for step: int in STEPS:
				var ends: Array[Vector3] = []
				for back: float in [step / float(STEPS), (step + 1.15) / STEPS]:
					var turn := back * 9.0 - p.time * 15.0 + strand * PI
					var away := 11.0 * grown * FxPen.out(back * 3.0)
					ends.append(Vector3(x - long * back, sin(turn) * away, (4.4 + 1.6 * cos(turn)) * grown * maxf(1.0 - back, 0.0) * minf(1.0, 0.35 + back * 6.0)))
				if (cos(step / float(STEPS) * 9.0 - p.time * 15.0 + strand * PI) > 0.0) != is_front:
					continue
				for layer: Array in [[1.25, p.colors[FxPalette.DARK]], [1.0, p.colors[FxPalette.MAIN if is_front else FxPalette.DARK]], [0.42, p.colors[FxPalette.CORE if is_front else FxPalette.LIGHT]]]:
					var part: float = layer[0]
					pen.fill(PackedVector2Array([
						Vector2(ends[0].x, ends[0].y - ends[0].z * part), Vector2(ends[1].x, ends[1].y - ends[1].z * part),
						Vector2(ends[1].x, ends[1].y + ends[1].z * part), Vector2(ends[0].x, ends[0].y + ends[0].z * part),
					]), layer[1])
	pen.dot(Vector2(x, 0), 6.5 * grown, p.colors[FxPalette.CORE])


# One after the other, above and below, the farther ones smaller.
func _fly_many(pen: FxPen, p: FxShot, x: float, grown: float) -> void:
	_draw_wind(pen, p, x, 30.0 * grown, 10)
	for hand: Vector3 in [Vector3(-34, -17, 0.5), Vector3(-26, 15, 0.56), Vector3(-15, -8, 0.68), Vector3(-7, 10, 0.78), Vector3(0, 0, 1.0)]:
		if x + hand.x > 0.0:
			_push_hand(pen, p, Vector2(x + hand.x, hand.y * grown), 19.0 * hand.z * grown)


# A point ahead, its thread turning.
func _fly_drill(pen: FxPen, p: FxShot, x: float, grown: float) -> void:
	var long := minf(x, 70.0)
	var wide := 21.0 * grown
	var root := Vector2(x - long, 0)
	var curve := func(s: float) -> float: return wide * pow(1.0 - s, 0.75)
	for layer: Array in [[1.08, p.colors[FxPalette.DARK]], [0.98, p.colors[FxPalette.MAIN]]]:
		var upper := PackedVector2Array()
		var lower := PackedVector2Array()
		for step: int in 13:
			var s := step / 12.0
			var half: float = curve.call(s) * float(layer[0])
			upper.append(root + Vector2(long * s, -half))
			lower.append(root + Vector2(long * s, half))
		pen.strip(upper, lower, Color(layer[1], 0.75))
	for index: int in 6:
		var s := fposmod(index / 6.0 + p.time * 2.4, 1.0)
		var half: float = curve.call(s)
		pen.at(root + Vector2(long * s, 0), -0.22)
		pen.hoop(Vector2.ZERO, Vector2(EDGE_ON, 1.0) * half, 3.2 * (1.0 - 0.6 * s), p.colors[FxPalette.CORE if index % 2 else FxPalette.LIGHT], -0.25, 0.25)
	pen.at(root)
	pen.hoop(Vector2.ZERO, Vector2(EDGE_ON, 1.0) * wide, 2.2, p.colors[FxPalette.LIGHT])
	pen.home()
	pen.streak(Vector2(x - 26.0, 0), Vector2(34.0, 0), 3.0 * grown, p.colors[FxPalette.CORE])


# A serpent of light, its jaws open.
func _fly_dragon(pen: FxPen, p: FxShot, x: float, grown: float) -> void:
	const STEPS: int = 30
	var long := minf(x, 118.0)
	var spine := PackedVector2Array()
	for step: int in STEPS + 1:
		var back := float(step) / STEPS
		spine.append(Vector2(x - 12.0 - long * back, sin(back * 9.5 - p.time * 13.0) * 13.0 * grown * minf(1.0, back * 2.4)))
	for index: int in range(1, STEPS, 2):
		var back := float(index) / STEPS
		var way := (spine[index] - spine[index - 1]).normalized()
		pen.streak(spine[index] + Vector2(0, -6.0 * grown * (1.0 - back)), (way + Vector2(0, -0.9)) * 9.0 * grown * (1.0 - 0.7 * back), 1.9 * grown, p.colors[FxPalette.LIGHT])
	for layer: Array in [[1.2, p.colors[FxPalette.EDGE]], [1.0, p.colors[FxPalette.DARK]], [0.78, p.colors[FxPalette.MAIN]], [0.3, p.colors[FxPalette.LIGHT]]]:
		var widths := PackedFloat32Array()
		var others := PackedFloat32Array()
		for step: int in STEPS + 1:
			var half := 8.6 * grown * float(layer[0]) * pow(1.0 - float(step) / STEPS, 0.6)
			widths.append(half)
			others.append(-half)
		pen.strip(ShapeCanvas.offset(spine, widths), ShapeCanvas.offset(spine, others), layer[1])
	pen.at(spine[0], 0.12 * sin(p.time * 13.0), Vector2.ONE * grown)
	for whisker: int in 2:
		pen.streak(Vector2(12, -2.0 + 5.0 * whisker), Vector2(-30.0, (-13.0 if whisker == 0 else 13.0) + 4.0 * sin(p.time * 17.0 + whisker)), 1.1, p.colors[FxPalette.LIGHT])
	for horn: int in 2:
		pen.streak(Vector2(-3.0 - 5.0 * horn, -7.0), Vector2(-17.0, -10.0 + 3.0 * horn), 2.0, p.colors[FxPalette.CORE])
	var upper_jaw := PackedVector2Array([Vector2(-9, 2), Vector2(-9, -7), Vector2(-2, -11), Vector2(6, -9), Vector2(10, -11), Vector2(17, -9), Vector2(23, -5), Vector2(21, -2), Vector2(8, -1)])
	var lower_jaw := PackedVector2Array([Vector2(-9, 0), Vector2(6, 2), Vector2(18, 7), Vector2(17, 11), Vector2(6, 10), Vector2(-6, 8)])
	pen.inked(lower_jaw, p.colors[FxPalette.MAIN], 1.6, p.colors[FxPalette.EDGE])
	pen.inked(upper_jaw, p.colors[FxPalette.MAIN], 1.6, p.colors[FxPalette.EDGE])
	for tooth: int in 3:
		pen.fill(PackedVector2Array([Vector2(11 + 4 * tooth, -2.0), Vector2(14 + 4 * tooth, -2.4), Vector2(12.5 + 4 * tooth, 2.2)]), Color.WHITE)
	pen.dot(Vector2(3.5, -6.0), 1.9, Color.WHITE)
	pen.home()


# It holds on to the hand all the way; rings run along it.
func _fly_beam(pen: FxPen, p: FxShot, x: float, grown: float) -> void:
	for layer: Array in [[11.0, Color(p.colors[FxPalette.DARK], 0.55)], [8.0, p.colors[FxPalette.MAIN]], [4.6, p.colors[FxPalette.LIGHT]], [2.0, Color.WHITE]]:
		var upper := PackedVector2Array()
		var lower := PackedVector2Array()
		for step: int in 21:
			var s := step / 20.0
			var half: float = layer[0] * grown * minf(1.0, 0.3 + s * 4.0) * (1.0 + 0.1 * sin(s * 26.0 - p.time * 40.0))
			upper.append(Vector2(x * s, -half))
			lower.append(Vector2(x * s, half))
		pen.strip(upper, lower, layer[1])
	for index: int in 4:
		var s := fposmod(index / 4.0 + p.time * 2.2, 1.0)
		pen.hoop(Vector2(x * s, 0), Vector2(EDGE_ON, 1.0) * (13.0 + 5.0 * s) * grown, 2.4, p.colors[FxPalette.LIGHT], -0.25, 0.25)
	_draw_ball(pen, p, Vector2(x, 0), 13.0 * grown)


# Lines the air leaves behind it.
func _draw_wind(pen: FxPen, p: FxShot, x: float, half: float, count: int) -> void:
	if x <= 0.0:
		return
	for index: int in count:
		var y := (FxPen.rnd(index) - 0.5) * half * 2.0
		pen.streak(Vector2(x - 6.0 - 20.0 * FxPen.rnd(index + 3), y), Vector2(-minf(x, 60.0) * (0.4 + 0.6 * FxPen.rnd(index + 5)), 0), 1.2, p.colors[FxPalette.LIGHT])


# A ring that faces the way it came, splinters out of its rim, and the rest
# goes on through whoever it met.
func _burst(pen: FxPen, p: FxShot, age: float) -> void:
	var at := Vector2(p.reach, 0)
	if p.element_id != &"":
		FxElement.burst(pen, p.element_id, at, 32.0, age, p.ground, Vector2(0.9, 0), p.colors)
	var left := 1.0 - FxPen.part(age, 0.06, 0.42)
	if left <= 0.0:
		return
	var grow := FxPen.out(age / 0.34)
	pen.glow(at, 40.0, p.colors[FxPalette.MAIN], 0.65 * left)
	pen.at(at)
	pen.dot(Vector2.ZERO, 12.0 * (1.0 - FxPen.part(age, 0.0, 0.14)), Color.WHITE)
	for index: int in 2:
		pen.hoop(Vector2((6.0 + 18.0 * index) * grow, 0), Vector2(EDGE_ON, 1.0) * (10.0 + (28.0 - 11.0 * index) * grow), 3.4 * left, Color(p.colors[FxPalette.LIGHT], left))
	for index: int in 11:
		# Out of a rim seen in perspective, and on.
		var rim := Vector2.from_angle(index * TAU / 11.0 + FxPen.rnd(index)) * Vector2(EDGE_ON, 1.0)
		var way := (rim + Vector2(0.75, 0)).normalized()
		pen.streak(rim * (10.0 + 26.0 * grow) + Vector2(14.0 * grow, 0), way * 17.0 * left * (0.6 + 0.6 * FxPen.rnd(index + 6)), 1.7 * left, p.colors[FxPalette.LIGHT if index % 2 else FxPalette.MAIN])
	pen.home()
