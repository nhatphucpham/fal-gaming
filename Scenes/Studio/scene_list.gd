class_name SceneList
extends PanelContainer
## The scenes beside the picture on a wide window: name and length, the
## playing one lit, a press goes there.

signal scene_picked(line_number: int)

var _outline: FilmOutline
var _current: int = -1
var _heading := StudioKit.make_row([])
var _rows := StudioKit.make_rows()
var _buttons: Array[PressButton] = []


func _init() -> void:
	custom_minimum_size.x = DeskLayout.SCENES_WIDTH
	add_theme_stylebox_override(&"panel", StudioTheme.make_box(StudioTheme.GROUND, 0, 0, 0))
	var page := StudioKit.make_rows()
	add_child(page)
	page.add_child(_heading)
	var title := StudioKit.make_label("STUDIO_SCENE_LIST", &"DimLabel")
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_heading.add_child(title)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page.add_child(scroll)
	scroll.add_child(_rows)


## Room beside the title for the grip the panel is dragged by.
func add_grip(grip: PanelGrip) -> void:
	_heading.add_child(grip)


## Null empties the list.
func show_film(outline: FilmOutline) -> void:
	_outline = outline
	_current = -1
	_buttons.clear()
	StudioKit.empty(_rows)
	if outline == null:
		return
	for index: int in outline.scenes.size():
		var scene := outline.scenes[index]
		var button := StudioKit.make_step_button("%d. %s\n%s" % [index + 1, scene.name, FilmOutline.as_clock(scene.end - scene.start)], StudioTheme.LINE, scene_picked.emit.bind(scene.line))
		_buttons.append(button)
		_rows.add_child(button)
	show_time(0.0)


func show_time(time: float) -> void:
	if _outline == null:
		return
	var index := _outline.find_at(time)
	if index == _current:
		return
	_current = index
	for place: int in _buttons.size():
		StudioKit.set_step_color(_buttons[place], StudioTheme.LAMP if place == index else StudioTheme.LINE)
