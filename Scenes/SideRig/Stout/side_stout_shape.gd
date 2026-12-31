class_name SideStoutShape
extends RefCounted
## The round trunk of a stout body, as cross sections seen from wherever
## the frame looks: every place on it is `t` down the body (0 neck, 1 waist,
## 2 hip, 3 hem) and an angle round it (0 the middle of the belly, 90 the
## near side, 180 the spine), so cloth laid on it is right in every view.
## [codeblock]
## var shape := SideStoutShape.new(subject.frame)
## brush.draw(shape.get_outline(), coat)
## [/codeblock]

const RINGS: int = 24
const HEM: float = 3.0
const _HEM_LENGTH: float = 10.0
## [t, depth ahead, depth behind, half width].
const _SLICES: Array[Vector4] = [
	Vector4(0, 4.2, 5, 6.2), Vector4(0.12, 6.6, 7.6, 10.8), Vector4(0.3, 9.8, 9.4, 14), Vector4(0.6, 15.6, 9.6, 16), Vector4(1, 20.8, 9.4, 18.8), Vector4(1.42, 23, 9.8, 20.6),
	Vector4(1.74, 20.8, 11, 19.8), Vector4(1.98, 16.2, 12.2, 17.6), Vector4(2.22, 14, 13.4, 17), Vector4(2.6, 14.2, 15.2, 17.2), Vector4(3, 15, 13.8, 17.8),
]
## Bent deeper than this the sash follows less, and the hem hangs down.
const _STEEP_DEG: float = 12.0
## Bent this deep the body lies on its belly, and all of it lies level.
const _PRONE_DEG := Vector2(60.0, 80.0)
## The ground then presses the belly flat, and the back rises instead.
const _PRESSED: float = 11.5
const _PRESSED_UP: float = 0.3
## And so are the buttocks of who lies on the back.
const _PRESSED_BEHIND: float = 12.1
## Turned over this far, as seen, the trunk's own sides are its edges.
const _TURNED_DEG := Vector2(35.0, 70.0)

## The slices at each ring, worked out once.
static var _girths := PackedVector3Array()

## Across the trunk as seen: to the right of the upright body, down for who
## lies on the belly with the head to the right.
var right: Vector2

var _middles := PackedVector2Array()
var _aheads := PackedVector2Array()
var _sides := PackedVector2Array()


func _init(frame: SideFrame) -> void:
	if _girths.is_empty():
		for index: int in RINGS + 1:
			_girths.append(_get_girth(_get_t(index)))
	var trunk := frame.trunk
	right = _get_right(frame)
	var spine := frame.pose.v[SidePose.SP]
	var prone := smoothstep(_PRONE_DEG.x, _PRONE_DEG.y, spine)
	var tilt := _STEEP_DEG + (spine - _STEEP_DEG) * 0.4 if spine > _STEEP_DEG else spine
	var hang := tilt * _STEEP_DEG / spine if spine > _STEEP_DEG else tilt
	tilt = lerpf(tilt, spine, prone)
	hang = lerpf(hang, spine, prone)
	for index: int in RINGS + 1:
		var t := _get_t(index)
		var girth := _girths[index]
		var pressed := maxf(0.0, girth.x - _PRESSED) * prone
		girth += Vector3(-pressed, pressed * _PRESSED_UP, 0.0)
		var fat := exp(-pow((t - 1.4) / 0.55, 2.0))
		var ahead := SideRig.dir(90.0 - lerpf(trunk.lean, tilt, smoothstep(0.55, 1.45, t)), 1.0)
		girth.y -= maxf(0.0, girth.y - _PRESSED_BEHIND) * smoothstep(0.5, 0.9, -ahead.rotated(frame.rotation).y)
		var middle := trunk.neck.lerp(trunk.waist, t) if t < 1.0 else trunk.waist.lerp(trunk.pelvis, minf(t - 1.0, 1.0))
		var front := middle + ahead * girth.x + Vector2(frame.belly.x, frame.belly.y) * fat
		var back := middle - ahead * girth.y + Vector2(0.0, frame.belly.y * fat * 0.25)
		var side := frame.belly.z * fat
		if t > 2.0:
			var length := (t - 2.0) * _HEM_LENGTH
			front += SideRig.dir(frame.hem.x - hang * (1.0 - clampf(frame.hem.x / 40.0, 0.0, 1.0)), length)
			back += SideRig.dir(-frame.hem.y * (1.0 - prone) - hang, length)
			side += frame.hem.z * (t - 2.0)
		var center := frame.project((front + back) / 2.0, side)
		_middles.append(center)
		_aheads.append((frame.project(front, side) - frame.project(back, side)) / 2.0)
		_sides.append(frame.project((front + back) / 2.0, side + girth.z) - center)


## A place on the cloth; what is round the far side is kept at the edge.
func at(t: float, degrees: float) -> Vector2:
	var ring := _get_ring(t)
	var edge := _get_edge(ring)
	return _place(ring, clampf(_near_turn(deg_to_rad(degrees), edge), edge, edge + PI))


func is_seen(t: float, degrees: float) -> bool:
	var edge := _get_edge(_get_ring(t))
	return _near_turn(deg_to_rad(degrees), edge) <= edge + PI and _near_turn(deg_to_rad(degrees), edge) >= edge


## From the left edge (0) to the right one (1), as we see it.
func across(t: float, share: float) -> Vector2:
	var ring := _get_ring(t)
	var edge := _get_edge(ring)
	return _place(ring, edge + PI).lerp(_place(ring, edge), share)


## `across` for a list of (t, share).
func across_all(marks: Array[Vector2]) -> PackedVector2Array:
	var out := PackedVector2Array()
	for mark: Vector2 in marks:
		out.append(across(mark.x, mark.y))
	return out


## Round the side we see, from right to left, `sag` lower in the middle.
func around(t: float, sag: float = 0.0) -> PackedVector2Array:
	const STEPS: int = 12
	var ring := _get_ring(t)
	var edge := _get_edge(ring)
	var down := right.orthogonal() * -sag
	var out := PackedVector2Array()
	for index: int in STEPS + 1:
		var share := float(index) / STEPS
		out.append(_place(ring, edge + PI * share) + down * sin(PI * share))
	return out


## The whole trunk down to `end`.
func get_outline(end: float = HEM) -> PackedVector2Array:
	var out := PackedVector2Array()
	var last := int(end / HEM * RINGS)
	for index: int in range(1, last + 1):
		out.append(across(_get_t(index), 1.0))
	out.append_array(around(end, 1.8))
	for index: int in range(last, 0, -1):
		out.append(across(_get_t(index), 0.0))
	return out


func get_top() -> Vector2:
	return _middles[0]


## The seen parts of a line through (t, degrees) marks.
func trace(marks: PackedVector2Array) -> Array[PackedVector2Array]:
	var out: Array[PackedVector2Array] = []
	var run := PackedVector2Array()
	for mark: Vector2 in marks:
		if is_seen(mark.x, mark.y):
			run.append(at(mark.x, mark.y))
			continue
		if run.size() > 1:
			out.append(run)
		run = PackedVector2Array()
	if run.size() > 1:
		out.append(run)
	return out


## The seen parts of cloth from `start` to `end`, between two angles that
## are func(t: float) -> float in degrees.
func wrap(start: float, end: float, from: Callable, to: Callable) -> Array[PackedVector2Array]:
	const ROWS: int = 14
	const EDGE_STEPS: int = 6
	const NARROWEST: float = 0.026
	var out: Array[PackedVector2Array] = []
	for turn: float in [-TAU, 0.0, TAU]:
		var rows: Array[Vector3] = []
		var widest := 0.0
		for index: int in ROWS + 1:
			var t := lerpf(start, end, float(index) / ROWS)
			var edge := _get_edge(_get_ring(t)) + turn
			var low := clampf(deg_to_rad(from.call(t)), edge, edge + PI)
			var high := clampf(deg_to_rad(to.call(t)), edge, edge + PI)
			widest = maxf(widest, high - low)
			rows.append(Vector3(t, low, high))
		if widest < NARROWEST:
			continue
		var points := PackedVector2Array()
		for row: Vector3 in rows:
			points.append(_place(_get_ring(row.x), row.y))
		for index: int in range(1, EDGE_STEPS):
			points.append(_place(_get_ring(rows[-1].x), lerpf(rows[-1].y, rows[-1].z, float(index) / EDGE_STEPS)))
		for index: int in range(ROWS, -1, -1):
			points.append(_place(_get_ring(rows[index].x), rows[index].z))
		for index: int in range(1, EDGE_STEPS):
			points.append(_place(_get_ring(rows[0].x), lerpf(rows[0].z, rows[0].y, float(index) / EDGE_STEPS)))
		out.append(points)
	return out


static func _get_right(frame: SideFrame) -> Vector2:
	var upright := Vector2.RIGHT.rotated(frame.rotation * frame.face)
	var top := frame.project(frame.trunk.neck, 0.0)
	var turn := upright.angle_to((top - frame.project(frame.trunk.pelvis, 0.0)).orthogonal() * -1.0)
	return upright.rotated(turn * smoothstep(deg_to_rad(_TURNED_DEG.x), deg_to_rad(_TURNED_DEG.y), absf(turn)))


static func _get_t(ring: int) -> float:
	return HEM * ring / RINGS


# A smooth curve through the slices.
static func _get_girth(t: float) -> Vector3:
	var i := 1
	while i < _SLICES.size() - 1 and _SLICES[i].x < t:
		i += 1
	var a := _SLICES[maxi(0, i - 2)]
	var b := _SLICES[i - 1]
	var c := _SLICES[i]
	var d := _SLICES[mini(_SLICES.size() - 1, i + 1)]
	var span := c.x - b.x
	var weight := clampf((t - b.x) / span, 0.0, 1.0)
	var out := Vector3.ZERO
	for axis: int in 3:
		var field := axis + 1
		out[axis] = _hermite(b[field], c[field], (c[field] - a[field]) / (c.x - a.x) * span, (d[field] - b[field]) / (d.x - b.x) * span, weight)
	return out


static func _hermite(a: float, b: float, speed_a: float, speed_b: float, t: float) -> float:
	var t2 := t * t
	var t3 := t2 * t
	return a * (2.0 * t3 - 3.0 * t2 + 1.0) + speed_a * (t3 - 2.0 * t2 + t) + b * (3.0 * t2 - 2.0 * t3) + speed_b * (t3 - t2)


# Middle, step to the front and step to the near side.
func _get_ring(t: float) -> PackedVector2Array:
	var share := clampf(t / HEM, 0.0, 1.0) * RINGS
	var index := mini(int(share), RINGS - 1)
	share -= index
	return PackedVector2Array([_middles[index].lerp(_middles[index + 1], share), _aheads[index].lerp(_aheads[index + 1], share), _sides[index].lerp(_sides[index + 1], share)])


# The angle that is farthest to the right.
func _get_edge(ring: PackedVector2Array) -> float:
	return atan2(ring[2].dot(right), ring[1].dot(right))


static func _place(ring: PackedVector2Array, angle: float) -> Vector2:
	return ring[0] + ring[1] * cos(angle) + ring[2] * sin(angle)


# The same angle, less than half a turn from the middle of what we see.
static func _near_turn(angle: float, edge: float) -> float:
	var middle := edge + PI / 2.0
	return middle + angle_difference(middle, angle)
