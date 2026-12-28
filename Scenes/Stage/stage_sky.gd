class_name StageSky
extends Node2D
## The sky from the horizon to far above the frame, with clouds that drift
## and, at night, more stars: there while the camera looks up. It is painted
## in heights of the frame, 0 its upper edge when the camera is level.

## Up to here the sky is painted, and where its lower colour begins.
const TOP: float = -1.35
const LOW: float = 0.74
const DRIFT_PER_SEC: float = 0.006
const STARS: int = 150
const CLOUDS: int = 11
const BIRDS: int = 7

var _light: StageLight
var _size := Vector2(720, 1280)
var _clouds := Node2D.new()
var _seed: int = 3


func _init() -> void:
	add_child(_clouds)
	_clouds.draw.connect(_paint_clouds)


func show_light(light: StageLight) -> void:
	_light = light
	queue_redraw()
	_clouds.queue_redraw()


## `drop`: how many pixels lower than level the picture is.
func follow(size: Vector2, drop: float) -> void:
	if size != _size:
		_size = size
		queue_redraw()
		_clouds.queue_redraw()
	position.y = drop


func drift(time: float) -> void:
	_clouds.position.x = time * DRIFT_PER_SEC * _size.y


func _draw() -> void:
	if _light == null:
		return
	var tall := _size.y
	var bands: Array[Vector2] = [Vector2(TOP, 0.0), Vector2(0.0, LOW)]
	var colors: Array[Color] = [_light.sky_top.darkened(0.3), _light.sky_top, _light.sky_low]
	for index: int in bands.size():
		var corners := PackedVector2Array([Vector2(0, bands[index].x * tall), Vector2(_size.x, bands[index].x * tall), Vector2(_size.x, bands[index].y * tall), Vector2(0, bands[index].y * tall)])
		draw_polygon(corners, PackedColorArray([colors[index], colors[index], colors[index + 1], colors[index + 1]]))
	draw_rect(Rect2(0, LOW * tall, _size.x, tall), _light.sky_low)
	if _light.stars <= 0.0:
		return
	var dice := RandomNumberGenerator.new()
	dice.seed = 5
	for index: int in STARS:
		var at := Vector2(dice.randf() * _size.x, dice.randf_range(TOP, 0.45) * tall)
		draw_circle(at, dice.randf_range(0.7, 2.1) * tall / 1280.0, Color(1, 1, 0.92, dice.randf_range(0.25, 0.95) * _light.stars), true, -1.0, true)


func _paint_clouds() -> void:
	if _light == null:
		return
	var b := StageBrush.new(_light)
	b.dice.seed = _seed
	var unit := _size.y
	var lit := _light.disc.lerp(_light.sky_low, 0.35)
	if _light.stars > 0.5:
		lit = _light.sky_low.lerp(_light.sky_top, 0.25)
	for index: int in CLOUDS:
		var part := index / float(CLOUDS - 1)
		var at := Vector2(b.dice.randf_range(-0.5, 1.15) * _size.x, lerpf(TOP + 0.12, 0.28, part) * unit)
		_paint_cloud(b, at, b.dice.randf_range(0.09, 0.2) * minf(unit, _size.x * 1.3), lit)
	if _light.stars < 0.5:
		var flock := Vector2(0.42 * _size.x, -0.62 * unit)
		for index: int in BIRDS:
			var side := -1.0 if index % 2 == 0 else 1.0
			_paint_bird(b, flock + Vector2(side * ceilf(index / 2.0) * 0.05, ceilf(index / 2.0) * 0.026) * unit, 0.013 * unit)
	b.finish(_clouds)


# Heaped lobes on a flat base, lighter towards the sun.
func _paint_cloud(b: StageBrush, at: Vector2, size: float, color: Color) -> void:
	var lobes: Array[Vector3] = []
	var count := b.dice.randi_range(5, 7)
	for index: int in count:
		var part := index / float(count - 1) * 2.0 - 1.0
		var high := (1.0 - part * part) * b.dice.randf_range(0.12, 0.62)
		lobes.append(Vector3((part + b.dice.randf_range(-0.1, 0.1)) * size * 1.35, -size * high, size * lerpf(0.52, 0.26, absf(part)) * b.dice.randf_range(0.8, 1.15)))
	for layer: int in 3:
		var tone := color.lerp(_light.sky_top, [0.42, 0.2, 0.0][layer])
		var lift := Vector2(-size * 0.04, -size * 0.09) * layer
		for lobe: Vector3 in lobes:
			b.oval(at + Vector2(lobe.x, lobe.y) + lift, Vector2(lobe.z, lobe.z * 0.8) * (1.0 - 0.13 * layer), Color(tone, 0.9))


func _paint_bird(b: StageBrush, at: Vector2, wing: float) -> void:
	var color := _light.near.lerp(_light.sky_top, 0.25)
	for side: float in [-1.0, 1.0]:
		b.poly(PackedVector2Array([at, at + Vector2(side * wing * 0.5, -wing * 0.42), at + Vector2(side * wing, -wing * 0.16), at + Vector2(side * wing * 0.48, -wing * 0.24)]), color)
