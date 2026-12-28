class_name ToolRail
extends BoxContainer
## The tabs of the library as icons, beside the picture or, on a tall
## window, below everything. The open one is lit; a second tap closes it.

## "" for none.
signal tab_changed(tab: StringName)

const WIDTH: float = 68.0

var tab: StringName = &"":
	set(value):
		tab = value
		for id: StringName in _buttons:
			_buttons[id].theme_type_variation = &"PrimaryButton" if id == tab else &"QuietButton"

var _buttons: Dictionary[StringName, PressButton] = {}


func _init() -> void:
	add_theme_constant_override(&"separation", 4)
	for id: StringName in LibraryShelves.TABS:
		_buttons[id] = StudioKit.make_icon_button(LibraryShelves.TABS[id][0], LibraryShelves.TABS[id][1], _press.bind(id), 0.0)
		_buttons[id].custom_minimum_size.x = WIDTH
		add_child(_buttons[id])


func _press(id: StringName) -> void:
	tab = id if tab != id else &""
	tab_changed.emit(tab)
