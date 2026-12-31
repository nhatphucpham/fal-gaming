class_name ExportSheet
extends StudioSheet
## The page that turns the open screenplay into a video file: how sharp and smooth,
## then the filming with its picture and progress, then the film to open,
## save or share. The work is FilmExport's. Lines in ElevenLabs voices cost
## credits: here, and nowhere else in the studio, the person has them bought.
## [codeblock]
## add_child(ExportSheet.new(screenplay))
## [/codeblock]

const DEFAULT_SHORT_SIDE: int = 1080
const SHORT_SIDES: Dictionary[int, String] = {2160: "STUDIO_EXPORT_4K", 1440: "STUDIO_EXPORT_2K", 1080: "STUDIO_EXPORT_SHARP", 720: "STUDIO_EXPORT_LIGHT"}
## A browser keeps the whole film in memory, so no larger there, and no
## smoother.
const MAX_WEB_SIDE: int = 1080
## How often to look whether the other film on this computer is done.
const LOOK_SEC: float = 2.0

var film: FilmExport
var short_side: int = DEFAULT_SHORT_SIDE
var fps: int = FilmExport.FPS
## The film gets its ElevenLabs voices instead of their stand-ins.
var buys_voices: bool = false
## Some were asked for here, so the studio's own film may have them too.
var has_bought: bool = false

var _screenplay: Screenplay
var _voices: Dictionary[ScreenplayCue, AudioStream] = {}
## The ElevenLabs lines still to be bought, and how much of the month is used.
var _unbought: Array[VoiceRequest] = []
var _usage: Dictionary[String, int] = {}
var _is_choosing: bool = false
var _is_filming: bool = false
## Put before the person who would lose the film by leaving.
var _question: Control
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
	get_window().close_requested.connect(_on_window_closing)
	var other := _look_for_other()
	if not other.is_empty():
		_show_other(other)
	else:
		_offer_choices()


# The choices, and once it is known how much of ElevenLabs is used.
func _offer_choices() -> void:
	_show_choices()
	var service := _find_service()
	if not _unbought.is_empty() and service.get_studio_problem() != "no_studio_key":
		_usage = await service.fetch_studio_usage()
		if is_inside_tree() and _is_choosing:
			_show_choices()


func _exit_tree() -> void:
	get_tree().auto_accept_quit = true
	_stop_buying()


## Asks first while a film is being made, which ends with the page.
func close() -> void:
	if _is_filming:
		_ask_to_stop(_leave)
	else:
		super.close()


func _leave() -> void:
	super.close()


func _on_window_closing() -> void:
	if _is_filming:
		StudioKit.bring_up(get_window())
		_ask_to_stop(get_tree().quit)


# The film goes on until the person says so.
func _ask_to_stop(leave: Callable) -> void:
	if is_instance_valid(_question):
		_question.queue_free()
	_question = _make_question(leave)
	foot.add_child(_question)


# Whether to lose a film, with a button that only puts the question away.
func _make_question(action: Callable) -> Control:
	var rows := StudioKit.make_rows()
	rows.add_child(StudioKit.make_label("FILM_WINDOW_ASK", &"ProblemLabel"))
	var stay := StudioKit.make_button("FILM_WINDOW_GO_ON", rows.queue_free)
	stay.theme_type_variation = &"PrimaryButton"
	rows.add_child(StudioKit.make_row([stay, StudioKit.make_button("FILM_WINDOW_STOP", action)]))
	return rows


# --- The page, step by step ---

func _show_choices() -> void:
	_empty_page()
	_is_choosing = true
	var chips: Array[Control] = []
	for side: int in SHORT_SIDES:
		if side <= MAX_WEB_SIDE or not OS.has_feature("web"):
			chips.append(StudioKit.make_chip(tr(SHORT_SIDES[side]), side == short_side, _choose.bind(side, fps, buys_voices), 0.0))
	body.add_child(StudioKit.make_label("STUDIO_EXPORT_QUALITY"))
	var sides := StudioKit.make_flow()
	for chip: Control in chips:
		sides.add_child(chip)
	body.add_child(sides)
	if not OS.has_feature("web"):
		var rates: Array[Control] = []
		for rate: int in FilmExport.RATES:
			rates.append(StudioKit.make_chip(tr("STUDIO_EXPORT_RATE_FORMAT") % rate, rate == fps, _choose.bind(short_side, rate, buys_voices), 0.0))
		body.add_child(StudioKit.make_label("STUDIO_EXPORT_SMOOTHNESS"))
		body.add_child(StudioKit.make_row(rates))
	var size_px := FilmExport.get_film_size(_screenplay, short_side)
	body.add_child(StudioKit.make_label(tr("STUDIO_EXPORT_ABOUT_FORMAT") % [size_px.x, size_px.y, fps], &"DimLabel", true))
	if short_side > DEFAULT_SHORT_SIDE or fps > FilmExport.FPS:
		body.add_child(StudioKit.make_label(tr("STUDIO_EXPORT_SLOWER"), &"DimLabel", true))
	_add_voice_choice()
	body.add_child(StudioKit.make_label("STUDIO_EXPORT_STAY_WEB" if OS.has_feature("web") else "STUDIO_EXPORT_STAY"))
	var button := StudioKit.make_icon_text_button(&"film", "STUDIO_EXPORT_START", start)
	button.theme_type_variation = &"PrimaryButton"
	button.alignment = HORIZONTAL_ALIGNMENT_CENTER
	foot.add_child(button)


# Only for a film with ElevenLabs lines nobody has bought yet.
func _add_voice_choice() -> void:
	var service := _find_service()
	_unbought = []
	if service != null:
		_unbought = ScreenplayCasting.list_unbought(_screenplay, service)
	if _unbought.is_empty():
		return
	body.add_child(StudioKit.make_label("STUDIO_ELEVENLABS"))
	if service.get_studio_problem() == "no_studio_key":
		buys_voices = false
		body.add_child(StudioKit.make_label(tr("STUDIO_ELEVENLABS_NO_KEY"), &"DimLabel", true))
		return
	body.add_child(StudioKit.make_row([
		StudioKit.make_chip(tr("STUDIO_ELEVENLABS_DRAFT"), not buys_voices, _choose.bind(short_side, fps, false), 0.0),
		StudioKit.make_chip(tr("STUDIO_ELEVENLABS_BUY"), buys_voices, _choose.bind(short_side, fps, true), 0.0),
	]))
	var count := ScreenplayCasting.count_characters(_unbought)
	body.add_child(StudioKit.make_label(tr("STUDIO_ELEVENLABS_COST_FORMAT") % [_unbought.size(), count], &"DimLabel", true))
	if not _usage.is_empty():
		var is_too_much: bool = _usage["characters"] + count > _usage["limit"]
		body.add_child(StudioKit.make_label(tr("STUDIO_ELEVENLABS_USED_FORMAT") % [_usage["characters"], _usage["limit"]], &"ProblemLabel" if is_too_much else &"DimLabel", true))


func _choose(side: int, rate: int, buys: bool) -> void:
	short_side = side
	fps = rate
	buys_voices = buys
	_show_choices()


static func _look_for_other() -> Dictionary:
	return {} if OS.has_feature("web") else FilmTurn.look()


# Another window of the app, or an agent, is filming: how far that is, until
# it is done and the choices for this film can be made.
func _show_other(other: Dictionary) -> void:
	_show_words("STUDIO_EXPORT_OTHER")
	body.add_child(StudioKit.make_label(str(other.get("title", "")), &"TitleLabel", true))
	var bar := StudioKit.make_bar(StudioTheme.TALLY)
	body.add_child(bar)
	var status := StudioKit.make_label("", &"Label", true)
	body.add_child(status)
	body.add_child(StudioKit.make_label("STUDIO_EXPORT_OTHER_WAIT"))
	foot.add_child(StudioKit.make_button("STUDIO_EXPORT_OTHER_STOP", func() -> void:
		if foot.get_child_count() == 1:
			foot.add_child(_make_question(FilmTurn.ask_to_stop))))
	while not other.is_empty():
		bar.value = float(other.get("share", 0.0))
		status.text = tr("STUDIO_EXPORT_FILMING_FORMAT") % int(bar.value * 100.0)
		await get_tree().create_timer(LOOK_SEC).timeout
		if not is_instance_valid(bar) or not bar.is_inside_tree():
			return
		other = _look_for_other()
	_offer_choices()


## Films with the choices made.
func start() -> void:
	_show_filming()
	if not film.take_turn(_screenplay.title):
		_drop_film()
		_show_other(_look_for_other())
		return
	var begun := film
	var service := _find_service()
	if service != null:
		has_bought = has_bought or buys_voices
		_voices = await ScreenplayCasting.gather(_screenplay, service, _on_voices_progressed, buys_voices)
	# The person may have left, given up or begun again meanwhile.
	if not is_inside_tree() or film == null or film != begun:
		return
	if buys_voices and not ScreenplayCasting.list_unbought(_screenplay, service).is_empty():
		_show_unbought(SettingsSheet.describe_studio_problem(service))
		return
	var picture := body.get_child(0) as TextureRect
	film.start(_screenplay, _voices, short_side, fps)
	# An encoder that refuses at once has already led to the failure page.
	if film != null:
		picture.texture = film.get_picture()


func _show_filming() -> void:
	_empty_page()
	_set_filming(true)
	film = FilmExport.new()
	film.progressed.connect(_on_progressed)
	film.finished.connect(_show_finished)
	film.failed.connect(_show_failed)
	film.stop_asked.connect(_give_up)
	add_child(film)
	var picture := TextureRect.new()
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_child(picture)
	_status = StudioKit.make_label(tr("STUDIO_LOADING"), &"Label", true)
	_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	foot.add_child(_status)
	_bar = StudioKit.make_bar(StudioTheme.TALLY)
	foot.add_child(_bar)
	foot.add_child(StudioKit.make_button("STUDIO_EXPORT_CANCEL", _give_up))


func _on_voices_progressed(done: int, count: int) -> void:
	# Given up, the page shows something else.
	if film != null:
		_bar.value = float(done) / count
		_status.text = tr("STUDIO_VOICING_FORMAT") % [done, count]


func _on_progressed(share: float) -> void:
	_bar.value = share
	_status.text = film.describe_progress(share)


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


# Not filmed with voices missing. What is bought by now is kept, and only the
# person may have the rest asked for again.
func _show_unbought(reason: String) -> void:
	_drop_film()
	_show_words("STUDIO_ELEVENLABS_STOPPED")
	body.add_child(StudioKit.make_label(reason, &"DimLabel", true))
	foot.add_child(StudioKit.make_button("STUDIO_EXPORT_AGAIN", _show_choices))


func _give_up() -> void:
	_drop_film()
	_stop_buying()
	_show_choices()


func _show_words(text: String) -> void:
	_empty_page()
	body.add_child(StudioKit.make_label(text, &"Label"))


func _stop_buying() -> void:
	var service := _find_service()
	if service != null and has_bought:
		service.cancel_buying()


func _find_service() -> VoiceService:
	return get_node_or_null(^"/root/Voice")


# While filming, closing the window is a question.
func _set_filming(is_on: bool) -> void:
	_is_filming = is_on
	get_tree().auto_accept_quit = not is_on


func _empty_page() -> void:
	_is_choosing = false
	_set_filming(false)
	_question = null
	StudioKit.empty(body)
	StudioKit.empty(foot)


func _drop_film() -> void:
	if film != null:
		film.queue_free()
		remove_child(film)
		film = null
