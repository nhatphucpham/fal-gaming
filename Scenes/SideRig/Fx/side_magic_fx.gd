class_name SideMagicFx
extends RefCounted
## Magic round the end of a wand or staff: light that gathers and bursts, a
## line drawn in the air, a rune, a ring over the ground; and a torch's
## embers.
## [codeblock]
## SideMagicFx.paint_flash(canvas, SideFx.new(&"flash", Vector2.ZERO), true)
## [/codeblock]

const TRACE_FRAMES: float = 33.0
const _RUNE_RADIUS: float = 25.0


static func paint_flash(canvas: ShapeCanvas, fx: SideFx, is_front: bool) -> void:
	if not is_front:
		return
	var t := fx.age / 14.0
	var alpha := 1.0 - t * t
	canvas.fill(_star(17.0 * (1.0 - t * 0.7), 4, 0.24, 0.3), Color(Color.WHITE, alpha))
	canvas.stroke(SideBrush.dot(Vector2.ZERO, 5.0 + 17.0 * SideKeys.ease_value("o", t)), true, Color(SideLight.MAGIC, alpha), 2.6 * (1.0 - t))


## Motes swirl in for `size` frames and the light swells.
static func paint_charge(canvas: ShapeCanvas, fx: SideFx, is_front: bool) -> void:
	const MOTES: int = 16
	if not is_front or fx.age >= fx.size + 4.0:
		return
	var t := clampf(fx.age / fx.size, 0.0, 1.0)
	for index: int in MOTES:
		var way := fposmod(fx.age / 26.0 + float(index) / MOTES, 1.0)
		var radius := 40.0 * pow(1.0 - way, 1.2) + 3.0
		var angle := index * 2.4 + way * 2.6
		var color := SideLight.MAGIC if index % 3 != 0 else Color.WHITE
		var streak := PackedVector2Array([Vector2.from_angle(angle) * radius, Vector2.from_angle(angle - 0.2) * (radius + 5.0 * (1.0 - way) + 1.0)])
		canvas.stroke(streak, false, Color(color, minf(1.0, way * 3.0) * minf(1.0, t * 4.0)), 1.7 * (0.5 + way * 0.7))
	var core := 1.0 + 8.0 * t + 0.8 * sin(fx.age * 0.7)
	canvas.fill(SideBrush.dot(Vector2.ZERO, core), SideLight.MAGIC)
	canvas.fill(SideBrush.dot(Vector2.ZERO, core * 0.62), Color.WHITE)


## The line the light drew, from `at`.
static func paint_trace(canvas: ShapeCanvas, fx: SideFx, is_front: bool) -> void:
	var alpha := clampf((TRACE_FRAMES + 26.0 - fx.age) / 14.0, 0.0, 1.0)
	if not is_front or fx.path.size() < 2:
		return
	for pass_look: Array in [[SideLight.MAGIC_DARK, 4.4], [SideLight.MAGIC, 3.0], [Color.WHITE, 1.2]]:
		canvas.stroke(fx.path, false, Color(pass_look[0], alpha), pass_look[1])


## A slowly turning ring of signs, seen aslant.
static func paint_rune(canvas: ShapeCanvas, fx: SideFx, is_front: bool) -> void:
	const LIFE: float = 80.0
	const INNER: float = _RUNE_RADIUS - 7.0
	if not is_front:
		return
	var open := SideKeys.ease_value("o", minf(1.0, fx.age / 12.0))
	var alpha := clampf((LIFE - fx.age) / 10.0, 0.0, 1.0)
	var before := canvas.transform
	canvas.transform = before.scaled_local(Vector2(0.42, 1.0) * maxf(open, 0.01))
	var ring := SideBrush.dot(Vector2.ZERO, _RUNE_RADIUS, 32)
	canvas.fill(ring, Color(SideLight.MAGIC, 0.2 * alpha))
	canvas.stroke(ring, true, Color(SideLight.MAGIC_DARK, alpha), 3.6)
	canvas.stroke(ring, true, Color(SideLight.MAGIC_PALE, alpha), 1.9)
	canvas.stroke(SideBrush.dot(Vector2.ZERO, INNER, 28), true, Color(SideLight.MAGIC, alpha), 1.4)
	var turn := fx.age * 0.03
	for corner: float in [0.0, PI / 4.0]:
		canvas.stroke(SideBrush.ellipse(Vector2.ZERO, Vector2.ONE * INNER, turn + corner, 4), true, Color(Color.WHITE, alpha), 1.5)
	for index: int in 8:
		var place := Transform2D(turn + index * PI / 4.0 + 0.39, Vector2.ZERO).translated_local(Vector2(_RUNE_RADIUS - 3.5, 0.0))
		for bar: float in [-1.7, 0.0, 1.7]:
			canvas.stroke(place * PackedVector2Array([Vector2(bar, -2.2), Vector2(bar, 2.2)]), false, Color(Color.WHITE, alpha), 1.0)
	canvas.transform = before


## The foot of a staff hits the ground: a ring runs out, light leaps up.
static func paint_slam(canvas: ShapeCanvas, fx: SideFx, is_front: bool) -> void:
	const RAYS: int = 13
	const FLAT: float = 0.14
	if not is_front:
		return
	var t := fx.age / 34.0
	var out := SideKeys.ease_value("o", t)
	var alpha := 1.0 - t * t
	for ring: Array in [[95.0, SideLight.MAGIC_DARK, 5.0], [95.0, SideLight.MAGIC, 3.2], [95.0, Color.WHITE, 1.2], [60.0, SideLight.MAGIC, 1.8]]:
		var radius: float = ring[0] * out + 1.0
		canvas.stroke(SideBrush.ellipse(Vector2(0.0, 1.0), Vector2(radius, radius * FLAT), 0.0, 32), true, Color(ring[1], alpha), ring[2] * (1.0 - t) + 0.1)
	for index: int in RAYS:
		var way := (index - 6) / 6.0
		var x := way * 88.0 * out
		var height := (26.0 + 16.0 * SideFx.scatter(index)) * sin(PI * minf(1.0, t * 1.15)) * (1.0 - 0.4 * absf(way))
		if height > 0.5:
			canvas.fill(PackedVector2Array([Vector2(x - 1.8, 1.0), Vector2(x + way * 6.0, 1.0 - height), Vector2(x + 1.8, 1.0)]), Color(SideLight.MAGIC if index % 2 == 1 else SideLight.MAGIC_PALE, alpha))


## Sparks off a torch that hit; `size` makes them fly further.
static func paint_embers(canvas: ShapeCanvas, fx: SideFx, is_front: bool) -> void:
	const COUNT: int = 16
	if not is_front:
		return
	var t := fx.age / 26.0
	for index: int in COUNT:
		var radius := 34.0 * fx.size * SideKeys.ease_value("o", t) * (0.4 + 0.6 * SideFx.scatter(index))
		var place := Vector2.from_angle(-2.4 + index * 0.3) * radius + Vector2(0.0, 26.0 * t * t)
		canvas.fill(SideBrush.dot(place, 2.2 * (1.0 - t) * (0.5 + SideFx.scatter(index + 5)) + 0.05, 8), SideLight.FIRE[1 + index % 3])
	if fx.age < 9.0:
		canvas.fill(_star(16.0 * (1.0 - t), 7, 0.4), Color(SideLight.FIRE[3], 1.0 - fx.age / 9.0))


static func _star(radius: float, points: int, waist: float, turn: float = 0.0) -> PackedVector2Array:
	var out := PackedVector2Array()
	for index: int in points * 2:
		out.append(Vector2.from_angle(turn + index * PI / points) * radius * (1.0 if index % 2 == 0 else waist))
	return out
