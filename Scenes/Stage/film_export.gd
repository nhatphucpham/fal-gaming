class_name FilmExport
extends Node
## Films a screenplay inside the running app: a stage of its own in a
## SubViewport, stepped one film frame at a time, its pictures and its
## sound given to the device's FilmEncoder. A slow device takes longer and
## makes the same film. Add it to the tree, then start().
## [codeblock]
## var film := FilmExport.new()
## add_child(film)
## film.finished.connect(func() -> void: film.encoder.open())
## film.start(screenplay, voices, 1080)
## [/codeblock]

signal progressed(share: float)
signal finished()
## `reason` is technical, for a log or small print.
signal failed(reason: String)
## The person asked for it to stop from another window of the app.
signal stop_asked()

const FPS: int = 30
## Pictures a second to choose from.
const RATES: Array[int] = [FPS, 60]
## Room to draw a 4K film twice as large. No side passes the 8192 pixels a
## picture may have on old graphics cards.
const MAX_DRAWN_PIXELS: float = 7680.0 * 4320.0
## How often progressed is emitted, in film frames.
const PROGRESS_FRAMES: int = 6
## Before this much is filmed, the time left is anyone's guess.
const FIRST_GUESS_SHARE: float = 0.04

var encoder: FilmEncoder
var stage: StageView

var _viewport: SubViewport
var _sound: FilmSound
var _fps: int = FPS
var _is_running: bool = false
var _frame_count: int = 0
var _sample_count: int = 0
var _started_msec: int = 0
var _turn: FilmTurn
var _old_vsync: DisplayServer.VSyncMode


## Whether this device can make films at all.
static func is_available() -> bool:
	return DisplayServer.get_name() != "headless" and FilmEncoder.make() != null


## The film's pixels when its shorter side has `short_side`, both even.
static func get_film_size(screenplay: Screenplay, short_side: int) -> Vector2i:
	var frame := screenplay.get_frame_size()
	var scale := float(short_side) / mini(frame.x, frame.y)
	return Vector2i(roundi(frame.x * scale / 2.0) * 2, roundi(frame.y * scale / 2.0) * 2)


func _process(_delta: float) -> void:
	if _turn != null and _turn.is_stop_asked():
		set_process(false)
		stop_asked.emit()


func _exit_tree() -> void:
	cancel()
	_release_turn()
	if encoder != null:
		# Frees a finished film the page still holds.
		encoder.cancel()


## Takes this computer's turn to film, held until the film is over or this
## node is gone; false while another film is made (FilmTurn.look() says
## which). start() does it too: call it first when there are voices to make.
func take_turn(title: String) -> bool:
	if _turn == null and not OS.has_feature("web"):
		_turn = FilmTurn.take(title)
	return _turn != null or OS.has_feature("web")


## Makes the film at `fps` pictures a second, one of RATES; ends with
## finished or failed, unless cancelled.
func start(screenplay: Screenplay, voices: Dictionary[ScreenplayCue, AudioStream], short_side: int, fps: int = FPS) -> void:
	assert(not _is_running, "Film: already filming")
	assert(fps in RATES, "Film: the sound has no whole number of samples a picture")
	_is_running = true
	_fps = fps
	_started_msec = Time.get_ticks_msec()
	_old_vsync = DisplayServer.window_get_vsync_mode()
	if not take_turn(screenplay.title):
		_fail("another film is being made")
		return
	var size := get_film_size(screenplay, short_side)
	encoder = FilmEncoder.make()
	if encoder == null:
		_fail("no encoder on this device")
		return
	_set_stage(screenplay, voices, size)
	AppLifecycleService.hold_full_frame_rate(self, true)
	if not OS.has_feature("web"):
		# As fast as the machine can, not as fast as the screen shows.
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	encoder.start(screenplay.title, size, _fps)
	if not await _is_ready():
		return
	stage.play()
	while stage.is_playing:
		if not await _film_frame(size) or not await _is_ready():
			return
	progressed.emit(1.0)
	# Shown before a finish that may hold the app for a moment.
	await get_tree().process_frame
	if not _is_running:
		return
	encoder.finish()
	if not await _is_ready():
		return
	_clear_stage()
	finished.emit()


## Stops filming and leaves nothing behind. A finished film stays.
func cancel() -> void:
	if not _is_running:
		return
	_clear_stage()
	if encoder != null:
		encoder.cancel()


func is_running() -> bool:
	return _is_running


## What is being filmed, to show meanwhile.
func get_picture() -> Texture2D:
	return _viewport.get_texture() if _viewport != null else null


## How far the film is and how long it still takes, in words.
func describe_progress(share: float) -> String:
	if share >= 1.0:
		return tr("STUDIO_EXPORT_FINISHING")
	if share < FIRST_GUESS_SHARE:
		return tr("STUDIO_EXPORT_FILMING_FORMAT") % int(share * 100.0)
	var gone := (Time.get_ticks_msec() - _started_msec) / 1000.0
	var left := ceili(gone * (1.0 - share) / share)
	return tr("STUDIO_EXPORT_LEFT_FORMAT") % [int(share * 100.0), "%d:%02d" % [left / 60, left % 60]]


# Waits for the encoder; false once the film has failed or was cancelled.
func _is_ready() -> bool:
	while _is_running and encoder.problem == "" and encoder.is_busy():
		await get_tree().process_frame
	if _is_running and encoder.problem != "":
		_fail(encoder.problem)
	return _is_running


# The next picture and its sound, to the encoder; false when cancelled.
func _film_frame(size: Vector2i) -> bool:
	await get_tree().process_frame
	if not _is_running:
		return false
	_step()
	if DisplayServer.window_can_draw():
		await RenderingServer.frame_post_draw
	else:
		# Minimized: the app draws nothing by itself, the film goes on.
		# What the step changed is painted anew only at the end of the app's
		# frame: drawn sooner, a cut shows the old pictures from the new place.
		await get_tree().process_frame
		RenderingServer.force_draw(false)
	if not _is_running:
		return false
	var picture := _viewport.get_texture().get_image()
	if picture == null or picture.is_empty():
		_fail("no picture")
		return false
	if picture.get_format() != Image.FORMAT_RGBA8:
		picture.convert(Image.FORMAT_RGBA8)
	encoder.add_frame(FilmTools.to_i420(picture.get_data(), size.x, size.y))
	_frame_count += 1
	# Whole samples that never drift from the pictures.
	var due := _frame_count * FilmEncoder.SOUND_RATE / _fps
	var samples := _sound.take(due - _sample_count)
	_sample_count = due
	if encoder.problem == "":
		encoder.add_sound(samples)
	if _frame_count % PROGRESS_FRAMES == 0:
		var share := clampf(stage.time / stage.timeline.total_seconds, 0.0, 1.0)
		if _turn != null:
			_turn.tell(share)
		progressed.emit(share)
	return true


# One film frame of the stage, its sounds caught for the film.
func _step() -> void:
	Sound.set_film(_sound)
	IdleTicks.film_picture = _frame_count
	stage.advance(1.0 / _fps)
	IdleTicks.film_picture = -1
	Sound.set_film(null)


func _set_stage(screenplay: Screenplay, voices: Dictionary[ScreenplayCue, AudioStream], size: Vector2i) -> void:
	_frame_count = 0
	_sample_count = 0
	_sound = FilmSound.new()
	_viewport = SubViewport.new()
	_viewport.size = size
	# The stage is laid out in design pixels, whatever it is drawn at.
	_viewport.size_2d_override = screenplay.get_frame_size()
	_viewport.size_2d_override_stretch = true
	_viewport.disable_3d = true
	_viewport.gui_disable_input = true
	_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	stage = StageView.new()
	# Drawn larger and shrunk on the graphics card, for smooth outlines: only
	# the film's own pixels come back from it, which is the slow part.
	var shown := StagePicture.new(stage, StagePicture.SHARPNESS, MAX_DRAWN_PIXELS)
	shown.size = Vector2(screenplay.get_frame_size())
	_viewport.add_child(shown)
	add_child(_viewport)
	# Stepped by _film(), not by the tree, which turns this on as it enters.
	stage.set_process(false)
	stage.open(screenplay, voices)


func _release_turn() -> void:
	if _turn != null:
		_turn.release()
		_turn = null


func _clear_stage() -> void:
	_is_running = false
	_release_turn()
	AppLifecycleService.hold_full_frame_rate(self, false)
	if not OS.has_feature("web"):
		DisplayServer.window_set_vsync_mode(_old_vsync)
	_sound = null
	stage = null
	if _viewport != null:
		_viewport.queue_free()
		_viewport = null


func _fail(reason: String) -> void:
	push_warning("Film: %s" % reason)
	cancel()
	failed.emit(reason)
