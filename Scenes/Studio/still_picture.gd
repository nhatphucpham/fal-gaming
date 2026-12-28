class_name StillPicture
extends Control
## A painted still with round corners. Until StillPainter has painted it,
## its ground.

const RADIUS: float = 10.0
const CORNER_POINTS: int = 5
## Shown larger than this many times its size, it is painted again.
const MAX_STRETCH: float = 1.15

var order: StillPainter.Order:
	set(value):
		if order != null and value.key == order.key:
			return
		order = value
		_texture = StillPainter.find(order)
		queue_redraw()
		_ask()

var _texture: Texture2D
var _ground: Color


func _init(new_order: StillPainter.Order, ground: Color = StudioTheme.GROUND) -> void:
	_ground = ground
	order = new_order
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	resized.connect(_ask)


func _enter_tree() -> void:
	_ask()


func _exit_tree() -> void:
	if StillPainter.instance != null:
		StillPainter.instance.forget(self)


func _ask() -> void:
	if is_inside_tree() and not is_sharp() and StillPainter.instance != null:
		StillPainter.instance.ask(self)


## In pixels of the screen.
func get_shown_size() -> Vector2:
	return size * get_viewport().get_final_transform().get_scale().x


## Whether it is painted, and large enough for how it is shown.
func is_sharp() -> bool:
	if _texture == null:
		return false
	var shown := get_shown_size()
	return minf(maxf(shown.x, shown.y), StillPainter.MAX_SIDE) <= maxf(_texture.get_width(), _texture.get_height()) * MAX_STRETCH


## Whether the window shows any of it.
func is_in_sight() -> bool:
	if not is_visible_in_tree() or size.x < 1.0 or size.y < 1.0:
		return false
	var parent := get_parent()
	while parent != null:
		if parent is ScrollContainer:
			return (parent as Control).get_global_rect().intersects(get_global_rect())
		parent = parent.get_parent()
	return true


func show_picture(texture: Texture2D) -> void:
	_texture = texture
	queue_redraw()


func _draw() -> void:
	var points := _make_corners()
	if _texture == null:
		draw_colored_polygon(points, _ground)
		return
	# The picture covers the frame, whatever its shape.
	var shape := _texture.get_size()
	var seen := size * minf(shape.x / size.x, shape.y / size.y) / shape
	var places := PackedVector2Array()
	for point: Vector2 in points:
		places.append((Vector2.ONE - seen) / 2.0 + point / size * seen)
	draw_colored_polygon(points, Color.WHITE, places, _texture)


func _make_corners() -> PackedVector2Array:
	var points := PackedVector2Array()
	var inner := Rect2(Vector2.ZERO, size).grow(-RADIUS)
	for corner: int in 4:
		var centre := Vector2(inner.end.x if corner in [0, 3] else inner.position.x, inner.end.y if corner < 2 else inner.position.y)
		for step: int in CORNER_POINTS:
			points.append(centre + Vector2.from_angle((corner + step / (CORNER_POINTS - 1.0)) * PI / 2.0) * RADIUS)
	return points
