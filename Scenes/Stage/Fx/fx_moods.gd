class_name FxMoods
extends RefCounted
## The effect that comes by itself with what a character feels: a sad line
## brings gloom, a raging one the mark of anger. The other way round, the
## face an effect brings is StageEffect.mood.

const _BY_MOOD: Dictionary[StringName, StringName] = {
	&"mood.angry": &"fx.anger", &"mood.fear": &"fx.dread", &"mood.surprise": &"fx.startle", &"mood.sad": &"fx.gloom",
	&"mood.shock": &"fx.startle", &"mood.grief": &"fx.gloom",
}
## Only actions that are nothing but a feeling; a blow has effects enough.
const _BY_ACTION: Dictionary[StringName, StringName] = {
	&"act.rage": &"fx.anger", &"act.sulk": &"fx.anger", &"act.scold": &"fx.anger", &"act.tremble": &"fx.dread", &"act.thirsty": &"fx.sweat", &"act.shy": &"fx.hearts",
	&"act.cry": &"fx.gloom", &"act.shock": &"fx.startle", &"act.gasp": &"fx.startle", &"act.grieve": &"fx.gloom", &"act.wail": &"fx.gloom",
}


## Empty for a mood without one.
static func find_for_mood(mood_id: StringName) -> StringName:
	return _BY_MOOD.get(mood_id, &"")


static func find_for_action(action_id: StringName) -> StringName:
	return _BY_ACTION.get(action_id, &"")
