class_name StageSeats
extends RefCounted
## Where people sit down in a scene: at a table that stands there, on a stool
## that does, and only when there is none at one that is brought for them and
## has been there since the scene began. StageTimeline plans with it,
## PropSeating shows it.
## [codeblock]
## seats.note_prop(cue, x)
## if StageSeats.wants(cue.id):
##     cue.to_x = seats.plan(cue, from_x, performer, toward_x)
## [/codeblock]

const TABLE: StringName = &"prop.table"
const STOOL: StringName = &"prop.stool"
## How far somebody goes to a table for this, in stage units.
const _REACH: Dictionary[StringName, float] = {
	&"act.sit": 46.0, &"act.sit_table": 80.0, &"act.dine": 80.0, &"act.drink": 60.0, &"act.write": 60.0,
}
## These want a table: it is brought when there is none. The others have
## furniture of their own.
const _BRINGS_TABLE: Array[StringName] = [&"act.sit_table", &"act.dine"]
const _STANDING: Array[StringName] = [&"act.write"]
const _STOOL_REACH: float = 50.0
## Along the way the figure looks, in the rig's units: the near edge of the
## table, the middle of the stool, and that of a seat without a table.
const _EDGE: float = 14.0
const _STOOL_X: float = -3.0
const _SEAT_X: float = -7.0


## Who sits where.
class Seat:
	extends RefCounted
	var x: float
	## The way they look: at the table.
	var way: float
	var table_x: float = NAN
	var stool_x: float = NAN


var _tables: Array[float] = []
var _stools: Array[float] = []
var _seats: Dictionary[String, Seat] = {}


static func wants(action_id: StringName) -> bool:
	return _REACH.has(action_id)


func clear() -> void:
	_tables.clear()
	_stools.clear()
	_seats.clear()


## A table or a stool is put at `x`, or taken away from there.
func note_prop(cue: ScreenplayCue, x: float) -> void:
	if cue.id != TABLE and cue.id != STOOL:
		return
	var places := _tables if cue.id == TABLE else _stools
	if cue.way_id != PropKeeper.ADD:
		places.erase(_find_nearest(places, x, INF))
	if cue.way_id != PropKeeper.AWAY:
		places.append(x)


## They have got up or gone.
func leave(actor_name: String) -> void:
	_seats.erase(actor_name)


## Fills in where the actor of `cue` sits and returns where they go for it:
## `from` when there is nothing to sit at. `toward`: whom or what they look at.
func plan(cue: ScreenplayCue, from: float, performer: ScreenplayActor, toward: float) -> float:
	if BeastCasting.fits(performer) or performer.is_mounted():
		return from
	var unit := get_unit(performer) * SidePuppet.UNIT
	var seat: Seat = _seats.get(cue.actor)
	if seat == null or is_nan(seat.table_x) and cue.id != &"act.sit":
		leave(cue.actor)
		seat = _find_at_table(cue, from, unit)
		if seat == null and cue.id == &"act.sit":
			seat = _find_on_stool(from, unit, toward)
		if seat == null and _BRINGS_TABLE.has(cue.id):
			seat = _bring_table(cue, from, unit, toward)
		if seat == null:
			return from
	_seats[cue.actor] = seat
	if not is_nan(seat.table_x) and is_nan(seat.stool_x) and not _STANDING.has(cue.id):
		_take_stool(cue, seat, unit)
	elif not is_nan(seat.stool_x):
		cue.stool_from = seat.stool_x
	cue.seat_way = seat.way
	cue.table_x = seat.table_x
	cue.stool_x = seat.stool_x
	return seat.x


## A unit of the clips' furniture for that body, in units of the props.
static func get_unit(performer: ScreenplayActor) -> float:
	var body := SideCasting.get_body(performer)
	return SideProps.SIZE * body.leg_scale * StagePuppet.get_own_scale(performer) * body.figure_scale


# On their own side of the nearest one, or across it when that is taken.
func _find_at_table(cue: ScreenplayCue, from: float, unit: float) -> Seat:
	const HIGH_FOR_STANDING: float = 8.0
	if _STANDING.has(cue.id) and SideBoard.HEIGHT * (1.0 - unit / SidePuppet.UNIT) > HIGH_FOR_STANDING:
		return null
	var best: Seat
	for table: float in _tables:
		if absf(table - from) > _REACH[cue.id]:
			continue
		var own_side := 1.0 if from > table else -1.0
		for side: float in [own_side, -own_side]:
			if _is_taken(table, side):
				continue
			if best == null or absf(table - from) < absf(best.table_x - from):
				best = _make_at_table(table, -side, unit)
			break
	return best


static func _make_at_table(table: float, way: float, unit: float) -> Seat:
	var seat := Seat.new()
	seat.way = way
	seat.table_x = table
	seat.x = table - way * _get_gap(unit)
	return seat


# From whoever sits to the middle of the table.
static func _get_gap(unit: float) -> float:
	return _EDGE * unit + PropCatalog.get_row(TABLE).size.x / 2.0 * SidePuppet.UNIT


func _find_on_stool(from: float, unit: float, toward: float) -> Seat:
	var stool := _find_nearest(_stools.filter(_is_free), from, _STOOL_REACH)
	if is_nan(stool):
		return null
	var seat := Seat.new()
	seat.way = 1.0 if toward >= from else -1.0
	seat.stool_x = stool
	seat.x = stool - seat.way * _SEAT_X * unit
	return seat


func _bring_table(cue: ScreenplayCue, from: float, unit: float, toward: float) -> Seat:
	var way := 1.0 if toward >= from else -1.0
	var table := from + way * _get_gap(unit)
	_tables.append(table)
	cue.brings.append([TABLE, table])
	var seat := _make_at_table(table, way, unit)
	seat.x = from
	return seat


# One that stands near is drawn up to the table.
func _take_stool(cue: ScreenplayCue, seat: Seat, unit: float) -> void:
	var stool := _find_nearest(_stools.filter(_is_free), seat.x, _STOOL_REACH)
	seat.stool_x = seat.x + seat.way * _STOOL_X * unit
	if is_nan(stool):
		cue.brings.append([STOOL, seat.stool_x])
		cue.stool_from = seat.stool_x
	else:
		_stools.erase(stool)
		cue.stool_from = stool
	_stools.append(seat.stool_x)


func _is_free(stool: float) -> bool:
	return _seats.values().all(func(seat: Seat) -> bool: return seat.stool_x != stool)


func _is_taken(table: float, side: float) -> bool:
	return _seats.values().any(func(seat: Seat) -> bool: return seat.table_x == table and seat.way == -side)


static func _find_nearest(places: Array, x: float, reach: float) -> float:
	var nearest := NAN
	for place: float in places:
		if absf(place - x) <= reach and (is_nan(nearest) or absf(place - x) < absf(nearest - x)):
			nearest = place
	return nearest
