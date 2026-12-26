class_name SideMotion
extends RefCounted
## Plays the side-view rig: one clip or gait at a time, eased into the next,
## with supple arms, hair, cloth, scabbard and the traces a painter needs
## (sword trail, afterimages). It steps at a fixed rate, so a film comes out
## the same at any speed.
## [codeblock]
## motion.play(&"clip.combo")
## motion.step(delta)
## painter.paint(motion.frame, motion.strands.points)
## [/codeblock]

enum Gait { NONE, WALK, RUN }

const STEPS_PER_SEC: float = 120.0
const STEP_SEC: float = 1.0 / STEPS_PER_SEC
const CLIP_FPS: float = 60.0
## Footfalls are never heard further apart than this.
const LONGEST_STEP_SEC: float = 0.5
const GAIT_FADE_SEC: float = 0.2
const EFFORT_PER_SEC: float = 2.6
const PUSH_OFF_SEC: float = 0.4
const TRAIL_STEPS: int = 14
const AFTERIMAGE_STEPS: int = 6
const AFTERIMAGES: int = 3
## Arm fields the putting away of the sword takes over from any other move.
const ARM_FIELDS: Array[int] = [
	SidePose.U, SidePose.U_B, SidePose.L, SidePose.L_B, SidePose.W, SidePose.W_B, SidePose.OPEN, SidePose.OPEN_B, SidePose.KF,
	SidePose.GRIP, SidePose.SB, SidePose.DUO,
]


## Where the sword was on one step.
class TrailPoint:
	extends RefCounted
	var tip: Vector2
	var middle: Vector2
	var is_cutting: bool


## What an afterimage repaints.
class Afterimage:
	extends RefCounted
	var frame: SideFrame
	var points: Array[PackedVector2Array]
	var travel: float


static var _resting_strands: SideStrands

var is_bare: bool = false
var frame: SideFrame
var strands := SideStrands.new()
var clip_id: StringName = &""
var gait: Gait = Gait.NONE
## 0 an easy run, 1 a full sprint.
var effort_goal: float = 0.0
## How far the figure has gone ahead on its own, in rig units: feet and
## wind follow it.
var travel: float = 0.0
## Stretches a clip's own way ahead, to meet a target at any distance.
var reach: float = 1.0
var trail: Array[TrailPoint] = []
var afterimages: Array[Afterimage] = []
var is_frozen: bool = false

var _pose := SidePose.new() ## Before arms and reach: what the next move starts from.
var _arms := SideArms.new()
var _scabbard := SideScabbard.new()
var _shown_reach: float = 1.0 ## Of the last step.
var _keys: SideKeys
var _clip_frame: float = 0.0
var _gait_from: SidePose
var _gait_time: float = 0.0
var _phase: float = 0.0
var _effort: float = 0.0
var _put_away: SideKeys
var _put_away_frame: float = 0.0
var _left: float = 0.0
var _seen_travel: float = 0.0
var _steps: int = 0
## Rig units a second.
var _speed: float = 0.0
var _blow_step: int = -99


func _init(bare: bool = false) -> void:
	is_bare = bare
	_keys = SideKeys.new(SideClips.get_keys(&"clip.stand"), null, is_bare)
	clip_id = &"clip.stand"
	_pose = _keys.get_pose(0.0, PackedFloat32Array([0, 0]))
	if _resting_strands == null:
		_let_strands_settle()
	strands = _resting_strands.copy()
	_tick(0.0)


# Hair and cloth come to rest before anyone looks: once for all figures.
func _let_strands_settle() -> void:
	const SETTLE_STEPS: int = 90
	var standing := SideFrame.new(_pose)
	_resting_strands = SideStrands.new()
	for _step: int in SETTLE_STEPS:
		_resting_strands.step(standing, 0.0, STEP_SEC)


## `keeps_facing`: see SideKeys. `is_kneeling`: a gesture of
## SideGestures.KNEELING made on one's knees.
func play(id: StringName, keeps_facing: bool = true, is_kneeling: bool = false) -> void:
	assert(SideClips.has_clip(id), "SideRig: there is no clip %s" % id)
	var first := _get_start()
	var is_drawn := is_sword_out()
	if is_drawn and id == &"clip.raise":
		id = &"clip.raise_drawn"
	if is_drawn and not SideClips.DRAWN.has(id):
		_start_putting_away(first)
	elif not is_drawn or SideClips.DRAWN.has(id):
		_put_away = null
	var keys := SideClips.get_keys(id, is_drawn)
	_keys = SideKeys.new(SideGestures.make_kneeling(keys) if is_kneeling else keys, first, is_bare, keeps_facing)
	_clip_frame = 0.0
	clip_id = id
	gait = Gait.NONE


## Walks or runs from now on; `travel` drives the feet.
func go(kind: Gait) -> void:
	if gait == kind:
		return
	if is_sword_out():
		_start_putting_away(_get_start())
	if gait == Gait.NONE:
		_phase = 0.1
		_effort = 0.0
	_gait_from = _get_start()
	_gait_time = 0.0
	gait = kind
	clip_id = &""


## Put somewhere else or turned round, without wind from it.
func forget_travel(new_travel: float) -> void:
	travel = new_travel
	_seen_travel = new_travel
	strands.forget_travel()
	trail.clear()
	afterimages.clear()


## Turned to us or away from us.
func is_facing() -> bool:
	return absf(_pose.v[SidePose.AIM]) > 45.0


func is_sword_out() -> bool:
	return _pose.v[SidePose.SHEATHED] <= 0.0 or (_put_away != null and _put_away_frame < _put_away.total_frames - 1.0)


## Still inside a clip that ends; loops and rests are not.
func is_acting() -> bool:
	return gait != Gait.NONE or not (SideClips.LOOP_FRAMES.has(clip_id) or _clip_frame >= _keys.total_frames)


func has_ended() -> bool:
	return gait == Gait.NONE and not SideClips.LOOP_FRAMES.has(clip_id) and _clip_frame >= _keys.total_frames


## Seconds between two footfalls at the last step's speed, which is slow
## while setting off; 0 when no foot falls.
func get_step_sec() -> float:
	if gait == Gait.NONE or _speed <= 1.0:
		return 0.0
	var stride := SideGait.WALK_STRIDE if gait == Gait.WALK else SideGait.get_run_stride(_effort)
	return minf(stride / 2.0 / _speed, LONGEST_STEP_SEC)


## How long it has been playing.
func get_seconds() -> float:
	return _steps * STEP_SEC


func step(delta: float) -> void:
	if is_frozen:
		_seen_travel = travel
		return
	_left += delta
	var ticks := int(_left / STEP_SEC + 0.0001)
	_left -= ticks * STEP_SEC
	for index: int in ticks:
		_tick((travel - _seen_travel) / (ticks - index))


func _tick(moved: float) -> void:
	_seen_travel += moved
	_speed = absf(moved) / STEP_SEC
	var free := PackedFloat32Array([1.0, 1.0])
	if gait == Gait.NONE:
		_pose = _next_clip_pose(free)
	else:
		_pose = _next_gait_pose(moved)
		free = PackedFloat32Array([0.0, 0.0])
	var shown := _pose.copy()
	if _put_away != null:
		_lay_putting_away(shown)
	elif gait == Gait.NONE:
		_arms.step(shown, free, STEP_SEC)
	else:
		_arms.reset()
	shown.v[SidePose.X] *= reach
	_shown_reach = reach
	frame = SideFrame.new(shown)
	_scabbard.step(frame, STEP_SEC)
	strands.step(frame, _seen_travel, STEP_SEC)
	_steps += 1
	_leave_traces()


func _next_clip_pose(free: PackedFloat32Array) -> SidePose:
	_clip_frame += CLIP_FPS * STEP_SEC
	if SideClips.LOOP_FRAMES.has(clip_id) and _clip_frame > _keys.total_frames:
		_clip_frame -= SideClips.LOOP_FRAMES[clip_id]
	return _keys.get_pose(minf(_clip_frame, _keys.total_frames), free)


func _next_gait_pose(moved: float) -> SidePose:
	_gait_time += STEP_SEC
	var pose: SidePose
	if gait == Gait.WALK:
		_phase += absf(moved) / SideGait.WALK_STRIDE
		pose = SideGait.make_walk(_phase)
	else:
		_effort = move_toward(_effort, effort_goal, EFFORT_PER_SEC * STEP_SEC)
		_phase += absf(moved) / SideGait.get_run_stride(_effort)
		var low := 0.0
		if effort_goal > 0.5 and _gait_time < PUSH_OFF_SEC:
			low = pow(sin(PI * _gait_time / PUSH_OFF_SEC), 2.0)
		pose = SideGait.make_run(_phase, _effort, low, is_bare)
	pose.v[SidePose.BARE] = 1.0 if is_bare else 0.0
	if _gait_time < GAIT_FADE_SEC:
		pose = _gait_from.blended(pose, smoothstep(0.0, GAIT_FADE_SEC, _gait_time))
	return pose


func _start_putting_away(first: SidePose) -> void:
	if _put_away != null:
		return
	_put_away = SideKeys.new(SideClips.get_keys(&"clip.sheathe"), first, is_bare)
	_put_away_frame = 0.0


# The arms sheathe the sword while the body goes on, then ease into what the
# arms of the move do.
func _lay_putting_away(shown: SidePose) -> void:
	const EASE_FRAMES: float = 10.0
	_put_away_frame += CLIP_FPS * STEP_SEC
	var arms := _put_away.get_pose(minf(_put_away_frame, _put_away.total_frames), PackedFloat32Array([0, 0]))
	var weight := 1.0 - smoothstep(0.0, EASE_FRAMES, _put_away_frame - _put_away.total_frames)
	for field: int in ARM_FIELDS:
		shown.v[field] = lerpf(shown.v[field], arms.v[field], weight)
	shown.v[SidePose.SHEATHED] = arms.v[SidePose.SHEATHED]
	shown.v[SidePose.PULL] = arms.v[SidePose.PULL]
	if weight <= 0.0:
		_put_away = null
		_arms.reset()


# Where the next move starts: here, whatever its own reach is.
func _get_start() -> SidePose:
	var start := _settled(_pose)
	start.v[SidePose.X] *= _shown_reach / reach
	for side: int in 2:
		_arms.drop_turns(side, start.v[SidePose.U + side])
	return start


# Whole turns left over from spins and flips are dropped, so the next move
# does not undo them.
static func _settled(pose: SidePose) -> SidePose:
	var out := pose.copy()
	for field: int in [SidePose.ROT, SidePose.YAW]:
		out.v[field] = SideRig.wrap(out.v[field])
	for side: int in 2:
		var turns := out.v[SidePose.U + side] - SideRig.wrap(out.v[SidePose.U + side])
		out.v[SidePose.U + side] -= turns
		out.v[SidePose.L + side] -= turns
	return out


func _leave_traces() -> void:
	const AFTER_BLOW_STEPS: int = 5
	var v := frame.pose.v
	var point := TrailPoint.new()
	point.tip = frame.at[SideRig.TIP]
	point.middle = frame.at[SideRig.MID]
	var is_out := v[SidePose.SHEATHED] <= 0.0 and v[SidePose.PULL] <= 0.0 and v[SidePose.QUIET] <= 0.0
	_blow_step = _steps if v[SidePose.GHOST] > 0.0 else _blow_step
	point.is_cutting = is_out and _steps - _blow_step <= AFTER_BLOW_STEPS
	trail.append(point)
	if trail.size() > TRAIL_STEPS:
		trail.pop_front()
	if _steps % AFTERIMAGE_STEPS != 0:
		return
	if v[SidePose.GHOST] > 0.0:
		var image := Afterimage.new()
		image.frame = frame
		image.points = strands.points.duplicate(true)
		image.travel = _seen_travel
		afterimages.append(image)
	elif not afterimages.is_empty():
		afterimages.pop_front()
	if afterimages.size() > AFTERIMAGES:
		afterimages.pop_front()
