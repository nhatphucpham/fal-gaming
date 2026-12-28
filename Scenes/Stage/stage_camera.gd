class_name StageCamera
extends RefCounted
## The camera of the stage: where it looks (stage units) and how close
## (pixels per unit), easing from shot to shot, with a slow push on a held
## shot and a shake, or the move a script asks for (StageCameraMove). It
## holds numbers only; StageView applies them.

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
## How much of the wide shot is left when it pulls back from a face.
const PULL_ROOM: float = 1.3
const LEAST_PULL: float = 0.3
## Going closer goes to the heads of those who are framed, this share of the
## way up from their feet.
const HEAD_SHARE: float = 0.8
## How far up the whole sky is, in heights of the frame.
const SKY_HEIGHTS: float = 1.1

var x: float = 0.0
var zoom: float = 4.0
## The screen height (0..1 of the frame) and the stage height it shows.
var anchor: float = 0.68
var anchor_y: float = 0.0
var offset := Vector2.ZERO
## 0 looks at the stage, 1 at the sky over it.
var tilt: float = 0.0
## What the script adds to every shot: times as close, beside it (shares of
## the frame, right and down), and the feet's own place on the screen when
## it is not below 0.
var magnify: float = 1.0
var shift := Vector2.ZERO
var own_anchor: float = -1.0
## The shot is the sky itself.
var is_on_sky: bool = false

var _frame := Vector2(720, 1280)
## Where it is without its move.
var _x: float = 0.0
var _zoom: float = 4.0
var _tilt: float = 0.0
var _shift := Vector2.ZERO
var _move: StageCameraMove
## x, zoom, anchor and anchor_y where a glide began.
var _glide_from := Vector4.ZERO
var _to_x: float = 0.0
var _to_zoom: float = 4.0
var _to_anchor: float = 0.68
var _to_anchor_y: float = 0.0
## From the feet to what a move closer goes to, stage units.
var _focus: float = 0.0
var _push: float = 1.0
var _push_rate: float = PUSH_PER_SEC
var _shake: float = 0.0
var _shake_time: float = 0.0


func set_frame(size: Vector2) -> void:
	_frame = size
	_zoom = get_wide_zoom()
	zoom = _zoom


func get_wide_zoom() -> float:
	return minf(_frame.x / WIDE_SPAN * 1.25, _frame.y / WIDE_TALL)


## Where the feet are on the screen in an ordinary shot (0..1).
func get_feet_anchor() -> float:
	if own_anchor >= 0.0:
		return own_anchor
	return 0.69 if _frame.y > _frame.x else 0.8


## `seen_tall`: how high whoever is in it looks, 0 for nobody.
func show_wide(center_x: float, seen_tall: float = 0.0) -> void:
	_aim_at_feet(center_x, get_wide_zoom(), seen_tall)


## Frames characters standing at `spots`, `tall` units high at most and
## `seen_tall` as the lens sees them.
func show_group(spots: Array[float], tall: float, seen_tall: float) -> void:
	if spots.is_empty():
		show_wide(0.0)
		return
	var low: float = spots.min()
	var high: float = spots.max()
	var span := maxf(high - low + GROUP_ROOM, MEDIUM_SPAN)
	var fit := minf(_frame.x / span, _frame.y / (MEDIUM_TALL * maxf(tall / 60.0, 1.0)))
	_aim_at_feet((low + high) / 2.0, maxf(fit, get_wide_zoom() * 0.8), seen_tall)


## A character's face and shoulders; `head_y` is its head (above 0: below).
func show_close(center_x: float, head_y: float, scale: float) -> void:
	_aim(center_x, minf(_frame.x / (CLOSE_SPAN * scale), _frame.y / (CLOSE_TALL * scale)), 0.46, head_y + 3.0)


## Frames `span` stage units around `spot`, a little above the middle.
func show_spot(spot: Vector2, span: Vector2) -> void:
	_aim(spot.x, minf(_frame.x / span.x, _frame.y / span.y), 0.47, spot.y)


func push_in() -> void:
	_push_rate = PUSH_PER_SEC * 9.0


## Starts a move of StageCameraMove on the shot aimed at last; null ends the
## one that was.
func start_move(move: StageCameraMove) -> void:
	if _move != null:
		# Wherever the last one left it, it goes on from there.
		_zoom = zoom
		_x = x - _shift.x * _frame.x / zoom
	_move = move
	_push = 1.0
	_push_rate = 0.0 if move != null else PUSH_PER_SEC
	if move == null:
		return
	move.pull_to(maxf(get_wide_zoom() * PULL_ROOM / _to_zoom, LEAST_PULL))
	if move.id == StageCameraMove.GLIDE:
		_glide_from = Vector4(_x, _zoom, anchor, anchor_y)
	elif move.starts_apart(tilt):
		cut()


## Goes along with someone, without the delay of easing.
func carry(way: float) -> void:
	_x += way
	_to_x += way
	_glide_from.x += way


func shake(strength: float) -> void:
	_shake = maxf(_shake, strength)


## Jumps to the shot instead of easing (a new scene).
func cut() -> void:
	_x = _to_x
	_zoom = _to_zoom
	anchor = _to_anchor
	anchor_y = _to_anchor_y
	_tilt = float(is_on_sky)
	_shift = shift
	_lay_move()


func advance(delta: float) -> void:
	var step := 1.0 - exp(-EASE_PER_SEC * delta)
	_push = minf(_push + _push_rate * delta, PUSH_LIMIT if _push_rate <= PUSH_PER_SEC else 1.5)
	if _move != null:
		_move.advance(delta)
	if _move != null and _move.id == StageCameraMove.GLIDE:
		var gone := _glide_from.lerp(Vector4(_to_x, _to_zoom, _to_anchor, _to_anchor_y), _move.get_part())
		_x = gone.x
		_zoom = gone.y
		anchor = gone.z
		anchor_y = gone.w
	else:
		_x = lerpf(_x, _to_x, step)
		_zoom = lerpf(_zoom, _to_zoom * _push, step)
		anchor = lerpf(anchor, _to_anchor, step)
		anchor_y = lerpf(anchor_y, _to_anchor_y, step)
	_tilt = lerpf(_tilt, float(is_on_sky), step)
	_shift = _shift.lerp(shift, step)
	_lay_move()
	_shake = maxf(0.0, _shake - delta * 2.4)
	_shake_time += delta
	offset = Vector2(sin(_shake_time * 71.0), cos(_shake_time * 59.0)) * _shake * _shake * _frame.y * 0.014
	if _move != null:
		offset += _move.get_sway() * _frame.y


## The transform from stage units to frame pixels.
func get_transform() -> Transform2D:
	return Transform2D(0.0, Vector2(zoom, zoom), 0.0, Vector2(_frame.x / 2.0 - x * zoom, get_feet_y()) + offset)


## Screen y of the feet line.
func get_feet_y() -> float:
	var closer := maxf(_move.get_zoom() - 1.0, 0.0) if _move != null else 0.0
	return anchor * _frame.y - anchor_y * zoom + _focus * _zoom * closer + get_drop()


## How far the stage has sunk below the frame, by looking up.
func get_drop() -> float:
	return (tilt * SKY_HEIGHTS - _shift.y) * _frame.y


# What is seen: the shot with its move.
func _lay_move() -> void:
	zoom = _zoom
	x = _x
	var beside := _shift.x
	if _move != null:
		zoom *= _move.get_zoom()
		beside += _move.get_pan()
		if _move.is_tilting():
			_tilt = _move.get_tilt()
	tilt = _tilt
	x += beside * _frame.x / zoom


func _aim_at_feet(to_x: float, to_zoom: float, seen_tall: float) -> void:
	var focus := seen_tall * HEAD_SHARE
	_aim(to_x, to_zoom, get_feet_anchor() + focus * to_zoom * maxf(magnify - 1.0, 0.0) / _frame.y, 0.0)
	_focus = focus


func _aim(to_x: float, to_zoom: float, to_anchor: float, to_anchor_y: float) -> void:
	to_zoom *= magnify
	if _move == null and (not is_equal_approx(to_x, _to_x) or not is_equal_approx(to_zoom, _to_zoom)):
		_push = 1.0
		_push_rate = PUSH_PER_SEC
	_to_x = to_x
	_to_zoom = to_zoom
	_to_anchor = to_anchor
	_to_anchor_y = to_anchor_y
	_focus = 0.0
