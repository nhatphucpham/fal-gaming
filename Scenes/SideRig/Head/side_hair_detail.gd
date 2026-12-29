class_name SideHairDetail
extends RefCounted
## One lock or a set of fine lines laid over a hairdo's cut, drawn for each
## view. It may turn to another colour towards its end, or be only a stroke.
## [codeblock]
## SideHairDetail.new(SidePalette.HAIR_ACCENT, side_path, front_path, back_path)
## [/codeblock]

const EDGE: float = 1.1

var color: int
## The profile's, the front's and the back's; empty: not seen from there.
var side: String
var front: String
var back: String
## Of its own for the half-turned head; empty: turned from the others.
var quarter: String = ""
## Turned from the front's path, not the profile's, on a half-turned head:
## for what hangs before the face.
var is_of_front: bool = false
## From front and back it is on both sides of the head.
var is_paired: bool = false
## Where it ends up; -1 for one colour.
var tip: int = -1
## Not 0: a line this wide instead of a shape.
var stroke: float = 0.0
## Below 1 it is light or shade on the hair, without an edge.
var strength: float = 1.0

static var _read: Dictionary[String, Array] = {}


func _init(slot: int, side_path: String, front_path: String, back_path: String = "") -> void:
	color = slot
	side = side_path
	front = front_path
	back = back_path


func pair() -> SideHairDetail:
	is_paired = true
	return self


func before_face() -> SideHairDetail:
	is_of_front = true
	return self


func turned(path: String) -> SideHairDetail:
	quarter = path
	return self


func fade(slot: int) -> SideHairDetail:
	tip = slot
	return self


func thin(width: float) -> SideHairDetail:
	stroke = width
	return self


## Light that lies on the hair.
func glow(share: float) -> SideHairDetail:
	strength = share
	return self


func paint(brush: SideBrush, colors: PackedColorArray, view: SideHead.View) -> void:
	for part: PackedVector2Array in _get_parts(view):
		if stroke > 0.0:
			brush.trim(part, Color(colors[color], strength), stroke)
			continue
		if strength < 1.0:
			brush.fill(part, Color(colors[color], strength))
			continue
		brush.ink(part, EDGE)
		if tip < 0:
			brush.fill(part, colors[color])
		else:
			brush.fill_faded(part, part[0], _get_far_end(part), colors[color], colors[tip])


func _get_parts(view: SideHead.View) -> Array[PackedVector2Array]:
	var is_quarter := view == SideHead.View.QUARTER
	var is_front := view == SideHead.View.FRONT or (is_quarter and is_of_front)
	var path := back if view == SideHead.View.BACK else (front if is_front else side)
	if is_quarter and quarter != "":
		return SideOutline.read(quarter)
	var out: Array[PackedVector2Array] = []
	if path == "":
		return out
	var is_mirrored := is_paired and (is_front or view == SideHead.View.BACK)
	var key := "%d:%s:%s" % [view, is_mirrored, path]
	if not _read.has(key):
		var bend := SideSkull.front_to_quarter if is_front else SideSkull.side_to_quarter
		for part: PackedVector2Array in SideOutline.read(path):
			var both: Array[PackedVector2Array] = [part.duplicate()]
			if is_mirrored:
				both.append(Transform2D(0.0, Vector2(-1.0, 1.0), 0.0, Vector2.ZERO) * part)
			for one: PackedVector2Array in both:
				if is_quarter:
					for index: int in one.size():
						one[index] = bend.call(one[index])
				out.append(one)
		_read[key] = out
	out.assign(_read[key])
	return out


static func _get_far_end(part: PackedVector2Array) -> Vector2:
	var far := part[0]
	for point: Vector2 in part:
		if point.distance_squared_to(part[0]) > far.distance_squared_to(part[0]):
			far = point
	return far
