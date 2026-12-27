class_name StageWeather
extends Control
## Rain, snow, mist, falling petals... over the stage, in frame pixels. The
## drops are a function of the time alone, so nothing is simulated and a
## film repeats exactly. Redraws only while there is weather, at most 30
## times a second.

const RAIN := Color(0.78, 0.86, 1.0, 0.42)
## Frame height the sizes below are made for.
const DESIGN_HEIGHT: float = 1280.0
const PAINTERS: Dictionary[StringName, StringName] = {
	&"weather.rain": &"_rain", &"weather.storm": &"_storm", &"weather.snow": &"_snow", &"weather.fog": &"_fog",
	&"weather.petals": &"_petals", &"weather.leaves": &"_leaves", &"weather.embers": &"_embers",
}

var weather_id: StringName = &"weather.clear":
	set(value):
		weather_id = value
		queue_redraw()

var _time: float = 0.0
var _slot: int = -1
var _mesh := MeshCanvas.new()


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func advance(time: float) -> void:
	_time = time
	var slot := IdleTicks.step_at(time)
	if slot != _slot and PAINTERS.has(weather_id):
		_slot = slot
		queue_redraw()


func _draw() -> void:
	if PAINTERS.has(weather_id):
		Callable(self, PAINTERS[weather_id]).call()
		_mesh.commit(get_canvas_item())


func _rain() -> void:
	_drops(120, 0.16)


func _storm() -> void:
	_drops(230, 0.42)


func _drops(count: int, slant: float) -> void:
	var unit := size.y / DESIGN_HEIGHT
	for index: int in count:
		var depth := 0.5 + 0.5 * _rnd(index + 300)
		var fall := fposmod(_rnd(index) + _time * 1.5 * depth, 1.0)
		var at := Vector2((_rnd(index + 77) * 1.5 - 0.1) * size.x - fall * size.y * slant, (fall * 1.15 - 0.1) * size.y)
		var tail := Vector2(slant, -1.0) * 46.0 * depth * unit
		_mesh.draw_line(at, at + tail, Color(RAIN, RAIN.a * depth), 2.0 * depth * unit, true)
		if index % 5 == 0:
			var splash := Vector2(_rnd(index + int(_time * 5.0 + _rnd(index))) * size.x, lerpf(0.68, 1.0, _rnd(index * 3 + int(_time * 5.0))) * size.y)
			_mesh.draw_line(splash - Vector2(7, 0) * unit, splash + Vector2(7, 0) * unit, Color(RAIN, 0.3), 2.0 * unit, true)


func _snow() -> void:
	var unit := size.y / DESIGN_HEIGHT
	for index: int in 110:
		var depth := 0.35 + 0.65 * _rnd(index + 300)
		var fall := fposmod(_rnd(index) + _time * 0.11 * depth, 1.0)
		var at := Vector2(fposmod(_rnd(index + 77) + sin(_time * 0.8 + index) * 0.03, 1.0) * size.x, (fall * 1.1 - 0.05) * size.y)
		_mesh.draw_circle(at, 5.5 * depth * unit, Color(1, 1, 1, 0.85 * depth))


func _fog() -> void:
	var unit := size.y / DESIGN_HEIGHT
	for index: int in 9:
		var x := fposmod(_rnd(index) + _time * 0.012 * (1.0 + _rnd(index + 4)), 1.4) - 0.2
		var center := Vector2(x * size.x, lerpf(0.42, 0.86, _rnd(index + 8)) * size.y)
		for ring: int in 6:
			var half := Vector2(420, 90) * unit * (1.0 - ring * 0.15)
			var points := PackedVector2Array()
			for step: int in 28:
				points.append(center + Vector2.from_angle(TAU * step / 28.0) * half)
			_mesh.draw_colored_polygon(points, Color(0.9, 0.92, 0.95, 0.05))


func _petals() -> void:
	_flakes(46, 0.09, Color("f4a7bc"), 9.0)


func _leaves() -> void:
	_flakes(34, 0.12, Color("c98b3a"), 12.0)


func _flakes(count: int, speed: float, color: Color, length: float) -> void:
	var unit := size.y / DESIGN_HEIGHT
	for index: int in count:
		var depth := 0.5 + 0.5 * _rnd(index + 300)
		var fall := fposmod(_rnd(index) + _time * speed * depth, 1.0)
		var at := Vector2((fposmod(_rnd(index + 77) - _time * 0.05 * depth, 1.0) * 1.1 - 0.05) * size.x + sin(_time * 1.6 + index) * 22.0 * unit, (fall * 1.1 - 0.05) * size.y)
		var along := Vector2.from_angle(_time * (1.0 + _rnd(index + 5)) + index) * length * depth * unit
		var side := along.orthogonal() * (0.2 + 0.35 * absf(sin(_time * 2.0 + index)))
		_mesh.draw_colored_polygon(PackedVector2Array([at - along, at + side, at + along, at - side]), Color(color.lightened(0.25 * _rnd(index + 6)), 0.9))


func _embers() -> void:
	var unit := size.y / DESIGN_HEIGHT
	for index: int in 60:
		var depth := 0.4 + 0.6 * _rnd(index + 300)
		var rise := fposmod(_rnd(index) + _time * 0.14 * depth, 1.0)
		var at := Vector2(fposmod(_rnd(index + 77) + _time * 0.03, 1.0) * size.x + sin(_time * 2.2 + index) * 14.0 * unit, (1.05 - rise * 1.1) * size.y)
		var glow := 0.5 + 0.5 * sin(_time * 7.0 + index * 2.0)
		_mesh.draw_circle(at, 9.0 * depth * unit, Color(1.0, 0.45, 0.15, 0.13 * glow))
		_mesh.draw_circle(at, 3.0 * depth * unit, Color(1.0, 0.75, 0.35, 0.9 * (1.0 - rise)))


static func _rnd(n: int) -> float:
	return fposmod(sin(n * 91.7 + 1.3) * 43758.5453, 1.0)
