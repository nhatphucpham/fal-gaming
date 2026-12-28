class_name StageFx
extends Node2D
## The effects of a screenplay, drawn in stage units around a character's
## feet: each a painter by effect id, a pure function of its age, so it
## looks the same in the preview and in a film. Effects over the whole
## frame (flash, fade, speed lines) are StageScreenFx's.
## [codeblock]
## fx.play(&"fx.lightning", actor.position, actor.get_scale_factor())
## [/codeblock]

const CHEST := Vector2(0, -34)
const WHITE_HOT := Color("fffbe6")
## Painter and seconds by effect id.
const EFFECTS: Dictionary[StringName, Array] = {
	&"fx.lightning": [&"_lightning", 0.7], &"fx.fire": [&"_fire", 2.2], &"fx.explosion": [&"_explosion", 1.0], &"fx.smoke": [&"_smoke", 1.8],
	&"fx.ice": [&"_ice", 1.9], &"fx.sparks": [&"_sparks", 0.5], &"fx.aura": [&"_aura", 2.4], &"fx.dark_aura": [&"_dark_aura", 2.4],
	&"fx.sigil": [&"_sigil", 2.6], &"fx.heal": [&"_heal", 1.9], &"fx.shockwave": [&"_shockwave", 0.7], &"fx.petals": [&"_petals", 3.0],
	&"fx.slash": [&"_slash", 0.45], &"fx.rays": [&"_rays", 2.6], &"fx.hit": [&"_hit", 0.35], &"fx.dust": [&"_dust", 0.5],
	&"fx.arrow": [&"_arrow", 0.22], &"fx.bolt": [&"_bolt", 0.22], &"fx.beam": [&"_beam", 0.8],
}


class Playing:
	extends RefCounted
	var painter: Callable
	var at: Vector2
	var to: Vector2
	var size: float
	var age: float
	var seconds: float


var _playing: Array[Playing] = []
var _mesh := MeshCanvas.new()


static func has_effect(effect_id: StringName) -> bool:
	return EFFECTS.has(effect_id)


## Starts an effect with its feet at `at`; `to` is where a flying one goes
## (or which way a slash looks, by its side of `at`). `seconds` above 0
## stretches it.
func play(effect_id: StringName, at: Vector2, size: float = 1.0, to: Vector2 = Vector2.ZERO, seconds: float = 0.0) -> void:
	var playing := Playing.new()
	playing.painter = Callable(self, EFFECTS[effect_id][0])
	playing.at = at
	playing.to = to
	playing.size = size
	playing.seconds = seconds if seconds > 0.0 else EFFECTS[effect_id][1]
	_playing.append(playing)


func clear() -> void:
	_playing.clear()
	queue_redraw()


func advance(delta: float) -> void:
	if _playing.is_empty():
		return
	for playing: Playing in _playing:
		playing.age += delta
	_playing = _playing.filter(func(playing: Playing) -> bool: return playing.age < playing.seconds)
	queue_redraw()


func _draw() -> void:
	for playing: Playing in _playing:
		playing.painter.call(playing, playing.age / playing.seconds)
	_mesh.commit(get_canvas_item())


# --- Painters: func(p: Playing, u: float), u 0..1 through the effect ---

func _lightning(p: Playing, u: float) -> void:
	# Three strikes, each forking its own way.
	var strike := mini(int(u * 3.0), 2)
	var fade := 1.0 - fmod(u * 3.0, 1.0)
	var points := PackedVector2Array([p.at + Vector2(24 - strike * 20, -210)])
	for step: int in range(1, 12):
		var t := step / 11.0
		points.append(points[0].lerp(p.at, t) + Vector2((_rnd(step + strike * 31) - 0.5) * 24.0 * (1.0 - t), 0))
	points[-1] = p.at
	for layer: Array in [[9.0, Color(0.45, 0.65, 1.0, 0.16)], [4.5, Color(0.6, 0.8, 1.0, 0.4)], [1.7, WHITE_HOT]]:
		_mesh.draw_polyline(points, Color(layer[1], layer[1].a * fade), layer[0], true)
	for fork: int in [3, 6, 8]:
		var side := -1.0 if _rnd(fork + strike) < 0.5 else 1.0
		var tip := points[fork] + Vector2(side * (13 + 14 * _rnd(fork * 3 + strike)), 22)
		_mesh.draw_polyline(PackedVector2Array([points[fork], points[fork].lerp(tip, 0.5) + Vector2(side * 5, -3), tip]), Color(0.75, 0.88, 1.0, 0.8 * fade), 1.1, true)
	_glow(p.at + Vector2(0, -6), 34.0 * p.size, Color(0.6, 0.8, 1.0), 0.5 * fade)


func _fire(p: Playing, u: float) -> void:
	var fade := minf(1.0, minf(u * 6.0, (1.0 - u) * 4.0))
	_glow(p.at + Vector2(0, -20), 44.0 * p.size, Color(1.0, 0.5, 0.15), 0.4 * fade)
	for layer: Array in [[1.0, Color("d8452a")], [0.7, Color("f5902e")], [0.4, Color("ffe07a")]]:
		for index: int in 7:
			var x: float = (index - 3) * 6.2 * layer[0] * p.size
			var rise := 0.75 + 0.25 * sin(p.age * 11.0 + index * 2.1)
			var tall: float = (46.0 - absf(index - 3) * 8.0) * layer[0] * rise * fade * p.size
			var lean := sin(p.age * 8.0 + index) * 4.0
			_flame(p.at + Vector2(x, 3), tall, 6.4 * layer[0] * p.size, lean, Color(layer[1], 0.9))
	_embers(p, u, 14, Color("ffb347"))


func _explosion(p: Playing, u: float) -> void:
	var center := p.at + CHEST * 0.7 * p.size
	var grow := _out(minf(1.0, u * 2.4))
	var fade := 1.0 - _ramp(u, 0.35, 1.0)
	_glow(center, 74.0 * grow * p.size, Color(1.0, 0.6, 0.2), 0.7 * fade)
	for index: int in 13:
		var angle := TAU * index / 13.0 + _rnd(index) * 0.4
		var reach := (20.0 + 24.0 * _rnd(index + 5)) * grow * p.size
		var puff := center + Vector2.from_angle(angle) * reach
		_disc(puff, (13.0 - 7.0 * u) * p.size, Color(Color("5a4a44").lerp(Color("f08030"), fade), 0.75 * fade))
	_glow(center, 40.0 * grow * (1.0 - u) * p.size, WHITE_HOT, 1.4 * fade)
	for index: int in 16:
		var direction := Vector2.from_angle(TAU * index / 16.0 + _rnd(index + 40))
		var from := center + direction * 26.0 * grow
		_mesh.draw_line(from, from + direction * 34.0 * u * (0.6 + _rnd(index)), Color(1.0, 0.82, 0.45, fade), 1.4, true)
	_ring(p.at, 80.0 * _out(u) * p.size, Color(1.0, 0.85, 0.6, 0.6 * (1.0 - u)))


func _smoke(p: Playing, u: float) -> void:
	for index: int in 16:
		var start := _rnd(index) * 0.35
		var t := clampf((u - start) / (1.0 - start), 0.0, 1.0)
		if t <= 0.0:
			continue
		var at := p.at + Vector2((_rnd(index + 9) - 0.5) * 56.0 * (0.6 + t), -3.0 - 42.0 * t * (0.5 + _rnd(index + 3))) * p.size
		_disc(at, (6.0 + 11.0 * t) * p.size, Color(0.62, 0.59, 0.56, 0.42 * (1.0 - t)))


func _ice(p: Playing, u: float) -> void:
	var grow := _out(minf(1.0, u * 5.0))
	var fade := 1.0 - _ramp(u, 0.7, 1.0)
	_glow(p.at + CHEST * 0.6, 44.0 * p.size, Color(0.6, 0.85, 1.0), 0.35 * fade)
	for index: int in 9:
		var x := (index - 4) * 6.8 * p.size
		var tall := (16.0 + 30.0 * _rnd(index + 2)) * grow * p.size
		var base := p.at + Vector2(x, 4 - absf(index - 4))
		var tip := base + Vector2((index - 4) * 2.6, -tall)
		var half := 3.8 * p.size
		_mesh.draw_colored_polygon(PackedVector2Array([base + Vector2(-half, 0), tip, base + Vector2(half, 0)]), Color(0.62, 0.86, 0.98, 0.82 * fade))
		_mesh.draw_colored_polygon(PackedVector2Array([base + Vector2(-half * 0.1, 0), tip, base + Vector2(half, 0)]), Color(0.86, 0.96, 1.0, 0.85 * fade))
	if u > 0.7:
		_burst(p.at + CHEST * 0.6, u * 60.0 - 34.0, 14, Color(0.85, 0.96, 1.0, fade), 1.6)


func _sparks(p: Playing, u: float) -> void:
	var center := p.at + CHEST * p.size
	_glow(center, 20.0, Color(1.0, 0.85, 0.5), 0.8 * (1.0 - u))
	for index: int in 14:
		var direction := Vector2.from_angle(TAU * _rnd(index))
		var reach := 32.0 * _out(u) * (0.4 + _rnd(index + 20))
		var at := center + direction * reach + Vector2(0, 24.0 * u * u)
		_mesh.draw_line(at, at - direction * 7.0 * (1.0 - u), Color(1.0, 0.86, 0.45, 1.0 - u), 1.2, true)


func _hit(p: Playing, u: float) -> void:
	var center := p.at + CHEST * p.size
	var points := PackedVector2Array()
	var grow := _out(minf(1.0, u * 2.5))
	for index: int in 16:
		var reach := (17.0 if index % 2 == 0 else 7.0) * grow * (0.8 + 0.4 * _rnd(index))
		points.append(center + Vector2.from_angle(TAU * index / 16.0) * reach)
	_mesh.draw_colored_polygon(points, Color(WHITE_HOT, 1.0 - u))
	_burst(center, 28.0 * _out(u), 9, Color(1.0, 0.55, 0.3, 1.0 - u), 1.5)


func _slash(p: Playing, u: float) -> void:
	var center := p.at + CHEST * p.size
	var side := 1.0 if p.to.x >= p.at.x else -1.0
	var grow := _out(minf(1.0, u * 2.2))
	var fade := 1.0 - _ramp(u, 0.35, 1.0)
	for layer: Array in [[1.0, Color(0.62, 0.85, 1.0, 0.45)], [0.55, Color(1, 1, 1, 0.95)]]:
		var points := PackedVector2Array()
		var inner := PackedVector2Array()
		for step: int in 19:
			var t := step / 18.0 * grow
			var angle := lerpf(-2.2, 1.0, t)
			var thick: float = 9.0 * sin(PI * step / 18.0) * layer[0]
			var direction := Vector2(cos(angle) * side, sin(angle))
			points.append(center + direction * 34.0 * p.size)
			inner.append(center + direction * (34.0 - thick) * p.size)
		inner.reverse()
		points.append_array(inner)
		_mesh.draw_colored_polygon(points, Color(layer[1], layer[1].a * fade))


func _aura(p: Playing, u: float) -> void:
	_rising_aura(p, u, Color("ffd766"), Color("fff6c8"))


func _dark_aura(p: Playing, u: float) -> void:
	_rising_aura(p, u, Color("4a1f63"), Color("b04ad8"))


func _rising_aura(p: Playing, u: float, body: Color, edge: Color) -> void:
	var fade := minf(1.0, minf(u * 5.0, (1.0 - u) * 4.0))
	_glow(p.at + CHEST, 52.0 * p.size, edge, 0.35 * fade)
	for index: int in 9:
		var x := (index - 4) * 6.0 * p.size
		var tall := (62.0 - absf(index - 4) * 9.0) * (0.8 + 0.2 * sin(p.age * 9.0 + index * 1.7)) * fade * p.size
		_flame(p.at + Vector2(x, 4), tall, 6.0 * p.size, sin(p.age * 6.0 + index) * 3.0, Color(body, 0.24))
	_embers(p, u, 18, edge)
	_ring(p.at, (22.0 + 5.0 * sin(p.age * 7.0)) * p.size, Color(edge, 0.7 * fade))


func _sigil(p: Playing, u: float) -> void:
	var fade := minf(1.0, minf(u * 4.0, (1.0 - u) * 4.0))
	var color := Color(1.0, 0.82, 0.4, 0.9 * fade)
	var radius := 38.0 * _out(minf(1.0, u * 4.0)) * p.size
	_ring(p.at, radius, color)
	_ring(p.at, radius * 0.86, color)
	for layer: int in 2:
		var square := PackedVector2Array()
		for corner: int in 5:
			var angle := TAU * corner / 4.0 + p.age * 0.7 + layer * PI / 4.0
			square.append(p.at + Vector2(cos(angle), sin(angle) * 0.28) * radius * 0.86)
		_mesh.draw_polyline(square, color, 1.0, true)
	for index: int in 8:
		var angle := TAU * index / 8.0 - p.age * 0.5
		var at := p.at + Vector2(cos(angle), sin(angle) * 0.28) * radius * 0.93
		_mesh.draw_colored_polygon(PackedVector2Array([at + Vector2(-1.6, 0), at + Vector2(-0.7, -40 * fade), at + Vector2(0.7, -40 * fade), at + Vector2(1.6, 0)]), Color(color, 0.22 * fade))
	_glow(p.at + Vector2(0, -8), 40.0 * p.size, Color(1.0, 0.8, 0.4), 0.3 * fade)


func _heal(p: Playing, u: float) -> void:
	var fade := minf(1.0, minf(u * 5.0, (1.0 - u) * 3.0))
	_glow(p.at + CHEST, 46.0 * p.size, Color(0.45, 0.95, 0.65), 0.4 * fade)
	for index: int in 12:
		var t := fposmod(_rnd(index) + p.age * 0.7, 1.0)
		var at := p.at + Vector2((_rnd(index + 7) - 0.5) * 46.0, -4.0 - 60.0 * t) * p.size
		var size := 2.6 * (1.0 - t * 0.5)
		var color := Color(0.75, 1.0, 0.82, fade * (1.0 - t))
		_mesh.draw_line(at - Vector2(size, 0), at + Vector2(size, 0), color, 1.5, true)
		_mesh.draw_line(at - Vector2(0, size), at + Vector2(0, size), color, 1.5, true)


func _shockwave(p: Playing, u: float) -> void:
	for lag: float in [0.0, 0.18]:
		var t := clampf((u - lag) / (1.0 - lag), 0.0, 1.0)
		_ring(p.at, 100.0 * _out(t) * p.size, Color(1.0, 0.95, 0.8, 0.65 * (1.0 - t)), 2.2 * (1.0 - t) + 0.4)
	_smoke_ring(p, u)


func _dust(p: Playing, u: float) -> void:
	_smoke_ring(p, u * 0.8 + 0.1)


func _petals(p: Playing, u: float) -> void:
	var fade := minf(1.0, minf(u * 5.0, (1.0 - u) * 4.0))
	for index: int in 34:
		var angle := TAU * _rnd(index) + p.age * (2.0 + _rnd(index + 3))
		var t := fposmod(_rnd(index + 11) + p.age * 0.35, 1.0)
		var at := p.at + Vector2(cos(angle) * (15.0 + 34.0 * t), -5.0 - 78.0 * t + sin(angle) * 6.0) * p.size
		_petal(at, angle * 2.0, 2.6, Color(0.97, 0.66, 0.74, fade))


func _rays(p: Playing, u: float) -> void:
	var fade := minf(1.0, minf(u * 4.0, (1.0 - u) * 4.0))
	for index: int in 7:
		var x := (index - 3) * 13.0
		var glint := 0.5 + 0.5 * sin(p.age * 2.0 + index * 1.9)
		_mesh.draw_colored_polygon(PackedVector2Array([p.at + Vector2(x * 0.4 - 5, -230), p.at + Vector2(x * 0.4 + 5, -230), p.at + Vector2(x + 10, 6), p.at + Vector2(x - 10, 6)]), Color(1.0, 0.95, 0.72, 0.13 * fade * (0.4 + glint)))
	_glow(p.at + CHEST, 50.0 * p.size, Color(1.0, 0.95, 0.75), 0.35 * fade)
	_embers(p, u, 12, Color("fff2b8"))


# These two go from hand to chest, all others stand at someone's feet.
func _arrow(p: Playing, u: float) -> void:
	var at := p.at.lerp(p.to, u)
	var direction := (p.to - p.at).normalized()
	_mesh.draw_line(at - direction * 26.0, at - direction * 9.0, Color(1, 1, 1, 0.3), 2.4, true)
	_mesh.draw_line(at - direction * 11.0, at + direction * 8.0, Color("6e4527"), 1.3, true)
	var side := direction.orthogonal() * 2.0
	_mesh.draw_colored_polygon(PackedVector2Array([at + direction * 13.0, at + direction * 7.0 + side, at + direction * 7.0 - side]), Color("d8dde2"))


func _bolt(p: Playing, u: float) -> void:
	var at := p.at.lerp(p.to, u)
	var direction := (p.to - p.at).normalized()
	for index: int in 6:
		_disc(at - direction * index * 5.0, 6.0 - index * 0.8, Color(0.56, 0.9, 1.0, 0.5 - index * 0.07))
	_disc(at, 4.0, WHITE_HOT)


# Reaches its goal at once, holds and dies away thinner and thinner.
func _beam(p: Playing, u: float) -> void:
	const STEPS: int = 24
	const REACH_SEC: float = 0.12
	const FADE_FROM: float = 0.75
	var along := (p.to - p.at) * _out(minf(1.0, p.age / REACH_SEC))
	var across := along.normalized().orthogonal()
	var half := 6.5 * minf(1.0, p.age / 0.06) * (1.0 - _ramp(u, FADE_FROM, 1.0)) * (1.0 + 0.08 * sin(p.age * 96.0))
	if half < 0.1 or along.length() < 1.0:
		return
	for layer: Array in [[1.25, Color("2f8fd0")], [1.0, Color("7fe0ff")], [0.55, Color.WHITE]]:
		var upper := PackedVector2Array()
		var lower := PackedVector2Array()
		for step: int in STEPS + 1:
			var t := float(step) / STEPS
			var wide: float = half * layer[0] * minf(1.0, sqrt(t * 8.0)) + 0.2
			var wave := 0.09 * half * sin(t * 22.0 - p.age * 54.0)
			upper.append(p.at + along * t - across * (wide + wave))
			lower.append(p.at + along * t + across * (wide - wave))
		lower.reverse()
		_mesh.draw_colored_polygon(upper + lower, layer[1])
	_glow(p.at + along, 20.0, Color(0.5, 0.88, 1.0), 0.7 * (1.0 - u))


# --- Shared strokes ---

# Rounder than MeshCanvas's circles, which are cut for sizes in pixels.
func _disc(center: Vector2, radius: float, color: Color) -> void:
	var sides := 12 if radius < 3.0 else 36
	var points := PackedVector2Array()
	for side: int in sides:
		points.append(center + Vector2.from_angle(TAU * side / sides) * radius)
	_mesh.draw_colored_polygon(points, color)


func _glow(center: Vector2, radius: float, color: Color, alpha: float) -> void:
	for ring: int in 10:
		_disc(center, radius * (1.0 - ring * 0.095), Color(color, alpha * 0.13))


func _ring(center: Vector2, radius: float, color: Color, width: float = 1.3) -> void:
	var points := PackedVector2Array()
	for step: int in 41:
		var angle := TAU * step / 40.0
		points.append(center + Vector2(cos(angle), sin(angle) * 0.28) * radius)
	_mesh.draw_polyline(points, color, width, true)


func _flame(base: Vector2, tall: float, half: float, lean: float, color: Color) -> void:
	if tall < 1.0:
		return
	_mesh.draw_colored_polygon(PackedVector2Array([base + Vector2(-half * 0.6, 0), base + Vector2(-half, -tall * 0.24), base + Vector2(-half * 0.5 + lean * 0.4, -tall * 0.6), base + Vector2(lean, -tall),
		base + Vector2(half * 0.55 + lean * 0.4, -tall * 0.55), base + Vector2(half, -tall * 0.22), base + Vector2(half * 0.6, 0)]), color)


func _burst(center: Vector2, reach: float, count: int, color: Color, width: float) -> void:
	for index: int in count:
		var direction := Vector2.from_angle(TAU * (index + _rnd(index) * 0.6) / count)
		_mesh.draw_line(center + direction * reach * 0.6, center + direction * reach, color, width, true)


func _embers(p: Playing, u: float, count: int, color: Color) -> void:
	var fade := minf(1.0, (1.0 - u) * 4.0)
	for index: int in count:
		var t := fposmod(_rnd(index) + p.age * (0.5 + 0.4 * _rnd(index + 5)), 1.0)
		var at := p.at + Vector2((_rnd(index + 9) - 0.5) * 50.0 + sin(p.age * 4.0 + index) * 3.0, -72.0 * t) * p.size
		_disc(at, 1.3 * (1.0 - t) + 0.3, Color(color, fade * (1.0 - t)))


func _smoke_ring(p: Playing, u: float) -> void:
	for index: int in 14:
		var angle := TAU * index / 14.0
		var at := p.at + Vector2(cos(angle) * 40.0, sin(angle) * 9.0 - 4.0) * _out(u) * p.size
		_disc(at, (3.0 + 6.0 * u) * p.size, Color(0.72, 0.67, 0.58, 0.4 * (1.0 - u)))


func _petal(at: Vector2, angle: float, size: float, color: Color) -> void:
	var along := Vector2.from_angle(angle) * size
	var side := along.orthogonal() * 0.5
	_mesh.draw_colored_polygon(PackedVector2Array([at - along, at + side, at + along, at - side]), color)


static func _ramp(value: float, from: float, to: float) -> float:
	return clampf((value - from) / (to - from), 0.0, 1.0)


static func _out(u: float) -> float:
	return 1.0 - (1.0 - u) * (1.0 - u) * (1.0 - u)


static func _rnd(n: int) -> float:
	return fposmod(sin(n * 127.1 + 3.7) * 43758.5453, 1.0)
