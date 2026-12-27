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

var body := StudioKit.make_rows()
## Above the body, does not scroll.
var head := StudioKit.make_rows()
var foot := StudioKit.make_rows()

var _scroll := ScrollContainer.new()


func _init(title: String = "") -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var ground := ColorRect.new()
	ground.color = Palette.BACKDROP
	ground.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(ground)
	var rows := StudioKit.make_rows()
	rows.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, MARGIN)
	add_child(rows)
	if title != "":
		var name_label := StudioKit.make_label(title, &"Label")
		name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		rows.add_child(StudioKit.make_row([StudioKit.make_button("STUDIO_BACK", close, 170.0), name_label]))
	rows.add_child(head)
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.scroll_deadzone = 12
	rows.add_child(_scroll)
	_scroll.add_child(body)
	rows.add_child(foot)


func close() -> void:
	closed.emit()
	queue_free()
