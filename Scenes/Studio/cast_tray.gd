class_name CastTray
extends HFlowContainer
## The film's characters below the picture, each to be dragged into it.

signal name_pressed()
## Positions are global.
signal actor_moved(actor_name: String, at: Vector2)
signal actor_dropped(actor_name: String, at: Vector2)
signal drag_cancelled()

const CHIP_HEIGHT: float = 44.0

var _gesture := DragGesture.new()
## Who is dragged, and the chip that follows the pointer.
var _held: String = ""
var _ghost: PressButton


func _init() -> void:
	alignment = FlowContainer.ALIGNMENT_CENTER
	add_theme_constant_override(&"h_separation", 8)
	add_theme_constant_override(&"v_separation", 6)
	_gesture.moved.connect(_move)
	_gesture.dropped.connect(_drop)
	_gesture.cancelled.connect(_cancel)


func show_cast(names: Array[String]) -> void:
	StudioKit.empty(self)
	_ghost = null
	for actor_name: String in names:
		var chip := _make_chip(actor_name)
		chip.pressed.connect(name_pressed.emit)
		chip.mouse_default_cursor_shape = Control.CURSOR_DRAG
		chip.gui_input.connect(func(event: InputEvent) -> void:
			_held = actor_name
			_gesture.feed(event))
		add_child(chip)


func _make_chip(actor_name: String) -> PressButton:
	var chip := StudioKit.make_chip(actor_name, false, func() -> void: pass, 60.0)
	chip.custom_minimum_size.y = CHIP_HEIGHT
	return chip


func _move(to: Vector2) -> void:
	if _ghost == null:
		_ghost = _make_chip(_held)
		_ghost.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_ghost.top_level = true
		_ghost.z_index = 1
		add_child(_ghost)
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
