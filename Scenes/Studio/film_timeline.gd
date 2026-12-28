class_name FilmTimeline
extends HBoxContainer
## The whole film at a glance: its scenes in a row and, below each other,
## who speaks, who acts, what the picture does and what is heard, all at
## their real times. A tap goes to the scene under the finger; a long film
## scrolls sideways and follows the playhead.
## [codeblock]
## timeline.show_film(stage.timeline, outline)
## timeline.scene_picked.connect(stage.seek_scene)
## timeline.show_time(stage.time)
## [/codeblock]

signal scene_picked(line_number: int)

const RULER_HEIGHT: float = 24.0
const SCENE_HEIGHT: float = 38.0
const TRACK_HEIGHT: float = 18.0
const GAP: float = 5.0
## At its smallest.
const HEIGHT: float = 178.0
## What of it grows with the scale: the scenes and four tracks.
const GROWING_HEIGHT: float = SCENE_HEIGHT + TRACK_HEIGHT * 4.0
const GUTTER_WIDTH: float = 68.0
const RULER_FONT_SIZE: int = 15
const SCENE_FONT_SIZE: int = 17
## Below this a line of dialogue is too thin to see: the film scrolls.
const MIN_PX_PER_SEC: float = 11.0
const MIN_BLOCK_PX: float = 4.0
const MARK_STEPS: Array[int] = [1, 2, 5, 10, 15, 30, 60, 120, 300]
const MIN_MARK_PX: float = 74.0
const TAP_SLOP_PX: float = 14.0
const TRACKS: Dictionary[String, Array] = {
	"STUDIO_TRACK_VOICE": [ScreenplayCue.SAY, ScreenplayCue.NARRATE],
	"STUDIO_TRACK_ACTING": [ScreenplayCue.ACT, ScreenplayCue.CROWD],
	"STUDIO_TRACK_PICTURE": [ScreenplayCue.CAMERA, ScreenplayCue.EFFECT, ScreenplayCue.CARD],
	"STUDIO_TRACK_SOUND": [ScreenplayCue.MUSIC, ScreenplayCue.SOUND],
}

var _plan: StageTimeline
var _outline: FilmOutline
var _px_per_sec: float = 1.0
var _current: int = -1
var _time: float = 0.0
var _is_scroll_due: bool = false
var _pressed_at := Vector2.INF
## 1 at its smallest; the scenes and tracks grow with it.
var _height_scale: float = 0.0

var _gutter := Control.new()
var _scroll := ScrollContainer.new()
var _strip := Control.new()
var _playhead := Control.new()


func _init() -> void:
	add_theme_constant_override(&"separation", 0)
	_gutter.custom_minimum_size.x = GUTTER_WIDTH
	_gutter.draw.connect(_draw_gutter)
	add_child(_gutter)
	_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	_scroll.scroll_deadzone = int(TAP_SLOP_PX)
	_scroll.resized.connect(_fit)
	_scroll.sort_children.connect(_scroll_after_fit)
	add_child(_scroll)
	_strip.mouse_filter = Control.MOUSE_FILTER_PASS
	_strip.draw.connect(_draw_strip)
	_strip.gui_input.connect(_on_strip_input)
	_scroll.add_child(_strip)
	_playhead.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_playhead.draw.connect(_draw_playhead)
	_strip.add_child(_playhead)
	set_height_scale(1.0)


## Room in the gutter for the grip the panel is dragged by.
func add_grip(grip: PanelGrip) -> void:
	grip.position = Vector2(-4, -4)
	_gutter.add_child(grip)


func set_height_scale(factor: float) -> void:
	if factor == _height_scale:
		return
	_height_scale = factor
	var height := _get_track_y(TRACKS.size()) - GAP + 10.0
	custom_minimum_size.y = height
	_strip.custom_minimum_size.y = height
	_playhead.size = Vector2(2, height)
	_gutter.queue_redraw()
	_strip.queue_redraw()
	_playhead.queue_redraw()


## Null shows an empty strip.
func show_film(plan: StageTimeline, outline: FilmOutline) -> void:
	_plan = plan
	_outline = outline
	_current = -1
	_time = 0.0
	_playhead.visible = plan != null
	_scroll.scroll_horizontal = 0
	_fit()
	_strip.queue_redraw()


## Moves the playhead; the strip itself is redrawn only in a new scene.
func show_time(time: float) -> void:
	if _plan == null:
		return
	_time = time
	var x := roundf(minf(time, _plan.total_seconds) * _px_per_sec)
	if _playhead.position.x != x:
		_playhead.position.x = x
	if x < _scroll.scroll_horizontal or x > _scroll.scroll_horizontal + _scroll.size.x * 0.9:
		_scroll.scroll_horizontal = int(maxf(0.0, x - _scroll.size.x * 0.1))
	var scene := _outline.find_at(time)
	if scene != _current:
		_current = scene
		_strip.queue_redraw()


func _fit() -> void:
	if _plan == null or _scroll.size.x <= 0.0:
		return
	_px_per_sec = maxf(_scroll.size.x / _plan.total_seconds, MIN_PX_PER_SEC)
	_strip.custom_minimum_size.x = floorf(_plan.total_seconds * _px_per_sec)
	_strip.queue_redraw()
	_is_scroll_due = true
	# Even when nothing changed size, or it would wait for the user's scroll.
	_scroll.queue_sort()
	show_time(_time)


# Only once the strip is laid out can the view scroll as far as the playhead.
func _scroll_after_fit() -> void:
	if _is_scroll_due and _strip.size.x >= _strip.custom_minimum_size.x:
		_is_scroll_due = false
		show_time(_time)


# On release, so that a drag scrolls instead.
func _on_strip_input(event: InputEvent) -> void:
	var tap := event as InputEventMouseButton
	if tap == null or tap.button_index != MOUSE_BUTTON_LEFT or _plan == null:
		return
	if tap.pressed:
		_pressed_at = tap.global_position
	elif _pressed_at.distance_to(tap.global_position) < TAP_SLOP_PX:
		var index := _outline.find_at(tap.position.x / _px_per_sec)
		if index >= 0:
			scene_picked.emit(_outline.scenes[index].line)


func _get_track_y(index: int) -> float:
	return RULER_HEIGHT + SCENE_HEIGHT * _height_scale + GAP + (TRACK_HEIGHT * _height_scale + GAP) * index


func _draw_gutter() -> void:
	var font := get_theme_default_font()
	_draw_name(font, tr("STUDIO_TRACK_SCENES"), RULER_HEIGHT, SCENE_HEIGHT * _height_scale)
	for index: int in TRACKS.size():
		_draw_name(font, tr(TRACKS.keys()[index]), _get_track_y(index), TRACK_HEIGHT * _height_scale)


func _draw_name(font: Font, text: String, top: float, height: float) -> void:
	var baseline := top + (height + font.get_ascent(RULER_FONT_SIZE) - font.get_descent(RULER_FONT_SIZE)) / 2.0
	_gutter.draw_string(font, Vector2(0, baseline), text, HORIZONTAL_ALIGNMENT_LEFT, GUTTER_WIDTH - 8.0, RULER_FONT_SIZE, StudioTheme.TEXT_DIM)


# Every block in one mesh, then the words.
func _draw_strip() -> void:
	var mesh := MeshCanvas.new()
	for index: int in TRACKS.size():
		mesh.draw_rect(Rect2(0, _get_track_y(index), _strip.size.x, TRACK_HEIGHT * _height_scale), StudioTheme.PANEL)
	if _plan == null:
		mesh.commit(_strip.get_canvas_item())
		return
	for index: int in _outline.scenes.size():
		mesh.draw_rect(_get_scene_rect(index), StudioTheme.LAMP if index == _current else StudioTheme.RAISED)
	for index: int in TRACKS.size():
		for cue: ScreenplayCue in _plan.cues:
			if TRACKS.values()[index].has(cue.kind):
				_add_block(mesh, cue, _get_track_y(index))
	var step := _get_mark_step()
	for second: int in range(0, int(_plan.total_seconds) + 1, step):
		mesh.draw_rect(Rect2(second * _px_per_sec, RULER_HEIGHT - 8.0, 2, 6), StudioTheme.LINE)
	mesh.commit(_strip.get_canvas_item())
	_write_names(step)


func _write_names(step: int) -> void:
	var font := get_theme_default_font()
	for second: int in range(0, int(_plan.total_seconds) + 1, step):
		var at := Vector2(second * _px_per_sec + 13.0, RULER_HEIGHT - 5.0)
		if at.x + MIN_MARK_PX * 0.6 < _strip.size.x:
			_strip.draw_string(font, at, FilmOutline.as_clock(second), HORIZONTAL_ALIGNMENT_LEFT, -1, RULER_FONT_SIZE, StudioTheme.TEXT_DIM)
	for index: int in _outline.scenes.size():
		var rect := _get_scene_rect(index).grow_individual(-10, 0, -6, 0)
		if rect.size.x < SCENE_FONT_SIZE * 1.5:
			continue
		var line := TextLine.new()
		line.add_string(_outline.scenes[index].name, font, SCENE_FONT_SIZE)
		line.width = rect.size.x
		line.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		line.draw(_strip.get_canvas_item(), rect.position + Vector2(0, (rect.size.y - line.get_size().y) / 2.0), StudioTheme.ON_LAMP if index == _current else StudioTheme.TEXT)


func _get_scene_rect(index: int) -> Rect2:
	var scene := _outline.scenes[index]
	return Rect2(scene.start * _px_per_sec, RULER_HEIGHT, maxf(MIN_BLOCK_PX, (scene.end - scene.start) * _px_per_sec - 3.0), SCENE_HEIGHT * _height_scale)


func _add_block(mesh: MeshCanvas, cue: ScreenplayCue, top: float) -> void:
	var seconds := cue.seconds
	var color := StudioKit.KIND_COLORS[cue.kind]
	if cue.kind == ScreenplayCue.MUSIC:
		if cue.id == &"":
			return
		seconds = _find_music_end(cue) - cue.start
		color = color.lerp(StudioTheme.PANEL, 0.45)
	mesh.draw_rect(Rect2(cue.start * _px_per_sec, top + 2.0, maxf(MIN_BLOCK_PX, seconds * _px_per_sec - 2.0), TRACK_HEIGHT * _height_scale - 4.0), color)


func _find_music_end(music: ScreenplayCue) -> float:
	for cue: ScreenplayCue in _plan.cues:
		if cue.kind == ScreenplayCue.MUSIC and cue.line_number > music.line_number:
			return cue.start
	return _plan.total_seconds


func _get_mark_step() -> int:
	for step: int in MARK_STEPS:
		if step * _px_per_sec >= MIN_MARK_PX:
			return step
	return MARK_STEPS[-1]


func _draw_playhead() -> void:
	_playhead.draw_colored_polygon(PackedVector2Array([Vector2(-6, 6), Vector2(8, 6), Vector2(8, 14), Vector2(1, 22), Vector2(-6, 14)]), StudioTheme.TEXT)
	_playhead.draw_rect(Rect2(0, 10, 2, _playhead.size.y - 14), StudioTheme.TEXT)
