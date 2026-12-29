class_name AboveView
extends RefCounted
## How a figure is seen from above: from its own space, where x runs along
## the stage, y up and z towards us, to the picture. What is higher or nearer
## to us is a little larger, so heads look big and feet small. Bodies are
## drawn as rings and balls in that space, and come out right however they
## stand or lie.
## [codeblock]
## var view := AboveView.new(58.0)
## var crown := view.project(Vector3(0.0, 100.0, 0.0))
## [/codeblock]

## From the eye to the feet, in rig units.
const DISTANCE: float = 430.0
const RING_SIDES: int = 18

## In degrees: 0 from the side, 90 straight down.
var pitch: float
## Towards the eye.
var out: Vector3
## How far up the picture everything is moved.
var lift: float = 0.0
## From the eye to the feet; the nearer, the smaller is what lies behind.
var distance: float = DISTANCE

var _sine: float
var _cosine: float


func _init(pitch_deg: float) -> void:
	pitch = pitch_deg
	_sine = sin(deg_to_rad(pitch))
	_cosine = cos(deg_to_rad(pitch))
	out = Vector3(0.0, _sine, _cosine)


## How near to the eye; what is nearer hides the rest.
func get_depth(point: Vector3) -> float:
	return point.dot(out)


## How much larger than at the feet a thing at `point` looks.
func get_size(point: Vector3) -> float:
	return distance / (distance - point.dot(out))


func project(point: Vector3) -> Vector2:
	return Vector2(point.x, point.z * _sine - point.y * _cosine) * get_size(point) - Vector2(0.0, lift)


func project_all(points: PackedVector3Array) -> PackedVector2Array:
	var seen := PackedVector2Array()
	seen.resize(points.size())
	for index: int in points.size():
		seen[index] = project(points[index])
	return seen


## A flat ring round `center`; `across` and `ahead` are its half axes.
static func ring(center: Vector3, across: Vector3, ahead: Vector3, sides: int = RING_SIDES) -> PackedVector3Array:
	var points := PackedVector3Array()
	for index: int in sides:
		var angle := TAU * index / sides
		points.append(center + across * cos(angle) + ahead * sin(angle))
	return points


## The outline of whatever fills the room between `points`.
static func enclose(points: PackedVector2Array) -> PackedVector2Array:
	var hull := Geometry2D.convex_hull(points)
	if hull.size() > 1:
		hull.resize(hull.size() - 1)
	return hull


## A body between rings, one after the other: its outline and nothing else.
func loft(rings: Array[PackedVector3Array]) -> PackedVector2Array:
	var pieces: Array[PackedVector2Array] = []
	var last := project_all(rings[0])
	for index: int in range(1, rings.size()):
		var next := project_all(rings[index])
		pieces.append(enclose(last + next))
		last = next
	return join(pieces)


## Overlapping shapes as one outline, without holes.
static func join(shapes: Array[PackedVector2Array]) -> PackedVector2Array:
	var whole := shapes[0]
	for index: int in range(1, shapes.size()):
		for part: PackedVector2Array in Geometry2D.merge_polygons(whole, shapes[index]):
			if not Geometry2D.is_polygon_clockwise(part):
				whole = part
				break
	return whole


## A bone's outline, `start` and `end` thick.
func limb(from: Vector3, to: Vector3, start: float, end: float, bulge: float = 0.0) -> PackedVector2Array:
	return ShapeCanvas.limb(project(from), project(to), start * get_size(from), end * get_size(to), bulge)


## A ball with its own three half axes, the columns of `axes`.
func ball(center: Vector3, axes: Basis, sides: int = 22) -> PackedVector2Array:
	var size := get_size(center)
	var right := Vector3(axes.x.x, axes.y.x, axes.z.x)
	var down := Vector3(_down(axes.x), _down(axes.y), _down(axes.z))
	var a := right.dot(right)
	var b := right.dot(down)
	var c := down.dot(down)
	var middle := project(center)
	var points := PackedVector2Array()
	for index: int in sides:
		var way := Vector2.from_angle(TAU * index / sides)
		var reach := Vector2(a * way.x + b * way.y, b * way.x + c * way.y)
		points.append(middle + reach / sqrt(maxf(way.dot(reach), 0.0001)) * size)
	return points


## The parts of a line on a surface that are turned to the eye. `normals` has
## one way out of the surface per point.
func trace(points: PackedVector3Array, normals: PackedVector3Array) -> Array[PackedVector2Array]:
	var runs: Array[PackedVector2Array] = []
	var run := PackedVector2Array()
	for index: int in points.size() + 1:
		if index < points.size() and normals[index].dot(out) > 0.0:
			run.append(project(points[index]))
			continue
		if run.size() > 1:
			runs.append(run)
		run = PackedVector2Array()
	return runs


func dot(center: Vector3, radius: float) -> PackedVector2Array:
	return SideBrush.dot(project(center), radius * get_size(center))


func _down(way: Vector3) -> float:
	return way.z * _sine - way.y * _cosine
