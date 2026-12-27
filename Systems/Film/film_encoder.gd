class_name FilmEncoder
extends RefCounted
## Turns the pictures and the sound of a film into a video file. This is
## what they have in common; make() gives the one that works here:
## WindowsFilmEncoder, WebFilmEncoder or FfmpegFilmEncoder. After every
## step wait while is_busy(), then look at `problem`. (No step is a
## coroutine: Godot 4.7.2 crashes on what an overriding coroutine returns
## when the method it overrides is not one.)
## [codeblock]
## var encoder := FilmEncoder.make()
## encoder.start("Phim", Vector2i(1080, 1920), 30)
## encoder.add_frame(FilmTools.to_i420(...))
## encoder.add_sound(samples)
## encoder.finish()
## while encoder.is_busy():
##     await get_tree().process_frame
## [/codeblock]

## Samples a second of the sound given to add_sound(), 16-bit stereo.
const SOUND_RATE: int = 48000
## Bits a pixel, about 12 Mbit/s at 1080p: a site that takes the film
## encodes it again, so it should lose little here.
const BITS_PER_PIXEL: float = 0.2

## The technical reason the film failed; empty while all is well.
var problem: String = ""
## The finished file; empty where there is none on a disk (the web).
var path: String = ""


## The encoder for this device; null when it has none.
static func make() -> FilmEncoder:
	if OS.has_feature("web"):
		return WebFilmEncoder.new() if WebFilmEncoder.is_available() else null
	if WindowsFilmWriter.is_available():
		return WindowsFilmEncoder.new()
	if not OS.has_feature("mobile") and FfmpegFilmEncoder.is_available():
		return FfmpegFilmEncoder.new()
	return null


static func get_bits_per_sec(size: Vector2i, fps: int) -> int:
	return int(size.x * size.y * fps * BITS_PER_PIXEL)


## Begins a film of `size` pixels, both even.
func start(_title: String, _size: Vector2i, _fps: int) -> void:
	pass


## True while it cannot take more, or is not done with finish(): wait a
## frame and ask again, since asking is what moves some of them on.
func is_busy() -> bool:
	return false


## The next picture, as FilmTools.to_i420() makes it.
func add_frame(_i420: PackedByteArray) -> void:
	pass


## The sound that goes with the pictures so far.
func add_sound(_samples: PackedByteArray) -> void:
	pass


## Completes the file.
func finish() -> void:
	pass


## Gives up and leaves no unfinished file behind. A finished one stays on
## the disk; a web page lets go of it.
func cancel() -> void:
	pass


## Lets the person see the finished film, or keep it: opens it, or asks a
## phone where to save it. On the web only from a tap.
func open() -> void:
	if path != "":
		OS.shell_open(path)


## Shows the finished film in its folder; on the web downloads it.
func reveal() -> void:
	if path != "":
		OS.shell_show_in_file_manager(path)
