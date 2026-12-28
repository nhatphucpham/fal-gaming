class_name StageBrush
extends RefCounted
## Paints scenery shapes in stage units with soft edges, into one mesh: one
## draw call per layer, a few for a forest.

const EDGE: float = 0.3
## Blades and slabs have fewer corners. They may be thinner than their soft
## edge, whose two sides then add up.
const ROUND_CORNERS: int = 7
## Layers are painted this far to each side, past any camera's reach.
const REACH: float = 330.0
const DEEP: float = 240.0
## The ground, seen from the side: the cast stands at y 0, its far end is at
## GROUND_TOP and the eye as high as EYE_Y, where it would run to for ever.
const GROUND_TOP: float = -27.0
const EYE_Y: float = -40.0
## A surface is closed once it has this many corners. Below 65536 they are
## counted in two bytes, and what is recorded meanwhile stays small.
const SURFACE_CORNERS: int = 50000
const MESH_META: StringName = &"scenery"

var light: StageLight
## The houses are left to someone else.
var is_without_houses: bool = false
var dice := RandomNumberGenerator.new()

var _mesh := MeshCanvas.new()
var _scenery := ArrayMesh.new()


func _init(scene_light: StageLight) -> void:
	light = scene_light
	dice.seed = 11


## Shows what was painted on `canvas`, within its draw.
func finish(canvas: CanvasItem) -> void:
	show_mesh(canvas, make_mesh())


## Shows scenery from make_mesh() on `canvas`, within its draw.
static func show_mesh(canvas: CanvasItem, mesh: ArrayMesh) -> void:
	# A canvas item does not keep alive what it draws.
	canvas.set_meta(MESH_META, mesh)
	canvas.draw_mesh(mesh, null)


## What was painted as a mesh, for several canvas items to show.
func make_mesh() -> ArrayMesh:
	_mesh.add_to(_scenery)
	return _scenery


func poly(points: PackedVector2Array, color: Color) -> void:
	if _mesh.get_point_count() > SURFACE_CORNERS:
		_mesh.add_to(_scenery)
	if color.a >= 1.0 and points.size() >= ROUND_CORNERS:
		_mesh.draw_soft_polygon(points, color, EDGE)
		return
	_mesh.draw_colored_polygon(points, color)
	var edge := points.duplicate()
	edge.append(points[0])
	_mesh.draw_polyline(edge, color, EDGE, true)


## Light or shade over what is there, without the soft edge, which would
## show as a line round anything see-through.
func wash(points: PackedVector2Array, color: Color) -> void:
	_mesh.draw_colored_polygon(points, color)


func quad(x: float, y: float, width: float, height: float, color: Color) -> void:
	poly(PackedVector2Array([Vector2(x, y), Vector2(x + width, y), Vector2(x + width, y + height), Vector2(x, y + height)]), color)


func line(from: Vector2, to: Vector2, color: Color, width: float) -> void:
	_mesh.draw_line(from, to, color, width, true)


func disc(center: Vector2, radius: float, color: Color) -> void:
	var points := PackedVector2Array()
	for index: int in 48:
		points.append(center + Vector2.from_angle(TAU * index / 48.0) * radius)
	poly(points, color)


func oval(center: Vector2, radius: Vector2, color: Color) -> void:
	var points := PackedVector2Array()
	for index: int in 32:
		points.append(center + Vector2.from_angle(TAU * index / 32.0) * radius)
	poly(points, color)


## A see-through patch, fading out towards its edge when it is `soft`.
func blot(center: Vector2, radius: Vector2, color: Color, soft: bool = false) -> void:
	const CORNERS: int = 28
	var points := PackedVector2Array()
	for index: int in CORNERS + 1 if soft else CORNERS:
		points.append(center + Vector2.from_angle(TAU * index / CORNERS) * radius)
	if not soft:
		_mesh.draw_colored_polygon(points, color)
		return
	var colors := PackedColorArray()
	colors.resize(points.size())
	colors.fill(Color(color, 0.0))
	points.insert(0, center)
	colors.insert(0, color)
	_mesh.draw_shaded_polygon(points, colors)


## A line without a hard edge, `width` at either end and never so thin that
## it breaks into dots: it pales instead.
func crease(from: Vector2, to: Vector2, from_width: float, to_width: float, color: Color) -> void:
	const THINNEST: float = 0.9
	var out := (to - from).orthogonal().normalized()
	var from_color := Color(color, color.a * minf(from_width / THINNEST, 1.0))
	var to_color := Color(color, color.a * minf(to_width / THINNEST, 1.0))
	var from_out := out * maxf(from_width, THINNEST)
	var to_out := out * maxf(to_width, THINNEST)
	for side: float in [-1.0, 1.0]:
		_mesh.draw_shaded_polygon(PackedVector2Array([from, to, to + to_out * side, from + from_out * side]), PackedColorArray([from_color, to_color, Color(color, 0.0), Color(color, 0.0)]))


## From edge to edge, running from one colour at `top` to another at `low`.
func fade(top: float, low: float, from: Color, to: Color) -> void:
	_mesh.draw_shaded_polygon(PackedVector2Array([Vector2(-REACH, top), Vector2(REACH, top), Vector2(REACH, low), Vector2(-REACH, low)]), PackedColorArray([from, from, to, to]))


## The sun or moon with a halo.
func sky_disc() -> void:
	for ring: int in 16:
		disc(light.disc_at, light.disc_size * (2.7 - ring * 0.105), Color(light.disc, 0.02))
	disc(light.disc_at, light.disc_size, light.disc)


## A ridge line of `height` standing on `base_y`; `sharp` peaks or hills.
func ridge(base_y: float, height: float, stride: float, phase: float, sharp: bool, color: Color) -> void:
	var points := PackedVector2Array()
	var x := -REACH
	while x <= REACH:
		var t := x / stride + phase
		var wave := 0.5 + 0.5 * sin(t) if not sharp else absf(fposmod(t * 0.32, 2.0) - 1.0)
		wave = wave * 0.62 + 0.22 * (0.5 + 0.5 * sin(t * 2.7 + 1.3)) + 0.1 * sin(t * 6.1) + 0.06
		points.append(Vector2(x, base_y - height * wave))
		x += 4.0
	points.append(Vector2(REACH, DEEP))
	points.append(Vector2(-REACH, DEEP))
	poly(points, color)


## Mist lying along `y`.
func mist(y: float, height: float, alpha: float) -> void:
	for index: int in 9:
		var center := Vector2(-REACH + index * 82.0 + dice.randf() * 30.0, y + dice.randf_range(-3, 3))
		blot(center, Vector2(80.0, height), Color(light.sky_low, minf(alpha * 1.6, 1.0)), true)


## How large something on the ground at `y` is beside the cast.
static func get_size_at(y: float) -> float:
	return 1.0 - y / EYE_Y


## Where a line on the ground that runs away from the eye is at `y`, if it
## passes the cast's feet at `x`.
static func get_x_at(x: float, y: float) -> float:
	return x * get_size_at(y)


## The floor, from its far end down past the frame: paler in the distance.
func floor_plane(color: Color) -> void:
	quad(-REACH, GROUND_TOP, REACH * 2.0, DEEP, color)
	var haze := light.mid.lerp(light.sky_low, 0.4)
	fade(GROUND_TOP, -16.0, Color(haze, 0.36), Color(haze, 0.12))
	fade(-16.0, -4.0, Color(haze, 0.12), Color(haze, 0.0))
	var shade := Color(0, 0, 0.05, 0.25)
	fade(2.0, 58.0, Color(shade, 0.0), shade)
	fade(58.0, DEEP, shade, shade)


func grass(count: int, color: Color, near_y: float = 34.0) -> void:
	for index: int in count:
		var base := Vector2(dice.randf_range(-190, 190), dice.randf_range(-8, near_y))
		if absf(base.y) >= 3.0:
			_tuft(base, 1.0, color)
	# Behind the cast, smaller and closer together.
	for index: int in count:
		var y := lerpf(GROUND_TOP + 1.0, -8.0, dice.randf())
		_tuft(Vector2(dice.randf_range(-260, 260), y), get_size_at(y), color)


func _tuft(base: Vector2, size: float, color: Color) -> void:
	for blade: int in 3:
		var tip := base + Vector2((blade - 1) * 1.7, -dice.randf_range(2.4, 5.0)) * size
		poly(PackedVector2Array([base + Vector2(blade - 1.5, 0) * size, base + Vector2(blade - 0.7, 0) * size, tip]), color)


func stones(count: int, color: Color) -> void:
	for index: int in count:
		var at := Vector2(dice.randf_range(-190, 190), dice.randf_range(5, 40))
		var half := dice.randf_range(1.2, 3.6)
		oval(at, Vector2(half, half * 0.5), color)
		oval(at + Vector2(-half * 0.15, -half * 0.18), Vector2(half * 0.7, half * 0.26), color.lightened(0.14))


func pine(x: float, y: float, tall: float, color: Color) -> void:
	quad(x - tall * 0.02, y - tall * 0.3, tall * 0.04, tall * 0.3, color.darkened(0.3))
	for tier: int in 4:
		var low := y - tall * (0.16 + tier * 0.2)
		var half := tall * (0.25 - tier * 0.045)
		poly(PackedVector2Array([Vector2(x - half, low), Vector2(x - half * 0.4, low - tall * 0.06), Vector2(x, low - tall * 0.31), Vector2(x + half * 0.4, low - tall * 0.06), Vector2(x + half, low)]), color)


## An up-curved tiled roof whose eaves are at `y`.
func roof(x: float, y: float, half: float, height: float, color: Color) -> void:
	var points := PackedVector2Array()
	for side: float in [-1.0, 1.0]:
		var steps := range(0, 9) if side < 0.0 else range(8, -1, -1)
		for step: int in steps:
			var t := step / 8.0
			points.append(Vector2(x + side * lerpf(half, half * 0.42, t), y - height * pow(t, 1.7) - (1.0 - t) * (1.0 - t) * height * 0.32))
	points.append(Vector2(x + half * 0.75, y))
	points.append(Vector2(x - half * 0.75, y))
	poly(points, color)
	quad(x - half * 0.44, y - height * 1.07, half * 0.88, height * 0.12, color.lightened(0.12))


func lantern(x: float, y: float) -> void:
	for ring: int in 4:
		disc(Vector2(x, y), 11.0 - ring * 2.0, Color(1.0, 0.62, 0.25, 0.07))
	line(Vector2(x, y - 9), Vector2(x, y - 4), Palette.INK, 0.6)
	oval(Vector2(x, y), Vector2(3.3, 4.0), Color("d8472f"))
	oval(Vector2(x, y), Vector2(1.6, 3.4), Color("ffb04a"))
	quad(x - 1.8, y - 4.6, 3.6, 1.0, Color("8c5a24"))
	quad(x - 1.8, y + 3.6, 3.6, 1.0, Color("8c5a24"))
