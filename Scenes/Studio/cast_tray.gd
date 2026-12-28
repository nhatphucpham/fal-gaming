class_name CastTray
extends ScrollContainer
## The film's characters below the picture, each to be dragged into it. A
## large cast scrolls below its first two rows.

signal name_pressed(actor_name: String)
## Positions are global.
signal actor_moved(actor_name: String, at: Vector2)
signal actor_dropped(actor_name: String, at: Vector2)
signal drag_cancelled()

const CHIP_HEIGHT: float = 44.0
## A name of more letters is cut to this width.
const LONG_NAME: int = 20
const LONG_CHIP_WIDTH: float = 220.0
const ROW_GAP: int = 6
const MAX_ROWS: int = 2

var _chips := HFlowContainer.new()
var _gesture := DragGesture.new()
## Who is dragged, and the chip that follows the pointer.
var _held: String = ""
var _ghost: PressButton
## The tray keeps still under a finger that drags a name.
var _scroll_before: int = 0


func _init() -> void:
	horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_chips.alignment = FlowContainer.ALIGNMENT_CENTER
	_chips.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_chips.add_theme_constant_override(&"h_separation", 8)
	_chips.add_theme_constant_override(&"v_separation", ROW_GAP)
	_chips.minimum_size_changed.connect(_fit)
	add_child(_chips)
	_gesture.begun.connect(func() -> void: _scroll_before = scroll_vertical)
	_gesture.moved.connect(_move)
	_gesture.dropped.connect(_drop)
	_gesture.cancelled.connect(_cancel)


func show_cast(names: Array[String]) -> void:
	StudioKit.empty(_chips)
	_ghost = null
	for actor_name: String in names:
		var chip := _make_chip(actor_name)
		chip.pressed.connect(name_pressed.emit.bind(actor_name))
		chip.mouse_default_cursor_shape = Control.CURSOR_DRAG
		chip.gui_input.connect(func(event: InputEvent) -> void:
			_held = actor_name
			_gesture.feed(event))
		_chips.add_child(chip)


func has_names() -> bool:
	return _chips.get_child_count() > 0


func _fit() -> void:
	var row := (_chips.get_child(0) as Control).get_combined_minimum_size().y if has_names() else 0.0
	custom_minimum_size.y = minf(_chips.get_combined_minimum_size().y, (row + ROW_GAP) * MAX_ROWS - ROW_GAP)


func _make_chip(actor_name: String) -> PressButton:
	var chip := StudioKit.make_chip(actor_name, false, func() -> void: pass, 60.0)
	chip.custom_minimum_size.y = CHIP_HEIGHT
	if actor_name.length() > LONG_NAME:
		chip.custom_minimum_size.x = LONG_CHIP_WIDTH
		chip.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	return chip


func _move(to: Vector2) -> void:
	scroll_vertical = _scroll_before
	if _ghost == null:
		_ghost = _make_chip(_held)
		_ghost.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_ghost.top_level = true
		_ghost.z_index = 1
		add_child(_ghost, false, Node.INTERNAL_MODE_BACK)
	# Above the finger, which would hide it.
	_ghost.global_position = to - Vector2(_ghost.size.x / 2.0, CHIP_HEIGHT * 1.6)
	actor_moved.emit(_held, to)


func _drop(at: Vector2) -> void:
	_drop_ghost()
	actor_dropped.emit(_held, at)


func _cancel() -> void:
	_drop_ghost()
	drag_cancelled.emit()


func _drop_ghost() -> void:
	if _ghost != null:
		_ghost.queue_free()
		_ghost = null
