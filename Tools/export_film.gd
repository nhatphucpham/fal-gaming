extends SceneTree
## Films a screenplay the way the app's own "Xuất phim" does, without a
## hand on the page, to check it on a machine. It needs a screen to draw on:
## [codeblock]
## godot --path . --script res://Tools/export_film.gd -- script.txt folder 720
## [/codeblock]
## Exits with 1 when the film was not made.


func _initialize() -> void:
	await process_frame
	var arguments := OS.get_cmdline_user_args()
	if arguments.size() < 3:
		_end("give a screenplay, a folder and the pixels of the shorter side")
		return
	var screenplay := ScreenplayParser.parse(FileAccess.get_file_as_string(arguments[0]))
	if not screenplay.is_valid():
		_end("\n".join(screenplay.problems))
		return
	if not FilmExport.is_available():
		_end("no screen or no encoder here")
		return
	var folder := arguments[1]
	FilmFiles.folder = folder if folder.is_absolute_path() else ProjectSettings.globalize_path("res://").path_join(folder)
	var voices := await ScreenplayCasting.gather(screenplay, root.get_node(^"Voice"))
	var film := FilmExport.new()
	root.add_child(film)
	var started := Time.get_ticks_msec()
	film.failed.connect(_end)
	film.finished.connect(func() -> void:
		print("Film: %s in %.1f s, %d lines voiced" % [film.encoder.path, (Time.get_ticks_msec() - started) / 1000.0, voices.size()])
		quit())
	film.start(screenplay, voices, int(arguments[2]))


func _end(problem: String) -> void:
	printerr("Film: %s" % problem)
	quit(1)
