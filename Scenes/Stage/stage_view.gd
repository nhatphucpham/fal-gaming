class_name StageView
extends Control
## The stage: performs a Screenplay. It plans the script with a
## StageTimeline, then plays it on its own clock: characters (StageActor),
## backdrop, weather, effects, camera, captions and sound. Give it the
## frame's shape as its size; it looks the same at any resolution.
## [codeblock]
## var stage := StageView.new()
## add_child(stage)
## stage.open(ScreenplayParser.parse(text), voices)
## stage.play()
## [/codeblock]

signal finished()

const END_FADE_SEC: float = 0.8
const LOOP_BUSES: Dictionary[StringName, StringName] = {ScreenplayCue.MUSIC: AudioService.MUSIC_BUS, ScreenplayCue.AMBIENCE: AudioService.AMBIENCE_BUS}
## The steps a jump into the middle of a scene goes through it by.
const SEEK_STEP_SEC: float = 0.05
## Before the moment a jump ends at, everybody moves as carefully as in the
## film for this long: hair, cloth and traces remember no more.
const SEEK_CARE_SEC: float = 2.0
## How far from an actor's middle a finger still takes hold of them.
const GRIP_X: float = 15.0
const GRIP_TALL: float = 68.0
## The top of the head, for its middle: riders sit high.
const HEAD_ROOM: float = 1.15
## The same up to the top of hair and helmets.
const CROWN_ROOM: float = 1.32
const SCENE_FADE_SEC: float = 0.7
## How far a dodge carries someone, in stage units.
const DODGE_ROOM: float = 30.0
## When a staff hits the ground in `act.slam`.
const SLAM_SEC: float = 0.78
## When whoever falls, or dies, comes down on the ground.
const FALL_SEC: float = 0.6
const DIE_SEC: float = 2.23
## The arms are out this long after a skill is let go.
const RELEASE_SEC: float = 0.1
## The skills' drawings are made for board figures; on the
## stage they are this many units per pixel.
const SKILL_SCALE: float = 1.0 / 2.0
const POSTER_CAST: int = 4
const POSTER_GAP: float = 70.0
const NARRATOR_COLOR := Color("d9cfba")
## How soon a camera going over to someone has them in the picture.
const _CAMERA_COMES_SEC: float = 0.6
const PLAIN_PLACES: Dictionary[StringName, Color] = StagePlaces.PLAIN

var timeline: StageTimeline
## What stands on the stage or is in somebody's hands.
var props := PropKeeper.new()
var is_playing: bool = false
## Seconds since the beginning.
var time: float = 0.0

var _play: Screenplay
## Voice of each spoken cue; a cue without one shows its text only.
var _voices: Dictionary[ScreenplayCue, AudioStream] = {}
var _next_cue: int = 0
var _next_placement: int = 0
## How many scenes have begun.
var _scene_count: int = 0
var _cast: Dictionary[String, StageActor] = {}
## Who they are by now: whoever has got on a horse is one with it.
var _performers: Dictionary[String, ScreenplayActor] = {}
## [time, Callable] to run when the clock gets there.
var _later: Array[Array] = []
## Who holds whose hands.
var _joined: Dictionary[StageActor, StageActor] = {}
## The effect each character's last feeling brought.
var _mood_effects: Dictionary[StageActor, Array] = {}
var _mood_effect_at: float = -INF
var _mouth: StageMouth
var _speaker: StageActor
## Still to turn to the speaker.
var _turning: Array[StageActor] = []
var _line_start: float = 0.0
var _step_at: float = 0.0
var _is_ending: bool = false
## The time before the step that is being taken.
var _step_start: float = 0.0
## False from rewind(), so on the poster too, until the first step.
var _is_performing: bool = false
## Where start_seek() is still going; NAN for nowhere.
var _seek_to: float = NAN
## Still far from there: what is only seen is left as it is.
var _is_hurrying: bool = false
## The fight that is on, or was the last.
var _fight: StageFight

var _backdrop := StageBackdrop.new()
var _crowd := StageCrowd.new()
var _disasters := StageDisasters.new(_backdrop, _crowd)
var _world := Node2D.new()
var _troupe := Node2D.new()
var _fx := StageFx.new()
var _skill_fx := SkillFx.new()
var _weather := StageWeather.new()
var _shade := Control.new()
var _screen_fx := StageScreenFx.new()
var _captions := StageCaptions.new()
## The intro and the outro, over all the rest; made for the first film
## that has one.
var _clip: StageClip = null
var _camera := StageCamera.new()
var _shots := StageShots.new(_camera)
var _audio := StageAudio.new()


func _init() -> void:
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_skill_fx.scale = Vector2(SKILL_SCALE, SKILL_SCALE)
	_skill_fx.visible = false
	_fx.lens = _shots.lens
	_fx.get_lane = _shots.get_lane
	_shots.get_prop_view = func(prop_id: StringName) -> Rect2: return props.get_view(prop_id, _shots.lens)
	for child: Node in [_fx.behind, props.behind, _troupe, props.front, _skill_fx, _disasters.front, _fx]:
		_world.add_child(child)
	_shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_shade.draw.connect(_draw_shade)
	for layer: Node in [_backdrop, _crowd, _weather.behind, _world, _backdrop.over, _weather, _disasters.over, _shade, _fx.over, _screen_fx, _captions]:
		add_child(layer)
		if layer is Control:
			layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_audio)
	add_child(_disasters)
	resized.connect(_on_resized)


## Gets a screenplay ready at its beginning. `voices` may lack any line.
func open(screenplay: Screenplay, voices: Dictionary[ScreenplayCue, AudioStream] = {}) -> void:
	_play = screenplay
	_voices = voices
	timeline = StageTimeline.new(screenplay, _get_voice_seconds)
	_crowd.open_film(screenplay)
	rewind()


## Gives the open film more voices, also while it plays: a line that is still
## to come is said with its voice, and all after it moves; the picture stays.
## Returns false when some came too late for that. Those are taken after a
## rewind().
func take_voices(voices: Dictionary[ScreenplayCue, AudioStream]) -> bool:
	var from := _find_open_cue()
	var taken := _voices.duplicate()
	var is_whole := true
	for index: int in _play.cues.size():
		var cue := _play.cues[index]
		if not voices.has(cue) or _voices.get(cue) == voices[cue]:
			continue
		if index < from or _fight != null and _fight.cues.has(cue):
			is_whole = false
		else:
			taken[cue] = voices[cue]
	if taken.size() == _voices.size():
		return is_whole
	_voices = taken
	# What has begun is planned as it was: it depends on nothing after it.
	timeline = StageTimeline.new(_play, _get_voice_seconds)
	if _fight != null:
		_fight = timeline.fights[_fight.cues[0]]
	return is_whole


# The first cue whose moment may still change.
func _find_open_cue() -> int:
	if not _is_performing or _disasters.is_empty():
		return _next_cue
	# A scene plans its disasters when it opens.
	for index: int in range(_next_cue, _play.cues.size()):
		if _play.cues[index].kind == ScreenplayCue.SCENE:
			return index
	return _play.cues.size()


func play() -> void:
	go_on_seeking(INF)
	_set_playing(timeline != null)
	_audio.set_paused(false, time)


func pause() -> void:
	_set_playing(false)
	_audio.set_paused(true, time)


## A still to look at before playing: the first place, everyone in the cast
## (up to POSTER_CAST) side by side and the title. Rewind before playing.
func show_poster() -> void:
	rewind()
	for cue: ScreenplayCue in _play.cues:
		if cue.kind == ScreenplayCue.SCENE:
			_open_scene(cue)
			break
	_later.clear()
	_joined.clear()
	_screen_fx.clear()
	var names := _play.cast.keys().slice(0, POSTER_CAST)
	for index: int in names.size():
		var x := (index - (names.size() - 1) / 2.0) * POSTER_GAP
		var actor := _get_actor(names[index])
		actor.place(x, -1.0 if x > 0.0 else 1.0)
		actor.advance(1.0)
	var frame := _play.get_frame_size()
	if names.size() == 1 or frame.x > frame.y:
		# Farther away, so the title stays above the heads.
		_shots.direct(&"shot.wide", null, _get_troupe())
	_shots.show_everyone(_get_troupe())
	_shots.aim()
	_camera.cut()
	_captions.show_card(_play.title, 2.0)
	_captions.advance(1.0)
	_show_world()


## Back to the beginning, stopped.
func rewind() -> void:
	_set_playing(false)
	time = 0.0
	_next_cue = 0
	_next_placement = 0
	_scene_count = 0
	_is_ending = false
	_is_performing = false
	_seek_to = NAN
	_step_at = 0.0
	_audio.stop()
	if _clip != null:
		_clip.close()
	_captions.clear()
	_screen_fx.clear()
	_camera.set_frame(size)
	_clear_stage()
	_backdrop.show_place(&"place.mountain", &"time.day")
	_weather.weather_id = &"weather.clear"


## Goes to the start of the scene that `line_number` of the script is in,
## stopped, with the music and the sound of the place that play by then.
func seek_scene(line_number: int) -> void:
	rewind()
	# Loops asked for since the last scene began.
	var asked: Array[ScreenplayCue] = []
	var scenes := 0
	for index: int in _play.cues.size():
		var cue := _play.cues[index]
		if cue.line_number > line_number:
			break
		if cue.is_loop():
			asked.append(cue)
		elif cue.kind == ScreenplayCue.SCENE:
			time = cue.start
			for loop: ScreenplayCue in asked:
				_audio.set_loop(LOOP_BUSES[loop.kind], loop.id, loop.level_id, loop.start)
			asked.clear()
			_next_cue = index
			_scene_count = scenes
			scenes += 1
	while _next_placement < timeline.placements.size() and timeline.placements[_next_placement].scene <= _scene_count and scenes > 0:
		_next_placement += 1


## Goes to any moment, stopped: performs its scene that far without a sound.
## Costs as many steps as the scene is long by then; `goes_on` performs only
## what lies between, when that moment is later in the scene shown. Only for a
## stage nobody was moved on by hand.
func seek(to: float, goes_on: bool = false) -> void:
	start_seek(to, goes_on)
	go_on_seeking(INF)


## The same bit by bit, so that nothing has to wait for a long scene: call
## go_on_seeking() until it returns true.
func start_seek(to: float, goes_on: bool = false) -> void:
	if timeline.find_clip(to) != &"":
		_jump_into_clip(to)
		return
	var line := _find_scene_line(to)
	if not (goes_on and _is_performing and time <= to and _get_scene_line() == line):
		seek_scene(line)
		_audio.speak(null)
		# What comes before the first scene is after the intro.
		time = maxf(time, timeline.intro_seconds)
	pause()
	# Short of the end, which is dark.
	_seek_to = minf(to, timeline.story_end - END_FADE_SEC - SEEK_STEP_SEC)


func _jump_into_clip(to: float) -> void:
	rewind()
	time = to
	if to >= timeline.story_end:
		_next_cue = _play.cues.size()
	_show_clip()
	_audio.hold_voice_at(to - timeline.get_clip_start(to))
	pause()


## The moment shown, or the one it is on its way to.
func get_goal_time() -> float:
	return _seek_to if is_seeking() else time


func is_seeking() -> bool:
	return not is_nan(_seek_to)


## Performs on for about `budget_msec`; returns whether it is there.
func go_on_seeking(budget_msec: float) -> bool:
	if not is_seeking():
		return true
	var to := _seek_to
	var until := Time.get_ticks_msec() + budget_msec
	var audio := AudioService.instance
	var was_silent := audio != null and audio.is_silent
	if audio != null:
		audio.is_silent = true
	_audio.is_jumping = true
	while time < to and to - time >= 0.001 and Time.get_ticks_msec() < until:
		_is_hurrying = to - time > SEEK_CARE_SEC
		for actor: StageActor in _cast.values():
			actor.puppet.set_hurried(_is_hurrying)
		advance(minf(SEEK_STEP_SEC, to - time))
	_is_hurrying = false
	_audio.is_jumping = false
	_audio.hold_voice_at(time - _line_start)
	if audio != null:
		audio.is_silent = was_silent
	pause()
	# Many people filmed at once, when they are painted, would be a long frame.
	if to - time < 0.001 and (is_inf(budget_msec) or _crowd.film_shown(until)):
		_seek_to = NAN
	return not is_seeking()


func _find_scene_line(at: float) -> int:
	var line := 0
	for cue: ScreenplayCue in _play.cues:
		if cue.kind == ScreenplayCue.SCENE and cue.start <= at:
			line = cue.line_number
	return line


# The heading of the last scene that has begun; 0 for none.
func _get_scene_line() -> int:
	var line := 0
	for cue: ScreenplayCue in _play.cues.slice(0, _next_cue):
		if cue.kind == ScreenplayCue.SCENE:
			line = cue.line_number
	return line


# --- By hand ---

## Whoever stands at `point` of this control, the nearest first; "" for nobody.
func find_actor_at(point: Vector2) -> String:
	if is_seen_along():
		return ""
	var at := _world.transform.affine_inverse() * point
	var found := ""
	var nearest := INF
	for actor_name: String in _cast:
		var actor := _cast[actor_name]
		var far := absf(at.x - actor.position.x)
		var wide := GRIP_X * actor.get_scale_factor() + actor.puppet.get_extra_length()
		var tall := maxf(GRIP_TALL * actor.get_scale_factor(), -actor.get_head_y() * HEAD_ROOM)
		if actor.visible and far < minf(nearest, wide) and at.y < 6.0 and at.y > -tall:
			found = actor_name
			nearest = far
	return found


func has_actor(actor_name: String) -> bool:
	return _cast.has(actor_name)


func get_actor_x(actor_name: String) -> float:
	return _cast[actor_name].position.x


## The action that would turn somebody the way they are turned now.
func get_actor_turn(actor_name: String) -> StringName:
	return _cast[actor_name].get_turn()


## Where somebody's eyes are on this control.
func get_eyes_point(actor_name: String) -> Vector2:
	var actor := _cast[actor_name]
	return _world.transform * (actor.transform * (actor.puppet.transform * actor.puppet.get_eyes()))


## From before or behind, where the ground runs into the picture.
func is_seen_along() -> bool:
	return _shots.lens.is_along()


## Seen from its side, where a point of the picture is a place on it.
func show_side() -> void:
	if is_seen_along():
		_shots.show_side()
		_show_world()


## Around an actor on this control, from the ground to above the head; empty
## for one who is not to be seen.
func get_actor_rect(actor_name: String) -> Rect2:
	var actor: StageActor = _cast.get(actor_name)
	if actor == null or not actor.visible:
		return Rect2()
	var half := GRIP_X * actor.get_scale_factor() + actor.puppet.get_extra_length()
	var tall := maxf(GRIP_TALL * 0.5 * actor.get_scale_factor(), -actor.get_head_y() * CROWN_ROOM)
	if actor.puppet.pitch > 0.0:
		tall *= _shots.lens.figure_tall
	return _world.transform * (actor.transform * (actor.puppet.transform * Rect2(-half, -tall, half * 2.0, tall)))


## Brings a character to the middle of the frame, until the film goes on.
func centre_on(actor_name: String) -> void:
	_camera.x = _cast[actor_name].position.x
	_show_world()


## Where on the ground a point of this control is, in stage units.
func get_ground_x(point: Vector2) -> float:
	return (_world.transform.affine_inverse() * point).x


## The point of this control where feet at `x` are.
func get_ground_point(x: float) -> Vector2:
	return _world.transform * Vector2(x, 0.0)


## Puts an actor of the stopped stage at `x`, until it plays or jumps.
func hold_actor(actor_name: String, x: float) -> void:
	_cast[actor_name].place(x, _cast[actor_name].facing)


## While nobody sees the stage: whatever moves at every step is not painted.
## The places are, which is only when they change and takes long.
func rest_painting(is_on: bool) -> void:
	_troupe.visible = not is_on
	for row: Node2D in _crowd.rows:
		row.visible = not is_on


func _process(delta: float) -> void:
	if is_playing:
		advance(delta)


## Steps the performance by `delta` seconds.
func advance(delta: float) -> void:
	_is_performing = true
	time += delta
	_step_start = time - delta
	if _show_clip():
		_audio.advance(delta)
		_end_when_over()
		return
	_run_due()
	for actor: StageActor in _cast.values():
		if actor.get_bearer() == null:
			if actor.is_walking_out() and not _shots.lens.is_along():
				actor.walk_past(_camera.x, size.x / _camera.zoom / 2.0)
			actor.advance(delta)
	_carry_riders(delta)
	if not _turning.is_empty():
		_turn_listeners()
	_move_mouth()
	_play_steps()
	props.advance(delta, time)
	_fx.advance(delta)
	_crowd.advance(time)
	_show_disasters()
	if _skill_fx.visible:
		_skill_fx.time += delta
		_skill_fx.visible = _skill_fx.time < _skill_fx.get_end_time()
	_shots.aim(_get_troupe())
	_camera.advance(delta)
	if _is_hurrying:
		_world.transform = _camera.get_transform()
		_show_troupe()
	else:
		_show_world()
		_backdrop.drift(time)
		_weather.advance(time)
	_screen_fx.advance(delta)
	_captions.advance(delta)
	_audio.advance(delta)
	if not _is_ending and time >= timeline.story_end - END_FADE_SEC:
		_is_ending = true
		_screen_fx.fade_to(1.0, END_FADE_SEC * 0.8)
		_audio.end_loops(time, END_FADE_SEC)
	_end_when_over()


# After their bearers have stepped. From the front one looks at the bearer
# first, from anywhere else at who is on the back.
func _carry_riders(delta: float) -> void:
	const FROM_FRONT_DEG: float = 40.0
	for rider: StageActor in _cast.values():
		var bearer := rider.get_bearer()
		if bearer == null:
			continue
		rider.advance(delta)
		var is_behind := bearer.puppet.view_aim > FROM_FRONT_DEG
		if (rider.get_index() < bearer.get_index()) != is_behind:
			_troupe.move_child(rider if is_behind else bearer, bearer.get_index() if is_behind else rider.get_index())


func _end_when_over() -> void:
	if time >= timeline.total_seconds:
		_set_playing(false)
		_audio.stop()
		finished.emit()


# The intro or the outro at this moment; false while the story is told.
func _show_clip() -> bool:
	var clip_id := timeline.find_clip(time)
	if clip_id == &"":
		if _clip != null and _clip.id != &"":
			_audio.speak(null)
			_clip.close()
		return false
	if _clip == null:
		_clip = StageClip.new()
		add_child(_clip)
		_clip.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if _clip.id != clip_id:
		_end_line()
		_audio.stop()
		_clip.open(clip_id, _play.ratio_id)
		_audio.speak(StageClip.load_sound(clip_id))
	_clip.show_at(time - timeline.get_clip_start(time))
	return true


# A stopped stage stands still: the actors' own animation too, so nothing
# is redrawn.
func _set_playing(is_on: bool) -> void:
	is_playing = is_on
	_troupe.process_mode = Node.PROCESS_MODE_INHERIT if is_on else Node.PROCESS_MODE_DISABLED


func _on_resized() -> void:
	_camera.set_frame(size)
	if timeline != null and not is_playing:
		_shots.aim(_get_troupe())
		_camera.cut()
		_show_world()


func _show_world() -> void:
	var sway := _disasters.get_sway()
	_world.transform = _camera.get_transform().translated(sway)
	_backdrop.position = sway
	_fx.show_view(_world.transform, size)
	_backdrop.follow(_camera, _shots.lens, size)
	_crowd.follow(_backdrop)
	_show_troupe()
	props.follow(_shots, _troupe)


func _show_disasters() -> void:
	if _disasters.is_empty():
		return
	const TALL: float = 52.0
	var spots := PackedFloat32Array()
	var least := TALL
	for actor: StageActor in _cast.values():
		spots.append(actor.position.x)
		least = minf(least, TALL * actor.get_scale_factor())
	_disasters.show_at(time, spots, least, size.x / _camera.get_wide_zoom() / 2.0, size)
	var tint := _disasters.get_tint()
	_light_cast(_get_cast_light() * tint)


# Everybody on the stage and their things.
func _light_cast(light: Color) -> void:
	for layer: CanvasItem in [_troupe, _crowd, props.behind, props.front]:
		layer.modulate = light


# Of the hour and the place; plain grounds have none.
func _get_cast_light() -> Color:
	return _backdrop.light.tint if _shade.visible else Color.WHITE


# Everyone where the lens sees them; PropKeeper has the nearest in front.
func _show_troupe() -> void:
	var lens := _shots.lens
	for actor: StageActor in _cast.values():
		var on_foot := actor.get_bearer() if actor.get_bearer() != null else actor
		actor.show_in(lens, _shots.get_lane(on_foot))
		actor.puppet.visible = not _shots.is_in_the_way(on_foot)


func _run_due() -> void:
	# What was planned first, in time order, then the cues that begin.
	_later.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	while not _later.is_empty() and _later[0][0] <= time:
		(_later.pop_front()[1] as Callable).call()
	while _next_cue < _play.cues.size() and _play.cues[_next_cue].start <= time:
		var cue := _play.cues[_next_cue]
		_next_cue += 1
		if cue.kind == ScreenplayCue.SCENE:
			_scene_count += 1
			_open_scene(cue)
		_place_due(cue.start)
		_start_cue(cue)


func _place_due(until: float) -> void:
	while _next_placement < timeline.placements.size() and timeline.placements[_next_placement].scene <= _scene_count and timeline.placements[_next_placement].time <= until:
		var placement := timeline.placements[_next_placement]
		_next_placement += 1
		_get_actor(placement.actor).place(placement.x, -1.0 if placement.x > placement.origin_x else 1.0)


func _start_cue(cue: ScreenplayCue) -> void:
	match cue.kind:
		ScreenplayCue.SAY:
			_start_line(cue, _get_actor(cue.actor))
		ScreenplayCue.NARRATE:
			_start_line(cue, null)
		ScreenplayCue.ACT when cue.id != &"act.stand":
			_start_action(cue)
		ScreenplayCue.MUSIC, ScreenplayCue.AMBIENCE:
			_audio.play_loop(LOOP_BUSES[cue.kind], cue.id, cue.level_id, cue.start)
		ScreenplayCue.SOUND:
			_audio.play_sound(cue.id, cue.level_id)
		ScreenplayCue.CARD:
			_captions.show_card(cue.text, cue.seconds)
		ScreenplayCue.EFFECT when StageDisasters.has(cue.id):
			_start_disaster(cue)
		ScreenplayCue.EFFECT:
			_start_effect(cue)
		ScreenplayCue.CROWD:
			if not _is_opening(cue):
				_crowd.show_cue(cue, time, cue.start <= timeline.intro_seconds + 0.01)
		ScreenplayCue.PROP:
			if not _is_opening(cue):
				props.show_cue(cue, _find_actor(cue.target), cue.origin_x, false)
		ScreenplayCue.CAMERA:
			_shots.film(cue, _find_actor(cue.target), _get_troupe())


func _open_scene(cue: ScreenplayCue) -> void:
	# Ink or a whipping camera that hides the frame now is the transition.
	var is_covered := _fx.has_cover()
	_clear_stage(is_covered)
	_fx.scene_seed = _play.cues.find(cue)
	_backdrop.show_place(cue.id, cue.time_id, timeline.is_travelled(_scene_count))
	_crowd.clear(_play.cues.find(cue), _camera.get_wide_zoom())
	_crowd.show_light(_backdrop.light, not PLAIN_PLACES.has(cue.id))
	_disasters.open_scene(cue.id, _backdrop.light, _get_cues_of_scene(cue))
	_weather.weather_id = cue.weather_id
	_shade.visible = not PLAIN_PLACES.has(cue.id)
	_light_cast(_get_cast_light())
	# There before the picture has faded in.
	var opening: Array[ScreenplayCue] = []
	for asked: ScreenplayCue in _get_cues_of_scene(cue):
		if asked.kind == ScreenplayCue.CROWD and _is_opening(asked):
			_crowd.show_cue(asked, cue.start, true)
		elif asked.kind == ScreenplayCue.PROP and _is_opening(asked):
			opening.append(asked)
		elif asked.brings_prop:
			props.stand(asked.climbed_id, asked.climbed_x)
		for thing: Array in asked.brings:
			props.stand(thing[0], thing[1])
	_screen_fx.clear()
	if cue.transition_id == &"transition.flash":
		_screen_fx.flash()
	elif _shade.visible and cue.transition_id == &"transition.fade" and not is_covered:
		_screen_fx.fade_to(1.0, 0.0)
		_screen_fx.advance(1.0)
		_screen_fx.fade_to(0.0, SCENE_FADE_SEC)
	_shots.reset()
	_later.append([cue.start + 0.01, func() -> void:
		# By now those who hold them stand there.
		for asked: ScreenplayCue in opening:
			props.show_cue(asked, _find_actor(asked.target), asked.origin_x, true)
		_shots.show_everyone(_get_troupe())
		_shots.aim()
		_camera.cut()])


# From its heading to the next one.
func _get_cues_of_scene(heading: ScreenplayCue) -> Array[ScreenplayCue]:
	var cues: Array[ScreenplayCue] = []
	for cue: ScreenplayCue in _play.cues.slice(_play.cues.find(heading) + 1):
		if cue.kind == ScreenplayCue.SCENE:
			break
		cues.append(cue)
	return cues


# Asked for before anything has happened in its scene: people are there
# already when it opens. Not a prop for somebody who only comes in then.
func _is_opening(cue: ScreenplayCue) -> bool:
	for index: int in range(_play.cues.find(cue), -1, -1):
		var before := _play.cues[index]
		if before.kind == ScreenplayCue.SCENE:
			return cue.start - before.get_end() <= 0.01
		if cue.kind == ScreenplayCue.PROP and cue.target != "" and before.kind == ScreenplayCue.ACT and before.actor == cue.target and before.id != &"act.stand":
			return false
	return false


func _clear_stage(keeps_cover: bool = false) -> void:
	for actor: Node in _troupe.get_children():
		actor.queue_free()
	_cast.clear()
	_performers.clear()
	_later.clear()
	_joined.clear()
	_speaker = null
	_turning.clear()
	_mood_effects.clear()
	_fight = null
	_mood_effect_at = -INF
	_mouth = null
	props.clear()
	_fx.clear(keeps_cover)
	_crowd.clear(0, _camera.get_wide_zoom())
	_disasters.open_scene(&"", _backdrop.light, [])
	_skill_fx.visible = false
	_shots.reset()


# --- Lines ---

func _start_line(cue: ScreenplayCue, speaker: StageActor) -> void:
	_end_line()
	var stream: AudioStream = _voices.get(cue)
	_speaker = speaker
	_line_start = time
	_audio.speak(stream)
	var spoken := cue.seconds - StageTimeline.LINE_PAUSE_SEC
	if _play.has_subtitles:
		var shown_name := cue.actor if speaker != null else ""
		var color := speaker.get_coat_color().lerp(Color.WHITE, 0.5) if speaker != null else NARRATOR_COLOR
		_captions.show_line(VoiceService.display_text(cue.text), shown_name, color, spoken + 0.2)
	if speaker == null:
		_shots.show_everyone(_get_troupe())
		return
	_mouth = StageMouth.new(stream, spoken)
	speaker.start_line(cue.mood_id)
	_show_line_mood(speaker, FxMoods.find_for_mood(cue.mood_id))
	_shots.follow_line(speaker, cue.mood_id)
	_turning = _get_troupe().filter(func(listener: StageActor) -> bool: return listener != speaker and not (listener.is_moving() or listener.is_down()))
	_turn_listeners()
	_later.append([time + spoken, _end_line])


# Whoever is in the middle of something looks at the speaker once it is done.
func _turn_listeners() -> void:
	for listener: StageActor in _turning.duplicate():
		if not listener.is_acting():
			_turning.erase(listener)
			if not listener.is_moving():
				listener.glance_toward(_speaker.position.x)


# Lines are many: a feeling shows once in a scene, and soon after another
# not at all.
func _show_line_mood(actor: StageActor, effect_id: StringName) -> void:
	const PAUSE_SEC: float = 4.0
	if effect_id != &"" and time - _mood_effect_at >= PAUSE_SEC and not _mood_effects.get(actor, []).has(effect_id):
		_show_mood_effect(actor, effect_id)


func _show_mood_effect(actor: StageActor, effect_id: StringName) -> void:
	if not _play.has_mood_effects:
		return
	_mood_effects.get_or_add(actor, []).append(effect_id)
	_mood_effect_at = time
	# Short as they are, they wait for a camera still on its way.
	var wait := 0.0 if _is_in_frame(actor) else _CAMERA_COMES_SEC
	_later.append([time + wait, func() -> void:
		if is_instance_valid(actor):
			_fx.play_quiet(effect_id, actor)])


func _is_in_frame(actor: StageActor) -> bool:
	const MARGIN: float = 0.12
	var x := (_camera.get_transform() * actor.get_seen_chest()).x / size.x
	return x > MARGIN and x < 1.0 - MARGIN


func _end_line() -> void:
	_turning.clear()
	if _speaker != null and is_instance_valid(_speaker):
		_speaker.end_line()
	_speaker = null
	_mouth = null


func _move_mouth() -> void:
	if _speaker != null and _mouth != null:
		_speaker.set_mouth(_mouth.get_level(time - _line_start))


# --- Actions ---

func _start_action(cue: ScreenplayCue) -> void:
	var actor := _get_actor(cue.actor)
	var target := _find_actor(cue.target)
	if cue.id == &"act.face":
		_start_face(cue, actor, target)
		return
	if StageActions.is_from_side(cue.id):
		_shots.show_side()
	_troupe.move_child(actor, -1)
	var fight: StageFight = timeline.fights.get(cue)
	if fight != null:
		_join_fight(fight, cue, actor)
	props.serve(cue, actor)
	_start_deed(cue, actor, target)
	actor.perform(cue, target)
	_audio.play_for_action(cue.id, actor.actor)
	_plan_voice(cue, actor.actor)
	var feeling := FxMoods.find_for_action(cue.id) if cue.mood_id == &"mood.neutral" else FxMoods.find_for_mood(cue.mood_id)
	if feeling != &"":
		_show_mood_effect(actor, feeling)
	var involved: Array[StageActor] = [actor]
	if target != null and target != actor:
		involved.append(target)
	if fight != null:
		# Everyone in it stays in the frame, whoever strikes.
		for name: String in fight.company:
			if has_actor(name) and not involved.has(_cast[name]) and _cast[name].visible:
				involved.append(_cast[name])
	var move := StageActions.get_move(cue.id)
	var speed := _play.get_move_speed()
	if move == StageActions.Move.TRAVEL:
		actor.keep_pace(_step_start - cue.start)
		_shots.follow_action(_troupe_travelling(cue))
	elif fight == null and (move == StageActions.Move.ENTER or move == StageActions.Move.GO):
		_shots.show_everyone(_get_troupe())
		_later.append([cue.start + cue.move_seconds + 0.02, _turn_to_company.bind(actor)])
	else:
		_shots.follow_action(involved, _get_far_x(cue, actor), DODGE_ROOM if fight != null and fight.has_evasion() else 0.0)
	if cue.guard_sec > 0.0:
		_later.append([cue.start + cue.guard_sec, actor.take_guard.bind(cue)])
	if StageActions.is_leaving(cue.id):
		_later.append([cue.get_end(), _dismiss.bind(cue.actor)])
	if cue.id == &"act.mount":
		_later.append([cue.start + cue.move_seconds, _mount.bind(cue)])
	elif cue.id == &"act.dismount":
		_later.append([cue.get_end(), _dismount.bind(cue)])
	if cue.id == &"act.gather":
		_fx.play(&"fx.aura", actor.position, actor.get_scale_factor(), Vector2.ZERO, cue.seconds, actor)
		_later.append([cue.get_end(), actor.settle.bind(cue)])
	elif cue.id == &"act.rage":
		_later.append([cue.start + 0.4 / speed, func() -> void:
			_fx.play(&"fx.kicked_dust", actor.position, actor.get_scale_factor(), actor.position + Vector2(actor.facing, 0))
			_camera.shake(0.55)])
	elif cue.id == &"act.fall" or cue.id == &"act.die":
		var is_slow := cue.id == &"act.die" and not StageActions.is_animals(cue.id, actor.actor)
		_later.append([cue.start + (DIE_SEC if is_slow else FALL_SEC) / speed, func() -> void:
			_fx.play(&"fx.dust", actor.position)
			_camera.shake(0.4)])
	elif StageActions.STRUCK.has(cue.id) and not timeline.answers.has(cue):
		# Nobody is seen to strike.
		StageBlows.play_struck(_fx, actor, cue.id)
	elif cue.id == &"act.slam":
		_later.append([cue.start + SLAM_SEC / speed, _camera.shake.bind(0.65)])
	elif cue.id == &"act.skill" or cue.skill_id != &"":
		if cue.launch_sec > 0.0:
			_later.append([cue.start + cue.launch_sec, _start_skill.bind(cue, actor, target)])
		else:
			_start_skill(cue, actor, target)
	elif cue.id == SideMoves.CHANT:
		_later.append([cue.start + maxf(cue.impacts[0] - FxHeaven.FALL_SEC, 0.0), _call_down.bind(cue, actor, target)])
	elif cue.id == SideMoves.PALM:
		_later.append([cue.start + cue.launch_sec, _launch_palm.bind(cue, actor, target)])
	elif cue.id == SideMoves.SWORD_WAVE:
		_later.append([cue.start + cue.launch_sec, _launch_wave.bind(actor, target)])
	_plan_blows(cue, actor, target)


# Whoever sets off along the road at the same moment.
func _troupe_travelling(cue: ScreenplayCue) -> Array[StageActor]:
	var travellers: Array[StageActor] = []
	for other: ScreenplayCue in _play.cues:
		if other.kind == ScreenplayCue.ACT and other.start == cue.start and StageActions.get_move(other.id) == StageActions.Move.TRAVEL and _cast.has(other.actor):
			travellers.append(_cast[other.actor])
	return travellers


# The body goes on with what it is doing; in a fight the camera stays on both.
func _start_face(cue: ScreenplayCue, actor: StageActor, target: StageActor) -> void:
	actor.make_face(cue.mood_id, target)
	_show_line_mood(actor, FxMoods.find_for_mood(cue.mood_id))
	if not cue.is_with_previous and not timeline.fights.has(cue):
		_shots.follow_face(actor)


# Everyone who fights takes a guard when it begins and leaves it when it is
# over, but the one who strikes last ends that blow with a flourish.
func _join_fight(fight: StageFight, cue: ScreenplayCue, actor: StageActor) -> void:
	if _fight != fight:
		_fight = fight
		for name: String in fight.fighters:
			if has_actor(name):
				_cast[name].set_fighting(true)
				if _cast[name] != actor and has_actor(fight.fighters[name]) and not _cast[name].is_moving():
					_cast[name].face_toward(get_actor_x(fight.fighters[name]))
		_later.append([fight.get_end(), func() -> void:
			for name: String in fight.fighters:
				if has_actor(name):
					_cast[name].set_fighting(false)])
	actor.set_fighting(fight.fighters.has(cue.actor) and cue != fight.last_strike)


# Where a move that leaves its place and comes back turns round.
static func _get_far_x(cue: ScreenplayCue, actor: StageActor) -> float:
	if StageActions.FAR_STRIKES.has(cue.id) and cue.id != SideMoves.SHOOT and cue.target == "":
		return cue.to_x + actor.facing * StageActions.WAVE_AHEAD * 2.0
	var far := actor.puppet.get_far(cue)
	return cue.to_x + actor.facing * far if far > 0.0 else NAN


# What it does with a thing or with somebody. Hands that hold each other let go
# as soon as one of the two does something else.
func _start_deed(cue: ScreenplayCue, actor: StageActor, target: StageActor) -> void:
	if _joined.has(actor):
		var other := _joined[actor]
		_joined.erase(other)
		_joined.erase(actor)
		if is_instance_valid(other):
			other.puppet.part()
	var start := cue.start + cue.move_seconds
	var deed := StageDeeds.find(cue.id)
	if deed != null:
		props.prepare(cue, deed, actor)
		_later.append([start + deed.get_second(_play.get_move_speed()), func() -> void:
			if is_instance_valid(actor):
				props.do(cue, deed, actor, target)])
	if target == null or target == actor:
		return
	if cue.id == &"act.hold_hands":
		actor.join_hands(cue, target)
		_joined[actor] = target
		_joined[target] = actor
	if cue.id == &"act.carry_back":
		const CROUCHED_SEC: float = 0.3
		_later.append([start + CROUCHED_SEC / _play.get_move_speed(), target.get_on.bind(actor)])
	elif cue.id == &"act.carrying":
		target.get_on(actor, true)
	elif cue.id == &"act.set_down":
		const LOW_SEC: float = 0.35
		_later.append([start + LOW_SEC / _play.get_move_speed(), target.get_off.bind(cue.deed_x)])
	_later.append([start, func() -> void:
		if is_instance_valid(target) and is_instance_valid(actor):
			target.answer(cue, actor)])


func _plan_voice(cue: ScreenplayCue, actor: ScreenplayActor) -> void:
	var sound_id := BeastVoices.find_sound(cue.id, actor)
	if sound_id == &"":
		return
	# Wings are heard on the way, a voice on arrival.
	var start := cue.start + (0.0 if cue.id == &"act.fly" else cue.move_seconds)
	for second: float in BeastVoices.get_times(cue.id, actor):
		_later.append([start + second / _play.get_move_speed(), Sound.play.bind(sound_id)])


func _plan_blows(cue: ScreenplayCue, actor: StageActor, target: StageActor) -> void:
	if cue.answer_id == &"act.hit_back" and target != null:
		# It sees nothing coming.
		target.face_toward(2.0 * target.position.x - cue.to_x)
	# Those of a skill are its look's.
	var blows := cue.impacts.size() if StageActions.ACTIONS[cue.id].has(StageActions.STRIKES) and cue.skill_id == &"" else 0
	var is_ranged := StageActions.is_ranged(cue.id, actor.actor)
	for blow: int in blows:
		var lands := cue.start + cue.impacts[blow]
		if not cue.id in [SideMoves.SWORD_WAVE, SideMoves.PALM, SideMoves.CHANT]:
			_later.append([lands - 0.1, Sound.play.bind(&"arrow" if is_ranged else &"swing")])
		if StageActions.has_missile(cue.id, actor.actor):
			_later.append([lands - StageActions.FLIGHT_SEC, func() -> void:
				var far := actor.get_chest() + Vector2(actor.facing * 120.0, 0)
				_fx.play(StageActions.get_missile(cue.id, actor.actor), actor.get_launch(), 1.0, target.get_chest() if target != null else far)])
		if cue.impacts[blow] < cue.missed_until:
			continue
		_later.append([lands, _land_blow.bind(cue, actor, target, blow == blows - 1)])
	# An animal's leap ends there by itself.
	if blows > 0 and absf(cue.rest_x - cue.to_x) > 0.5 and not BeastCasting.fits(actor.actor):
		var speed := _play.get_move_speed()
		_later.append([cue.get_end() - 0.45 / speed, func() -> void:
			if is_instance_valid(actor):
				actor.glide(cue.rest_x, 0.3 / speed)])


# Out of the cut, through whoever stands there, and gone behind them.
func _launch_wave(actor: StageActor, target: StageActor) -> void:
	const BEYOND: float = 34.0
	Sound.play(&"swing")
	var from := actor.position + Vector2(actor.facing * StageActions.WAVE_AHEAD, 0)
	var shot := _fx.play(&"fx.sword_wave", from, actor.get_scale_factor(), from + Vector2(actor.facing, 0))
	if actor.actor.is_mounted():
		# From the saddle it leaves higher over the ground.
		var up := -actor.get_chest().y + actor.position.y - shot.ground * StageFx.UNIT * shot.size
		shot.place.y -= up
		shot.ground += up / (StageFx.UNIT * shot.size)
	if target != null and is_instance_valid(target):
		shot.reach = (absf(target.position.x - from.x) + BEYOND) / (StageFx.UNIT * shot.size)


# Out of the palms, to the chest of whoever it is meant for.
func _launch_palm(cue: ScreenplayCue, actor: StageActor, target: StageActor) -> void:
	Sound.play(&"spell")
	var from := actor.get_palm()
	var to := target.get_chest() if target != null and is_instance_valid(target) else from + Vector2(actor.facing * StageActions.WAVE_AHEAD * 2.0, 0)
	var shot := _fx.play(&"fx.palm", from, actor.get_scale_factor(), to)
	_make_of_element(shot, cue, actor)


# From the sky onto whoever it is meant for, or onto the ground ahead.
func _call_down(cue: ScreenplayCue, actor: StageActor, target: StageActor) -> void:
	Sound.play(&"spell")
	var at := target.position if target != null and is_instance_valid(target) else actor.position + Vector2(actor.facing * StageActions.WAVE_AHEAD * 1.6, 0)
	_make_of_element(_fx.play(&"fx.heaven", at, 1.0, at + Vector2(actor.facing, 0)), cue, actor)


# Bare force has the light of the coat.
func _make_of_element(shot: FxShot, cue: ScreenplayCue, actor: StageActor) -> void:
	shot.element_id = cue.element_id
	shot.colors = FxPalette.get_set(FxElement.COLORS.get(cue.element_id, StageBlows.find_light(actor.get_coat_color())))
	if cue.element_id != &"" and cue.id == SideMoves.CHANT:
		# What is the element's own comes first.
		shot.variant = _fx.count(cue.element_id)
	if FxElement.SOUNDS.has(cue.element_id):
		Sound.play(FxElement.SOUNDS[cue.element_id])


func _land_blow(cue: ScreenplayCue, actor: StageActor, target: StageActor, is_last: bool) -> void:
	var is_cut := StageActions.is_cut(cue.id, actor.actor)
	if target == null or not is_instance_valid(target):
		if is_cut:
			StageBlows.play_slash(_fx, cue, actor, actor.position + Vector2(actor.facing * 12.0, 0), is_last)
		return
	var is_answered := is_last and cue.answer_id != &""
	if cue.answer_id != &"act.hit_back":
		target.face_toward(actor.position.x)
	if is_cut:
		StageBlows.play_slash(_fx, cue, actor, target.position - Vector2(actor.facing * 10.0, 0), is_last)
	if cue.is_blocked:
		_fx.play(&"fx.sparks", target.position - Vector2(actor.facing * 12.0, 0), target.get_scale_factor(), target.position + Vector2(actor.facing * 60.0, 0))
		Sound.play(&"clash")
		if not is_answered:
			target.take_blocked_hit()
		_camera.shake(0.35)
		return
	# These burst by themselves.
	var is_force := cue.id in [SideMoves.PALM, SideMoves.CHANT]
	var is_wave := cue.id == SideMoves.SWORD_WAVE
	if is_wave:
		_burst_wave(target)
	elif not is_force:
		StageBlows.play_hit(_fx, target, actor.facing, StageBlows.is_piercing(cue.id, actor.actor), cue.answer_id if is_last else &"")
	Sound.play(&"hit_heavy")
	_audio.play_hurt(target.actor)
	if not is_answered:
		target.take_hit()
		target.show_hurt()
	_camera.shake(0.7 if is_last else 0.45)
	if is_last and not is_wave and not is_force:
		_screen_fx.flash(Color.WHITE, 0.1)


# A smaller burst than a blade's, as cold as the wave itself.
func _burst_wave(target: StageActor) -> void:
	const PART: float = 0.9
	var size := target.get_scale_factor()
	var up := StageEffects.find(&"fx.hit").lift * StageFx.UNIT * size * (1.0 - PART)
	_fx.play(&"fx.hit", target.position - Vector2(0, up), size * PART).colors = FxPalette.get_set(&"ice")


func _start_skill(cue: ScreenplayCue, actor: StageActor, target: StageActor) -> void:
	var is_chanted := cue.id == SideMoves.CHANT
	var look := StageSkills.get_look(cue.skill_id, is_chanted)
	var feet := target.position if target != null else actor.position + Vector2(actor.facing * 62.0, 0)
	var chest := target.get_chest() if target != null else feet + Vector2(0, StageActor.CHEST_Y)
	_skill_fx.present(look, actor.get_chest() / SKILL_SCALE, actor.position / SKILL_SCALE, [chest / SKILL_SCALE], [feet / SKILL_SCALE])
	_skill_fx.visible = true
	Sound.play(&"skill_cast")
	var start := cue.start + cue.launch_sec
	if not is_chanted:
		# The arms are out when it leaves them.
		_later.append([start + look.cast_sec - RELEASE_SEC, actor.release])
	_later.append([start + look.cast_sec, func() -> void:
		if not is_chanted:
			_skill_fx.leave_from(actor.get_launch() / SKILL_SCALE)
		Sound.play(look.path_sound)])
	_later.append([start + look.get_impact_start(), func() -> void:
		Sound.play(look.impact_sound)
		_camera.shake(0.8)
		_screen_fx.flash(look.color_main.lerp(Color.WHITE, 0.6), 0.15)
		var extra := StageSkills.get_extra_effects(cue.skill_id)
		for effect_id: StringName in extra:
			_fx.play(effect_id, feet if not StageSkills.is_on_caster(cue.skill_id) else actor.position)
			_audio.play_for_effect(effect_id)
		if target != null and is_instance_valid(target) and cue.answer_id == &"" and cue.missed_until <= 0.0:
			target.take_hit()
			_audio.play_hurt(target.actor)
			target.show_hurt()])


func _start_effect(cue: ScreenplayCue) -> void:
	_audio.play_for_effect(cue.id)
	var target := _find_actor(cue.target)
	if ScreenplayVocabulary.is_mark(cue.id):
		if target != null:
			if cue.id == SideMark.SHED:
				_drop_growths(cue.target, target)
			_show_marks(cue.target, target)
		return
	match cue.id:
		&"fx.flash":
			_screen_fx.flash()
		&"fx.shake":
			_camera.shake(1.4)
		&"fx.fade_out", &"fx.fade_in":
			_screen_fx.fade_to(1.0 if cue.id == &"fx.fade_out" else 0.0, cue.seconds)
		&"fx.blood_moon":
			_screen_fx.set_red(true)
		&"fx.eyes_normal":
			if target != null:
				target.puppet.set_eyes(&"")
				target.set_mood(&"mood.neutral")
		_:
			_play_effect(cue, target)


# What the script has done to a face so far. It stays from scene to scene,
# also when the film is opened in the middle.
func _show_marks(actor_name: String, actor: StageActor) -> void:
	actor.puppet.set_marks(SideMark.find_all(_get_marks(actor_name, _next_cue)))


# After that many cues. Those someone came with stay, except growths.
func _get_marks(actor_name: String, cue_count: int) -> Array[StringName]:
	var own: Array[StringName] = _play.cast[actor_name].marks.duplicate() if _play.cast.has(actor_name) else []
	var told: Array[StringName] = []
	for cue: ScreenplayCue in _play.cues.slice(0, cue_count):
		if cue.kind != ScreenplayCue.EFFECT or cue.target != actor_name or not ScreenplayVocabulary.is_mark(cue.id):
			continue
		if cue.id == SideMark.NONE:
			told.clear()
		elif cue.id == SideMark.SHED:
			own = SideMark.shed(own)
			told = SideMark.shed(told)
		elif not own.has(cue.id) and not told.has(cue.id):
			told.append(cue.id)
	return own + told


# Each falls from its place to the ground and lies there.
func _drop_growths(actor_name: String, actor: StageActor) -> void:
	for mark: SideMark in SideMark.find_all(_get_marks(actor_name, _next_cue - 1)):
		if mark.leaves == &"":
			continue
		var from: Vector2 = actor.transform * (actor.puppet.transform * actor.puppet.get_lump_place(mark))
		var shot := _fx.play(&"fx.falling_growth", from, actor.get_scale_factor(), from + Vector2(actor.facing, 0))
		shot.mark = mark
		shot.ground = (actor.position.y - from.y) / (StageFx.UNIT * shot.size)


# It was planned when the scene opened; now it is heard, seen as a whole
# and run from.
func _start_disaster(cue: ScreenplayCue) -> void:
	for sound: Array in StageDisasters.get_sounds(cue, minf(timeline.total_seconds, _disasters.get_calm_start(cue)) - cue.start):
		_later.append([cue.start + sound[0], _audio.play_sound.bind(sound[1], sound[2])])
	if cue.id == StageDisasters.CALM:
		return
	var doom_sec := StageDisasters.get_doom_sec(cue)
	_crowd.scare(time, StageDisasters.get_side(cue) if cue.spot_id != &"" else 0.0, StageDisasters.makes_leave(cue.id))
	if doom_sec > 0.0:
		_crowd.doom(time, doom_sec)
	_shots.show_place(_get_troupe())


# What an effect makes somebody do.
func _show_dying(actor: StageActor, action_id: StringName) -> void:
	if not is_instance_valid(actor) or actor.is_down():
		return
	var cue := ScreenplayCue.new()
	cue.kind = ScreenplayCue.ACT
	cue.id = action_id
	cue.from_x = actor.position.x
	cue.to_x = cue.from_x
	actor.perform(cue, null)
	if action_id == &"act.fall":
		_audio.play_for_action(action_id, actor.actor)
		actor.set_mood(&"mood.hurt")


# One that has a painter, with the shakes, the flash and the shot it asks for.
func _play_effect(cue: ScreenplayCue, target: StageActor) -> void:
	var effect := StageEffects.find(cue.id)
	if target == null and effect.needs_actor():
		return
	var at := target.position if target != null else Vector2(cue.origin_x + StageTimeline.SPOTS.get(cue.spot_id, 0.0), 0)
	if effect.travels or effect.is_flying:
		_shots.show_side()
	var ahead := Vector2(target.facing if target != null else 1.0, 0)
	var shot := _fx.play(cue.id, at, target.get_scale_factor() if target != null else 1.0, at + ahead, cue.asked_seconds, target)
	if cue.color.a > 0.0:
		shot.colors = FxPalette.make(cue.color)
	if effect.flash > 0.0:
		_screen_fx.flash(shot.colors[FxPalette.CORE], effect.flash)
	for shake: Vector2 in effect.shakes:
		_later.append([cue.start + shake.x / shot.pace, _camera.shake.bind(shake.y)])
	if effect.is_on_stage():
		# With where it comes from or goes to.
		var far := shot.place.x + (shot.side * shot.reach * StageFx.UNIT * shot.size if effect.travels else 0.0)
		var involved: Array[StageActor] = [target]
		_shots.follow_action(involved if target != null else _get_troupe(), far)
	if target != null and effect.kills_sec > 0.0:
		_later.append([cue.start + effect.seizes_sec / shot.pace, _show_dying.bind(target, &"act.shock")])
		_later.append([cue.start + effect.kills_sec / shot.pace, _show_dying.bind(target, &"act.fall")])
	if effect.eyes_id != &"":
		_change_eyes(cue, target, shot)
	elif target != null and effect.mood != &"":
		target.set_mood(effect.mood)


# The camera goes into the face, the eyes change and the face with them, and
# it comes back.
func _change_eyes(cue: ScreenplayCue, target: StageActor, shot: FxShot) -> void:
	const BACK_SEC: float = 0.9
	_later.append([cue.start + FxEyes.get_change_sec(shot.seconds), func() -> void:
		target.puppet.set_eyes(shot.effect.eyes_id)
		target.set_mood(shot.effect.mood)])
	if not shot.is_brief:
		_shots.look_into(target)
		_later.append([cue.start + shot.seconds - BACK_SEC, _shots.leave_face])


func _play_steps() -> void:
	if time < _step_at:
		return
	for actor: StageActor in _cast.values():
		var step_sec := actor.get_step_sec()
		if step_sec > 0.0 and not actor.is_speaking():
			_step_at = time + step_sec
			Sound.play(&"footstep")
			return


# --- The cast ---

func _get_actor(actor_name: String) -> StageActor:
	if _cast.has(actor_name):
		return _cast[actor_name]
	return _add_actor(actor_name, _performers.get(actor_name, timeline.get_actor(actor_name)))


func _add_actor(actor_name: String, performer: ScreenplayActor) -> StageActor:
	var actor := StageActor.new(performer, _get_time)
	actor.puppet.move_speed = _play.get_move_speed()
	if ScreenplayMounts.is_horse(performer) and timeline.is_saddled(actor_name):
		actor.puppet.set_saddled(true)
	_troupe.add_child(actor)
	_cast[actor_name] = actor
	_performers[actor_name] = performer
	_show_marks(actor_name, actor)
	return actor


# Somebody has come to a horse: from now on the two are one.
func _mount(cue: ScreenplayCue) -> void:
	var person := _get_actor(cue.actor)
	var horse := _get_actor(cue.horse_name)
	_dismiss(cue.horse_name)
	var rider := _change_actor(cue.actor, cue.becomes)
	rider.place(horse.position.x, horse.facing)
	rider.puppet.take_pair(horse.puppet, person.puppet)
	rider.puppet.perform(cue, -1.0)
	_shots.replace(horse, rider)
	_shots.show_everyone(_get_troupe())


# And two again.
func _dismount(cue: ScreenplayCue) -> void:
	var rider := _get_actor(cue.actor)
	var person := _change_actor(cue.actor, cue.becomes)
	person.place(rider.position.x, rider.facing)
	person.puppet.take_motion(rider.puppet.get_rider_motion())
	var horse := _add_actor(cue.horse_name, timeline.get_actor(cue.horse_name))
	horse.place(rider.position.x, rider.facing)
	horse.puppet.take_horse(rider.puppet)
	_troupe.move_child(horse, 0)
	_troupe.move_child(person, -1)


# `actor_name` is somebody else to look at from now on.
func _change_actor(actor_name: String, performer: ScreenplayActor) -> StageActor:
	var old := _cast[actor_name]
	_dismiss(actor_name)
	var actor := _add_actor(actor_name, performer)
	actor.take_face(old)
	if _speaker == old:
		_speaker = actor
	_turning.erase(old)
	_shots.replace(old, actor)
	return actor


func _find_actor(actor_name: String) -> StageActor:
	return _cast.get(actor_name)


func _get_troupe() -> Array[StageActor]:
	var troupe: Array[StageActor] = []
	troupe.assign(_cast.values())
	return troupe


func _dismiss(actor_name: String) -> void:
	if _cast.has(actor_name):
		# Kept until the scene changes: a blow planned earlier may still name it.
		var gone := _cast[actor_name]
		gone.visible = false
		_cast.erase(actor_name)
		for other: String in _cast.keys():
			if _cast[other].get_bearer() == gone:
				_dismiss(other)


func _turn_to_company(actor: StageActor) -> void:
	if not is_instance_valid(actor):
		return
	var nearest: StageActor
	for other: StageActor in _get_troupe():
		if other != actor and not other.is_walking_out() and (nearest == null or absf(other.get_mark_x() - actor.position.x) < absf(nearest.get_mark_x() - actor.position.x)):
			nearest = other
	if nearest != null:
		actor.glance_toward(nearest.get_mark_x())


func _get_time() -> float:
	return time


func _get_voice_seconds(cue: ScreenplayCue) -> float:
	var stream: AudioStream = _voices.get(cue)
	return stream.get_length() if stream != null else 0.0


# Darker toward the bottom, so subtitles read over any ground.
func _draw_shade() -> void:
	var top := _shade.size.y * 0.66
	var dark := Color(0.05, 0.04, 0.09, 0.62)
	_shade.draw_polygon(PackedVector2Array([Vector2(0, top), Vector2(_shade.size.x, top), _shade.size, Vector2(0, _shade.size.y)]), PackedColorArray([Color(dark, 0), Color(dark, 0), dark, dark]))
