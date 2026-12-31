extends SceneTree
## Films a screenplay the way the app's own "Xuất phim" does, without a
## hand on the page: for Tools/film_job.py, and to check a machine. It needs
## a screen to draw on. An empty folder means the one the app uses.
## [codeblock]
## godot --path . --script res://Tools/export_film.gd -- script.txt folder 720 [job]
## [/codeblock]
## `--studio-voices` anywhere has ElevenLabs lines read, which costs credits;
## without it a stand-in reads those not bought yet.
## Exits with 1 when the film was not made. With `job`, a folder, it writes
## how far it is to state.json there and stops once a file named "stop" is.
## The window says what it is (Tools/film_window.gd) and asks before it closes;
## with `job` there is none on Windows. One film at a time on a computer.

## Loaded only once the window is hidden, and so named nowhere as a type.
const MAKER: String = "res://Tools/film_maker.gd"
const JOB_ARGUMENTS: int = 4

var _is_hidden: bool = false


func _init() -> void:
	var arguments := Array(OS.get_cmdline_user_args()).filter(func(argument: String) -> bool: return not argument.begins_with("--"))
	if arguments.size() >= JOB_ARGUMENTS:
		_is_hidden = _hide()


func _initialize() -> void:
	root.add_child((load(MAKER) as GDScript).new(_is_hidden))


# A job films out of the person's way: without a window on Windows, where the
# app's own page shows it, and minimized elsewhere. True when none is left.
func _hide() -> bool:
	# Then nothing is drawn but the film.
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_MINIMIZED)
	return FilmTools.hide_window(DisplayServer.window_get_native_handle(DisplayServer.WINDOW_HANDLE))
