class_name PropPiece
extends Node2D
## One prop on the stage: standing on the ground or on another one, on its
## way from hand to hand, or carried by somebody, when the figure paints it
## and the piece only knows where it is. PropKeeper moves it.

## Repainted when it is shown this much larger or smaller than it was painted.
const ZOOM_STEP: float = 1.15

var id: StringName
var row: PropCatalog.Row
var look: PropLook
## Where it stands, in stage units: along the stage and up from the ground.
var x: float = 0.0
var height: float = 0.0
var holder: StageActor
## Open or shut, for what has a lid or a door.
var is_open: bool = false
## What the holder's figure knows of it.
var carried: SideCarried
## Of scenery: who sits on it.
var rider: StageActor
## How far aside whoever sits on it is seen, along the stage.
var lane: float = 0.0
## Somebody who sits at the table it is on paints it (PropSeating).
var is_covered: bool = false
## Counts what has changed in the drawing, but for flames.
var version: int = 0

## A glide from where it was, in stage units from its origin on the stage.
var _from := Vector2.ZERO
var _glide_sec: float = 0.0
var _glide_time: float = 0.0
## Along the ground, behind everybody.
var _is_pushed: bool = false
var _brush := SideBrush.new()
var _painted_scale: float = 0.0


func _init(prop_id: StringName, color: Color) -> void:
	id = prop_id
	row = PropCatalog.get_row(prop_id)
	look = PropLook.new(color)


func is_gliding() -> bool:
	return _glide_time < _glide_sec


## Goes to its new place from `from` in `seconds`.
func glide(from: Vector2, seconds: float) -> void:
	_from = from
	_glide_sec = seconds
	_glide_time = 0.0
	_is_pushed = false


## Slides over the ground to `to`, as a stool is drawn up.
func push_to(to: float) -> void:
	const PUSH_SEC: float = 0.4
	glide(get_spot(), PUSH_SEC)
	_is_pushed = true
	x = to


## Changes hands or is put down, over everybody.
func is_flying() -> bool:
	return is_gliding() and not _is_pushed


## Of a stool: higher by `by` of its own units.
func raise(by: float) -> void:
	if look.raised != by:
		look.raised = by
		_change()


## Painted again and again.
func is_restless() -> bool:
	return row.has_glow() or row.is_restless


func _change() -> void:
	version += 1
	queue_redraw()


func advance(delta: float, now: float) -> void:
	_glide_time += delta
	if carried != null and carried.is_coming and not is_gliding():
		carried.is_coming = false
		holder.puppet.carry(carried)
	look.seconds = now
	_open(delta)
	if is_restless() and visible:
		queue_redraw()


## At once: the scene begins so.
func finish_opening() -> void:
	look.opening = float(is_open)
	_change()


func _open(delta: float) -> void:
	if row.open_seconds > 0.0 and look.opening != float(is_open):
		look.opening = move_toward(look.opening, float(is_open), delta / row.open_seconds)
		_change()
	if carried != null:
		carried.look.opening = look.opening


## Its origin on the stage, from the side: feet line 0, up is negative.
func get_spot() -> Vector2:
	var goal := Vector2(x, -height)
	if holder != null and is_instance_valid(holder):
		goal = holder.position + holder.puppet.position + holder.puppet.scale * holder.puppet.get_carried_place().origin
	if not is_gliding():
		return goal
	var part := smoothstep(0.0, 1.0, _glide_time / _glide_sec)
	return _from.lerp(goal, part)


## Puts it where `lens` sees it.
func show_in(lens: StageLens) -> void:
	visible = not is_covered and (holder == null or is_gliding()) and lens.get_size(get_spot().x) > 0.0
	# What a figure paints in its place is to be up to date as well.
	if not visible and not is_covered:
		return
	_look_from(lens)
	_turn_to(lens)
	transform = _get_place(lens)
	var shown_scale := _get_pixels_per_unit()
	if shown_scale > _painted_scale * ZOOM_STEP or shown_scale < _painted_scale / ZOOM_STEP:
		queue_redraw()


## Far to the right of the stage's line, seen along it, in stage units:
## scenery stands behind the characters, so beside their way there.
func get_aside(lens: StageLens) -> float:
	const BESIDE: float = 30.0
	if not lens.is_along():
		return 0.0
	return -lens.way * BESIDE if row.is_set and not row.is_across and not has_rider() else lane


func has_rider() -> bool:
	return rider != null and is_instance_valid(rider) and rider.visible and absf(rider.position.x - x) < row.size.x / 2.0 * SidePuppet.UNIT


func _get_place(lens: StageLens) -> Transform2D:
	var spot := get_spot()
	# One drawn as it is seen from above is not pressed flat as well.
	var is_drawn_above := (row.is_solid and not row.is_set) or row.is_flat or (row.pack != null and row.pack.views.has(PropPack.ABOVE))
	var place := lens.place_figure(spot.x) if is_drawn_above else lens.place(spot.x, get_aside(lens))
	if lens.kind != StageLens.Kind.ABOVE:
		place = lens.place(spot.x, get_aside(lens))
	else:
		spot.y *= lens.upright if is_drawn_above else 1.0
	return place * Transform2D(0.0, Vector2.ONE * SidePuppet.UNIT, 0.0, Vector2(0.0, spot.y))


# Lying and solid things are drawn for the eye that looks at them.
func _look_from(lens: StageLens) -> void:
	if not (row.is_flat or row.is_solid):
		return
	var is_above := lens.kind == StageLens.Kind.ABOVE
	var lying := lens.lying if is_above else PropLook.SIDE_LYING
	var upright := lens.upright if is_above else 1.0
	var eye: PropEye = null
	if lens.is_along() and row.is_solid:
		var spot := get_spot()
		var far := (StageLens.FAR_OFF + (spot.x - lens.eye_x) * lens.way) / SidePuppet.UNIT
		eye = PropEye.new(lens.way, far, (spot.y - StageLens.EYE_Y) / SidePuppet.UNIT, get_aside(lens) / SidePuppet.UNIT)
		eye.item = get_canvas_item()
		if eye.is_like(look.eye):
			eye = look.eye
	if lying != look.lying or upright != look.upright or eye != look.eye:
		look.lying = lying
		look.upright = upright
		look.eye = eye
		_change()


func _turn_to(lens: StageLens) -> void:
	if row.pack == null:
		return
	var seen := PropPack.SIDE
	if lens.kind == StageLens.Kind.ABOVE:
		seen = PropPack.ABOVE
	elif lens.is_along():
		seen = &"front" if lens.way < 0.0 else &"behind"
	elif lens.get_aim(1.0) > 0.0:
		seen = &"quarter"
	if seen != look.seen:
		look.seen = seen
		_change()


## Around it as the lens sees it, in the picture's stage units.
func get_view(lens: StageLens) -> Rect2:
	if holder != null and is_instance_valid(holder) and not is_gliding():
		return holder.transform * (holder.puppet.transform * (holder.puppet.get_carried_place() * row.get_rect()))
	return _get_place(lens) * row.get_rect()


func _draw() -> void:
	const STRAY_PX: float = 0.3
	_painted_scale = _get_pixels_per_unit()
	var pixel := 1.0 / maxf(_painted_scale, 0.01)
	var canvas := _brush.canvas
	canvas.clear()
	canvas.feather = pixel
	SideLine.set_pixel(pixel)
	canvas.tolerance = STRAY_PX * pixel
	canvas.transform = Transform2D()
	paint_on(_brush)
	canvas.commit(get_canvas_item())


## Its drawing, wherever the brush's canvas is.
func paint_on(brush: SideBrush) -> void:
	row.paint.call(brush, look)
	if row.has_glow():
		PropGlow.paint(brush.canvas, row.glow_at, row, look.seconds)


func _get_pixels_per_unit() -> float:
	return absf((get_viewport().get_final_transform() * get_global_transform_with_canvas()).get_scale().x) if is_inside_tree() else 1.0
