class_name StageBlows
extends RefCounted
## Which effects a blow brings: a slash in the light of whoever strikes, a
## wound from a blade, a dull hit from a fist, where on the body it landed.
## [codeblock]
## StageBlows.play_hit(fx, target, attacker.facing, true, &"act.hit_belly")
## [/codeblock]

const _SPEARS: Array[StringName] = [&"class.spear", &"class.shield_spear", &"class.shield_spear_back"]
const _SERIES: Array[StringName] = [&"act.combo", &"act.critical"]
## Off the chest, in rig units: ahead of whoever is struck, and down.
const _PLACES: Dictionary[StringName, Vector2] = {&"act.hit_face": Vector2(5, -33), &"act.hit_belly": Vector2(4, 11), &"act.hit_back": Vector2(-6, -4), &"act.hit_leg": Vector2(15, 47)}
## What runs in the veins of those who are not flesh.
const _BLOOD: Dictionary[StringName, StringName] = {
	&"race.stone": &"earth", &"race.wood": &"green", &"race.ghost": &"ice", &"race.demon": &"violet",
}


## The light of the blade, along the way it really goes. A series ends in a
## heavy one. `at` is only for a blade that cannot be followed.
static func play_slash(fx: StageFx, cue: ScreenplayCue, actor: StageActor, at: Vector2, is_last: bool) -> void:
	var swing := actor.get_swing()
	if swing != null and swing.is_inked:
		return
	var shot := fx.play(&"fx.slash", at, 1.0, at + Vector2(actor.facing, 0))
	shot.colors = FxPalette.get_set(find_light(actor.get_coat_color()))
	if is_last and _SERIES.has(cue.id):
		shot.blow = FxShot.Blow.HEAVY
	elif _SPEARS.has(actor.actor.class_id) and (not _SERIES.has(cue.id) or shot.variant % 2 == 0):
		shot.blow = FxShot.Blow.THRUST
	shot.ground = (actor.position.y - shot.place.y) / (StageFx.UNIT * shot.size)
	shot.striker = actor
	if swing != null:
		shot.lay_on(swing)


## `toward`: which way the blow goes. `answer_id` is how the target takes
## it, empty when nothing is said.
static func play_hit(fx: StageFx, target: StageActor, toward: float, is_piercing: bool, answer_id: StringName) -> void:
	var size := target.get_scale_factor()
	var shot := fx.play(&"fx.wound" if is_piercing else &"fx.hit", target.position, size, target.position + Vector2(toward, 0))
	var off: Vector2 = _PLACES.get(answer_id, Vector2.ZERO)
	shot.place += Vector2(off.x * target.facing, off.y) * StageFx.UNIT * size
	shot.ground -= off.y / shot.effect.scale
	if answer_id == &"act.knocked_back":
		# Of the wounds, only thrown drops may stay behind where it stood.
		shot.variant *= FxWound.FORMS
		fx.play(&"fx.kicked_dust", target.position, size, target.position - Vector2(toward, 0))
	if is_piercing:
		shot.cloth = target.get_coat_color()
		shot.colors = FxPalette.get_set(_BLOOD.get(target.actor.race_id, &"blood"))


## Struck without anyone striking: from before them, or from behind.
static func play_struck(fx: StageFx, actor: StageActor, action_id: StringName) -> void:
	if action_id != &"act.wounded":
		play_hit(fx, actor, actor.facing if action_id == &"act.hit_back" else -actor.facing, action_id == &"act.hit_leg", action_id)
		return
	var shot := fx.play(&"fx.wound", actor.position, actor.get_scale_factor(), actor.position + Vector2(actor.facing, 0))
	shot.blow = FxShot.Blow.DRIP
	shot.pace = 0.7
	shot.colors = FxPalette.get_set(_BLOOD.get(actor.actor.race_id, &"blood"))


## Blades and arrows break the skin; fists, staves and spells do not.
static func is_piercing(action_id: StringName, actor: ScreenplayActor) -> bool:
	return StageActions.is_cut(action_id, actor) or (StageActions.has_missile(action_id, actor) and StageActions.get_missile(action_id, actor) == &"fx.arrow")


## The set of colours nearest to a coat, so that two who fight are told
## apart; greys and blues keep the cold light of steel.
static func find_light(coat: Color) -> StringName:
	const PALEST: float = 0.25
	if coat.s < PALEST or coat.v < PALEST:
		return &"ice"
	if coat.h < 0.17 or coat.h > 0.92:
		return &"gold"
	if coat.h < 0.45:
		return &"green"
	return &"violet" if coat.h > 0.7 else &"ice"
