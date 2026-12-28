class_name ScriptPanel
extends VBoxContainer
## The script beside the picture, line by line: what goes on now is shaded,
## what was changed last is lit, and what is wrong says why. A tap on a line
## goes there.

## A line, from 1.
signal line_picked(line_number: int)

const MARGIN := Vector2(12, 6)
const FONT_SIZE: int = 18
const STRIP_WIDTH: float = 4.0
## Beyond what is in view, for the first moment of a scroll.
const DRAWN_AROUND: float = 200.0

static var _changed_box := StudioTheme.make_box(Color(StudioTheme.LAMP, 0.55), 8)
static var _present_box := StudioTheme.make_box(StudioTheme.GROUND, 8)


class Row:
	extends RefCounted
	var number: int
	var text: TextParagraph
	var problem: TextParagraph
	var color: Color
	var is_heading: bool
	var is_changed: bool
	var top: float
	var tall: float
	## When its step goes on; NAN for none.
	var start: float = NAN
	var end: float = NAN


var _rows: Array[Row] = []
var _lines: PackedStringArray = []
var _changed: Array[String] = []
var _cues: Array[ScreenplayCue] = []
var _problems: Dictionary[int, String] = {}
var _present: Array[Row] = []
var _wide: float = 0.0
var _time: float = 0.0
var _pressed_at := Vector2.INF
var _scroll := ScrollContainer.new()
var _page := Control.new()


func _init() -> void:
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.scroll_deadzone = 12
	add_child(_scroll)
	_page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_page.mouse_filter = Control.MOUSE_FILTER_PASS
	_page.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_page.draw.connect(_draw_page)
	_page.gui_input.connect(_on_page_input)
	_page.resized.connect(_lay_out)
	_scroll.add_child(_page)
	_scroll.get_v_scroll_bar().value_changed.connect(func(_value: float) -> void: _page.queue_redraw())
	visibility_changed.connect(_lay_out)


## Shows a script; `plan` is null while it cannot be performed.
## `is_changed`: the same film as before, whose new lines are lit.
func show_script(source: String, plan: StageTimeline, is_changed: bool) -> void:
	var lines := source.split("\n")
	if is_changed and lines != _lines:
		_changed.clear()
		for line: String in lines:
			if not _lines.has(line) and line.strip_edges() != "":
				_changed.append(line)
	elif not is_changed and plan == null:
		_changed.clear()
	_lines = lines
	_problems.clear()
	_cues.assign(plan.cues if plan != null else [])
	if plan == null:
		var draft := ScreenplayDraft.new(source)
		_problems = draft.problems
		_cues.assign(draft.play.cues)
	_wide = 0.0
	_lay_out()
	_reveal_changed.call_deferred()


func show_time(time: float) -> void:
	_time = time
	var present := _rows.filter(func(row: Row) -> bool: return row.start <= time and time < row.end)
	if present != _present:
		_present.assign(present)
		_page.queue_redraw()


# Only while it is seen: a long script takes a moment.
func _lay_out() -> void:
	if not is_visible_in_tree() or _page.size.x <= 0.0 or _page.size.x == _wide:
		return
	_wide = _page.size.x
	_rows.clear()
	_present.clear()
	var cues: Dictionary[int, ScreenplayCue] = {}
	for cue: ScreenplayCue in _cues:
		cues[cue.line_number] = cue
	var top := 0.0
	for index: int in _lines.size():
		if _lines[index].strip_edges() == "":
			top += MARGIN.y * 2.0
			continue
		var row := _make_row(index, cues.get(index + 1))
		row.top = top
		top += row.tall
		_rows.append(row)
	_page.custom_minimum_size.y = top + MARGIN.y
	show_time(_time)
	_page.queue_redraw()


func _make_row(index: int, cue: ScreenplayCue) -> Row:
	var row := Row.new()
	var line := _lines[index].strip_edges()
	row.number = index + 1
	row.is_heading = cue != null and cue.kind == ScreenplayCue.SCENE
	row.is_changed = _changed.has(_lines[index])
	row.color = StudioKit.KIND_COLORS.get(cue.kind, StudioTheme.TEXT) if cue != null else StudioTheme.LINE
	row.text = _make_text(line, StudioTheme.BOLD if row.is_heading else StudioTheme.MEDIUM)
	row.tall = row.text.get_size().y + MARGIN.y * 2.0
	if cue != null and not row.is_heading:
		row.start = cue.start
		row.end = cue.get_end()
	if _problems.has(index):
		row.color = StudioTheme.TALLY
		row.problem = _make_text(_problems[index], StudioTheme.MEDIUM)
		row.tall += row.problem.get_size().y
	return row


func _make_text(text: String, font: Font) -> TextParagraph:
	var made := TextParagraph.new()
	made.width = _wide - MARGIN.x * 2.0
	made.add_string(text, font, FONT_SIZE)
	return made


func _reveal_changed() -> void:
	for row: Row in _rows:
		if row.is_changed:
			var seen := Rect2(0, _scroll.scroll_vertical, 1, _scroll.size.y)
			if not seen.encloses(Rect2(0, row.top, 1, row.tall)):
				_scroll.scroll_vertical = roundi(row.top - _scroll.size.y / 3.0)
			return


func _draw_page() -> void:
	var from := _scroll.scroll_vertical - DRAWN_AROUND
	var to := _scroll.scroll_vertical + _scroll.size.y + DRAWN_AROUND
	for row: Row in _rows:
		if row.top + row.tall < from or row.top > to:
			continue
		var place := Rect2(0, row.top, _wide, row.tall)
		if row.is_changed:
			_page.draw_style_box(_changed_box, place)
		elif _present.has(row):
			_page.draw_style_box(_present_box, place)
		if row.color != StudioTheme.LINE and not row.is_heading:
			_page.draw_rect(Rect2(2, row.top + MARGIN.y, STRIP_WIDTH, row.tall - MARGIN.y * 2.0), row.color)
		var ink := StudioTheme.TEXT if row.color != StudioTheme.LINE else StudioTheme.TEXT_DIM
		row.text.draw(_page.get_canvas_item(), place.position + MARGIN, ink)
		if row.problem != null:
			row.problem.draw(_page.get_canvas_item(), place.position + MARGIN + Vector2(0, row.text.get_size().y), StudioTheme.ALERT)


# A tap; a finger that moves on scrolls.
func _on_page_input(event: InputEvent) -> void:
	var button := event as InputEventMouseButton
	if button == null or button.button_index != MOUSE_BUTTON_LEFT:
		return
	if button.pressed:
		_pressed_at = button.global_position
		return
	if _pressed_at.distance_to(button.global_position) > DragGesture.SLOP_PX:
		return
	for row: Row in _rows:
		if button.position.y >= row.top and button.position.y < row.top + row.tall:
			line_picked.emit(row.number)
			return
