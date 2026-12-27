class_name CreatureMotion
extends RefCounted
## Plays an animal: one clip or gait at a time, eased into the next, with
## breath, blinks, a following tail and the clip's effects. It steps at a
## fixed rate, so a film comes out the same at any speed. Joints are only
## solved when somebody asks for them, once a painted frame.
## [codeblock]
## var motion := CreatureMotion.new(CreatureRig.make(&"horse"))
## motion.go(CreatureMoves.TROT)
## motion.travel += 2.4
## motion.step(delta)
## [/codeblock]

const STEP_SEC: float = 1.0 / CreatureRig.FPS
const BREATH_FRAMES: float = 150.0
const BLINK_EVERY_FRAMES: int = 170
const BLINK_FRAMES: int = 7
const SHUT: float = 0.1
const RISE_SEC: float = 0.7
const RISE_FROM_SITTING_SEC: float = 0.4
## Steps are never heard further apart than this.
const LONGEST_STEP_SEC: float = 0.5

var rig: CreatureRig
## Empty while it goes somewhere.
var clip_id: StringName = &""
var gait_id: StringName = &""
## How far it has gone ahead, in rig units: it drives the feet.
var travel: float = 0.0
## Mouth opened by speech, 0..1.
var speech: float = 0.0
## Stretches the way a clip goes ahead, to meet a target.
var reach: float = 1.0
var is_frozen: bool = false
var fx := CreatureFx.new()
## Radians of breath and sway.
var clock: float = 0.0
var pose: CreaturePose

var _keys: CreatureKeys
var _frame: float = 0.0
var _phase: float = 0.0
var _from: CreaturePose
var _fade: float = 0.0
var _fade_frames: float = 1.0
var _steps: int = 0
var _left: float = 0.0
var _seen_travel: float = 0.0
var _speed: float = 0.0
var _solved: CreaturePose


func _init(of_rig: CreatureRig) -> void:
	rig = of_rig
	play(CreatureMoves.STAND)
	step(STEP_SEC)


func play(id: StringName) -> void:
	assert(rig.can_play(id), "CreatureMotion: a %s has no clip %s" % [rig.animal_id, id])
	# Nobody gets up in a blink.
	_leave(maxf(rig.get_fade_sec(id), _get_rise_sec()) if is_low() and id != clip_id else rig.get_fade_sec(id))
	_keys = rig.make_keys(id)
	_frame = 0.0
	clip_id = id
	gait_id = &""
	reach = 1.0


func go(id: StringName) -> void:
	if gait_id == id:
		return
	assert(rig.has_gait(id), "CreatureMotion: a %s has no gait %s" % [rig.animal_id, id])
	_leave(_get_rise_sec() if is_low() else rig.get_fade_sec(&""))
	gait_id = id
	clip_id = &""
	_phase = 0.0


## Put somewhere else or turned round.
func forget_travel(new_travel: float) -> void:
	travel = new_travel
	_seen_travel = new_travel
	fx.clear()


## Lying or sitting.
func is_low() -> bool:
	return CreatureMoves.LASTING.has(clip_id)


## Still inside a clip that ends; loops and rests are not.
func is_acting() -> bool:
	return gait_id != &"" or (_keys.loop_frames <= 0.0 and _frame < _keys.total_frames)


func has_ended() -> bool:
	return gait_id == &"" and _keys.loop_frames <= 0.0 and _frame >= _keys.total_frames


## The way ahead the clip has gone and stays gone, in rig units: the caller
## moves the animal there, and it stands without a jump.
func take_way() -> float:
	if pose == null or gait_id != &"":
		return 0.0
	var way := rig.get_x(pose)
	_keys = rig.make_keys(CreatureMoves.STAND)
	clip_id = CreatureMoves.STAND
	_frame = 0.0
	reach = 1.0
	rig.shift(pose, -way)
	_solved = null
	return way


## Seconds between two footfalls at the last step's speed; 0 when none falls.
func get_step_sec() -> float:
	if gait_id == &"" or _speed <= 1.0:
		return 0.0
	return minf(rig.get_stride(gait_id) / 2.0 / _speed, LONGEST_STEP_SEC)


func step(delta: float) -> void:
	if is_frozen:
		_seen_travel = travel
		return
	_left += delta
	var ticks := int(_left / STEP_SEC + 0.0001)
	_left -= ticks * STEP_SEC
	for index: int in ticks:
		_tick((travel - _seen_travel) / (ticks - index))


## Finds the joints of the present pose, unless they are already known.
func solve() -> void:
	if _solved != pose:
		rig.solve(pose)
		_solved = pose


func _get_rise_sec() -> float:
	return RISE_FROM_SITTING_SEC if clip_id == CreatureMoves.SIT else RISE_SEC


func _leave(seconds: float) -> void:
	if pose != null:
		_from = pose
		_fade = 0.0
		_fade_frames = seconds / STEP_SEC


func _tick(moved: float) -> void:
	_seen_travel += moved
	_speed = absf(moved) / STEP_SEC
	_steps += 1
	fx.step(1.0)
	var next: CreaturePose
	if gait_id != &"":
		var strides := absf(moved) / rig.get_stride(gait_id)
		_phase += strides
		clock += maxf(strides * TAU, rig.get_clock_step() * 0.25)
		next = rig.make_gait_pose(gait_id, _phase)
	else:
		clock += rig.get_clock_step()
		next = _next_clip_pose()
	var is_blinking := gait_id == &"" and _steps % BLINK_EVERY_FRAMES >= BLINK_EVERY_FRAMES - BLINK_FRAMES
	rig.enliven(next, _steps / BREATH_FRAMES * TAU, SHUT if is_blinking else 1.0, speech)
	if _from != null:
		_fade += 1.0
		if _fade < _fade_frames:
			next = _from.blended(next, smoothstep(0.0, _fade_frames, _fade))
		else:
			_from = null
	pose = next
	rig.follow(pose, clock)


func _next_clip_pose() -> CreaturePose:
	var before := _frame
	_frame = _keys.wrapped(_frame + 1.0)
	var next := _keys.get_pose(_frame)
	if reach != 1.0:
		rig.shift(next, rig.get_x(next) * (reach - 1.0))
	var cues := _keys.get_cues(before, _frame)
	if not cues.is_empty():
		rig.solve(next)
		_solved = next
		for cue: CreatureKeys.Cue in cues:
			fx.start(cue.kind, rig.get_fx_place(cue.kind), _seen_travel)
	return next
