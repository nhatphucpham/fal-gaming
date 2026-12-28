class_name ActionGrid
extends VBoxContainer
## Everything a character can do as little pictures of them doing it, one
## group open at a time so that the list stays short.

signal picked(action: ScreenplayCue)

const COLUMNS: int = 3
const GAP: int = 8

var _actor_line: String = ""
var _chosen_id: StringName = &""
var _chosen_mood: StringName = &""
var _preview: ActionPreview
var _groups: Array[ActionPreview.Group] = []
var _open: int = 0
var _headings: Array[PressButton] = []
var _grids: Array[GridContainer] = []
var _cards: Dictionary[ScreenplayCue, LibraryCard] = {}


func _init() -> void:
	add_theme_constant_override(&"separation", GAP)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL


## `present`: what they do now, null for standing.
func show_actor(actor: ScreenplayActor, present: ScreenplayCue) -> void:
	_chosen_id = present.id if present != null else &"act.stand"
	_chosen_mood = present.mood_id if present != null and present.id == &"act.face" else &""
	var line := ScreenplayWriter.write_actor(actor)
	if line != _actor_line:
		_actor_line = line
		# A copy: the actor's own object goes with its script.
		_preview = ActionPreview.new(CharacterSamples.read(line))
		_groups = _preview.list_groups().filter(func(group: ActionPreview.Group) -> bool: return group.cues.values()[0].kind == ScreenplayCue.ACT)
		_open = _find_group()
		_fill()
	_light()


# Where what they do now is shown.
func _find_group() -> int:
	for index: int in _groups.size():
		if _chosen_id != &"act.stand" and _groups[index].cues.values().any(_is_chosen):
			return index
	return mini(1, _groups.size() - 1)


func _is_chosen(cue: ScreenplayCue) -> bool:
	return cue.id == _chosen_id and (_chosen_mood == &"" or cue.mood_id == _chosen_mood)


func _fill() -> void:
	StudioKit.empty(self)
	_headings.clear()
	_grids.clear()
	_cards.clear()
	for index: int in _groups.size():
		var heading := StudioKit.make_icon_text_button(&"more", _groups[index].title, _toggle.bind(index))
		heading.theme_type_variation = &"QuietButton"
		heading.custom_minimum_size.y = 48.0
		add_child(heading)
		_headings.append(heading)
		var grid := GridContainer.new()
		grid.columns = COLUMNS
		grid.add_theme_constant_override(&"h_separation", GAP + 4)
		grid.add_theme_constant_override(&"v_separation", 2)
		add_child(grid)
		_grids.append(grid)
	_show_open()


func _toggle(index: int) -> void:
	_open = index if _open != index else -1
	_show_open()
	_light()


func _show_open() -> void:
	for index: int in _groups.size():
		StudioKit.set_icon(_headings[index], &"down" if index == _open else &"more")
		_grids[index].visible = index == _open
		if index == _open and _grids[index].get_child_count() == 0:
			_fill_grid(index)


func _fill_grid(index: int) -> void:
	for phrase: String in _groups[index].cues:
		var cue := _groups[index].cues[phrase]
		var order := StillPainter.Order.new("Khung: vuông\n" + _preview.write(cue), StillPainter.Moment.STEP)
		_cards[cue] = LibraryCard.make_pictured(LibraryShelves.capitalize(phrase), order, 1.0, func() -> void: picked.emit(cue))
		_grids[index].add_child(_cards[cue])


func _light() -> void:
	for cue: ScreenplayCue in _cards:
		_cards[cue].is_chosen = _is_chosen(cue)
