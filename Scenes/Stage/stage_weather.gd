class_name StageWeather
extends Control
## Rain, snow, mist, falling petals... over the stage, painted by FxSky:
## functions of the time alone, so nothing is simulated and a film repeats
## exactly. `behind` is the part between the backdrop and the characters.
## Redraws only while there is weather, at most 30 times a second.

var weather_id: StringName = &"weather.clear":
	set(value):
		weather_id = value
		behind.queue_redraw()
		_shot.effect = StageEffects.find(value) if StageEffects.has(value) else null
		if _shot.effect != null:
			_shot.colors = _shot.effect.colors
		_redraw()
var behind := Control.new()

var _shot := FxShot.new()
var _slot: int = -1
var _pen := FxPen.new()


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	behind.mouse_filter = Control.MOUSE_FILTER_IGNORE
	behind.draw.connect(_draw_behind)


func advance(time: float) -> void:
	_shot.time = time
	var slot := IdleTicks.step_at(time)
	if slot != _slot and _shot.effect != null:
		_slot = slot
		_redraw()


func _redraw() -> void:
	queue_redraw()
	if _shot.effect != null and _shot.effect.behind.is_valid():
		behind.queue_redraw()


func _draw() -> void:
	if _shot.effect != null:
		_paint(self, _shot.effect.over)


func _draw_behind() -> void:
	if _shot.effect != null and _shot.effect.behind.is_valid():
		_paint(behind, _shot.effect.behind)


func _paint(layer: Control, painter: Callable) -> void:
	_shot.fit_frame(size)
	_pen.fit(layer)
	_pen.begin(_shot.home, 1.0)
	painter.call(_pen, _shot)
	_pen.canvas.commit(layer.get_canvas_item())
