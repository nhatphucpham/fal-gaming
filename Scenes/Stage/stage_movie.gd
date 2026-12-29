extends Control
## Films a screenplay: started by Tools/render_screenplay.py in Godot's
## Movie Maker mode with this scene, it plays the script given on the
## command line once, filling the frame, and quits. With `--list-voices
## <file>` it instead writes the frame size and the voice requests of the
## script as JSON and quits; with `--studio-voices` too, those of ElevenLabs
## voices as they are, not their stand-ins. `--oversampling <times>` (1 or 2) draws that
## many times larger and shrinks, for smooth outlines. Voices come from the
## bundled lines and the voice cache only; nothing is fetched here.
## [codeblock]
## godot --path . --write-movie film.avi --fixed-fps 30 res://Scenes/Stage/stage_movie.tscn -- script.txt
## [/codeblock]

const LIST_FLAG: String = "--list-voices"
const STUDIO_FLAG: String = "--studio-voices"
const OVERSAMPLING_FLAG: String = "--oversampling"

@onready var _voice: VoiceService = get_node("/root/Voice")


func _ready() -> void:
	var arguments := OS.get_cmdline_user_args()
	if arguments.is_empty():
		_give_up("Stage: no screenplay file given after --")
		return
	var source := FileAccess.get_file_as_string(arguments[0])
	var screenplay := ScreenplayParser.parse(source)
	if not screenplay.is_valid():
		for problem: String in screenplay.problems:
			printerr(problem)
		_give_up("Stage: cannot film %s" % arguments[0])
		return
	if arguments.size() >= 3 and arguments[1] == LIST_FLAG:
		_write_list(screenplay, arguments[2], arguments.has(STUDIO_FLAG))
		get_tree().quit()
		return
	var times := StagePicture.SHARPNESS
	if arguments.size() >= 3 and arguments[1] == OVERSAMPLING_FLAG:
		times = maxf(1.0, arguments[2].to_float())
	_film(screenplay, times)


# Runs before the stage's own, a child of this one.
func _process(_delta: float) -> void:
	IdleTicks.film_picture = Engine.get_process_frames()


func _film(screenplay: Screenplay, oversampling: float) -> void:
	_voice.enabled = false
	Audio.set_muted(false)
	get_window().content_scale_size = screenplay.get_frame_size()
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var stage := StageView.new()
	var picture := StagePicture.new(stage, oversampling, FilmExport.MAX_DRAWN_PIXELS)
	picture.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(picture)
	var voices := await ScreenplayCasting.gather(screenplay, _voice)
	# One frame, so the stage has its size.
	await get_tree().process_frame
	# Sounds repeat by the film's time, not by how fast it renders.
	Audio.clock_msec = func() -> int: return int(stage.time * 1000.0)
	stage.open(screenplay, voices)
	print("Stage: %.1f s, %d of %d lines voiced" % [stage.timeline.total_seconds, voices.size(), screenplay.get_spoken_cues().size()])
	stage.play()
	await stage.finished
	get_tree().quit()


func _write_list(screenplay: Screenplay, path: String, buys: bool) -> void:
	var frame := screenplay.get_frame_size()
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		_give_up("Stage: cannot write %s" % path)
		return
	file.store_string(JSON.stringify({
		"width": frame.x, "height": frame.y, "title": screenplay.title, "cache_dir": ProjectSettings.globalize_path(_voice.cache_dir),
		"bundled_dir": ProjectSettings.globalize_path(VoiceService.BUNDLED_DIR), "sample_rate": _voice.sample_rate, "base_url": _voice.base_url,
		"voices": ScreenplayCasting.list_requests(screenplay, _voice, buys),
	}))


func _give_up(message: String) -> void:
	printerr(message)
	get_tree().quit(1)
