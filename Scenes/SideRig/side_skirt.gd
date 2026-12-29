class_name SideSkirt
extends RefCounted
## One closed cloth round both legs: it lies over what thigh and knee reach
## furthest, then falls. The cloth keeps its length, so a raised knee lifts
## the hem and a thigh never shows.
## [codeblock]
## var skirt := SideSkirt.new(front_waist, back_waist, face)
## skirt.add_sway(strand_points)
## skirt.add_leg(PackedVector2Array([hip, knee, ankle]), Vector3(5.2, 3.5, 3.0))
## skirt.cut(36.0)
## [/codeblock]

const _STEPS: int = 24
const _HEM_STEPS: int = 16
## Cloth that reaches the ground lies on it.
const _FLOOR: float = -1.2
const _DISC_SIDES: int = 12

## Its two edges, from waist to hem: the first ahead of the body, or on the
## side the face turns to.
var first: PackedVector2Array
var last: PackedVector2Array
## The same edges, by where the light falls.
var dark: PackedVector2Array
var light: PackedVector2Array
var outline: PackedVector2Array
## How loosely it lies on the legs.
var ease_width: float = 1.2
## Where the lower body points, for thighs drawn up against it; ZERO when it
## is seen from front or back.
var down := Vector2.ZERO
## Set for bodies that sit down: the cloth folds over the knee and covers
## the seat.
var can_sit: bool = false
## Runs the ripple of the hem along.
var wave: float = 0.0
## How deep the hem waves.
var ripple: float = 0.55

var _face: float
var _waist: PackedVector2Array
var _sway := PackedVector2Array()
var _legs: Array[PackedVector2Array] = []
var _widths: Array[Vector3] = []
var _hull: PackedVector2Array


func _init(front: Vector2, back: Vector2, face: float) -> void:
	_waist = PackedVector2Array([front, back])
	_face = face


## Seen from front or back (`share` 1) cloth hangs from the sash: the tops of
## both edges come in until they are `half` from the middle, the rest flares.
static func tuck_in(front: PackedVector2Array, back: PackedVector2Array, half: float, share: float) -> void:
	const FREE_FROM: float = 0.45
	var over := (absf(front[0].x - back[0].x) / 2.0 - half) * share
	if over <= 0.0:
		return
	var out := signf(front[0].x - back[0].x)
	for index: int in front.size():
		var step := out * over * (1.0 - smoothstep(0.0, FREE_FROM, float(index) / (front.size() - 1)))
		front[index].x -= step
		back[index].x += step


## Points of swinging cloth: the skirt reaches out to them.
func add_sway(points: PackedVector2Array) -> void:
	_sway.append_array(points)


## `leg`: hip, knee and ankle; `widths`: half of it at the hip, knee, calf.
func add_leg(leg: PackedVector2Array, widths: Vector3) -> void:
	_legs.append(leg)
	_widths.append(widths)


func cut(length: float) -> void:
	const MOST_OF_ROUND: float = 0.44
	if can_sit:
		_fold_over_knees()
	var cloud := _waist + _sway
	for index: int in _legs.size():
		cloud.append_array(_wrap_leg(_legs[index], _widths[index], length))
	for index: int in range(2, cloud.size()):
		cloud[index].y = minf(cloud[index].y, _FLOOR)
	_hull = Geometry2D.convex_hull(cloud)
	_hull.remove_at(_hull.size() - 1)
	var start := _reach_hull(_waist[0])
	var end := _reach_hull(_waist[1])
	var ring := _walk_round(_hull.find(start), _hull.find(end))
	var used := minf(length, _measure(ring) * MOST_OF_ROUND)
	first = _drape(ring, used, _waist[0])
	ring.reverse()
	last = _drape(ring, used, _waist[1])
	finish()


## Instead of `cut`, for someone lying down half turned to us: one closed cloth
## round both thighs, `share` of the way to the knees.
func lay(share: float) -> void:
	var waist := (_waist[0] + _waist[1]) / 2.0
	var cloud := PackedVector2Array([_waist[0], _waist[1]])
	var middle := Vector2.ZERO
	for leg: PackedVector2Array in _legs:
		var end := leg[0].lerp(leg[1], share)
		middle += end / 2.0
		_add_disc(cloud, leg[0], _widths[0].x + ease_width)
		_add_disc(cloud, end, _widths[0].y + ease_width)
	var along := (middle - waist).normalized()
	var out := along.orthogonal()
	if out.dot(_waist[0] - _waist[1]) < 0.0:
		out = -out
	_hull = Geometry2D.convex_hull(cloud)
	var reach := 0.0
	for point: Vector2 in _hull:
		reach = maxf(reach, (point - waist).dot(along))
	first = PackedVector2Array([_waist[0]])
	last = PackedVector2Array([_waist[1]])
	for index: int in range(1, _STEPS + 1):
		# Not quite to the very end, where the hull comes to a point.
		_add_width(waist + along * reach * 0.9 * index / _STEPS, out)
	finish()


## Both edges of the hull straight across from `at`.
func _add_width(at: Vector2, out: Vector2) -> void:
	const FAR: float = 200.0
	var sides := Vector2(-FAR, FAR)
	var across := PackedVector2Array([at - out * FAR, at + out * FAR])
	for part: PackedVector2Array in Geometry2D.intersect_polyline_with_polygon(across, _hull):
		for point: Vector2 in part:
			var side := (point - at).dot(out)
			sides = Vector2(maxf(sides.x, side), minf(sides.y, side))
	first.append(at + out * sides.x if sides.x > -FAR else first[-1])
	last.append(at + out * sides.y if sides.y < FAR else last[-1])


## After `cut`: the hem stands `more` further out on both sides.
func spread(more: float) -> void:
	for index: int in range(1, first.size()):
		var out := (first[index] - last[index]).normalized() * more * pow(float(index) / _STEPS, 0.8)
		first[index] += out
		last[index] -= out
	finish()


func finish() -> void:
	const BELOW_WAIST: int = 4
	var is_first_dark := first[BELOW_WAIST].x < last[BELOW_WAIST].x
	dark = first if is_first_dark else last
	light = last if is_first_dark else first
	var back := last.duplicate()
	back.reverse()
	outline = first + get_hem(0.0) + back


## The lower edge, `lift` above the real one.
func get_hem(lift: float) -> PackedVector2Array:
	var from := first[_STEPS]
	var to := last[_STEPS]
	var middle := (from + to) / 2.0
	var width := maxf(from.distance_to(to), 0.001)
	var out := (to - from).orthogonal() / width
	if out.dot(middle - (_waist[0] + _waist[1]) / 2.0) < 0.0:
		out = -out
	var points := PackedVector2Array()
	for index: int in _HEM_STEPS + 1:
		var t := float(index) / _HEM_STEPS
		var round_share := sin(t * PI)
		var at := from.lerp(to, t) + out * (minf(3.2, width * 0.11) * round_share + ripple * sin(t * 15.0 + wave) * round_share - lift)
		points.append(Vector2(at.x, minf(_FLOOR, at.y)))
	return points


## A line down the cloth, `share` of the way from its light edge.
func get_fold(share: float, from: int, to: int) -> PackedVector2Array:
	var points := PackedVector2Array()
	for index: int in range(from, to):
		points.append(light[index].lerp(dark[index], share))
	return points


## The shaded strip along the dark edge, `width` of the cloth wide.
func get_shade(width: float, ripple: float, beat: float) -> PackedVector2Array:
	var points := dark.duplicate()
	for index: int in range(_STEPS, -1, -1):
		points.append(dark[index].lerp(light[index], width + ripple * sin(index * beat)))
	return points


func _fold_over_knees() -> void:
	const AHEAD: float = 2.4
	var furthest := -INF
	for index: int in _legs.size():
		furthest = maxf(furthest, _legs[index][1].x * _face + _widths[index].y + AHEAD)
	for index: int in _sway.size():
		var over := _sway[index].x * _face - furthest
		if over > 0.0:
			_sway[index] += Vector2(-over * _face, over)


# Circles along thigh and shin, as far down as the cloth can reach.
func _wrap_leg(leg: PackedVector2Array, widths: Vector3, length: float) -> PackedVector2Array:
	const THIGH_STEPS: int = 4
	const SHIN_STEPS: int = 3
	const SHIN_EASE: float = 0.7
	const MOST_OF_SHIN: float = 0.8
	var out := PackedVector2Array()
	var thigh := maxf(leg[0].distance_to(leg[1]), 0.001)
	if down != Vector2.ZERO:
		var raised := clampf((absf((leg[1] - leg[0]).cross(down)) / thigh - 0.6) / 0.25, 0.0, 1.0)
		if raised > 0.0:
			_add_disc(out, leg[0], (widths.x + ease_width) * raised)
	for step: int in range(1, THIGH_STEPS + 1):
		var t := float(step) / THIGH_STEPS
		_add_disc(out, leg[0].lerp(leg[1], t), lerpf(widths.x, widths.y, t) + ease_width)
	var rest := maxf(0.0, length * 0.8 - maxf(thigh, 0.6 * length))
	var reach := minf(MOST_OF_SHIN, rest / maxf(leg[1].distance_to(leg[2]), 0.001))
	for step: int in range(1, SHIN_STEPS + 1):
		var t := reach * step / SHIN_STEPS
		_add_disc(out, leg[1].lerp(leg[2], t), lerpf(widths.y, widths.z, t) + ease_width * SHIN_EASE)
	return out


static func _add_disc(out: PackedVector2Array, at: Vector2, radius: float) -> void:
	for index: int in _DISC_SIDES:
		out.append(at + Vector2.from_angle(TAU * index / _DISC_SIDES) * radius)


# Where the cloth from this end of the waist joins the outer edge. Squatting
# may bury the waist between thigh and belly: then it goes up to get out.
func _reach_hull(from: Vector2) -> Vector2:
	const ON_IT: float = 0.05
	var closest := _hull[0]
	for point: Vector2 in _hull:
		if point.distance_squared_to(from) < closest.distance_squared_to(from):
			closest = point
	if closest.distance_to(from) < ON_IT:
		return closest
	var up := (_waist[0] - _waist[1]).orthogonal() * _face
	for index: int in _hull.size():
		var hit: Variant = Geometry2D.segment_intersects_segment(from, from + up.normalized() * 1000.0, _hull[index], _hull[(index + 1) % _hull.size()])
		if hit != null:
			_hull.insert(index + 1, hit)
			return _hull[index + 1]
	return closest


# From one end of the waist round the legs to the other, never across it.
func _walk_round(from: int, to: int) -> PackedVector2Array:
	var out := PackedVector2Array([_hull[from]])
	var step := 1 if _face > 0.0 else -1
	var index := from
	for _count: int in _hull.size():
		index = posmod(index + step, _hull.size())
		out.append(_hull[index])
		if index == to:
			break
	return out


static func _measure(line: PackedVector2Array) -> float:
	var length := 0.0
	for index: int in range(1, line.size()):
		length += line[index].distance_to(line[index - 1])
	return length


# Even points along `line` for `length`, its corners rounded off.
static func _drape(line: PackedVector2Array, length: float, waist: Vector2) -> PackedVector2Array:
	const SMOOTHING: int = 3
	var out := PackedVector2Array([line[0]])
	var gap := length / _STEPS
	var need := gap
	var at := line[0]
	var index := 1
	while out.size() <= _STEPS and index < line.size():
		var ahead := at.distance_to(line[index])
		if ahead < need:
			need -= ahead
			at = line[index]
			index += 1
			continue
		at = at.move_toward(line[index], need)
		out.append(at)
		need = gap
	while out.size() <= _STEPS:
		out.append(line[-1])
	for _pass: int in SMOOTHING:
		var before := out.duplicate()
		for step: int in range(1, _STEPS):
			out[step] = before[step] * 0.5 + (before[step - 1] + before[step + 1]) * 0.25
	out[0] = waist
	return out
