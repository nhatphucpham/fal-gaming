class_name PropHousewares
extends RefCounted
## Paints the small things of the prop store that belong to a house, a stall
## or a traveller: mat, vase, lamp, bowl, herbs and money.

const _STRAW := Color("d9bd7c")
const _BORDER := Color("a8412f")
const _GLASS := Color("2f7fc4")
const _GILT := Color("e2b758")
const _BRASS := Color("b98236")
const _CLAY := Color("9a5a3a")
const _CHINA := Color("e9efe6")
const _LEAF := Color("56803f")
const _MOXA := Color("8f9a72")
const _HEMP := Color("c9a869")
const _COPPER := Color("b7793a")


## Woven of dyed straw, seen as it lies.
static func paint_mat(brush: SideBrush, look: PropLook) -> void:
	if look.is_held:
		_paint_rolled_mat(brush, look)
		return
	const HALF := Vector2(52, 32)
	const STRANDS: int = 34
	var straw := look.get_color(_STRAW)
	brush.draw(look.lay(_box(HALF)), _BORDER, 2.0)
	brush.fill(look.lay(_box(HALF - Vector2(3.0, 3.6))), straw)
	for index: int in STRANDS:
		var x := lerpf(-HALF.x + 3.0, HALF.x - 3.0, (index + 0.5) / STRANDS)
		brush.trim(look.lay(PackedVector2Array([Vector2(x, -HALF.y + 3.6), Vector2(x, HALF.y - 3.6)])), straw.darkened(0.14 if index % 2 == 0 else 0.05), 0.7)
	for band: float in [-0.62, 0.62]:
		var y := band * HALF.y
		brush.fill(look.lay(PackedVector2Array([Vector2(-HALF.x + 3, y - 2.4), Vector2(HALF.x - 3, y - 2.4), Vector2(HALF.x - 3, y + 2.4), Vector2(-HALF.x + 3, y + 2.4)])), Color(_BORDER, 0.55))
	for index: int in 5:
		var x := (index - 2) * 18.0
		brush.fill(look.lay(PackedVector2Array([Vector2(x - 5, 0), Vector2(x, -6), Vector2(x + 5, 0), Vector2(x, 6)])), Color(_BORDER, 0.5))


# Tied with hemp in two places. The end that points to us shows how it is
# rolled.
static func _paint_rolled_mat(brush: SideBrush, look: PropLook) -> void:
	const HALF: float = 32.0
	const RADIUS: float = 6.0
	var straw := look.get_color(_STRAW)
	var seen := sqrt(maxf(1.0 - look.end * look.end, 0.0))
	var half := HALF * seen
	var bulge := RADIUS * absf(look.end)
	var near := signf(look.end) if look.end != 0.0 else 1.0
	var body := get_roll(half, bulge, RADIUS)
	brush.draw(body, straw, 2.4)
	brush.canvas.push_clip(body)
	for index: int in 7:
		var y := lerpf(-RADIUS, RADIUS, (index + 0.5) / 7.0)
		brush.trim(PackedVector2Array([Vector2(-half - 6, y), Vector2(half + 6, y)]), straw.darkened(0.12), 0.4)
	brush.fill(PackedVector2Array([Vector2(-half - 7, RADIUS * 0.35), Vector2(half + 7, RADIUS * 0.35), Vector2(half + 7, 7), Vector2(-half - 7, 7)]), Color(straw.darkened(0.35), 0.45))
	for band: Array in [[0.93, 3.4, Color(_BORDER, 0.9)], [-0.93, 3.4, Color(_BORDER, 0.9)], [0.45, 1.3, _HEMP.darkened(0.35)], [-0.45, 1.3, _HEMP.darkened(0.35)]]:
		var line := PackedVector2Array()
		for step: int in 9:
			var angle := -PI / 2.0 + PI * step / 8.0
			line.append(Vector2(half * float(band[0]) + cos(angle) * bulge * near, sin(angle) * RADIUS))
		brush.trim(line, band[2], float(band[1]) * maxf(seen, 0.3))
	brush.canvas.pop_clip(1)
	if bulge < 1.0:
		return
	var disc := SideBrush.ellipse(Vector2(half * near, 0), Vector2(bulge, RADIUS), 0.0, 24)
	brush.draw(disc, _BORDER.lerp(straw, 0.35), 1.6)
	var curl := PackedVector2Array()
	for step: int in 40:
		var way := step / 39.0
		curl.append(Vector2(half * near, 0) + Vector2.from_angle(way * TAU * 2.6) * Vector2(bulge, RADIUS) * (0.12 + 0.8 * way))
	brush.trim(curl, straw.darkened(0.45), 0.6)


## Blue glass, so what is behind shows a little; its foot and mouth are gilt.
static func paint_vase(brush: SideBrush, look: PropLook) -> void:
	var glass := look.get_color(_GLASS)
	if look.tilt > 0.0:
		_paint_vase_from_above(brush, look, glass)
		return
	var shape := SideBrush.blob(PackedVector2Array([Vector2(-4, -1), Vector2(4, -1), Vector2(7.6, -9), Vector2(6.4, -16), Vector2(2.7, -21.6), Vector2(4.2, -28), Vector2(-4.2, -28), Vector2(-2.7, -21.6), Vector2(-6.4, -16), Vector2(-7.6, -9)]))
	brush.ink(shape, 2.6)
	brush.canvas.fill_gradient(shape, Vector2(0, -28), Vector2(0, -1), [0.0, 0.55, 1.0], [Color(glass.lightened(0.35), 0.86), Color(glass, 0.92), Color(glass.darkened(0.3), 0.96)])
	brush.canvas.push_clip(shape)
	brush.fill(SideBrush.ellipse(Vector2(-4.6, -11), Vector2(2.2, 7.0), 0.12), Color(glass.darkened(0.35), 0.45))
	brush.fill(SideBrush.ellipse(Vector2(3.6, -13), Vector2(1.3, 4.6), -0.2), Color(1, 1, 1, 0.72))
	brush.fill(SideBrush.dot(Vector2(4.2, -6.4), 0.9), Color(1, 1, 1, 0.6))
	brush.trim(ShapeCanvas.smooth(PackedVector2Array([Vector2(-7.4, -15.2), Vector2(0, -13.6), Vector2(7.4, -15.2)]), 5), _GILT, 0.8)
	brush.trim(ShapeCanvas.smooth(PackedVector2Array([Vector2(-8, -7.6), Vector2(-4, -5.0), Vector2(0, -7.0), Vector2(4, -5.0), Vector2(8, -7.6)]), 5), Color(_GILT, 0.8), 0.6)
	brush.canvas.pop_clip(1)
	brush.draw(SideBrush.limb(Vector2(-3.6, -0.6), Vector2(3.6, -0.6), 0.9, 0.9), _GILT, 1.6)
	brush.draw(SideBrush.limb(Vector2(-4.2, -28.2), Vector2(4.2, -28.2), 0.8, 0.8), _GILT, 1.6)


static func _paint_vase_from_above(brush: SideBrush, look: PropLook, glass: Color) -> void:
	var flat := look.get_flat()
	_paint_round(brush, look, PackedVector2Array([Vector2(4, -0.6), Vector2(6.4, -5), Vector2(7.6, -9), Vector2(7.4, -13), Vector2(6.2, -16.4), Vector2(3.8, -19.4), Vector2(2.7, -21.6), Vector2(3.0, -25), Vector2(4.2, -28)]), glass)
	brush.trim(_get_near_rim(look, 7.4, -13.0), _GILT, 0.8)
	brush.fill(SideBrush.ellipse(Vector2(4.4, -11.0 * flat), Vector2(1.1, 3.4), -0.2), Color(1, 1, 1, 0.65))
	brush.fill(SideBrush.ellipse(Vector2(-3.0, -19.6 * flat), Vector2(0.7, 1.6), 0.3), Color(1, 1, 1, 0.4))
	var mouth := Vector2(0, -28.2 * flat)
	brush.draw(SideBrush.ellipse(mouth, Vector2(4.8, 4.8 * look.tilt)), _GILT, 1.6)
	brush.fill(SideBrush.ellipse(mouth, Vector2(3.4, 3.4 * look.tilt)), glass.darkened(0.6))


# Something turned on a wheel, looked down on: `rings` are half its width and
# where, from its foot up.
static func _paint_round(brush: SideBrush, look: PropLook, rings: PackedVector2Array, tint: Color) -> void:
	var flat := look.get_flat()
	var lower := PackedVector2Array()
	for ring: Vector2 in rings:
		var upper := SideBrush.ellipse(Vector2(0, ring.y * flat), Vector2(ring.x, ring.x * look.tilt))
		if not lower.is_empty():
			brush.add(Geometry2D.convex_hull(lower + upper), tint)
		lower = upper
	brush.flush(2.2)


# The half of a level ring that is nearer to us.
static func _get_near_rim(look: PropLook, half: float, high: float) -> PackedVector2Array:
	var line := PackedVector2Array()
	for step: int in 13:
		line.append(Vector2(0, high * look.get_flat()) + Vector2.from_angle(PI * step / 12.0) * Vector2(half, half * look.tilt))
	return line


## What is left of the vase.
static func paint_shards(brush: SideBrush, look: PropLook) -> void:
	if look.is_held:
		_paint_gathered_shards(brush, look)
		return
	const COUNT: int = 17
	var glass := look.get_color(_GLASS)
	var dice := RandomNumberGenerator.new()
	dice.seed = 5
	for index: int in COUNT:
		var at := look.lay(PackedVector2Array([Vector2.from_angle(dice.randf() * TAU) * Vector2(20, 15) * sqrt(dice.randf_range(0.1, 1.0))]))[0]
		var half := dice.randf_range(1.4, 3.6)
		var turn := dice.randf() * TAU
		var shard := PackedVector2Array()
		for corner: float in [0.0, 2.2, 3.7]:
			shard.append(at + Vector2.from_angle(turn + corner) * Vector2(half, half * maxf(look.lying, 0.42)) * dice.randf_range(0.8, 1.3))
		brush.draw(shard, glass.lerp(Color.WHITE, dice.randf_range(0.0, 0.4)), 1.4)
		brush.trim(PackedVector2Array([shard[0], shard[1]]), Color(1, 1, 1, 0.8), 0.4)
	# The foot stayed whole.
	var foot := PackedVector2Array([Vector2(-6.4, -1), Vector2(-7.6, -7), Vector2(-4.4, -5.2), Vector2(-2.4, -9.4), Vector2(0.6, -5.4), Vector2(3.4, -7.8), Vector2(5.6, -1)])
	brush.draw(foot, glass, 2.2)
	brush.fill(PackedVector2Array([Vector2(2.2, -2.2), Vector2(2.8, -6.4), Vector2(4.4, -2.2)]), Color(1, 1, 1, 0.6))
	brush.draw(SideBrush.limb(Vector2(-5.6, -0.6), Vector2(5.0, -0.6), 0.9, 0.9), _GILT, 1.5)


# The few that were picked up, heaped in two hands.
static func _paint_gathered_shards(brush: SideBrush, look: PropLook) -> void:
	var glass := look.get_color(_GLASS)
	for shard: Array in [
		[Vector2(-5.6, -1.2), Vector2(-1.6, -6.0), Vector2(-0.6, -0.6), 0.1], [Vector2(0.4, -0.8), Vector2(4.8, -5.4), Vector2(5.6, -0.6), 0.25],
		[Vector2(-2.6, -0.8), Vector2(1.6, -8.4), Vector2(3.0, -1.4), 0.0], [Vector2(-4.4, 0.6), Vector2(-3.2, -3.4), Vector2(0.8, 0.4), 0.35], [Vector2(0.4, 0.6), Vector2(3.2, -3.6), Vector2(4.6, 0.6), 0.12],
	]:
		var points := Transform2D(0.0, Vector2(1.0, maxf(look.get_flat(), 0.6)), 0.0, Vector2.ZERO) * PackedVector2Array([shard[0], shard[1], shard[2]])
		brush.draw(points, Color(glass.lightened(shard[3]), 0.94), 1.7)
		brush.trim(PackedVector2Array([points[0].lerp(points[1], 0.15), points[0].lerp(points[1], 0.85)]), Color(1, 1, 1, 0.85), 0.5)
	if look.tilt <= 0.0:
		brush.trim(PackedVector2Array([Vector2(-2.0, -3.4), Vector2(1.9, -3.8)]), _GILT, 0.8)


## A brass lamp for peanut oil: a dish on a foot, a hood of wire and a ring to
## carry it by.
static func paint_lamp(brush: SideBrush, look: PropLook) -> void:
	var brass := look.get_color(_BRASS)
	if look.tilt > 0.0:
		_paint_lamp_from_above(brush, look, brass)
		return
	var handle := ShapeCanvas.smooth(PackedVector2Array([Vector2(-6.4, -8), Vector2(-7.4, -17), Vector2(-3.4, -24), Vector2(0, -25.6), Vector2(3.4, -24), Vector2(7.4, -17), Vector2(6.4, -8)]), 6)
	brush.line(handle, SideBrush.INK, 2.4)
	brush.trim(handle, brass.lightened(0.2), 1.1)
	brush.add(PackedVector2Array([Vector2(-5.4, 0), Vector2(5.4, 0), Vector2(3.0, -2.4), Vector2(-3.0, -2.4)]), brass.darkened(0.15))
	brush.add(PackedVector2Array([Vector2(-1.5, -2), Vector2(1.5, -2), Vector2(1.7, -6), Vector2(-1.7, -6)]), brass)
	brush.add(SideBrush.blob(PackedVector2Array([Vector2(-7.4, -9), Vector2(-5.0, -5.4), Vector2(0, -4.6), Vector2(5.0, -5.4), Vector2(7.4, -9)])), brass)
	brush.shade_area(PackedVector2Array([Vector2(-8, -9), Vector2(-2, -7), Vector2(2, -4), Vector2(-8, -4)]), brass.darkened(0.3))
	brush.flush(2.2)
	brush.trim(PackedVector2Array([Vector2(-6.8, -8.6), Vector2(6.8, -8.6)]), Color("ffdf8f"), 0.9)
	brush.trim(PackedVector2Array([Vector2(0, -8.4), Vector2(0.2, -11)]), Color("4a3524"), 1.0)
	_paint_flame(brush, look, Vector2(0.2, -10.6))


static func _paint_lamp_from_above(brush: SideBrush, look: PropLook, brass: Color) -> void:
	var flat := look.get_flat()
	_paint_round(brush, look, PackedVector2Array([Vector2(5.4, 0), Vector2(3.0, -2.4), Vector2(1.6, -3), Vector2(1.7, -5), Vector2(5.0, -6), Vector2(7.4, -9)]), brass.darkened(0.12))
	var dish := Vector2(0, -9.0 * flat)
	brush.draw(SideBrush.ellipse(dish, Vector2(7.4, 7.4 * look.tilt)), brass.lightened(0.12), 1.6)
	brush.fill(SideBrush.ellipse(dish, Vector2(6.0, 6.0 * look.tilt)), brass.darkened(0.35))
	brush.fill(SideBrush.ellipse(dish + Vector2(-1.4, -1.2 * look.tilt), Vector2(2.6, 1.6 * look.tilt)), Color(Color("ffdf8f"), 0.5))
	_paint_flame(brush, look, Vector2(0.2, -10.4 * flat))
	var handle := Transform2D(0.0, Vector2(1.0, flat), 0.0, Vector2.ZERO) * ShapeCanvas.smooth(PackedVector2Array([Vector2(-6.4, -8), Vector2(-7.4, -17), Vector2(-3.4, -24), Vector2(0, -25.6), Vector2(3.4, -24), Vector2(7.4, -17), Vector2(6.4, -8)]), 6)
	brush.line(handle, SideBrush.INK, 2.4)
	brush.trim(handle, brass.lightened(0.2), 1.1)


static func _paint_flame(brush: SideBrush, look: PropLook, at: Vector2) -> void:
	var light := SideLight.State.new()
	light.age = look.seconds * 60.0
	light.drift = Vector2(sin(look.seconds * 2.3) * 0.7 + sin(look.seconds * 5.1) * 0.35, 0)
	SideLight.paint_fire(brush.canvas, at, light, 0.27)


## Green leaves, pounded.
static func paint_leaf_bowl(brush: SideBrush, look: PropLook) -> void:
	var china := look.get_color(_CHINA)
	if look.tilt > 0.0:
		_paint_leaf_bowl_from_above(brush, look, china)
		return
	brush.draw(ShapeCanvas.smooth(PackedVector2Array([Vector2(-6.8, -5), Vector2(-5, -7.8), Vector2(-1.6, -8.8), Vector2(1.4, -8.3), Vector2(4.4, -8.8), Vector2(6.8, -5)]), 8), _LEAF, 1.8)
	for leaf: Vector3 in [Vector3(-3.4, -7.4, 0.5), Vector3(1.4, -7.6, -0.4), Vector3(4.4, -7.0, 0.9)]:
		brush.fill(SideBrush.ellipse(Vector2(leaf.x, leaf.y), Vector2(1.9, 0.8), leaf.z), _LEAF.lightened(0.22))
	var bowl := ShapeCanvas.smooth(PackedVector2Array([Vector2(-8, -6), Vector2(-6.6, -2.8), Vector2(-3.4, -0.4), Vector2(3.4, -0.4), Vector2(6.6, -2.8), Vector2(8, -6)]), 8)
	brush.draw(bowl, china, 2.0)
	brush.shade_edge(bowl, china.darkened(0.2))
	brush.trim(PackedVector2Array([Vector2(-6.4, -3.6), Vector2(6.4, -3.6)]), Color("4c78a4"), 0.8)


static func _paint_leaf_bowl_from_above(brush: SideBrush, look: PropLook, china: Color) -> void:
	_paint_round(brush, look, PackedVector2Array([Vector2(3.4, -0.4), Vector2(6.6, -2.8), Vector2(8, -6)]), china.darkened(0.08))
	brush.trim(_get_near_rim(look, 6.9, -3.8), Color("4c78a4"), 0.8)
	var rim := Vector2(0, -6.0 * look.get_flat())
	brush.draw(SideBrush.ellipse(rim, Vector2(8, 8.0 * look.tilt)), china, 1.4)
	brush.draw(SideBrush.ellipse(rim, Vector2(6.8, 6.8 * look.tilt)), _LEAF, 0.7)
	for leaf: Vector3 in [Vector3(-3.4, -2.2, 0.5), Vector3(1.4, -3.4, -0.4), Vector3(4.0, 0.4, 0.9), Vector3(-1.0, 2.8, 0.2), Vector3(-4.0, 1.4, -0.7), Vector3(0.6, -0.2, 1.2)]:
		brush.fill(SideBrush.ellipse(rim + Vector2(leaf.x, leaf.y * look.tilt), Vector2(1.9, 0.8), leaf.z), _LEAF.lightened(0.22))


## Outline of a roll that lies along x, `bulge` as wide as its round ends are
## seen.
static func get_roll(half: float, bulge: float, radius: float) -> PackedVector2Array:
	var body := PackedVector2Array()
	for side: float in [1.0, -1.0]:
		for step: int in 13:
			var angle := -PI / 2.0 + PI * step / 12.0
			body.append(Vector2(half + cos(angle) * bulge, sin(angle) * radius) * side)
	return body


## Five rolls of dried mugwort tied with hemp.
static func paint_moxa(brush: SideBrush, look: PropLook) -> void:
	var herb := look.get_color(_MOXA)
	if look.is_held:
		_paint_held_moxa(brush, look, herb)
		return
	for roll: Vector2 in [Vector2(-0.8, -5.9), Vector2(1.0, -5.6), Vector2(-1.2, -3.7), Vector2(0.9, -3.4), Vector2(0, -1.6)]:
		var from := Vector2(-8.4 + roll.x, roll.y)
		var to := Vector2(8.2 + roll.x, roll.y)
		brush.draw(SideBrush.limb(from, to, 1.4, 1.4), herb, 1.5)
		brush.trim(PackedVector2Array([from + Vector2(1, -0.5), to + Vector2(-1, -0.5)]), herb.lightened(0.25), 0.5)
		brush.fill(SideBrush.dot(to + Vector2(0.4, 0), 0.8, 8), herb.darkened(0.3))
	for x: float in [-3.2, 3.2]:
		brush.draw(SideBrush.limb(Vector2(x, -0.4), Vector2(x + 0.3, -7.2), 0.8, 0.8), _HEMP, 1.2)
	brush.trim(ShapeCanvas.smooth(PackedVector2Array([Vector2(3.4, -7.2), Vector2(5.4, -9.4), Vector2(7.0, -7.8)]), 5), _HEMP, 0.8)


# From any side: the rolls lie round each other, and the end that points to
# us shows their cut.
static func _paint_held_moxa(brush: SideBrush, look: PropLook, herb: Color) -> void:
	const HALF: float = 8.4
	const RADIUS: float = 1.5
	const MIDDLE: float = -3.7
	var seen := sqrt(maxf(1.0 - look.end * look.end, 0.0))
	var bulge := RADIUS * absf(look.end)
	var near := signf(look.end) if look.end != 0.0 else 1.0
	# Beside each other, x away from us, and over each other; far ones first.
	for roll: Vector2 in [Vector2(2.0, 0.4), Vector2(1.1, -2.0), Vector2(0.0, 2.0), Vector2(-1.2, -1.8), Vector2(-2.0, 0.6)]:
		var at := Vector2(roll.x * look.end, MIDDLE + roll.y)
		var stick := Transform2D(0.0, at) * get_roll(HALF * seen, bulge, RADIUS)
		brush.draw(stick, herb, 1.5)
		if seen > 0.3:
			brush.trim(PackedVector2Array([at + Vector2(-HALF * seen + 1.0, -0.5), at + Vector2(HALF * seen - 1.0, -0.5)]), herb.lightened(0.25), 0.5)
		if bulge > 0.25:
			brush.fill(SideBrush.ellipse(at + Vector2(HALF * seen * near, 0), Vector2(bulge, RADIUS) * 0.72, 0.0, 12), herb.darkened(0.3))
			brush.fill(SideBrush.ellipse(at + Vector2(HALF * seen * near, 0), Vector2(bulge, RADIUS) * 0.3, 0.0, 10), herb.lightened(0.2))
	if seen < 0.65:
		return
	for x: float in [-3.2, 3.2]:
		var band := PackedVector2Array()
		for step: int in 9:
			var angle := -PI / 2.0 + PI * step / 8.0
			band.append(Vector2(x * seen + cos(angle) * 3.4 * look.end, MIDDLE + sin(angle) * 3.7))
		brush.trim(band, SideBrush.INK, 2.4)
		brush.trim(band, _HEMP, 1.4)
	brush.trim(ShapeCanvas.smooth(PackedVector2Array([Vector2(3.4 * seen, -7.4), Vector2(5.4 * seen, -9.4), Vector2(7.0 * seen, -7.8)]), 5), _HEMP, 0.8)


## Copper cash on three strings, held by their knot.
static func paint_coins(brush: SideBrush, look: PropLook) -> void:
	const COINS: int = 9
	const FLATTEST: float = 1.15
	const WIDE: float = 2.6
	var copper := look.get_color(_COPPER)
	var flat := look.get_flat()
	for strand: Vector2 in [Vector2(-4.4, 0.8), Vector2(4.2, 0.4), Vector2(0, 0)]:
		var string := Vector2(strand.x * look.spread, strand.y)
		var top := Vector2(string.x * 0.25, -19.4 * flat)
		var way := ShapeCanvas.smooth(PackedVector2Array([top, Vector2(string.x * 0.8, -15 * flat), Vector2(string.x, -string.y)]), 8)
		brush.trim(way, _HEMP, 0.8)
		for index: int in COINS:
			# The nearest to us last.
			var coin := COINS - 1 - index if look.tilt > 0.0 else index
			var at := Vector2(lerpf(string.x * 0.8, string.x, coin / float(COINS)), lerpf(-15.6, -1.4, coin / float(COINS - 1)) * flat)
			var disc := SideBrush.ellipse(at, Vector2(WIDE, maxf(FLATTEST, WIDE * look.tilt)), 0.1 * (coin % 3 - 1))
			brush.draw(disc, copper.lightened(0.08 * (coin % 3)), 1.1)
			brush.trim(PackedVector2Array([at + Vector2(-1.7, -0.3), at + Vector2(1.4, -0.5)]), copper.lightened(0.45), 0.35)
	brush.draw(SideBrush.dot(Vector2(0, -19.2 * flat), 1.3, 12), _HEMP, 1.2)


static func _box(half: Vector2) -> PackedVector2Array:
	return PackedVector2Array([Vector2(-half.x, -half.y), Vector2(half.x, -half.y), half, Vector2(-half.x, half.y)])
