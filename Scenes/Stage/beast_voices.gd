class_name BeastVoices
extends RefCounted
## What animals sound like on the stage: which sound an action has for each
## of them, and when. A sound starts whenever the clip opens the mouth, so a
## dog that barks three times is heard three times.
## [codeblock]
## var sound_id := BeastVoices.find_sound(&"act.voice", actor)
## for second: float in BeastVoices.get_times(&"act.voice", actor):
## 	_later.append([start + second, Sound.play.bind(sound_id)])
## [/codeblock]

## When it calls, when it strikes, and when it is hurt.
const SOUNDS: Dictionary[StringName, Array] = {
	&"horse": [&"horse_neigh", &"horse_neigh", &"horse_snort"], &"white_horse": [&"horse_neigh", &"horse_neigh", &"horse_snort"],
	&"black_horse": [&"horse_neigh", &"horse_neigh", &"horse_snort"],
	&"buffalo": [&"buffalo_moo", &"buffalo_moo", &"buffalo_moo"], &"cow": [&"cow_moo", &"cow_moo", &"cow_moo"],
	&"pig": [&"pig_grunt", &"pig_grunt", &"pig_squeal"],
	&"tiger": [&"tiger_roar", &"tiger_snarl", &"tiger_snarl"], &"white_tiger": [&"tiger_roar", &"tiger_snarl", &"tiger_snarl"],
	&"cat": [&"cat_meow", &"cat_hiss", &"cat_hiss"],
	&"dog": [&"dog_bark", &"dog_snarl", &"dog_whimper"], &"black_dog": [&"dog_bark", &"dog_snarl", &"dog_whimper"],
	&"wolf": [&"wolf_howl", &"dog_snarl", &"dog_whimper"],
	&"fox": [&"fox_bark", &"fox_scream", &"fox_bark"], &"nine_tails": [&"fox_scream", &"fox_scream", &"fox_bark"],
	# A deer snorts at danger; no one hears a rabbit.
	&"deer": [&"horse_snort", &"horse_snort", &"horse_snort"], &"doe": [&"horse_snort", &"horse_snort", &"horse_snort"],
	&"boar": [&"pig_grunt", &"pig_squeal", &"pig_squeal"], &"bear": [&"tiger_snarl", &"tiger_snarl", &"tiger_snarl"],
	&"rabbit": [&"", &"", &""], &"white_rabbit": [&"", &"", &""],
	&"rooster": [&"rooster_crow", &"wing_flap", &"hen_squawk"], &"hen": [&"hen_cluck", &"wing_flap", &"hen_squawk"],
	&"duck": [&"duck_quack", &"wing_flap", &"duck_quack"], &"white_duck": [&"duck_quack", &"wing_flap", &"duck_quack"],
	&"heron": [&"heron_croak", &"wing_flap", &"heron_croak"],
}
## Which of the three an action is.
const _CALL: int = 0
const _STRIKE: int = 1
const _HURT: int = 2
const _BY_ACTION: Dictionary[StringName, int] = {
	&"act.voice": _CALL, &"act.call": _CALL, &"act.rage": _CALL, &"act.skill": _CALL, &"act.rear": _CALL,
	&"act.attack": _STRIKE, &"act.combo": _STRIKE, &"act.critical": _STRIKE, &"act.pounce": _STRIKE,
	&"act.hit": _HURT, &"act.fall": _HURT, &"act.faint": _HURT, &"act.die": _HURT,
}
const _WINGS: Array[StringName] = [&"act.flap", &"act.fly"]


## Nobody hears it, whatever happens to it.
static func is_mute(animal_id: StringName) -> bool:
	return SOUNDS[animal_id][_CALL] == &""


## Empty for an action that is not heard, or not the animal's.
static func find_sound(action_id: StringName, actor: ScreenplayActor) -> StringName:
	if not BeastCasting.fits(actor) or not BeastCasting.is_animals(action_id, actor):
		return &""
	if _WINGS.has(action_id):
		return &"wing_flap"
	if not _BY_ACTION.has(action_id):
		return &""
	return SOUNDS[BeastCasting.get_animal_id(actor)][_BY_ACTION[action_id]]


## Seconds from the start of the action's clip; at once when the mouth stays
## shut.
static func get_times(action_id: StringName, actor: ScreenplayActor) -> PackedFloat32Array:
	var times := BeastCasting.get_mouth_times(action_id, actor)
	return times if not times.is_empty() else PackedFloat32Array([0.0])


## What a blow gets out of it; empty for people and riders.
static func find_hurt(actor: ScreenplayActor) -> StringName:
	return SOUNDS[actor.beast_id][_HURT] if actor.is_beast() else &""
