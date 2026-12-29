class_name BeastCasting
extends RefCounted
## Who of a screenplay's cast is an animal or rides one, and what each
## action of a script is for them: a clip or a gait, how long it takes, when
## its blow lands, from how far and how far it carries them. Riders fight
## with their own weapon's moves (SideCasting) and their horse does the rest.
## [codeblock]
## if BeastCasting.fits(actor):
## 	figure = CreatureFigure.new(CreatureRig.make(BeastCasting.get_animal_id(actor)))
## [/codeblock]

const UNIT: float = SidePuppet.UNIT
## How much room a person takes ahead, in stage units.
const PERSON_AHEAD: float = 15.0
## Clip by action; the first of a list that the animal has.
const CLIPS: Dictionary[StringName, Array] = {
	&"act.attack": [CreatureMoves.SWIPE, CreatureMoves.CHARGE, CreatureMoves.REAR, CreatureMoves.POUNCE, CreatureMoves.FLAP],
	&"act.critical": [CreatureMoves.POUNCE, CreatureMoves.CHARGE, CreatureMoves.REAR, CreatureMoves.FLAP], &"act.pounce": [CreatureMoves.POUNCE],
	&"act.voice": [CreatureMoves.CALL], &"act.call": [CreatureMoves.CALL], &"act.rage": [CreatureMoves.CALL], &"act.skill": [CreatureMoves.CALL],
	&"act.graze": [CreatureMoves.GRAZE], &"act.eat": [CreatureMoves.GRAZE], &"act.lie": [CreatureMoves.LIE], &"act.sit": [CreatureMoves.SIT],
	&"act.rear": [CreatureMoves.REAR], &"act.flap": [CreatureMoves.FLAP], &"act.hit": [CreatureMoves.HIT], &"act.fall": [CreatureMoves.FALL], &"act.faint": [CreatureMoves.FALL], &"act.die": [CreatureMoves.FALL],
	&"act.rise": [CreatureMoves.STAND],
}
## Actions with a gait of their own; others walk, or run when they are fast.
const GAITS: Dictionary[StringName, StringName] = {&"act.trot": CreatureMoves.TROT, &"act.creep": CreatureMoves.CREEP, &"act.fly": CreatureMoves.FLY}
## Loops and low rests are shown this long before the next cue.
const SHOWN_SEC: Dictionary[StringName, float] = {CreatureMoves.STAND: 0.9, CreatureMoves.GRAZE: 3.0, CreatureMoves.LIE: 1.4, CreatureMoves.SIT: 1.0}
## Bare fists do not reach down from a horse: it strikes itself.
const _BLOWS: Array[StringName] = [&"act.attack", &"act.combo", &"act.critical"]
## Whoever falls from the saddle goes down with the horse.
const _TOGETHER: Array[StringName] = [&"act.fall", &"act.faint", &"act.die", &"act.rise"]
## A hen would need ages to walk on stage: a longer way it trots or runs.
const _LONGEST_WALK_SEC: float = 6.0
## From the middle of who is bitten to the mouth, in stage units: about half
## a person, or an animal's chest at this share of its length ahead.
const _BITE_GAP: float = 7.0
const _CHEST_SHARE: float = 0.6

static var _rigs: Dictionary[StringName, CreatureRig] = {}


static func fits(actor: ScreenplayActor) -> bool:
	return actor.is_beast() or actor.is_mounted()


static func get_animal_id(actor: ScreenplayActor) -> StringName:
	return actor.beast_id if actor.is_beast() else actor.mount_id


## Whether the animal does this, not its rider.
static func is_animals(action_id: StringName, actor: ScreenplayActor) -> bool:
	if actor.is_beast():
		return true
	if _BLOWS.has(action_id):
		return SideCasting.get_weapon_kind(actor) == SideLook.Weapon.NONE
	return _TOGETHER.has(action_id) or ScreenplayBeasts.ON_HORSE.has(action_id)


## The animal's clip for an action, or empty when it only goes or stands.
static func find_clip(action_id: StringName, actor: ScreenplayActor) -> StringName:
	if action_id == &"act.combo":
		action_id = &"act.attack"
	var rig := _get_rig(actor)
	for clip_id: StringName in CLIPS.get(action_id, []):
		if rig.can_play(clip_id):
			return clip_id
	return &""


## Null for actions without a clip.
static func find_move(action_id: StringName, actor: ScreenplayActor) -> SideMoves.Move:
	if not is_animals(action_id, actor):
		return SideCasting.find_move(action_id, actor) if SideMoves.has_move(action_id) else null
	var clip_id := find_clip(action_id, actor)
	if clip_id == &"":
		return null
	var keys := _get_rig(actor).make_keys(clip_id)
	var move := SideMoves.Move.new()
	move.clip_id = clip_id
	move.seconds = SHOWN_SEC.get(clip_id, keys.total_frames / CreatureRig.FPS)
	if _BLOWS.has(action_id) or action_id == &"act.pounce":
		move.impacts = [keys.get_hit_frame() / CreatureRig.FPS]
	# A leap is never broken off.
	move.guard_sec = move.seconds
	move.home_sec = move.seconds
	return move


## Seconds into the action's clip at which the mouth opens.
static func get_mouth_times(action_id: StringName, actor: ScreenplayActor) -> PackedFloat32Array:
	const OPEN: float = 0.35
	var times := PackedFloat32Array()
	var clip_id := find_clip(action_id, actor)
	if clip_id == &"":
		return times
	var keys := _get_rig(actor).make_keys(clip_id)
	var was_open := false
	for frame: int in range(0, int(keys.total_frames), 2):
		var is_open := keys.get_pose(frame).get_jaw() > OPEN
		if is_open and not was_open:
			times.append(frame / CreatureRig.FPS)
		was_open = is_open
	return times


static func get_gait(cue: ScreenplayCue, actor: ScreenplayActor) -> StringName:
	var rig := _get_rig(actor)
	var gait_id: StringName = GAITS.get(cue.id, &"")
	if gait_id != &"" and rig.has_gait(gait_id):
		return gait_id
	var quick := CreatureMoves.TROT if rig.has_gait(CreatureMoves.TROT) else CreatureMoves.RUN
	if cue.is_running:
		return CreatureMoves.GALLOP if rig.has_gait(CreatureMoves.GALLOP) else quick
	var is_far := absf(cue.to_x - cue.from_x) > _get_pace(rig, CreatureMoves.WALK) * _LONGEST_WALK_SEC
	return quick if is_far else CreatureMoves.WALK


## Stage units a second on the way of `cue`: the pace the gait was drawn
## for, so the legs move as fast as they were meant to.
static func get_speed(cue: ScreenplayCue, actor: ScreenplayActor) -> float:
	return _get_pace(_get_rig(actor), get_gait(cue, actor)) * StagePuppet.get_own_scale(actor)


## How far ahead of its middle an animal reaches, in stage units.
static func get_length_ahead(actor: ScreenplayActor) -> float:
	return _get_rig(actor).get_front_x() * _get_unit(actor)


## How much room it takes on its way to another, a person or an animal.
static func get_gap_ahead(actor: ScreenplayActor) -> float:
	return get_length_ahead(actor) if fits(actor) else PERSON_AHEAD


## How far from its target it starts to strike; a rider may use a longer arm.
static func get_strike_gap(action_id: StringName, actor: ScreenplayActor, target: ScreenplayActor) -> float:
	if not is_animals(action_id, actor):
		return maxf(get_length_ahead(actor) + _BITE_GAP, SideCasting.get_weapon(actor).gap * UNIT)
	return _get_bite_gap(actor, target) + _get_leap(action_id, actor)


## How far a strike carries it for good, `distance` from its target.
static func get_way(action_id: StringName, actor: ScreenplayActor, target: ScreenplayActor, distance: float) -> float:
	return clampf(distance - _get_bite_gap(actor, target), 0.0, _get_leap(action_id, actor))


## Share of a clip's own way that `way` is.
static func get_reach(action_id: StringName, actor: ScreenplayActor, way: float) -> float:
	var leap := _get_leap(action_id, actor)
	return minf(way / leap, 1.0) if leap > 0.0 else 1.0


## Beside a grown person, for the camera and the effects.
static func get_stature(actor: ScreenplayActor) -> float:
	const MOUNTED: float = 1.3
	return MOUNTED if actor.is_mounted() else _get_rig(actor).get_stature()


static func _get_bite_gap(actor: ScreenplayActor, target: ScreenplayActor) -> float:
	return get_length_ahead(actor) + (get_length_ahead(target) * _CHEST_SHARE if fits(target) else _BITE_GAP)


static func _get_pace(rig: CreatureRig, gait_id: StringName) -> float:
	return rig.get_stride(gait_id) / rig.get_stride_frames(gait_id) * CreatureRig.FPS * UNIT


static func _get_unit(actor: ScreenplayActor) -> float:
	return UNIT * StagePuppet.get_own_scale(actor)


# Where a clip leaves the animal, ahead of where it began.
static func _get_leap(action_id: StringName, actor: ScreenplayActor) -> float:
	if not is_animals(action_id, actor):
		return 0.0
	var clip_id := find_clip(action_id, actor)
	if clip_id == &"":
		return 0.0
	var rig := _get_rig(actor)
	var keys := rig.make_keys(clip_id)
	return rig.get_x(keys.get_pose(keys.total_frames)) * _get_unit(actor)


# Only measured, never painted: one for all actors of a kind, standing.
static func _get_rig(actor: ScreenplayActor) -> CreatureRig:
	var id := get_animal_id(actor)
	if not _rigs.has(id):
		var rig := CreatureRig.make(id)
		rig.solve(rig.make_keys(CreatureMoves.STAND).get_pose(0.0))
		_rigs[id] = rig
	return _rigs[id]
