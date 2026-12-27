class_name StageScreenFx
extends Control
## What covers the whole frame: a flash, fading to and from black, a red
## moonlit veil and speed lines. Under the captions and title cards.

const VEIL_SEC: float = 0.6

## 0 clear to 1 black.
var _dark: float = 0.0
var _dark_to: float = 0.0
var _dark_rate: float = 1.0
var _flash: float = 0.0
var _flash_color := Color.WHITE
var _red: float = 0.0
var _is_red: bool = false
var _lines_left: float = 0.0
var _time: float = 0.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func flash(color: Color = Color.WHITE, strength: float = 0.9) -> void:
	_flash = strength
	_flash_color = color


## Fades to black (`amount` 1) or back (0) over `seconds`.
func fade_to(amount: float, seconds: float) -> void:
	_dark_to = amount
	_dark_rate = 1.0 / maxf(seconds, 0.01)


func is_dark() -> bool:
	return _dark_to > 0.5


## The red veil stays until the next scene.
func set_red(is_on: bool) -> void:
	_is_red = is_on


func show_speed_lines(seconds: float) -> void:
	_lines_left = seconds


func clear() -> void:
	_dark = 0.0
	_dark_to = 0.0
	_flash = 0.0
	_red = 0.0
	_is_red = false
	_lines_left = 0.0
	queue_redraw()


func advance(delta: float) -> void:
	var was_blank := _is_blank()
	_time += delta
	_dark = move_toward(_dark, _dark_to, delta * _dark_rate)
	_flash = maxf(0.0, _flash - delta * 3.4)
	_red = move_toward(_red, 1.0 if _is_red else 0.0, delta / VEIL_SEC)
	_lines_left -= delta
	if not (was_blank and _is_blank()):
		queue_redraw()


func _is_blank() -> bool:
	return _dark <= 0.0 and _flash <= 0.0 and _red <= 0.0 and _lines_left <= 0.0


func _draw() -> void:
	var frame := Rect2(Vector2.ZERO, size)
	if _red > 0.0:
		draw_rect(frame, Color(0.62, 0.05, 0.05, 0.3 * _red))
	if _lines_left > 0.0:
		_draw_speed_lines()
	if _flash > 0.0:
		draw_rect(frame, Color(_flash_color, _flash))
	if _dark > 0.0:
		draw_rect(frame, Color(0.02, 0.02, 0.04, _dark))


func _draw_speed_lines() -> void:
	var mesh := MeshCanvas.new()
	var center := size * Vector2(0.5, 0.5)
	var reach := size.length()
	var beat := int(_time * 15.0)
	for index: int in 54:
		var angle := TAU * (index + fposmod(sin((index + beat * 7) * 12.9) * 437.5, 1.0)) / 54.0
		var direction := Vector2.from_angle(angle)
		var side := direction.orthogonal() * (3.0 + 7.0 * fposmod(sin(index * 78.2 + beat) * 91.3, 1.0))
		var from := center + direction * size * (0.42 + 0.12 * fposmod(sin(index * 3.3 + beat) * 55.1, 1.0))
		mesh.draw_colored_polygon(PackedVector2Array([from, center + direction * reach + side, center + direction * reach - side]), Color(1, 1, 1, 0.5))
	mesh.commit(get_canvas_item())
