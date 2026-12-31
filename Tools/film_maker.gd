extends Node
## Makes the film for Tools/export_film.gd, which says how it is called. Apart
## from it because all the classes a film needs take seconds to load.

const FilmWindow := preload("res://Tools/film_window.gd")
const STATE_FILE: String = "state.json"
const STOP_FILE: String = "stop"
const STUDIO_FLAG: String = "--studio-voices"
const TELL_ATTEMPTS: int = 20

var _job: String = ""
var _film: FilmExport
# Films out of the person's way, without a window.
var _is_hidden: bool
var _window: FilmWindow
var _is_cancelled: bool = false


func _init(is_hidden: bool) -> void:
	_is_hidden = is_hidden


func _ready() -> void:
	await get_tree().process_frame
	# As the app does, for the words in the window.
	TranslationServer.set_locale("vi")
	PropPackShelf.load_all()
	OwnSounds.load_all()
	var arguments := OS.get_cmdline_user_args()
	var buys := arguments.has(STUDIO_FLAG)
	if buys:
		arguments.remove_at(arguments.find(STUDIO_FLAG))
	if arguments.size() < 3:
		_fail("give a screenplay, a folder and the pixels of the shorter side")
		return
	if arguments.size() > 3:
		_job = arguments[3]
	var screenplay := ScreenplayParser.parse(FileAccess.get_file_as_string(arguments[0]))
	if not screenplay.is_valid():
		_fail("\n".join(screenplay.problems))
		return
	if not FilmExport.is_available():
		_fail("no screen or no encoder here")
		return
	_film = FilmExport.new()
	add_child(_film)
	if not _film.take_turn(screenplay.title):
		var other := FilmTurn.look()
		_fail("this computer is making another film: \"%s\", %d%% done. One at a time: wait for it, and do not stop it without asking the user." % [other.get("title", ""), int(float(other.get("share", 0.0)) * 100.0)])
		return
	_film.stop_asked.connect(_cancel.bind("the person, in the app"))
	if not _is_hidden:
		_window = FilmWindow.new(screenplay.title)
		_window.stopped.connect(_cancel.bind("the person, at the film's window"))
		add_child(_window)
	var folder := arguments[1]
	if folder != "":
		FilmFiles.folder = folder if folder.is_absolute_path() else ProjectSettings.globalize_path("res://").path_join(folder)
	_tell({"state": "voicing", "percent": 0})
	_show(0.0, tr("STUDIO_LOADING"))
	var service: VoiceService = get_node(^"/root/Voice")
	var voices := await ScreenplayCasting.gather(screenplay, service, _on_voices_progressed, buys)
	if _is_cancelled:
		return
	var unbought := ScreenplayCasting.list_unbought(screenplay, service)
	if buys and not unbought.is_empty():
		var problem := service.get_problem() if service.get_problem() != "" else service.get_studio_problem()
		_fail("%d ElevenLabs lines were not read (%s). %s Those read are kept. Do not try again without asking the user." % [unbought.size(), problem, service.get_studio_message()])
		return
	var started := Time.get_ticks_msec()
	var silent := screenplay.get_spoken_cues().size() - voices.size()
	_film.progressed.connect(_on_progressed)
	_film.failed.connect(_fail)
	_film.finished.connect(func() -> void:
		var size := FilmExport.get_film_size(screenplay, int(arguments[2]))
		_tell({"state": "done", "percent": 100, "path": _film.encoder.path, "width": size.x, "height": size.y, "lines_without_voice": silent, "elevenlabs_lines_read_by_stand_ins": unbought.size()})
		print("Film: %s in %.1f s, %d lines voiced" % [_film.encoder.path, (Time.get_ticks_msec() - started) / 1000.0, voices.size()])
		get_tree().quit())
	_film.start(screenplay, voices, int(arguments[2]))


func _on_voices_progressed(done: int, count: int) -> void:
	_show(0.0, tr("STUDIO_VOICING_FORMAT") % [done, count])


func _on_progressed(share: float) -> void:
	if _job != "" and FileAccess.file_exists(_job.path_join(STOP_FILE)):
		_cancel("cancel_export")
		return
	_show(share, _film.describe_progress(share))
	_tell({"state": "filming", "percent": int(share * 100.0)})


func _show(share: float, words: String) -> void:
	if _window != null:
		_window.show_progress(share, words)


func _cancel(by_whom: String) -> void:
	_is_cancelled = true
	if _film.is_running():
		_film.cancel()
	else:
		(get_node(^"/root/Voice") as VoiceService).cancel_buying()
	printerr("Film: stopped by %s" % by_whom)
	_tell({"state": "cancelled", "stopped_by": by_whom})
	get_tree().quit(1)


func _tell(state: Dictionary) -> void:
	if _job == "":
		return
	var file: FileAccess
	for attempt: int in TELL_ATTEMPTS:
		file = FileAccess.open(_job.path_join(STATE_FILE), FileAccess.WRITE)
		if file != null:
			break
		# Windows refuses while the other side reads it.
		OS.delay_msec(10)
	if file == null:
		printerr("Film: cannot write to %s" % _job)
		return
	file.store_string(JSON.stringify(state))


func _fail(problem: String) -> void:
	printerr("Film: %s" % problem)
	_tell({"state": "failed", "error": problem})
	get_tree().quit(1)
