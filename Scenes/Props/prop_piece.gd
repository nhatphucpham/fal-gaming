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

## A glide from where it was, in stage units from its origin on the stage.
var _from := Vector2.ZERO
var _glide_sec: float = 0.0
var _glide_time: float = 0.0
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


func advance(delta: float, now: float) -> void:
	_glide_time += delta
	if carried != null and carried.is_coming and not is_gliding():
		carried.is_coming = false
		holder.puppet.carry(carried)
	look.seconds = now
	_open(delta)
	if (row.has_glow() or row.is_restless) and visible:
		queue_redraw()


## At once: the scene begins so.
func finish_opening() -> void:
	look.opening = float(is_open)
	queue_redraw()


func _open(delta: float) -> void:
	if row.open_seconds > 0.0 and look.opening != float(is_open):
		look.opening = move_toward(look.opening, float(is_open), delta / row.open_seconds)
		queue_redraw()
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
	visible = (holder == null or is_gliding()) and not (lens.is_along() and (row.is_set or lens.get_size(get_spot().x) <= 0.0))
	if not visible:
		return
	var spot := get_spot()
	var is_lying := row.is_flat and lens.kind == StageLens.Kind.ABOVE
	var lying := lens.lying if is_lying else PropLook.SIDE_LYING
	if lying != look.lying:
		look.lying = lying
		queue_redraw()
	_turn_to(lens)
	# One drawn as it is seen from above is not pressed flat as well.
	var place := lens.place_figure(spot.x) if is_lying or (look.seen == PropPack.ABOVE and row.pack.views.has(PropPack.ABOVE)) else lens.place(spot.x)
	transform = place * Transform2D(0.0, Vector2.ONE * SidePuppet.UNIT, 0.0, Vector2(0.0, spot.y))
	var shown_scale := _get_pixels_per_unit()
	if shown_scale > _painted_scale * ZOOM_STEP or shown_scale < _painted_scale / ZOOM_STEP:
		queue_redraw()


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
		queue_redraw()


## Around it as the lens sees it, in the picture's stage units.
func get_view(lens: StageLens) -> Rect2:
	if holder != null and is_instance_valid(holder) and not is_gliding():
		return holder.transform * (holder.puppet.transform * (holder.puppet.get_carried_place() * row.get_rect()))
	return lens.place(get_spot().x) * (Transform2D(0.0, Vector2.ONE * SidePuppet.UNIT, 0.0, Vector2(0.0, get_spot().y)) * row.get_rect())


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
	row.paint.call(_brush, look)
	if row.has_glow():
		PropGlow.paint(canvas, row.glow_at, row, look.seconds)
	canvas.commit(get_canvas_item())


func _get_pixels_per_unit() -> float:
	return absf((get_viewport().get_final_transform() * get_global_transform_with_canvas()).get_scale().x) if is_inside_tree() else 1.0
