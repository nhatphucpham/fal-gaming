class_name BeastPuppet
extends StagePuppet
## An animal as a stage character, or a rider with their horse: BeastCasting
## says which clip or gait an action is and who of the two does it. Like
## SidePuppet it repaints on the stage's shared steps and moves on screen
## only when it repaints; unlike it, on every step also while calm, for its
## breath and tail to stay smooth in films.

## Where a rider's chest is above the ground, in rig units.
const RIDER_CHEST: float = 108.0
const FALLS: Array[StringName] = [&"act.fall", &"act.faint", &"act.die"]

var figure: CreatureFigure

var _actor: ScreenplayActor
var _redraws: StageRedraws
var _clock: Callable
var _x: float = 0.0
var _painted_x: float = 0.0
## What the animal goes back to when a clip ends.
var _rest_id: StringName = CreatureMoves.STAND
## What to do on arrival, and for whom.
var _pending_id: StringName = &""
var _pending_reach: float = 1.0
var _is_pending_animals: bool = false
## Stage units to the right that a clip has carried it and its actor does
## not know of yet.
var _own_way: float = 0.0
var _speech: float = 0.0
var _is_dirty: bool = true
var _head_y: float


func _init(actor: ScreenplayActor, clock: Callable, own_scale: float) -> void:
	_actor = actor
	body_scale = own_scale
	_clock = clock
	_redraws = StageRedraws.new(clock)
	figure = CreatureFigure.new(CreatureRig.make(BeastCasting.get_animal_id(actor)))
	if actor.is_mounted():
		figure.rider = BeastRider.new(SideCasting.make_look(actor))
		figure.rider.follow(figure.motion)
		# Into the saddle, before anyone asks how high the head is.
		figure.rider.step(SideMotion.STEP_SEC)
	add_child(figure)
	_head_y = _get_low_head_y()


func perform(cue: ScreenplayCue, _distance: float) -> void:
	_pending_id = &""
	if FALLS.has(cue.id):
		set_stone(false)
	elif _is_helpless() and cue.id != &"act.rise":
		return
	if figure.rider != null:
		figure.rider.set_slumped(FALLS.has(cue.id))
	if cue.id == &"act.hit":
		take_hit()
		return
	var is_animals := BeastCasting.is_animals(cue.id, _actor)
	var clip_id := BeastCasting.find_clip(cue.id, _actor) if is_animals else _find_rider_clip(cue.id)
	if clip_id == &"":
		return
	# As far as the timeline has planned it to leap.
	var reach := BeastCasting.get_reach(cue.id, _actor, absf(cue.rest_x - cue.to_x)) if is_animals else 1.0
	if _is_going() and not CreatureMoves.LASTING.has(clip_id):
		_pending_id = clip_id
		_pending_reach = reach
		_is_pending_animals = is_animals
	else:
		_start(clip_id, reach, is_animals)


## Shows the very horse that `horse` showed, with its breath and its tail, and
## whoever `person` showed beside it.
func take_pair(horse: StagePuppet, person: StagePuppet) -> void:
	var rider := figure.rider
	_take_figure(horse as BeastPuppet)
	rider.take_motion((person as SidePuppet).figure.motion, person.body_scale / horse.body_scale)
	rider.motion.seat.forget()
	rider.motion.seat.share = 0.0
	figure.rider = rider
	rider.follow(figure.motion)
	rider.motion.forget_travel(rider.motion.travel)


## The horse of a pair, now that its rider stands beside it.
func take_horse(pair: StagePuppet) -> void:
	_take_figure(pair as BeastPuppet)
	figure.rider = null
	set_saddled(true)


func get_rider_motion() -> SideMotion:
	return figure.rider.motion


func set_saddled(is_on: bool) -> void:
	figure.is_saddled = is_on
	_is_dirty = true


func _take_figure(other: BeastPuppet) -> void:
	remove_child(figure)
	figure.queue_free()
	figure = other.figure
	other.remove_child(figure)
	# Whoever let go of it may still be asked something.
	other.figure = CreatureFigure.new(CreatureRig.make(BeastCasting.get_animal_id(other._actor)))
	other.add_child(other.figure)
	add_child(figure)
	_painted_x = other._painted_x
	_is_dirty = true


func start_moving(cue: ScreenplayCue) -> void:
	if figure.motion.is_frozen:
		return
	_rest_id = CreatureMoves.STAND
	_take_way()
	figure.motion.go(BeastCasting.get_gait(cue, _actor))
	if figure.rider != null:
		figure.rider.set_slumped(false)
		figure.rider.rest()


func stop_moving() -> void:
	if not _is_going():
		return
	_play(_rest_id)
	if _pending_id != &"":
		_start(_pending_id, _pending_reach, _is_pending_animals)
	_pending_id = &""


func ease_move(part: float, seconds: float) -> float:
	return ease_ramps(part, seconds)


func take_way() -> float:
	var way := _own_way
	_own_way = 0.0
	# The actor steps there now: the picture may not notice.
	figure.position.x -= way
	return way


func arrive(x: float) -> void:
	_x = x
	_own_way = 0.0
	figure.motion.forget_travel(figure.motion.travel)
	if figure.rider != null:
		figure.rider.forget_travel(figure.motion.travel)
	_is_dirty = true


func settle() -> void:
	if not _is_helpless() and figure.rider != null:
		figure.rider.rest()


func release() -> void:
	if not _is_helpless() and figure.rider != null:
		figure.rider.motion.play(&"clip.release")


func take_hit() -> void:
	if _is_helpless() or _is_going():
		return
	_play(CreatureMoves.HIT)
	if figure.rider != null:
		figure.rider.motion.play(&"clip.hit")


func take_blocked_hit() -> void:
	if figure.rider != null and not _is_helpless() and not _is_going():
		figure.rider.motion.play(&"clip.stagger")


func is_calm() -> bool:
	return not is_acting() and not _is_helpless() and figure.motion.clip_id == CreatureMoves.STAND


func is_acting() -> bool:
	return figure.motion.is_acting() or (figure.rider != null and figure.rider.motion.is_acting())


func is_down() -> bool:
	return figure.motion.clip_id == CreatureMoves.FALL


func get_step_sec() -> float:
	return 0.0 if figure.motion.gait_id == CreatureMoves.FLY else figure.motion.get_step_sec()


func set_mood(mood_id: StringName) -> void:
	if figure.rider != null:
		figure.rider.face.mood_id = mood_id
		_is_dirty = true


func set_mouth(level: int) -> void:
	if figure.rider == null:
		_speech = level * 0.3
	elif figure.rider.face.mouth != level:
		figure.rider.face.mouth = level
		_is_dirty = true


func set_speaking(is_speaking: bool) -> void:
	if figure.rider != null:
		figure.rider.face.is_speaking = is_speaking
		_is_dirty = true


func set_crying(is_crying: bool) -> void:
	if figure.rider != null:
		figure.rider.face.is_crying = is_crying


func set_stone(is_stone: bool) -> void:
	figure.motion.is_frozen = is_stone
	if figure.rider != null:
		figure.rider.motion.is_frozen = is_stone
	turn_to_stone(figure, is_stone)


func set_gone(part: float) -> void:
	dissolve(figure, part, -_get_crown_y() / (BeastCasting.UNIT * body_scale))


func set_flush(part: float) -> void:
	if figure.rider != null and figure.rider.face.flush != part:
		figure.rider.face.flush = part
		_is_dirty = true


func set_dread(part: float) -> void:
	if figure.rider != null and figure.rider.face.dread != part:
		figure.rider.face.dread = part
		_is_dirty = true


## A rider's: animals keep their own.
func set_eyes(eyes_id: StringName) -> void:
	if figure.rider != null:
		figure.rider.face.eyes_id = eyes_id
		_is_dirty = true


func set_marks(marks: Array[SideMark]) -> void:
	if figure.rider != null:
		figure.rider.look.marks = []
		figure.rider.face.marks = marks
		_is_dirty = true


func get_tones() -> PackedColorArray:
	if figure.rider == null:
		return super()
	var colors := figure.rider.look.palette.colors
	return PackedColorArray([colors[SidePalette.SKIN], colors[SidePalette.SKIN_DARK], colors[SidePalette.HAIR], colors[SidePalette.IRIS]])


func get_crown() -> Vector2:
	if figure.rider != null:
		return _get_place(figure.rider.get_crown())
	return Vector2(get_head_x() * facing, _get_crown_y())


func get_eyes() -> Vector2:
	if figure.rider != null:
		return figure.transform * figure.see(figure.rider.get_eyes())
	return super()


func get_coat_color() -> Color:
	return figure.rider.look.palette.colors[SidePalette.COAT] if figure.rider != null else figure.motion.rig.get_color()


## Still while it goes, or the camera would nod with every step.
func get_head_y() -> float:
	return _get_low_head_y() if figure.motion.is_low() else _head_y


func get_chest_y() -> float:
	if figure.rider != null:
		return -RIDER_CHEST * BeastCasting.UNIT * body_scale
	return _head_y * 0.8


func get_extra_length() -> float:
	return maxf(BeastCasting.get_length_ahead(_actor) - BeastCasting.PERSON_AHEAD, 0.0)


func get_head_x() -> float:
	const FACE_SHARE: float = 0.8
	return BeastCasting.get_length_ahead(_actor) * FACE_SHARE if figure.rider == null else 0.0


func get_launch() -> Vector2:
	if figure.rider != null:
		return _get_place(figure.rider.get_launch())
	return Vector2(BeastCasting.get_length_ahead(_actor) * facing, _head_y)


func get_palm() -> Vector2:
	return _get_place(figure.rider.get_palm()) if figure.rider != null else get_launch()


func get_swing() -> BladeSwing:
	return figure.rider.get_swing(figure.transform) if figure.rider != null else null


func advance(delta: float, x: float) -> void:
	var motion := figure.motion
	var here := x + _own_way
	motion.travel += (here - _x) * facing / (BeastCasting.UNIT * body_scale)
	_x = here
	motion.speech = move_toward(motion.speech, _speech, delta * 8.0)
	var played := delta if _is_going() else delta * move_speed
	motion.step(played)
	if motion.has_ended() and not motion.is_low():
		_play(_rest_id)
	if figure.rider != null:
		figure.rider.follow(motion)
		figure.rider.step(played)
	_refresh_when_due()
	if motion.is_frozen:
		_painted_x = here
	# Stays where it was painted until it is painted again.
	figure.position.x = _painted_x - x


func _start(clip_id: StringName, reach: float, is_animals: bool) -> void:
	if not is_animals:
		figure.rider.play(clip_id)
		return
	_rest_id = clip_id if clip_id == CreatureMoves.GRAZE else CreatureMoves.STAND
	_play(clip_id)
	figure.motion.reach = reach


func _play(clip_id: StringName) -> void:
	_take_way()
	figure.motion.play(clip_id)
	_is_dirty = true


# What a leap has carried it is the actor's way now.
func _take_way() -> void:
	var way := figure.motion.take_way() * BeastCasting.UNIT * body_scale * facing
	_own_way += way
	_x += way


# Where a point is on the stage. From above, a height on the stage is seen
# shorter: this is the one that is seen where the point is.
func _get_place(point: Vector2) -> Vector2:
	var seen := figure.transform * figure.see(point)
	return Vector2(seen.x, seen.y / cos(deg_to_rad(pitch)))


func _find_rider_clip(action_id: StringName) -> StringName:
	if action_id == &"act.skill":
		return &"clip.gather"
	return SideCasting.find_move(action_id, _actor).clip_id if SideMoves.has_move(action_id) else &""


func _get_low_head_y() -> float:
	figure.motion.solve()
	var high := figure.rider.get_head_y() if figure.rider != null else figure.motion.rig.get_head().y
	return high * BeastCasting.UNIT * body_scale


func _get_crown_y() -> float:
	const ABOVE_FACE: float = 12.0
	return get_head_y() - ABOVE_FACE * BeastCasting.UNIT * body_scale


func _is_going() -> bool:
	return figure.motion.gait_id != &""


func _is_helpless() -> bool:
	return is_down() or figure.motion.is_frozen


func _refresh_when_due() -> void:
	if not _redraws.is_idle_due():
		return
	var motion := figure.motion
	if motion.is_frozen and not _is_dirty:
		return
	_is_dirty = false
	if figure.rider != null:
		figure.rider.face.is_blinking = _redraws.get_blink() == 1
		figure.rider.face.time = _clock.call()
	figure.scale = Vector2(facing, 1.0) * BeastCasting.UNIT * body_scale
	_painted_x = _x
	figure.refresh()


func _turn_in_view() -> void:
	figure.pitch = pitch
	figure.refresh()


func _lay_taper(part: float) -> void:
	set_figure_taper(figure, part, 100.0)
