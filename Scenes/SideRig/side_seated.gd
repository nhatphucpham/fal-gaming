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
	var whole := _get_largest(SideBrush.join(pieces))
	return _get_largest(Geometry2D.clip_polygons(whole, seat))


static func _get_largest(shapes: Array[PackedVector2Array]) -> PackedVector2Array:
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
