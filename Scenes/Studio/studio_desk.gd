class_name StudioDesk
extends Control
## Lays out the studio around its picture: the header on top, what belongs
## to the film below the picture, and the panels at whatever side the writer
## dragged them to by their PanelGrip. The place and size of each panel are
## kept by DeskLayout. On a tall window the library or the inspector takes
## the place of the timeline while it is open.
## [codeblock]
## desk.set_up(header, picture, [status], transport)
## desk.commands = commands
## desk.arrange(is_wide, is_expanded)
## [/codeblock]

const GAP: int = 12
## Of a tall window, for the library or the inspector.
const SHEET_SHARE: float = 0.42
## Of a wide one, at most.
const SIDE_SHARE: float = 0.32

var commands: BoxContainer
var library: Control
var inspector: Control
var timeline: FilmTimeline
var is_library_open: bool = false
var is_inspector_open: bool = false
var layout := DeskLayout.load_saved()

var _is_wide: bool = false
var _is_expanded: bool = false
var _rows := VBoxContainer.new()
var _middle := HBoxContainer.new()
var _centre := VBoxContainer.new()
var _header: Control
var _transport: Control
var _library_edge := DeskSplitter.new(true)
var _inspector_edge := DeskSplitter.new(true)
var _timeline_edge := DeskSplitter.new(false)
var _zones: DropZones
## The panel's width and the timeline's scale when an edge was pressed.
var _width_before: float = 0.0
var _scale_before: float = 0.0


func _init() -> void:
	_rows.set_anchors_preset(Control.PRESET_FULL_RECT)
	_rows.add_theme_constant_override(&"separation", GAP)
	_middle.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_middle.add_theme_constant_override(&"separation", GAP)
	_centre.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_centre.add_theme_constant_override(&"separation", GAP)
	add_child(_rows)
	_rows.add_child(_middle)
	_middle.add_child(_centre)
	_library_edge.dragged.connect(_resize_library)
	_inspector_edge.dragged.connect(_resize_inspector)
	_timeline_edge.dragged.connect(_resize_timeline)
	_library_edge.pressed.connect(func() -> void: _width_before = library.custom_minimum_size.x)
	_inspector_edge.pressed.connect(func() -> void: _width_before = inspector.custom_minimum_size.x)
	_timeline_edge.pressed.connect(func() -> void: _scale_before = _get_timeline_scale())
	for edge: DeskSplitter in [_library_edge, _inspector_edge, _timeline_edge]:
		edge.released.connect(layout.save)


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		for control: Variant in [_library_edge, _inspector_edge, _timeline_edge, library, inspector, timeline]:
			if is_instance_valid(control) and (control as Control).get_parent() == null:
				(control as Control).free()


## What never moves: `picture` takes the room that is left, `below` stands
## right under it.
func set_up(header: Control, picture: Control, below: Array[Control], transport: Control) -> void:
	_header = header
	_transport = transport
	picture.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_centre.add_child(picture)
	for control: Control in below:
		_centre.add_child(control)
	_rows.add_child(header)
	_rows.add_child(transport)


## `is_expanded` leaves only the picture and its transport.
func arrange(is_wide: bool, is_expanded: bool) -> void:
	# A drag does not outlive the panels it was between.
	_close_zones()
	_is_wide = is_wide
	_is_expanded = is_expanded
	_header.visible = not is_expanded
	var above: Array[Control] = [_header]
	above.append_array(_get_controls(SIDE_TOP, true))
	above.append(_middle)
	above.append(_transport)
	above.append_array(_get_controls(SIDE_BOTTOM, false))
	_put(_rows, above)
	var across := _get_controls(SIDE_LEFT, true)
	across.append(_centre)
	across.append_array(_get_controls(SIDE_RIGHT, false))
	_put(_middle, across)


## The dots a panel is dragged by; the panel finds room for them.
func make_grip(panel: String) -> PanelGrip:
	var grip := PanelGrip.new(panel)
	grip.reset_requested.connect(reset)
	grip.gesture.begun.connect(_open_zones.bind(panel))
	grip.gesture.moved.connect(_hover_zones)
	grip.gesture.dropped.connect(_drop_panel.bind(panel))
	grip.gesture.cancelled.connect(_close_zones)
	return grip


## Every panel back where it was at first.
func reset() -> void:
	layout.reset()
	layout.save()
	arrange(_is_wide, _is_expanded)


func move_panel(panel: String, side: Side) -> void:
	if layout.move(_is_wide, panel, side):
		layout.save()
		arrange(_is_wide, _is_expanded)


# The panels at a side with the edges they are resized by, from the picture
# outwards, or the other way when `is_inwards`.
func _get_controls(side: Side, is_inwards: bool) -> Array[Control]:
	var found: Array[Control] = []
	if _is_wide and is_library_open and side == layout.get_library_side():
		library.custom_minimum_size = Vector2(_fit_width(layout.library_width), 0)
		found.append_array([_library_edge, library])
	for panel: String in layout.get_panels(_is_wide, side):
		match panel:
			DeskLayout.INSPECTOR when is_inspector_open:
				inspector.custom_minimum_size = Vector2(_fit_width(layout.inspector_width), 0)
				found.append_array([_inspector_edge, inspector])
			DeskLayout.TIMELINE:
				found.append_array(_get_timeline())
			DeskLayout.COMMANDS:
				commands.vertical = side == SIDE_LEFT or side == SIDE_RIGHT
				found.append(commands)
	if is_inwards:
		found.reverse()
	for control: Control in found:
		control.visible = not _is_expanded
	return found


func _fit_width(width: float) -> float:
	return minf(width, size.x * SIDE_SHARE) if size.x > 0.0 else width


# On a tall window, what is open instead of it.
func _get_timeline() -> Array[Control]:
	if not _is_wide and (is_library_open or is_inspector_open):
		var sheet := library if is_library_open else inspector
		sheet.custom_minimum_size = Vector2(0, roundf(size.y * SHEET_SHARE))
		return [sheet]
	timeline.set_height_scale(_get_timeline_scale())
	return [_timeline_edge, timeline]


# Makes `controls` the children of `parent`, in this order. What is in
# neither row any more (a closed panel) is taken out.
func _put(parent: Container, controls: Array[Control]) -> void:
	for child: Node in parent.get_children():
		if not controls.has(child):
			parent.remove_child(child)
	for index: int in controls.size():
		var control := controls[index]
		if control.get_parent() != parent:
			if control.get_parent() != null:
				control.get_parent().remove_child(control)
			parent.add_child(control)
		if control.get_index() != index:
			parent.move_child(control, index)


# A tall timeline must leave a low window its picture.
func _get_timeline_scale() -> float:
	var most := size.y * 0.45 / FilmTimeline.HEIGHT if size.y > 0.0 else DeskLayout.TIMELINE_SCALES.y
	return clampf(layout.timeline_scale, 1.0, maxf(1.0, most))


func _resize_library(by: Vector2) -> void:
	layout.set_library_width(_width_before + by.x * (1.0 if layout.get_library_side() == SIDE_LEFT else -1.0))
	arrange(_is_wide, _is_expanded)


func _resize_inspector(by: Vector2) -> void:
	var outwards := 1.0 if layout.get_side(true, DeskLayout.INSPECTOR) == SIDE_LEFT else -1.0
	layout.set_inspector_width(_width_before + by.x * outwards)
	arrange(_is_wide, _is_expanded)


func _resize_timeline(by: Vector2) -> void:
	var outwards := 1.0 if layout.get_side(_is_wide, DeskLayout.TIMELINE) == SIDE_TOP else -1.0
	layout.set_timeline_scale(_scale_before + by.y * outwards / FilmTimeline.GROWING_HEIGHT)
	arrange(_is_wide, _is_expanded)


func _open_zones(panel: String) -> void:
	_close_zones()
	_zones = DropZones.new(DeskLayout.get_choices(_is_wide)[panel])
	add_child(_zones)


func _hover_zones(to: Vector2) -> void:
	if _zones != null:
		_zones.hover(to)


func _close_zones() -> void:
	if _zones != null:
		_zones.queue_free()
		_zones = null


func _drop_panel(at: Vector2, panel: String) -> void:
	if _zones == null:
		return
	var side := _zones.find_side(at)
	_close_zones()
	if side >= 0:
		move_panel(panel, side as Side)
