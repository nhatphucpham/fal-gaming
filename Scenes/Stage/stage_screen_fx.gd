class_name StageScreenFx
extends Control
## What veils the whole frame: a flash, fading to and from black and a red
## moonlit veil. Under the captions and title cards; effects with a drawing
## of their own are StageFrameFx's.

const VEIL_SEC: float = 0.6

## 0 clear to 1 black.
var _dark: float = 0.0
var _dark_to: float = 0.0
var _dark_rate: float = 1.0
var _flash: float = 0.0
var _flash_color := Color.WHITE
var _red: float = 0.0
var _is_red: bool = false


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


func clear() -> void:
	_dark = 0.0
	_dark_to = 0.0
	_flash = 0.0
	_red = 0.0
	_is_red = false
	queue_redraw()


func advance(delta: float) -> void:
	var was_blank := _is_blank()
	_dark = move_toward(_dark, _dark_to, delta * _dark_rate)
	_flash = maxf(0.0, _flash - delta * 3.4)
	_red = move_toward(_red, 1.0 if _is_red else 0.0, delta / VEIL_SEC)
	if not (was_blank and _is_blank()):
		queue_redraw()


func _is_blank() -> bool:
	return _dark <= 0.0 and _flash <= 0.0 and _red <= 0.0


func _draw() -> void:
	var frame := Rect2(Vector2.ZERO, size)
	if _red > 0.0:
		draw_rect(frame, Color(0.62, 0.05, 0.05, 0.3 * _red))
	if _flash > 0.0:
		draw_rect(frame, Color(_flash_color, _flash))
	if _dark > 0.0:
		draw_rect(frame, Color(0.02, 0.02, 0.04, _dark))
