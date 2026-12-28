class_name PackCell
extends Control
## One picture of PackSheet: a prop by itself from one side, or somebody who
## holds it, seen from one side.
## [codeblock]
## row.add_child(PackCell.make_standing(pack, PropPack.SIDE))
## row.add_child(PackCell.make_held(pack, look, 45.0))
## [/codeblock]

## Of somebody seen from above: turned half to us and looked down on so.
const ABOVE_PITCH: float = 45.0
const ABOVE_AIM: float = 45.0
## Farther than this from its place a hand does not touch the thing.
const FARTHEST_MISS: float = 1.0
const LOWEST_SIDE: float = 150.0
const CAPTION_HEIGHT: float = 26.0
const PERSON_HEIGHT: float = 128.0
const STEP_SEC: float = 1.0 / 30.0
## Until arms and prop have come to rest.
const SETTLE_STEPS: int = 60

var _pack: PropPack
var _piece: Drawing
var _figure: SideFigure
var _carried: SideCarried
var _is_settled: bool = false
var _caption := StudioKit.make_label("")


class Drawing:
	extends Node2D
	var pack: PropPack
	var look := PropLook.new()
	var _brush := SideBrush.new()

	func _draw() -> void:
		pack.paint(_brush, look)
		_brush.canvas.commit(get_canvas_item())


func _init(caption: String) -> void:
	set_height(LOWEST_SIDE)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	clip_contents = true
	var ground := Panel.new()
	ground.add_theme_stylebox_override(&"panel", StudioTheme.make_box(StudioTheme.PANEL))
	ground.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(ground)
	_caption.text = caption
	_caption.autowrap_mode = TextServer.AUTOWRAP_OFF
	_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_caption.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_caption.offset_top = -CAPTION_HEIGHT
	add_child(_caption)
	resized.connect(_fit)


static func make_standing(pack: PropPack, seen: StringName, caption: String) -> PackCell:
	var cell := PackCell.new(caption)
	cell._pack = pack
	cell._piece = Drawing.new()
	cell._piece.pack = pack
	cell._piece.look.seen = seen
	cell.add_child(cell._piece)
	return cell


## `aim` in degrees, INF for from above.
static func make_held(pack: PropPack, worn: SideLook, aim: float, caption: String) -> PackCell:
	var cell := PackCell.new(caption)
	cell._pack = pack
	cell._figure = SideFigure.new(worn)
	cell._figure.pitch = ABOVE_PITCH if aim == INF else 0.0
	cell._figure.motion.view_aim = ABOVE_AIM if aim == INF else aim
	cell._carried = SideCarried.new(pack.id)
	cell._figure.carry(cell._carried)
	cell.add_child(cell._figure)
	return cell


func set_height(height: float) -> void:
	custom_minimum_size = Vector2(LOWEST_SIDE, maxf(height, LOWEST_SIDE))


## `opening` 0..1. True when the hands are where they should be.
func show_state(color: Color, opening: float, is_used: bool) -> bool:
	if _piece != null:
		_piece.look.color = color
		_piece.look.opening = opening
		_piece.queue_redraw()
		return true
	_carried.look.color = color
	_carried.look.opening = opening
	if not _is_settled or _carried.use_goal != float(is_used):
		_is_settled = true
		_carried.use_goal = float(is_used)
		for step: int in SETTLE_STEPS:
			_figure.motion.step(STEP_SEC)
	_figure.refresh()
	var is_held := _figure.motion.frame.get_hold_miss() <= FARTHEST_MISS
	_caption.theme_type_variation = &"DimLabel" if is_held else &"ProblemLabel"
	return is_held


## For what swings or spins by itself.
func show_time(seconds: float) -> void:
	if _piece != null:
		_piece.look.seconds = seconds
		_piece.queue_redraw()


func _fit() -> void:
	var room := size - Vector2(0.0, CAPTION_HEIGHT)
	if _figure != null:
		_figure.scale = Vector2.ONE * minf(room.x, room.y) / PERSON_HEIGHT
		_figure.position = Vector2(room.x * 0.45, room.y * 0.95)
		return
	# With room for an opened lid, the same from all sides.
	const ROOM: float = 1.5
	var tall := _pack.size.y * (2.0 if _pack.open_seconds > 0.0 else 1.0)
	var needed := Vector2(_pack.size.x, tall) * ROOM
	_piece.scale = Vector2.ONE * minf(room.x / needed.x, room.y / needed.y)
	_piece.position = Vector2(room.x * 0.5, room.y * 0.5 + tall * 0.45 * _piece.scale.y)
