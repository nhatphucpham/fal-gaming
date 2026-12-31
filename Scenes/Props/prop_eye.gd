class_name PropEye
extends RefCounted
## Where a prop is looked at from when the camera looks along the stage
## (StageLens.Kind.ALONG): what is nearer is larger and lower, so a table
## shows its top and a mat runs into the picture. Places are the prop's own:
## x along the stage, y up from what it stands on, z to the stage's viewer.
## [codeblock]
## var corner := eye.see(Vector3(-23.0, 38.0, 23.0))
## [/codeblock]

## Nothing nearer than this share of the way is shown: it would be beside us.
const _LEAST: float = 0.42

## The way along x the camera looks: 1 to the right.
var way: float
## From the eye to the prop's middle, the eye's height over its foot, and how
## far to the right of the eye it stands, in rig units.
var far: float
var high: float
var aside: float
## The canvas item the prop is painted on.
var item: RID


func _init(looks: float, distance: float, height: float, to_the_right: float) -> void:
	way = looks
	far = distance
	high = height
	aside = to_the_right


## Whether a drawing made for `other` will still do for this one.
func is_like(other: PropEye) -> bool:
	const SHARE: float = 0.03
	return other != null and way == other.way and high == other.high and absf(far - other.far) < SHARE * far and absf(aside - other.aside) < 1.0


## How much larger than the prop's middle a thing at `x` is seen.
func get_size(x: float) -> float:
	return far / maxf(far + x * way, far * _LEAST)


## The eye itself, in the prop's own places.
func get_place() -> Vector3:
	return Vector3(-far * way, high, -aside * way)


## In the picture, from where the prop's middle stands.
func see(point: Vector3) -> Vector2:
	var size := get_size(point.x)
	return Vector2(point.z * way * size + aside * (size - 1.0), -point.y * size + high * (size - 1.0))


func see_all(points: Array[Vector3]) -> PackedVector2Array:
	var seen := PackedVector2Array()
	for point: Vector3 in points:
		seen.append(see(point))
	return seen


## For a drawing that faces us and stands at `x`, `z` and `y` up.
func stand(x: float, y: float = 0.0, z: float = 0.0) -> Transform2D:
	return Transform2D(0.0, Vector2.ONE * get_size(x), 0.0, see(Vector3(x, y, z)))


## Calls `paint` for a drawing that faces us, with the brush set up there.
func paint_facing(brush: SideBrush, x: float, y: float, z: float, paint: Callable) -> void:
	var before := brush.canvas.transform
	brush.canvas.transform = before * stand(x, y, z)
	paint.call()
	brush.canvas.transform = before


## A level box: its top, the end that is turned to us and the long side that
## is turned to the middle of the picture.
func paint_box(brush: SideBrush, from: Vector3, to: Vector3, color: Color, line: float = 2.4) -> void:
	var left := (from.z if way > 0.0 else -to.z) + aside
	var right := (to.z if way > 0.0 else -from.z) + aside
	var end := from.x if way > 0.0 else to.x
	if to.y < high:
		brush.draw(see_all([Vector3(from.x, to.y, from.z), Vector3(to.x, to.y, from.z), Vector3(to.x, to.y, to.z), Vector3(from.x, to.y, to.z)]), color.lightened(0.08), line)
	if left > 0.0 or right < 0.0:
		var z := (left if left > 0.0 else right) - aside
		z *= way
		brush.draw(see_all([Vector3(from.x, from.y, z), Vector3(to.x, from.y, z), Vector3(to.x, to.y, z), Vector3(from.x, to.y, z)]), color.darkened(0.14), line)
	brush.draw(see_all([Vector3(end, from.y, from.z), Vector3(end, from.y, to.z), Vector3(end, to.y, to.z), Vector3(end, to.y, from.z)]), color, line)


## A side view that `paint` draws, upright at `z` along the stage, as it is
## seen from here: every corner of it goes where the eye sees it. Goes
## straight to `item`, after what the brush has painted there so far. Above
## `foot` it leans back by `back` for each unit up, as a roof does.
func paint_aslant(brush: SideBrush, z: float, paint: Callable, back: float = 0.0, foot: float = 0.0) -> void:
	var place := brush.canvas.transform
	brush.canvas.commit(item)
	paint.call()
	var mesh := brush.canvas.make_mesh()
	brush.canvas.transform = place
	if mesh.get_surface_count() == 0:
		return
	var arrays := mesh.surface_get_arrays(0)
	var seen := PackedVector2Array()
	for point: Vector2 in arrays[Mesh.ARRAY_VERTEX]:
		seen.append(place * see(Vector3(point.x, -point.y, z - back * maxf(-point.y - foot, 0.0))))
	RenderingServer.canvas_item_add_triangle_array(item, arrays[Mesh.ARRAY_INDEX], seen, arrays[Mesh.ARRAY_COLOR])
