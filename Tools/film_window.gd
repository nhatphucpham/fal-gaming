extends Control
## What the window of Tools/export_film.gd shows: the film's name, how far
## it is, and to leave the window open. Its title says the same, for a
## minimized window. Closing it asks first, and the film goes on meanwhile.
## [codeblock]
## var window := FilmWindow.new(screenplay.title)
## root.add_child(window)
## window.stopped.connect(give_up)
## window.show_progress(0.5, "Filming 50%")
## [/codeblock]

## The person closed the window and meant it.
signal stopped()

## For a screen of 96 dots an inch, larger on a finer one.
const SIZE := Vector2i(600, 420)
const USUAL_DPI: float = 96.0
const MARGIN: int = 28

var _film_title: String
var _status: Label
var _bar: ProgressBar
var _telling: VBoxContainer
var _asking: VBoxContainer


func _init(film_title: String) -> void:
	_film_title = film_title
	theme = StudioTheme.create()
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var ground := ColorRect.new()
	ground.color = StudioTheme.GROUND
	ground.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(ground)
	var page := MarginContainer.new()
	page.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side: StringName in [&"margin_left", &"margin_top", &"margin_right", &"margin_bottom"]:
		page.add_theme_constant_override(side, MARGIN)
	add_child(page)
	var rows := StudioKit.make_rows()
	page.add_child(rows)
	rows.add_child(StudioKit.make_label("FILM_WINDOW_FILMING"))
	var title_label := StudioKit.make_label(film_title, &"TitleLabel", true)
	title_label.max_lines_visible = 2
	title_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	rows.add_child(title_label)
	_bar = StudioKit.make_bar(StudioTheme.TALLY)
	rows.add_child(_bar)
	_status = StudioKit.make_label("", &"Label", true)
	rows.add_child(_status)
	var space := Control.new()
	space.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rows.add_child(space)
	_telling = StudioKit.make_rows()
	_telling.add_child(StudioKit.make_label("FILM_WINDOW_KEEP", &"Label"))
	_telling.add_child(StudioKit.make_label("FILM_WINDOW_MINIMIZE"))
	rows.add_child(_telling)
	_asking = StudioKit.make_rows()
	_asking.add_child(StudioKit.make_label("FILM_WINDOW_ASK", &"ProblemLabel"))
	var stay := StudioKit.make_button("FILM_WINDOW_GO_ON", _ask.bind(false))
	stay.theme_type_variation = &"PrimaryButton"
	_asking.add_child(StudioKit.make_row([stay, StudioKit.make_button("FILM_WINDOW_STOP", stopped.emit)]))
	_asking.hide()
	rows.add_child(_asking)


func _ready() -> void:
	var window := get_window()
	# Laid out by its own pixels, not as the app's tall page.
	window.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	window.content_scale_factor = maxf(1.0, DisplayServer.screen_get_dpi(window.current_screen) / USUAL_DPI)
	window.size = Vector2i(SIZE * window.content_scale_factor)
	window.unresizable = true
	window.move_to_center()
	get_tree().auto_accept_quit = false
	window.close_requested.connect(_ask.bind(true))


## `share` is from 0 to 1, `words` say it for the person.
func show_progress(share: float, words: String) -> void:
	if words == _status.text:
		return
	_status.text = words
	_bar.value = share
	get_window().title = "%s · %s" % [words, _film_title]
	DisplayServer.window_set_taskbar_progress_state(DisplayServer.PROGRESS_STATE_NORMAL)
	DisplayServer.window_set_taskbar_progress_value(share)


func _ask(is_asking: bool) -> void:
	_telling.visible = not is_asking
	_asking.visible = is_asking
	if is_asking:
		# Closed from the taskbar, it may be minimized.
		if get_window().mode == Window.MODE_MINIMIZED:
			get_window().mode = Window.MODE_WINDOWED
		get_window().grab_focus()
