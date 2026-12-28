class_name PropInstruments
extends RefCounted
## Paints the lutes of the prop store: round ones with a long neck, standing
## on two short legs of bamboo, and one wrapped in cloth for the road.

const _WOOD := Color("a8683a")
const _FACE := Color("e0b67c")
const _NECK := Color("5b3524")
const _BONE := Color("f4ead2")
const _STRING := Color("fbf3dd")
const _BAMBOO := Color("b79a5c")
const _CLOTH := Color("6d7a8c")


static func paint_lute(brush: SideBrush, look: PropLook) -> void:
	_paint_stand(brush, look, 15.0)
	_paint_round_lute(brush, look, look.get_color(_WOOD), 15.0, 64.0)


## Deeper in its body, with a rose and more strings.
static func paint_big_lute(brush: SideBrush, look: PropLook) -> void:
	_paint_stand(brush, look, 18.0)
	var wood := look.get_color(_WOOD.darkened(0.12))
	var outline := PackedVector2Array([Vector2(0, 0), Vector2(12, -2), Vector2(18.5, -14), Vector2(15, -28), Vector2(7, -41), Vector2(3, -50), Vector2(-3, -50), Vector2(-7, -41), Vector2(-15, -28), Vector2(-18.5, -14), Vector2(-12, -2)])
	_paint_neck(brush, -44.0, -80.0, 2.8, 5)
	brush.draw(SideBrush.blob(outline), wood)
	if look.is_turned_away:
		_paint_back(brush, SideBrush.blob(outline), wood, 18.0, -50.0)
		return
	var face := SideBrush.blob(Transform2D(0.0, Vector2(0.86, 0.9), 0.0, Vector2(0.6, -2.0)) * outline)
	brush.fill(face, _FACE)
	brush.shade_edge(face, _FACE.darkened(0.12))
	_paint_grain(brush, face, 18.0, -2.0, -46.0)
	brush.trim(_ring(Vector2(0, -25), 4.6), wood.darkened(0.25), 0.9)
	brush.fill(SideBrush.dot(Vector2(0, -25), 3.4), _NECK.darkened(0.3))
	for petal: int in 6:
		brush.trim(PackedVector2Array([Vector2(0, -25), Vector2(0, -25) + Vector2.from_angle(TAU * petal / 6.0) * 3.2]), _FACE, 0.5)
	_paint_strings(brush, Vector2(0, -9), -76.0, 4, 1.5)


## Only its shape shows: the cloth is knotted at the neck and tied round the
## body, so it can hang from a shoulder.
static func paint_wrapped_lute(brush: SideBrush, look: PropLook) -> void:
	var cloth := look.get_color(_CLOTH)
	var dark := cloth.darkened(0.22)
	var shape := SideBrush.blob(PackedVector2Array([Vector2(-1, 0), Vector2(11, -2), Vector2(17, -13), Vector2(15, -26), Vector2(7, -35), Vector2(5.4, -48), Vector2(6, -62), Vector2(1, -66), Vector2(-5, -63), Vector2(-5, -48), Vector2(-7, -35), Vector2(-15, -26), Vector2(-17, -13), Vector2(-12, -2)]))
	# The ends of the knot stick out behind it.
	for ear: PackedVector2Array in [PackedVector2Array([Vector2(1, -36), Vector2(13, -44), Vector2(17, -39), Vector2(9, -35)]), PackedVector2Array([Vector2(-1, -36), Vector2(-11, -45), Vector2(-16, -41), Vector2(-9, -34)])]:
		brush.draw(SideBrush.blob(ear), cloth.lightened(0.05))
	brush.draw(shape, cloth)
	brush.shade_edge(shape, dark)
	for fold: Array in [[Vector2(-10, -6), Vector2(-5, -18), Vector2(-2, -33)], [Vector2(9, -5), Vector2(6, -18), Vector2(2, -33)], [Vector2(0, -3), Vector2(1, -14), Vector2(0, -30)], [Vector2(2, -39), Vector2(2.4, -50), Vector2(1, -61)], [Vector2(-2, -39), Vector2(-2, -48), Vector2(-3, -56)]]:
		brush.trim(ShapeCanvas.smooth(PackedVector2Array(fold), 5), dark, 0.9)
	# A patch and its stitches: it has been on the road for long.
	var patch := PackedVector2Array([Vector2(-11, -21), Vector2(-3, -22.4), Vector2(-2, -13.6), Vector2(-10, -12.6)])
	brush.fill(patch, cloth.lerp(Color("a4906a"), 0.55))
	for index: int in patch.size():
		var from := patch[index]
		var to := patch[(index + 1) % patch.size()]
		for stitch: int in 4:
			brush.trim(PackedVector2Array([from.lerp(to, (stitch + 0.2) / 4.0), from.lerp(to, (stitch + 0.7) / 4.0)]), cloth.lightened(0.45), 0.6)
	brush.draw(SideBrush.blob(PackedVector2Array([Vector2(-7, -33), Vector2(7, -33.4), Vector2(7, -38), Vector2(-7, -37.6)])), cloth.lightened(0.1), 2.2)
	brush.draw(SideBrush.ellipse(Vector2(0.6, -35.6), Vector2(3.6, 3.2)), cloth.lightened(0.16), 2.2)


static func _paint_round_lute(brush: SideBrush, look: PropLook, wood: Color, radius: float, tall: float) -> void:
	var middle := Vector2(0, -radius)
	_paint_neck(brush, -radius * 1.7, -tall, 2.3, 7)
	var rim := SideBrush.dot(middle, radius, 40)
	brush.draw(rim, wood)
	if look.is_turned_away:
		_paint_back(brush, rim, wood, radius, -radius * 2.0)
		return
	brush.shade_edge(rim, wood.darkened(0.25))
	var face := SideBrush.dot(middle, radius - 2.0, 40)
	brush.fill(face, _FACE)
	brush.shade_edge(face, _FACE.darkened(0.12))
	_paint_grain(brush, face, radius, 0.0, -radius * 2.0)
	brush.trim(_ring(middle, radius - 2.0), wood.darkened(0.3), 0.6)
	brush.trim(_ring(middle + Vector2(0, -radius * 0.36), 3.3), wood.darkened(0.2), 0.8)
	_paint_strings(brush, middle + Vector2(0, radius * 0.42), -tall + 5.0, 2, 1.5)


# Seen from its back: the boards the body is glued of.
static func _paint_back(brush: SideBrush, outline: PackedVector2Array, wood: Color, half: float, high: float) -> void:
	brush.shade_edge(outline, wood.darkened(0.25))
	brush.canvas.push_clip(outline)
	for board: int in 5:
		var x := (board - 2) * half * 0.42
		brush.trim(ShapeCanvas.smooth(PackedVector2Array([Vector2(x * 0.4, 0), Vector2(x, high * 0.4), Vector2(x * 0.3, high)]), 6), wood.darkened(0.3), 0.6)
	brush.canvas.pop_clip(1)


# Frets of bone up the neck, a bent head and pegs to both sides.
static func _paint_neck(brush: SideBrush, low: float, high: float, half: float, frets: int) -> void:
	for peg: int in 4:
		var side := -1.0 if peg % 2 == 0 else 1.0
		var at := Vector2(0, high + 3.0 + peg * 2.6)
		brush.draw(SideBrush.limb(at, at + Vector2(side * 7.6, -1.6), 0.8, 1.3), _NECK.lightened(0.16), 1.8)
	brush.add(PackedVector2Array([Vector2(-half, low), Vector2(half, low), Vector2(half * 0.86, high + 2.0), Vector2(half * 1.3, high - 1.6), Vector2(0, high - 3.4), Vector2(-half * 1.3, high - 1.6), Vector2(-half * 0.86, high + 2.0)]), _NECK)
	brush.shade_line(PackedVector2Array([Vector2(-half, low), Vector2(-half, high)]), 1.6, _NECK.darkened(0.3))
	brush.flush(2.4)
	var from := high + 14.0
	for fret: int in frets:
		var y := lerpf(from, low - 0.5, float(fret) / maxi(frets - 1, 1))
		brush.trim(PackedVector2Array([Vector2(-half * 0.95, y), Vector2(half * 0.95, y)]), _BONE, 1.0)


static func _paint_strings(brush: SideBrush, bridge: Vector2, high: float, count: int, half: float) -> void:
	brush.draw(PackedVector2Array([bridge + Vector2(-half * 2.6, 1.1), bridge + Vector2(-half * 2.0, -1.1), bridge + Vector2(half * 2.0, -1.1), bridge + Vector2(half * 2.6, 1.1)]), _NECK, 1.0)
	for index: int in count:
		var part := (float(index) / (count - 1) - 0.5) * 2.0
		brush.trim(PackedVector2Array([bridge + Vector2(part * half * 1.4, 0), Vector2(part * half * 0.7, high)]), _STRING, 0.4)


static func _paint_grain(brush: SideBrush, face: PackedVector2Array, half: float, low: float, high: float) -> void:
	brush.canvas.push_clip(face)
	for index: int in 7:
		var x := (index - 3) * half * 0.28
		brush.trim(ShapeCanvas.smooth(PackedVector2Array([Vector2(x, low), Vector2(x + 0.9, (low + high) * 0.4), Vector2(x - 0.5, high)]), 5), Color(_FACE.darkened(0.25), 0.4), 0.35)
	brush.canvas.pop_clip(1)


static func _paint_stand(brush: SideBrush, look: PropLook, half: float) -> void:
	if look.is_held:
		return
	for side: float in [-1.0, 1.0]:
		brush.draw(SideBrush.limb(Vector2(side * half * 0.86, 0.8), Vector2(-side * half * 0.3, -half * 2.3), 0.9, 0.8), _BAMBOO, 2.0)


static func _ring(center: Vector2, radius: float) -> PackedVector2Array:
	var points := SideBrush.dot(center, radius, 36)
	points.append(points[0])
	return points
