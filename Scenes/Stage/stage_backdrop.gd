class_name StageBackdrop
extends Control
## The painted place behind the characters, in layers that move at their
## own depth when the camera does (parallax). Each layer is painted once
## per scene in stage units (feet line at y 0, up is negative) and then
## only moved, so a camera move costs no redraw. Places are painters
## registered in StagePlaces.
## [codeblock]
## backdrop.show_place(&"place.mountain", &"time.night")
## backdrop.follow(camera, lens, frame_size)
## [/codeblock]

## How much of the camera's move each layer takes, back to front. That of the
## ground is what the cast's feet take.
const DEPTHS: Array[float] = [0.12, 0.35, 0.65, 1.0]
const FAR: int = 0
const MID: int = 1
const NEAR: int = 2
const GROUND: int = 3
const STAR_COUNT: int = 90
## What stands behind the ground is painted with its feet at y 0 and hidden
## by the ground up to -9; it is lifted to the ground's far end.
const LIFT: float = -9.0 - StageBrush.GROUND_TOP
## How much of the camera's move the ground's far end takes: not as little as
## NEAR, or grass would lean too far with it.
const GROUND_END_DEPTH: float = 0.82

## Half as wide as what is repeated of each layer when a long walk leaves the
## painted middle behind.
const REPEAT_HALVES: Array[float] = [330.0, 300.0, 236.0, 192.0]
## Seen along the road, how large the layer behind the road's end is.
const END_SCALES: Dictionary[StringName, float] = {&"place.gate": 0.5, &"place.palace": 0.42, &"place.temple": 0.5, &"place.tent": 0.6}
## The clouds under a camera high above, nearer to it than the ground.
const CLOUD_DEPTH: float = 1.7

var light := StageLight.new(&"time.day")
## Over each layer, moving with it: what happens to the place (StageDisasters).
var sets: Array[Node2D] = []
## Someone else paints the houses of the place, to burn or fall.
var is_without_houses: bool = false
## The camera looks at the stage from its side, where `get_ground_transform` holds.
var is_from_side: bool = true
## Belongs over the characters: clouds between them and a camera above.
var over := Node2D.new()

var _place_id: StringName = &"place.mountain"
# Seen along the road, how large the layers behind its end are.
var _end_scale: float = 0.8
var _time_id: StringName = &"time.day"
var _layers: Array[Node2D] = []
## Each layer again beside itself, for long walks; see REPEAT_HALVES.
var _repeats: Array[Control] = []
var _is_endless: bool = false
var _is_plain: bool = false
## Made when a film first looks that way; most never do.
var _sky: StageSky
var _avenue: StageAvenue
var _aerial: StageAerial
## Each layer's scenery, for the layer and its repeats, and what it shows.
var _scenery: Dictionary[int, ArrayMesh] = {}
var _scenery_key: String = ""
var _time: float = 0.0
var _camera: StageCamera


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	for depth: int in DEPTHS.size():
		var layer := Node2D.new()
		layer.draw.connect(_paint_layer.bind(layer, depth))
		add_child(layer)
		_layers.append(layer)
		sets.append(Node2D.new())
		add_child(sets[depth])
	over.visible = false
	over.draw.connect(_paint_over)
	resized.connect(queue_redraw)


## `is_endless`: somebody walks along the road for long in this scene.
func show_place(place_id: StringName, time_id: StringName, is_endless: bool = false) -> void:
	_place_id = place_id
	var place := StagePlaces.find(place_id)
	_end_scale = place.get_end_scale() if place != null else END_SCALES.get(place_id, 0.8)
	_time_id = time_id
	_is_plain = StagePlaces.PLAIN.has(place_id)
	_is_endless = is_endless and not _is_plain
	light = StageLight.new(time_id)
	queue_redraw()
	for layer: Node2D in _layers:
		layer.queue_redraw()
	if _sky != null:
		_sky.show_light(light)
	if _avenue != null:
		_avenue.show_place(place_id, light)
	if _aerial != null:
		_aerial.show_place(place_id, light)
	over.queue_redraw()
	_set_repeated(_is_endless)


## Seen from the side, the ground: its stage units to pixels. It leans as the
## camera goes sideways, what is farther staying behind.
func get_ground_transform() -> Transform2D:
	var ground := _get_transform_at(1.0)
	# A long walk goes too far for that.
	if not _is_endless:
		ground.y.x = (_get_transform_at(GROUND_END_DEPTH).origin.x - ground.origin.x) / StageBrush.GROUND_TOP
	return ground


## The same for whoever stands on the ground at `y`: upright, and growing
## less than the cast does as the camera goes closer.
func get_lane_transform(y: float) -> Transform2D:
	var lane := _get_transform_at(lerpf(1.0, DEPTHS[NEAR], y / StageBrush.GROUND_TOP))
	lane.origin = get_ground_transform() * Vector2(0, y) - Vector2(0, y) * lane.y.y
	return lane


func _get_layer_transform(index: int) -> Transform2D:
	if index == GROUND:
		return get_ground_transform()
	return _get_transform_at(DEPTHS[index]).translated_local(Vector2(0, -LIFT))


# Of what is upright at one depth.
func _get_transform_at(depth: float) -> Transform2D:
	var wide_zoom := _camera.get_wide_zoom()
	var layer_zoom := wide_zoom * pow(_camera.zoom / wide_zoom, depth)
	var rest_y := _camera.get_feet_anchor() * size.y + _camera.get_drop()
	return Transform2D(0.0, Vector2(layer_zoom, layer_zoom), 0.0, Vector2(size.x / 2.0 - _camera.x * depth * layer_zoom, lerpf(rest_y, _camera.get_feet_y(), depth)))


func drift(time: float) -> void:
	_time = time
	if _sky != null and _sky.visible:
		_sky.drift(time)


## Moves the layers with `camera`, which shows the stage through `lens` in a
## frame of `pixels`.
func follow(camera: StageCamera, lens: StageLens, pixels: Vector2) -> void:
	_camera = camera
	var is_along := lens.is_along()
	var is_above := lens.kind == StageLens.Kind.ABOVE
	var is_sky_seen := not _is_plain and not is_above and (camera.tilt > 0.001 or lens.angle_id == &"angle.low")
	_make_views(is_sky_seen, is_along, is_above)
	if _sky != null:
		_sky.visible = is_sky_seen
		_sky.follow(pixels, camera.get_drop())
	if _avenue != null:
		_avenue.visible = is_along and not _is_plain
	if _aerial != null:
		_aerial.visible = is_above and not _is_plain
	over.visible = is_above and not _is_plain and lens.angle_id == &"angle.top" and not StagePlaces.ROOFED.has(_place_id)
	is_from_side = not is_along and not is_above
	for index: int in _layers.size():
		sets[index].visible = is_from_side
		_layers[index].visible = not is_above and not _is_endless and (not is_along or index <= MID or (index == NEAR and _place_id == &"place.gate"))
	for index: int in _repeats.size():
		_repeats[index].visible = _is_endless and not is_above and not is_along
	if is_along:
		_follow_along(camera, lens)
	elif is_above:
		_follow_above(camera, lens, pixels)
	else:
		_follow_side(camera)


func _make_views(is_sky_seen: bool, is_along: bool, is_above: bool) -> void:
	if is_sky_seen and _sky == null:
		_sky = StageSky.new()
		_sky.show_light(light)
		add_child(_sky)
		move_child(_sky, 0)
	if is_along and _avenue == null:
		_avenue = StageAvenue.new()
		_avenue.show_place(_place_id, light)
		add_child(_avenue)
	if is_above and _aerial == null:
		_aerial = StageAerial.new()
		_aerial.show_place(_place_id, light)
		add_child(_aerial)


func _follow_side(camera: StageCamera) -> void:
	for index: int in _layers.size():
		var where := _get_layer_transform(index)
		_layers[index].transform = where
		sets[index].transform = where
		if _is_endless:
			_lay_repeats(index, camera.x * DEPTHS[index], where.x.x, where.origin)


# At the end of the road, where the horizon is.
func _follow_along(camera: StageCamera, lens: StageLens) -> void:
	_avenue.transform = camera.get_transform()
	_avenue.follow(lens)
	var horizon := camera.get_transform() * Vector2(0.0, StageLens.EYE_Y)
	var wide_zoom := camera.get_wide_zoom()
	for index: int in [FAR, MID, NEAR]:
		var layer_zoom: float = wide_zoom * pow(camera.zoom / wide_zoom, 0.6) * (_end_scale if index != FAR else 0.8)
		_layers[index].scale = Vector2(layer_zoom, layer_zoom)
		_layers[index].position = Vector2(horizon.x, horizon.y + 4.0 * layer_zoom)


func _follow_above(camera: StageCamera, lens: StageLens, pixels: Vector2) -> void:
	_aerial.transform = camera.get_transform()
	_aerial.follow(lens, camera.x)
	if over.visible:
		const DRIFT: float = 5.0
		var wide := pixels.x / camera.zoom
		over.scale = Vector2.ONE * camera.zoom
		over.position = Vector2(pixels.x / 2.0 - fposmod(camera.x * CLOUD_DEPTH - _time * DRIFT + wide, wide * 2.0) * camera.zoom + pixels.x, pixels.y / 2.0)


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
	StageBrush.show_mesh(layer, _get_scenery(depth))


# Painted when it is first seen, and kept while the place stays the same: the
# next scene there, or the same one again, costs nothing.
func _get_scenery(depth: int) -> ArrayMesh:
	var key := "%s %s %s" % [_place_id, _time_id, is_without_houses]
	if key != _scenery_key:
		_scenery.clear()
		_scenery_key = key
	if not _scenery.has(depth):
		var brush := StageBrush.new(light)
		brush.is_without_houses = is_without_houses
		StagePlaces.paint(_place_id, depth, brush)
		_scenery[depth] = brush.make_mesh()
	return _scenery[depth]


# Three pieces of each layer, every other one mirrored so that their edges
# meet, in place of the one that ends.
func _set_repeated(is_on: bool) -> void:
	for piece: Control in _repeats:
		piece.queue_free()
	_repeats.clear()
	if not is_on:
		return
	for depth: int in DEPTHS.size():
		for index: int in 3:
			var piece := Control.new()
			piece.mouse_filter = Control.MOUSE_FILTER_IGNORE
			piece.clip_contents = true
			var layer := Node2D.new()
			layer.draw.connect(_paint_layer.bind(layer, depth))
			piece.add_child(layer)
			add_child(piece)
			move_child(piece, sets[depth].get_index())
			_repeats.append(piece)


func _lay_repeats(depth: int, center: float, zoom: float, at: Vector2) -> void:
	# A hair wider, so no gap shows between two.
	const LAP: float = 0.4
	var half := REPEAT_HALVES[depth]
	var first := roundi(center / (half * 2.0)) - 1
	for index: int in range(first, first + 3):
		var piece := _repeats[depth * 3 + posmod(index, 3)]
		var layer: Node2D = piece.get_child(0)
		piece.scale = Vector2(zoom, zoom)
		piece.size = Vector2((half + LAP) * 2.0, StageBrush.REACH + StageBrush.DEEP)
		piece.position = at + Vector2(index * half * 2.0 - half - LAP, -StageBrush.REACH) * zoom
		layer.position = Vector2(half + LAP, StageBrush.REACH)
		layer.scale.x = -1.0 if posmod(index, 2) == 1 else 1.0


# Wisps at the edges of what a camera in the sky sees, for two frames side
# by side.
func _paint_over() -> void:
	if _is_plain:
		return
	var b := StageBrush.new(light)
	b.dice.seed = 21
	var color := Color(light.disc.lerp(light.sky_low, 0.5), 0.6)
	for index: int in 14:
		var side := -1.0 if index % 2 == 0 else 1.0
		var at := Vector2(-420.0 + index * 64.0, side * b.dice.randf_range(120, 215))
		var wide := b.dice.randf_range(46, 84)
		for lobe: int in 6:
			var part := lobe / 5.0 * 2.0 - 1.0
			b.blot(at + Vector2(part * wide, b.dice.randf_range(-6, 6)), Vector2(wide * 0.6, 25.0) * (1.2 - absf(part) * 0.5), color, true)
	b.finish(over)
