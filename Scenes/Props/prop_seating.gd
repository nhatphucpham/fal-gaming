class_name PropSeating
extends RefCounted
## Who sits at which table of the scene. A table belongs between a body and
## its near arm, so the figure paints it, and what lies on it, once more over
## itself: just where they stand. Two at one table paint a half each.
## [codeblock]
## seating.serve(cue, actor, pieces)
## seating.cover(lens, pieces)
## seating.refresh()
## [/codeblock]


class Place:
	extends RefCounted
	var actor: StageActor
	var figure: SideFigure
	var seat: SidePlace
	var table: PropPiece
	var stool: PropPiece
	## 1 looks right.
	var way: float
	## A unit of the clips' furniture in the props' units.
	var unit: float
	## What the figure has painted last, to tell when that has changed.
	var painted: Array = []
	## On the table now; whether somebody else paints the other half of it.
	var things: Array[PropPiece] = []
	var is_shared: bool = false


var _places: Array[Place] = []
var _lens: StageLens


func clear() -> void:
	_places.clear()


## The actor of `cue` sits down as StageSeats has planned it, or at nothing.
func serve(cue: ScreenplayCue, actor: StageActor, pieces: Array[PropPiece]) -> void:
	if not StageSeats.wants(cue.id):
		return
	_places = _places.filter(func(place: Place) -> bool: return place.actor != actor)
	actor.puppet.take_seat(null)
	if cue.seat_way == 0.0:
		return
	var place := Place.new()
	place.actor = actor
	place.figure = (actor.puppet as SidePuppet).figure
	place.way = cue.seat_way
	place.unit = StageSeats.get_unit(actor.actor)
	place.table = _find(StageSeats.TABLE, cue.table_x, pieces)
	place.stool = _find(StageSeats.STOOL, cue.stool_from, pieces)
	if place.table == null and place.stool == null:
		return
	if place.stool != null and place.stool.x != cue.stool_x:
		place.stool.push_to(cue.stool_x)
	place.seat = _make_seat(place)
	_places.append(place)
	actor.puppet.take_seat(place.seat)


## What a figure paints is not to be shown twice; before the pieces are.
func cover(lens: StageLens, pieces: Array[PropPiece]) -> void:
	_lens = lens
	for piece: PropPiece in pieces:
		piece.is_covered = false
	_places = _places.filter(func(place: Place) -> bool: return is_instance_valid(place.actor) and (place.table == null or is_instance_valid(place.table)))
	for place: Place in _places:
		place.things.clear()
		if not _paints(place):
			continue
		place.things = _find_things(place.table, pieces)
		for thing: PropPiece in place.things:
			thing.is_covered = true
		place.is_shared = _places.any(func(other: Place) -> bool: return other != place and other.table == place.table and _paints(other))


## A stool is seen as far aside as whoever sits on it.
func share_lanes(shots: StageShots) -> void:
	const NEAR: float = 30.0
	for place: Place in _places:
		if place.stool != null and is_instance_valid(place.stool) and absf(place.actor.position.x - place.stool.x) < NEAR:
			place.stool.lane = shots.get_lane(place.actor)


## Once all are where the camera sees them: a table on which something has
## changed is painted again.
func refresh() -> void:
	for place: Place in _places:
		if not _paints(place):
			place.painted = []
			continue
		var is_restless := place.things.any(func(thing: PropPiece) -> bool: return thing.is_restless())
		var now: Array = [place.is_shared, _lens.kind]
		for piece: PropPiece in [place.table] + place.things:
			now.append_array([piece, piece.version, _get_way_to(place, piece)])
		if not _is_same(now, place.painted):
			place.figure.refresh()
			place.painted = now
		elif is_restless:
			place.actor.puppet.touch()


## Of a table or stool: how near to the eye the farthest of those sits who
## use it, along `way`; -INF for nobody. It is painted before them all.
func get_sitters_depth(piece: PropPiece, way: float) -> float:
	var depth := -INF
	for place: Place in _places:
		if is_instance_valid(place.actor) and (place.table == piece or place.stool == piece) and place.seat.get_lift_share(place.figure.motion.frame.pose.v) > 0.0:
			depth = maxf(depth, place.actor.position.x * way)
	return depth


func is_used(piece: PropPiece) -> bool:
	return get_sitters_depth(piece, 1.0) > -INF


static func _find(prop_id: StringName, x: float, pieces: Array[PropPiece]) -> PropPiece:
	var nearest: PropPiece
	if is_nan(x):
		return null
	for piece: PropPiece in pieces:
		if piece.id == prop_id and piece.holder == null and (nearest == null or absf(piece.x - x) < absf(nearest.x - x)):
			nearest = piece
	return nearest


func _make_seat(place: Place) -> SidePlace:
	const LOWEST: float = -2.0
	var body_scale := place.actor.puppet.body_scale
	var seat := SidePlace.new()
	seat.has_table = place.table != null
	if seat.has_table:
		seat.height = maxf(SideBoard.HEIGHT * (1.0 - place.unit) / body_scale, LOWEST)
	else:
		seat.height = maxf((SideBoard.STOOL_HEIGHT - SideBench.get_seat_height(place.unit / SideProps.SIZE)) / body_scale, LOWEST)
	if place.stool != null and seat.has_table:
		place.stool.raise(maxf(SideBoard.STOOL_HEIGHT * (place.unit - 1.0) + seat.height * body_scale, 0.0))
	# Bound, for a lambda would keep this, and so itself, from being freed.
	var known: WeakRef = weakref(place)
	seat.paint_table = _paint_table.bind(known)
	seat.see = _see.bind(known)
	return seat


func _paints(place: Place) -> bool:
	if place.table == null or not place.actor.visible or not place.actor.puppet.visible or place.actor.is_queued_for_deletion():
		return false
	var pose := place.figure.motion.frame.pose.v
	if pose[SidePose.TABLE] == SideProps.Table.NONE or pose[SidePose.SET] <= 0.02:
		return false
	# With their back to us the table is behind them, where it stands.
	return not (_lens != null and _lens.is_along() and place.way == _lens.way)


static func _find_things(table: PropPiece, pieces: Array[PropPiece]) -> Array[PropPiece]:
	const STRAY: float = 0.5
	var things: Array[PropPiece] = []
	for piece: PropPiece in pieces:
		if piece != table and piece.holder == null and not piece.is_gliding() and absf(piece.height - table.height - table.row.top * SidePuppet.UNIT) < STRAY and absf(piece.x - table.x) < (table.row.size.x / 2.0 + STRAY) * SidePuppet.UNIT:
			things.append(piece)
	return things


# From the space of a prop to the canvas of the figure.
static func _get_way_to(place: Place, piece: PropPiece) -> Transform2D:
	return place.figure.get_global_transform().affine_inverse() * piece.get_global_transform()


static func _is_same(one: Array, other: Array) -> bool:
	if one.size() != other.size():
		return false
	for index: int in one.size():
		if one[index] is Transform2D:
			if not (one[index] as Transform2D).is_equal_approx(other[index]) and not _is_near(one[index], other[index]):
				return false
		elif one[index] != other[index]:
			return false
	return true


static func _is_near(one: Transform2D, other: Transform2D) -> bool:
	const STRAY: float = 0.05
	const STRETCH: float = 0.002
	return one.origin.distance_to(other.origin) < STRAY and one.x.distance_to(other.x) < STRETCH and one.y.distance_to(other.y) < STRETCH


func _paint_table(brush: SideBrush, known: WeakRef) -> void:
	const FAR: float = 400.0
	var place: Place = known.get_ref()
	if not is_instance_valid(place.table) or not _paints(place):
		return
	var before := brush.canvas.transform
	var is_half := _lens == null or not _lens.is_along()
	var own_half := PackedVector2Array([Vector2(0.0, -FAR), Vector2(-place.way * FAR, -FAR), Vector2(-place.way * FAR, FAR), Vector2(0.0, FAR)])
	for piece: PropPiece in [place.table] + place.things:
		if not is_instance_valid(piece):
			continue
		var is_cut := is_half and (piece == place.table or place.is_shared)
		if is_cut:
			brush.canvas.transform = before * _get_way_to(place, place.table)
			brush.canvas.push_clip(own_half)
		brush.canvas.transform = before * _get_way_to(place, piece)
		piece.paint_on(brush)
		if is_cut:
			brush.canvas.pop_clip(1)
	brush.canvas.transform = before


# A point as the clips measure it from between the feet.
func _see(point: Vector3, known: WeakRef) -> Vector2:
	var place: Place = known.get_ref()
	if not is_instance_valid(place.table):
		return Vector2(point.x, -point.y)
	var x := place.way * point.x * place.unit + (place.actor.position.x - place.table.x) / SidePuppet.UNIT
	var up := point.y * place.unit + place.seat.height * place.actor.puppet.body_scale
	return _get_way_to(place, place.table) * place.table.look.see(Vector3(x, up, point.z * place.unit))
