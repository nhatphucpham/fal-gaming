@abstract class_name StudioFilm
extends Control
## The film open in the studio: it plays, is looked at anywhere in its time,
## and is changed by changing its script, which stays the only truth. Every
## change is saved at once and can be taken back. What is around the picture
## (StudioScreen) hears of it through the functions at the end.

## How far into a scene a jump goes: out of the fade it opens with, but short
## of its first step, whose sound would be heard while stopped.
const SCENE_LOOK_SEC: float = StageView.SCENE_FADE_SEC - 0.02
const SCENE_END_MARGIN_SEC: float = 0.01
## Of each frame, for performing a scene up to the moment looked at.
const LOOK_BUDGET_MSEC: float = 10.0

var stage := StageView.new()
var file_name: String = ""
## The script as written, and as read.
var source: String = ""
var screenplay: Screenplay
## While a script is read.
var is_opening: bool = false

var _picture := StagePicture.new(stage)
var _outline: FilmOutline
var _voice: VoiceService
var _voices := FilmVoices.new()
## The script before each change made here, and after each one taken back,
## the latest last.
var _undo: Array[String] = []
var _redo: Array[String] = []
var _is_ready_to_play: bool = false
## Some voices are not in the film yet, see _take_late_voices().
var _has_late_voices: bool = false
## Where the script being opened goes once it is ready.
var _next_scene: int = -1
var _plays_next: bool = false
## A change is half made: what is chosen is not known yet.
var _is_cutting: bool = false
## Whether the film goes on when the hand lets go of the ruler.
var _plays_after_look: bool = false
## Where the hand on the ruler is, looked at as soon as there is time; NAN
## for nowhere new.
var _look_at: float = NAN
var _is_hand_on_ruler: bool = false


func _init() -> void:
	_voices.changed.connect(_on_voices_changed)


func _exit_tree() -> void:
	AppLifecycleService.hold_full_frame_rate(self, false)


func _process(_delta: float) -> void:
	if stage.is_seeking() or not is_nan(_look_at):
		_go_on_looking(LOOK_BUDGET_MSEC)
	elif stage.is_playing:
		_show_time()
	_wake()


# Only while something moves.
func _wake() -> void:
	set_process(stage.is_playing or stage.is_seeking() or not is_nan(_look_at))


# --- Opening ---

func open_file(new_name: String) -> void:
	file_name = new_name
	_forget_changes()
	_open_source(ScreenplayShelf.read(new_name))


## Saves `text` as a new script on this device and opens it.
func add_script(text: String) -> void:
	file_name = ScreenplayShelf.make_new_name()
	ScreenplayShelf.save(file_name, text)
	_forget_changes()
	_open_source(text)


# Shows the poster, or the scene `next_scene` when it is not below 0.
func _open_source(text: String, next_scene: int = -1, plays_next: bool = false) -> void:
	source = text
	_next_scene = next_scene
	_plays_next = plays_next
	screenplay = ScreenplayParser.parse(text)
	_is_ready_to_play = false
	_look_at = NAN
	is_opening = true
	stage.pause()
	_show_film(null)
	if not screenplay.is_valid():
		is_opening = false
		_voices.clear()
		_show_problems()
		return
	# The film is there at once, silent where a voice is still to be made.
	_voices.follow(screenplay, _voice)
	_has_late_voices = false
	stage.open(screenplay, _voices.pick())
	_is_ready_to_play = true
	is_opening = false
	stage.show_poster()
	_say("")
	_say_voices()
	_show_film(stage.timeline)
	if next_scene >= 0 and next_scene < _outline.scenes.size():
		go_to_scene(_outline.scenes[next_scene].line)
		if _plays_next:
			toggle_play()


# Shows a script at once, in the voices it has; those it lacks come later.
func _restage(text: String) -> void:
	source = text
	screenplay = ScreenplayParser.parse(text)
	_voices.follow(screenplay, _voice)
	_has_late_voices = false
	stage.open(screenplay, _voices.pick())
	_show_film(stage.timeline, true)


# --- Voices ---

func _on_voices_changed() -> void:
	if not _is_ready_to_play:
		return
	_take_voices()
	_on_voices_shown(stage.timeline)
	_say_voices()


# Each voice joins the film as it comes, also while it plays: with it the line
# gets its real length. Nothing moves under a hand.
func _take_voices() -> void:
	_has_late_voices = true
	if stage.is_seeking() or not is_nan(_look_at) or _is_hand_on_ruler or _is_timeline_held():
		return
	var plan := stage.timeline
	_has_late_voices = not stage.take_voices(_voices.pick())
	if stage.timeline != plan:
		_outline = FilmOutline.new(stage.timeline)


# Those of lines before the moment shown wait until the film goes on from
# there, which has to be performed again then.
func _take_late_voices() -> void:
	if not _has_late_voices:
		return
	var moment := StageMoment.new(source, stage.timeline, stage.time) if stage.time > 0.0 else null
	stage.rewind()
	_take_voices()
	_on_voices_shown(stage.timeline)
	if moment != null:
		stage.seek(moment.find_in(source, stage.timeline))


func _say_voices() -> void:
	var count := _voices.count_ready()
	var line_count := _voices.count_lines()
	if _voices.is_making():
		_say_progress(tr("STUDIO_VOICING_FORMAT") % [count, line_count])
	elif count == line_count:
		_say_progress("")
	else:
		_say_silent("%s. %s" % [tr("STUDIO_VOICED_FORMAT") % [count, line_count], SettingsSheet.invite(_voice)])


# --- Playing ---

## Starts, pauses or replays the performance.
func toggle_play() -> void:
	if not _is_ready_to_play:
		return
	_settle()
	_let_go()
	if stage.is_playing:
		stage.pause()
	else:
		if stage.time <= 0.0 or stage.time >= stage.timeline.total_seconds:
			stage.rewind()
		_take_late_voices()
		stage.play()
	_update_playing()


## Goes to the start of the scene a line of the script is in, and goes on
## playing if it was.
func go_to_scene(line_number: int) -> void:
	if not _is_ready_to_play:
		return
	_settle()
	_let_go()
	var was_playing := stage.is_playing
	if _has_late_voices:
		stage.rewind()
		_take_late_voices()
	stage.seek_scene(line_number)
	# One moment of the scene, so that it is seen while stopped.
	stage.play()
	var scene := _outline.scenes[_outline.find_at(stage.time)]
	stage.advance(minf(SCENE_LOOK_SEC, scene.end - scene.start - SCENE_END_MARGIN_SEC))
	if not was_playing:
		stage.pause()
	_update_playing()
	_show_time()


## The scene before (-1) or after (1) the one shown. Before the first is its
## own beginning; after the last there is nothing.
func step_scene(by: int) -> void:
	if not _is_ready_to_play:
		return
	_settle()
	var index := maxi(0, _outline.find_at(stage.time) + by)
	if index < _outline.scenes.size():
		go_to_scene(_outline.scenes[index].line)


## Shows the film at `time`: the clock and the playhead at once, the picture
## as soon as the scene is performed that far. `is_final` is false while the
## hand is down; then the film goes on if it was playing.
func look_at_time(time: float, is_final: bool = true) -> void:
	if not _is_ready_to_play:
		return
	_let_go()
	if stage.is_playing:
		stage.pause()
		_update_playing()
		_plays_after_look = true
	_look_at = time
	# At once: a change of its size would empty the picture.
	_picture.hold(true)
	_is_hand_on_ruler = not is_final
	_on_time_shown(time, true)
	_wake()


# A picture on its way is finished before one of an earlier moment is begun,
# so that a hand that goes on moving sees something.
func _go_on_looking(budget_msec: float) -> void:
	if not is_nan(_look_at) and (not stage.is_seeking() or _look_at >= stage.time):
		stage.start_seek(_look_at, true)
		_look_at = NAN
	_picture.hold(not stage.go_on_seeking(budget_msec))
	if stage.is_seeking() or not is_nan(_look_at) or _is_hand_on_ruler:
		return
	_show_time(false)
	if _plays_after_look:
		_plays_after_look = false
		toggle_play()


# Before anything that begins with the moment shown.
func _settle() -> void:
	_is_hand_on_ruler = false
	_plays_after_look = false
	while stage.is_seeking() or not is_nan(_look_at):
		_go_on_looking(INF)


func _pause() -> void:
	_plays_next = false
	_settle()
	stage.pause()
	_update_playing()


func _replay() -> void:
	if _is_ready_to_play:
		stage.rewind()
		toggle_play()


func _update_playing() -> void:
	if not stage.is_seeking() and is_nan(_look_at):
		_picture.hold(false)
	_on_playing_changed()
	_wake()
	# Film motion needs every frame; a paused stage needs none.
	AppLifecycleService.hold_full_frame_rate(self, stage.is_playing)


func _show_time(follows: bool = true) -> void:
	# The stage keeps the time of the film before until the next one opens.
	_on_time_shown(stage.time if _outline != null else 0.0, follows)


# --- Changing ---

## Takes back the last change of the script, at the same moment of the film.
func undo() -> void:
	_step_back(_undo, _redo)


## Makes the last change again that was taken back.
func redo() -> void:
	_step_back(_redo, _undo)


func _step_back(from: Array[String], to: Array[String]) -> void:
	if from.is_empty():
		return
	_settle()
	to.append(source)
	var text: String = from.pop_back()
	ScreenplayShelf.save(file_name, text)
	_on_changes_counted()
	var time := stage.time
	if not _is_ready_to_play or not ScreenplayParser.parse(text).is_valid():
		_open_source(text, _outline.find_at(time) if _outline != null and time > 0.0 else -1)
		return
	var moment := StageMoment.new(source, stage.timeline, time)
	_restage(text)
	_return_to(moment.find_in(source, stage.timeline) if time > 0.0 else 0.0)
	_say("")


# Saves a changed script and keeps the one before for undo().
func _keep_change(text: String) -> void:
	if text == source:
		return
	_undo.append(source)
	if _undo.size() > ScreenplayDraft.MAX_UNDO:
		_undo.pop_front()
	_redo.clear()
	_on_changes_counted()
	ScreenplayShelf.save(file_name, text)


func _forget_changes() -> void:
	_undo.clear()
	_redo.clear()
	_on_changes_counted()


# Several changes that are one to whoever made them.
func _change_at_once(change: Callable) -> void:
	var count := _undo.size()
	change.call()
	while _undo.size() > count + 1:
		_undo.pop_back()


# Shows a film just restaged at `time`, stopped; 0 is the poster.
func _return_to(time: float) -> void:
	if time > 0.0:
		stage.seek(time)
	else:
		stage.show_poster()
	_update_playing()
	_show_time(false)


# Changes the script by `change`, which returns the line (from 0) of the step
# to be chosen, and shows the film at the time it was at. Returns whether
# anything changed.
func _cut(change: Callable) -> bool:
	if not _is_ready_to_play:
		return false
	_is_cutting = true
	_settle()
	var time := stage.time
	var is_changed := _write_change(change)
	_is_cutting = false
	if is_changed:
		_return_to(time)
		_say("")
	else:
		_show_time(false)
	return is_changed


func _write_change(change: Callable) -> bool:
	var draft := ScreenplayDraft.new(source)
	var line: int = change.call(draft)
	var text := draft.get_text()
	if text == source:
		return false
	if not draft.play.is_valid():
		_say(tr("STUDIO_CANNOT_CUT") if draft.play.problems.is_empty() else draft.play.problems[0], true)
		return false
	_pause()
	_keep_change(text)
	_restage(text)
	_choose_line(line + 1)
	return true


# --- What is around the picture ---

func _show_film(plan: StageTimeline, is_changed: bool = false) -> void:
	_outline = FilmOutline.new(plan) if plan != null else null
	# Not the film before, under the problems of this one.
	_picture.visible = plan != null
	_on_film_shown(plan, is_changed)
	_update_playing()


## Null for none. `is_changed`: the same film, a little different.
@abstract func _on_film_shown(plan: StageTimeline, is_changed: bool) -> void


## More voices are there; `plan` may be another one, of the same cues.
@abstract func _on_voices_shown(plan: StageTimeline) -> void


## A step or a scene is being dragged along the time.
@abstract func _is_timeline_held() -> bool


## The view of the timeline goes along when `follows`.
@abstract func _on_time_shown(time: float, follows: bool) -> void


@abstract func _on_playing_changed() -> void


## There is more or less to take back or to make again.
@abstract func _on_changes_counted() -> void


## Whoever is held on the picture is let go.
@abstract func _let_go() -> void


## The step of a line (from 1) is what is worked on now; 0 for none.
@abstract func _choose_line(line_number: int) -> void


@abstract func _say(text: String, is_problem: bool = false) -> void


## How far the voices are, "" when they are done: gives way to anything else
## that is said.
@abstract func _say_progress(text: String) -> void


## Why lines are silent.
@abstract func _say_silent(text: String) -> void


@abstract func _show_problems() -> void
