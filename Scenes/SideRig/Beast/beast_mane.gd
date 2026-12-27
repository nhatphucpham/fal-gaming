class_name BeastMane
extends RefCounted
## What hangs from a neck: the horse's mane in nine locks along the crest,
## and the cow's dewlap under the throat.

const _LOCKS: int = 9
const _CREST_POINTS: int = 20
const _LENGTHS: PackedFloat32Array = [1.08, 0.78, 1.16, 0.88]


static func paint_mane(pen: BeastPen, frame: BeastFrame, coat: BeastCoat, neck: BeastTube, clock: float) -> void:
	var line := frame.kind.line
	var band := _get_band(frame, neck)
	var locks: Array[PackedVector2Array] = []
	var shines: Array[PackedVector2Array] = []
	for index: int in _LOCKS:
		_add_lock(frame, neck, clock, index, locks, shines)
	pen.ink(band, line)
	for lock: PackedVector2Array in locks:
		pen.ink(lock, line)
	pen.fill(band, coat.hair)
	for lock: PackedVector2Array in locks:
		pen.fill(lock, coat.hair)
	for index: int in range(0, _LOCKS, 2):
		pen.line(shines[index], coat.hair_light, 0.9)


static func paint_dewlap(pen: BeastPen, frame: BeastFrame, coat: BeastCoat, neck: BeastTube, clock: float) -> void:
	var throat := neck.at(12, 0.95)
	var middle := neck.at(5, 1.0)
	var front := frame.get_low(0.98)
	var back := frame.get_low(0.9)
	var swing := Vector2(sin(clock * 2.0) * 1.2 * frame.pose.v[BeastPose.SWAY], 0.0)
	var tip := front + Vector2(4.0, 11.0) + swing
	var fold := PackedVector2Array([throat - Vector2(0.0, 3.0)])
	fold.append_array(BeastCurve.quad(fold[0], middle + Vector2(5.0, 7.0), tip))
	fold.append_array(BeastCurve.quad(tip, back + Vector2(6.0, 10.0) + swing, back - Vector2(4.0, 4.0)))
	fold.append(middle - Vector2(6.0, 8.0))
	pen.shape(fold, coat.shade, frame.kind.line)
	pen.fill([throat - Vector2(3.0, 5.0), middle - Vector2(1.0, 2.0), back + Vector2(1.0, -7.0), middle - Vector2(12.0, 8.0)], coat.shade)
	pen.line([throat.lerp(front, 0.45), front + Vector2(1.0, 5.0) + swing], coat.crease, 1.1)


# Along the top of the neck from the withers (0) to the head (1).
static func _get_crest(neck: BeastTube, along: float, share: float) -> Vector2:
	return neck.between(clampf(lerpf(2.9, neck.size() - 1.0, along), 0.0, neck.size() - 1.001), share)


static func _get_band(frame: BeastFrame, neck: BeastTube) -> PackedVector2Array:
	const CROWN: PackedVector2Array = [Vector2(-3, -11), Vector2(1, -11.2), Vector2(-1, -8.6), Vector2(-5, -7.6)]
	var out := PackedVector2Array()
	for index: int in _CREST_POINTS + 1:
		var t := float(index) / _CREST_POINTS
		out.append(_get_crest(neck, t, -1.02 - 0.16 * sin(PI * minf(1.0, t + 0.12))))
	out.append_array(frame.head * CROWN)
	for index: int in range(_CREST_POINTS, -1, -1):
		out.append(_get_crest(neck, float(index) / _CREST_POINTS, lerpf(-1.02, -0.62, smoothstep(0.0, 7.0, index))))
	return out


# Longest at the withers, short behind the ears; a run lays them back.
static func _add_lock(frame: BeastFrame, neck: BeastTube, clock: float, index: int, locks: Array[PackedVector2Array], shines: Array[PackedVector2Array]) -> void:
	var wind := frame.pose.v[BeastPose.WIND]
	var along := (index + 0.35) / (_LOCKS - 0.3)
	var from := _get_crest(neck, along - 0.1, -1.08)
	var to := _get_crest(neck, minf(1.0, along + 0.1), -1.08)
	var wave := frame.pose.v[BeastPose.SWAY] * sin(clock * (1.0 + wind) - index * 0.75)
	var way := Vector2.from_angle(PI / 2.0 + 0.2 + wind * 1.5 + 0.13 * wave)
	var length := lerpf(5.0, 18.5, smoothstep(0.0, 1.0, along * 1.7)) * lerpf(1.0, 0.5, smoothstep(0.0, 1.0, along * 3.0 - 2.0)) * _LENGTHS[index % 4] * (1.0 + 0.15 * wind)
	var curl := 2.2 + 1.6 * wind * wave
	var root := Transform2D(way * length, Vector2(-way.y, way.x), from.lerp(to, 0.5))
	var tip := root * Vector2(1.0, curl * 1.3)
	var lock := PackedVector2Array([from])
	_add_bezier(lock, root * Vector2(0.35, 2.8), root * Vector2(0.62, 1.2), tip)
	_add_bezier(lock, root * Vector2(0.78, -1.4), root * Vector2(0.45, -4.0), to)
	locks.append(lock)
	shines.append(ShapeCanvas.smooth(root * PackedVector2Array([Vector2(0.12, 0.6), Vector2(0.4, 0.3), Vector2(0.66, 0.5)]), 4))


static func _add_bezier(points: PackedVector2Array, first: Vector2, second: Vector2, to: Vector2) -> void:
	const STEPS: int = 6
	var from := points[-1]
	for step: int in range(1, STEPS + 1):
		points.append(from.bezier_interpolate(first, second, to, float(step) / STEPS))
