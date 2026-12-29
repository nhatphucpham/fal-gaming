class_name StagePicture
extends TextureRect
## A stage shown with smooth edges: drawn `sharpness` times as large as the
## screen shows it and scaled down by the graphics card. The figures are
## filled shapes, whose outlines are jagged when drawn once per pixel, and
## the renderer for weak devices has no antialiasing of its own for 2D. The
## stage is as large as this control; points on one are points on the other.
## [codeblock]
## var picture := StagePicture.new(stage)
## picture.size = Vector2(360, 640)
## [/codeblock]

const SHARPNESS: float = 2.0
## No more than 4K on a screen, however large it is.
const MAX_PIXELS: float = 3840.0 * 2160.0

var stage: StageView
## 1 or 2: the filter that scales it down takes in no more than 2 x 2 pixels.
var sharpness: float
## Pixels drawn at most, which wins over `sharpness`.
var most_pixels: float

var _viewport := SubViewport.new()
var _is_held: bool = false


func _init(shown: StageView, times: float = SHARPNESS, most: float = MAX_PIXELS) -> void:
	stage = shown
	sharpness = times
	most_pixels = most
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_viewport.disable_3d = true
	_viewport.gui_disable_input = true
	_viewport.size_2d_override_stretch = true
	_viewport.render_target_update_mode = SubViewport.UPDATE_WHEN_PARENT_VISIBLE
	_viewport.add_child(stage)
	add_child(_viewport)
	texture = _viewport.get_texture()
	resized.connect(_fit)


## Keeps showing the last picture while the stage changes under it.
func hold(is_on: bool) -> void:
	if is_on == _is_held:
		return
	_is_held = is_on
	stage.rest_painting(is_on)
	_viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED if is_on else SubViewport.UPDATE_WHEN_PARENT_VISIBLE
	if not is_on:
		_fit()


func _enter_tree() -> void:
	get_viewport().size_changed.connect(_fit)


func _exit_tree() -> void:
	get_viewport().size_changed.disconnect(_fit)


func _ready() -> void:
	_fit()


func _fit() -> void:
	# Another size would empty the picture held; it is stretched meanwhile.
	if _is_held or size.x < 1.0 or size.y < 1.0 or not is_inside_tree():
		return
	var shown := size * get_viewport().get_final_transform().get_scale().x
	var times := minf(sharpness, sqrt(most_pixels / (shown.x * shown.y)))
	_viewport.size = Vector2i((shown * times).round())
	_viewport.size_2d_override = Vector2i(size)
	stage.size = size
