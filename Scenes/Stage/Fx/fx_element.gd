class_name FxElement
extends RefCounted
## What force is made of when a script says so ("tung chưởng lửa", "niệm phép
## sét"): the colours, what trails behind it and what is thrown up where it
## lands. The body itself is FxPalm's or FxHeaven's.

const FIRE: StringName = &"element.fire"
const ICE: StringName = &"element.ice"
const LIGHTNING: StringName = &"element.lightning"
const WIND: StringName = &"element.wind"
const WATER: StringName = &"element.water"
const EARTH: StringName = &"element.earth"
const POISON: StringName = &"element.poison"
const LIGHT: StringName = &"element.light"
const DARK: StringName = &"element.dark"

const COLORS: Dictionary[StringName, StringName] = {
	FIRE: &"fire", ICE: &"ice", LIGHTNING: &"violet", WIND: &"jade", WATER: &"water", EARTH: &"earth", POISON: &"green", LIGHT: &"gold", DARK: &"black",
}
const SOUNDS: Dictionary[StringName, StringName] = {
	FIRE: &"fire_whoosh", ICE: &"ice_crack", LIGHTNING: &"thunder", WIND: &"wind_gust", EARTH: &"petrify",
}
const _GRAVITY: float = 260.0
## Lightning jumps this many times a second.
const _JUMPS: float = 22.0


## Behind what flies with its head at `head`; `tail` leads back to where the
## trail ends.
static func trail(pen: FxPen, id: StringName, head: Vector2, tail: Vector2, wide: float, time: float, colors: PackedColorArray) -> void:
	var long := tail.length()
	if long < 4.0:
		return
	var way := tail / long
	var across := way.orthogonal()
	match id:
		FIRE:
			for layer: int in 3:
				for index: int in 5:
					var aside := (index - 2) * wide * 0.36
					pen.at(head + across * aside, way.angle() + PI / 2.0)
					pen.tongue(Vector2.ZERO, long * (0.85 - 0.12 * absf(index - 2)) * (1.0 - 0.24 * layer), wide * (0.42 - 0.1 * layer), time * 14.0 + index * 2.1, 0.0, Color(colors[layer + 1], 0.85))
			pen.home()
			for index: int in 8:
				var s := fposmod(time * 1.8 + FxPen.rnd(index), 1.0)
				pen.dot(head + tail * s + across * (FxPen.rnd(index + 4) - 0.5) * wide * 1.8 - Vector2(0, 14.0 * s), 1.9 * (1.0 - s), colors[FxPalette.LIGHT])
		ICE:
			for index: int in 12:
				var s := (index + FxPen.rnd(index)) / 12.0
				var spot := head + tail * s + across * (FxPen.rnd(index + 3) - 0.5) * wide * 1.7
				pen.streak(spot, way.rotated((FxPen.rnd(index + 6) - 0.5) * 1.2) * -(6.0 + 9.0 * FxPen.rnd(index + 9)), 2.6 * (1.0 - 0.6 * s), colors[FxPalette.CORE if index % 3 == 0 else FxPalette.LIGHT])
			pen.haze(head + tail * 0.5, wide * 1.5, colors[FxPalette.CORE], 0.28)
		LIGHTNING:
			for index: int in 3:
				var jump := floorf(time * _JUMPS) + index * 7.0
				var aside := across * (index - 1) * wide * 0.7
				pen.bolt(jag(head + aside * 0.4, head + tail + aside, jump), 1.6, colors, 0.95)
		WIND:
			for index: int in 5:
				var s := fposmod(index / 5.0 + time * 0.9, 1.0)
				var turn := time * 3.0 + index * 0.31
				pen.at(head + tail * s, way.angle())
				pen.hoop(Vector2.ZERO, Vector2(0.34, 1.0) * wide * (0.6 + 0.7 * s), 2.2 * (1.0 - s), Color(colors[FxPalette.LIGHT], 1.0 - s), fposmod(turn, 1.0), fposmod(turn, 1.0) + 0.6)
			pen.home()
			for index: int in 6:
				var s := fposmod(time * 1.2 + FxPen.rnd(index), 1.0)
				pen.streak(head + tail * s + across * sin(time * 9.0 + index * 1.7) * wide * 0.8, way.rotated(sin(time * 12.0 + index)) * 7.0, 1.7, colors[FxPalette.MAIN])
		WATER:
			for index: int in 16:
				var s := fposmod(time * 1.5 + FxPen.rnd(index), 1.0)
				var spot := head + tail * s + across * (FxPen.rnd(index + 5) - 0.5) * wide * 1.5 + Vector2(0, 22.0 * s * s)
				pen.dot(spot, 3.0 * (1.0 - s) * (0.5 + FxPen.rnd(index + 8)), colors[FxPalette.MAIN if index % 2 else FxPalette.LIGHT])
		EARTH:
			for index: int in 9:
				var s := (index + FxPen.rnd(index)) / 9.0
				pen.stone(head + tail * s + across * (FxPen.rnd(index + 2) - 0.5) * wide * 1.6 + Vector2(0, 12.0 * s * s), (5.0 - 3.2 * s) * (0.6 + 0.5 * FxPen.rnd(index + 7)), time * 7.0 + index, index, colors)
		POISON:
			for index: int in 6:
				var s := index / 6.0
				pen.haze(head + tail * s + across * sin(time * 6.0 + index) * wide * 0.3, wide * (0.6 + 0.5 * s), colors[FxPalette.DARK], 0.42 * (1.0 - s))
			for index: int in 9:
				var s := fposmod(time * 1.1 + FxPen.rnd(index), 1.0)
				pen.hoop(head + tail * s + across * (FxPen.rnd(index + 4) - 0.5) * wide * 1.7 - Vector2(0, 14.0 * s), Vector2.ONE * (1.6 + 2.6 * FxPen.rnd(index + 6)), 1.0, Color(colors[FxPalette.LIGHT], 1.0 - s))
		LIGHT:
			for index: int in 10:
				var s := (index + FxPen.rnd(index)) / 10.0
				var shine := absf(sin(time * 11.0 + index * 1.9))
				pen.star(head + tail * s + across * (FxPen.rnd(index + 3) - 0.5) * wide * 1.9, 6.5 * shine * (1.0 - 0.6 * s), 4, 0.22, 0.0, colors[FxPalette.CORE if index % 2 else FxPalette.LIGHT])
		DARK:
			for index: int in 5:
				var s := index / 5.0
				pen.haze(head + tail * s, wide * (1.1 - 0.4 * s), colors[FxPalette.DARK], 0.6 * (1.0 - s))
			for index: int in 5:
				pen.at(head + tail * (0.1 + 0.17 * index) + across * (FxPen.rnd(index) - 0.5) * wide, way.angle() + PI / 2.0 + 0.5 * sin(time * 5.0 + index))
				pen.tongue(Vector2.ZERO, 0.4 * long, wide * 0.17, time * 11.0 + index * 1.3, 0.2, Color(colors[FxPalette.LIGHT], 0.8))
			pen.home()


## Thrown up at `at`, `age` seconds after it landed. `ground` is how far
## below that the ground is, `push` where it was going.
static func burst(pen: FxPen, id: StringName, at: Vector2, wide: float, age: float, ground: float, push: Vector2, colors: PackedColorArray) -> void:
	var left := 1.0 - FxPen.part(age, 0.12, 0.62)
	if left <= 0.0:
		return
	var grow := FxPen.out(age / 0.4)
	match id:
		FIRE:
			for layer: int in 3:
				for index: int in 7:
					pen.at(at, (index - 3) * 0.5 + push.x * 0.5)
					pen.tongue(Vector2(0, -wide * 0.2), wide * (0.75 + 0.55 * FxPen.rnd(index)) * (0.5 + 0.5 * grow) * left * (1.0 - 0.24 * layer), wide * (0.23 - 0.055 * layer) * left, age * 16.0 + index, 0.1, colors[layer + 1])
			pen.home()
			pen.embers(at + Vector2(0, wide * 0.4), 10, Vector2(wide * 2.0, wide * 1.8), age * 1.4, colors, 2.0 * left)
		ICE:
			for index: int in 9:
				var way := Vector2.from_angle(TAU * (index + 0.4 * FxPen.rnd(index)) / 9.0)
				var long := wide * (0.6 + 0.6 * FxPen.rnd(index + 4)) * FxPen.out(age / 0.1)
				draw_shard(pen, at + way * wide * 0.15, way * long, wide * 0.12 * left, colors, left)
			_draw_thrown(pen, at, wide, age, ground, push, 9, func(spot: Vector2, index: int) -> void: pen.streak(spot, Vector2.from_angle(index + age * 8.0) * 6.0 * left, 1.8 * left, colors[FxPalette.LIGHT]))
		LIGHTNING:
			for index: int in 6:
				var way := Vector2.from_angle(index * 1.05 + floorf(age * _JUMPS) * 0.7) * wide * (0.8 + 0.6 * FxPen.rnd(index))
				pen.bolt(jag(at, at + way, floorf(age * _JUMPS) + index * 5.0), 1.5 * left, colors, left)
		WIND:
			for index: int in 4:
				var turn := fposmod(age * 2.6 + index * 0.27, 1.0)
				pen.hoop(at + Vector2(0, (index - 1.5) * wide * 0.32), Vector2(1.0, 0.24) * wide * (0.4 + 0.7 * grow), 2.6 * left, Color(colors[FxPalette.LIGHT], left), turn, turn + 0.55, true)
		WATER:
			_draw_thrown(pen, at, wide * 1.25, age, ground, push, 22, func(spot: Vector2, index: int) -> void: pen.dot(spot, 3.4 * left * (0.5 + FxPen.rnd(index + 9)), colors[FxPalette.MAIN if index % 2 else FxPalette.CORE]))
		EARTH:
			_draw_thrown(pen, at, wide * 1.15, age, ground, push, 12, func(spot: Vector2, index: int) -> void: pen.stone(spot, 5.4 * left * (0.5 + 0.6 * FxPen.rnd(index + 9)), age * 8.0 + index, index, colors))
		POISON:
			for index: int in 7:
				var way := Vector2.from_angle(index * 0.9 + 0.4) * wide * 0.75 * grow
				pen.haze(at + way - Vector2(0, 10.0 * age), wide * 0.6, colors[FxPalette.DARK], 0.5 * left)
			for index: int in 11:
				var way := Vector2.from_angle(index * 0.57) * wide * (0.3 + 0.8 * FxPen.rnd(index)) * grow
				pen.hoop(at + way - Vector2(0, 26.0 * age), Vector2.ONE * (2.0 + 3.4 * FxPen.rnd(index + 3)), 1.2, Color(colors[FxPalette.LIGHT], left))
		LIGHT:
			for index: int in 10:
				pen.streak(at, Vector2.from_angle(index * TAU / 10.0 + 0.2) * wide * (0.7 + 0.8 * grow) * (1.0 if index % 2 else 0.6), 2.2 * left, colors[FxPalette.LIGHT])
			pen.star(at, wide * 0.7 * left, 8, 0.36, 0.2, colors[FxPalette.CORE])
		DARK:
			# Drawn in before it lets go.
			var pull := 1.0 - FxPen.part(age, 0.0, 0.2)
			pen.haze(at, wide * (0.9 + 0.5 * grow), colors[FxPalette.DARK], 0.8 * left)
			for index: int in 9:
				var way := Vector2.from_angle(index * 0.7 + age * 5.0) * wide * (0.5 + 0.9 * pull)
				pen.streak(at + way, -way.rotated(0.6) * 0.5, 2.2 * left, colors[FxPalette.LIGHT])


## Lightning from `from` to `to`, whichever way that is; FxPen.jagged only
## knows how to fall.
static func jag(from: Vector2, to: Vector2, seed: float) -> PackedVector2Array:
	var way := to - from
	return Transform2D(way.angle() - PI / 2.0, from) * FxPen.jagged(Vector2.ZERO, Vector2(0, way.length()), seed, way.length() * 0.2, 4)


## A clear crystal with a lit edge.
static func draw_shard(pen: FxPen, root: Vector2, way: Vector2, half: float, colors: PackedColorArray, strength: float) -> void:
	var side := way.normalized().orthogonal() * half
	pen.fill(PackedVector2Array([root - side * 0.6, root + way * 0.7 - side, root + way, root + way * 0.7 + side, root + side * 0.6]), Color(colors[FxPalette.MAIN], strength))
	pen.fill(PackedVector2Array([root - side * 0.6, root + way * 0.7 - side, root + way, root + way * 0.7]), Color(colors[FxPalette.CORE], 0.85 * strength))


# Flies on the way of the blow, falls and stays on the ground.
static func _draw_thrown(pen: FxPen, at: Vector2, wide: float, age: float, ground: float, push: Vector2, count: int, draw: Callable) -> void:
	for index: int in count:
		var speed := Vector2.from_angle(-PI * (0.05 + 0.9 * (index + FxPen.rnd(index)) / count)) * wide * (1.8 + 2.4 * FxPen.rnd(index + 5)) + push * wide * 1.6
		var spot := at + speed * age + Vector2(0, _GRAVITY * age * age / 2.0)
		draw.call(Vector2(spot.x, minf(spot.y, at.y + ground)), index)
