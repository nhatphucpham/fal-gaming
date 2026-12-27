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

var _place_id: StringName = &"place.mountain"
var _layers: Array[Node2D] = []


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	for depth: int in DEPTHS.size():
		var layer := Node2D.new()
		layer.draw.connect(_paint_layer.bind(layer, depth))
		add_child(layer)
		_layers.append(layer)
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
	for index: int in _layers.size():
		var depth := DEPTHS[index]
		var layer_zoom := wide_zoom * pow(zoom / wide_zoom, depth)
		_layers[index].scale = Vector2(layer_zoom, layer_zoom)
		_layers[index].position = Vector2(size.x / 2.0 - camera_x * depth * layer_zoom, lerpf(rest_y, feet_y, depth))


# The sky fills the frame and stays put.
func _draw() -> void:
	if StagePlaces.PLAIN.has(_place_id):
		draw_rect(Rect2(Vector2.ZERO, size), StagePlaces.PLAIN[_place_id])
		return
	var low := size.y * 0.74
	var corners := PackedVector2Array([Vector2.ZERO, Vector2(size.x, 0), Vector2(size.x, low), Vector2(0, low)])
	draw_polygon(corners, PackedColorArray([light.sky_top, light.sky_top, light.sky_low, light.sky_low]))
	draw_rect(Rect2(0, low, size.x, size.y - low), light.sky_low)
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
	StagePlaces.paint(_place_id, depth, brush)
	brush.finish(layer)
