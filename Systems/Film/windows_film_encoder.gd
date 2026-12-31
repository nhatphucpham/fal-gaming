class_name WindowsFilmEncoder
extends FilmEncoder
## Films on Windows, with the encoders Windows brings (WindowsFilmWriter).

## Of 100. In a night of rain, a crowd and a fight at 1080p this keeps 45 dB
## at 25 Mbit/s, where the bit rate alone kept 40 dB.
const QUALITY: int = 90
## How long another program, like a virus scanner, may hold the finished film
## before it is copied instead of renamed.
const NAMING_MSEC: int = 5000

var _writer := WindowsFilmWriter.new()
var _title: String = ""
var _part: String = ""
var _is_naming: bool = false
var _naming_since_msec: int = 0


func start(title: String, size: Vector2i, fps: int) -> void:
	_title = title
	_part = FilmFiles.make_part_path(title)
	if _part == "":
		problem = "cannot make %s" % FilmFiles.get_folder()
		return
	problem = _writer.open(_part, size.x, size.y, fps, SOUND_RATE, get_bits_per_sec(size, fps), QUALITY)


func add_frame(i420: PackedByteArray) -> void:
	problem = _writer.add_frame(i420)


func add_sound(samples: PackedByteArray) -> void:
	problem = _writer.add_sound(samples)


func finish() -> void:
	problem = _writer.close()
	if problem != "":
		return
	_is_naming = true
	_naming_since_msec = Time.get_ticks_msec()


func is_busy() -> bool:
	if not _is_naming:
		return false
	var target := FilmFiles.make_path(_title)
	if target != "" and DirAccess.rename_absolute(_part, target) == OK:
		_keep(target)
	elif not FileAccess.file_exists(_part):
		_is_naming = false
		problem = "the finished film is gone: %s" % _part
	elif Time.get_ticks_msec() - _naming_since_msec >= NAMING_MSEC:
		_copy(target)
	return _is_naming


func cancel() -> void:
	# Letting go of the writer closes the file, so it can be removed.
	_writer = null
	if _is_naming:
		# Complete, only without its name yet: the app may be closing.
		_keep(_part)
	FilmFiles.remove(_part)


# A film held for reading can still be copied. Failing that it keeps the name
# it has: it is complete, and too much work to lose.
func _copy(target: String) -> void:
	push_warning("Film: another program holds %s, copying it" % _part)
	if target != "" and DirAccess.copy_absolute(_part, target) == OK:
		FilmFiles.remove(_part)
		_keep(target)
	else:
		FilmFiles.remove(target)
		_keep(_part)


func _keep(film: String) -> void:
	_is_naming = false
	_part = ""
	path = film
