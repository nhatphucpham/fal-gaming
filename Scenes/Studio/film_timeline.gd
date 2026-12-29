class_name FilmTimeline
extends HBoxContainer
## The whole film at a glance: its scenes in a row and, below each other,
## who speaks, who acts, what the picture does and what is heard, all at
## their real times. The ruler is dragged to look at any moment; a step or a
## scene is dragged to another moment, by its right edge to another length,
## and off the timeline to be taken out. What a drag means is written by the
## studio (FilmCutter); here it is only shown.
## [codeblock]
## timeline.show_film(stage.timeline, outline, source)
## timeline.time_picked.connect(look_at)
## timeline.show_time(stage.time)
## [/codeblock]

signal scene_picked(line_number: int)
## While the finger is down `is_final` is false.
signal time_picked(time: float, is_final: bool)
## A tap on a step; null when none is chosen any more.
signal cue_picked(cue: ScreenplayCue)
signal cue_moved(cue: ScreenplayCue, drop: FilmCutter.Drop)
## `end`: the moment its right edge was let go at.
signal cue_resized(cue: ScreenplayCue, end: float)
signal cue_removed(cue: ScreenplayCue)
## `before`: the heading it goes before, 0 for the end of the film.
signal scene_moved(line_number: int, before: int)
signal scene_removed(line_number: int)

## What the finger holds.
enum Hold { NOTHING, TIME, VIEW, CUE, CUE_END, SCENE }

const RULER_HEIGHT: float = 30.0
const SCENE_HEIGHT: float = 38.0
const TRACK_HEIGHT: float = 26.0
const RANGE_HEIGHT: float = 30.0
const GAP: float = 5.0
## At its smallest.
const HEIGHT: float = 230.0
## What of it grows with the scale: the scenes and four tracks.
const GROWING_HEIGHT: float = SCENE_HEIGHT + TRACK_HEIGHT * 4.0
const GUTTER_WIDTH: float = 68.0
const RULER_FONT_SIZE: int = 15
const SCENE_FONT_SIZE: int = 17
const BLOCK_FONT_SIZE: int = 14
## A block narrower than this has no room for words.
const MIN_LABEL_PX: float = 34.0
## Below this a line of dialogue is too thin to see: the film starts scrolled.
const MIN_PX_PER_SEC: float = 11.0
const MAX_PX_PER_SEC: float = 200.0
const ZOOM_STEP: float = 1.5
const WHEEL_ZOOM: float = 1.15
const WHEEL_PX: float = 70.0
const MIN_BLOCK_PX: float = 4.0
## The frame of a line whose voice is being made, and the bar under how many
## there are.
const VOICE_EDGE_PX: float = 2.0
const VOICES_BAR_HEIGHT: float = 4.0
const MARK_STEPS: Array[int] = [1, 2, 5, 10, 15, 30, 60, 120, 300]
const MIN_MARK_PX: float = 74.0
## So near to where something begins or ends, that is what is meant.
const SNAP_PX: float = 9.0
## The right edge of a block, inside and beside it; more once it is chosen.
const EDGE_PX := Vector2(7.0, 3.0)
const CHOSEN_EDGE_PX := Vector2(10.0, 14.0)
## A block must leave room to be taken by its middle.
const MIN_EDGE_BLOCK_PX: float = 18.0
## How far above or below the timeline a step is let go to be taken out.
const OUT_PX: float = 44.0
## Near the sides a drag moves the view, this fast at most.
const SCROLL_EDGE_PX: float = 46.0
const SCROLL_PX_PER_SEC: float = 620.0
const TRACKS: Dictionary[String, Array] = {
	"STUDIO_TRACK_VOICE": [ScreenplayCue.SAY, ScreenplayCue.NARRATE],
	"STUDIO_TRACK_ACTING": [ScreenplayCue.ACT, ScreenplayCue.CROWD, ScreenplayCue.PROP, ScreenplayCue.WAIT],
	"STUDIO_TRACK_PICTURE": [ScreenplayCue.CAMERA, ScreenplayCue.EFFECT, ScreenplayCue.CARD],
	"STUDIO_TRACK_SOUND": [ScreenplayCue.MUSIC, ScreenplayCue.AMBIENCE, ScreenplayCue.SOUND],
}

## Says which lines have their voice; null when nobody knows.
var voices: FilmVoices

var _plan: StageTimeline
var _outline: FilmOutline
var _lines: PackedStringArray = []
var _blocks := TimelineBlocks.new()
var _px_per_sec: float = 1.0
## What the writer zoomed to; 0 until then.
var _asked_px: float = 0.0
var _scroll_x: float = 0.0
var _current: int = -1
var _time: float = 0.0
## 1 at its smallest; the scenes and tracks grow with it.
var _height_scale: float = 0.0

## The step tapped last.
var _chosen: ScreenplayCue
var _hold := Hold.NOTHING
var _held_block: TimelineBlocks.Block
var _held_scene: int = -1
var _is_dragging: bool = false
var _is_out: bool = false
var _finger := Vector2.ZERO
## Seconds from the beginning (or end) of what is held to the finger, and
## the view's place when it was pressed.
var _grip: float = 0.0
var _grip_scroll: float = 0.0
var _press_x: float = 0.0
var _drop: FilmCutter.Drop
var _drop_end: float = 0.0
var _drop_scene: int = -1
var _gesture := DragGesture.new()
## Fingers down, by index, along the view; two of them zoom.
var _touches: Dictionary[int, float] = {}
var _pinch_px: float = 0.0
var _pinch_apart: float = 0.0

var _gutter := Control.new()
var _view := Control.new()
var _strip := Control.new()
## Over the strip: the step chosen and where the one held would go.
var _marks := Control.new()
var _playhead := Control.new()
var _range := TimelineRange.new()
var _zoom_buttons: Array[PressButton] = []
var _hint := Label.new()


func _init() -> void:
	add_theme_constant_override(&"separation", 0)
	_gutter.custom_minimum_size.x = GUTTER_WIDTH
	_gutter.draw.connect(_draw_gutter)
	add_child(_gutter)
	_view.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_view.clip_contents = true
	_view.resized.connect(_fit)
	add_child(_view)
	_strip.draw.connect(_draw_strip)
	_strip.gui_input.connect(_on_strip_input)
	_strip.mouse_exited.connect(func() -> void: _strip.mouse_default_cursor_shape = Control.CURSOR_ARROW)
	_view.add_child(_strip)
	_marks.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_marks.draw.connect(_draw_marks)
	_playhead.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_playhead.draw.connect(_draw_playhead)
	_strip.add_child(_playhead)
	_strip.add_child(_marks)
	_view.add_child(_range)
	_range.moved.connect(func(share: float) -> void: _scroll_to(share * _strip.size.x))
	for zoom: Array in [[&"zoom_out", "STUDIO_ZOOM_OUT", 1.0 / ZOOM_STEP], [&"zoom_in", "STUDIO_ZOOM_IN", ZOOM_STEP]]:
		var button := StudioKit.make_icon_button(zoom[0], zoom[1], func() -> void: zoom_by(zoom[2]), GUTTER_WIDTH / 2.0)
		button.custom_minimum_size = Vector2.ZERO
		button.expand_icon = true
		for state: StringName in [&"normal", &"hover", &"pressed", &"hover_pressed", &"disabled"]:
			button.add_theme_stylebox_override(state, StyleBoxEmpty.new())
		_gutter.add_child(button)
		_zoom_buttons.append(button)
	_set_up_hint()
	_gesture.begun.connect(_begin_drag)
	_gesture.moved.connect(_drag_to)
	_gesture.dropped.connect(_end_drag)
	_gesture.cancelled.connect(cancel_drag)
	set_process(false)
	set_height_scale(1.0)


func _notification(what: int) -> void:
	if what == NOTIFICATION_EXIT_TREE:
		cancel_drag()


# Held near a side, the film moves on under the finger.
func _process(delta: float) -> void:
	if _is_out and _is_new():
		return
	var x := _finger.x - _view.global_position.x
	var by := minf(x - SCROLL_EDGE_PX, 0.0) + maxf(x - _view.size.x + SCROLL_EDGE_PX, 0.0)
	var before := _scroll_x
	_scroll_to(_scroll_x + clampf(by / SCROLL_EDGE_PX, -1.0, 1.0) * SCROLL_PX_PER_SEC * delta)
	if _scroll_x != before:
		_drag_to(_finger)


## Room in the gutter for the grip the panel is dragged by.
func add_grip(grip: PanelGrip) -> void:
	grip.position = Vector2(-4, -1)
	_gutter.add_child(grip)


func set_height_scale(factor: float) -> void:
	if factor == _height_scale:
		return
	_height_scale = factor
	var tracks := _get_track_y(TRACKS.size()) - GAP + 6.0
	custom_minimum_size.y = tracks + RANGE_HEIGHT
	_view.custom_minimum_size.y = custom_minimum_size.y
	_strip.size.y = tracks
	_marks.size.y = tracks
	_playhead.size = Vector2(2, tracks)
	for index: int in _zoom_buttons.size():
		_zoom_buttons[index].position = Vector2(GUTTER_WIDTH / 2.0 * index - 4.0, tracks)
		_zoom_buttons[index].size = Vector2(GUTTER_WIDTH / 2.0, RANGE_HEIGHT)
	_gutter.queue_redraw()
	_playhead.queue_redraw()
	_fit()


## Null shows an empty strip. `keeps_view`: the same film after a change, seen
## as it was before.
func show_film(plan: StageTimeline, outline: FilmOutline, source: String = "", keeps_view: bool = false) -> void:
	cancel_drag()
	_plan = plan
	_outline = outline
	_lines = source.split("\n")
	_chosen = null
	_current = -1
	_gutter.queue_redraw()
	_playhead.visible = plan != null
	if not keeps_view:
		_time = 0.0
		_asked_px = 0.0
		_scroll_x = 0.0
	_fit(not keeps_view)


## Shows how far the voices are; `plan` is the film shown, of the same cues,
## which may last longer or shorter now.
func show_voices(plan: StageTimeline, outline: FilmOutline) -> void:
	_gutter.queue_redraw()
	_strip.queue_redraw()
	if plan != _plan:
		_plan = plan
		_outline = outline
		_fit(false)


## Whether a finger holds something.
func is_held() -> bool:
	return _hold != Hold.NOTHING


## Marks the step on a line of the script (from 1) as the one chosen.
func choose_line(line_number: int) -> void:
	var block := _blocks.find_line(line_number)
	_chosen = block.cue if block != null else null
	_marks.queue_redraw()


func get_chosen() -> ScreenplayCue:
	return _chosen


## Moves the playhead, and the view with it unless `follows` is false. The
## strip itself is redrawn only in a new scene.
func show_time(time: float, follows: bool = true) -> void:
	if _plan == null:
		return
	_time = time
	_place_playhead()
	var x := _playhead.position.x
	# The view does not run away from under a finger.
	if follows and _hold == Hold.NOTHING and (x < _scroll_x or x > _scroll_x + _view.size.x * 0.9):
		_scroll_to(x - _view.size.x * 0.1)


func zoom_by(factor: float, at_x: float = NAN) -> void:
	if _plan == null or _view.size.x <= 0.0:
		return
	if is_nan(at_x):
		# Around the playhead where it is in view.
		at_x = _playhead.position.x - _scroll_x
		at_x = at_x if at_x >= 0.0 and at_x <= _view.size.x else _view.size.x / 2.0
	var time := (_scroll_x + at_x) / _px_per_sec
	_asked_px = clampf(_px_per_sec * factor, _get_least_px(), MAX_PX_PER_SEC)
	_fit()
	_scroll_to(time * _px_per_sec - at_x)


## Shows where a step from elsewhere (FilmCutter.plan_new()) would go while it
## is held at `at`, a global point. Returns whether that is on the timeline.
func hold_new(cue: ScreenplayCue, at: Vector2) -> bool:
	if _plan == null:
		return false
	if _held_block == null or _held_block.cue != cue:
		cancel_drag()
		_held_block = TimelineBlocks.make_new(cue, TRACKS.values(), _px_per_sec, _get_track_tops(), TRACK_HEIGHT * _height_scale)
		if _held_block == null:
			return false
		_hold = Hold.CUE
		_grip = 0.0
		_is_dragging = true
		set_process(true)
	_drag_to(at)
	return not _is_out


## Lets go of the step held by hold_new(). Returns where it goes, null when
## `at` is off the timeline.
func drop_new(cue: ScreenplayCue, at: Vector2) -> FilmCutter.Drop:
	var found := _drop if hold_new(cue, at) else null
	cancel_drag()
	return found


## Lets go of whatever is held; nothing changes.
func cancel_drag() -> void:
	_gesture.forget()
	_let_go()


# --- Layout ---

# The whole film in view.
func _get_least_px() -> float:
	return _view.size.x / _plan.total_seconds


func _fit(follows: bool = true) -> void:
	_range.position = Vector2(0, _strip.size.y)
	_range.size = Vector2(_view.size.x, RANGE_HEIGHT)
	if _view.size.x <= 0.0:
		return
	if _plan == null:
		_strip.size.x = _view.size.x
		_blocks.all.clear()
	else:
		var least := _get_least_px()
		var before := _px_per_sec
		_px_per_sec = clampf(_asked_px, least, maxf(least, MAX_PX_PER_SEC)) if _asked_px > 0.0 else maxf(least, MIN_PX_PER_SEC)
		_strip.size.x = maxf(_view.size.x, floorf(_plan.total_seconds * _px_per_sec))
		_scroll_x *= _px_per_sec / before
		_blocks.lay_out(_plan, _lines, TRACKS.values(), _px_per_sec, _get_track_tops(), TRACK_HEIGHT * _height_scale)
	_marks.size.x = _strip.size.x
	_scroll_to(_scroll_x)
	_strip.queue_redraw()
	_marks.queue_redraw()
	show_time(_time, follows)


func _scroll_to(x: float) -> void:
	_scroll_x = roundf(clampf(x, 0.0, maxf(0.0, _strip.size.x - _view.size.x)))
	_strip.position.x = -_scroll_x
	_range.show_view(_scroll_x / maxf(_strip.size.x, 1.0), minf(1.0, _view.size.x / maxf(_strip.size.x, 1.0)))


func _place_playhead() -> void:
	var x := roundf(minf(_time, _plan.total_seconds) * _px_per_sec)
	if _playhead.position.x != x:
		_playhead.position.x = x
	var scene := _outline.find_at(_time)
	if scene != _current:
		_current = scene
		_strip.queue_redraw()


func _get_track_y(index: int) -> float:
	return RULER_HEIGHT + SCENE_HEIGHT * _height_scale + GAP + (TRACK_HEIGHT * _height_scale + GAP) * index


func _get_track_tops() -> Array[float]:
	var tops: Array[float] = []
	for index: int in TRACKS.size():
		tops.append(_get_track_y(index))
	return tops


func _get_scene_rect(index: int) -> Rect2:
	var scene := _outline.scenes[index]
	return Rect2(scene.start * _px_per_sec, RULER_HEIGHT, maxf(MIN_BLOCK_PX, (scene.end - scene.start) * _px_per_sec - 3.0), SCENE_HEIGHT * _height_scale)


# The intro and the outro, beside the scenes: name to place.
func _get_clip_rects() -> Dictionary[String, Rect2]:
	var rects: Dictionary[String, Rect2] = {}
	for clip: Array in [["STUDIO_INTRO", 0.0, _plan.intro_seconds], ["STUDIO_OUTRO", _plan.story_end, _plan.total_seconds]]:
		if clip[2] > clip[1]:
			rects[clip[0]] = Rect2(clip[1] * _px_per_sec, RULER_HEIGHT, maxf(MIN_BLOCK_PX, (clip[2] - clip[1]) * _px_per_sec - 3.0), SCENE_HEIGHT * _height_scale)
	return rects


func _get_mark_step() -> int:
	for step: int in MARK_STEPS:
		if step * _px_per_sec >= MIN_MARK_PX:
			return step
	return MARK_STEPS[-1]


# --- The hand ---

func _on_strip_input(event: InputEvent) -> void:
	if _plan == null or _take_touch(event):
		return
	var button := event as InputEventMouseButton
	var motion := event as InputEventMouseMotion
	if button != null and button.pressed and _take_wheel(button):
		_strip.accept_event()
		return
	if button != null and button.button_index == MOUSE_BUTTON_LEFT:
		if button.pressed:
			_press(button.position)
		elif not _is_dragging and not button.canceled:
			_tap(button.position)
	elif motion != null and _hold == Hold.NOTHING:
		_strip.mouse_default_cursor_shape = _find_cursor(motion.position)
	_gesture.feed(event)
	if button != null and button.button_index == MOUSE_BUTTON_LEFT and not button.pressed:
		_let_go()


func _take_wheel(button: InputEventMouseButton) -> bool:
	var way: float = {MOUSE_BUTTON_WHEEL_UP: 1.0, MOUSE_BUTTON_WHEEL_DOWN: -1.0, MOUSE_BUTTON_WHEEL_LEFT: 1.0, MOUSE_BUTTON_WHEEL_RIGHT: -1.0}.get(button.button_index, 0.0)
	if way == 0.0:
		return false
	if _hold != Hold.NOTHING:
		return true
	if button.is_command_or_control_pressed():
		zoom_by(pow(WHEEL_ZOOM, way), button.position.x - _scroll_x)
	else:
		_scroll_to(_scroll_x - way * WHEEL_PX * maxf(button.factor, 0.1))
	return true


# Two fingers zoom; whatever the first one held is let go.
func _take_touch(event: InputEvent) -> bool:
	var magnify := event as InputEventMagnifyGesture
	if magnify != null:
		zoom_by(magnify.factor, magnify.position.x - _scroll_x)
		return true
	var touch := event as InputEventScreenTouch
	var drag := event as InputEventScreenDrag
	if touch != null:
		if touch.pressed:
			_touches[touch.index] = touch.position.x - _scroll_x
		else:
			_touches.erase(touch.index)
		if _touches.size() == 2:
			cancel_drag()
			_pinch_px = _px_per_sec
			_pinch_apart = maxf(1.0, absf(_touches.values()[0] - _touches.values()[1]))
		elif _touches.is_empty():
			_pinch_px = 0.0
	elif drag != null and _touches.has(drag.index):
		_touches[drag.index] = drag.position.x - _scroll_x
		if _touches.size() == 2:
			var apart := absf(_touches.values()[0] - _touches.values()[1])
			zoom_by(_pinch_px * apart / _pinch_apart / _px_per_sec, (_touches.values()[0] + _touches.values()[1]) / 2.0)
	# What one finger does comes again as a mouse, but not after a pinch.
	return touch != null or drag != null or _pinch_px > 0.0


func _press(at: Vector2) -> void:
	_let_go()
	var time := at.x / _px_per_sec
	_press_x = at.x - _scroll_x
	_grip_scroll = _scroll_x
	if at.y < RULER_HEIGHT:
		_hold = Hold.TIME
		time_picked.emit(clampf(time, 0.0, _plan.total_seconds), false)
		return
	if at.y < _get_track_y(0) - GAP / 2.0:
		_held_scene = _outline.find_at(time) if _plan.find_clip(time) == &"" else -1
		_hold = Hold.SCENE if _can_move_scene(_held_scene) else Hold.VIEW
		return
	_held_block = _blocks.find_at(at, _chosen)
	_hold = Hold.VIEW
	if _held_block != null:
		_hold = Hold.CUE_END if _is_on_edge(_held_block, at) else Hold.CUE
		_grip = time - (_held_block.end if _hold == Hold.CUE_END else _held_block.cue.start)


func _tap(at: Vector2) -> void:
	var time := clampf(at.x / _px_per_sec, 0.0, _plan.total_seconds)
	if _hold == Hold.NOTHING and _pinch_px > 0.0:
		return
	if at.y < RULER_HEIGHT:
		time_picked.emit(time, true)
	elif at.y < _get_track_y(0) - GAP / 2.0 and _plan.find_clip(time) != &"":
		time_picked.emit(_plan.get_clip_start(time), true)
	elif at.y < _get_track_y(0) - GAP / 2.0:
		var index := _outline.find_at(time)
		if index >= 0:
			scene_picked.emit(_outline.scenes[index].line)
	elif _held_block != null:
		_chosen = _held_block.cue
		_marks.queue_redraw()
		cue_picked.emit(_chosen)
	else:
		_chosen = null
		_marks.queue_redraw()
		cue_picked.emit(null)
		time_picked.emit(time, true)


func _begin_drag() -> void:
	if _hold == Hold.NOTHING:
		return
	_is_dragging = true
	if _hold == Hold.CUE or _hold == Hold.CUE_END:
		_chosen = _held_block.cue
	# Not while the view itself is dragged.
	set_process(_hold != Hold.VIEW)


# `to` is global.
func _drag_to(to: Vector2) -> void:
	if not _is_dragging:
		return
	_finger = to
	var x := to.x - _strip.global_position.x
	var time := clampf(x / _px_per_sec, 0.0, _plan.total_seconds)
	match _hold:
		Hold.TIME:
			time_picked.emit(time, false)
			return
		Hold.VIEW:
			_scroll_to(_grip_scroll - (to.x - _view.global_position.x - _press_x))
			return
		Hold.CUE:
			_drop = FilmCutter.find_drop(_plan, _held_block.cue, x / _px_per_sec - _grip, SNAP_PX / _px_per_sec)
		Hold.CUE_END:
			_drop_end = maxf(_held_block.cue.start + FilmCutter.MIN_SEC, x / _px_per_sec - _grip)
		Hold.SCENE:
			_drop_scene = _find_scene_drop(time)
	_is_out = _hold != Hold.CUE_END and (to.y < _view.global_position.y - OUT_PX or to.y > _view.global_position.y + _view.size.y + OUT_PX)
	if _is_new():
		_is_out = not _view.get_global_rect().has_point(to)
	_show_hint(to)
	_marks.queue_redraw()


func _end_drag(at: Vector2) -> void:
	if not _is_dragging:
		return
	_drag_to(at)
	var hold := _hold
	var cue := _held_block.cue if _held_block != null else null
	var is_out := _is_out
	var drop := _drop
	var end := _drop_end
	var scene := _held_scene
	var before := _drop_scene
	# First, as what is told now shows another film here.
	_let_go()
	match hold:
		Hold.TIME:
			time_picked.emit(clampf((at.x - _strip.global_position.x) / _px_per_sec, 0.0, _plan.total_seconds), true)
		Hold.CUE when is_out:
			cue_removed.emit(cue)
		Hold.CUE when drop != null:
			cue_moved.emit(cue, drop)
		Hold.CUE_END:
			cue_resized.emit(cue, end)
		Hold.SCENE when is_out:
			scene_removed.emit(_outline.scenes[scene].line)
		Hold.SCENE when before >= 0 and before != scene and before != scene + 1:
			scene_moved.emit(_outline.scenes[scene].line, _outline.scenes[before].line if before < _outline.scenes.size() else 0)


func _let_go() -> void:
	_hold = Hold.NOTHING
	_held_block = null
	_held_scene = -1
	_is_dragging = false
	_is_out = false
	_drop = null
	_drop_scene = -1
	_hint.visible = false
	set_process(false)
	_marks.queue_redraw()


# Brought from elsewhere: off the timeline there is nothing to take out.
func _is_new() -> bool:
	return _held_block != null and _held_block.cue.line_number <= 0


# What comes before the first "Cảnh:" has no heading to move.
func _can_move_scene(index: int) -> bool:
	return index >= 0 and _plan.cues.any(func(cue: ScreenplayCue) -> bool: return cue.kind == ScreenplayCue.SCENE and cue.line_number == _outline.scenes[index].line)


# The scene it would go before; past the last one for the end.
func _find_scene_drop(time: float) -> int:
	var index := maxi(0, _outline.find_at(time))
	var scene := _outline.scenes[index]
	if time > (scene.start + scene.end) / 2.0:
		index += 1
	return maxi(index, 0 if _can_move_scene(0) else 1)


func _is_on_edge(block: TimelineBlocks.Block, at: Vector2) -> bool:
	var is_chosen := block.cue == _chosen
	if not _can_resize(block.cue) or not is_chosen and block.rect.size.x < MIN_EDGE_BLOCK_PX:
		return false
	var edge := CHOSEN_EDGE_PX if is_chosen else EDGE_PX
	return at.x > block.rect.end.x - minf(edge.x, block.rect.size.x / 2.0) and at.x < block.rect.end.x + edge.y


static func _can_resize(cue: ScreenplayCue) -> bool:
	return cue.is_loop() or FilmCutter.can_resize(cue)


func _find_cursor(at: Vector2) -> Control.CursorShape:
	if at.y < RULER_HEIGHT:
		return Control.CURSOR_HSIZE
	if at.y < _get_track_y(0) - GAP / 2.0:
		return Control.CURSOR_POINTING_HAND
	var block := _blocks.find_at(at, _chosen)
	if block == null:
		return Control.CURSOR_ARROW
	return Control.CURSOR_HSIZE if _is_on_edge(block, at) else Control.CURSOR_DRAG


# --- What the finger would do, in words ---

func _set_up_hint() -> void:
	_hint.top_level = true
	_hint.z_index = 10
	_hint.visible = false
	_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hint.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	_hint.add_theme_font_size_override(&"font_size", StudioTheme.SMALL_FONT_SIZE)
	add_child(_hint)


func _show_hint(at: Vector2) -> void:
	_hint.text = _describe_drag()
	var box := StudioTheme.make_box(StudioTheme.ALERT if _is_out else StudioTheme.TEXT, 8)
	box.set_content_margin_all(8)
	_hint.add_theme_stylebox_override(&"normal", box)
	_hint.add_theme_color_override(&"font_color", StudioTheme.PANEL)
	_hint.reset_size()
	_hint.visible = _hint.text != ""
	# Above the finger, which would hide it.
	var room := get_viewport_rect().size - _hint.size
	var top := minf(at.y, _view.global_position.y) if not _is_out else at.y
	_hint.global_position = Vector2(clampf(at.x - _hint.size.x / 2.0, 0.0, maxf(0.0, room.x)), clampf(top - _hint.size.y - 14.0, 0.0, maxf(0.0, room.y)))


func _describe_drag() -> String:
	if _is_out:
		return tr("STUDIO_DROP_REMOVE") if not _is_new() else ""
	match _hold:
		Hold.CUE_END:
			return tr("STUDIO_DROP_SECONDS") % String.num(_drop_end - _held_block.cue.start, 1)
		Hold.SCENE:
			return _outline.scenes[_held_scene].name
		Hold.CUE when _drop != null:
			var other := _shorten(_drop.group.cues[0]) if _drop.group != null else ""
			match _drop.how:
				FilmCutter.How.BEFORE:
					return tr("STUDIO_DROP_BEFORE") % other
				FilmCutter.How.AFTER:
					return tr("STUDIO_DROP_AFTER") % other
				FilmCutter.How.TOGETHER:
					if _drop.time - _drop.group.start < 0.05:
						return tr("STUDIO_DROP_WITH") % other
					return tr("STUDIO_DROP_TOGETHER") % [String.num(_drop.time - _drop.group.start, 1), other]
				FilmCutter.How.LATER:
					return tr("STUDIO_DROP_LATER") % String.num(_drop.time - _held_block.cue.start, 1)
				FilmCutter.How.RESET_WAIT:
					return tr("STUDIO_DROP_LATER") % String.num(_drop.time - _drop.group.start, 1)
			return tr("STUDIO_DROP_STAY")
	return ""


func _shorten(cue: ScreenplayCue) -> String:
	var line := ScreenplayParser.strip_mark(_lines[cue.line_number - 1]) if cue.line_number <= _lines.size() else ""
	return line if line.length() <= 28 else line.left(27) + "…"


# --- Drawing ---

func _draw_gutter() -> void:
	var font := get_theme_default_font()
	_draw_name(font, tr("STUDIO_TRACK_SCENES"), RULER_HEIGHT, SCENE_HEIGHT * _height_scale)
	for index: int in TRACKS.size():
		var is_making: bool = TRACKS.values()[index].has(ScreenplayCue.SAY) and _plan != null and voices != null and voices.is_making()
		_draw_name(font, tr(TRACKS.keys()[index]) if not is_making else "%d/%d" % [voices.count_ready(), voices.count_lines()], _get_track_y(index), TRACK_HEIGHT * _height_scale)
		if is_making:
			var bar := Rect2(0, _get_track_y(index) + TRACK_HEIGHT * _height_scale - VOICES_BAR_HEIGHT, GUTTER_WIDTH - 8.0, VOICES_BAR_HEIGHT)
			_gutter.draw_rect(bar, StudioTheme.RAISED)
			bar.size.x *= float(voices.count_ready()) / voices.count_lines()
			_gutter.draw_rect(bar, StudioTheme.VOICE)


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
	for rect: Rect2 in _get_clip_rects().values():
		mesh.draw_rect(rect, StudioTheme.PICTURE)
	for block: TimelineBlocks.Block in _blocks.all:
		mesh.draw_rect(block.rect, _get_color(block.cue))
		if _get_voice_state(block.cue) == FilmVoices.State.MAKING:
			mesh.draw_rect(block.rect.grow(-VOICE_EDGE_PX), StudioTheme.PANEL)
	var step := _get_mark_step()
	for second: int in range(0, int(_plan.total_seconds) + 1, step):
		mesh.draw_rect(Rect2(second * _px_per_sec, RULER_HEIGHT - 8.0, 2, 6), StudioTheme.LINE)
	mesh.commit(_strip.get_canvas_item())
	_write_names(step)


func _get_color(cue: ScreenplayCue) -> Color:
	var color := StudioKit.KIND_COLORS[cue.kind]
	match cue.kind:
		ScreenplayCue.MUSIC:
			return color.lerp(StudioTheme.PANEL, 0.45)
		ScreenplayCue.AMBIENCE:
			return color.lerp(StudioTheme.PANEL, 0.7)
		ScreenplayCue.WAIT:
			return StudioTheme.RAISED
	match _get_voice_state(cue):
		FilmVoices.State.WAITING:
			return color.lerp(StudioTheme.PANEL, 0.65)
		FilmVoices.State.SILENT:
			return StudioTheme.RAISED
	return color


func _get_voice_state(cue: ScreenplayCue) -> FilmVoices.State:
	return voices.get_state(cue) if voices != null else FilmVoices.State.NONE


func _write_names(step: int) -> void:
	var font := get_theme_default_font()
	for second: int in range(0, int(_plan.total_seconds) + 1, step):
		var at := Vector2(second * _px_per_sec + 13.0, RULER_HEIGHT - 9.0)
		if at.x + MIN_MARK_PX * 0.6 < _strip.size.x:
			_strip.draw_string(font, at, FilmOutline.as_clock(second), HORIZONTAL_ALIGNMENT_LEFT, -1, RULER_FONT_SIZE, StudioTheme.TEXT_DIM)
	for index: int in _outline.scenes.size():
		_write_in(_get_scene_rect(index).grow_individual(-10, 0, -6, 0), _outline.scenes[index].name, SCENE_FONT_SIZE, StudioTheme.ON_LAMP if index == _current else StudioTheme.TEXT)
	var clips := _get_clip_rects()
	for title: String in clips:
		_write_in(clips[title].grow_individual(-10, 0, -6, 0), tr(title), SCENE_FONT_SIZE, StudioTheme.TEXT)
	for block: TimelineBlocks.Block in _blocks.all:
		if block.rect.size.x >= MIN_LABEL_PX and block.rect.size.y >= BLOCK_FONT_SIZE:
			var label := block.label if _get_voice_state(block.cue) != FilmVoices.State.MAKING else tr("STUDIO_VOICING_LINE")
			_write_in(block.rect.grow_individual(-6, 0, -4, 0), label, BLOCK_FONT_SIZE, StudioTheme.TEXT)


func _write_in(rect: Rect2, text: String, font_size: int, color: Color) -> void:
	if rect.size.x < font_size * 1.5:
		return
	var line := TextLine.new()
	line.add_string(text, get_theme_default_font(), font_size)
	line.width = rect.size.x
	line.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	line.draw(_strip.get_canvas_item(), rect.position + Vector2(0, (rect.size.y - line.get_size().y) / 2.0), color)


func _draw_marks() -> void:
	if _plan == null:
		return
	var chosen := _blocks.find(_chosen) if _chosen != null else null
	if chosen != null:
		_marks.draw_rect(chosen.rect.grow(1.0), StudioTheme.TEXT, false, 2.0)
		if _can_resize(chosen.cue):
			_marks.draw_rect(Rect2(chosen.rect.end.x - 2.0, chosen.rect.position.y - 1.0, 5.0, chosen.rect.size.y + 2.0), StudioTheme.TEXT)
	if not _is_dragging:
		return
	match _hold:
		Hold.CUE when _drop != null and not (_is_out and _is_new()):
			_draw_held_cues()
		Hold.CUE_END:
			var rect := _held_block.rect
			rect.size.x = maxf(TimelineBlocks.MIN_PX, _drop_end * _px_per_sec - rect.position.x)
			_draw_ghost(rect)
			_draw_guide(_held_block.cue.start, false)
			_draw_guide(_drop_end, true)
			_draw_clock(_held_block.cue.start, true)
			_draw_clock(_drop_end, false)
		Hold.SCENE:
			var rect := _get_scene_rect(_held_scene)
			rect.position.x = clampf(_finger.x - _strip.global_position.x - minf(rect.size.x, 160.0) / 2.0, 0.0, _strip.size.x)
			rect.size.x = minf(rect.size.x, 160.0)
			_draw_ghost(rect)
			var is_last := _drop_scene >= _outline.scenes.size()
			if not _is_out:
				_draw_gap(_plan.story_end if is_last else _outline.scenes[_drop_scene].start)


# The step and what comes along, where they would be.
func _draw_held_cues() -> void:
	var is_in_order := _drop.how == FilmCutter.How.BEFORE or _drop.how == FilmCutter.How.AFTER
	var start := _finger.x - _strip.global_position.x - _grip * _px_per_sec if is_in_order or _is_out else _drop.time * _px_per_sec
	for cue: ScreenplayCue in FilmCutter.get_party(_plan, _held_block.cue):
		var block := _blocks.find(cue) if not _is_new() else _held_block
		if block != null:
			_draw_ghost(Rect2(Vector2(start + block.rect.position.x - _held_block.rect.position.x, block.rect.position.y), block.rect.size))
	if _is_out:
		return
	var from := start / _px_per_sec
	var until := from + _held_block.cue.seconds
	if _held_block.cue.is_loop():
		# Over when the next one begins, wherever it begins itself.
		until = from
	_draw_guide(from, true)
	if until > from:
		_draw_guide(until, false)
	if is_in_order:
		_draw_gap(_drop.time)
	else:
		_draw_clock(from, true)
		if until > from:
			_draw_clock(until, false)


func _draw_ghost(rect: Rect2) -> void:
	var color := StudioTheme.ALERT if _is_out else StudioTheme.TEXT
	_marks.draw_rect(rect, Color(color, 0.3))
	_marks.draw_rect(rect, color, false, 2.0)


# A line from the ruler through every track, to compare with the time and
# with what else goes on: solid at the edge that is held, else dashed.
func _draw_guide(time: float, is_held: bool) -> void:
	var x := clampf(time * _px_per_sec, 1.0, _strip.size.x - 1.0)
	var from := Vector2(x, RULER_HEIGHT - 6.0)
	var to := Vector2(x, _strip.size.y - 6.0)
	if is_held:
		_marks.draw_line(from, to, StudioTheme.GUIDE, 2.0)
	else:
		_marks.draw_dashed_line(from, to, StudioTheme.GUIDE, 2.0, 5.0)


# That time to a tenth of a second on the ruler, left or right of its line
# while there is room.
func _draw_clock(time: float, is_left: bool, back: Color = StudioTheme.GUIDE, front: Color = StudioTheme.PANEL) -> void:
	var tenths := roundi(clampf(time, 0.0, _plan.total_seconds) * 10.0)
	var text := "%s.%d" % [FilmOutline.as_clock(floori(tenths / 10.0)), tenths % 10]
	var font := get_theme_default_font()
	var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, RULER_FONT_SIZE).x + 10.0
	var x := time * _px_per_sec - (width if is_left else 0.0)
	x = clampf(x, _scroll_x, maxf(_scroll_x, _scroll_x + _view.size.x - width))
	_marks.draw_rect(Rect2(x, 2.0, width, RULER_HEIGHT - 8.0), back)
	_marks.draw_string(font, Vector2(x + 5.0, RULER_HEIGHT - 11.0), text, HORIZONTAL_ALIGNMENT_LEFT, -1, RULER_FONT_SIZE, front)


# Between two things: here it goes.
func _draw_gap(time: float) -> void:
	var top := RULER_HEIGHT
	var x := clampf(time * _px_per_sec, 2.0, _strip.size.x - 2.0)
	_draw_clock(time, true, StudioTheme.LAMP, StudioTheme.ON_LAMP)
	_marks.draw_rect(Rect2(x - 4.0, top - 3.0, 8.0, _strip.size.y - top), StudioTheme.TEXT)
	_marks.draw_rect(Rect2(x - 2.0, top - 1.0, 4.0, _strip.size.y - top - 4.0), StudioTheme.LAMP)


# Of rectangles alone, which are drawn in one go with those of the bar below.
func _draw_playhead() -> void:
	_playhead.draw_rect(Rect2(-6, 5, 14, 17), StudioTheme.TEXT)
	_playhead.draw_rect(Rect2(0, 12, 2, _playhead.size.y - 14), StudioTheme.TEXT)
