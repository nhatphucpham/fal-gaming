class_name StudioBoard
extends Control
## The picture in the middle of the studio with what lies over it: the hands
## that move characters, a frame around whoever is chosen, the tools for
## what is chosen, and how large the picture is shown.
## [codeblock]
## board.fit(screenplay.get_frame_size())
## board.choose("Lan")
## board.show_tools("Lan", [[&"remove", "STUDIO_REMOVE", remove]])
## [/codeblock]

const ZOOMS: Array[float] = [0.5, 0.75, 1.0, 1.5, 2.0, 3.0]
## Kept free above the picture for the tools, where there is room.
const TOOLS_HEIGHT: float = 78.0
const TOOL_WIDTH: float = 58.0
const LEAST_SEEN: float = 60.0

var hands: StageHands
## Whether the picture leaves room for the tools instead of lying below them.
var has_room: bool = true:
	set(value):
		has_room = value
		_zoom_box.visible = value
		_place()

var _picture: StagePicture
var _frame := Vector2(9, 16)
var _zoom: float = 1.0
## How far the picture is dragged from the middle.
var _pan := Vector2.ZERO
var _chosen: String = ""
var _mark := Control.new()
var _tools := PanelContainer.new()
var _tool_row := StudioKit.make_row([])
var _zoom_box := PanelContainer.new()
var _zoom_label := StudioKit.make_label("100%", &"", true)


func _init(picture: StagePicture) -> void:
	_picture = picture
	hands = StageHands.new(picture)
	clip_contents = true
	_mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mark.set_anchors_preset(Control.PRESET_FULL_RECT)
	_mark.draw.connect(_draw_mark)
	for layer: Control in [picture, hands, _mark, _tools, _zoom_box]:
		add_child(layer)
	for box: PanelContainer in [_tools, _zoom_box]:
		box.add_theme_stylebox_override(&"panel", StudioTheme.make_box(StudioTheme.PANEL, 16, 6, 3))
	_tool_row.add_theme_constant_override(&"separation", 0)
	_tools.add_child(_tool_row)
	_tools.visible = false
	_zoom_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_zoom_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_zoom_label.custom_minimum_size.x = 70.0
	_zoom_label.size_flags_vertical = Control.SIZE_FILL
	var zoom_row := StudioKit.make_row([
		StudioKit.make_icon_button(&"minus", "STUDIO_PICTURE_SMALLER", zoom_by.bind(-1), TOOL_WIDTH), _zoom_label,
		StudioKit.make_icon_button(&"add", "STUDIO_PICTURE_LARGER", zoom_by.bind(1), TOOL_WIDTH),
	])
	zoom_row.add_theme_constant_override(&"separation", 0)
	_zoom_box.add_child(zoom_row)
	resized.connect(_place)
	_tools.minimum_size_changed.connect(_place_tools)
	_zoom_box.minimum_size_changed.connect(_place_tools)
	hands.wheel_turned.connect(func(by: int, at: Vector2) -> void: zoom_by(by, at))
	hands.picture_dragged.connect(func(by: Vector2) -> void:
		_pan += by
		_place())


## Shows a film of that frame as large as it fits.
func fit(frame: Vector2) -> void:
	if frame.aspect() != _frame.aspect():
		_zoom = 1.0
		_pan = Vector2.ZERO
	_frame = frame
	_place()


## Shows the picture larger (1) or smaller (-1), around `at` or its middle.
func zoom_by(by: int, at: Vector2 = Vector2.INF) -> void:
	var index := clampi(ZOOMS.find(_zoom) + by, 0, ZOOMS.size() - 1)
	var before := _picture.get_rect()
	if at == Vector2.INF:
		at = before.get_center()
	var share := (at - before.position) / before.size
	_zoom = ZOOMS[index]
	_place()
	_pan += at - (_picture.position + share * _picture.size)
	_place()


## Frames the character `actor_name`, "" for nobody.
func choose(actor_name: String) -> void:
	_chosen = actor_name
	redraw_mark()


## After the one chosen moved.
func redraw_mark() -> void:
	_mark.queue_redraw()


## The tools for what is chosen: [icon, hint, action, whether it can be used]
## each. No tools take the bar away.
func show_tools(title: String, tools: Array[Array]) -> void:
	StudioKit.empty(_tool_row)
	_tools.visible = not tools.is_empty()
	if tools.is_empty():
		return
	var label := StudioKit.make_label(title, &"", true)
	label.autowrap_mode = TextServer.AUTOWRAP_OFF
	label.add_theme_font_override(&"font", StudioTheme.BOLD)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.size_flags_vertical = Control.SIZE_FILL
	if title.length() > 16:
		label.custom_minimum_size.x = 170.0
		label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	var margin := MarginContainer.new()
	margin.add_theme_constant_override(&"margin_left", 12)
	margin.add_theme_constant_override(&"margin_right", 6)
	margin.add_child(label)
	_tool_row.add_child(margin)
	for tool: Array in tools:
		var button := StudioKit.make_icon_button(tool[0], tool[1], tool[2], TOOL_WIDTH)
		button.disabled = not tool[3]
		_tool_row.add_child(button)
	_place_tools()


func _place() -> void:
	var room := Rect2(Vector2.ZERO, size)
	if has_room:
		room = room.grow_individual(0, -TOOLS_HEIGHT, 0, 0)
	if room.size.x <= 0.0 or room.size.y <= 0.0:
		return
	var scale_to_fit := minf(room.size.x / _frame.x, room.size.y / _frame.y) * _zoom
	_picture.size = (_frame * scale_to_fit).floor()
	# Never quite out of sight.
	var most := ((room.size + _picture.size) / 2.0 - Vector2.ONE * LEAST_SEEN).max(Vector2.ZERO)
	_pan = _pan.clamp(-most, most) if _zoom > 1.0 else Vector2.ZERO
	_picture.position = (room.get_center() - _picture.size / 2.0 + _pan).floor()
	_zoom_label.text = "%d%%" % roundi(_zoom * 100.0)
	_place_tools()
	redraw_mark()


# In the middle; beside the zoom where both do not fit.
func _place_tools() -> void:
	_zoom_box.size = _zoom_box.get_combined_minimum_size()
	_zoom_box.position = Vector2(size.x - _zoom_box.size.x, 0)
	_tools.size = _tools.get_combined_minimum_size()
	var x := (size.x - _tools.size.x) / 2.0
	if _zoom_box.visible:
		x = minf(x, _zoom_box.position.x - _tools.size.x - StudioKit.GAP)
	_tools.position = Vector2(maxf(0.0, x), 0).floor()


func _draw_mark() -> void:
	if _chosen == "" or not _picture.visible or not _picture.stage.has_actor(_chosen) or _picture.stage.is_playing:
		return
	var around := _picture.stage.get_actor_rect(_chosen)
	if not around.has_area():
		return
	around.position += _picture.position
	_mark.draw_rect(around, StudioTheme.LAMP, false, 3.0)
	for corner: Vector2 in [Vector2(around.position.x, around.end.y), around.end]:
		_mark.draw_circle(corner, 9.0, StudioTheme.TEXT, true, -1.0, true)
		_mark.draw_circle(corner, 7.0, StudioTheme.PANEL, true, -1.0, true)
	var words := tr("STUDIO_SPOT_FORMAT") % roundi(_picture.stage.get_actor_x(_chosen))
	var font := StudioTheme.MEDIUM
	var wide := font.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, StudioTheme.SMALL_FONT_SIZE).x
	var tag := Rect2(around.get_center().x - wide / 2.0 - 10.0, maxf(around.position.y - 40.0, 2.0), wide + 20.0, 34.0)
	_mark.draw_style_box(_tag_box, tag)
	_mark.draw_string(font, tag.position + Vector2(10, 24), words, HORIZONTAL_ALIGNMENT_LEFT, -1, StudioTheme.SMALL_FONT_SIZE, StudioTheme.PANEL)


static var _tag_box := StudioTheme.make_box(StudioTheme.TEXT, 9)
