class_name StageBackdrop
extends Control
## The painted place behind the characters, in layers that move at their
## own depth when the camera does (parallax). Each layer is painted once
## per scene in stage units (feet line at y 0, up is negative) and then
## only moved, so a camera move costs no redraw. Places are painters
## registered in StagePlaces.
## [codeblock]
## backdrop.show_place(&"place.mountain", &"time.night")
## backdrop.follow(camera_x, zoom, wide_zoom, feet_y, resting_feet_y)
## [/codeblock]

## How much of the camera's move each layer takes, back to front.
const DEPTHS: Array[float] = [0.12, 0.35, 0.65, 1.0]
const FAR: int = 0
const MID: int = 1
const NEAR: int = 2
const GROUND: int = 3
const STAR_COUNT: int = 90

var light := StageLight.new(&"time.day")
## Over each layer, moving with it: what happens to the place (StageDisasters).
var sets: Array[Node2D] = []
## Someone else paints the houses of the place, to burn or fall.
var is_without_houses: bool = false

var _place_id: StringName = &"place.mountain"
var _layers: Array[Node2D] = []
var _camera_x: float = 0.0
var _zoom: float = 1.0
var _wide_zoom: float = 1.0
var _feet_y: float = 0.0
var _rest_y: float = 0.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	for depth: int in DEPTHS.size():
		var layer := Node2D.new()
		layer.draw.connect(_paint_layer.bind(layer, depth))
		add_child(layer)
		_layers.append(layer)
		sets.append(Node2D.new())
		layer.add_child(sets[depth])
	resized.connect(queue_redraw)


func show_place(place_id: StringName, time_id: StringName) -> void:
	_place_id = place_id
	light = StageLight.new(time_id)
	queue_redraw()
	for layer: Node2D in _layers:
		layer.queue_redraw()


## Moves the layers with the camera: at `camera_x` with `zoom` pixels per
## unit, where `wide_zoom` is the widest shot, the feet at screen y
## `feet_y` and at `rest_y` in an ordinary shot.
func follow(camera_x: float, zoom: float, wide_zoom: float, feet_y: float, rest_y: float) -> void:
	_camera_x = camera_x
	_zoom = zoom
	_wide_zoom = wide_zoom
	_feet_y = feet_y
	_rest_y = rest_y
	for index: int in _layers.size():
		_layers[index].transform = get_transform_at(DEPTHS[index])


## Where a layer of `depth` is now: its stage units to pixels.
func get_transform_at(depth: float) -> Transform2D:
	var layer_zoom := _wide_zoom * pow(_zoom / _wide_zoom, depth)
	return Transform2D(0.0, Vector2(layer_zoom, layer_zoom), 0.0, Vector2(size.x / 2.0 - _camera_x * depth * layer_zoom, lerpf(_rest_y, _feet_y, depth)))


# The sky fills the frame and stays put.
func _draw() -> void:
	if StagePlaces.PLAIN.has(_place_id):
		draw_rect(Rect2(Vector2.ZERO, size), StagePlaces.PLAIN[_place_id])
		return
	var low := size.y * 0.74
	# A little past the frame: the ground may shake.
	var past := size.y * 0.03
	var corners := PackedVector2Array([Vector2(-past, -past), Vector2(size.x + past, -past), Vector2(size.x + past, low), Vector2(-past, low)])
	draw_polygon(corners, PackedColorArray([light.sky_top, light.sky_top, light.sky_low, light.sky_low]))
	draw_rect(Rect2(-past, low, size.x + past * 2.0, size.y - low + past), light.sky_low)
	if light.stars <= 0.0:
		return
	var dice := RandomNumberGenerator.new()
	dice.seed = 7
	for index: int in STAR_COUNT:
		var at := Vector2(dice.randf() * size.x, dice.randf() * low * 0.7)
		draw_circle(at, dice.randf_range(0.7, 1.9) * size.y / 1280.0, Color(1, 1, 0.92, dice.randf_range(0.25, 0.9) * light.stars), true, -1.0, true)


func _paint_layer(layer: Node2D, depth: int) -> void:
	if StagePlaces.PLAIN.has(_place_id):
		return
	var brush := StageBrush.new(light)
	brush.is_without_houses = is_without_houses
	StagePlaces.paint(_place_id, depth, brush)
	brush.finish(layer)
