class_name StudioTransport
extends HBoxContainer
## The controls under the picture: the clock, back a scene, play, on a
## scene, sound and the whole window for the film.

signal play_pressed()
signal replay_pressed()
## -1 for the scene before, 1 for the next one.
signal scene_step_pressed(by: int)
signal expand_pressed()

const PLAY_SIZE: float = 76.0
const SIDE_WIDTH: float = 134.0
const BUTTON_WIDTH: float = 62.0

var _clock := Label.new()
var _play := PressButton.new()
var _sound: PressButton
var _expand: PressButton
var _film_buttons: Array[PressButton] = []
var _shown_second: int = -1
var _length: String = ""


func _init() -> void:
	add_theme_constant_override(&"separation", 6)
	_clock.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	_clock.custom_minimum_size.x = SIDE_WIDTH
	_clock.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	# As wide as the other side, so that play stands in the middle.
	_clock.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_clock.size_flags_vertical = Control.SIZE_FILL
	add_child(_clock)
	_film_buttons.append(StudioKit.make_icon_button(&"replay", "STUDIO_REWIND", replay_pressed.emit, BUTTON_WIDTH))
	_film_buttons.append(StudioKit.make_icon_button(&"previous", "STUDIO_PREVIOUS_SCENE", scene_step_pressed.emit.bind(-1), BUTTON_WIDTH))
	_film_buttons.append(_play)
	_film_buttons.append(StudioKit.make_icon_button(&"next", "STUDIO_NEXT_SCENE", scene_step_pressed.emit.bind(1), BUTTON_WIDTH))
	for button: PressButton in _film_buttons:
		button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		add_child(button)
	_set_up_play()
	_sound = StudioKit.make_icon_button(&"sound", "STUDIO_SOUND", _toggle_sound, BUTTON_WIDTH)
	_expand = StudioKit.make_icon_button(&"expand", "STUDIO_EXPAND", expand_pressed.emit, BUTTON_WIDTH)
	var side := StudioKit.make_row([_sound, _expand])
	side.custom_minimum_size.x = SIDE_WIDTH
	side.alignment = BoxContainer.ALIGNMENT_END
	side.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_child(side)
	_show_sound()


func show_state(is_ready_to_play: bool, is_playing: bool) -> void:
	for button: PressButton in _film_buttons:
		button.disabled = not is_ready_to_play
	StudioKit.set_icon(_play, &"pause" if is_playing else &"play")
	_play.tooltip_text = "STUDIO_PAUSE" if is_playing else "STUDIO_PLAY"


func show_expanded(is_expanded: bool) -> void:
	StudioKit.set_icon(_expand, &"shrink" if is_expanded else &"expand")


## The film's length; 0 when there is no film.
func set_length(seconds: float) -> void:
	_length = FilmOutline.as_clock(seconds)
	_shown_second = -1
	show_time(0.0)


func show_time(time: float) -> void:
	if int(time) != _shown_second:
		_shown_second = int(time)
		_clock.text = "%s / %s" % [FilmOutline.as_clock(time), _length]


func _set_up_play() -> void:
	_play.focus_mode = Control.FOCUS_NONE
	_play.custom_minimum_size = Vector2(PLAY_SIZE, PLAY_SIZE)
	_play.theme_type_variation = &"PlayButton"
	_play.pressed.connect(play_pressed.emit)


func _toggle_sound() -> void:
	Sound.toggle_muted()
	_show_sound()


func _show_sound() -> void:
	StudioKit.set_icon(_sound, &"muted" if Sound.is_muted() else &"sound")
