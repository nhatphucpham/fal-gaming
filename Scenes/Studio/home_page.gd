class_name HomePage
extends StudioSheet
## Where a film begins: a new one in any frame, the films on this device
## with the latest first, and finished little films to start from.
## [codeblock]
## var home := HomePage.new(file_name)
## home.film_picked.connect(open_file)
## [/codeblock]

signal film_picked(file_name: String)
signal new_requested(ratio_id: StringName)
signal template_picked(text: String)
signal import_requested()

const HOME_WIDTH: float = 1900.0
const CARD_WIDTH: float = 320.0
const NEW_HEIGHT: float = 96.0
const WIDE: float = 16.0 / 9.0

var _grids: Array[GridContainer] = []


## `present` is the open film's file.
func _init(present: String) -> void:
	max_width = HOME_WIDTH
	super("STUDIO_HOME")
	title_row.add_child(StudioKit.make_icon_button(&"import", "STUDIO_IMPORT", _leave_with.bind(import_requested)))
	var beginnings := StudioKit.make_row([])
	for id: StringName in StudioScreen.RATIO_ICONS:
		var button := StudioKit.make_icon_text_button(StudioScreen.RATIO_ICONS[id], StudioScreen.RATIO_HINTS[id], _leave_with.bind(new_requested, id))
		button.alignment = HORIZONTAL_ALIGNMENT_CENTER
		button.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		button.custom_minimum_size.y = NEW_HEIGHT
		button.theme_type_variation = &"PrimaryButton"
		beginnings.add_child(button)
	body.add_child(beginnings)
	body.add_child(StudioKit.make_label("STUDIO_LIBRARY"))
	var films := _add_grid()
	for file_name: String in ScreenplayShelf.list_recent():
		var card := _make_card(ScreenplayShelf.read(file_name), file_name, _leave_with.bind(film_picked, file_name))
		card.name = file_name.validate_node_name()
		card.is_chosen = file_name == present
		films.add_child(card)
	body.add_child(StudioKit.make_label("STUDIO_TEMPLATES"))
	var templates := _add_grid()
	for template: ScreenplayTemplates.Template in ScreenplayTemplates.list():
		var card := _make_card(template.text, template.title, _leave_with.bind(template_picked, template.text))
		card.name = template.id
		card.tooltip_text = "%s\n%s" % [template.title, template.about]
		templates.add_child(card)
	resized.connect(_fit_grids)


func _add_grid() -> GridContainer:
	var room := MarginContainer.new()
	room.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for side: StringName in [&"margin_left", &"margin_right", &"margin_top"]:
		room.add_theme_constant_override(side, 4)
	body.add_child(room)
	var grid := GridContainer.new()
	grid.add_theme_constant_override(&"h_separation", 16)
	grid.add_theme_constant_override(&"v_separation", 10)
	room.add_child(grid)
	_grids.append(grid)
	return grid


func _make_card(script: String, other_title: String, action: Callable) -> LibraryCard:
	var play := ScreenplayParser.parse(script)
	var title := play.title if play.title != "" else other_title
	return LibraryCard.make_pictured(title, StillPainter.Order.new(script, StillPainter.Moment.POSTER), WIDE, action, StudioTheme.PANEL)


func _fit_grids() -> void:
	for grid: GridContainer in _grids:
		grid.columns = maxi(2, floori(minf(size.x - MARGIN * 2.0, HOME_WIDTH) / CARD_WIDTH))


func _leave_with(request: Signal, value: Variant = null) -> void:
	close()
	if value == null:
		request.emit()
	else:
		request.emit(value)
