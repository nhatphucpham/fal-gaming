class_name SidePuppet
extends StagePuppet
## The side-view rig as a stage character: SideMoves clips for the script's
## actions, feet driven by the way it really goes, and rest poses in
## between. It repaints on the stage's shared steps, half as often while it
## only breathes, and moves on screen only when it repaints, so feet do not
## slide on the ground.

## Stage units to a rig unit: the rig is 100 tall, stage figures 60.
const UNIT: float = 0.6
const HEAD_Y: float = -52.0
const DOWN_LOW: float = 42.0
const SITTING_LOW: float = 23.0
## By posture.
const LOW: Dictionary[SideMotion.Posture, float] = {
	SideMotion.Posture.KNEELING: 14.0, SideMotion.Posture.SEATED: 13.0, SideMotion.Posture.AT_TABLE: 12.0, SideMotion.Posture.ON_KNEES: 14.5, SideMotion.Posture.PERCHED: 5.0, SideMotion.Posture.LYING: DOWN_LOW,
}
## Where the crown of the reference's head is, in rig units.
const CROWN_Y: float = -97.0
## Repaints on one of this many shared steps while calm, but in a film on all.
const CALM_STEPS: int = 2
## How far on a back one is when the bearer's arm closes round the thigh.
const CLASPED_FROM: float = 0.9
## Lying on the ground, and sitting on the heels.
const DOWN_CLIPS: Array[StringName] = [&"clip.fall", &"clip.faint", &"clip.faint_lying", &"clip.die", &"clip.knocked_back", &"clip.cut_rope", &"clip.dragged", &"clip.root_dragged"]
const LOW_CLIPS: Array[StringName] = [&"clip.huddle", &"clip.collapse", &"clip.wail", &"clip.bandage"]
## Stretched out, though it can still do something.
const PRONE_CLIPS: Array[StringName] = [&"clip.lifted"]
const GAITS: Dictionary[StringName, SideMotion.Gait] = {&"gait.sneak": SideMotion.Gait.SNEAK, &"gait.limp": SideMotion.Gait.LIMP, &"gait.crawl": SideMotion.Gait.CRAWL}
const BEARING: StringName = &"clip.carry"
const GET_UP: StringName = &"clip.get_up"

var figure: SideFigure

var _redraws: StageRedraws
var _clock: Callable
var _step: int = -1
var _x: float = 0.0
var _painted_x: float = 0.0
## The loop it returns to when a clip ends.
var _rest_id: StringName = &"clip.stand"
## In a fight, where that loop is the weapon's guard; and whether the script
## asked for the guard, which then outlasts the fight.
var _is_fighting: bool = false
var _has_guard: bool = false
## What it does once it gets where it is going.
var _pending := SideMoves.Move.new()
var _has_target: bool = false
var _reach: float = 1.0
var _approach: float = 0.0
var _is_dirty: bool = true
var _carried: SideCarried
## Whose back it is on, and that one's arm round its thigh; null for nobody.
var _under: SidePuppet
var _clasp: SideClasp
## Has somebody on its back.
var is_bearing: bool = false
## On the knees or a bench until something makes the figure stand.
var _posture := SideMotion.Posture.STANDING
## What the script had it climb last, and stage units to the right that a
## climb has carried it and its actor does not know of yet.
var _climbed: ScreenplayCue
var _own_way: float = 0.0
## Short bodies: their share of the reference's height.
var _tallness: float = 1.0


func _init(actor: ScreenplayActor, clock: Callable, own_scale: float) -> void:
	_clock = clock
	_redraws = StageRedraws.new(clock)
	figure = SideFigure.new(SideCasting.make_look(actor))
	body_scale = own_scale * figure.motion.body.figure_scale
	add_child(figure)
	var stature := figure.motion.body.stature
	_tallness = stature if stature < 1.0 else minf(1.0, figure.motion.frame.at[SideRig.CROWN].y / CROWN_Y)


func perform(cue: ScreenplayCue, distance: float) -> void:
	_pending.clip_id = &""
	_has_target = distance >= 0.0
	if cue.id == &"act.fall" or cue.id == &"act.die":
		set_stone(false)
	elif _is_helpless() and cue.id != &"act.rise":
		return
	if cue.id == &"act.skill":
		_stand()
		_play(&"clip.gather")
		return
	if not SideMoves.has_move(cue.id):
		return
	if cue.becomes != null:
		# That is shown by the horse and its rider in one.
		return
	if cue.climbed_id != &"":
		_climbed = cue
	var move := SideMoves.find(cue.id, figure.motion.weapon, figure.motion.body)
	if cue.id == &"act.rise" and _posture != SideMotion.Posture.STANDING:
		move.clip_id = SideGestures.get_way_up(_posture)
	elif cue.id == &"act.rise" and _rest_id == &"clip.drink":
		move.clip_id = GET_UP
	else:
		if cue.seat_way != 0.0:
			_sit_at(cue, move)
		move.clip_id = SideGestures.get_instead(move.clip_id, _posture)
	_posture = SideGestures.get_posture(move.clip_id, _posture)
	_rest_id = _get_rest(move.clip_id)
	_has_guard = _rest_id == _get_guard() and (move.clip_id == _rest_id or SideMoves.GUARDED.has(move.clip_id))
	_reach = SideMoves.get_reach(move.clip_id, distance / (UNIT * body_scale))
	_approach = SideMoves.get_approach(move.clip_id, distance / (UNIT * body_scale), figure.motion.body)
	if _is_going() and not DOWN_CLIPS.has(move.clip_id):
		_pending = move
	else:
		_play(move.clip_id)


# At a table one sits on a stool, whatever the action would bring along.
func _sit_at(cue: ScreenplayCue, move: SideMoves.Move) -> void:
	if is_nan(cue.table_x):
		return
	if cue.id == &"act.sit":
		move.clip_id = &"clip.sit_table"
	elif cue.id == &"act.drink":
		_posture = SideMotion.Posture.AT_TABLE


## Goes on with the motion of a rider who has got down.
func take_motion(motion: SideMotion) -> void:
	motion.seat = null
	motion.climb = null
	figure.motion = motion
	motion.forget_travel(motion.travel)
	_is_dirty = true


func set_bearing(is_on: bool) -> void:
	is_bearing = is_on
	_rest_id = BEARING if is_on else &"clip.stand"


func ride(bearer: StagePuppet, share: float) -> void:
	var motion := figure.motion
	var under := bearer as SidePuppet
	_under = under if share > 0.0 else null
	if _under == null:
		motion.seat = null
		if _clasp != null:
			_clasp.queue_free()
			_clasp = null
		return
	if motion.seat == null:
		_stand()
		_play(_rest_id)
		motion.seat = SideSeat.new()
		motion.seat.is_turning = true
	motion.seat.share = share
	SidePiggyback.lay(motion, under.figure.motion, under.body_scale / body_scale)
	if _clasp == null:
		_clasp = SideClasp.new()
		add_child(_clasp)
	_clasp.visible = share > CLASPED_FROM


func answer(action_id: StringName) -> void:
	var clip_id: StringName = SideDeedClips.PARTNERS.get(SideMoves.CLIPS.get(action_id, &""), &"")
	if clip_id == &"" or _is_helpless() or _is_going():
		return
	if SideMoves.LASTING.has(clip_id) and _posture == SideMotion.Posture.STANDING:
		_rest_id = clip_id
	_play(clip_id)


func part() -> void:
	if not SideDeedClips.JOINED.has(_rest_id):
		return
	_stand()
	if not _is_going():
		_play(_rest_id)


func meet_at(place: Vector2) -> void:
	figure.motion.meeting = place / (UNIT * body_scale * figure.motion.body.leg_scale)


func set_hurried(is_on: bool) -> void:
	figure.motion.is_hurried = is_on


func get_far(cue: ScreenplayCue) -> float:
	if not SideMoves.has_move(cue.id):
		return 0.0
	var clip_id := SideMoves.find(cue.id, figure.motion.weapon, figure.motion.body).clip_id
	return SideMoves.FAR.get(clip_id, 0.0) * (_reach if SideMoves.LUNGES.has(clip_id) else 1.0) * UNIT * body_scale


func start_moving(cue: ScreenplayCue) -> void:
	if figure.motion.is_frozen:
		return
	_stand()
	_reach = 1.0
	figure.motion.reach = 1.0
	if cue.is_skipping:
		figure.motion.go(SideMotion.Gait.SKIP)
	elif is_bearing:
		figure.motion.go(SideMotion.Gait.CARRY)
	elif GAITS.has(cue.gait_id):
		figure.motion.go(GAITS[cue.gait_id])
		if cue.gait_id == &"gait.crawl":
			_posture = SideMotion.Posture.ON_KNEES
			_rest_id = SideGestures.get_rest(_posture)
	else:
		figure.motion.go(SideMotion.Gait.RUN if cue.is_running else SideMotion.Gait.WALK)
	figure.motion.effort_goal = 1.0 if cue.is_sprinting else 0.0


func stop_moving() -> void:
	if _is_going():
		_play(_pending.clip_id if _pending.clip_id != &"" else _rest_id)
		_pending = SideMoves.Move.new()


func ease_move(part: float, seconds: float) -> float:
	return ease_ramps(part, seconds)


func take_way() -> float:
	var way := _own_way
	_own_way = 0.0
	return way


func arrive(x: float) -> void:
	_x = x
	_own_way = 0.0
	figure.motion.climb = null
	_show_pit()
	figure.motion.forget_travel(figure.motion.travel)
	_is_dirty = true


func set_fighting(is_on: bool) -> void:
	if is_on == _is_fighting:
		return
	_is_fighting = is_on
	var is_resting := _posture == SideMotion.Posture.STANDING and not _is_helpless() and not _is_going() and not figure.motion.is_acting()
	if is_on and _rest_id == &"clip.stand":
		_rest_id = _get_guard()
	elif not is_on and _rest_id == _get_guard() and not _has_guard:
		_rest_id = &"clip.stand"
	else:
		return
	if is_resting:
		_play(_rest_id)


func settle() -> void:
	if not _is_helpless():
		_play(_rest_id)


func release() -> void:
	if not _is_helpless():
		_play(&"clip.release")


## Null for nothing.
func carry(carried: SideCarried) -> void:
	_carried = carried
	figure.carry(carried)
	_is_dirty = true


func take_seat(seat: SidePlace) -> void:
	figure.take_seat(seat)
	_is_dirty = true


func is_at_table() -> bool:
	return _posture == SideMotion.Posture.AT_TABLE and figure.seat != null and figure.seat.has_table


func get_share_at_table() -> float:
	return figure.seat.get_lift_share(figure.motion.frame.pose.v) if figure.seat != null and figure.seat.has_table else 0.0


func touch() -> void:
	_is_dirty = true


func is_turned_away() -> bool:
	return figure.motion.is_turned_away()


func get_turn() -> Turn:
	match figure.motion.clip_id:
		&"clip.turn_us":
			return Turn.TO_US
		&"clip.turn_back":
			return Turn.AWAY
		&"clip.turn_side":
			return Turn.ASIDE
	if not figure.motion.is_facing():
		return Turn.ASIDE
	return Turn.TO_US if figure.motion.get_own_aim() > 0.0 else Turn.AWAY


func get_carried_place() -> Transform2D:
	var frame := figure.motion.frame
	if not figure.is_seen_from_above():
		return figure.transform * _carried.get_place(frame, frame.project)
	return figure.transform * _carried.get_place(frame, func(point: Vector2, z: float = 0.0) -> Vector2: return figure.see_aside(point, z))


func get_carried_end() -> Vector2:
	if _carried == null:
		return super()
	var size := _carried.row.size
	return get_carried_place() * Vector2(size.x / 2.0, -size.y / 2.0)


## Ignored on the way somewhere, like the board's figure does.
func take_hit() -> void:
	if not _is_helpless() and not _is_going():
		_stand()
		_play(&"clip.hit")


func take_blocked_hit() -> void:
	if _is_helpless() or _is_going() or (is_acting() and SideMoves.GUARDED.has(figure.motion.clip_id)):
		return
	_play(&"clip.stagger")


func is_calm() -> bool:
	return not figure.motion.is_acting() and not _is_helpless() and _rest_id == &"clip.stand"


func is_acting() -> bool:
	return figure.motion.is_acting()


func is_down() -> bool:
	return DOWN_CLIPS.has(figure.motion.clip_id)


func get_step_sec() -> float:
	return figure.motion.get_step_sec()


func set_mood(mood_id: StringName) -> void:
	figure.face.mood_id = mood_id
	_is_dirty = true


func set_mouth(level: int) -> void:
	if figure.face.mouth != level:
		figure.face.mouth = level
		_is_dirty = true


func set_speaking(is_speaking: bool) -> void:
	figure.face.is_speaking = is_speaking
	_is_dirty = true


func set_crying(is_crying: bool) -> void:
	figure.face.is_crying = is_crying


func set_stone(is_stone: bool) -> void:
	figure.motion.is_frozen = is_stone
	turn_to_stone(figure, is_stone)


func set_gone(part: float) -> void:
	dissolve(figure, part)


func set_flush(part: float) -> void:
	if figure.face.flush != part:
		figure.face.flush = part
		_is_dirty = true


func set_dread(part: float) -> void:
	if figure.face.dread != part:
		figure.face.dread = part
		_is_dirty = true


func set_eyes(eyes_id: StringName) -> void:
	figure.face.eyes_id = eyes_id
	_is_dirty = true


func set_marks(marks: Array[SideMark]) -> void:
	# All it has, those of its look too: a growth may drop off.
	figure.look.marks = []
	figure.face.marks = marks
	_is_dirty = true


func get_lump_place(mark: SideMark) -> Vector2:
	const EYES := Vector3(4.4, -10.8, 0.0)
	var frame := figure.motion.frame
	var view := SideHead.View.QUARTER if frame.is_quarter else SideHead.View.SIDE
	if frame.view != SideFrame.View.SIDE:
		view = SideHead.View.FRONT if frame.view == SideFrame.View.FRONT else SideHead.View.BACK
	var spots := SideSpots.on_head(view)
	var off: Vector2 = spots.see.call(mark.get_lump_at(figure.scale.x < 0.0)) - spots.see.call(EYES)
	return get_eyes() + figure.transform.basis_xform(off)


func get_frontness() -> float:
	var frame := figure.motion.frame
	return frame.sine if frame.is_flat else 0.0


func get_tones() -> PackedColorArray:
	var colors := figure.look.palette.colors
	return PackedColorArray([colors[SidePalette.SKIN], colors[SidePalette.SKIN_DARK], colors[SidePalette.HAIR], colors[SidePalette.IRIS]])


func get_crown() -> Vector2:
	return _get_place(SideRig.CROWN)


func get_eyes() -> Vector2:
	# Of the way from the neck to the crown joint, which is inside the head.
	const EYES_UP: float = 0.96
	const EYES_AHEAD: float = 4.4
	var frame := figure.motion.frame
	if figure.is_seen_from_above():
		return figure.transform * figure.see(frame.local[SideRig.NECK].lerp(frame.local[SideRig.CROWN], EYES_UP) + Vector2(EYES_AHEAD, 0.0))
	var ahead := EYES_AHEAD * maxf(0.0, frame.cosine) if frame.is_flat else EYES_AHEAD * frame.face
	return figure.transform * (frame.at[SideRig.NECK].lerp(frame.at[SideRig.CROWN], EYES_UP) + Vector2(ahead, 0.0))


## Who lies has the head most of a body away from where they stood.
func get_head_x() -> float:
	return get_eyes().x * facing if is_down() or PRONE_CLIPS.has(figure.motion.clip_id) or _posture == SideMotion.Posture.LYING else 0.0


func get_head_size() -> float:
	const GROWN: float = 11.6
	return -figure.motion.body.crown.y / GROWN * body_scale


func _lay_taper(part: float) -> void:
	set_figure_taper(figure, part, 100.0)


func _turn_in_view() -> void:
	figure.motion.view_aim = view_aim
	figure.pitch = pitch
	_paint()
	_stay_where_painted()


# Until it is painted again. Seen from before or behind, going on is not
# going aside.
func _stay_where_painted() -> void:
	figure.position.x = _painted_x - _x - _own_way if absf(view_aim) < SideMotion.FACING_FROM_DEG else 0.0


func get_coat_color() -> Color:
	return figure.look.palette.colors[SidePalette.COAT]


func get_head_span() -> Vector2:
	var frame := figure.motion.frame
	var crown := figure.see(frame.local[SideRig.CROWN]).y if figure.is_seen_from_above() else frame.at[SideRig.CROWN].y
	var neck := figure.see(frame.local[SideRig.NECK]).y if figure.is_seen_from_above() else frame.at[SideRig.NECK].y
	return Vector2(neck, neck - crown) * UNIT * body_scale


func get_head_y() -> float:
	var low := 0.0
	if is_down() or PRONE_CLIPS.has(figure.motion.clip_id):
		# Until the rope is through it still hangs upright.
		low = DOWN_LOW * (1.0 - smoothstep(10.0, 45.0, figure.motion.frame.pose.v[SidePose.HY]) if SideOrdealClips.RISEN.has(figure.motion.clip_id) else 1.0)
	elif figure.motion.gait == SideMotion.Gait.CRAWL:
		low = SITTING_LOW
	elif LOW.has(_posture):
		low = LOW[_posture]
	elif LOW_CLIPS.has(figure.motion.clip_id):
		low = SITTING_LOW
	return (HEAD_Y * _tallness + low * figure.motion.body.stature) * body_scale + _get_rise()


func get_chest_y() -> float:
	var body := figure.motion.body
	return -body.chest_height * UNIT * _tallness / body.stature * body_scale + _get_rise()


# How far up it has climbed or hangs; up is negative.
func _get_rise() -> float:
	if SideOrdealClips.RISEN.has(figure.motion.clip_id):
		return -figure.motion.frame.pose.v[SidePose.Y] * UNIT * body_scale
	var seat := figure.motion.seat
	if seat != null:
		return (seat.hips.y + SidePiggyback.STANDING_HIPS * figure.motion.body.leg_scale) * seat.share * UNIT * body_scale
	var climb := figure.motion.climb
	return -climb.place.y * UNIT * body_scale if climb != null else 0.0


func get_launch() -> Vector2:
	var frame := figure.motion.frame
	return _get_place(SideShaft.get_head(frame.pose.v) if SideShaft.has_light(frame.pose.v) else SideRig.HA_B)


# Where a joint is on the stage. From above, a height on the stage is seen
# shorter: this is the one that is seen where the joint is.
func _get_place(joint: int) -> Vector2:
	var frame := figure.motion.frame
	if not figure.is_seen_from_above():
		return figure.transform * frame.at[joint]
	var seen := figure.transform * figure.see(frame.local[joint])
	return Vector2(seen.x, seen.y / cos(deg_to_rad(figure.pitch)))


func get_palm() -> Vector2:
	return _get_place(SideRig.HA_B)


func get_swing() -> BladeSwing:
	return BladeSwing.of(figure.motion, figure.transform)


func advance(delta: float, x: float) -> void:
	var motion := figure.motion
	motion.travel += (x - _x) * facing / (UNIT * body_scale)
	_x = x
	var climb := motion.climb
	var before := climb.place.x if climb != null else 0.0
	motion.step(delta if _is_going() else delta * move_speed)
	_own_way = (climb.place.x - before) * facing * UNIT * body_scale if climb != null else 0.0
	if motion.has_ended() and not SideGestures.RESTS.has(motion.clip_id):
		_play(_rest_id)
	if motion.is_hurried:
		# Nobody looks: only where it is painted goes along.
		_lay_figure()
		_is_dirty = true
	else:
		_refresh_when_due()
	if motion.is_frozen:
		_painted_x = x + _own_way
	_stay_where_painted()


func _play(clip_id: StringName) -> void:
	var motion := figure.motion
	if clip_id == &"clip.stand" and motion.is_facing():
		clip_id = &"clip.stand_facing"
	motion.reach = _reach if SideMoves.LUNGES.has(clip_id) else 1.0
	motion.approach = _approach if SideMoves.APPROACHES.has(clip_id) else 0.0
	_climb(clip_id)
	# It goes down on its knee by itself.
	var posture := SideMotion.Posture.STANDING if clip_id == &"clip.wounded" else _posture
	motion.play(clip_id, SideMoves.keeps_facing(clip_id, motion.get_own_aim(), _has_target), posture)
	_is_dirty = true


# Begins a climb with the clip that does, and comes down for one that does
# not belong up there.
func _climb(clip_id: StringName) -> void:
	var motion := figure.motion
	if SideClimbClips.WAYS.has(clip_id):
		if clip_id != &"clip.climb_off":
			motion.climb = StageClimbs.make_way(_climbed, _x, facing, UNIT * body_scale)
	elif motion.climb != null and _posture != SideMotion.Posture.PERCHED:
		motion.climb.let_go()


# In a cellar's mouth it is seen down to the near rim.
func _show_pit() -> void:
	const FRAME: float = 30.0
	var climb := figure.motion.climb
	if climb != null and _climbed.climbed_id != &"" and PropCatalog.get_row(_climbed.climbed_id).climb_id == StageClimbs.DOWN:
		var middle := climb.middle - climb.place.x
		# From above, the figure's own height comes on top.
		var rim := figure.see(Vector2(middle, climb.place.y - climb.height)).y if figure.is_seen_from_above() else -climb.height
		# Deep down nothing of it is before the frame either.
		var deep := clampf(remap(climb.place.y, -16.0, -30.0, 0.0, FRAME), 0.0, FRAME)
		show_pit(figure, Vector4(middle - climb.half - deep, middle + climb.half + deep, rim, 6.0))
	elif figure.material != null:
		show_pit(figure, Vector4.ZERO)


func _stand() -> void:
	_posture = SideMotion.Posture.STANDING
	_rest_id = BEARING if is_bearing else (_get_guard() if _is_fighting else &"clip.stand")
	_has_guard = false


# What it goes back to after `clip_id`: a guard, a book, a kneel and a
# seat last.
func _get_rest(clip_id: StringName) -> StringName:
	if _posture != SideMotion.Posture.STANDING:
		# Not the way to the table again, only what is done there.
		var own_id := SideGestures.get_instead(clip_id, _posture)
		return own_id if SideMoves.LASTING_LOW.has(own_id) else SideGestures.get_rest(_posture)
	if SideMoves.GUARDED.has(clip_id):
		return _get_guard()
	if SideMoves.LASTING.has(clip_id):
		return clip_id
	if is_bearing:
		return BEARING
	return _get_guard() if _is_fighting or clip_id == _get_guard() else &"clip.stand"


func _get_guard() -> StringName:
	return figure.motion.weapon.get_clip(&"act.block", figure.motion.body)


func _is_going() -> bool:
	return figure.motion.gait != SideMotion.Gait.NONE


# Fallen or turned to stone: nothing but rising, falling and thawing.
func _is_helpless() -> bool:
	return is_down() or figure.motion.is_frozen


func _is_weeping() -> bool:
	var feeling := int(figure.motion.frame.pose.v[SidePose.FEEL]) as SideFeeling.Kind
	return SideFeeling.WEEPING.has(feeling) or SideFeeling.WEEPING.has(SideFeeling.MOODS.get(figure.face.mood_id, SideFeeling.Kind.NONE))


func _refresh_when_due() -> void:
	if not _redraws.is_idle_due():
		return
	_step += 1
	var motion := figure.motion
	# Two on top of each other are painted on the same steps, or one shakes on
	# the other.
	var is_pair := is_bearing or _under != null
	var is_still := motion.is_frozen or (not is_pair and not motion.is_acting() and not motion.fx.is_busy() and IdleTicks.film_picture < 0 and _step % CALM_STEPS != 0)
	if is_still and not _is_dirty and not figure.face.is_flowing():
		return
	figure.face.is_blinking = _redraws.get_blink() == 1
	if figure.face.is_crying or motion.frame.pose.v[SidePose.LIPS] == SideChildFace.CRY or _is_weeping():
		figure.face.tear_phase = fposmod(_clock.call() * 0.8, 1.0)
	_paint()


func _paint() -> void:
	_is_dirty = false
	figure.face.time = _clock.call()
	if _carried != null:
		_carried.look.seconds = _clock.call()
	_lay_figure()
	_show_pit()
	figure.refresh()
	if _clasp != null and _under != null:
		_clasp.show_arm(_under.figure, _under._x - _x)


func _lay_figure() -> void:
	figure.scale = Vector2(get_shown_facing(), 1.0) * UNIT * body_scale
	figure.position.y = -figure.get_lift() * cos(deg_to_rad(pitch)) * UNIT * body_scale
	_painted_x = _x + _own_way
