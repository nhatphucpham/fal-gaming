class_name StageActor
extends Node2D
## A character on the stage: the board's UnitFigure and PoseAnimator in a
## StageLook, moved by the cues of a StageTimeline. It walks, gestures,
## fights, falls, turns, and speaks with a moving mouth. Its origin is
## between its feet, in stage units.
## [codeblock]
## var actor := StageActor.new(screenplay.cast["Liễu Mi"], clock)
## actor.perform(cue, target_actor)
## [/codeblock]

const HEAD_Y: float = -47.0
const CHEST_Y: float = -34.0
const BIG_SCALE: float = 1.24
const SMALL_SCALE: float = 0.8
const WALK_PLAYBACK: float = 0.55
const COMBO_STEP: float = StageActions.COMBO_STEP_SEC
const FADE_SEC: float = 0.6
const STONE_TINT := Color(0.62, 0.66, 0.72)
const SHADOW := Color(0.05, 0.05, 0.1, 0.28)

var actor: ScreenplayActor
var look: StageLook
var animator: PoseAnimator
## 1 looks right, -1 left.
var facing: float = 1.0

var _figure := UnitFigure.new()
var _clock: Callable
var _is_seated: bool = false
var _body_scale: float = 1.0
var _move_from: float = 0.0
var _move_to: float = 0.0
var _move_seconds: float = 0.0
var _move_time: float = 0.0
var _is_turned_away: bool = false
var _combo_at: Array[float] = []
var _is_speaking: bool = false


func _init(cast_actor: ScreenplayActor, clock: Callable) -> void:
	actor = cast_actor
	_clock = clock
	look = StageLook.new(cast_actor)
	_body_scale = BIG_SCALE if cast_actor.is_big else (SMALL_SCALE if cast_actor.is_small else 1.0)
	_is_seated = cast_actor.class_id == &"class.cavalry"
	_figure.unit = look.unit
	_figure.facing = UnitPainter.FACING_DOWN
	animator = PoseAnimator.new(_figure)
	animator.redraws = StageRedraws.new(clock)
	animator.set_class(look.unit.class_id)
	animator.set_view(RigSolver.VIEW_FRONT)
	_figure.animator = animator
	add_child(_figure)
	add_child(animator)


func _exit_tree() -> void:
	look.release()


## Stands at `x`, looking to `direction` (1 right, -1 left).
func place(x: float, direction: float) -> void:
	position.x = x
	_move_from = x
	_move_to = x
	_move_seconds = 0.0
	face(direction)


func face(direction: float) -> void:
	facing = 1.0 if direction >= 0.0 else -1.0


func face_toward(x: float) -> void:
	if absf(x - position.x) > 1.0:
		face(x - position.x)


## Starts the action of a cue; `target` may be null.
func perform(cue: ScreenplayCue, target: StageActor) -> void:
	if target != null and target != self:
		face_toward(target.position.x)
	if cue.move_seconds > 0.0:
		_start_move(cue)
	elif absf(cue.to_x - cue.from_x) > 0.5:
		glide(cue.to_x, cue.seconds)
	match cue.id:
		&"act.attack", &"act.combo":
			for blow: int in (3 if cue.id == &"act.combo" else 1):
				_combo_at.append(cue.move_seconds + blow * COMBO_STEP)
		&"act.skill":
			animator.wind_up(StageSkills.get_look(cue.skill_id).cast_sec)
		&"act.gather":
			animator.wind_up(cue.seconds + 1.0)
		&"act.block":
			animator.is_in_combat = true
			animator.play_keys(StageClips.get_keys(&"act.stagger", animator.get_stance(), _is_seated))
		&"act.hit":
			take_hit()
		&"act.fall":
			animator.rest_pose = null
			animator.die()
		&"act.cheer":
			animator.cheer()
		&"act.appear":
			modulate.a = 0.0
			create_tween().tween_property(self, "modulate:a", 1.0, FADE_SEC)
		&"act.vanish":
			create_tween().tween_property(self, "modulate:a", 0.0, FADE_SEC)
		&"act.turn_back", &"act.turn_front":
			_turn(cue.id == &"act.turn_back")
		&"act.petrify", &"act.thaw":
			_set_stone(cue.id == &"act.petrify")
	if StageClips.has_clip(cue.id):
		_gesture(cue.id)
	look.face.is_crying = cue.id == &"act.cry"
	_show_action_mood(cue.id)


## Ends what an action left running (a gathering without its strike).
func settle(cue: ScreenplayCue) -> void:
	if cue.id == &"act.gather":
		animator.cancel_wind_up()


func take_hit() -> void:
	animator.rest_pose = null
	animator.is_in_combat = true
	animator.hit()


## A blow caught on the guard.
func take_blocked_hit() -> void:
	animator.is_in_combat = true
	animator.play_keys(StageClips.get_keys(&"act.stagger", animator.get_stance(), _is_seated))


func start_line(mood_id: StringName) -> void:
	_is_speaking = true
	look.face.mood_id = mood_id
	look.face.is_crying = false
	_figure.queue_redraw()
	if mood_id == &"mood.shout" and not animator.is_animating():
		_gesture(&"act.point")


func end_line() -> void:
	_is_speaking = false
	set_mouth(0)


func is_speaking() -> bool:
	return _is_speaking


## 0 shut to StageFace.MOUTH_LEVELS wide open.
func set_mouth(level: int) -> void:
	if look.face.mouth == level:
		return
	look.face.mouth = level
	_figure.queue_redraw()


func get_scale_factor() -> float:
	return _body_scale


## Where it is going, or stands: what the camera frames.
func get_mark_x() -> float:
	return _move_to if _move_time < _move_seconds else position.x


func is_moving() -> bool:
	return _move_time < _move_seconds


## The head's height now (up is negative), lower when kneeling or down.
func get_head_y() -> float:
	var low := 0.0
	if animator.is_dead:
		low = 36.0
	elif animator.rest_pose != null:
		low = 12.0
	return (HEAD_Y + low) * _body_scale


func get_chest() -> Vector2:
	return position + Vector2(0.0, CHEST_Y * _body_scale)


## Steps movement and the blows still to come by `delta` seconds.
func advance(delta: float) -> void:
	if _move_time < _move_seconds:
		_move_time += delta
		position.x = lerpf(_move_from, _move_to, clampf(_move_time / _move_seconds, 0.0, 1.0))
		if _move_time >= _move_seconds:
			animator.playback_speed = 1.0
	for index: int in range(_combo_at.size() - 1, -1, -1):
		_combo_at[index] -= delta
		if _combo_at[index] <= 0.0:
			_combo_at.remove_at(index)
			animator.rest_pose = null
			animator.attack(PI / 2.0)
	if look.face.is_crying:
		look.face.tear_phase = fposmod(_clock.call() * 0.8, 1.0)
	_figure.flip = facing
	_figure.aim_direction = Vector2(facing, 0.0)
	_figure.scale = Vector2(facing, 1.0) * _body_scale
	_figure.position = _figure.get_push() * _body_scale


func _draw() -> void:
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.24))
	draw_circle(Vector2.ZERO, (24.0 if _is_seated else 14.0) * _body_scale, SHADOW, true, -1.0, true)


func _start_move(cue: ScreenplayCue) -> void:
	_stand_up()
	_move_from = cue.from_x
	_move_to = cue.to_x
	_move_seconds = cue.move_seconds
	_move_time = 0.0
	position.x = cue.from_x
	face(_move_to - _move_from)
	animator.playback_speed = 1.0 if cue.is_running else WALK_PLAYBACK
	animator.walk(cue.move_seconds * animator.playback_speed, false)


## Slides to `to_x` over `seconds` without walking.
func glide(to_x: float, seconds: float) -> void:
	_move_from = position.x
	_move_to = to_x
	_move_seconds = maxf(seconds, 0.05)
	_move_time = 0.0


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
	_is_turned_away = is_away
	_figure.facing = UnitPainter.FACING_UP if is_away else UnitPainter.FACING_DOWN
	animator.set_view(RigSolver.VIEW_BACK if is_away else RigSolver.VIEW_FRONT)


func _set_stone(is_stone: bool) -> void:
	animator.set_frozen(is_stone)
	create_tween().tween_property(_figure, "modulate", STONE_TINT if is_stone else Color.WHITE, 0.4)


# Some actions bring their own face; others keep the last mood.
func _show_action_mood(action_id: StringName) -> void:
	const MOODS: Dictionary[StringName, StringName] = {
		&"act.laugh": &"mood.happy", &"act.cheer": &"mood.happy", &"act.cry": &"mood.sad", &"act.rage": &"mood.angry", &"act.attack": &"mood.angry",
		&"act.combo": &"mood.angry", &"act.skill": &"mood.angry", &"act.tremble": &"mood.fear", &"act.fall": &"mood.hurt", &"act.kneel": &"mood.hurt",
		&"act.block": &"mood.cold", &"act.bow": &"mood.cold",
	}
	if MOODS.has(action_id):
		look.face.mood_id = MOODS[action_id]
