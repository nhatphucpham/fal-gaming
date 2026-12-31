class_name FfmpegFilmEncoder
extends FilmEncoder
## Films on Linux and macOS, with the `ffmpeg` found on the PATH: pictures
## go down a pipe into a silent video, the sound into a file beside it, and
## once finish() is called the two are joined.

const PROGRAM: String = "ffmpeg"

static var _is_found: int = -1

var _title: String = ""
var _picture_path: String = ""
var _sound_path: String = ""
var _pipe: FileAccess
var _process_id: int = -1
var _sound: FileAccess
var _is_finishing: bool = false


static func is_available() -> bool:
	if _is_found < 0:
		_is_found = 1 if OS.execute(PROGRAM, ["-version"]) == 0 else 0
	return _is_found == 1


func start(title: String, size: Vector2i, fps: int) -> void:
	_title = title
	_picture_path = FilmFiles.make_part_path(title)
	if _picture_path == "":
		problem = "cannot make %s" % FilmFiles.get_folder()
		return
	_sound_path = _picture_path.get_basename() + ".pcm"
	_sound = FileAccess.open(_sound_path, FileAccess.WRITE)
	if _sound == null:
		problem = "cannot write %s" % _sound_path
		return
	var started := OS.execute_with_pipe(PROGRAM, [
		"-y", "-loglevel", "error", "-f", "rawvideo", "-pix_fmt", "yuv420p", "-s", "%dx%d" % [size.x, size.y], "-r", str(fps), "-i", "-",
		"-c:v", "libx264", "-preset", "slow", "-tune", "animation", "-crf", "12", "-aq-mode", "3", "-refs", "4", "-pix_fmt", "yuv420p",
		"-color_range", "tv", "-colorspace", "bt709", "-color_primaries", "bt709", "-color_trc", "bt709", _picture_path])
	if started.is_empty():
		problem = "%s did not start" % PROGRAM
		return
	_pipe = started["stdio"]
	_process_id = started["pid"]


func add_frame(i420: PackedByteArray) -> void:
	# A write to a pipe nobody reads any more would end the app.
	if not OS.is_process_running(_process_id) or not _pipe.store_buffer(i420):
		problem = "%s stopped" % PROGRAM


func add_sound(samples: PackedByteArray) -> void:
	if not _sound.store_buffer(samples):
		problem = "the disk is full"


func finish() -> void:
	_close()
	_is_finishing = true


func is_busy() -> bool:
	if not _is_finishing:
		return false
	if OS.is_process_running(_process_id):
		return true
	_is_finishing = false
	_join()
	return false


func cancel() -> void:
	if _process_id > 0 and OS.is_process_running(_process_id):
		OS.kill(_process_id)
	_is_finishing = false
	_close()
	_remove_parts()


func _join() -> void:
	var made := OS.get_process_exit_code(_process_id)
	# Another program may get this number from now on.
	_process_id = -1
	if made != 0:
		problem = "%s could not finish the pictures" % PROGRAM
		return
	var target := FilmFiles.make_path(_title)
	var said: Array = []
	var code := OS.execute(PROGRAM, [
		"-y", "-loglevel", "error", "-i", _picture_path, "-f", "s16le", "-ar", str(SOUND_RATE), "-ac", "2", "-i", _sound_path,
		"-c:v", "copy", "-c:a", "aac", "-b:a", "192k", "-movflags", "+faststart", target], said, true)
	_remove_parts()
	if code != 0:
		FilmFiles.remove(target)
		problem = "%s could not add the sound: %s" % [PROGRAM, "".join(said).strip_edges()]
		return
	path = target


func _close() -> void:
	for file: FileAccess in [_pipe, _sound]:
		if file != null:
			file.close()


func _remove_parts() -> void:
	FilmFiles.remove(_picture_path)
	FilmFiles.remove(_sound_path)
