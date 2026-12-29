class_name WindowsFilmEncoder
extends FilmEncoder
## Films on Windows, with the encoders Windows brings (WindowsFilmWriter).

## Of 100. In a night of rain, a crowd and a fight at 1080p this keeps 45 dB
## at 25 Mbit/s, where the bit rate alone kept 40 dB.
const QUALITY: int = 90

var _writer := WindowsFilmWriter.new()
var _target: String = ""
var _part: String = ""


func start(title: String, size: Vector2i, fps: int) -> void:
	_target = FilmFiles.make_path(title)
	if _target == "":
		problem = "cannot make %s" % FilmFiles.get_folder()
		return
	_part = FilmFiles.get_part_path(_target)
	problem = _writer.open(_part, size.x, size.y, fps, SOUND_RATE, get_bits_per_sec(size, fps), QUALITY)


func add_frame(i420: PackedByteArray) -> void:
	problem = _writer.add_frame(i420)


func add_sound(samples: PackedByteArray) -> void:
	problem = _writer.add_sound(samples)


func finish() -> void:
	problem = _writer.close()
	if problem != "":
		return
	var error := DirAccess.rename_absolute(_part, _target)
	if error != OK:
		problem = "cannot name the film: %s" % error_string(error)
		return
	path = _target


func cancel() -> void:
	# Letting go of the writer closes the file, so it can be removed.
	_writer = null
	FilmFiles.remove(_part)
