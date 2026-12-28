class_name CreatureFx
extends RefCounted
## What an animal's clips set off around it: dust under its feet, arcs of
## its voice, the marks of claws, a hit and the foxfire of nine tails.
## [codeblock]
## fx.start(&"roar", rig.get_fx_place(&"roar"), travel)
## fx.step(1.0)
## fx.paint(rig, travel, true)
## [/codeblock]

const DUST := Color("f3dfb6")
const FIRE := Color("7c67e6")
const FIRE_GLOW := Color("8f7bf0")
const FIRE_HEART := Color("f4f0ff")

## How many frames each is seen; kinds that are only heard are not here.
const LIFE_FRAMES: Dictionary[StringName, float] = {
	&"dust": 24.0, &"dust_fore": 24.0, &"dust_hind": 24.0, &"roar": 34.0, &"howl": 90.0, &"bark": 9.0, &"crow": 46.0, &"claw": 12.0, &"hit": 14.0, &"magic": 120.0,
}
## Arcs of a voice: [how many, first radius, last radius].
const _VOICES: Dictionary[StringName, Vector3] = {&"roar": Vector3(3.0, 10.0, 34.0), &"bark": Vector3(2.0, 9.0, 16.0), &"crow": Vector3(3.0, 14.0, 40.0), &"howl": Vector3(2.0, 8.0, 26.0)}
const _FLAMES: int = 9


class Effect:
	extends RefCounted
	var kind: StringName
	var at: Vector2
	var travel: float
	var age: float = 0.0


var _effects: Array[Effect] = []


func is_busy() -> bool:
	return not _effects.is_empty()


func clear() -> void:
	_effects.clear()


func start(kind: StringName, at: Vector2, travel: float) -> void:
	if not LIFE_FRAMES.has(kind):
		return
	var effect := Effect.new()
	effect.kind = kind
	effect.at = at
	effect.travel = travel
	_effects.append(effect)


func step(frames: float) -> void:
	for index: int in range(_effects.size() - 1, -1, -1):
		_effects[index].age += frames
		if _effects[index].age >= LIFE_FRAMES[_effects[index].kind]:
			_effects.remove_at(index)


## Dust lies behind the animal, the rest before it.
func paint(rig: CreatureRig, travel: float, is_front: bool) -> void:
	var size := rig.get_fx_scale()
	for effect: Effect in _effects:
		var t := effect.age / LIFE_FRAMES[effect.kind]
		if effect.kind.begins_with("dust"):
			if not is_front:
				_paint_dust(rig.pen, effect.at.x + effect.travel - travel, t, size)
		elif not is_front:
			continue
		elif _VOICES.has(effect.kind):
			_paint_voice(rig, _VOICES[effect.kind], t, size)
		elif effect.kind == &"claw":
			_paint_claws(rig.pen, rig.get_fx_place(&"claw"), t, size)
		elif effect.kind == &"hit":
			_paint_hit(rig.pen, rig.get_mouth().origin, t, size)
		elif effect.kind == &"magic":
			_paint_foxfire(rig.pen, rig.get_fx_place(&"magic"), effect.age)


static func _paint_dust(pen: BeastPen, x: float, t: float, size: float) -> void:
	for index: int in 7:
		var way := 1.0 if index % 2 == 1 else -1.0
		var at := Vector2(x + way * (4.0 + index * 4.4 * sqrt(t)) * size, -(2.0 + (index % 3) * 5.0 * t) * size)
		pen.dot(at, (4.2 + (index % 3) * 1.4) * (1.0 - t) * size, DUST)


static func _paint_voice(rig: CreatureRig, voice: Vector3, t: float, size: float) -> void:
	const OPEN: float = 0.55
	const STEPS: int = 10
	var mouth := rig.get_mouth()
	for index: int in int(voice.x):
		var radius := (lerpf(voice.y, voice.z, t) + index * voice.y * 0.75) * size
		var arc := PackedVector2Array()
		for step_index: int in STEPS + 1:
			arc.append(Vector2.from_angle(lerpf(-OPEN, OPEN, float(step_index) / STEPS)) * radius)
		rig.pen.line(mouth * arc, Color(1.0, 1.0, 1.0, clampf((1.0 - t) * 1.6, 0.0, 1.0)), (2.6 - index * 0.5) * size * (1.0 - t * 0.5))


static func _paint_claws(pen: BeastPen, toe: Vector2, t: float, size: float) -> void:
	for index: int in 3:
		var place := Transform2D(0.0, Vector2.ONE * size, 0.0, toe + Vector2(6.0 + (index - 1) * 5.0, 0.0) * size)
		var top := Vector2(-14.0, -36.0)
		var low := Vector2(-1.0, 10.0)
		var mark := PackedVector2Array([top]) + BeastCurve.quad(top, Vector2(13.0, -18.0), low) + BeastCurve.quad(low, Vector2(7.0 + 6.0 * t, -18.0), top)
		pen.fill(place * mark.slice(0, -1), Color(1.0, 1.0, 1.0, 1.0 - t * t))


static func _paint_hit(pen: BeastPen, at: Vector2, t: float, size: float) -> void:
	const RAYS: int = 8
	for index: int in RAYS:
		var way := Vector2.from_angle(index * TAU / RAYS + 0.3) * size
		var from := 8.0 + 22.0 * t
		pen.line([at + way * from, at + way * (from + 13.0 * (1.0 - t))], Color.WHITE, 2.6 * size * (1.0 - t))


# A flame rises over the tip of each tail and hovers there.
static func _paint_foxfire(pen: BeastPen, root: Vector2, age: float) -> void:
	const APART: float = 0.34
	const FAR: float = 58.0
	for index: int in _FLAMES:
		var seen := clampf((age - index * 2.0) / 14.0, 0.0, 1.0)
		var alpha := seen * clampf((LIFE_FRAMES[&"magic"] - age) / 26.0, 0.0, 1.0)
		var angle := -PI / 2.0 - 0.55 + (index - (_FLAMES - 1) / 2.0) * APART
		var at := root + Vector2.from_angle(angle) * (FAR + 8.0 * sin(age * 0.07 + index)) * smoothstep(0.0, 1.0, seen)
		var tall := 6.6 * (1.0 + 0.15 * sin(age * 0.2 + index * 2.0))
		pen.dot(at, 6.4, Color(FIRE_GLOW, 0.28 * alpha))
		var tip := at - Vector2(0.0, tall)
		var flame := BeastCurve.quad(tip, at + Vector2(4.4, -1.0), at + Vector2(2.6, 2.4))
		flame.append_array(BeastCurve.quad(flame[-1], at + Vector2(0.0, 4.6), at + Vector2(-2.6, 2.4)))
		flame.append_array(BeastCurve.quad(flame[-1], at + Vector2(-4.4, -1.0), tip))
		pen.fill(flame, Color(FIRE, alpha))
		pen.dot(at + Vector2(0.0, 1.0), 1.7, Color(FIRE_HEART, alpha))
