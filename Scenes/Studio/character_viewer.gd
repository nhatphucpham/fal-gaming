class_name CharacterViewer
extends StudioSheet
## Look at a character before filming it: on the stage it does whatever is
## tapped below, over and over, as slowly as wanted, from the side, the
## front or behind, alone or against someone. Its clothes and weapon can be
## changed here without touching the film.
## [codeblock]
## var viewer := CharacterViewer.new(screenplay.cast.values())
## add_child(viewer)
## viewer.show_actor(actor)
## [/codeblock]

const STAGE_SHARE: float = 0.42
const STAGE_HEIGHTS := Vector2(320.0, 640.0)
const SPEEDS: Array[float] = [1.0, 0.5, 0.25]
const VIEW_NAMES: Dictionary[ActionPreview.View, String] = {
	ActionPreview.View.SIDE: "STUDIO_VIEW_SIDE", ActionPreview.View.FRONT: "STUDIO_VIEW_FRONT", ActionPreview.View.BACK: "STUDIO_VIEW_BACK",
}
## A page left open does not play for ever.
const MAX_REPEATS: int = 12
const FIRST_LOOK_SEC: float = 0.05
const TOOL_WIDTH: float = 58.0
const CHOICE_WIDTH: float = 92.0

var preview: ActionPreview
var cue: ScreenplayCue
var stage := StageView.new()
var speed: float = 1.0
## Goes on to the next action instead of repeating.
var is_touring: bool = false

var _cast: Array[ScreenplayActor]
var _cues: Array[ScreenplayCue] = []
var _chips: Dictionary[ScreenplayCue, PressButton] = {}
var _repeats: int = 0
var _is_playing: bool = false
var _picture := StagePicture.new(stage)
var _stage_box := Control.new()
var _line := StudioKit.make_label("", &"DimLabel", true)
var _name_button := StudioKit.make_field_button("", _open_picker)
var _weapon_button := StudioKit.make_field_button("", _open_weapons)
var _play := StudioKit.make_tool_button(&"pause", "STUDIO_PAUSE", toggle_play, 76.0)
var _tour := StudioKit.make_icon_button(&"tour", "STUDIO_TOUR", _toggle_tour, TOOL_WIDTH)
var _partner := StudioKit.make_icon_button(&"add_person", "STUDIO_PARTNER", _toggle_partner, TOOL_WIDTH)
var _sound := StudioKit.make_icon_button(&"sound", "STUDIO_SOUND", _toggle_sound, TOOL_WIDTH)
var _speed := StudioKit.make_chip("", false, _change_speed, CHOICE_WIDTH)
var _view := StudioKit.make_chip("", false, _change_view, CHOICE_WIDTH)


func _init(cast: Array[ScreenplayActor]) -> void:
	_cast = cast
	super("STUDIO_VIEWER")
	head.add_child(StudioKit.make_row([_name_button, _weapon_button, StudioKit.make_tool_button(&"edit", "STUDIO_CHANGE_LOOK", _open_look, 66.0)]))
	_stage_box.clip_contents = true
	_stage_box.gui_input.connect(_on_stage_input)
	_stage_box.resized.connect(func() -> void: _picture.size = _stage_box.size)
	stage.theme = StudioTheme.make_film_theme()
	# Runs at this page's speed.
	stage.set_process(false)
	_stage_box.add_child(_picture)
	head.add_child(_stage_box)
	_line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	head.add_child(_line)
	_play.theme_type_variation = &"PrimaryButton"
	var tools := StudioKit.make_row([
		StudioKit.make_icon_button(&"previous", "STUDIO_PREVIOUS_ACTION", step_action.bind(-1), TOOL_WIDTH), _play,
		StudioKit.make_icon_button(&"next", "STUDIO_NEXT_ACTION", step_action.bind(1), TOOL_WIDTH), _tour, _speed, _view, _partner, _sound,
	])
	tools.alignment = BoxContainer.ALIGNMENT_CENTER
	tools.add_theme_constant_override(&"separation", 6)
	head.add_child(tools)


func _ready() -> void:
	resized.connect(_fit_stage)
	_fit_stage()
	_show_sound()
	show_actor(_cast[0] if not _cast.is_empty() else CharacterSamples.load_default().get_groups()[0].actors[0])


func _exit_tree() -> void:
	AppLifecycleService.hold_full_frame_rate(self, false)


func _process(delta: float) -> void:
	stage.advance(delta * speed)
	# Before the stage would fade to black.
	if stage.time >= stage.timeline.total_seconds - StageView.END_FADE_SEC - StudioForm.END_MARGIN_SEC:
		_end_round()


# Space plays, the arrows change the action.
func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key == null or not key.pressed or key.echo or _has_open_page():
		return
	match key.keycode:
		KEY_SPACE:
			toggle_play()
		KEY_LEFT:
			step_action(-1)
		KEY_RIGHT:
			step_action(1)
		KEY_ESCAPE:
			close()
		_:
			return
	get_viewport().set_input_as_handled()


## Shows another character, doing the same if it can.
func show_actor(actor: ScreenplayActor) -> void:
	var old := preview
	preview = ActionPreview.new(actor)
	if old != null:
		preview.view = old.view
		preview.has_partner = old.has_partner
	_name_button.text = actor.name
	var words := ScreenplayVocabulary.load_default()
	_weapon_button.visible = _can_be_armed()
	_weapon_button.text = StudioChoices.find_phrase(StudioChoices.from_table(words.weapons), actor.class_id)
	_fill_actions()
	var same := _cues.filter(func(other: ScreenplayCue) -> bool: return cue != null and _is_same(other, cue))
	show_cue(same[0] if not same.is_empty() else _cues[0])


## Plays one of the character's actions from its beginning, and again.
func show_cue(new_cue: ScreenplayCue) -> void:
	if _chips.has(cue):
		_chips[cue].theme_type_variation = &"ChipButton"
	cue = new_cue
	_chips[cue].theme_type_variation = &"ChosenChip"
	_repeats = 0
	var play := ScreenplayParser.parse(preview.write(cue))
	assert(play.is_valid(), "Studio: cannot show %s: %s" % [cue.id, play.problems])
	_line.text = preview.write_step(cue)
	_view.disabled = not preview.can_turn(cue)
	_view.text = tr(VIEW_NAMES[preview.view if not _view.disabled else ActionPreview.View.SIDE])
	_speed.text = "%s×" % str(speed).trim_suffix(".0").replace(".", ",")
	_partner.modulate.a = 1.0 if preview.has_partner else 0.4
	stage.open(play)
	_start_round()


## The action before (-1) or after (1) the one shown, round and round.
func step_action(by: int) -> void:
	show_cue(_cues[posmod(_cues.find(cue) + by, _cues.size())])
	# Once the page is laid out.
	_reveal_chip.call_deferred()


func _reveal_chip() -> void:
	_scroll.ensure_control_visible(_chips[cue])


func toggle_play() -> void:
	if not _is_playing and stage.time <= 0.0:
		_start_round()
		return
	_repeats = 0
	_set_playing(not _is_playing)


func _start_round() -> void:
	stage.rewind()
	_set_playing(true)
	# The scene is there in the same frame, without a blink in between.
	stage.advance(FIRST_LOOK_SEC)


func _end_round() -> void:
	if is_touring and cue != _cues[-1]:
		step_action(1)
		return
	_repeats += 1
	if is_touring or _repeats >= MAX_REPEATS:
		is_touring = false
		_show_tour()
		_set_playing(false)
		# So that play begins anew.
		_repeats = 0
		stage.time = 0.0
	else:
		_start_round()


func _set_playing(is_on: bool) -> void:
	_is_playing = is_on
	if is_on:
		stage.play()
	else:
		stage.pause()
	set_process(is_on)
	AppLifecycleService.hold_full_frame_rate(self, is_on)
	StudioKit.set_icon(_play, &"pause" if is_on else &"play")
	_play.tooltip_text = "STUDIO_PAUSE" if is_on else "STUDIO_PLAY"


func _fill_actions() -> void:
	StudioKit.empty(body)
	_cues.clear()
	_chips.clear()
	for group: ActionPreview.Group in preview.list_groups():
		body.add_child(StudioKit.make_label(group.title))
		var flow := HFlowContainer.new()
		flow.add_theme_constant_override(&"h_separation", StudioKit.GAP)
		flow.add_theme_constant_override(&"v_separation", StudioKit.GAP)
		body.add_child(flow)
		for phrase: String in group.cues:
			var shown := group.cues[phrase]
			_cues.append(shown)
			_chips[shown] = StudioKit.make_chip(phrase, false, show_cue.bind(shown))
			flow.add_child(_chips[shown])


static func _is_same(one: ScreenplayCue, other: ScreenplayCue) -> bool:
	return one.kind == other.kind and one.id == other.id and one.mood_id == other.mood_id and one.skill_id == other.skill_id


# --- The character ---

func _open_picker() -> void:
	var picker := CharacterPicker.new(_cast, preview.actor)
	picker.picked.connect(show_actor)
	_open_page(picker)


func _open_weapons() -> void:
	var words := ScreenplayVocabulary.load_default()
	var sheet := ChoiceSheet.new("STUDIO_WEAPON", StudioChoices.from_table(words.weapons), preview.actor.class_id)
	sheet.chosen.connect(func(class_id: StringName) -> void:
		var armed := _copy_actor()
		armed.class_id = class_id
		armed.is_armed_by_script = true
		show_actor(armed))
	_open_page(sheet)


func _open_look() -> void:
	var form := ActorForm.new(_copy_actor(), "", [])
	form.done.connect(func(line: String) -> void:
		var changed := CharacterSamples.read(line)
		# Without a name it is nobody.
		if changed != null:
			show_actor(changed))
	_open_page(form)


# The film's own character stays as it is.
func _copy_actor() -> ScreenplayActor:
	return CharacterSamples.read(ScreenplayWriter.write_actor(preview.actor))


# Whether a script may give it a weapon: neither a child nor an animal.
func _can_be_armed() -> bool:
	var armed := _copy_actor()
	armed.class_id = &"class.sword"
	armed.is_armed_by_script = true
	return ScreenplayParser.parse(ScreenplayWriter.write_actor(armed) + "\nChờ: 1").is_valid()


func _open_page(page: StudioSheet) -> void:
	var was_playing := _is_playing
	_set_playing(false)
	page.closed.connect(func() -> void:
		if was_playing and not _is_playing:
			_set_playing(true))
	add_child(page)


func _has_open_page() -> bool:
	return get_children().any(func(child: Node) -> bool: return child is StudioSheet and not child.is_queued_for_deletion())


# --- Controls ---

func _change_speed() -> void:
	speed = SPEEDS[(SPEEDS.find(speed) + 1) % SPEEDS.size()]
	show_cue(cue)


func _change_view() -> void:
	preview.view = ((preview.view + 1) % VIEW_NAMES.size()) as ActionPreview.View
	show_cue(cue)


func _toggle_partner() -> void:
	preview.has_partner = not preview.has_partner
	show_cue(cue)


func _toggle_tour() -> void:
	is_touring = not is_touring
	_show_tour()
	if is_touring and not _is_playing:
		toggle_play()


func _show_tour() -> void:
	_tour.theme_type_variation = &"PrimaryButton" if is_touring else &"QuietButton"


func _toggle_sound() -> void:
	Sound.toggle_muted()
	_show_sound()


func _show_sound() -> void:
	StudioKit.set_icon(_sound, &"muted" if Sound.is_muted() else &"sound")


func _on_stage_input(event: InputEvent) -> void:
	var tap := event as InputEventMouseButton
	if tap != null and tap.pressed and tap.button_index == MOUSE_BUTTON_LEFT:
		toggle_play()


func _fit_stage() -> void:
	_stage_box.custom_minimum_size.y = clampf(size.y * STAGE_SHARE, STAGE_HEIGHTS.x, STAGE_HEIGHTS.y)
