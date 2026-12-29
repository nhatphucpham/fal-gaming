class_name CrowdWalker
extends Node2D
## One of a crowd: walks about, stops, looks around, runs for its life. All
## it will do is planned leg by leg from its own dice, so where it is
## depends on the time alone and a film repeats exactly.

const WANDER: StringName = &"crowd.wander"
const PASS: StringName = &"crowd.pass"
const WATCH: StringName = &"crowd.watch"
const PANIC: StringName = &"crowd.panic"
const FLEE: StringName = &"crowd.flee"
const LEAVE: StringName = &"crowd.leave"
## Animals keep to one patch and eat; people wander.
const GRAZE: StringName = &"crowd.graze"
const MOVES: Array[StringName] = [WANDER, PASS, WATCH, PANIC, FLEE, LEAVE, GRAZE]
## How high above the ground a flier may be, and how much higher fright takes
## it in a second, beside the cast.
const FLYING_HEIGHT := Vector2(100.0, 150.0)
const FRIGHT_CLIMB: float = 110.0
## How far from the middle of its lane it may be, nearer or farther.
const OFF_LANE: float = 1.3


## A walk from one place to another, or a stop with something to do.
class Leg:
	extends RefCounted
	var start: float
	var seconds: float
	var from: float
	var to: float
	## Nearer or farther meanwhile: where its feet are on the ground.
	var from_y: float
	var to_y: float
	## Stage units of a rig unit as it sets off.
	var unit: float
	var is_stop: bool = true


var look: CrowdLook
var dice := RandomNumberGenerator.new()
## Half of the width that is in sight.
var reach: float = 100.0
## Where it is when a scene opens on it, in parts of `reach`.
var first_place: float = 0.0
## Gone for good, or not here yet.
var is_away: bool = false

## Where on the ground its lane is.
var _lane_y: float
## How large it would be beside the cast.
var _size: float
var _pace: float
var _get_reel: Callable
var _move_id: StringName = WANDER
var _leg: Leg
var _reel: CrowdReel
var _frame: int = -1
var _facing: float = 1.0
## Runs or passes this way.
var _way: float = 1.0
## Above the ground, and since when it climbs.
var _height: float = 0.0
var _climbs_from: float = INF
var _climb: float = 0.0

## When the roots take it, and since when they have it.
var _doom: float = INF
var _held_since: float = INF
var _held_sec: float = 0.0
static var _pen := FxPen.new()
static var _bark := StageRoots.Bark.new()


## `get_reel`: func(look: CrowdLook, act: CrowdLook.Act) -> CrowdReel.
func _init(own_look: CrowdLook, lane_y: float, seed: int, get_reel: Callable) -> void:
	look = own_look
	# Seeds that follow one another would begin alike.
	dice.seed = hash(seed)
	_get_reel = get_reel
	_lane_y = lane_y
	_size = dice.randf_range(0.95, 1.05)
	# The air of its lane is in front of it.
	use_parent_material = true
	position.y = _pick_y()
	_pace = dice.randf_range(1.0 - look.pace_spread, 1.0 + look.pace_spread)
	if look.is_flying:
		_height = dice.randf_range(FLYING_HEIGHT.x, FLYING_HEIGHT.y)


## From now on does `move_id`. `is_there`: since before the scene began;
## else it comes in from a side. `way`: where to run, 0 for any.
func begin(move_id: StringName, time: float, is_there: bool, way: float = 0.0) -> void:
	if is_dead():
		return
	var is_new := _leg == null or is_away
	if is_new and move_id in [FLEE, LEAVE] and not is_there:
		is_away = true
		visible = false
		return
	# Whatever is in the air can only fly by or away.
	_move_id = PASS if look.is_flying and move_id not in [FLEE, LEAVE] else move_id
	_way = way if way != 0.0 else (1.0 if dice.randf() < 0.5 else -1.0)
	is_away = false
	visible = true
	if is_new:
		_begin_new(time, is_there)
		# Something else may be asked of it before it is first shown.
		position.x = _leg.from
		return
	var x := position.x
	if look.is_flying:
		if move_id == FLEE:
			_climbs_from = minf(_climbs_from, time)
		_go(x, _way * _get_wing(), time)
		return
	match move_id:
		PANIC, FLEE:
			# Nobody understands at once.
			_stop(x, time, dice.randf_range(0.15, 1.0), true)
		_:
			_stop(x, time, dice.randf_range(0.0, 1.2))


## Where it is and what it looks like at `time`, which never goes back.
func show_at(time: float) -> void:
	if is_away or _leg == null:
		return
	if time >= _doom:
		var at := _doom
		_doom = INF
		show_at(at)
		_seize(at)
	if is_dead():
		_show_held(time - _held_since)
		return
	while not is_away and time >= _leg.start + _leg.seconds:
		_plan_next(_leg.to, _leg.start + _leg.seconds)
	if is_away:
		visible = false
		return
	var passed := maxf(time - _leg.start, 0.0)
	var frame: int
	if _leg.is_stop:
		position.x = _leg.to
		frame = _reel.get_clip_frame(passed)
	else:
		var part := StagePuppet.ease_ramps(clampf(passed / _leg.seconds, 0.0, 1.0), _leg.seconds)
		position = Vector2(lerpf(_leg.from, _leg.to, part), lerpf(_leg.from_y, _leg.to_y, part))
		frame = _reel.get_step_frame(absf(position.x - _leg.from) / _leg.unit)
	_climb = FRIGHT_CLIMB * maxf(time - _climbs_from, 0.0)
	if frame != _frame:
		_frame = frame
		queue_redraw()


## Whether it can be painted as it is now without filming first.
func is_filmed() -> bool:
	return is_away or _reel == null or _frame < 0 or _reel.count_filmed() > _frame


func doom_at(time: float) -> void:
	if not is_dead():
		_doom = time


## In the grip of the roots, or killed by them.
func is_dead() -> bool:
	return _held_since < INF


func film_next() -> void:
	_reel.film_next()


func _draw() -> void:
	if _reel == null or _frame < 0:
		return
	var unit := _get_unit()
	var up := (_height + _climb) * StageBrush.get_size_at(position.y)
	var own := Transform2D(0.0, Vector2(_facing, 1.0) * unit, 0.0, Vector2(0.0, -up))
	if not is_dead():
		draw_mesh(_reel.get_mesh(_frame), null, own)
		return
	const LEFT: float = 0.6
	var home := Transform2D(0.0, Vector2(_facing, 1.0) * unit, 0.0, Vector2.ZERO)
	_pen.fit(self)
	_pen.begin(home, 1.0)
	StageRoots.paint_grip_behind(_pen, _bark, _held_sec, LEFT, _size * 90.0)
	_pen.canvas.commit(get_canvas_item())
	draw_mesh(_reel.get_mesh(_frame), null, own)
	_pen.begin(home, 1.0)
	StageRoots.paint_grip(_pen, _bark, _held_sec, _size * 90.0, up / unit)
	_pen.canvas.commit(get_canvas_item())


# Whoever is out of sight is not seen again.
func _seize(time: float) -> void:
	if is_away or absf(position.x) >= reach:
		is_away = true
		visible = false
		return
	_held_since = time
	_climbs_from = INF
	_frame = -1


# Struggles in the air, then falls and lies there. Once nothing moves any
# more it is not painted again.
func _show_held(age: float) -> void:
	const LIFT: float = 17.0
	const STILL_SEC: float = 5.0
	var is_falling := age >= StageRoots.KILL_SEC
	_reel = _get_reel.call(look, CrowdLook.Act.FALL if is_falling else CrowdLook.Act.SHOCK)
	_frame = _reel.get_last_frame(age - StageRoots.KILL_SEC) if is_falling else _reel.get_clip_frame(age)
	var raised := smoothstep(0.25, StageRoots.CLOSED_SEC, age) * (1.0 - smoothstep(StageRoots.KILL_SEC, StageRoots.KILL_SEC + 0.25, age))
	_climb = LIFT * raised * SidePuppet.UNIT * _size
	if age < STILL_SEC or _held_sec < STILL_SEC:
		_held_sec = minf(age, STILL_SEC)
		queue_redraw()


# The nearer, the larger.
func _get_unit() -> float:
	return SidePuppet.UNIT * _size * StageBrush.get_size_at(position.y)


func _pick_y() -> float:
	return _lane_y + dice.randf_range(-OFF_LANE, OFF_LANE)


func _get_wing() -> float:
	return reach + 30.0


func _begin_new(time: float, is_there: bool) -> void:
	var x := first_place * reach
	if not is_there:
		_enter(time + dice.randf_range(0.0, 3.0))
	elif _move_id in [WANDER, GRAZE] and dice.randf() > look.stop_share:
		_go(x, dice.randf_range(-reach, reach), time)
	elif _move_id == PASS or _move_id == PANIC:
		# Under way already.
		_go(x, _way * _get_wing(), time)
	else:
		_stop(x, time, dice.randf_range(0.0, 2.0))
		if _move_id == WATCH:
			_face_middle()


# What follows on a leg that ended at `x`.
func _plan_next(x: float, time: float) -> void:
	var is_out := absf(x) >= _get_wing() - 1.0
	match _move_id:
		PASS:
			if is_out:
				_enter(time + dice.randf_range(0.2, 4.0))
			else:
				_go(x, _way * _get_wing(), time)
		PANIC:
			if is_out:
				_way = 1.0 if dice.randf() < 0.5 else -1.0
				_enter(time + dice.randf_range(0.2, 2.5))
			else:
				_go(x, _way * _get_wing(), time)
		FLEE, LEAVE:
			if is_out:
				is_away = true
			else:
				_go(x, _way * _get_wing(), time)
		WATCH:
			_watch(x, time, is_out)
		_:
			# Two stops never follow one another, but a grazer's.
			var may_stop := not _leg.is_stop or _move_id == GRAZE
			if not is_out and may_stop and dice.randf() < look.stop_share * 1.6:
				_stop(x, time, dice.randf_range(look.stop_sec.x, look.stop_sec.y))
			else:
				var goal := dice.randf_range(-1.15, 1.15) * reach
				if _move_id == GRAZE and not is_out:
					goal = x + dice.randf_range(-0.3, 0.3) * reach
				if absf(goal - x) < 18.0:
					goal = x - signf(x) * dice.randf_range(25.0, 60.0)
				_go(x, goal, time)


# Finds a place to see from, then stands there.
func _watch(x: float, time: float, is_out: bool) -> void:
	if is_out:
		_go(x, dice.randf_range(-0.95, 0.95) * reach, time)
		return
	_stop(x, time, dice.randf_range(1.5, 4.5))
	_face_middle()


func _face_middle() -> void:
	if absf(_leg.to) > 6.0:
		_facing = -signf(_leg.to)


func _enter(time: float) -> void:
	var goal := _way * _get_wing()
	if _move_id in [WATCH, WANDER, GRAZE]:
		goal = dice.randf_range(-0.95, 0.95) * reach
		_way = signf(goal) * (-1.0 if dice.randf() < 0.7 else 1.0)
	_go(-_way * _get_wing(), goal, time)


func _go(from: float, to: float, time: float) -> void:
	var is_running := _move_id == PANIC or _move_id == FLEE
	_reel = _get_reel.call(look, CrowdLook.Act.RUN if is_running else CrowdLook.Act.WALK)
	var unit := _get_unit()
	# Whole turns of the feet, so that it stops as it set off.
	var turns := maxf(roundf(absf(to - from) / unit / _reel.stride), 1.0)
	var way := signf(to - from) * turns * _reel.stride * unit
	_leg = Leg.new()
	_leg.start = time
	_leg.from = from
	_leg.to = from + way
	_leg.from_y = position.y
	_leg.to_y = _pick_y()
	_leg.unit = unit
	_leg.is_stop = false
	_leg.seconds = absf(way) / (_reel.speed * unit * _pace) + StageActions.RAMP_SEC
	_facing = signf(way)
	_frame = -1


func _stop(x: float, time: float, seconds: float, is_afraid: bool = false) -> void:
	_leg = Leg.new()
	_leg.start = time
	_leg.from = x
	_leg.to = x
	var act := CrowdLook.Act.STAND
	if is_afraid:
		act = CrowdLook.Act.SHOCK
	elif seconds > 1.0 and dice.randf() < look.gesture_share:
		act = CrowdLook.Act.GESTURE
	_reel = _get_reel.call(look, act)
	_leg.seconds = _reel.seconds if act == CrowdLook.Act.GESTURE else seconds
	_frame = -1
