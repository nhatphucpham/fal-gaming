class_name CharacterViewer
extends StudioSheet
## Look at a character before filming it: on the stage it does whatever is
## tapped below, over and over, as slowly as wanted, from the side, the
## front or behind, alone or against someone. Its clothes, body and weapon
## are changed here and kept at once: in the film for one of its cast, else
## among the writer's own characters (CharacterShelf). New ones are made
## here too, and put into the film.
## [codeblock]
## var viewer := CharacterViewer.new(ScreenplayDraft.new(source))
## add_child(viewer)
## viewer.show_actor(actor, CharacterSamples.Home.FILM)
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
const HOME := CharacterSamples.Home

## The open film's script; null when there is none.
var film: ScreenplayDraft
## Where the character shown lives.
var home: CharacterSamples.Home = HOME.SAMPLE
var preview: ActionPreview
var cue: ScreenplayCue
var stage := StageView.new()
var speed: float = 1.0
## Goes on to the next action instead of repeating.
var is_touring: bool = false

var _cues: Array[ScreenplayCue] = []
var _chips: Dictionary[ScreenplayCue, PressButton] = {}
var _repeats: int = 0
var _is_playing: bool = false
## The script whose voice is being fetched or is there.
var _saying: Screenplay
## The line at the bottom says why there is no voice; a tap leads on.
var _can_mend_voice: bool = false
var _picture := StagePicture.new(stage)
var _stage_box := Control.new()
var _line := StudioKit.make_label("", &"DimLabel", true)
var _status := StudioKit.make_label("", &"DimLabel", true)
var _to_film := StudioKit.make_icon_text_button(&"film", "STUDIO_TO_FILM", _put_into_film)
var _name_button := StudioKit.make_field_button("", _open_picker)
var _weapon_button := StudioKit.make_field_button("", _open_weapons)
var _play := StudioKit.make_tool_button(&"pause", "STUDIO_PAUSE", toggle_play, 76.0)
var _tour := StudioKit.make_icon_button(&"tour", "STUDIO_TOUR", _toggle_tour, TOOL_WIDTH)
var _partner := StudioKit.make_icon_button(&"add_person", "STUDIO_PARTNER", _toggle_partner, TOOL_WIDTH)
var _sound := StudioKit.make_icon_button(&"sound", "STUDIO_SOUND", _toggle_sound, TOOL_WIDTH)
var _speed := StudioKit.make_chip("", false, _change_speed, CHOICE_WIDTH)
var _view := StudioKit.make_chip("", false, _change_view, CHOICE_WIDTH)


func _init(new_film: ScreenplayDraft = null) -> void:
	film = new_film
	super("STUDIO_VIEWER")
	head.add_child(StudioKit.make_row([_name_button, _weapon_button]))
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
	_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status.mouse_filter = Control.MOUSE_FILTER_STOP
	_status.gui_input.connect(_on_status_input)
	foot.add_child(_status)
	# In words: what they change is kept.
	foot.add_child(StudioKit.make_row([
		StudioKit.make_icon_text_button(&"edit", "STUDIO_CHANGE_LOOK", _open_look), StudioKit.make_icon_text_button(&"add_person", "STUDIO_NEW_CHARACTER", _create), _to_film,
	]))


func _ready() -> void:
	resized.connect(_fit_stage)
	_fit_stage()
	_show_sound()
	if preview == null:
		_show_first()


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
func show_actor(actor: ScreenplayActor, new_home: CharacterSamples.Home = HOME.SAMPLE) -> void:
	home = new_home
	_to_film.visible = film != null and home != HOME.FILM
	_say("")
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
	_saying = null
	assert(play.is_valid(), "Studio: cannot show %s: %s" % [cue.id, play.problems])
	_line.text = preview.write_step(cue)
	_view.disabled = not preview.can_turn(cue, ActionPreview.View.FRONT)
	_view.text = tr(VIEW_NAMES[preview.view if preview.can_turn(cue) else ActionPreview.View.SIDE])
	_speed.text = "%s×" % str(speed).trim_suffix(".0").replace(".", ",")
	_partner.modulate.a = 1.0 if preview.has_partner else 0.4
	_say("")
	stage.open(play)
	_start_round()
	if not play.get_spoken_cues().is_empty():
		_voice(play)


# Silent until its voice is there, then from the beginning. One that is
# bundled or cached is there at once.
func _voice(play: Screenplay) -> void:
	var service: VoiceService = get_node_or_null(^"/root/Voice")
	if service == null:
		return
	if service.get_problem() == "":
		_say(tr("STUDIO_LOADING"))
	_saying = play
	var voices := await ScreenplayCasting.gather(play, service)
	# Another action may have been tapped meanwhile.
	if _saying != play or not is_inside_tree():
		return
	if voices.is_empty():
		_say(SettingsSheet.invite(service), true)
		_can_mend_voice = true
		return
	_say("")
	stage.open(play, voices)
	_repeats = 0
	if _is_playing:
		_start_round()
	else:
		stage.advance(FIRST_LOOK_SEC)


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
		var flow := StudioKit.make_flow()
		body.add_child(flow)
		for phrase: String in group.cues:
			var shown := group.cues[phrase]
			_cues.append(shown)
			_chips[shown] = StudioKit.make_chip(phrase, false, show_cue.bind(shown))
			flow.add_child(_chips[shown])


static func _is_same(one: ScreenplayCue, other: ScreenplayCue) -> bool:
	return one.kind == other.kind and one.id == other.id and one.mood_id == other.mood_id and one.skill_id == other.skill_id and one.element_id == other.element_id


# --- The character ---

func _open_picker() -> void:
	var picker := CharacterPicker.new(_get_cast(), preview.actor)
	picker.picked.connect(show_actor)
	picker.new_requested.connect(_create)
	_open_page(picker)


func _open_weapons() -> void:
	var words := ScreenplayVocabulary.load_default()
	var sheet := ChoiceSheet.new("STUDIO_WEAPON", StudioChoices.from_table(words.weapons), preview.actor.class_id)
	sheet.chosen.connect(func(class_id: StringName) -> void:
		var armed := _copy_actor()
		armed.class_id = class_id
		armed.is_armed_by_script = true
		_keep(armed))
	_open_page(sheet)


func _open_look() -> void:
	var taken: Array[String] = film.play.cast.keys() if home == HOME.FILM else CharacterShelf.list_names()
	if home != HOME.SAMPLE:
		taken.erase(preview.actor.name)
	var form := ActorForm.new(_copy_actor(), film.lines[preview.actor.line_number - 1] if home == HOME.FILM else "", taken)
	form.done.connect(func(line: String) -> void: _keep(CharacterSamples.read(line)))
	if home == HOME.SHELF:
		_add_remove_button(form)
	_open_page(form)


func _create() -> void:
	var fresh := CharacterSamples.read("Nhân vật %s: nam" % CharacterShelf.make_free_name(tr("STUDIO_NEW_NAME"), CharacterShelf.list_names()))
	var form := ActorForm.new(fresh, "", CharacterShelf.list_names())
	form.done.connect(func(line: String) -> void: _keep_own(CharacterSamples.read(line), ""))
	_open_page(form)


# There is no way back, so it takes a second tap.
func _add_remove_button(form: ActorForm) -> void:
	var is_asked := [false]
	var button := StudioKit.make_icon_text_button(&"remove", "STUDIO_REMOVE_CHARACTER", func() -> void: pass)
	button.pressed.connect(func() -> void:
		if not is_asked[0]:
			is_asked[0] = true
			button.text = "STUDIO_REMOVE_AGAIN"
			button.add_theme_color_override(&"font_color", StudioTheme.ALERT)
			return
		var is_removed := CharacterShelf.remove(preview.actor.name)
		form.close()
		if is_removed:
			_show_first()
		else:
			_say(tr("STUDIO_NOT_SAVED"), true))
	form.foot.add_child(button)


# A copy, for a page that may be given up.
func _copy_actor() -> ScreenplayActor:
	var copy := CharacterSamples.read(ScreenplayWriter.write_actor(preview.actor))
	if home == HOME.SAMPLE:
		# Changed, it becomes one of the writer's own.
		copy.name = CharacterShelf.make_free_name(copy.name, CharacterShelf.list_names())
	return copy


# Keeps the character shown as it is now, where it lives; null is one
# without a name, who is nobody.
func _keep(changed: ScreenplayActor) -> void:
	if changed == null:
		return
	if home != HOME.FILM:
		_keep_own(changed, preview.actor.name if home == HOME.SHELF else "")
		return
	var problem := _change_in_film(changed)
	if problem == "":
		show_actor(film.play.cast[changed.name], HOME.FILM)
		_say(tr("STUDIO_KEPT_IN_FILM_FORMAT") % changed.name)
	else:
		# Still there to look at, or to become one of the writer's own.
		show_actor(changed)
		_say(tr("STUDIO_NOT_IN_FILM_FORMAT") % problem, true)


func _keep_own(changed: ScreenplayActor, old_name: String) -> void:
	if changed == null:
		return
	var is_saved := CharacterShelf.save(changed, old_name)
	show_actor(changed, HOME.SHELF if is_saved else HOME.SAMPLE)
	_say(tr("STUDIO_KEPT_FORMAT") % changed.name if is_saved else tr("STUDIO_NOT_SAVED"), not is_saved)


# Returns what the script then could no longer do, such as a child who
# fights; the film stays as it was.
func _change_in_film(changed: ScreenplayActor) -> String:
	var was_valid := film.play.is_valid()
	film.set_actor(changed, preview.actor.name)
	if not was_valid or film.play.is_valid():
		return ""
	var problem := film.play.problems[0]
	film.undo()
	return problem


func _put_into_film() -> void:
	var added := _copy_actor()
	added.name = CharacterShelf.make_free_name(preview.actor.name, film.play.cast.keys())
	film.add_actor(ScreenplayWriter.write_actor(added))
	show_actor(film.play.cast[added.name], HOME.FILM)
	_say(tr("STUDIO_IN_FILM_FORMAT") % added.name)


func _show_first() -> void:
	var cast := _get_cast()
	if cast.is_empty():
		show_actor(CharacterSamples.load_default().get_groups()[0].actors[0])
	else:
		show_actor(cast[0], HOME.FILM)


func _get_cast() -> Array[ScreenplayActor]:
	var cast: Array[ScreenplayActor] = []
	if film != null:
		cast.assign(film.play.cast.values())
	return cast


func _on_status_input(event: InputEvent) -> void:
	if _can_mend_voice and StudioKit.is_tap(event):
		var sheet := SettingsSheet.new()
		sheet.closed.connect(func() -> void: show_cue(cue))
		_open_page(sheet)


func _say(text: String, is_problem: bool = false) -> void:
	_can_mend_voice = false
	_status.text = text
	_status.theme_type_variation = &"ProblemLabel" if is_problem else &"DimLabel"
	_status.visible = text != ""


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
	if preview.view != ActionPreview.View.SIDE and not preview.can_turn(cue):
		preview.view = ActionPreview.View.SIDE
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
	if StudioKit.is_tap(event):
		toggle_play()


func _fit_stage() -> void:
	_stage_box.custom_minimum_size.y = clampf(size.y * STAGE_SHARE, STAGE_HEIGHTS.x, STAGE_HEIGHTS.y)
