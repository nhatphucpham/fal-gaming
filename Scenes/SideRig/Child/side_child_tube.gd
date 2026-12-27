class_name SideChildTube
extends RefCounted
## A soft limb as one bent tube of cloth or skin: it runs on through elbow
## or knee, its outline has no corner there and its shade no gap.
## [codeblock]
## var tube := SideChildTube.new(SideChildTube.bend(hip, knee, ankle, 0.42, 0.72), func(t: float) -> float: return 4.2 - 1.3 * t)
## brush.add(tube.get_outline(), cloth)
## brush.shade_area(tube.get_fold(0.12), dark_cloth)
## [/codeblock]

var spine: PackedVector2Array
var normals := PackedVector2Array()
var radii := PackedFloat32Array()


## `radius` is func(t: float) -> float, from start (0) to end (1).
func _init(points: PackedVector2Array, radius: Callable) -> void:
	spine = points
	var last := points.size() - 1
	for index: int in points.size():
		normals.append((points[mini(last, index + 1)] - points[maxi(0, index - 1)]).normalized().rotated(PI / 2.0))
		radii.append(radius.call(float(index) / last))


## The way from `a` by `joint` towards `b`, rounded at the joint from
## `round_share` of each bone on, and ending at `end` of the second bone.
static func bend(a: Vector2, joint: Vector2, b: Vector2, round_share: float, end: float) -> PackedVector2Array:
	const STRAIGHT: int = 4
	const ROUND: int = 12
	var before := joint.lerp(a, round_share)
	var after := joint.lerp(b, round_share)
	var out := PackedVector2Array()
	for index: int in STRAIGHT:
		out.append(a.lerp(before, float(index) / STRAIGHT))
	for index: int in ROUND + 1:
		var t := float(index) / ROUND
		out.append(before.lerp(joint, t).lerp(joint.lerp(after, t), t))
	for index: int in range(1, STRAIGHT + 1):
		out.append(after.lerp(joint.lerp(b, end), float(index) / STRAIGHT))
	return out


func get_outline() -> PackedVector2Array:
	var out := PackedVector2Array()
	for index: int in spine.size():
		out.append(spine[index] + normals[index] * radii[index])
	for index: int in range(spine.size() - 1, -1, -1):
		out.append(spine[index] - normals[index] * radii[index])
	return out


## The dark side: one strip turned from the light, thin at both ends and a
## little at the joint. It starts at `from`, 0..1.
func get_fold(from: float) -> PackedVector2Array:
	var last := spine.size() - 1
	var way := (spine[last] - spine[0]).normalized()
	var light := -way.y * 0.8 - way.x * 0.6
	var side := -1.0 if light > 0.0 else 1.0
	var tilt := clampf(absf(light) * 1.5, 0.0, 1.0)
	var inner := PackedVector2Array()
	var out := PackedVector2Array()
	for index: int in range(roundi(from * last), last + 1):
		var t := float(index) / last
		var swell := sqrt(sin(PI * clampf((t - from) / (1.0 - from), 0.0, 1.0)))
		var depth := 1.05 - tilt * swell * (0.62 - 0.12 * exp(-pow((t - 0.55) * 9.0, 2.0)))
		var edge := normals[index] * side * radii[index]
		out.append(spine[index] + edge * 1.6)
		inner.append(spine[index] + edge * depth)
	inner.reverse()
	return out + inner


## A line across the end, for a hem or a cuff.
func get_end_line(half: float) -> PackedVector2Array:
	var last := spine.size() - 1
	var at := spine[last] - normals[last].rotated(-PI / 2.0) * 0.6
	return PackedVector2Array([at - normals[last] * half, at + normals[last] * half])
