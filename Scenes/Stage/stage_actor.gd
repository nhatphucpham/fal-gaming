class_name StageActor
extends Node2D
## A character on the stage, moved by the cues of a StageTimeline: it walks,
## gestures, fights, falls, turns, and speaks with a moving mouth. What it
## looks like and how it moves its limbs is its StagePuppet's business. Its
## origin is between its feet, in stage units.
## [codeblock]
## var actor := StageActor.new(screenplay.cast["Liễu Mi"], clock)
## actor.perform(cue, target_actor)
## [/codeblock]

const FADE_SEC: float = 0.6
## As long as clip.dragged claws at the ground.
const DRAG_SEC: float = 1.75
## From the blow until it has slid to a stop, as clip.knocked_back has it.
const THROWN_SEC: float = 0.62
## No farther than this somebody steps back from a table without turning.
const BACK_STEP: float = 18.0
## Where a chest is when nobody is there to ask.
const CHEST_Y: float = -34.0
## Actions that bring their own face; the others keep the last mood.
const ACTION_MOODS: Dictionary[StringName, StringName] = {
	&"act.laugh": &"mood.laugh", &"act.cheer": &"mood.happy", &"act.cry": &"mood.sad", &"act.rage": &"mood.angry", &"act.attack": &"mood.angry",
	&"act.combo": &"mood.angry", &"act.critical": &"mood.hate", &"act.skill": &"mood.angry", &"act.sword_wave": &"mood.angry", &"act.palm": &"mood.angry", &"act.chant": &"mood.cold", &"act.tremble": &"mood.panic", &"act.fall": &"mood.hurt", &"act.die": &"mood.hurt",
	&"act.kneel": &"mood.hurt", &"act.block": &"mood.resolve", &"act.bow": &"mood.cold", &"act.shoot": &"mood.cold", &"act.shy": &"mood.shy", &"act.think": &"mood.think",
	&"act.wave": &"mood.happy", &"act.clap": &"mood.happy", &"act.skip": &"mood.happy", &"act.hop": &"mood.happy", &"act.spin": &"mood.happy",
	&"act.draw": &"mood.happy", &"act.pinwheel": &"mood.happy", &"act.sulk": &"mood.angry", &"act.trip": &"mood.hurt", &"act.hide": &"mood.worry",
	&"act.hungry": &"mood.tired", &"act.thirsty": &"mood.tired", &"act.cough": &"mood.tired", &"act.shiver": &"mood.worry", &"act.beg": &"mood.sad", &"act.eat": &"mood.happy", &"act.dine": &"mood.happy",
	&"act.huddle": &"mood.sad", &"act.plead": &"mood.worry", &"act.faint": &"mood.tired", &"act.thank": &"mood.moved",
	&"act.bash": &"mood.angry", &"act.stab": &"mood.angry", &"act.parry": &"mood.resolve", &"act.brace": &"mood.resolve",
	&"act.scold": &"mood.angry", &"act.tell": &"mood.happy", &"act.pounce": &"mood.angry",
	&"act.slam": &"mood.angry", &"act.sweep_staff": &"mood.angry", &"act.rune": &"mood.cold", &"act.light": &"mood.neutral", &"act.sneak": &"mood.doubt",
	&"act.hit": &"mood.hurt", &"act.hit_face": &"mood.hurt", &"act.hit_belly": &"mood.hurt", &"act.hit_back": &"mood.hurt", &"act.knocked_back": &"mood.hurt", &"act.wounded": &"mood.hurt",
	&"act.shock": &"mood.shock", &"act.gasp": &"mood.shock", &"act.collapse": &"mood.grief", &"act.grieve": &"mood.grief", &"act.clutch_head": &"mood.grief", &"act.wail": &"mood.grief",
	&"act.hit_leg": &"mood.hurt", &"act.dragged": &"mood.panic", &"act.root_dragged": &"mood.panic", &"act.cling": &"mood.resolve", &"act.cut_rope": &"mood.resolve", &"act.pry": &"mood.resolve", &"act.pound": &"mood.panic", &"act.bandage": &"mood.hurt",
}
## Whoever settles down to these is past the pain that went over the face.
const SETTLED: Array[StringName] = [&"act.read", &"act.read_letter", &"act.sit_table"]

## Faces that only go with the voice, and what is left of them after it.
const _AFTER_LINE: Dictionary[StringName, StringName] = {
	&"mood.shout": &"mood.angry", &"mood.whisper": &"mood.neutral", &"mood.laugh": &"mood.happy", &"mood.panic": &"mood.fear",
}
## A blow given or taken leaves the face this long after the body is calm.
const _PASSING_SEC: float = 1.6

var actor: ScreenplayActor
var puppet: StagePuppet
## 1 looks right, -1 left.
var facing: float = 1.0

## Beside a grown figure: for the camera and the effects.
var _body_scale: float = 1.0
var _move_from: float = 0.0
var _move_to: float = 0.0
var _move_seconds: float = 0.0
var _move_time: float = 0.0
## Fast at once, then slower.
var _is_thrown: bool = false
## Walking along with the world going by, and whether it goes on so when the
## cue ends.
var _is_travelling: bool = false
var _goes_on: bool = false
var _came_on: bool = false
## Beside where it stands, and how large, the lens shows it.
var _seen_beside := Vector2.ZERO
## Of heights on the stage as they are seen.
var _seen_tall: float = 1.0
## The way the script had it turn, 0 for none: it looks there whoever speaks
## or stands near, until it goes or turns to somebody.
var _told_facing: float = 0.0
## On the way out, or about to go: it looks at nobody any more.
var _is_leaving: bool = false
## Walks out of the picture, and where the camera stays meanwhile.
var _is_walking_out: bool = false
var _left_x: float = 0.0
## Where the script's way out ends; NAN for a walk to the edge of the stage.
var _out_x: float = NAN
var _is_speaking: bool = false
## The face it goes back to when a passing one has passed.
var _kept_mood: StringName = &"mood.neutral"
var _passing_sec: float = 0.0
## Whose back it is on, or getting on or off, and how far it is up there.
var _bearer: StageActor
var _up: float = 0.0
var _is_getting_off: bool = false
## Where it stood or will stand on its own feet.
var _beside_x: float = 0.0
## What it is doing, until it is struck.
var _cue: ScreenplayCue


func _init(cast_actor: ScreenplayActor, clock: Callable) -> void:
	actor = cast_actor
	_body_scale = StagePuppet.get_own_scale(cast_actor)
	puppet = StagePuppet.make(cast_actor, clock, _body_scale)
	if BeastCasting.fits(cast_actor):
		_body_scale *= BeastCasting.get_stature(cast_actor)
	else:
		var body := SideCasting.get_body(cast_actor)
		_body_scale *= body.stature * body.figure_scale
	add_child(puppet)


## Stands at `x`, looking to `direction` (1 right, -1 left).
func place(x: float, direction: float) -> void:
	position.x = x
	_move_from = x
	_move_to = x
	_move_seconds = 0.0
	_is_travelling = false
	puppet.arrive(x)
	face(direction)


func face(direction: float) -> void:
	_told_facing = 0.0
	facing = 1.0 if direction >= 0.0 else -1.0
	puppet.facing = facing


func face_toward(x: float) -> void:
	if absf(x - position.x) > 1.0 and not puppet.is_at_table():
		face(x - position.x)


## Looks at what goes on at `x`, unless the script had it turn elsewhere or
## it is leaving.
func glance_toward(x: float) -> void:
	if _told_facing == 0.0 and not _is_leaving:
		face_toward(x)


## Turns as the script says; whoever is on the way does so on arriving.
func turn_to(direction: float) -> void:
	if puppet.is_at_table():
		return
	if not is_moving():
		face(direction)
	_told_facing = direction


## The action that would turn it the way it is turned now.
func get_turn() -> StringName:
	match puppet.get_turn():
		StagePuppet.Turn.TO_US:
			return &"act.face_us"
		StagePuppet.Turn.AWAY:
			return &"act.turn_back"
	return StageActions.SIDES.find_key(facing)


## Starts the action of a cue; `target` may be null.
func perform(cue: ScreenplayCue, target: StageActor) -> void:
	if StageActions.SIDES.has(cue.id):
		_turn_aside(cue)
		return
	_cue = cue
	_is_leaving = cue.is_last or StageActions.is_leaving(cue.id)
	if cue.id != &"act.vanish":
		# Whoever fades at the end of the way out still has the camera behind.
		_is_walking_out = _is_out(cue)
		_left_x = _get_left_x(cue)
		_out_x = cue.to_x if StageActions.get_move(cue.id) == StageActions.Move.EXIT else NAN
	var distance := -1.0
	if target != null and target != self and target.get_bearer() != self:
		face_toward(target.position.x)
		distance = absf(target.position.x - cue.to_x)
	if cue.id == &"act.carry_back":
		# With the back to them.
		face(position.x - target.position.x if target != null and cue.move_seconds <= 0.0 else facing)
	if cue.id == &"act.climb_out":
		place(cue.from_x, -1.0)
	if cue.move_seconds > 0.0:
		_start_move(cue)
		if cue.id == &"act.carry_back" and target != null:
			_told_facing = cue.to_x - target.position.x
	elif cue.to_x != cue.from_x and StageActions.get_move(cue.id) == StageActions.Move.THROWN:
		face(cue.from_x - cue.to_x)
		glide(cue.to_x, THROWN_SEC / puppet.move_speed)
		_is_thrown = true
	elif cue.to_x != cue.from_x and StageActions.get_move(cue.id) == StageActions.Move.DRAGGED:
		face(cue.from_x - cue.to_x)
		glide(cue.to_x, DRAG_SEC / puppet.move_speed)
	elif cue.climbed_id != &"":
		face_toward(cue.climbed_x)
	elif not is_nan(cue.deed_x) and cue.id != &"act.set_down":
		face_toward(cue.deed_x)
	elif absf(cue.to_x - cue.from_x) > 0.5:
		glide(cue.to_x, cue.seconds)
	if cue.seat_way != 0.0:
		if not is_moving() or absf(cue.to_x - cue.from_x) < BACK_STEP:
			face(cue.seat_way)
		_told_facing = cue.seat_way
	elif cue.id == &"act.rise":
		_told_facing = 0.0
	puppet.perform(cue, distance)
	if cue.id == &"act.appear" or StageActions.get_move(cue.id) == StageActions.Move.ENTER:
		puppet.set_gone(0.0)
	match cue.id:
		&"act.appear":
			modulate.a = 0.0
			puppet.fades.start(self, ^"modulate:a", 1.0, FADE_SEC)
		&"act.vanish":
			puppet.fades.start(self, ^"modulate:a", 0.0, FADE_SEC)
		&"act.petrify", &"act.thaw":
			puppet.set_stone(cue.id == &"act.petrify")
	puppet.set_crying(cue.id == &"act.cry" or cue.id == &"act.plead")
	if cue.mood_id != &"mood.neutral":
		set_mood(cue.mood_id)
	elif ACTION_MOODS.has(cue.id):
		var mood_id := ACTION_MOODS[cue.id]
		if mood_id == &"mood.hurt" or cue.id == &"act.skill" or StageActions.ACTIONS[cue.id].has(StageActions.STRIKES):
			_show_passing(mood_id)
		else:
			set_mood(mood_id)
	elif SETTLED.has(cue.id) and _passing_sec > 0.0:
		set_mood(_kept_mood)


# Goes on with what it does, a book or a seat, looking the other way.
func _turn_aside(cue: ScreenplayCue) -> void:
	turn_to(StageActions.SIDES[cue.id])
	if puppet.get_turn() != StagePuppet.Turn.ASIDE:
		_cue = cue
		puppet.perform(cue, -1.0)
	if cue.mood_id != &"mood.neutral":
		set_mood(cue.mood_id)


## A walk that goes on in the next cue is as far as that one is old, so no
## step is lost between them. `age` in seconds, as the next step begins.
func keep_pace(age: float) -> void:
	_move_time = age


## Gets on the back of `bearer`, or has been there all along.
func get_on(bearer: StageActor, is_there: bool = false) -> void:
	_move_seconds = 0.0
	_bearer = bearer
	_is_getting_off = false
	_beside_x = position.x
	_up = 1.0 if is_there else 0.0
	bearer.puppet.set_bearing(true)


## Down from there, to stand at `x`.
func get_off(x: float) -> void:
	if _bearer == null:
		return
	_beside_x = x
	_is_getting_off = true
	_bearer.puppet.set_bearing(false)


## Whose back it is on; null for nobody's.
func get_bearer() -> StageActor:
	return _bearer


# Goes along on the back, before its puppet steps.
func _ride(delta: float) -> void:
	const UP_SEC: float = 0.5
	_up = move_toward(_up, 0.0 if _is_getting_off else 1.0, delta * puppet.move_speed / UP_SEC)
	var share := smoothstep(0.0, 1.0, _up)
	position.x = lerpf(_beside_x, _bearer.position.x, share)
	facing = _bearer.facing
	puppet.facing = facing
	puppet.ride(_bearer.puppet, share)
	if _up <= 0.0 and _is_getting_off:
		_bearer = null
		_move_seconds = 0.0


## Does its part of an action that `other` does with it.
func answer(cue: ScreenplayCue, other: StageActor) -> void:
	if is_moving():
		return
	face_toward(other.position.x)
	puppet.answer(cue.id)


## Both have their hands in the middle between them, as high as suits both.
func join_hands(cue: ScreenplayCue, other: StageActor) -> void:
	var own := get_scale_factor()
	var others := other.get_scale_factor()
	var apart := absf(other.position.x - cue.to_x)
	# Nearer to where the shorter one has them.
	var height := SideDeedClips.MET.y * SidePuppet.UNIT * lerpf(minf(own, others), maxf(own, others), 0.3)
	puppet.meet_at(Vector2(apart * own / (own + others), height))
	other.puppet.meet_at(Vector2(apart * others / (own + others), height))


## Ends what an action left running (a gathering without its strike).
func settle(cue: ScreenplayCue) -> void:
	if cue.id == &"act.gather":
		puppet.settle()


## Between the blows of a fight an actor stands on guard.
func set_fighting(is_on: bool) -> void:
	puppet.set_fighting(is_on)


## Breaks off the move of `cue` for the guard, unless something else came in
## between.
func take_guard(cue: ScreenplayCue) -> void:
	if _cue == cue:
		puppet.settle()


## Lets a gathered skill go.
func release() -> void:
	puppet.release()


func take_hit() -> void:
	_cue = null
	puppet.take_hit()


## A blow caught on the guard.
func take_blocked_hit() -> void:
	_cue = null
	puppet.take_blocked_hit()


func start_line(mood_id: StringName) -> void:
	_is_speaking = true
	set_mood(mood_id)
	puppet.set_speaking(true)
	puppet.set_crying(false)
	if mood_id == &"mood.shout" and puppet.is_calm():
		puppet.perform(_make_gesture(&"act.point"), -1.0)


func end_line() -> void:
	_is_speaking = false
	set_mouth(0)
	puppet.set_speaking(false)
	if _AFTER_LINE.has(_kept_mood) and _passing_sec <= 0.0:
		set_mood(_AFTER_LINE[_kept_mood])


func is_speaking() -> bool:
	return _is_speaking


## The face from now on.
func set_mood(mood_id: StringName) -> void:
	_kept_mood = mood_id
	_passing_sec = 0.0
	puppet.set_mood(mood_id)


## A blow has landed; the face it had comes back after it.
func show_hurt() -> void:
	_show_passing(&"mood.hurt")


## Looks as `other` did, who was this one until now.
func take_face(other: StageActor) -> void:
	set_mood(other._kept_mood)
	if other.is_speaking():
		_is_speaking = true
		puppet.set_speaking(true)


## A change of face alone, looking at `target` when it is free to.
func make_face(mood_id: StringName, target: StageActor) -> void:
	if target != null and target != self and not is_moving() and not is_acting() and not is_down():
		face_toward(target.position.x)
	puppet.set_crying(false)
	set_mood(mood_id)


func _show_passing(mood_id: StringName) -> void:
	_passing_sec = _PASSING_SEC
	puppet.set_mood(mood_id)


func _let_face_pass(delta: float) -> void:
	if _passing_sec <= 0.0 or is_moving() or not puppet.is_calm():
		return
	_passing_sec -= delta
	if _passing_sec <= 0.0:
		set_mood(_kept_mood)


## 0 shut to SideFace.MOUTH_LEVELS wide open.
func set_mouth(level: int) -> void:
	puppet.set_mouth(level)


func get_coat_color() -> Color:
	return puppet.get_coat_color()


func get_scale_factor() -> float:
	return _body_scale


## The same for the camera: nose to nose with a cat is too close.
func get_frame_scale() -> float:
	const LEAST: float = 0.85
	return maxf(_body_scale, LEAST) if BeastCasting.fits(actor) else _body_scale


## Where it is going, or stands: what the camera frames. It does not go along
## with whoever walks out.
func get_mark_x() -> float:
	if _bearer != null and _bearer.is_walking_out():
		return _bearer.get_mark_x()
	if _is_walking_out:
		return _left_x
	return _move_to if _move_time < _move_seconds else position.x


## On a long walk, on which the camera comes along.
func is_travelling() -> bool:
	return _is_travelling and is_moving()


func is_walking_out() -> bool:
	return _is_walking_out


## Its way out ends beyond a picture `half` wide on each side of `middle`,
## however far the camera sees.
func walk_past(middle: float, half: float) -> void:
	const BODY: float = 24.0
	if is_nan(_out_x):
		return
	var way := signf(_move_to - _move_from)
	var room := half + BODY * _body_scale + puppet.get_extra_length()
	_move_to = _move_from + way * maxf((_out_x - _move_from) * way, (middle - _move_from) * way + room)


# Out of the picture, or to the very edge of the stage and gone there.
static func _is_out(cue: ScreenplayCue) -> bool:
	const EDGE: float = 90.0
	var move := StageActions.get_move(cue.id)
	return move == StageActions.Move.EXIT or (cue.is_last and move == StageActions.Move.GO and absf(cue.to_x - cue.origin_x) > EDGE)


# Where it sets off, but no nearer to the side it leaves by than this: the
# picture would have to follow it there.
static func _get_left_x(cue: ScreenplayCue) -> float:
	const NEAR_SIDE: float = 40.0
	var way := signf(cue.to_x - cue.from_x)
	return cue.origin_x + way * minf((cue.from_x - cue.origin_x) * way, NEAR_SIDE)


## Shows it as `lens` sees it, `aside` of the stage's line.
func show_in(lens: StageLens, aside: float) -> void:
	var seen := lens.place_figure(position.x, aside)
	_seen_beside = seen.origin - position
	_seen_tall = seen.get_scale().y * lens.upright
	puppet.position = _seen_beside
	puppet.scale = seen.get_scale()
	puppet.view_aim = lens.get_aim(facing)
	puppet.taper = lens.taper
	puppet.pitch = lens.pitch


## Its chest in the picture; `get_chest` is where it is on the stage.
func get_seen_chest() -> Vector2:
	return position + _seen_beside + Vector2(0.0, puppet.get_chest_y() * _seen_tall)


func is_moving() -> bool:
	return _move_time < _move_seconds


## Lies on the ground.
func is_acting() -> bool:
	return puppet.is_acting()


func is_down() -> bool:
	return puppet.is_down()


## Seconds between two footfalls now; 0 without any.
func get_step_sec() -> float:
	return puppet.get_step_sec() if is_moving() else 0.0


## The head's height now (up is negative), lower when kneeling or down.
func get_head_y() -> float:
	return puppet.get_head_y()


func get_chest() -> Vector2:
	return position + Vector2(0.0, puppet.get_chest_y())


func get_launch() -> Vector2:
	return position + puppet.get_launch()


## Where force leaves an open hand.
func get_palm() -> Vector2:
	return position + puppet.get_palm()


func get_swing() -> BladeSwing:
	var swing := puppet.get_swing()
	if swing != null:
		swing.move(position)
	return swing


## Steps movement and the puppet by `delta` seconds.
func advance(delta: float) -> void:
	if _move_time < _move_seconds:
		_move_time += delta
		var part := clampf(_move_time / _move_seconds, 0.0, 1.0)
		var way := 1.0 - pow(1.0 - part, 1.7) if _is_thrown else puppet.ease_move(part, _move_seconds)
		if _is_travelling:
			way = StageActions.ease_travel(part, _move_seconds, not _came_on, not _goes_on)
		position.x = lerpf(_move_from, _move_to, way)
		if _move_time >= _move_seconds and not (_is_travelling and _goes_on):
			puppet.stop_moving()
			if _told_facing != 0.0:
				var told := _told_facing
				face(told)
				_told_facing = told
	if _bearer != null:
		_ride(delta)
	_let_face_pass(delta)
	puppet.fades.advance(delta)
	puppet.advance(delta, position.x)
	position.x += puppet.take_way()


func _start_move(cue: ScreenplayCue) -> void:
	_move_from = cue.from_x
	_move_to = cue.to_x
	_move_seconds = cue.move_seconds
	_is_thrown = false
	_is_travelling = StageActions.get_move(cue.id) == StageActions.Move.TRAVEL
	_goes_on = cue.goes_on
	_came_on = cue.came_on
	_move_time = 0.0
	position.x = cue.from_x
	if not _came_on:
		puppet.arrive(cue.from_x)
	face(_move_to - _move_from)
	puppet.start_moving(cue)


## Slides to `to_x` over `seconds` without walking.
func glide(to_x: float, seconds: float) -> void:
	_move_from = position.x
	_move_to = to_x
	_move_seconds = maxf(seconds, 0.05)
	_is_thrown = false
	_is_travelling = false
	_move_time = 0.0


static func _make_gesture(action_id: StringName) -> ScreenplayCue:
	var cue := ScreenplayCue.new()
	cue.kind = ScreenplayCue.ACT
	cue.id = action_id
	return cue
