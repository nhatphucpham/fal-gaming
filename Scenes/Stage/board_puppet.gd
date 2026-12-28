class_name BoardPuppet
extends StagePuppet
## The board's UnitFigure and PoseAnimator in a StageLook, as a stage
## character: every race, class, hat and size. Gestures are StageClips.

const HEAD_Y: float = -47.0
const CHEST_Y: float = -34.0
const DOWN_LOW: float = 36.0
const KNEELING_LOW: float = 12.0
const WALK_PLAYBACK: float = 0.55
const STEP_SEC: float = 0.26
const SHADOW := Color(0.05, 0.05, 0.1, 0.28)
## Actions played as another one.
const STAND_INS: Dictionary[StringName, StringName] = {
	&"act.roll": &"act.jump", &"act.shy": &"act.nod", &"act.wave": &"act.cheer", &"act.clap": &"act.cheer", &"act.hop": &"act.jump",
	&"act.spin": &"act.jump", &"act.sulk": &"act.rage", &"act.trip": &"act.stagger", &"act.hide": &"act.cry", &"act.draw": &"act.think",
	&"act.pinwheel": &"act.nod",
	&"act.read": &"act.think", &"act.write": &"act.think",
	&"act.fan": &"act.nod", &"act.drink": &"act.nod", &"act.recite": &"act.think",
	&"act.hungry": &"act.tremble", &"act.cough": &"act.tremble", &"act.shiver": &"act.tremble",
	&"act.beg": &"act.bow", &"act.eat": &"act.nod", &"act.huddle": &"act.kneel", &"act.plead": &"act.kneel", &"act.faint": &"act.fall", &"act.thank": &"act.bow",
	&"act.sit": &"act.kneel", &"act.tell": &"act.nod", &"act.chew": &"act.nod", &"act.thread": &"act.think",
	&"act.back_ache": &"act.tremble", &"act.call": &"act.cheer", &"act.pray": &"act.bow", &"act.stroke_beard": &"act.think",
	&"act.scold": &"act.point", &"act.sweep": &"act.nod",
	&"act.hit_face": &"act.hit", &"act.hit_belly": &"act.hit", &"act.hit_back": &"act.hit", &"act.knocked_back": &"act.hit", &"act.wounded": &"act.tremble",
	&"act.shock": &"act.tremble", &"act.gasp": &"act.tremble", &"act.collapse": &"act.cry", &"act.grieve": &"act.cry", &"act.clutch_head": &"act.tremble", &"act.wail": &"act.cry",
}

var look: StageLook
var animator: PoseAnimator

var _figure := UnitFigure.new()
var _clock: Callable
var _class_id: StringName
var _is_seated: bool = false
var _is_moving: bool = false
## Seconds until each blow starts.
var _strikes: Array[float] = []


func _init(actor: ScreenplayActor, clock: Callable, own_scale: float) -> void:
	_clock = clock
	body_scale = own_scale
	look = StageLook.new(actor)
	_class_id = actor.class_id
	_is_seated = actor.class_id == &"class.cavalry"
	_figure.unit = look.unit
	_figure.facing = UnitPainter.FACING_DOWN
	animator = PoseAnimator.new(_figure)
	animator.redraws = StageRedraws.new(clock)
	# Moved on by advance(), with the stage's clock.
	animator.process_mode = Node.PROCESS_MODE_DISABLED
	animator.set_class(look.unit.class_id)
	animator.set_view(RigSolver.VIEW_FRONT)
	_figure.animator = animator
	add_child(_figure)
	add_child(animator)


func _exit_tree() -> void:
	look.release()


func perform(cue: ScreenplayCue, _distance: float) -> void:
	var action_id: StringName = STAND_INS.get(cue.id, cue.id)
	match action_id:
		&"act.attack", &"act.combo", &"act.critical", &"act.shoot":
			for impact: float in cue.impacts:
				_strikes.append(impact - StageActions.get_impact_sec(_class_id))
		&"act.skill":
			animator.wind_up(StageSkills.get_look(cue.skill_id).cast_sec)
		&"act.gather":
			animator.wind_up(cue.seconds + 1.0)
		&"act.block":
			take_blocked_hit()
		&"act.hit":
			take_hit()
		&"act.fall":
			animator.rest_pose = null
			animator.die()
		&"act.cheer":
			animator.cheer()
		&"act.turn_back":
			_turn(true)
		&"act.turn_front", &"act.face_us":
			_turn(false)
	if StageClips.has_clip(action_id):
		_gesture(action_id)


func start_moving(cue: ScreenplayCue) -> void:
	_stand_up()
	_is_moving = true
	animator.playback_speed = 1.0 if cue.is_running else WALK_PLAYBACK
	animator.walk(cue.move_seconds * animator.playback_speed, false)


func stop_moving() -> void:
	_is_moving = false
	animator.playback_speed = 1.0


func settle() -> void:
	animator.cancel_wind_up()


func release() -> void:
	animator.release()


func take_hit() -> void:
	animator.rest_pose = null
	animator.is_in_combat = true
	animator.hit()


func take_blocked_hit() -> void:
	animator.is_in_combat = true
	animator.play_keys(StageClips.get_keys(&"act.stagger", animator.get_stance(), _is_seated))


func is_calm() -> bool:
	return not animator.is_animating()


func is_acting() -> bool:
	return animator.is_animating()


func is_down() -> bool:
	return animator.is_dead


func get_step_sec() -> float:
	return STEP_SEC / animator.playback_speed if _is_moving and animator.is_animating() else 0.0


func set_mood(mood_id: StringName) -> void:
	look.face.mood_id = mood_id
	_figure.queue_redraw()


func set_mouth(level: int) -> void:
	if look.face.mouth != level:
		look.face.mouth = level
		_figure.queue_redraw()


func set_crying(is_crying: bool) -> void:
	look.face.is_crying = is_crying


func set_stone(is_stone: bool) -> void:
	animator.set_frozen(is_stone)
	super(is_stone)


func get_coat_color() -> Color:
	return look.get_coat_color()


func get_head_y() -> float:
	var low := 0.0
	if animator.is_dead:
		low = DOWN_LOW
	elif animator.rest_pose != null:
		low = KNEELING_LOW
	return (HEAD_Y + low) * body_scale


func get_chest_y() -> float:
	return CHEST_Y * body_scale


func advance(delta: float, _x: float) -> void:
	if animator.is_processing():
		animator.step(delta)
	for index: int in range(_strikes.size() - 1, -1, -1):
		_strikes[index] -= delta
		if _strikes[index] <= 0.0:
			_strikes.remove_at(index)
			animator.rest_pose = null
			animator.attack(PI / 2.0)
	if look.face.is_crying:
		look.face.tear_phase = fposmod(_clock.call() * 0.8, 1.0)
	_figure.flip = facing
	_figure.aim_direction = Vector2(facing, 0.0)
	_figure.scale = Vector2(facing, 1.0) * body_scale
	_figure.position = _figure.get_push() * body_scale


func _draw() -> void:
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.24))
	draw_circle(Vector2.ZERO, (24.0 if _is_seated else 14.0) * body_scale, SHADOW, true, -1.0, true)


func _gesture(action_id: StringName) -> void:
	if action_id == &"act.rise":
		_stand_up()
	animator.is_in_combat = false
	var is_kneeling := animator.rest_pose != null
	var base := animator.get_stance()
	if action_id != &"act.rise":
		animator.rest_pose = StageClips.get_rest(action_id, base, _is_seated) if not is_kneeling else animator.rest_pose
	animator.play_keys(StageClips.get_keys(action_id, base, _is_seated))


func _stand_up() -> void:
	animator.rest_pose = null
	if animator.is_dead:
		animator.revive()


func _turn(is_away: bool) -> void:
	_figure.facing = UnitPainter.FACING_UP if is_away else UnitPainter.FACING_DOWN
	animator.set_view(RigSolver.VIEW_BACK if is_away else RigSolver.VIEW_FRONT)
