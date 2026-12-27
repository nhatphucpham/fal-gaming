class_name WebFilmEncoder
extends FilmEncoder
## Films in a browser, with the browser's own encoders (WebCodecs). The
## work is done by film_page.js, which this puts into the page as
## `window.falemagFilm`; the film stays in the page's memory until open()
## or reveal() hands it over.

const PAGE_PATH: String = "res://Systems/Film/film_page.js"
## Pictures the browser may still have to encode before is_busy().
const MAX_BACKLOG: int = 4

var _page: JavaScriptObject


## Whether this browser can encode video at all (iPhones from iOS 16.4).
static func is_available() -> bool:
	return bool(JavaScriptBridge.eval("typeof VideoEncoder !== 'undefined' && typeof VideoFrame !== 'undefined'", true))


func start(title: String, size: Vector2i, fps: int) -> void:
	JavaScriptBridge.eval(FileAccess.get_file_as_string(PAGE_PATH), true)
	_page = JavaScriptBridge.get_interface("falemagFilm")
	if _page == null:
		problem = "the page has no film maker"
		return
	_page.start(FilmFiles.make_name(title), size.x, size.y, fps, SOUND_RATE, get_bits_per_sec(size, fps))


func is_busy() -> bool:
	if _page == null:
		return false
	problem = _page.problem
	if problem != "":
		return false
	return _page.state == "starting" or _page.state == "finishing" or int(_page.getBacklog()) >= MAX_BACKLOG


func add_frame(i420: PackedByteArray) -> void:
	FilmTools.give_page("addFrame", i420)
	problem = _page.problem


func add_sound(samples: PackedByteArray) -> void:
	FilmTools.give_page("addSound", samples)
	problem = _page.problem


func finish() -> void:
	_page.finish()


func cancel() -> void:
	if _page != null:
		_page.cancel()


func open() -> void:
	_page.share()


func reveal() -> void:
	_page.download()

