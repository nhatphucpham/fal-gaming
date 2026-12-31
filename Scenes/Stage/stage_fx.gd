class_name StageFx
extends Node2D
## The effects of a screenplay while they play: those on the stage, before
## and behind the characters, and those over the whole frame (`over`). What
## they look like is in StageEffects and its painters: pure functions of
## their age, so a film repeats exactly. Give `behind` a place under the
## characters and `over` one above the world.
## [codeblock]
## fx.play(&"fx.lightning", actor.position, actor.get_scale_factor())
## [/codeblock]

const UNIT: float = SidePuppet.UNIT

var behind := Node2D.new()
var over := StageFrameFx.new()
## Where the forms of a scene's effects start: scenes look different, and
## each looks the same whenever it is played.
var scene_seed: int = 0
## How the camera sees the stage, and func(actor: StageActor) -> float: how
## far aside of its line someone is.
var lens := StageLens.new()
var get_lane: Callable

## What the camera sees, in stage units.
var _view := Rect2(-100, -150, 200, 200)
var _shots: Array[FxShot] = []
## How often each effect has played in this scene.
var _played: Dictionary[StringName, int] = {}
var _pen := FxPen.new()
var _clock: float = 0.0
var _slot: int = -1
## The layers that showed something when last painted.
var _painted: Array[CanvasItem] = []


func _init() -> void:
	over.shots = _shots
	behind.draw.connect(_draw_behind)


static func has_effect(effect_id: StringName) -> bool:
	return StageEffects.has(effect_id)


## Starts an effect with its feet at `at`; `to` is where a flying one goes
## (or which way a slash looks, by its side of `at`). `seconds` above 0
## stretches it. Of `actor` it takes the head, the place to follow and the
## colours an eye needs. The shot it returns may still be given other
## colours.
func play(effect_id: StringName, at: Vector2, size: float = 1.0, to: Vector2 = Vector2.ZERO, seconds: float = 0.0, actor: StageActor = null) -> FxShot:
	var shot := FxShot.new()
	var effect := StageEffects.find(effect_id)
	shot.effect = effect
	shot.colors = effect.colors
	shot.size = size * effect.scale
	shot.variant = scene_seed + _played.get(effect_id, 0)
	_played[effect_id] = _played.get(effect_id, 0) + 1
	shot.rise = effect.lift * UNIT * size
	shot.side = -1.0 if to != Vector2.ZERO and to.x < at.x else 1.0
	shot.seconds = effect.seconds
	if effect.stays and seconds <= 0.0:
		shot.seconds = INF
	elif seconds > 0.0 and (effect.is_loop or effect.eyes_id != &""):
		shot.seconds = seconds
	elif seconds > 0.0:
		shot.pace = effect.seconds / seconds
	if effect.eyes_id != &"":
		shot.is_brief = shot.seconds < FxEyes.CLOSE_UP_AT_SEC + FxEyes.CLOSE_UP_SEC
	shot.ground = effect.lift / effect.scale
	shot.reach = effect.reach
	shot.place = at - Vector2(0, shot.rise)
	if effect.is_flying:
		shot.place = at
		shot.reach = at.distance_to(to) / (UNIT * shot.size)
		shot.turn = (to - at).angle() if shot.side > 0.0 else (at - to).angle()
	elif effect.approach > 0.0:
		# At whoever it is on, from before them.
		shot.side = -shot.side
		shot.place.x -= shot.side * effect.approach * UNIT * shot.size
	if actor != null:
		shot.actor = actor
		shot.tones = actor.puppet.get_tones()
	elif effect.is_on_head:
		shot.place = at + Vector2(0, SidePuppet.CROWN_Y * UNIT * size)
	_follow(shot)
	_shots.append(shot)
	return shot


## How often `key` was asked for in this scene, before this time.
func count(key: StringName) -> int:
	_played[key] = _played.get(key, 0) + 1
	return _played[key] - 1


## What a feeling of `actor` brings by itself: small, as large as they are.
func play_quiet(effect_id: StringName, actor: StageActor) -> FxShot:
	var size := actor.get_scale_factor()
	var shot := play(effect_id, actor.position, size, actor.position + Vector2(actor.facing, 0), 0.0, actor)
	shot.is_quiet = true
	shot.size = size
	shot.head_size = actor.puppet.get_head_size() / size
	return shot


## Ends what plays; `keeps_cover`: except what hides the frame while the
## scene changes under it.
func clear(keeps_cover: bool = false) -> void:
	_played.clear()
	_shots.assign(_shots.filter(func(shot: FxShot) -> bool: return keeps_cover and shot.effect.covers))
	for shot: FxShot in _shots:
		shot.actor = null
	_redraw()


## Spreading ink or a whipping camera is over the frame.
func has_cover() -> bool:
	return _shots.any(func(shot: FxShot) -> bool: return shot.effect.covers)


## Where the camera looks: `world` leads from the stage to a frame of
## `pixels`.
func show_view(world: Transform2D, pixels: Vector2) -> void:
	if is_zero_approx(world.determinant()):
		# Not laid out yet.
		return
	_view = world.affine_inverse() * Rect2(Vector2.ZERO, pixels)
	over.world = world


func advance(delta: float) -> void:
	if _shots.is_empty():
		return
	_clock += delta
	var is_due := false
	var has_ended := false
	for shot: FxShot in _shots:
		shot.time += delta * shot.pace
		has_ended = has_ended or shot.is_over()
		is_due = is_due or shot.is_quick()
		_follow(shot)
	if has_ended:
		_shots.assign(_shots.filter(func(shot: FxShot) -> bool: return not shot.is_over()))
	var slot := IdleTicks.step_at(_clock)
	if is_due or has_ended or slot != _slot:
		_slot = slot
		_redraw()


func _follow(shot: FxShot) -> void:
	if is_instance_valid(shot.striker):
		var swing := shot.striker.get_swing()
		if swing != null and shot.swing != null:
			# The cut may go on after it has struck.
			shot.swing.go_on(swing)
		elif swing != null and shot.time < FxShot.LATEST_BLADE_SEC:
			shot.lay_on(swing)
	else:
		shot.striker = null
	if not is_instance_valid(shot.actor):
		shot.actor = null
		return
	if shot.effect.dissolves:
		shot.actor.puppet.set_gone(FxMagic.get_gone(shot.time, shot.effect.is_final))
	if shot.effect.flushes:
		shot.actor.puppet.set_flush(FxFeelings.get_flush(shot))
	if shot.effect.dreads:
		shot.actor.puppet.set_dread(FxFeelings.get_flush(shot))
	if shot.effect.is_on_head:
		shot.place = shot.actor.position + shot.actor.puppet.get_crown()
	elif shot.effect.is_on_carried:
		shot.place = shot.actor.position + shot.actor.puppet.get_carried_end()
	elif shot.effect.follows:
		shot.place = shot.actor.position - Vector2(0, shot.rise)


# Only the layers with something on them, and those just emptied.
func _redraw() -> void:
	var layers: Array[CanvasItem] = []
	for shot: FxShot in _shots:
		if shot.effect.front.is_valid():
			layers.append(self)
		if shot.effect.behind.is_valid():
			layers.append(behind)
		if shot.effect.over.is_valid() or shot.effect.grade.is_valid():
			layers.append(over)
	for layer: CanvasItem in layers + _painted:
		layer.queue_redraw()
	_painted = layers


func _draw() -> void:
	_paint(self, &"front")


func _draw_behind() -> void:
	_paint(behind, &"behind")


func _paint(layer: CanvasItem, part: StringName) -> void:
	_pen.fit(layer)
	for shot: FxShot in _shots:
		var painter: Callable = shot.effect.get(part)
		if painter.is_valid():
			shot.fit_stage(_view, lens.place(shot.place.x, get_lane.call(shot.actor) if shot.actor != null and get_lane.is_valid() else 0.0))
			shot.look_at_actor()
			_pen.begin(shot.home, shot.get_opacity(), shot.get_seed())
			painter.call(_pen, shot)
	_pen.canvas.commit(layer.get_canvas_item())
