class_name MeshCanvas
extends RefCounted
## Records flat shapes the way a CanvasItem draws them (its draw_* calls)
## into one triangle array, then adds it to a canvas item as a single
## command: what took a draw call for each polygon, polyline and circle
## costs one. The GL Compatibility
## renderer batches rects but not polygons, lines or circles, and draw
## calls cost most on phones and in WebGL. Lines and outlines are
## thick strips with mitred corners; an antialiased one gets a 1-px soft
## edge. Shapes keep their order, so later ones paint over earlier ones.
## [codeblock]
## func _draw() -> void:
## 	var mesh := MeshCanvas.new()
## 	mesh.draw_circle(Vector2.ZERO, 8.0, Color.WHITE)
## 	mesh.commit(get_canvas_item())
## [/codeblock]

## A miter is cut at this many half-widths so a sharp corner stays short.
const MITER_LIMIT: float = 2.0
const FEATHER_PX: float = 1.0

var _points := PackedVector2Array()
var _colors := PackedColorArray()
var _indices := PackedInt32Array()


## The recorder a painter draws into for `target`: `target` itself when it
## is a MeshCanvas (the caller batches more shapes with it), else a new one
## that finish() adds to `target`, a CanvasItem, as one draw call.
static func open(target: Object) -> MeshCanvas:
	return target if target is MeshCanvas else MeshCanvas.new()


## Adds what `other` recorded (left unchanged), moved by `offset`: a
## shape recorded once can be reused every draw without rebuilding it.
func append(other: MeshCanvas, offset: Vector2 = Vector2.ZERO) -> void:
	var base := _points.size()
	if offset == Vector2.ZERO:
		_points.append_array(other._points)
	else:
		_points.append_array(Transform2D(0.0, offset) * other._points)
	_colors.append_array(other._colors)
	for index: int in other._indices:
		_indices.append(base + index)


## Ends what open(`target`) began: adds the recording to `target` when it
## is a CanvasItem; a MeshCanvas target keeps recording.
func finish(target: Object) -> void:
	var item := target as CanvasItem
	if item != null:
		commit(item.get_canvas_item())


## Adds what was recorded to `item` as one triangle array (nothing when
## empty) and clears the recording.
func commit(item: RID) -> void:
	if not _indices.is_empty():
		RenderingServer.canvas_item_add_triangle_array(item, _indices, _points, _colors)
	_points.clear()
	_colors.clear()
	_indices.clear()


## Adds what was recorded to `mesh` as one more surface and clears the
## recording. A mesh can be drawn by several canvas items and many times. It
## takes half the memory commit() does, as its colours are kept as bytes.
func add_to(mesh: ArrayMesh) -> void:
	if not _indices.is_empty():
		var arrays: Array = []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = _points
		arrays[Mesh.ARRAY_COLOR] = _colors
		arrays[Mesh.ARRAY_INDEX] = _indices
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	_points = PackedVector2Array()
	_colors = PackedColorArray()
	_indices = PackedInt32Array()


## Corners recorded so far.
func get_point_count() -> int:
	return _points.size()


## Triangles recorded so far (for tests).
func get_triangle_count() -> int:
	return _indices.size() / 3


func draw_colored_polygon(points: PackedVector2Array, color: Color) -> void:
	if points.size() < 3:
		return
	var triangles := Geometry2D.triangulate_polygon(points)
	if triangles.is_empty():
		return
	var base := _points.size()
	_points.append_array(points)
	for index: int in points.size():
		_colors.append(color)
	for index: int in triangles:
		_indices.append(base + index)


## A convex polygon whose colour runs from corner to corner: a light that
## fades, a sky that darkens, without the steps that stacked shapes leave.
func draw_shaded_polygon(points: PackedVector2Array, colors: PackedColorArray) -> void:
	if points.size() < 3 or colors.size() != points.size():
		return
	var base := _points.size()
	_points.append_array(points)
	_colors.append_array(colors)
	for index: int in range(2, points.size()):
		_indices.append_array([base, base + index - 1, base + index])


## A polygon with a soft edge: looks like draw_colored_polygon() and an
## antialiased draw_polyline() round it in the same colour, in less than half
## the triangles, because nothing is painted twice. For see-through colours,
## where painting twice shows, and thin shapes, use those two.
func draw_soft_polygon(points: PackedVector2Array, color: Color, width: float) -> void:
	var path := _without_repeats(points)
	var count := path.size()
	if count < 3:
		return
	var turn := 0.0
	for index: int in count:
		turn += path[index - 1].cross(path[index])
	# The miters point to the left of the way round.
	var out := maxf(width, 1.0) / 2.0 * (-1.0 if turn > 0.0 else 1.0)
	var soft := out + FEATHER_PX * signf(out)
	var offsets := _miter_offsets(path, true)
	var rim := PackedVector2Array()
	var hem := PackedVector2Array()
	var is_folded := false
	for index: int in count:
		rim.append(path[index] + offsets[index] * out)
		hem.append(path[index] + offsets[index] * soft)
		is_folded = is_folded or index > 0 and (rim[index] - rim[index - 1]).dot(path[index] - path[index - 1]) <= 0.0
	is_folded = is_folded or (rim[0] - rim[-1]).dot(path[0] - path[-1]) <= 0.0
	# Filled up to the rim, unless that crosses itself in a narrow corner:
	# then up to the path, with a band round it.
	var triangles := PackedInt32Array() if is_folded else _triangulate_simple(rim)
	var rings: Array[PackedVector2Array] = [rim]
	if triangles.is_empty():
		triangles = Geometry2D.triangulate_polygon(path)
		rings.push_front(path)
		if triangles.is_empty():
			return
	var base := _points.size()
	for ring: PackedVector2Array in rings:
		_points.append_array(ring)
	_points.append_array(hem)
	var colors := PackedColorArray()
	colors.resize(count * rings.size())
	colors.fill(color)
	_colors.append_array(colors)
	colors.resize(count)
	colors.fill(Color(color, 0.0))
	_colors.append_array(colors)
	for index: int in triangles:
		_indices.append(base + index)
	for ring: int in rings.size():
		var before := base + (ring + 1) * count - 1
		for here: int in range(base + ring * count, base + (ring + 1) * count):
			_indices.append_array([before, before + count, here + count, before, here + count, here])
			before = here


# The triangles of a polygon, none when it crosses itself: they would then
# cover more than it does.
static func _triangulate_simple(points: PackedVector2Array) -> PackedInt32Array:
	var triangles := Geometry2D.triangulate_polygon(points)
	var covered := 0.0
	for index: int in range(0, triangles.size(), 3):
		var corner := points[triangles[index]]
		covered += absf((points[triangles[index + 1]] - corner).cross(points[triangles[index + 2]] - corner))
	var area := 0.0
	for index: int in points.size():
		area += points[index - 1].cross(points[index])
	return triangles if absf(covered - absf(area)) <= 0.001 * covered else PackedInt32Array()


func draw_circle(center: Vector2, radius: float, color: Color, filled: bool = true, width: float = -1.0, antialiased: bool = false) -> void:
	var segments := _circle_segments(radius)
	var points := PackedVector2Array()
	for index: int in segments:
		points.append(center + Vector2.from_angle(TAU * index / segments) * radius)
	if not filled:
		points.append(points[0])
		draw_polyline(points, color, maxf(width, 1.0), antialiased)
		return
	var base := _points.size()
	_points.append(center)
	_colors.append(color)
	_points.append_array(points)
	for index: int in segments:
		_colors.append(color)
	for index: int in segments:
		_indices.append_array([base, base + 1 + index, base + 1 + (index + 1) % segments])


func draw_rect(rect: Rect2, color: Color, filled: bool = true, width: float = -1.0, antialiased: bool = false) -> void:
	if not filled:
		var p := rect.position
		var e := rect.end
		draw_polyline(PackedVector2Array([p, Vector2(e.x, p.y), e, Vector2(p.x, e.y), p]), color, maxf(width, 1.0), antialiased)
		return
	var base := _points.size()
	_points.append_array([rect.position, Vector2(rect.end.x, rect.position.y), rect.end, Vector2(rect.position.x, rect.end.y)])
	_colors.append_array([color, color, color, color])
	_indices.append_array([base, base + 1, base + 2, base, base + 2, base + 3])


func draw_line(from: Vector2, to: Vector2, color: Color, width: float = -1.0, antialiased: bool = false) -> void:
	# A straight run needs no mitres: its quads are written directly (film
	# effects record many of these a frame).
	if from.is_equal_approx(to):
		return
	var half := maxf(width, 1.0) / 2.0
	var normal := (to - from).normalized().orthogonal()
	var side := normal * half
	var base := _points.size()
	if not antialiased:
		_points.append_array([from - side, to - side, to + side, from + side])
		_colors.append_array([color, color, color, color])
		_indices.append_array([base, base + 1, base + 2, base, base + 2, base + 3])
		return
	var soft := normal * (half + FEATHER_PX)
	var clear := Color(color, 0.0)
	# Across the line: soft edge, two solid edges, soft edge; at both ends.
	_points.append_array([from - soft, from - side, from + side, from + soft, to - soft, to - side, to + side, to + soft])
	_colors.append_array([clear, color, color, clear, clear, color, color, clear])
	for band: int in 3:
		var a := base + band
		_indices.append_array([a, a + 4, a + 5, a, a + 5, a + 1])


## Separate segments from pairs of points, like CanvasItem's.
func draw_multiline(points: PackedVector2Array, color: Color, width: float = -1.0, antialiased: bool = false) -> void:
	for index: int in range(0, points.size() - 1, 2):
		draw_polyline(PackedVector2Array([points[index], points[index + 1]]), color, width, antialiased)


## Dashes `dash` px long with gaps as long, laid out like CanvasItem's:
## an odd number of steps; `aligned` centres them and stretches or cuts
## the first and last dash to reach both ends.
func draw_dashed_line(from: Vector2, to: Vector2, color: Color, width: float = -1.0, dash: float = 2.0, aligned: bool = true, antialiased: bool = false) -> void:
	var length := from.distance_to(to)
	if length <= 0.0 or dash <= 0.0:
		return
	if length < dash:
		draw_line(from, to, color, width, antialiased)
		return
	var steps := ceili(length / dash) if aligned else floori(length / dash)
	if steps % 2 == 0:
		steps -= 1
	var along := (to - from) / length
	var at := (length - steps * dash) / 2.0 if aligned else 0.0
	for index: int in range(0, steps, 2):
		var start := 0.0 if index == 0 else at
		var end := length if aligned and index == steps - 1 else at + dash
		draw_polyline(PackedVector2Array([from + along * start, from + along * end]), color, width, antialiased)
		at += dash * 2.0


func draw_arc(center: Vector2, radius: float, start_angle: float, end_angle: float, point_count: int, color: Color, width: float = -1.0, antialiased: bool = false) -> void:
	var points := PackedVector2Array()
	for index: int in point_count:
		points.append(center + Vector2.from_angle(lerpf(start_angle, end_angle, float(index) / maxi(point_count - 1, 1))) * radius)
	draw_polyline(points, color, width, antialiased)


## A strip `width` px wide along the points (closed when the last point is
## the first), its corners mitred; antialiased, a soft 1-px edge each side.
func draw_polyline(points: PackedVector2Array, color: Color, width: float = -1.0, antialiased: bool = false) -> void:
	if points.size() == 2:
		draw_line(points[0], points[1], color, width, antialiased)
		return
	var path := _without_repeats(points)
	if path.size() < 2:
		return
	var is_closed := path.size() > 2 and path[0].is_equal_approx(path[path.size() - 1])
	if is_closed:
		path.remove_at(path.size() - 1)
	var half := maxf(width, 1.0) / 2.0
	var offsets := _miter_offsets(path, is_closed)
	_add_strip(path, offsets, half, half, color, color, is_closed)
	if antialiased:
		var clear := Color(color, 0.0)
		_add_strip(path, offsets, half, half + FEATHER_PX, color, clear, is_closed)
		_add_strip(path, offsets, -half, -half - FEATHER_PX, color, clear, is_closed)


# One band of quads between the offsets `inner` and `outer` (multiples of
# each point's unit miter) along the path; `inner` == `outer` means the
# solid band from -inner to +inner.
func _add_strip(path: PackedVector2Array, offsets: PackedVector2Array, inner: float, outer: float, inner_color: Color, outer_color: Color, is_closed: bool) -> void:
	var base := _points.size()
	var is_solid := inner == outer
	for index: int in path.size():
		_points.append(path[index] + offsets[index] * (-inner if is_solid else inner))
		_points.append(path[index] + offsets[index] * outer)
		_colors.append(inner_color)
		_colors.append(outer_color)
	var count := path.size()
	var segments := count if is_closed else count - 1
	for index: int in segments:
		var a := base + index * 2
		var b := base + ((index + 1) % count) * 2
		_indices.append_array([a, a + 1, b + 1, a, b + 1, b])


# The unit miter at each point (its length grows at sharp corners, up to
# MITER_LIMIT).
func _miter_offsets(path: PackedVector2Array, is_closed: bool) -> PackedVector2Array:
	var offsets := PackedVector2Array()
	var count := path.size()
	for index: int in count:
		var has_before := index > 0 or is_closed
		var has_after := index < count - 1 or is_closed
		var before := (path[index] - path[(index - 1 + count) % count]).normalized() if has_before else Vector2.ZERO
		var after := (path[(index + 1) % count] - path[index]).normalized() if has_after else Vector2.ZERO
		var normal_after := Vector2(-after.y, after.x)
		var normal_before := Vector2(-before.y, before.x)
		if not has_before:
			offsets.append(normal_after)
			continue
		if not has_after:
			offsets.append(normal_before)
			continue
		var miter := (normal_before + normal_after).normalized()
		if miter == Vector2.ZERO:
			offsets.append(normal_after)
			continue
		offsets.append(miter * minf(1.0 / maxf(miter.dot(normal_after), 0.001), MITER_LIMIT))
	return offsets


func _without_repeats(points: PackedVector2Array) -> PackedVector2Array:
	var path := PackedVector2Array()
	for point: Vector2 in points:
		if path.is_empty() or not path[path.size() - 1].is_equal_approx(point):
			path.append(point)
	return path


func _circle_segments(radius: float) -> int:
	return clampi(int(radius * 1.2), 8, 32)
