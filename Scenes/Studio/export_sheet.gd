class_name ExportSheet
extends StudioSheet
## The page that turns the open screenplay into a video file: how sharp and smooth,
## then the filming with its picture and progress, then the film to open,
## save or share. The work is FilmExport's.
## [codeblock]
## add_child(ExportSheet.new(screenplay))
## [/codeblock]

const DEFAULT_SHORT_SIDE: int = 1080
const SHORT_SIDES: Dictionary[int, String] = {2160: "STUDIO_EXPORT_4K", 1440: "STUDIO_EXPORT_2K", 1080: "STUDIO_EXPORT_SHARP", 720: "STUDIO_EXPORT_LIGHT"}
## A browser keeps the whole film in memory, so no larger there, and no
## smoother.
const MAX_WEB_SIDE: int = 1080
## Before this much is filmed, the time left is anyone's guess.
const FIRST_GUESS_SHARE: float = 0.04
const BAR_HEIGHT: float = 18.0

var film: FilmExport
var short_side: int = DEFAULT_SHORT_SIDE
var fps: int = FilmExport.FPS

var _screenplay: Screenplay
var _voices: Dictionary[ScreenplayCue, AudioStream] = {}
var _started_msec: int = 0
var _status: Label
var _bar: ProgressBar


func _init(screenplay: Screenplay) -> void:
	super("STUDIO_EXPORT")
	_screenplay = screenplay
	# So the picture can fill the page.
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL


func _ready() -> void:
	if not FilmExport.is_available():
		_show_words("STUDIO_EXPORT_NONE")
		return
	_show_choices()


# --- The page, step by step ---

func _show_choices() -> void:
	_empty_page()
	var chips: Array[Control] = []
	for side: int in SHORT_SIDES:
		if side <= MAX_WEB_SIDE or not OS.has_feature("web"):
			chips.append(StudioKit.make_chip(tr(SHORT_SIDES[side]), side == short_side, _choose.bind(side, fps), 0.0))
	body.add_child(StudioKit.make_label("STUDIO_EXPORT_QUALITY"))
	var sides := StudioKit.make_flow()
	for chip: Control in chips:
		sides.add_child(chip)
	body.add_child(sides)
	if not OS.has_feature("web"):
		var rates: Array[Control] = []
		for rate: int in FilmExport.RATES:
			rates.append(StudioKit.make_chip(tr("STUDIO_EXPORT_RATE_FORMAT") % rate, rate == fps, _choose.bind(short_side, rate), 0.0))
		body.add_child(StudioKit.make_label("STUDIO_EXPORT_SMOOTHNESS"))
		body.add_child(StudioKit.make_row(rates))
	var size_px := FilmExport.get_film_size(_screenplay, short_side)
	body.add_child(StudioKit.make_label(tr("STUDIO_EXPORT_ABOUT_FORMAT") % [size_px.x, size_px.y, fps], &"DimLabel", true))
	if short_side > DEFAULT_SHORT_SIDE or fps > FilmExport.FPS:
		body.add_child(StudioKit.make_label(tr("STUDIO_EXPORT_SLOWER"), &"DimLabel", true))
	body.add_child(StudioKit.make_label("STUDIO_EXPORT_STAY_WEB" if OS.has_feature("web") else "STUDIO_EXPORT_STAY"))
	var button := StudioKit.make_icon_text_button(&"film", "STUDIO_EXPORT_START", start)
	button.theme_type_variation = &"PrimaryButton"
	button.alignment = HORIZONTAL_ALIGNMENT_CENTER
	foot.add_child(button)


func _choose(side: int, rate: int) -> void:
	short_side = side
	fps = rate
	_show_choices()


## Films with the choices made.
func start() -> void:
	_show_filming()
	var begun := film
	var service: VoiceService = get_node_or_null(^"/root/Voice")
	if service != null:
		_voices = await ScreenplayCasting.gather(_screenplay, service, _on_voices_progressed)
	# The person may have left, given up or begun again meanwhile.
	if not is_inside_tree() or film == null or film != begun:
		return
	_started_msec = Time.get_ticks_msec()
	var picture := body.get_child(0) as TextureRect
	film.start(_screenplay, _voices, short_side, fps)
	# An encoder that refuses at once has already led to the failure page.
	if film != null:
		picture.texture = film.get_picture()


func _show_filming() -> void:
	_empty_page()
	film = FilmExport.new()
	film.progressed.connect(_on_progressed)
	film.finished.connect(_show_finished)
	film.failed.connect(_show_failed)
	add_child(film)
	var picture := TextureRect.new()
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_child(picture)
	_status = StudioKit.make_label(tr("STUDIO_LOADING"), &"Label", true)
	_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	foot.add_child(_status)
	_bar = ProgressBar.new()
	_bar.max_value = 1.0
	_bar.step = 0.001
	_bar.show_percentage = false
	_bar.custom_minimum_size.y = BAR_HEIGHT
	_bar.add_theme_stylebox_override(&"background", StudioTheme.make_box(StudioTheme.PANEL, 9))
	_bar.add_theme_stylebox_override(&"fill", StudioTheme.make_box(StudioTheme.TALLY, 9))
	foot.add_child(_bar)
	foot.add_child(StudioKit.make_button("STUDIO_EXPORT_CANCEL", _give_up))


func _on_voices_progressed(done: int, count: int) -> void:
	# Given up, the page shows something else.
	if film != null:
		_bar.value = float(done) / count
		_status.text = tr("STUDIO_VOICING_FORMAT") % [done, count]


func _on_progressed(share: float) -> void:
	_bar.value = share
	if share >= 1.0:
		_status.text = tr("STUDIO_EXPORT_FINISHING")
	elif share < FIRST_GUESS_SHARE:
		_status.text = tr("STUDIO_EXPORT_FILMING_FORMAT") % int(share * 100.0)
	else:
		var gone := (Time.get_ticks_msec() - _started_msec) / 1000.0
		_status.text = tr("STUDIO_EXPORT_LEFT_FORMAT") % [int(share * 100.0), _as_clock(gone * (1.0 - share) / share)]


func _show_finished() -> void:
	_empty_page()
	var is_web := film.encoder.path == ""
	body.add_child(StudioKit.make_label("STUDIO_EXPORT_DONE", &"TitleLabel"))
	var spoken := _screenplay.get_spoken_cues().size()
	if _voices.size() < spoken:
		body.add_child(StudioKit.make_label(tr("STUDIO_EXPORT_SILENT_FORMAT") % [spoken - _voices.size(), spoken], &"ProblemLabel", true))
	body.add_child(StudioKit.make_label(tr("STUDIO_EXPORT_SAVE_WEB") if is_web else tr("STUDIO_EXPORT_SAVED_FORMAT") % film.encoder.path, &"DimLabel", true))
	var open := StudioKit.make_button("STUDIO_EXPORT_SHARE" if is_web else "STUDIO_EXPORT_OPEN", film.encoder.open)
	open.theme_type_variation = &"PrimaryButton"
	foot.add_child(open)
	foot.add_child(StudioKit.make_button("STUDIO_EXPORT_DOWNLOAD" if is_web else "STUDIO_EXPORT_FOLDER", film.encoder.reveal))


func _show_failed(reason: String) -> void:
	_drop_film()
	_show_words("STUDIO_EXPORT_FAILED")
	body.add_child(StudioKit.make_label(reason, &"DimLabel", true))
	foot.add_child(StudioKit.make_button("STUDIO_EXPORT_AGAIN", _show_choices))


func _give_up() -> void:
	_drop_film()
	_show_choices()


func _show_words(text: String) -> void:
	_empty_page()
	body.add_child(StudioKit.make_label(text, &"Label"))


func _empty_page() -> void:
	StudioKit.empty(body)
	StudioKit.empty(foot)


func _drop_film() -> void:
	if film != null:
		film.queue_free()
		remove_child(film)
		film = null


static func _as_clock(seconds: float) -> String:
	var whole := ceili(seconds)
	return "%d:%02d" % [whole / 60, whole % 60]
