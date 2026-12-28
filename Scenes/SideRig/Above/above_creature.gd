class_name AboveCreature
extends RefCounted
## An animal seen from above, painted from the same solved frame as its side
## view: AboveBeast has four legs, AboveBird wings. Its space is AboveView's;
## what the frame knows lies in the middle of it, the rest is as wide as the
## kind is thick.
## [codeblock]
## var above := AboveCreature.make(figure.motion.rig, view)
## above.paint(figure.motion.clock)
## [/codeblock]

var view: AboveView
var brush := SideBrush.new()


static func make(rig: CreatureRig, seen_by: AboveView) -> AboveCreature:
	var above: AboveCreature = AboveBeast.new(rig as BeastRig) if rig is BeastRig else AboveBird.new(rig as BirdRig)
	above.view = seen_by
	above.brush.canvas = rig.pen.canvas
	return above


## `rider` sits on it and may be null.
func paint(_clock: float, _rider: BeastRider = null, _is_saddled: bool = false) -> void:
	pass


## The shade on the ground.
func get_shade() -> PackedVector2Array:
	return PackedVector2Array()


## A point of the frame, `aside` from the middle towards us.
static func lift(point: Vector2, aside: float = 0.0) -> Vector3:
	return Vector3(point.x, -point.y, aside)


func see(point: Vector2, aside: float = 0.0) -> Vector2:
	return view.project(lift(point, aside))


## A round body along `points`, as one outline.
func tube(points: PackedVector3Array, radii: PackedFloat32Array) -> PackedVector2Array:
	var pieces: Array[PackedVector2Array] = []
	for index: int in range(1, points.size()):
		pieces.append(view.limb(points[index - 1], points[index], radii[index - 1], radii[index]))
	return AboveView.join(pieces)


## A ribbon along a chain of the frame; `get_width` gives half its width
## from root (0) to tip (1).
func ribbon(points: PackedVector2Array, asides: PackedFloat32Array, get_width: Callable) -> PackedVector2Array:
	var seen := PackedVector2Array()
	for index: int in points.size():
		seen.append(see(points[index], asides[index] if not asides.is_empty() else 0.0))
	return SideBrush.band(seen, get_width, get_width).get_outline()


## An oval on the surface of a ball, seen when that side is turned to us.
func paint_spot(at: Vector3, normal: Vector3, half: Vector2, along: Vector3, color: Color) -> void:
	var facing := normal.normalized().dot(view.out)
	if facing <= 0.05:
		return
	var up := normal.cross(along).normalized()
	brush.fill(view.project_all(AboveView.ring(at, along.normalized() * half.x, up * half.y, 12)), color)
