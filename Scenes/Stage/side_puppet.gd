class_name SidePuppet
extends StagePuppet
## The side-view rig as a stage character: SideMoves clips for the script's
## actions, feet driven by the way it really goes, and rest poses in
## between. It repaints on the stage's shared steps, half as often while it
## only breathes, and moves on screen only when it repaints, so feet do not
## slide on the ground.

## Stage units to a rig unit: the rig is 100 tall, stage figures 60.
const UNIT: float = 0.6
const HEAD_Y: float = -52.0
const DOWN_LOW: float = 42.0
const KNEELING_LOW: float = 14.0
const SITTING_LOW: float = 23.0
const SEATED_LOW: float = 13.0
## Where the crown of the reference's head is, in rig units.
const CROWN_Y: float = -97.0
## Repaints on one of this many shared steps while calm.
const CALM_STEPS: int = 2
const FIGURE_SHADER: Shader = preload("res://Scenes/Stage/figure.gdshader")
const GET_UP: StringName = &"clip.get_up"

var figure: SideFigure

var _redraws: StageRedraws
var _clock: Callable
var _step: int = -1
var _x: float = 0.0
var _painted_x: float = 0.0
## The loop it returns to when a clip ends.
var _rest_id: StringName = &"clip.stand"
## What it does once it gets where it is going.
var _pending := SideMoves.Move.new()
var _reach: float = 1.0
var _is_dirty: bool = true
## On the knees or a bench until something makes the figure stand.
var _posture := SideMotion.Posture.STANDING
## Short bodies: their share of the reference's height.
var _tallness: float = 1.0


func _init(actor: ScreenplayActor, clock: Callable, own_scale: float) -> void:
	_clock = clock
	_redraws = StageRedraws.new(clock)
	figure = SideFigure.new(SideCasting.make_look(actor))
	body_scale = own_scale * figure.motion.body.figure_scale
	add_child(figure)
	var stature := figure.motion.body.stature
	_tallness = stature if stature < 1.0 else minf(1.0, figure.motion.frame.at[SideRig.CROWN].y / CROWN_Y)


func perform(cue: ScreenplayCue, distance: float) -> void:
	_pending.clip_id = &""
	if cue.id == &"act.fall":
		set_stone(false)
	elif _is_helpless() and cue.id != &"act.rise":
		return
	if cue.id == &"act.skill":
		_stand()
		_play(&"clip.gather")
		return
	if not SideMoves.has_move(cue.id):
		return
	var move := SideMoves.find(cue.id, figure.motion.weapon, figure.motion.body)
	if cue.id == &"act.rise" and (_posture == SideMotion.Posture.SEATED or _rest_id == &"clip.drink"):
		move.clip_id = GET_UP
	_posture = _get_posture(move.clip_id)
	_rest_id = _get_rest(move.clip_id)
	_reach = SideMoves.get_reach(move.clip_id, distance / (UNIT * body_scale))
	if _is_going() and cue.id != &"act.fall" and cue.id != &"act.faint":
		_pending = move
	else:
		_play(move.clip_id)


func get_far(cue: ScreenplayCue) -> float:
	if not SideMoves.has_move(cue.id):
		return 0.0
	var clip_id := SideMoves.find(cue.id, figure.motion.weapon, figure.motion.body).clip_id
	return SideMoves.FAR.get(clip_id, 0.0) * (_reach if SideMoves.LUNGES.has(clip_id) else 1.0) * UNIT * body_scale


func start_moving(cue: ScreenplayCue) -> void:
	if figure.motion.is_frozen:
		return
	_stand()
	_reach = 1.0
	figure.motion.reach = 1.0
	if cue.is_skipping:
		figure.motion.go(SideMotion.Gait.SKIP)
	else:
		figure.motion.go(SideMotion.Gait.RUN if cue.is_running else SideMotion.Gait.WALK)
	figure.motion.effort_goal = 1.0 if cue.is_sprinting else 0.0


func stop_moving() -> void:
	if _is_going():
		_play(_pending.clip_id if _pending.clip_id != &"" else _rest_id)
		_pending = SideMoves.Move.new()


# Up to speed and down again over StageActions.RAMP_SEC each.
func ease_move(part: float, seconds: float) -> float:
	var ramp := minf(StageActions.RAMP_SEC / seconds, 0.5)
	var end := 1.0 - ramp
	if part < ramp:
		return part * part / (2.0 * ramp * end)
	if part > end:
		return 1.0 - (1.0 - part) * (1.0 - part) / (2.0 * ramp * end)
	return (part - ramp / 2.0) / end


func arrive(x: float) -> void:
	_x = x
	figure.motion.forget_travel(figure.motion.travel)
	_is_dirty = true


func settle() -> void:
	if not _is_helpless():
		_play(_rest_id)


func release() -> void:
	if not _is_helpless():
		_play(&"clip.release")


## Ignored on the way somewhere, like the board's figure does.
func take_hit() -> void:
	if not _is_helpless() and not _is_going():
		_stand()
		_play(&"clip.hit")


func take_blocked_hit() -> void:
	if _is_helpless() or _is_going():
		return
	_play(&"clip.stagger")


func is_calm() -> bool:
	return not figure.motion.is_acting() and not _is_helpless() and _rest_id == &"clip.stand"


func is_acting() -> bool:
	return figure.motion.is_acting()


func is_down() -> bool:
	return figure.motion.clip_id == &"clip.fall" or figure.motion.clip_id == &"clip.faint"


func get_step_sec() -> float:
	return figure.motion.get_step_sec()


func set_mood(mood_id: StringName) -> void:
	figure.face.mood_id = mood_id
	_is_dirty = true


func set_mouth(level: int) -> void:
	if figure.face.mouth != level:
		figure.face.mouth = level
		_is_dirty = true


func set_crying(is_crying: bool) -> void:
	figure.face.is_crying = is_crying


func set_stone(is_stone: bool) -> void:
	figure.motion.is_frozen = is_stone
	if figure.material != null or is_stone:
		create_tween().tween_property(_get_material(), "shader_parameter/stone", 1.0 if is_stone else 0.0, STONE_SEC)


func set_gone(part: float) -> void:
	if figure.material != null or part > 0.0:
		_get_material().set_shader_parameter(&"gone", part)


# Made when first needed: a figure without one shares its draw call.
func _get_material() -> ShaderMaterial:
	if figure.material == null:
		var made := ShaderMaterial.new()
		made.shader = FIGURE_SHADER
		made.set_shader_parameter(&"stone", 0.0)
		made.set_shader_parameter(&"gone", 0.0)
		figure.material = made
	return figure.material


func set_eyes(eyes_id: StringName) -> void:
	figure.face.eyes_id = eyes_id
	_is_dirty = true


func get_eye_spots() -> PackedVector3Array:
	var spots := PackedVector3Array()
	for spot: Vector3 in figure.face.eye_spots:
		var at := figure.transform * Vector2(spot.x, spot.y)
		spots.append(Vector3(at.x, at.y, spot.z * absf(figure.scale.y)))
	return spots


func get_tones() -> PackedColorArray:
	var colors := figure.look.palette.colors
	return PackedColorArray([colors[SidePalette.SKIN], colors[SidePalette.SKIN_DARK], colors[SidePalette.HAIR], colors[SidePalette.IRIS]])


func get_crown() -> Vector2:
	return figure.transform * figure.motion.frame.at[SideRig.CROWN]


func get_coat_color() -> Color:
	return figure.look.palette.colors[SidePalette.COAT]


func get_head_y() -> float:
	var low := 0.0
	if is_down():
		low = DOWN_LOW
	elif _posture == SideMotion.Posture.KNEELING:
		low = KNEELING_LOW
	elif _posture == SideMotion.Posture.SEATED:
		low = SEATED_LOW
	elif figure.motion.clip_id == &"clip.huddle":
		low = SITTING_LOW
	return (HEAD_Y * _tallness + low * figure.motion.body.stature) * body_scale


func get_chest_y() -> float:
	var body := figure.motion.body
	return -body.chest_height * UNIT * _tallness / body.stature * body_scale


func get_launch() -> Vector2:
	return figure.transform * figure.motion.frame.at[SideRig.BUTT if figure.look.weapon == SideLook.Weapon.STAFF else SideRig.HA_B]


func advance(delta: float, x: float) -> void:
	var motion := figure.motion
	motion.travel += (x - _x) * facing / (UNIT * body_scale)
	_x = x
	motion.step(delta)
	if motion.has_ended() and not SideGestures.RESTS.has(motion.clip_id):
		_play(_rest_id)
	_refresh_when_due()
	if motion.is_frozen:
		_painted_x = x
	# Stays where it was painted until it is painted again.
	figure.position.x = _painted_x - x


func _play(clip_id: StringName) -> void:
	var motion := figure.motion
	if clip_id == &"clip.stand" and motion.is_facing():
		clip_id = &"clip.stand_facing"
	motion.reach = _reach if SideMoves.LUNGES.has(clip_id) else 1.0
	motion.play(clip_id, SideMoves.FACING_CLIPS.has(clip_id), _posture)
	_is_dirty = true


func _stand() -> void:
	_posture = SideMotion.Posture.STANDING
	_rest_id = &"clip.stand"


# Knees and bench last through the gestures that can be made there.
func _get_posture(clip_id: StringName) -> SideMotion.Posture:
	if clip_id == &"clip.kneel" or (_posture == SideMotion.Posture.KNEELING and SideGestures.KNEELING.has(clip_id)):
		return SideMotion.Posture.KNEELING
	if SideLifeClips.SEATED.has(clip_id) or (_posture == SideMotion.Posture.SEATED and SideGestures.SEATED.has(clip_id)):
		return SideMotion.Posture.SEATED
	return SideMotion.Posture.STANDING


# What it goes back to after `clip_id`: a guard, a book, a kneel and a
# seat last.
func _get_rest(clip_id: StringName) -> StringName:
	if _posture != SideMotion.Posture.STANDING:
		return &"clip.kneel" if _posture == SideMotion.Posture.KNEELING else &"clip.seated"
	var motion := figure.motion
	return clip_id if SideMoves.LASTING.has(clip_id) or clip_id == motion.weapon.get_clip(&"act.block", motion.body) else &"clip.stand"


func _is_going() -> bool:
	return figure.motion.gait != SideMotion.Gait.NONE


# Fallen or turned to stone: nothing but rising, falling and thawing.
func _is_helpless() -> bool:
	return is_down() or figure.motion.is_frozen


func _refresh_when_due() -> void:
	if not _redraws.is_idle_due():
		return
	_step += 1
	var motion := figure.motion
	var is_still := motion.is_frozen or (not motion.is_acting() and not motion.fx.is_busy() and _step % CALM_STEPS != 0)
	if is_still and not _is_dirty:
		return
	_is_dirty = false
	figure.face.is_blinking = _redraws.get_blink() == 1
	if figure.face.is_crying or motion.frame.pose.v[SidePose.LIPS] == SideChildFace.CRY:
		figure.face.tear_phase = fposmod(_clock.call() * 0.8, 1.0)
	figure.face.eyes_time = _clock.call()
	figure.scale = Vector2(facing, 1.0) * UNIT * body_scale
	_painted_x = _x
	figure.refresh()
