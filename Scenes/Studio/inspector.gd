class_name Inspector
extends PanelContainer
## The panel beside the picture: everything about what is chosen, to be
## changed there. A character's actions and place, a step, or the scene
## shown when nothing is chosen. What it hands over is written into the
## script by the studio.
## [codeblock]
## inspector.line_written.connect(write_line)
## inspector.show_step(cue, line, play)
## [/codeblock]

signal close_pressed()
## A line (from 0) says something else now.
signal line_written(line: int, text: String)
## Something the chosen character is to do at the moment shown.
signal action_picked(action: ScreenplayCue)
## The way the chosen character is to look, as the action that turns them.
signal turn_picked(turn_id: StringName)
signal place_moved(x: float)
signal place_set(x: float)
signal look_requested(actor_name: String)
signal actor_picked(actor_name: String)
signal ratio_picked(ratio_id: StringName)
signal page_requested(page: Control)

const CAST_COLUMNS: int = 3
const TURNS: Dictionary[StringName, String] = {
	&"act.turn_left": "STUDIO_TURN_LEFT", &"act.turn_right": "STUDIO_TURN_RIGHT", &"act.face_us": "STUDIO_TURN_FRONT", &"act.turn_back": "STUDIO_TURN_BACK",
}

var _key: String = ""
var _title := StudioKit.make_label("", &"TitleLabel", true)
var _heading := StudioKit.make_row([])
var _scroll := ScrollContainer.new()
var _rows := StudioKit.make_rows()
## For the shown character; kept, for its pictures.
var _actor_rows := StudioKit.make_rows()
var _actions := ActionGrid.new()
var _turns: Dictionary[StringName, PressButton] = {}
var _slider := HSlider.new()
var _spot := StudioKit.make_label("", &"DimLabel", true)
var _actor_name: String = ""
var _grip: PanelGrip


func _init() -> void:
	add_theme_stylebox_override(&"panel", StudioTheme.make_box(StudioTheme.PANEL, 16, 14, 12))
	var page := StudioKit.make_rows()
	add_child(page)
	_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_title.size_flags_vertical = Control.SIZE_FILL
	_title.autowrap_mode = TextServer.AUTOWRAP_OFF
	_title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_heading.add_child(_title)
	_heading.add_child(StudioKit.make_icon_button(&"close", "STUDIO_CLOSE_PANEL", close_pressed.emit, 52.0))
	page.add_child(_heading)
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.scroll_deadzone = 12
	page.add_child(_scroll)
	var room := MarginContainer.new()
	room.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for side: StringName in [&"margin_left", &"margin_right", &"margin_top"]:
		room.add_theme_constant_override(side, 4)
	var both := StudioKit.make_rows()
	both.add_child(_actor_rows)
	both.add_child(_rows)
	room.add_child(both)
	_scroll.add_child(room)
	_add_actor_rows()


## Room beside the title for the grip the panel is dragged by.
func add_grip(grip: PanelGrip) -> void:
	_grip = grip
	_heading.add_child(grip)
	_heading.move_child(grip, 1)


## It opens over the timeline, not at a side to be dragged from.
func set_over_timeline(is_over: bool) -> void:
	_grip.visible = not is_over


## Empty, while no film can be changed.
func show_nothing() -> void:
	if not _begin("", ""):
		return
	_actor_rows.visible = false


## `present`: what they do at the moment shown, null for standing. As long as
## it is not known where they are, `x` is NAN and `turn_id` empty; else that is
## the action that would turn them as they are.
func show_actor(actor: ScreenplayActor, present: ScreenplayCue, x: float, turn_id: StringName) -> void:
	_begin(actor.name, "actor %s" % actor.name)
	_actor_rows.visible = true
	if is_nan(x) and _actor_name != actor.name:
		_spot.text = ""
	_actor_name = actor.name
	_actions.show_actor(actor, present)
	if not is_nan(x):
		show_place(x)
	for id: StringName in _turns:
		_turns[id].theme_type_variation = &"ChosenPart" if id == turn_id else &"PartButton"
		_turns[id].disabled = not StudioChoices.can_do(actor, id)


## Where the character stands while they are moved.
func show_place(x: float) -> void:
	_slider.set_value_no_signal(roundf(x))
	_spot.text = tr("STUDIO_STANDS_FORMAT") % roundi(x)


## `line`: the step's own line; `number` is its place from 0.
func show_step(source: String, number: int) -> void:
	var line := source.split("\n")[number]
	if _key == _make_step_key(number, line):
		return
	var draft := ScreenplayDraft.new(source)
	var cue := draft.get_cue(number)
	_begin(tr(StepForm.TITLES[cue.kind]), _make_step_key(number, line))
	var is_action := cue.kind == ScreenplayCue.ACT and draft.play.cast.has(cue.actor)
	_actor_rows.visible = false
	var fields := _add_step_fields(cue, number, line, draft.play, not is_action)
	if is_action:
		var grid := ActionGrid.new()
		_rows.add_child(grid)
		grid.show_actor(draft.play.cast[cue.actor], cue)
		grid.picked.connect(func(action: ScreenplayCue) -> void:
			cue.id = action.id
			cue.mood_id = action.mood_id if action.id == &"act.face" else cue.mood_id
			cue.skill_id = action.skill_id
			cue.element_id = action.element_id
			# What it needs besides is chosen with it.
			fields.fill()
			line_written.emit(number, ScreenplayWriter.write_cue(cue, line)))


## The scene shown, by the place of its heading from 0, -1 for what comes
## before the first; `cast` are those in it.
func show_scene(source: String, number: int, title: String, cast: Array[ScreenplayActor], ratio_id: StringName) -> void:
	var line := source.split("\n")[number] if number >= 0 else ""
	var names := cast.map(func(actor: ScreenplayActor) -> String: return ScreenplayWriter.write_actor(actor))
	if not _begin(title, "scene %d %s %s %s" % [number, line, names, ratio_id]):
		return
	_actor_rows.visible = false
	var draft := ScreenplayDraft.new(source)
	if number >= 0:
		_add_step_fields(draft.get_cue(number), number, line, draft.play)
	_add_ratios(ratio_id)
	if cast.is_empty():
		return
	_rows.add_child(StudioKit.make_label("STUDIO_IN_THIS_SCENE"))
	var grid := GridContainer.new()
	grid.columns = CAST_COLUMNS
	grid.add_theme_constant_override(&"h_separation", 12)
	_rows.add_child(grid)
	for actor: ScreenplayActor in cast:
		grid.add_child(LibraryCard.make_pictured(actor.name, LibraryShelves.picture_actor(actor), 1.0, actor_picked.emit.bind(actor.name)))


# Empties the panel for another subject. False when it is shown already.
func _begin(title: String, key: String) -> bool:
	if key == _key and key != "":
		return false
	if key.get_slice(" ", 0) != _key.get_slice(" ", 0) or key.get_slice(" ", 1) != _key.get_slice(" ", 1):
		_scroll.scroll_vertical = 0
	_key = key
	_title.text = title
	StudioKit.empty(_rows)
	return true


func _add_actor_rows() -> void:
	_actor_rows.visible = false
	_actor_rows.add_child(StudioKit.make_icon_text_button(&"edit", "STUDIO_CHANGE_LOOK", func() -> void: look_requested.emit(_actor_name)))
	_actor_rows.add_child(StudioKit.make_label("STUDIO_LOOKS_TO"))
	var turns := StudioKit.make_row([])
	turns.add_theme_constant_override(&"separation", 6)
	for id: StringName in TURNS:
		_turns[id] = StudioKit.make_button(TURNS[id], turn_picked.emit.bind(id))
		turns.add_child(_turns[id])
	_actor_rows.add_child(turns)
	_actor_rows.add_child(_spot)
	_slider.min_value = -ScreenplayParser.MAX_PLACE_X
	_slider.max_value = ScreenplayParser.MAX_PLACE_X
	_slider.focus_mode = Control.FOCUS_NONE
	_slider.custom_minimum_size.y = 40.0
	_slider.tooltip_text = "STUDIO_WHERE"
	# The panel does not scroll away under the slider.
	_slider.scrollable = false
	_slider.value_changed.connect(func(x: float) -> void:
		show_place(x)
		place_moved.emit(x))
	_slider.drag_ended.connect(func(is_changed: bool) -> void:
		if is_changed:
			place_set.emit(_slider.value))
	_actor_rows.add_child(_slider)
	_actor_rows.add_child(_actions)
	_actions.picked.connect(action_picked.emit)


func _add_step_fields(cue: ScreenplayCue, number: int, line: String, play: Screenplay, has_action_field: bool = true) -> StepFields:
	var fields := StepFields.new(cue, play.cast)
	fields.is_narrow = true
	fields.has_action_field = has_action_field
	_guess(play, cue, fields)
	fields.page_requested.connect(page_requested.emit)
	fields.changed.connect(_write.bind(number, cue, line))
	_rows.add_child(fields)
	fields.fill()
	return fields


# Who had the step's prop last in its scene, else whoever did something last,
# and the prop it used last.
static func _guess(play: Screenplay, step: ScreenplayCue, fields: StepFields) -> void:
	var holder := ""
	for cue: ScreenplayCue in play.cues:
		if cue.line_number >= step.line_number:
			break
		if cue.kind == ScreenplayCue.SCENE:
			holder = ""
			fields.likely_actor = ""
			fields.likely_prop = &""
		elif cue.kind == ScreenplayCue.PROP:
			fields.likely_prop = cue.id
			if cue.id == step.id:
				holder = cue.target
		elif cue.actor != "" and not play.cast[cue.actor].is_beast():
			fields.likely_actor = cue.actor
	if holder != "":
		fields.likely_actor = holder


# The fields show what was chosen themselves: the panel is not built anew for
# it, which would take a text being written from under the hand.
func _write(number: int, cue: ScreenplayCue, line: String) -> void:
	var text := ScreenplayWriter.write_cue(cue, line)
	if _key.begins_with("step"):
		_key = _make_step_key(number, text)
	line_written.emit(number, text)


func _make_step_key(number: int, line: String) -> String:
	return "step %d %s" % [number, line]


func _add_ratios(ratio_id: StringName) -> void:
	_rows.add_child(StudioKit.make_label("STUDIO_RATIO"))
	var ratios := StudioKit.make_row([])
	for id: StringName in StudioScreen.RATIO_ICONS:
		var button := StudioKit.make_tool_button(StudioScreen.RATIO_ICONS[id], StudioScreen.RATIO_HINTS[id], ratio_picked.emit.bind(id))
		button.theme_type_variation = &"PrimaryButton" if id == ratio_id else &""
		ratios.add_child(button)
	_rows.add_child(ratios)
