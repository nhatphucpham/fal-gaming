class_name DropZones
extends Control
## Lies over the desk while a panel is dragged by its PanelGrip, shows the
## sides it may go to and lights the one it would.

## How deep a zone is drawn, and how deep it is felt.
const DEPTH: float = 0.16
const REACH: float = 0.3

var _sides: Array
var _side: int = -1


## `sides`: where the panel may stand.
func _init(sides: Array) -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sides = sides
	set_anchors_preset(Control.PRESET_FULL_RECT)


## Lights the side a drop at `at` (global) would choose.
func hover(at: Vector2) -> void:
	var side := find_side(at)
	if side != _side:
		_side = side
		queue_redraw()


## The side a drop at `at` (global) chooses, -1 in the middle.
func find_side(at: Vector2) -> int:
	var part := (at - global_position) / size
	var far: Dictionary[int, float] = {SIDE_LEFT: part.x, SIDE_RIGHT: 1.0 - part.x, SIDE_TOP: part.y, SIDE_BOTTOM: 1.0 - part.y}
	var nearest: int = _sides[0]
	for side: int in _sides:
		if far[side] < far[nearest]:
			nearest = side
	return nearest if far[nearest] < REACH else -1


func _draw() -> void:
	for side: int in _sides:
		draw_rect(_get_zone(side), Color(StudioTheme.LAMP, 0.6 if side == _side else 0.18))


func _get_zone(side: int) -> Rect2:
	var deep := size * DEPTH
	match side:
		SIDE_LEFT:
			return Rect2(0, 0, deep.x, size.y)
		SIDE_RIGHT:
			return Rect2(size.x - deep.x, 0, deep.x, size.y)
		SIDE_TOP:
			return Rect2(0, 0, size.x, deep.y)
	return Rect2(0, size.y - deep.y, size.x, deep.y)
