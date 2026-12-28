class_name PackSheet
extends StudioSheet
## A prop from a file, looked at before it is taken in: on one page from
## every side, open and shut, in every colour, and in the hands of people of
## every build. "Chốt" keeps it, "Cần sửa" copies what is wrong for whoever
## drew it. Until then the store has it for this page only.
## [codeblock]
## var sheet := PackSheet.new(pack)
## sheet.decided.connect(func(word: String) -> void: say(word))
## add_child(sheet)
## [/codeblock]

## What came of it, in words for the user.
signal decided(word: String)

const PAGE_WIDTH: float = 1900.0
const WIDE: float = 1300.0
const VIEW_NAMES: Dictionary[StringName, String] = {
	&"side": "STUDIO_PACK_SIDE", &"quarter": "STUDIO_PACK_QUARTER", &"front": "STUDIO_PACK_FRONT", &"behind": "STUDIO_PACK_BEHIND", &"above": "STUDIO_PACK_ABOVE",
}
## How far the holder is turned to us, for each of the views.
const AIMS: Array[float] = [0.0, 45.0, 90.0, -90.0, INF]
## Everybody a hold may differ for.
const PEOPLE: Dictionary[String, String] = {
	"STUDIO_PACK_WOMAN": "nữ, tay không, tóc dài đen, áo đỏ", "STUDIO_PACK_STOUT": "nam, mập, tay không", "STUDIO_PACK_SCHOLAR": "nam, thư sinh, tay không",
	"STUDIO_PACK_ELDER": "ông lão, tay không", "STUDIO_PACK_CHILD": "bé gái",
}

var _pack: PropPack
var _grid := GridContainer.new()
var _cells: Array[PackCell] = []
var _note := LineEdit.new()
var _missing := StudioKit.make_label("", &"ProblemLabel", true)
var _color := ScreenplayActor.NO_COLOR
var _opening: float = 0.0
var _is_used: bool = false
var _now: float = 0.0
## The cells still to be shown as they should be: one each frame, each is
## work for a whole one.
var _waiting: Array[PackCell] = []
var _missed: Dictionary[PackCell, String] = {}
var _titles: Dictionary[PackCell, String] = {}


func _init(pack: PropPack) -> void:
	max_width = PAGE_WIDTH
	super("STUDIO_PACK")
	_pack = pack
	PropPackShelf.show(pack)
	title_row.add_child(StudioKit.make_label("%s, %d × %d" % [", ".join(pack.names), roundi(pack.size.x), roundi(pack.size.y)], &"DimLabel", true))
	head.add_child(_make_tools())
	_missing.visible = false
	head.add_child(_missing)
	_grid.add_theme_constant_override(&"h_separation", 24)
	_grid.add_theme_constant_override(&"v_separation", 8)
	_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(_grid)
	_add_block("STUDIO_PACK_ALONE", func(index: int, caption: String) -> PackCell: return PackCell.make_standing(pack, PropPack.STANDING[index], caption))
	if pack.hold_id != &"":
		for person: String in PEOPLE:
			var play := ScreenplayParser.parse("Nhân vật A: %s" % PEOPLE[person])
			var worn := SideCasting.make_look(play.cast["A"])
			_add_block(person, func(index: int, caption: String) -> PackCell: return PackCell.make_held(pack, worn, AIMS[index], caption))
	foot.add_child(_make_answers())
	resized.connect(_fit_columns)
	closed.connect(PropPackShelf.let_go)
	_refresh()


func _process(delta: float) -> void:
	if _pack.is_restless:
		_now += delta
		for cell: PackCell in _cells:
			cell.show_time(_now)
	if _waiting.is_empty():
		return
	var cell: PackCell = _waiting.pop_front()
	if cell.show_state(_color, _opening, _is_used):
		_missed.erase(cell)
	else:
		_missed[cell] = tr(_titles[cell])
	if _waiting.is_empty():
		_show_missed()


func _make_tools() -> Control:
	var tools := StudioKit.make_flow()
	if _pack.hold_id != &"":
		tools.add_child(StudioKit.make_switch("STUDIO_PACK_USED", _is_used, func(is_on: bool) -> void:
			_is_used = is_on
			_refresh()))
		tools.get_child(0).size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	if _pack.open_seconds > 0.0:
		tools.add_child(_make_name("STUDIO_PACK_OPENING"))
		var slider := HSlider.new()
		slider.max_value = 1.0
		slider.step = 0.01
		slider.custom_minimum_size = Vector2(320.0, StudioKit.ROW_HEIGHT)
		slider.value_changed.connect(func(value: float) -> void:
			_opening = value
			_refresh())
		tools.add_child(slider)
	if not _pack.colors.is_empty():
		tools.add_child(_make_name("STUDIO_PACK_COLOR"))
		tools.add_child(_make_swatch(_pack.main_color, ScreenplayActor.NO_COLOR))
		for color: Color in _pack.colors:
			tools.add_child(_make_swatch(color, color))
	return tools


static func _make_name(text: String) -> Label:
	var label := StudioKit.make_label(text)
	label.autowrap_mode = TextServer.AUTOWRAP_OFF
	label.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	return label


func _make_swatch(shown: Color, value: Color) -> Control:
	var button := StudioKit.make_button("", func() -> void:
		_color = value
		_refresh(), StudioKit.ROW_HEIGHT)
	for state: StringName in [&"normal", &"hover", &"pressed", &"hover_pressed"]:
		button.add_theme_stylebox_override(state, StudioTheme.make_box(shown))
	return button


func _add_block(title: String, make: Callable) -> void:
	var block := StudioKit.make_rows()
	block.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	block.add_child(StudioKit.make_label(title, &"Label"))
	var row := StudioKit.make_row([])
	block.add_child(row)
	for index: int in PropPack.STANDING.size():
		var cell: PackCell = make.call(index, VIEW_NAMES[PropPack.STANDING[index]])
		_cells.append(cell)
		_titles[cell] = title
		row.add_child(cell)
	_grid.add_child(block)


func _make_answers() -> Control:
	_note.placeholder_text = "STUDIO_PACK_NOTE"
	_note.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_note.custom_minimum_size.y = StudioKit.ROW_HEIGHT
	_note.add_theme_stylebox_override(&"normal", StudioTheme.make_box(StudioTheme.PANEL))
	_note.text_submitted.connect(func(_text: String) -> void: ask_for_change())
	var keep := StudioKit.make_icon_text_button(&"check", "STUDIO_PACK_KEEP", keep_pack, 220.0)
	keep.theme_type_variation = &"PrimaryButton"
	var answers := StudioKit.make_row([_note, StudioKit.make_icon_text_button(&"edit", "STUDIO_PACK_CHANGE", ask_for_change, 220.0), keep])
	return answers


func keep_pack() -> void:
	_decide("STUDIO_PACK_KEPT_FORMAT" if PropPackShelf.keep(_pack) else "STUDIO_PACK_NOT_KEPT_FORMAT")


## The note goes to the clipboard, to be sent to who drew it.
func ask_for_change() -> void:
	var note := _note.text.strip_edges()
	DisplayServer.clipboard_set(tr("STUDIO_PACK_ASK_FORMAT") % [_pack.names[0], _pack.id, note if note != "" else "…"])
	_decide("STUDIO_PACK_ASKED_FORMAT")


func _decide(word: String) -> void:
	close()
	decided.emit(tr(word) % _pack.names[0])


func _refresh() -> void:
	_waiting = _cells.duplicate()
	# What stands by itself follows the slider at once.
	while not _waiting.is_empty() and _titles[_waiting[0]] == "STUDIO_PACK_ALONE":
		_waiting.pop_front().show_state(_color, _opening, _is_used)


func _show_missed() -> void:
	var people: Array[String] = []
	for title: String in _missed.values():
		if not people.has(title):
			people.append(title)
	_missing.visible = not people.is_empty()
	_missing.text = tr("STUDIO_PACK_MISSED_FORMAT") % ", ".join(people)


# All on one page where the window is large enough.
func _fit_columns() -> void:
	const AROUND: float = 330.0 ## What is above and below the pictures.
	const TITLE: float = 46.0
	_grid.columns = 2 if size.x >= WIDE else 1
	var rows := ceilf(_grid.get_child_count() / float(_grid.columns))
	for cell: PackCell in _cells:
		cell.set_height((size.y - AROUND) / rows - TITLE)
