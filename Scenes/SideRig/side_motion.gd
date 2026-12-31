class_name SideMotion
extends RefCounted
## Plays the side-view rig: one clip or gait at a time, eased into the next,
## with supple arms, hair, cloth, scabbard and the traces a painter needs
## (sword trail, afterimages). It steps at a fixed rate, so a film comes out
## the same at any speed.
## [codeblock]
## var motion := SideMotion.new(SideLook.new(SideLook.Outfit.ROBE, SideLook.Weapon.SWORD))
## motion.play(&"clip.combo")
## motion.step(delta)
## painter.paint(motion.frame, motion.strands.points)
## [/codeblock]

enum Gait { NONE, WALK, RUN, SKIP, SNEAK, LIMP, CRAWL, CARRY }
## Gestures can be made on one knee, on a bench, at a table, on both knees,
## astride a statue or lying down; see SideGestures.
enum Posture { STANDING, KNEELING, SEATED, AT_TABLE, ON_KNEES, PERCHED, LYING }

const STEPS_PER_SEC: float = 120.0
const STEP_SEC: float = 1.0 / STEPS_PER_SEC
const CLIP_FPS: float = 60.0
## Footfalls are never heard further apart than this.
const LONGEST_STEP_SEC: float = 0.5
const GAIT_FADE_SEC: float = 0.2
const LOWER_FADE_SEC: float = 0.4
const EFFORT_PER_SEC: float = 2.6
## Turned this far, a gait is drawn for the front or the back.
const FACING_FROM_DEG: float = 60.0
const PUSH_OFF_SEC: float = 0.4
## Lower than this a figure can push off for a hop; else it is in one.
const ON_GROUND: float = 3.0
const TRAIL_STEPS: int = 14
## Longer than any one cut takes.
const SWING_STEPS: int = 48
const AFTERIMAGE_STEPS: int = 6
const AFTERIMAGES: int = 3
## Arm fields the putting away of the sword takes over from any other move.
const ARM_FIELDS: Array[int] = [
	SidePose.U, SidePose.U_B, SidePose.L, SidePose.L_B, SidePose.W, SidePose.W_B, SidePose.OPEN, SidePose.OPEN_B, SidePose.KF,
	SidePose.GRIP, SidePose.SB, SidePose.DUO, SidePose.ACROSS,
]


## Where the sword was on one step.
class TrailPoint:
	extends RefCounted
	var tip: Vector2
	var middle: Vector2
	var is_cutting: bool
	## The blade is on the far side of the body.
	var is_far: bool = false


## What an afterimage repaints.
class Afterimage:
	extends RefCounted
	var frame: SideFrame
	var points: Array[PackedVector2Array]
	var travel: float


## Hair and cloth at rest, by weapon, body and what hangs.
static var _resting_strands: Dictionary[String, SideStrands] = {}

var weapon: SideWeapon
var body: SideBody
## Where all of it is on the last step.
var frame: SideFrame:
	get:
		_solve()
		return frame
var strands: SideStrands
## The clip asked for; weapon and body may play their own in its place.
var clip_id: StringName = &""
var gait: Gait = Gait.NONE
## 0 an easy run, 1 a full sprint.
var effort_goal: float = 0.0
## How far the figure has gone ahead on its own, in rig units: feet and
## wind follow it.
var travel: float = 0.0
## Stretches a clip's own way ahead, to meet a target at any distance.
var reach: float = 1.0
## Or goes up to the target first, in rig units, so that the clip itself is
## played as it was drawn: for clips with a "close" field.
var approach: float = 0.0
var trail: Array[TrailPoint] = []
## The whole way of the latest cut, and which cut that is.
var swing: Array[TrailPoint] = []
var swing_number: int = 0
var afterimages: Array[Afterimage] = []
var fx := SideFxPlayer.new()
var is_frozen: bool = false
## Only on its way to a later moment, seen by nobody: goes in long steps and
## leaves out what is forgotten by then, such as hair, cloth and traces.
var is_hurried: bool = false:
	set(value):
		if value == is_hurried:
			return
		is_hurried = value
		if value:
			trail.clear()
			afterimages.clear()
			_flight = null
		else:
			var clock := strands.clock
			strands = _strands_at_rest.copy()
			strands.clock = clock
			_forget_wind()
## A prop of the store its arms are bent round, or null.
var carried: SideCarried
## On horseback: holds the figure in the saddle.
var seat: SideSeat
## On its way up, over or down something, or on top of it.
var climb: SideClimb
## Where its hands meet somebody else's, ahead and up from its feet.
var meeting := SideDeedClips.MET
## How much of a bandage its shin has by now, 0..1: it is not taken off.
var bandaged: float = 0.0
## Where it is looked at from, in degrees: 0 from its side, 90 from before
## it, -90 from behind.
var view_aim: float = 0.0:
	set(value):
		if not is_equal_approx(value, view_aim):
			view_aim = value
			_settle_in_view()

## The pose `frame` is still to be found from; null when it is found.
var _unsolved: SidePose
var _strands_at_rest: SideStrands
var _pose := SidePose.new() ## Before arms and reach: what the next move starts from.
var _arms := SideArms.new()
var _scabbard := SideScabbard.new()
var _belly := SideBelly.new()
var _flame := SideFlame.new()
var _shown_reach: float = 1.0 ## Of the last step.
var _shown_approach: float = 0.0
var _keys: SideKeys
var _loop_frames: float = 0.0
var _flight: SideFlight
var _clip_frame: float = 0.0
var _gait_from: SidePose
var _gait_time: float = 0.0
var _phase: float = 0.0
var _going: float = 0.0 ## 1 on the way, 0 in a clip, eased between them.
## 1 folded up on the ground, 0 not, eased between them.
var _folded: float = 0.0
var _is_guarded: bool = false ## The walk came out of a guard.
var _effort: float = 0.0
var _put_away: SideKeys
var _put_away_frame: float = 0.0
var _left: float = 0.0
var _manner: SideGait ## How this body walks with this weapon.
var _seen_travel: float = 0.0
var _steps: int = 0
## Rig units a second.
var _speed: float = 0.0
var _blow_step: int = -99


func _init(look: SideLook) -> void:
	body = SideBodies.get_body(look.body)
	weapon = SideWeapon.get_weapon(SideLook.Weapon.NONE if body.is_harmless else look.weapon)
	_manner = weapon.get_gait(body)
	_arms.is_firm = weapon.is_firm
	play(&"clip.stand")
	_pose = _keys.get_pose(0.0, PackedFloat32Array([0, 0]))
	var key := "%d:%d:%s" % [look.weapon, look.body, SideCords.get_key(look)]
	if not _resting_strands.has(key):
		_resting_strands[key] = _let_strands_settle(SideCords.get_cords(look))
	_strands_at_rest = _resting_strands[key]
	strands = _strands_at_rest.copy()
	_tick(0.0)


# Hair and cloth come to rest before anyone looks: once for all figures.
func _let_strands_settle(cords: Dictionary[int, SideCords.Cord]) -> SideStrands:
	const SETTLE_STEPS: int = 90
	var standing := SideFrame.new(_pose, body)
	var resting := SideStrands.new(cords)
	for _step: int in SETTLE_STEPS:
		resting.step(standing, 0.0, STEP_SEC)
	return resting


## `keeps_facing`: see SideKeys. `posture`: how a gesture is made
## that can be made low down, see SideGestures.
func play(id: StringName, keeps_facing: bool = true, posture: Posture = Posture.STANDING) -> void:
	var first := _get_start() if _keys != null else null
	var is_drawn := first != null and is_sword_out()
	if is_drawn and id == &"clip.raise":
		id = &"clip.raise_drawn"
	var own_id := weapon.get_clip(id, body)
	var stays_in_hand := is_drawn and SideClips.IN_HAND.has(own_id)
	if is_drawn and not SideClips.DRAWN.has(id) and not stays_in_hand:
		_start_putting_away(first)
	else:
		_put_away = null
	assert(SideClips.has_clip(own_id), "SideRig: there is no clip %s" % own_id)
	var keys := SidePainClips.start_low(own_id, clip_id, SideClips.get_keys(own_id, is_drawn))
	keys = SideFrailClips.start_low(own_id, clip_id, keys)
	if SideDeedClips.JOINED.has(own_id):
		keys = SideDeedClips.meet(keys, meeting)
	if stays_in_hand:
		keys = SideClips.keep_in_hand(own_id, keys)
	elif first != null and id == weapon.get_clip(&"act.block", body) and first.v[SidePose.Y] < ON_GROUND:
		keys = SideClips.come_home(first.v[SidePose.X], keys)
	keys = SidePiggyback.straighten(own_id, weapon.adapt(own_id, keys), body)
	keys = SideGestures.make_low(own_id, keys, posture)
	_keys = SideKeys.new(keys, body, weapon, first, keeps_facing, _is_natural(own_id))
	_loop_frames = SideClips.get_loop_frames(own_id)
	_flight = null
	_clip_frame = 0.0
	fx.drop_ink()
	clip_id = id
	gait = Gait.NONE


## Walks, runs, skips or creeps from now on; `travel` drives the feet.
func go(kind: Gait) -> void:
	if gait == kind:
		return
	if is_sword_out():
		_start_putting_away(_get_start())
	if gait == Gait.NONE:
		_phase = 0.1
		_effort = 0.0
	_is_guarded = gait == Gait.NONE and clip_id == weapon.get_clip(&"act.block", body)
	_gait_from = _get_start()
	_gait_time = 0.0
	gait = kind
	clip_id = &""


## Put somewhere else or turned round, without wind from it.
func forget_travel(new_travel: float) -> void:
	travel = new_travel
	_seen_travel = new_travel
	_forget_wind()
	trail.clear()
	afterimages.clear()
	fx.clear()


func _forget_wind() -> void:
	strands.forget_travel()
	_belly.forget_travel()
	_flame.forget_travel()


## Turned to us or away from us.
func is_facing() -> bool:
	return absf(_pose.v[SidePose.AIM]) > 45.0


## How far it is turned by itself, wherever it is seen from.
func get_own_aim() -> float:
	return _pose.v[SidePose.AIM]


func is_turned_away() -> bool:
	return _get_seen_aim(_pose.v[SidePose.AIM]) < -45.0


func is_sword_out() -> bool:
	return weapon.is_worn and _pose.v[SidePose.SHEATHED] <= 0.0 or (_put_away != null and _put_away_frame < _put_away.total_frames - 1.0)


## Still inside a clip that ends; loops and rests are not.
func is_acting() -> bool:
	return gait != Gait.NONE or not (_loop_frames > 0.0 or _clip_frame >= _keys.total_frames)


func has_ended() -> bool:
	return gait == Gait.NONE and _loop_frames <= 0.0 and _clip_frame >= _keys.total_frames


## Frames of the present clip that are over, and those still to come.
func get_frames() -> Vector2:
	return Vector2(_clip_frame, maxf(_keys.total_frames - _clip_frame, 0.0))


## Seconds between two footfalls at the last step's speed, which is slow
## while setting off; 0 when no foot falls.
func get_step_sec() -> float:
	if gait == Gait.NONE or _speed <= 1.0:
		return 0.0
	return minf(get_stride() / 2.0 / _speed, LONGEST_STEP_SEC)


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
	if ticks > 0 and _is_skipping():
		_tick(travel - _seen_travel, ticks)
		return
	for index: int in ticks:
		_tick((travel - _seen_travel) / (ticks - index))


# Springs that go by the step, and ink that follows the brush, need them all.
func _is_skipping() -> bool:
	return is_hurried and seat == null and climb == null and not fx.is_busy()


# `count` steps in one, more than one only when skipping.
func _tick(moved: float, count: int = 1) -> void:
	var delta := STEP_SEC * count
	_seen_travel += moved
	_speed = absf(moved) / delta
	var free := PackedFloat32Array([1.0, 1.0])
	if gait == Gait.NONE:
		_pose = _next_clip_pose(free, delta)
	else:
		_pose = _next_gait_pose(moved, delta)
		free = PackedFloat32Array([0.0, 0.0])
	var shown := _pose.copy()
	if _put_away != null:
		_lay_putting_away(shown, delta)
	elif gait == Gait.NONE:
		_arms.step(shown, free, delta)
	else:
		_arms.reset()
	if shown.v[SidePose.SHAKE] > 0.0:
		SideArms.shiver(shown, _steps * STEP_SEC * CLIP_FPS)
	if climb != null:
		# What it holds on to does not turn with it.
		shown.v[SidePose.AIM] = 0.0
		shown.v[SidePose.YAW] = 0.0
	bandaged = maxf(bandaged, shown.v[SidePose.WRAP])
	shown.v[SidePose.WRAP] = bandaged
	_folded = move_toward(_folded, float(_is_folding(shown)), delta / LOWER_FADE_SEC)
	_turn_in_view(shown)
	_going = move_toward(_going, float(gait != Gait.NONE), delta / GAIT_FADE_SEC)
	weapon.turn(shown, smoothstep(0.0, 1.0, _going))
	if carried != null:
		if _unsolved != null and carried.is_about_to_fall(shown, clip_id):
			# It remembers how it was held.
			_solve()
		carried.lay(shown, clip_id, gait == Gait.NONE and is_acting(), delta)
		if count == 1:
			carried.swing(frame, _seen_travel, delta)
	shown.v[SidePose.X] *= reach * body.way_scale
	shown.v[SidePose.Y] *= body.way_scale
	_close_in(shown)
	if climb != null:
		climb.lay(shown, body, clip_id, _clip_frame, STEP_SEC)
		if climb.is_over():
			climb = null
	if seat != null:
		seat.lay(shown, body, STEP_SEC)
	_shown_reach = reach
	_shown_approach = approach
	if count > 1:
		_unsolved = shown
		strands.clock += delta
		_steps += count
		_play_fx(delta)
		return
	var before := frame
	frame = SideFrame.new(shown, body, carried)
	_follow_throw(before)
	_scabbard.step(frame, STEP_SEC)
	if body.has_belly:
		_belly.step(frame, _seen_travel, STEP_SEC)
	if SideShaft.has_light(shown.v):
		_flame.step(frame, _seen_travel, fx.get_power(), STEP_SEC)
	strands.step(frame, _seen_travel, STEP_SEC)
	_steps += 1
	_leave_traces()
	_play_fx(delta)


func _solve() -> void:
	if _unsolved != null:
		var pose := _unsolved
		_unsolved = null
		frame = SideFrame.new(pose, body, carried)


# Seen from elsewhere from one moment to the next: hair and cloth hang there
# as if they always had been.
func _settle_in_view() -> void:
	const SETTLE_STEPS: int = 60
	if is_hurried:
		strands.clock += SETTLE_STEPS * STEP_SEC
		_tick(0.0)
		return
	var shown := _pose.copy()
	_turn_in_view(shown)
	weapon.turn(shown, smoothstep(0.0, 1.0, _going))
	var seen := SideFrame.new(shown, body)
	strands.forget_travel()
	for _step: int in SETTLE_STEPS:
		strands.step(seen, _seen_travel, STEP_SEC)
	trail.clear()
	afterimages.clear()
	if not is_frozen:
		_tick(0.0)


# Who turns to us or away does so wherever the camera stands: seen from before
# already, there is nothing left to turn.
func _get_seen_aim(own: float) -> float:
	return own + view_aim * (1.0 - minf(absf(own) / 90.0, 1.0))


## How steeply one who lies or folds up near the ground has to be looked down
## on, in degrees, where that is seen end on: level with the ground nothing of
## it could be told but a head or two soles. 0: from the side, or not down.
func get_low_pitch() -> float:
	const LYING := Vector2(0.4, 0.5)
	const FOLDED := Vector2(0.8, 0.88)
	const LYING_DEG: float = 27.0
	# Over a big belly one has to look to see a face.
	const BELLY_DEG: float = 10.0
	const FOLDED_DEG: float = 28.0
	# With the back over the head.
	const BOWED_DEG: float = 16.0
	const BOWED := Vector2(40.0, 72.0)
	var end_on := absf(frame.sine)
	return maxf(get_lying() * smoothstep(LYING.x, LYING.y, end_on) * (LYING_DEG + BELLY_DEG * float(body.has_belly)), smoothstep(0.0, 1.0, _folded) * smoothstep(FOLDED.x, FOLDED.y, end_on) * (FOLDED_DEG + BOWED_DEG * smoothstep(BOWED.x, BOWED.y, frame.pose.v[SidePose.SP])))


## How flat it lies: 0..1.
func get_lying() -> float:
	# Bowed over its own knees it is not stretched out.
	var is_bowed := frame.pose.v[SidePose.SP] > 0.0
	return _get_lying(frame.pose) * (1.0 - smoothstep(0.0, 1.0, _folded) * float(is_bowed))


# On its back or its face.
static func _get_lying(shown: SidePose) -> float:
	const FALLEN := Vector2(20.0, 65.0)
	const STRETCHED := Vector2(60.0, 80.0)
	return maxf(smoothstep(FALLEN.x, FALLEN.y, absf(SideRig.wrap(shown.v[SidePose.ROT]))), smoothstep(STRETCHED.x, STRETCHED.y, absf(shown.v[SidePose.SP])))


# From the moment the hip is low, so that nothing changes while it stands.
func _is_folding(shown: SidePose) -> bool:
	const LOW: float = 36.0
	return gait == Gait.NONE and _keys.folds_up and shown.v[SidePose.HY] < LOW


func _turn_in_view(shown: SidePose) -> void:
	var v := shown.v
	if _keys != null and _keys.is_turn_to_us and (view_aim != 0.0 or v[SidePose.AIM] != 0.0):
		v[SidePose.AIM] += v[SidePose.YAW] * (1.0 - minf(absf(v[SidePose.AIM]) / 90.0, 1.0))
		v[SidePose.YAW] = 0.0
	v[SidePose.AIM] = _get_seen_aim(v[SidePose.AIM])
	# Who falls towards us or away stays where they stood.
	v[SidePose.X] *= 1.0 - _get_lying(shown) * absf(sin(deg_to_rad(v[SidePose.AIM])))


# A low leap to the target and, after the blows, back.
func _close_in(shown: SidePose) -> void:
	var share := shown.v[SidePose.CLOSE]
	shown.v[SidePose.X] += approach * share
	shown.v[SidePose.Y] += _get_leap(share, approach)


static func _get_leap(share: float, way: float) -> float:
	const HEIGHT: float = 6.0
	const LONG_WAY: float = 30.0
	return HEIGHT * sin(PI * share) * minf(absf(way) / LONG_WAY, 1.0)


# From letting go until the clip takes hold again.
func _follow_throw(before: SideFrame) -> void:
	var throw := _keys.get_throw(_clip_frame) if gait == Gait.NONE else {}
	if throw.is_empty():
		_flight = null
		return
	if _flight == null:
		var caught := _keys.get_pose(throw["caught"], PackedFloat32Array([0.0, 0.0]))
		caught.v[SidePose.X] *= reach * body.way_scale
		_flight = SideFlight.new(before, SideFrame.new(caught, body), throw)
	_flight.step(frame, CLIP_FPS * STEP_SEC)


# What the clip set off on this step.
func _play_fx(delta: float) -> void:
	var frames := CLIP_FPS * delta
	if gait == Gait.NONE and _clip_frame < _keys.total_frames + frames:
		var cues := _keys.get_cues(_clip_frame - frames, _clip_frame)
		if not cues.is_empty():
			fx.start(cues, frame, _seen_travel, reach)
	if fx.is_busy():
		if trail.is_empty():
			_leave_traces()
		fx.step(trail, frames, _seen_travel)


func _next_clip_pose(free: PackedFloat32Array, delta: float) -> SidePose:
	_clip_frame += CLIP_FPS * delta
	if _loop_frames > 0.0 and _clip_frame > _keys.total_frames:
		_clip_frame -= _loop_frames
	var pose := _keys.get_pose(minf(_clip_frame, _keys.total_frames), free)
	var again := _keys.get_seam_share(_clip_frame, _loop_frames)
	if again > 0.0:
		pose = pose.blended(_keys.get_pose(_clip_frame - _loop_frames, free.duplicate()), again)
	return pose


func _next_gait_pose(moved: float, delta: float) -> SidePose:
	_gait_time += delta
	var pose: SidePose
	if absf(view_aim) > FACING_FROM_DEG and (gait == Gait.WALK or gait == Gait.RUN):
		pose = _next_facing_pose(moved)
	elif gait == Gait.WALK or gait == Gait.SNEAK:
		_phase += absf(moved) / (get_stride() * _get_seen_stride())
		pose = _manner.make_walk(_phase) if gait == Gait.WALK else _manner.make_sneak(_phase)
		weapon.mark(pose)
		if _is_guarded:
			weapon.carry_guarded(pose, body, _phase)
		else:
			weapon.carry(pose, body, _phase, false, 0.0 if gait == Gait.WALK else 1.0)
	elif gait == Gait.CARRY:
		_phase += absf(moved) / (get_stride() * _get_seen_stride())
		pose = _manner.make_carry(_phase)
		SidePiggyback.clasp(pose, body)
		weapon.mark(pose)
	elif gait == Gait.LIMP or gait == Gait.CRAWL:
		_phase += absf(moved) / (get_stride() * _get_seen_stride())
		pose = _manner.make_limp(_phase) if gait == Gait.LIMP else _manner.make_crawl(_phase)
		weapon.mark(pose)
		weapon.carry(pose, body, _phase, false, 1.0)
	elif gait == Gait.SKIP:
		_phase += absf(moved) / (get_stride() * _get_seen_stride())
		pose = _manner.make_skip(_phase)
		weapon.mark(pose)
		weapon.carry(pose, body, _phase, true, 0.0)
	else:
		_effort = move_toward(_effort, effort_goal, EFFORT_PER_SEC * delta)
		_phase += absf(moved) / (get_stride() * _get_seen_stride())
		var low := 0.0
		if effort_goal > 0.5 and _gait_time < PUSH_OFF_SEC:
			low = pow(sin(PI * _gait_time / PUSH_OFF_SEC), 2.0)
		pose = _manner.make_run(_phase, _effort, low)
		weapon.mark(pose)
		weapon.carry(pose, body, _phase, true, low)
	pose.v[SidePose.SWING] = 0.0 if _is_guarded or gait in [Gait.SNEAK, Gait.LIMP, Gait.CRAWL, Gait.CARRY] else 1.0
	if _gait_time < GAIT_FADE_SEC:
		pose = _gait_from.blended(pose, smoothstep(0.0, GAIT_FADE_SEC, _gait_time))
	return pose


# Walks and runs have a drawing of their own from before and behind.
func _next_facing_pose(moved: float) -> SidePose:
	_phase += absf(moved) / get_stride()
	var is_run := gait == Gait.RUN
	var pose := _manner.make_run_facing(_phase, view_aim) if is_run else _manner.make_walk_facing(_phase, view_aim)
	# What the view adds is added to every pose alike.
	pose.v[SidePose.AIM] -= view_aim
	weapon.mark(pose)
	if _is_guarded and not is_run:
		weapon.carry_guarded(pose, body, _phase)
	else:
		weapon.carry(pose, body, _phase, is_run, 0.0)
	return pose


# Half turned to the camera a stride looks shorter, but the way is as long:
# the feet go faster, or they would slide.
func _get_seen_stride() -> float:
	return cos(deg_to_rad(view_aim)) if absf(view_aim) < FACING_FROM_DEG else 1.0


## How far one whole turn of the feet carries it, in rig units.
func get_stride() -> float:
	match gait:
		Gait.WALK:
			return _manner.walk_stride * body.leg_scale * (weapon.guarded_step if _is_guarded else 1.0)
		Gait.LIMP:
			return _manner.walk_stride * SideGait.LIMP_SHARE * body.leg_scale
		Gait.CARRY:
			return _manner.walk_stride * SideGait.CARRY_SHARE * body.leg_scale
		Gait.CRAWL:
			return SideGait.CRAWL_STRIDE * body.leg_scale
		Gait.SNEAK:
			return _manner.walk_stride * SideGait.SNEAK_SHARE * body.leg_scale
		Gait.SKIP:
			return _manner.get_skip_stride() * body.leg_scale
	return _manner.get_run_stride(_effort) * body.leg_scale


# Blades whirl round the shoulder on purpose; nothing else does on a body
# whose arms were drawn with real shoulders.
func _is_natural(own_id: StringName) -> bool:
	return SideClips.is_natural(own_id) or (body.has_natural_arms and not SideClips.is_whirling(own_id))


func _start_putting_away(first: SidePose) -> void:
	if _put_away != null:
		return
	_put_away = SideKeys.new(SideClips.get_keys(&"clip.sheathe"), body, weapon, first)
	_put_away_frame = 0.0


# The arms sheathe the sword while the body goes on, then ease into what the
# arms of the move do.
func _lay_putting_away(shown: SidePose, delta: float) -> void:
	const EASE_FRAMES: float = 10.0
	_put_away_frame += CLIP_FPS * delta
	var arms := _put_away.get_pose(minf(_put_away_frame, _put_away.total_frames), PackedFloat32Array([0, 0]))
	var weight := 1.0 - smoothstep(0.0, EASE_FRAMES, _put_away_frame - _put_away.total_frames)
	for field: int in ARM_FIELDS:
		shown.v[field] = lerpf(shown.v[field], arms.v[field], weight)
	# The body has moved on from where the clip has it, and the scabbard too.
	SideSword.hold_scabbard(shown, body, weight * smoothstep(0.0, _put_away.get_start(1), _put_away_frame))
	shown.v[SidePose.SHEATHED] = arms.v[SidePose.SHEATHED]
	shown.v[SidePose.PULL] = arms.v[SidePose.PULL]
	if weight <= 0.0:
		_put_away = null
		_arms.reset()


# Where the next move starts: here, whatever its own reach is.
func _get_start() -> SidePose:
	var start := _settled(_pose)
	start.v[SidePose.X] = start.v[SidePose.X] * _shown_reach / reach + start.v[SidePose.CLOSE] * _shown_approach / (reach * body.way_scale)
	start.v[SidePose.Y] += _get_leap(start.v[SidePose.CLOSE], _shown_approach) / body.way_scale
	start.v[SidePose.CLOSE] = 0.0
	if start.v[SidePose.PLANT] > 0.0:
		# From where the shaft had the arms, not from where the clip did.
		_arms.reset()
		for field: int in [SidePose.U, SidePose.U_B, SidePose.L, SidePose.L_B]:
			start.v[field] = frame.pose.v[field]
	for side: int in 2:
		_arms.drop_turns(side, start.v[SidePose.U + side])
	return start


# Whole turns left over from spins and flips are dropped, so the next move
# does not undo them.
static func _settled(pose: SidePose) -> SidePose:
	var out := pose.copy()
	for field: int in [SidePose.ROT, SidePose.YAW]:
		out.v[field] = SideRig.wrap(out.v[field])
	out.v[SidePose.SA] = fposmod(out.v[SidePose.SA] + 90.0, 360.0) - 90.0
	for side: int in 2:
		var turns := out.v[SidePose.U + side] - SideRig.wrap(out.v[SidePose.U + side])
		out.v[SidePose.U + side] -= turns
		out.v[SidePose.L + side] -= turns
	return out


func _leave_traces() -> void:
	const AFTER_BLOW_STEPS: int = 5
	const FAR_TRAIL_DROP: float = 11.0
	var v := frame.pose.v
	var point := TrailPoint.new()
	point.tip = frame.at[SideShaft.get_head(v)]
	point.middle = frame.at[SideRig.MID]
	var is_out := (v[SidePose.SHEATHED] <= 0.0 or v[SidePose.HOLD] > 0.0) and v[SidePose.PULL] < (1.0 if v[SidePose.AWAY] < 0.0 else 0.5) and v[SidePose.QUIET] <= 0.0
	_blow_step = _steps if v[SidePose.GHOST] > 0.0 else _blow_step
	point.is_cutting = is_out and _steps - _blow_step <= AFTER_BLOW_STEPS
	point.is_far = point.is_cutting and v[SidePose.AWAY] < -1.0
	if point.is_far:
		# End on, a blade would leave a line: the crescent hangs below its way.
		point.middle.y -= sin(deg_to_rad(v[SidePose.AWAY])) * FAR_TRAIL_DROP
		if not trail.is_empty():
			trail[-1].is_cutting = true
	if point.is_cutting:
		if trail.is_empty() or not trail[-1].is_cutting:
			swing.clear()
			swing_number += 1
		if swing.size() < SWING_STEPS:
			swing.append(point)
	trail.append(point)
	if trail.size() > TRAIL_STEPS:
		trail.pop_front()
	if _steps % AFTERIMAGE_STEPS != 0:
		return
	if v[SidePose.GHOST] >= 1.0:
		var image := Afterimage.new()
		image.frame = frame
		image.points = strands.points.duplicate(true)
		image.travel = _seen_travel
		afterimages.append(image)
	elif not afterimages.is_empty():
		afterimages.pop_front()
	if afterimages.size() > AFTERIMAGES:
		afterimages.pop_front()
