class_name SideClothChart
extends RefCounted
## A map of a piece of clothing that goes round the body: a place on it is
## Vector2(down, round), `down` from 0 at its top to 1 at its hem, `round` in
## degrees from the middle of the front, 90 at the near side, 180 behind. The
## map knows where that is seen, so a button or a hem is described once for
## every body and every view.
## [codeblock]
## var chart := SideClothChart.on_trunk(subject, torso.outline)
## for run: PackedVector2Array in chart.trace([Vector2(0.1, 0), Vector2(0.9, 0)]):
##     brush.trim(run, gold, 1.2)
## [/codeblock]

const _ROWS: int = 10
## Of the trunk's half: what is seen edge-on lies this far out, within the ink.
const _RIM: float = 0.9
## Degrees between the points of a level line.
const _STEP: float = 15.0


## A level cut, as it is seen.
class Row:
	extends RefCounted
	var middle: Vector2
	## To the edge on the right.
	var half: Vector2
	## How much lower its near side is seen than its edges.
	var sag := Vector2.ZERO
	## Seen from above: the half axes to the near side and ahead.
	var aside: Vector2
	var ahead: Vector2


## The cloth itself, for clips.
var outline: PackedVector2Array

var _rows: Array[Row] = []
var _sine: float
var _cosine: float
## From above, a place shows when it faces the eye.
var _is_above: bool = false
var _to_eye := Vector3.ZERO


func _init(area: PackedVector2Array) -> void:
	outline = area


## A trunk from the end of the neck to `end` (1 the waist, 2 the pelvis).
static func on_trunk(s: SideSubject, area: PackedVector2Array, end: float) -> SideClothChart:
	const TOP: float = 0.04
	const SAG: float = 1.2
	const FAR: float = 60.0
	var chart := SideClothChart.new(area)
	chart._turn(s)
	var spine := PackedVector2Array([s.at[SideRig.NECK], s.at[SideRig.WAIST], s.at[SideRig.PELVIS]])
	for index: int in _ROWS + 1:
		var t := lerpf(TOP, end, float(index) / _ROWS)
		var part := 0 if t < 1.0 else 1
		var along := spine[part + 1] - spine[part]
		var row := Row.new()
		row.middle = spine[part] + along * (t - part)
		var level := Vector2.RIGHT if s.is_full else along.normalized().orthogonal() * -1.0
		if level.x < 0.0:
			level = -level
		row.half = level * 5.0
		row.sag = level.orthogonal() * -SAG * index / _ROWS
		for cut: PackedVector2Array in Geometry2D.intersect_polyline_with_polygon(PackedVector2Array([row.middle - level * FAR, row.middle + level * FAR]), area):
			var from := cut[0] if cut[0].dot(level) < cut[-1].dot(level) else cut[-1]
			var to := cut[-1] if from == cut[0] else cut[0]
			if (row.middle - from).dot(level) >= -1.0 and (to - row.middle).dot(level) >= -1.0:
				row.middle = (from + to) / 2.0
				row.half = (to - from) / 2.0
		chart._rows.append(row)
	return chart


## A skirt between its two edges, each from the waist to the hem.
static func on_skirt(s: SideSubject, area: PackedVector2Array, first: PackedVector2Array, last: PackedVector2Array) -> SideClothChart:
	const SAG: float = 2.2
	var chart := SideClothChart.new(area)
	chart._turn(s)
	var is_first_right := first[first.size() / 3].x >= last[last.size() / 3].x
	var right := first if is_first_right else last
	var left := last if is_first_right else first
	for index: int in _ROWS + 1:
		var t := float(index) / _ROWS
		var a := _along(right, t)
		var b := _along(left, t)
		var row := Row.new()
		row.middle = (a + b) / 2.0
		row.half = (a - b) / 2.0
		row.sag = row.half.normalized().orthogonal() * -minf(SAG, row.half.length() * 0.22) * t
		chart._rows.append(row)
	return chart


## Seen from above: level rings, each with its middle and its half axes to
## the near side and ahead.
static func on_rings(view: AboveView, area: PackedVector2Array, rings: Array[Array]) -> SideClothChart:
	var chart := SideClothChart.new(area)
	chart._is_above = true
	for ring: Array in rings:
		var middle: Vector3 = ring[0]
		var row := Row.new()
		row.middle = view.project(middle)
		row.aside = view.project(middle + ring[1]) - row.middle
		row.ahead = view.project(middle + ring[2]) - row.middle
		chart._rows.append(row)
	var first := rings[0]
	var last := rings[-1]
	var up := ((first[0] as Vector3) - (last[0] as Vector3)).normalized()
	chart._to_eye = Vector3((last[1] as Vector3).normalized().dot(view.out), up.dot(view.out), (last[2] as Vector3).normalized().dot(view.out))
	return chart


func _turn(s: SideSubject) -> void:
	_sine = s.frame.sine
	_cosine = s.frame.cosine


func at(place: Vector2) -> Vector2:
	var row := _get_row(place.x)
	var turn := deg_to_rad(place.y)
	if _is_above:
		return row.middle + row.aside * sin(turn) + row.ahead * cos(turn)
	var across := cos(turn) * _cosine - sin(turn) * _sine
	if get_lead(place) < 0.0:
		across = signf(across) if across != 0.0 else 1.0
	across = clampf(across, -1.0, 1.0)
	return row.middle + row.half * across + row.sag * sqrt(1.0 - across * across)


## How much a place is turned to us, -1..1.
func get_lead(place: Vector2) -> float:
	const SLOPE: float = 0.25
	var turn := deg_to_rad(place.y)
	if _is_above:
		return sin(turn) * _to_eye.x + cos(turn) * _to_eye.z + SLOPE * _to_eye.y
	return cos(turn) * _sine + sin(turn) * _cosine


## How many degrees round a `length` across the cloth is, seen from ahead.
func get_degrees(down: float, length: float) -> float:
	const MOST: float = 0.94
	var row := _get_row(down)
	var half := row.aside.length() if _is_above else row.half.length()
	return rad_to_deg(asin(minf(MOST, length / maxf(half, 0.001))))


func is_seen(place: Vector2) -> bool:
	return get_lead(place) > -0.02


## The seen parts of a line, from place to place in a soft curve.
func trace(places: Array[Vector2]) -> Array[PackedVector2Array]:
	const PER_PART: int = 4
	var out: Array[PackedVector2Array] = []
	var run := PackedVector2Array()
	var marks := ShapeCanvas.smooth(PackedVector2Array(places), PER_PART) if places.size() > 2 else _divide(places)
	for mark: Vector2 in marks:
		if is_seen(mark):
			run.append(_inside(mark))
			continue
		if run.size() > 1:
			out.append(run)
		run = PackedVector2Array()
	if run.size() > 1:
		out.append(run)
	return out


## A field with these corners; what is round the far side stays at the edge.
## Empty when nothing of it is seen.
func enclose(corners: Array[Vector2]) -> PackedVector2Array:
	var out := PackedVector2Array()
	var is_any_seen := false
	for index: int in corners.size():
		for mark: Vector2 in _divide([corners[index], corners[(index + 1) % corners.size()]]):
			is_any_seen = is_any_seen or get_lead(mark) > 0.05
			out.append(at(mark))
	return out if is_any_seen else PackedVector2Array()


## The whole near side at this height, from the left edge to the right one.
func get_level(down: float, from: float = -180.0, to: float = 180.0) -> PackedVector2Array:
	var seen := PackedVector2Array()
	var edge := _get_left_edge()
	var steps := int(180.0 / _STEP)
	for index: int in steps + 1:
		var round := edge - 180.0 * index / steps
		var plain := wrapf(round, -180.0, 180.0)
		if plain >= from - 0.1 and plain <= to + 0.1:
			seen.append(at(Vector2(down, round)))
	return seen


## Between two heights, all round.
func get_band(from: float, to: float) -> PackedVector2Array:
	var low := get_level(to)
	low.reverse()
	return get_level(from) + low


# In degrees, where the far side begins on our left.
func _get_left_edge() -> float:
	if _is_above:
		return rad_to_deg(atan2(_to_eye.x, _to_eye.z)) + 90.0
	return rad_to_deg(atan2(_cosine, _sine)) + 90.0


# Just seen, a seam runs beside the edge and not in its ink.
func _inside(mark: Vector2) -> Vector2:
	var point := at(mark)
	return point if _is_above else _get_row(mark.x).middle.lerp(point, _RIM) if absf(get_lead(mark)) < 0.3 else point


static func _divide(places: Array[Vector2]) -> PackedVector2Array:
	var out := PackedVector2Array()
	for index: int in places.size() - 1:
		var steps := maxi(4 if places.size() == 2 else 1, int(absf(places[index + 1].y - places[index].y) / _STEP))
		for step: int in steps:
			out.append(places[index].lerp(places[index + 1], float(step) / steps))
	out.append(places[-1])
	return out


static func _along(line: PackedVector2Array, t: float) -> Vector2:
	var place := clampf(t, 0.0, 1.0) * (line.size() - 1)
	var index := mini(int(place), line.size() - 2)
	return line[index].lerp(line[index + 1], place - index)


# Between the two it lies between; above and below them it goes straight on.
func _get_row(down: float) -> Row:
	var place := down * (_rows.size() - 1)
	var index := clampi(int(place), 0, _rows.size() - 2)
	var share := place - index
	var a := _rows[index]
	var b := _rows[index + 1]
	var row := Row.new()
	row.middle = a.middle.lerp(b.middle, share)
	row.half = a.half.lerp(b.half, maxf(share, 0.0))
	row.sag = a.sag.lerp(b.sag, share)
	row.aside = a.aside.lerp(b.aside, maxf(share, 0.0))
	row.ahead = a.ahead.lerp(b.ahead, maxf(share, 0.0))
	return row
