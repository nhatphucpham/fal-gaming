class_name StageDisasters
extends Node
## Fires, floods, quakes and the like: what changes the whole place, on
## every layer between the sky and the frame. They are planned for a scene
## as it opens, from its effect cues, and painted by a DisasterPainter as
## pure functions of the time. The nodes painted on belong to the backdrop
## and the crowd, but for `front` (before the cast) and `over` (the frame).
## [codeblock]
## disasters.open_scene(cues, light, size)
## disasters.show_at(time, spots)
## [/codeblock]

## Effect that lets every disaster of the scene calm down.
const CALM: StringName = &"fx.calm_down"
## [painter, seconds until it is at its worst, how long the script waits,
## does the crowd leave for good, sounds: [id, first after, again after, how
## often, level]].
static var table: Dictionary[StringName, Array] = {
	&"fx.house_fire": [DisasterFire, 9.0, 2.5, false, [[&"fire_crackle", 0.0, 3.4, 12, &"level.normal"], [&"fire_whoosh", 0.3, 5.0, 3, &"level.soft"]]],
	&"fx.forest_fire": [DisasterForestFire, 10.0, 3.0, true, [[&"fire_crackle", 0.0, 3.4, 12, &"level.normal"], [&"fire_whoosh", 0.6, 4.2, 4, &"level.soft"]]],
	&"fx.earthquake": [DisasterQuake, 7.0, 4.0, false, [[&"earth_rumble", 0.0, 3.2, 2, &"level.normal"], [&"boom", 2.6, 1.4, 2, &"level.soft"]]],
	&"fx.landslide": [DisasterLandslide, 7.0, 6.0, true, [[&"earth_rumble", 0.0, 2.8, 3, &"level.normal"], [&"boom", 1.9, 1.3, 3, &"level.soft"]]],
	&"fx.roots": [DisasterRoots, 9.0, 5.0, false, [[&"earth_rumble", 0.0, 3.0, 3, &"level.normal"], [&"boom", 0.7, 1.7, 4, &"level.soft"]]],
	&"fx.tide": [DisasterWater, 12.0, 3.0, true, [[&"wave_wash", 0.0, 4.2, 8, &"level.normal"]]],
	&"fx.flood": [DisasterWater, 9.0, 3.0, true, [[&"water_roar", 0.0, 3.6, 9, &"level.normal"]]],
	&"fx.tsunami": [DisasterWater, 10.0, 9.5, true, [[&"earth_rumble", 0.0, 3.0, 2, &"level.soft"], [&"water_roar", 2.5, 3.0, 4, &"level.normal"], [&"wave_crash", 6.0, 9.0, 1, &"level.loud"]]],
}
const CALM_SEC: float = 5.0
const CALM_WAIT_SEC: float = 1.5

static var _painters: Dictionary[GDScript, DisasterPainter] = {}

var front := Node2D.new()
var over := Control.new()

var _disasters: Array[StageDisaster] = []
var _houses: Array[StageHouses.House] = []
var _light: StageLight
var _place_id: StringName
var _pen := FxPen.new()
var _slot: int = -1
var _pixels := Vector2.ONE
var _backdrop: StageBackdrop
var _crowd: StageCrowd
## Every layer painted on, and which it is; none before the first disaster.
var _layers: Array[CanvasItem] = []
var _layer_ids: Array[DisasterPainter.Layer] = []


func _init(backdrop: StageBackdrop, crowd: StageCrowd) -> void:
	_backdrop = backdrop
	_crowd = crowd
	over.mouse_filter = Control.MOUSE_FILTER_IGNORE


static func has(effect_id: StringName) -> bool:
	return table.has(effect_id) or effect_id == CALM


## How long the script waits after a disaster has begun; it goes on.
static func get_cue_sec(effect_id: StringName, asked: float) -> float:
	var usual: float = CALM_WAIT_SEC if effect_id == CALM else table[effect_id][2]
	return minf(usual, asked) if asked > 0.0 else usual


## Seconds until the last of the crowd is dead; 0 for one that kills nobody.
static func get_doom_sec(cue: ScreenplayCue) -> float:
	if table[cue.id][0] != DisasterRoots:
		return 0.0
	return DisasterRoots.LAST * (cue.asked_seconds if cue.asked_seconds > 0.0 else float(table[cue.id][1]))


static func makes_leave(effect_id: StringName) -> bool:
	return table[effect_id][3]


## Where it comes from: the side the script names, else the right.
static func get_side(cue: ScreenplayCue) -> float:
	return -1.0 if StageTimeline.SPOTS.get(cue.spot_id, 0.0) < 0.0 else 1.0


## [when from the cue's start, sound, level] of each sound of a cue, until
## `end` seconds after it.
static func get_sounds(cue: ScreenplayCue, end: float) -> Array[Array]:
	var sounds: Array[Array] = []
	if cue.id == CALM:
		return sounds
	var pace := cue.asked_seconds / float(table[cue.id][1]) if cue.asked_seconds > 0.0 else 1.0
	for sound: Array in table[cue.id][4]:
		for turn: int in sound[3]:
			var at: float = sound[1] * pace + sound[2] * turn
			if at < end:
				sounds.append([at, sound[0], sound[4]])
	return sounds


## Plans what the effect cues of a scene bring. `cues`: those of this scene.
func open_scene(place_id: StringName, light: StageLight, cues: Array[ScreenplayCue]) -> void:
	_disasters.clear()
	_place_id = place_id
	_light = light
	for cue: ScreenplayCue in cues:
		if cue.kind != ScreenplayCue.EFFECT or not has(cue.id):
			continue
		if cue.id == CALM:
			for disaster: StageDisaster in _disasters:
				if disaster.calm_start == INF:
					disaster.calm_start = cue.start
					disaster.calm_seconds = cue.asked_seconds if cue.asked_seconds > 0.0 else CALM_SEC
		elif not _disasters.any(func(other: StageDisaster) -> bool: return other.id == cue.id and other.calm_start == INF and cue.start < other.start + other.seconds):
			_disasters.append(_plan(cue))
	var has_tree := cues.any(func(cue: ScreenplayCue) -> bool: return cue.kind == ScreenplayCue.PROP and cue.id == DisasterRoots.TREE)
	for disaster: StageDisaster in _disasters:
		disaster.has_own_tree = has_tree
	var needs_any := _disasters.any(func(disaster: StageDisaster) -> bool: return disaster.painter.needs_houses())
	var burns := _disasters.any(func(disaster: StageDisaster) -> bool: return disaster.id == &"fx.house_fire")
	_houses = StageHouses.make(place_id, burns, needs_any) if not _disasters.is_empty() else ([] as Array[StageHouses.House])
	for disaster: StageDisaster in _disasters:
		disaster.houses = _houses
	_backdrop.is_without_houses = not _disasters.is_empty()
	if _layers.is_empty() and not _disasters.is_empty():
		_take_layers()
	_slot = -1
	for layer: CanvasItem in _layers:
		layer.queue_redraw()


func is_empty() -> bool:
	return _disasters.is_empty()


## The stage's clock is at `time`; people of the cast stand at `spots`, the
## smallest `least_tall`, and the widest shot shows `reach` to each side.
func show_at(time: float, spots: PackedFloat32Array, least_tall: float, reach: float, pixels: Vector2) -> void:
	if _disasters.is_empty():
		return
	const NECK: float = 0.62
	var is_changing := false
	for disaster: StageDisaster in _disasters:
		is_changing = is_changing or time >= disaster.start
		disaster.time = time - disaster.start
		disaster.spots = spots
		disaster.deepest = least_tall * NECK
		disaster.reach = reach
	var slot := IdleTicks.step_at(time)
	if slot == _slot or (_slot >= 0 and not is_changing and pixels == _pixels):
		return
	_slot = slot
	_pixels = pixels
	for layer: CanvasItem in _layers:
		layer.queue_redraw()


## When what `cue` began calms down, on the stage's clock; INF for never.
func get_calm_start(cue: ScreenplayCue) -> float:
	for disaster: StageDisaster in _disasters:
		if disaster.id == cue.id and disaster.start == cue.start:
			return disaster.calm_start
	return INF


## How far the ground moves now, in pixels.
func get_sway() -> Vector2:
	var sway := Vector2.ZERO
	for disaster: StageDisaster in _disasters:
		sway += disaster.painter.get_sway(disaster) * _pixels.y
	return sway


## Their light on the cast and the crowd.
func get_tint() -> Color:
	var tint := Color.WHITE
	for disaster: StageDisaster in _disasters:
		if disaster.has_begun():
			tint *= disaster.painter.get_tint(disaster)
	return tint


func _take_layers() -> void:
	_crowd.add_covers()
	_layers.assign(_backdrop.sets + _crowd.covers + [front, over])
	_layer_ids.assign([DisasterPainter.Layer.FAR, DisasterPainter.Layer.MID, DisasterPainter.Layer.NEAR, DisasterPainter.Layer.GROUND])
	for cover: Node2D in _crowd.covers:
		_layer_ids.append(DisasterPainter.Layer.ROW if cover != _crowd.covers[-1] else DisasterPainter.Layer.ROW_FRONT)
	_layer_ids.append_array([DisasterPainter.Layer.FRONT, DisasterPainter.Layer.OVER])
	for index: int in _layers.size():
		_layers[index].draw.connect(_draw_layer.bind(index))


func _plan(cue: ScreenplayCue) -> StageDisaster:
	var disaster := StageDisaster.new()
	disaster.id = cue.id
	disaster.painter = _get_painter(table[cue.id][0])
	disaster.start = cue.start
	disaster.seconds = cue.asked_seconds if cue.asked_seconds > 0.0 else table[cue.id][1]
	disaster.side = get_side(cue)
	disaster.is_side_asked = cue.spot_id != &""
	disaster.seed = _disasters.size() + posmod(cue.line_number, 7)
	disaster.place_id = _place_id
	disaster.light = _light
	return disaster


static func _get_painter(script: GDScript) -> DisasterPainter:
	if not _painters.has(script):
		_painters[script] = script.new()
	return _painters[script]


func _draw_layer(index: int) -> void:
	if _disasters.is_empty():
		return
	var layer := _layer_ids[index]
	# Nobody stands between these rows of an empty street.
	if layer == DisasterPainter.Layer.ROW and _crowd.is_empty():
		return
	if layer in [DisasterPainter.Layer.ROW, DisasterPainter.Layer.ROW_FRONT]:
		for disaster: StageDisaster in _disasters:
			disaster.row_y = StageCrowd.LANES[index - _backdrop.sets.size()]
	_pen.fit(_layers[index])
	var home := Transform2D()
	if layer == DisasterPainter.Layer.OVER:
		var shot := FxShot.new()
		shot.fit_frame(over.size)
		home = shot.home
		for disaster: StageDisaster in _disasters:
			disaster.frame = shot.frame
	_pen.begin(home, 1.0)
	if layer == DisasterPainter.Layer.NEAR:
		_paint_houses()
	for disaster: StageDisaster in _disasters:
		if disaster.painter.get_layers().has(layer):
			disaster.painter.paint(_pen, disaster, layer)
	_pen.canvas.commit(_layers[index].get_canvas_item())


func _change_houses() -> void:
	for house: StageHouses.House in _houses:
		house.burnt = 0.0
		house.fallen = 0.0
		house.lean = 0.0
		house.is_gone = false
	for disaster: StageDisaster in _disasters:
		if disaster.has_begun():
			disaster.painter.change_houses(disaster, _houses)


func _paint_houses() -> void:
	_change_houses()
	for house: StageHouses.House in _houses:
		StageHouses.paint(_pen, house, _light)
