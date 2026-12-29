class_name LibraryPanel
extends PanelContainer
## The drawer beside the picture: a tab's things as pictures, to be tapped
## or dragged into the film. The tab "script" shows the script itself.
## [codeblock]
## library.item_tapped.connect(add)
## library.show_tab(LibraryShelves.PLACES, screenplay)
## [/codeblock]

signal close_pressed()
signal item_tapped(item: LibraryItem)
## Positions are global.
signal item_moved(item: LibraryItem, at: Vector2)
signal item_dropped(item: LibraryItem, at: Vector2)
signal drag_cancelled()

const COLUMN_WIDTH: float = 176.0
const GHOST_SIZE := Vector2(150, 150)
const GHOST_LIFT: float = 26.0

## Tools of the tab, right of its title.
var tools := StudioKit.make_row([])
## A button with words above the shelves, for what the tab is also there for.
var lead := StudioKit.make_rows()
var script_panel := ScriptPanel.new()

var _tab: StringName = &""
## What the shown shelves were made from.
var _shown_own: Array[String] = []
var _film: Screenplay
var _title := StudioKit.make_label("", &"TitleLabel")
var _search := LineEdit.new()
var _scroll := ScrollContainer.new()
var _rows := StudioKit.make_rows()
## Heading and grid of each shelf, for the search to hide.
var _sections: Array[Array] = []
var _cards: Dictionary[LibraryItem, LibraryCard] = {}
var _held: LibraryItem
var _ghost: Control
var _scroll_before: int = 0
var _was_dragged: bool = false
var _gesture := DragGesture.new()


func _init() -> void:
	add_theme_stylebox_override(&"panel", StudioTheme.make_box(StudioTheme.PANEL, 16, 14, 12))
	var page := StudioKit.make_rows()
	add_child(page)
	_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_title.size_flags_vertical = Control.SIZE_FILL
	_title.autowrap_mode = TextServer.AUTOWRAP_OFF
	_title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	tools.add_theme_constant_override(&"separation", 0)
	page.add_child(StudioKit.make_row([_title, tools, StudioKit.make_icon_button(&"close", "STUDIO_CLOSE_PANEL", close_pressed.emit, 52.0)]))
	_search.placeholder_text = "STUDIO_SEARCH"
	_search.right_icon = StudioIcons.get_icon(&"find", StudioTheme.TEXT_DIM)
	_search.custom_minimum_size.y = 52.0
	_search.text_changed.connect(func(_text: String) -> void: _filter())
	page.add_child(_search)
	page.add_child(lead)
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.scroll_deadzone = 12
	page.add_child(_scroll)
	# Room for the ring around a chosen card.
	var room := MarginContainer.new()
	room.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for side: StringName in [&"margin_left", &"margin_right", &"margin_top"]:
		room.add_theme_constant_override(side, 4)
	room.add_child(_rows)
	_scroll.add_child(room)
	page.add_child(script_panel)
	_scroll.resized.connect(_fit)
	_gesture.needs_hold = true
	_gesture.begun.connect(_begin_drag)
	_gesture.moved.connect(_move)
	_gesture.dropped.connect(_drop)
	_gesture.cancelled.connect(_cancel)


## Opens a tab with what the film has now.
func show_tab(tab: StringName, film: Screenplay) -> void:
	var is_other := tab != _tab
	_tab = tab
	_film = film
	_title.text = LibraryShelves.TABS[tab][1]
	script_panel.visible = tab == LibraryShelves.SCRIPT
	_scroll.visible = not script_panel.visible
	_search.visible = LibraryShelves.SEARCHED.has(tab)
	var is_changed := _describe_own() != _shown_own
	# What was just brought is on the first shelf.
	if is_other or is_changed and tab in [LibraryShelves.PROPS, LibraryShelves.SOUNDS]:
		_search.text = ""
		_scroll.scroll_vertical = 0
		_fill()
	elif is_changed and tab == LibraryShelves.PEOPLE:
		_fill()


## Lights the place the film is in.
func light(kind: LibraryItem.Kind, line: String) -> void:
	for item: LibraryItem in _cards:
		_cards[item].is_chosen = item.kind == kind and item.line == line


## Asks again for what is dragged to be let go.
func cancel() -> void:
	_gesture.forget()
	_drop_ghost()


# What the user can add to or change on the open tab.
func _describe_own() -> Array[String]:
	var described: Array[String] = []
	if _tab == LibraryShelves.PROPS:
		for pack: PropPack in PropPackShelf.list_packs():
			described.append(pack.text)
		return described
	if _tab == LibraryShelves.SOUNDS:
		for entry: OwnSounds.Entry in OwnSounds.list_entries():
			described.append(entry.id)
		return described
	if _film != null:
		for actor: ScreenplayActor in _film.cast.values():
			described.append(ScreenplayWriter.write_actor(actor))
	return described + CharacterShelf.list_names()


func _fill() -> void:
	cancel()
	StudioKit.empty(_rows)
	_cards.clear()
	_sections.clear()
	_shown_own = _describe_own()
	for shelf: LibraryShelves.Shelf in LibraryShelves.list(_tab, _film):
		var heading := StudioKit.make_label(shelf.title)
		heading.visible = shelf.title != ""
		_rows.add_child(heading)
		var grid := GridContainer.new()
		grid.add_theme_constant_override(&"h_separation", 12)
		grid.add_theme_constant_override(&"v_separation", 6)
		_rows.add_child(grid)
		_sections.append([heading, grid, shelf])
		for item: LibraryItem in shelf.items:
			_cards[item] = _make_card(item, shelf.shape)
			grid.add_child(_cards[item])
	_filter()
	_fit()


func _make_card(item: LibraryItem, shape: float) -> LibraryCard:
	var tap := func() -> void:
		if not _was_dragged:
			item_tapped.emit(item)
	var card := LibraryCard.make_pictured(item.title, item.still, shape, tap) if item.still != null else LibraryCard.make_row(item.title, item.icon, item.color, tap)
	card.mouse_default_cursor_shape = Control.CURSOR_DRAG
	card.gui_input.connect(func(event: InputEvent) -> void:
		var button := event as InputEventMouseButton
		if button != null and button.pressed:
			_held = item
			_was_dragged = false
		_gesture.feed(event))
	return card


func _fit() -> void:
	for section: Array in _sections:
		var grid: GridContainer = section[1]
		var is_pictured := (section[2] as LibraryShelves.Shelf).items.any(func(item: LibraryItem) -> bool: return item.still != null)
		grid.columns = maxi(2, floori(_scroll.size.x / COLUMN_WIDTH)) if is_pictured else maxi(1, floori(_scroll.size.x / (COLUMN_WIDTH * 2.0)))


func _filter() -> void:
	var wanted := ScreenplayVocabulary.fold(_search.text.strip_edges())
	for section: Array in _sections:
		var shelf: LibraryShelves.Shelf = section[2]
		var found := 0
		for item: LibraryItem in shelf.items:
			_cards[item].visible = wanted == "" or ScreenplayVocabulary.fold(item.title).contains(wanted) or item.kind == LibraryItem.Kind.ACTOR and ScreenplayVocabulary.fold(item.line).contains(wanted)
			found += int(_cards[item].visible)
		(section[0] as Control).visible = found > 0 and shelf.title != ""
		(section[1] as Control).visible = found > 0


# --- Dragging ---

func _begin_drag() -> void:
	_was_dragged = true
	_scroll_before = _scroll.scroll_vertical


func _move(to: Vector2) -> void:
	# The list keeps still under a finger that drags something out of it.
	_scroll.scroll_vertical = _scroll_before
	if _ghost == null:
		_ghost = _make_ghost()
		add_child(_ghost, false, Node.INTERNAL_MODE_BACK)
	# Above the finger, which would hide it.
	_ghost.global_position = to - Vector2(_ghost.size.x / 2.0, _ghost.size.y + GHOST_LIFT)
	item_moved.emit(_held, to)


func _make_ghost() -> Control:
	var ghost: Control
	if _held.still != null:
		ghost = StillPicture.new(_held.still)
		var shown := _cards[_held].size
		ghost.size = Vector2(shown.x, shown.y - LibraryCard.NAME_HEIGHT).min(GHOST_SIZE * Vector2(1.4, 1.0))
		ghost.modulate.a = 0.85
	else:
		ghost = StudioKit.make_chip(_held.title, true, func() -> void: pass, 0.0)
		ghost.size = ghost.get_combined_minimum_size()
		ghost.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ghost.top_level = true
	ghost.z_index = 10
	return ghost


func _drop(at: Vector2) -> void:
	_drop_ghost()
	item_dropped.emit(_held, at)


func _cancel() -> void:
	_drop_ghost()
	drag_cancelled.emit()


func _drop_ghost() -> void:
	if _ghost != null:
		_ghost.queue_free()
		_ghost = null
