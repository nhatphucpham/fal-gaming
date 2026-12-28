class_name StudioSheet
extends Control
## A page of the studio laid over the one before: a title with a button to
## go back, a body that scrolls and a foot that stays.
## [codeblock]
## var sheet := StudioSheet.new("STUDIO_CAST")
## sheet.body.add_child(...)
## add_child(sheet)
## [/codeblock]

signal closed()

const MARGIN: int = 16
## On a wide window the page stays a readable column in the middle.
const MAX_WIDTH: float = 1100.0

var max_width: float = MAX_WIDTH
## The way back and the title; empty on a page without one.
var title_row := StudioKit.make_row([])
var body := StudioKit.make_rows()
## Above the body, does not scroll.
var head := StudioKit.make_rows()
var foot := StudioKit.make_rows()

var _scroll := ScrollContainer.new()
var _rows := StudioKit.make_rows()


func _init(title: String = "") -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var ground := ColorRect.new()
	ground.color = StudioTheme.GROUND
	ground.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(ground)
	add_child(_rows)
	if title != "":
		var name_label := StudioKit.make_label(title, &"TitleLabel")
		name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		name_label.size_flags_vertical = Control.SIZE_FILL
		title_row.add_child(StudioKit.make_icon_button(&"back", "STUDIO_BACK", close))
		title_row.add_child(name_label)
	_rows.add_child(title_row)
	title_row.visible = title != ""
	_rows.add_child(head)
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.scroll_deadzone = 12
	_rows.add_child(_scroll)
	_scroll.add_child(body)
	_rows.add_child(foot)
	resized.connect(_fit_rows)
	_fit_rows()


func _fit_rows() -> void:
	var side := maxf(MARGIN, floorf((size.x - max_width) / 2.0))
	_rows.set_anchors_preset(Control.PRESET_FULL_RECT)
	_rows.offset_left = side
	_rows.offset_right = -side
	_rows.offset_top = MARGIN
	_rows.offset_bottom = -MARGIN


func close() -> void:
	# Who hears of it must not count this page as still open.
	queue_free()
	closed.emit()
