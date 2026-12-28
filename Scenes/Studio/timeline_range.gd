class_name TimelineRange
extends Control
## The bar under the timeline: how much of the film is in view and where.
## Dragged, it moves the view.

## Where the view should begin, as a share of the film.
signal moved(share: float)

const BAR_HEIGHT: float = 10.0
const MIN_THUMB_PX: float = 40.0

var _from: float = 0.0
var _share: float = 1.0
## From the thumb's left end to the finger, NAN while nobody holds it.
var _grip: float = NAN


func _init() -> void:
	resized.connect(queue_redraw)


## `share` of the film is in view, from `from`; both 0 to 1.
func show_view(from: float, share: float) -> void:
	if from != _from or share != _share:
		_from = from
		_share = share
		queue_redraw()


func _gui_input(event: InputEvent) -> void:
	var button := event as InputEventMouseButton
	var motion := event as InputEventMouseMotion
	if button != null and button.button_index == MOUSE_BUTTON_LEFT:
		var thumb := _get_thumb()
		_grip = NAN
		if button.pressed:
			_grip = button.position.x - thumb.position.x if button.position.x >= thumb.position.x and button.position.x <= thumb.end.x else thumb.size.x / 2.0
			_move(button.position.x)
		accept_event()
	elif motion != null and not is_nan(_grip):
		if motion.button_mask & MOUSE_BUTTON_MASK_LEFT:
			_move(motion.position.x)
		else:
			_grip = NAN


func _move(x: float) -> void:
	var room := size.x - _get_thumb().size.x
	if room > 0.0:
		moved.emit(clampf((x - _grip) / room, 0.0, 1.0) * (1.0 - _share))


func _get_thumb() -> Rect2:
	var wide := maxf(size.x * _share, minf(MIN_THUMB_PX, size.x))
	var left := (size.x - wide) * (_from / (1.0 - _share)) if _share < 1.0 else 0.0
	return Rect2(left, (size.y - BAR_HEIGHT) / 2.0, wide, BAR_HEIGHT)


func _draw() -> void:
	draw_rect(Rect2(0, (size.y - BAR_HEIGHT) / 2.0, size.x, BAR_HEIGHT), StudioTheme.RAISED)
	if _share < 1.0:
		draw_rect(_get_thumb(), StudioTheme.TEXT_DIM)
