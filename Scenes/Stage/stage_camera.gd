class_name StageCamera
extends RefCounted
## The camera of the stage: where it looks (stage units) and how close
## (pixels per unit), easing from shot to shot, with a slow push on a held
## shot and a shake. It holds numbers only; StageView applies them.

const EASE_PER_SEC: float = 3.6
const WIDE_SPAN: float = 210.0
const WIDE_TALL: float = 150.0
const MEDIUM_SPAN: float = 80.0
const MEDIUM_TALL: float = 100.0
const CLOSE_SPAN: float = 46.0
const CLOSE_TALL: float = 50.0
## Room left at each side of a group.
const GROUP_ROOM: float = 58.0
const PUSH_PER_SEC: float = 0.012
const PUSH_LIMIT: float = 1.12

var x: float = 0.0
var zoom: float = 4.0
## The screen height (0..1 of the frame) and the stage height it shows.
var anchor: float = 0.68
var anchor_y: float = 0.0
var offset := Vector2.ZERO

var _frame := Vector2(720, 1280)
var _to_x: float = 0.0
var _to_zoom: float = 4.0
var _to_anchor: float = 0.68
var _to_anchor_y: float = 0.0
var _push: float = 1.0
var _push_rate: float = PUSH_PER_SEC
var _shake: float = 0.0
var _shake_time: float = 0.0


func set_frame(size: Vector2) -> void:
	_frame = size
	zoom = get_wide_zoom()


func get_wide_zoom() -> float:
	return minf(_frame.x / WIDE_SPAN * 1.25, _frame.y / WIDE_TALL)


## Where the feet are on the screen in an ordinary shot (0..1).
func get_feet_anchor() -> float:
	return 0.69 if _frame.y > _frame.x else 0.8


func show_wide(center_x: float) -> void:
	_aim(center_x, get_wide_zoom(), get_feet_anchor(), 0.0)


## Frames characters standing at `spots`, `tall` units high at most.
func show_group(spots: Array[float], tall: float) -> void:
	if spots.is_empty():
		show_wide(0.0)
		return
	var low: float = spots.min()
	var high: float = spots.max()
	var span := maxf(high - low + GROUP_ROOM, MEDIUM_SPAN)
	var fit := minf(_frame.x / span, _frame.y / (MEDIUM_TALL * maxf(tall / 60.0, 1.0)))
	_aim((low + high) / 2.0, maxf(fit, get_wide_zoom() * 0.8), get_feet_anchor(), 0.0)


## A character's face and shoulders; `head_y` is its head (above 0: below).
func show_close(center_x: float, head_y: float, scale: float) -> void:
	_aim(center_x, minf(_frame.x / (CLOSE_SPAN * scale), _frame.y / (CLOSE_TALL * scale)), 0.46, head_y + 3.0)


func push_in() -> void:
	_push_rate = PUSH_PER_SEC * 9.0


func shake(strength: float) -> void:
	_shake = maxf(_shake, strength)


## Jumps to the shot instead of easing (a new scene).
func cut() -> void:
	x = _to_x
	zoom = _to_zoom
	anchor = _to_anchor
	anchor_y = _to_anchor_y


func advance(delta: float) -> void:
	var step := 1.0 - exp(-EASE_PER_SEC * delta)
	_push = minf(_push + _push_rate * delta, PUSH_LIMIT if _push_rate <= PUSH_PER_SEC else 1.5)
	x = lerpf(x, _to_x, step)
	zoom = lerpf(zoom, _to_zoom * _push, step)
	anchor = lerpf(anchor, _to_anchor, step)
	anchor_y = lerpf(anchor_y, _to_anchor_y, step)
	_shake = maxf(0.0, _shake - delta * 2.4)
	_shake_time += delta
	offset = Vector2(sin(_shake_time * 71.0), cos(_shake_time * 59.0)) * _shake * _shake * _frame.y * 0.014


## The transform from stage units to frame pixels.
func get_transform() -> Transform2D:
	return Transform2D(0.0, Vector2(zoom, zoom), 0.0, Vector2(_frame.x / 2.0 - x * zoom, get_feet_y()) + offset)


## Screen y of the feet line.
func get_feet_y() -> float:
	return anchor * _frame.y - anchor_y * zoom


func _aim(to_x: float, to_zoom: float, to_anchor: float, to_anchor_y: float) -> void:
	if not is_equal_approx(to_x, _to_x) or not is_equal_approx(to_zoom, _to_zoom):
		_push = 1.0
		_push_rate = PUSH_PER_SEC
	_to_x = to_x
	_to_zoom = to_zoom
	_to_anchor = to_anchor
	_to_anchor_y = to_anchor_y
