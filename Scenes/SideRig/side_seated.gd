class_name SideSeated
extends RefCounted
## How a leading part sits on a bench or a stool, seen from the side: the
## back of the gown lies on the seat and falls over its front edge.
## [codeblock]
## var seat := SideSeated.of(subject)
## if seat != null: outline = seat.settle(outline)
## [/codeblock]

const _FAR: float = 400.0
const _BUTTOCK: float = 6.6

## 0 while still on foot, 1 when all the weight is on the seat.
var share: float
## Height of the seat, and where it ends under the knees.
var top: float
var edge: float

var _pelvis: Vector2
var _knee: Vector2


## Null for all who do not sit so.
static func of(s: SideSubject) -> SideSeated:
	if not s.is_lead or s.is_above or s.frame.cosine < 0.5 or s.v[SidePose.SET] <= 0.0:
		return null
	var seat := SideSeated.new()
	var size := s.frame.body.leg_scale
	match int(s.v[SidePose.TABLE]):
		SideProps.Table.BENCH:
			var place := SideBench.get_seat(size)
			seat.edge = place.x
			seat.top = place.y
		SideProps.Table.TEA, SideProps.Table.BOARD:
			seat.edge = 8.6 * SideProps.SIZE * size
			seat.top = -26.2 * SideProps.SIZE * size
		_:
			return null
	seat._pelvis = s.at[SideRig.PELVIS]
	var near := s.joint(SideRig.KN, SideRig.NEAR)
	var far := s.joint(SideRig.KN, SideRig.FAR)
	seat._knee = near if near.x > far.x else far
	# Feet still under the seat: the cloth hangs behind them.
	seat.edge = minf(seat.edge, minf(s.joint(SideRig.AN, SideRig.NEAR).x, s.joint(SideRig.AN, SideRig.FAR).x) - 5.0)
	# The cloth is pressed flat by the thighs.
	seat.top += 1.8 * size
	seat.share = smoothstep(seat.top - 18.0, seat.top - 7.0, seat._pelvis.y) * minf(s.v[SidePose.SET], 1.0)
	return seat if seat.share > 0.0 else null


## How far the thighs of one seen from the side carry the seat: 1 on a bench,
## on the heels or cowering, 0 on foot, on upright knees, astride or lying.
static func get_crouch(s: SideSubject) -> float:
	const ON_KNEES: float = 24.0
	const ON_HEELS: float = 15.0
	if s.is_full or s.frame.rotation != 0.0 or s.v[SidePose.ASTRIDE] > 0.0:
		return 0.0
	return maxf(clampf(s.v[SidePose.SET], 0.0, 1.0), 1.0 - smoothstep(ON_HEELS, ON_KNEES, s.v[SidePose.HY]))


## The same skirt, gone round the buttocks, its folds with it. After `cut`.
static func fill_out(s: SideSubject, skirt: SideSkirt) -> void:
	const FREE := Vector2(0.95, 1.4) ## Of a thigh, where it hangs free again.
	var bend := minf(get_bend(s, SideRig.NEAR), get_bend(s, SideRig.FAR))
	var left := lerpf(FREE.x, FREE.y, bend) * s.frame.body.thigh
	var free := 1
	while free < skirt.last.size() - 1 and left > 0.0:
		left -= skirt.last[free].distance_to(skirt.last[free - 1])
		free += 1
	var seat := get_buttocks(s, PackedVector2Array([skirt.last[0], skirt.last[free]]))
	if seat.is_empty():
		return
	skirt.last = _hang(s, round_out(s, skirt.last, seat))
	seat = get_buttocks(s, PackedVector2Array([skirt.last[0], skirt.last[free]]))
	skirt.finish()
	skirt.outline = get_largest(SideBrush.join([skirt.outline, seat]))


## The seat of one trouser leg: it runs out down the back of the thigh, which
## is `half` as wide there as the cloth. Empty where `get_buttocks` is.
static func get_trouser_seat(s: SideSubject, side: int, half: float) -> PackedVector2Array:
	const DOWN: float = 0.62
	var hip := s.joint(SideRig.HIP, side)
	var thigh := s.joint(SideRig.KN, side) - hip
	var back := thigh.normalized().orthogonal() * -s.frame.face
	return get_buttocks(s, PackedVector2Array([hip + thigh * DOWN + back * half]), [side])


## The cloth of a trouser leg with its seat.
static func fill_leg(s: SideSubject, cloth: PackedVector2Array, side: int, half: float) -> PackedVector2Array:
	var seat := get_trouser_seat(s, side, half)
	return cloth if seat.is_empty() else get_largest(SideBrush.join([cloth, seat]))


## What the buttocks and thighs fill under cloth, seen from the side: without
## them it hangs from the sash like a sheet, or from raised thighs with a gap
## behind. They round out with the bend of the hips, from what they are on
## one who stands. The cloth comes to them from `edge[0]` and falls from them
## to `edge[1]`, places on its back edge. `sides` are the legs it is hung round.
static func get_buttocks(s: SideSubject, edge := PackedVector2Array(), sides: Array[int] = [SideRig.NEAR, SideRig.FAR]) -> PackedVector2Array:
	const AT_REST: float = 0.55
	const STANDING := Vector2(2.2, 5.0)
	const BENT := Vector2(1.6, 2.2)
	const ROUND := Vector2(6.9, 5.4)
	const THIGH := Vector2(0.2, 0.6) ## How far along it, standing and bent.
	const FLOOR: float = 1.0
	var seat := PackedVector2Array()
	if s.is_full or s.v[SidePose.ASTRIDE] > 0.0:
		return seat
	var size := s.frame.body.seat_size
	var turned := absf(s.frame.cosine)
	var down := get_down(s)
	var behind := get_behind(s)
	for side: int in sides:
		var hip := s.joint(SideRig.HIP, side)
		var thigh := s.joint(SideRig.KN, side) - hip
		var bend := get_bend(s, side)
		var share := lerpf(AT_REST, 1.0, bend)
		var place := (STANDING * Vector2(turned, 1.0)).lerp(BENT, bend)
		var width := size * lerpf(0.5, 1.0, share)
		seat.append_array(SideBrush.limb(hip + (behind * place.x + down * place.y) * size, hip + thigh * lerpf(THIGH.x, THIGH.y, bend), ROUND.x * width, ROUND.y * width))
	if seat.is_empty():
		return seat
	seat.append_array(edge)
	if s.frame.rotation == 0.0:
		for index: int in seat.size():
			seat[index].y = minf(seat[index].y, FLOOR)
	seat = Geometry2D.convex_hull(seat)
	seat.remove_at(seat.size() - 1)
	return seat


## How far the thigh is raised against the trunk: 0 standing, 1 seated.
static func get_bend(s: SideSubject, side: int) -> float:
	const BEND := Vector2(0.35, 1.3)
	var thigh := s.joint(SideRig.KN, side) - s.joint(SideRig.HIP, side)
	return smoothstep(BEND.x, BEND.y, atan2(-thigh.dot(get_behind(s)), thigh.dot(get_down(s))))


## Down along the trunk, and out behind it.
static func get_down(s: SideSubject) -> Vector2:
	return (s.at[SideRig.PELVIS] - s.at[SideRig.WAIST]).normalized()


static func get_behind(s: SideSubject) -> Vector2:
	return get_down(s).orthogonal() * -s.frame.face


## The back edge of a cloth, moved out to where `seat` ends behind it.
static func round_out(s: SideSubject, line: PackedVector2Array, seat: PackedVector2Array) -> PackedVector2Array:
	const REACH: float = 60.0
	var out := line.duplicate()
	var behind := get_behind(s)
	for index: int in line.size():
		for part: PackedVector2Array in Geometry2D.intersect_polyline_with_polygon(PackedVector2Array([line[index], line[index] + behind * REACH]), seat):
			for point: Vector2 in part:
				if (point - out[index]).dot(behind) > 0.0:
					out[index] = point
	return out


## The back edge of a short flap that is open at the sides, hung over the
## buttocks.
static func hang_flap(s: SideSubject, line: PackedVector2Array) -> PackedVector2Array:
	var seat := get_buttocks(s)
	return line if seat.is_empty() else _hang(s, round_out(s, line, seat))


# From where it stands out most cloth falls; it does not cling below that.
static func _hang(s: SideSubject, line: PackedVector2Array) -> PackedVector2Array:
	const RETURN: float = 0.22 ## How fast it comes in again.
	var behind := get_behind(s)
	var out := line.duplicate()
	for index: int in range(1, out.size()):
		var step := out[index] - out[index - 1]
		var lost := -step.dot(behind) - RETURN * step.length()
		if lost > 0.0:
			out[index] += behind * lost
	return out


## The back edge of the cloth: round the buttocks, along the seat, down.
func lay(back: PackedVector2Array) -> PackedVector2Array:
	const BEHIND: float = 8.4
	const DROP: float = 0.4
	var heel := _pelvis.x - BEHIND
	var way := PackedVector2Array([back[0], Vector2(heel, lerpf(back[0].y, top, 0.5)), Vector2(heel + 1.2, lerpf(back[0].y, top, 0.82)), Vector2(heel + 4.6, top), Vector2(edge, top), Vector2(edge + 0.2, top + 5.0), Vector2(edge + DROP, minf(back[-1].y, -5.0))])
	var total := 0.0
	for index: int in range(1, way.size()):
		total += way[index].distance_to(way[index - 1])
	var out := back.duplicate()
	for index: int in range(1, back.size()):
		out[index] = back[index].lerp(_walk(way, total * index / (back.size() - 1)), share)
	return out


## The same cloth with nothing inside the seat and no gap over it.
func settle(cloth: PackedVector2Array) -> PackedVector2Array:
	var right := lerpf(edge - 24.0, edge, share)
	var seat := PackedVector2Array([Vector2(-_FAR, top), Vector2(right, top), Vector2(right, _FAR), Vector2(-_FAR, _FAR)])
	var under := _pelvis + Vector2(lerpf(3.6, -1.6, share), 0.0)
	var pieces: Array[PackedVector2Array] = [cloth, SideBrush.limb(under, _pelvis.lerp(_knee, 0.55), lerpf(5.4, _BUTTOCK, share), 4.4)]
	if share > 0.6:
		pieces.append(PackedVector2Array([under, _pelvis.lerp(_knee, 0.8), Vector2(edge + 1.0, top + 3.0), Vector2(under.x - 3.4, top)]))
	var whole := get_largest(SideBrush.join(pieces))
	return get_largest(Geometry2D.clip_polygons(whole, seat))


## The part of `shapes` with the most area.
static func get_largest(shapes: Array[PackedVector2Array]) -> PackedVector2Array:
	var best := PackedVector2Array()
	var most := 0.0
	for shape: PackedVector2Array in shapes:
		var area := 0.0
		for index: int in shape.size():
			area += shape[index].cross(shape[(index + 1) % shape.size()])
		if absf(area) > most:
			most = absf(area)
			best = shape
	return best


static func _walk(way: PackedVector2Array, length: float) -> Vector2:
	var left := length
	for index: int in range(1, way.size()):
		var step := way[index].distance_to(way[index - 1])
		if left <= step:
			return way[index - 1].lerp(way[index], left / maxf(step, 0.001))
		left -= step
	return way[-1]
