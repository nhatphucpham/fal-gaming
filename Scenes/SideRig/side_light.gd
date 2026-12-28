class_name SideLight
extends RefCounted
## Fire and the light of magic: a torch's flame, the glow behind a figure
## that carries a light, and the dome a mage stands behind.
## [codeblock]
## SideLight.paint_fire(canvas, at, SideLight.State.new(), 1.0)
## [/codeblock]

const MAGIC := Color("7fe0ff")
const MAGIC_DARK := Color("2f8fd0")
const MAGIC_PALE := Color("eafaff")
## From the edge of a flame to its core.
const FIRE: Array[Color] = [Color("e24f2a"), Color("ff962c"), Color("ffd850"), Color("fff7d6")]
const _FIRE_LINE := Color("8c2b25")
const _WARM := Color("ff9632")
const _COLD := Color("6ed7ff")


## One moment of a light, see SideFlame.
class State:
	extends RefCounted
	## How far the tip of the flame is blown aside and down.
	var drift := Vector2.ZERO
	## In frames.
	var age: float = 0.0
	## Of magic: 0 at rest, 1 when it is let go.
	var power: float = 0.0


## Behind the whole figure, so it does not wash out its lines.
static func paint_glow(canvas: ShapeCanvas, s: SideSubject) -> void:
	const WARM_RADIUS: float = 52.0
	if not s.has_light:
		return
	var head := s.at[SideShaft.get_head(s.v)]
	if int(s.v[SidePose.HOLD]) == SideShaft.TORCH:
		canvas.fill_glow(head - Vector2(0.0, 8.0), WARM_RADIUS, Color(_WARM, 0.5))
	else:
		canvas.fill_glow(head, 24.0 + 30.0 * s.frame.light.power, Color(_COLD, 0.7))


## Over the whole figure.
static func paint_front(canvas: ShapeCanvas, s: SideSubject) -> void:
	const BEAT_FRAMES: float = 90.0
	if s.has_light:
		var head := s.at[SideShaft.get_head(s.v)]
		var light := s.frame.light
		if int(s.v[SidePose.HOLD]) == SideShaft.TORCH:
			paint_fire(canvas, head, light, 0.95 if s.is_full else 1.0)
		else:
			canvas.fill_glow(head, 11.0 + sin(TAU * light.age / BEAT_FRAMES) + 22.0 * light.power, Color(_COLD, 0.5 + 0.3 * light.power))
	if s.v[SidePose.WARD] > 0.02:
		_paint_ward(canvas, s)


static func paint_fire(canvas: ShapeCanvas, at: Vector2, light: State, size: float) -> void:
	const TURN_FRAMES: float = 22.0
	const LINE: float = 1.8
	var phase := TAU * light.age / TURN_FRAMES
	for layer: int in FIRE.size():
		var tongues := _get_tongues(at, light.drift, size, 1.0 - 0.235 * layer, phase)
		if layer == 0:
			for tongue: PackedVector2Array in tongues:
				canvas.stroke(tongue, true, _FIRE_LINE, LINE)
		for tongue: PackedVector2Array in tongues:
			canvas.fill(tongue, FIRE[layer])
	_paint_sparks(canvas, at, light, size)


static func _get_tongues(at: Vector2, drift: Vector2, size: float, share: float, phase: float) -> Array[PackedVector2Array]:
	var part := size * share
	var aside := Vector2(2.6 * part, 1.5 * size)
	return [
		_get_tongue(at + Vector2(0.0, aside.y), drift, Vector2(5.4, 23.0 * (1.0 + 0.07 * sin(phase * 2.0 + 1.0))) * part, phase),
		_get_tongue(at + Vector2(-aside.x, aside.y), Vector2(drift.x * 0.7 - 2.0 * size, drift.y), Vector2(3.3, 14.0 * (1.0 + 0.16 * sin(phase + 2.0))) * part, phase + 2.0),
		_get_tongue(at + aside, Vector2(drift.x * 0.7 + 2.0 * size, drift.y), Vector2(3.3, 15.0 * (1.0 + 0.16 * sin(phase + 4.0))) * part, phase + 4.0),
	]


# Round at its root, pointed at the end. `size`: half its width, its height.
static func _get_tongue(from: Vector2, drift: Vector2, size: Vector2, phase: float) -> PackedVector2Array:
	const STEPS: int = 5
	var spine := PackedVector2Array()
	for index: int in STEPS + 1:
		var t := float(index) / STEPS
		var wave := sin(phase - t * 4.2) * 0.13 * t * size.y
		spine.append(from + Vector2(drift.x * pow(t, 1.3) + wave, (drift.y - size.y) * t))
	var half := func(t: float) -> float: return size.x * pow(1.0 - t, 0.8) * (0.62 + 1.25 * sqrt(t)) + 0.05
	return SideBrush.band(spine, half, half).get_outline()


static func _paint_sparks(canvas: ShapeCanvas, at: Vector2, light: State, size: float) -> void:
	const COUNT: int = 5
	const LIFE_FRAMES: float = 48.0
	for index: int in COUNT:
		var t := fposmod(light.age / LIFE_FRAMES + float(index) / COUNT, 1.0)
		var place := at + Vector2(light.drift.x * (0.6 + 1.5 * t) + sin(t * 7.0 + index * 2.0) * 4.0 * size, light.drift.y * t - (12.0 + 30.0 * t) * size)
		canvas.fill(SideBrush.dot(place, 1.1 * (1.0 - t) * size + 0.05, 6), Color(FIRE[1 + index % 2], minf(1.0, t * 5.0)))


# Before the body; from front and back all round it.
static func _paint_ward(canvas: ShapeCanvas, s: SideSubject) -> void:
	const SIZE := Vector2(45.0, 58.0)
	const STEPS: int = 52
	var share := s.v[SidePose.WARD]
	var before := canvas.transform
	var center := s.frame.project(Vector2(4.0, -50.0 * s.frame.body.stature))
	canvas.transform = before.translated_local(center).scaled_local(Vector2(s.frame.face, 1.0) * s.frame.body.stature * lerpf(0.4, 1.0, share))
	var ends := Vector2(-PI, PI) if s.is_full else Vector2(-1.25, 1.02)
	var shell := PackedVector2Array()
	for index: int in STEPS + 1:
		shell.append(Vector2.from_angle(lerpf(ends.x, ends.y, float(index) / STEPS)) * SIZE)
	canvas.fill_gradient(shell, Vector2(SIZE.x * 0.2, 0.0), Vector2(SIZE.x, 0.0), [0.0, 1.0], [Color(MAGIC, 0.06 * share), Color(MAGIC, 0.34 * share)])
	canvas.stroke(shell, false, Color(MAGIC_DARK, share), 4.6)
	canvas.stroke(shell, false, Color(MAGIC_PALE, share), 2.4)
	for size: float in ([] if s.is_full else [0.8, 0.62]):
		var inner := PackedVector2Array()
		for index: int in range(7, STEPS - 6):
			inner.append(shell[index] * Vector2(size, 0.9 * size + 0.1))
		canvas.stroke(inner, false, Color(MAGIC, share), 1.1)
	canvas.transform = before
