class_name ScreenplayBeasts
extends RefCounted
## What animals and riders can be told to do in a screenplay, so a script
## that asks for more gets a problem that says so. The moves themselves are
## drawn elsewhere (BeastCasting); a test keeps the two in step.
## [codeblock]
## var problem := ScreenplayBeasts.find_problem(actor, &"act.sit", "ngồi")
## [/codeblock]

## Whatever goes on legs or wings.
const COMMON: Array[StringName] = [
	&"act.stand", &"act.enter", &"act.run_in", &"act.appear", &"act.exit", &"act.run_out", &"act.vanish", &"act.walk", &"act.run", &"act.dash", &"act.travel", &"act.travel_run",
	&"act.attack", &"act.critical", &"act.skill", &"act.hit", &"act.fall", &"act.faint", &"act.die", &"act.rise", &"act.look", &"act.turn_left", &"act.turn_right", &"act.voice", &"act.call", &"act.rage",
	&"act.petrify", &"act.thaw",
]
const _GRAZING: Array[StringName] = [&"act.graze", &"act.eat", &"act.lie", &"act.trot"]
const _HUNTING: Array[StringName] = [&"act.sit", &"act.lie", &"act.trot", &"act.creep", &"act.pounce"]
const _TIMID: Array[StringName] = [&"act.graze", &"act.eat", &"act.sit", &"act.lie"]
const _PECKING: Array[StringName] = [&"act.graze", &"act.eat", &"act.flap"]
const _FLYING: Array[StringName] = [&"act.graze", &"act.eat", &"act.flap", &"act.fly"]
const _HORSE: Array[StringName] = [&"act.graze", &"act.eat", &"act.lie", &"act.trot", &"act.rear"]
## What each animal does besides.
const OWN: Dictionary[StringName, Array] = {
	&"horse": _HORSE, &"white_horse": _HORSE, &"black_horse": _HORSE, &"buffalo": _GRAZING, &"cow": _GRAZING, &"pig": _GRAZING,
	&"tiger": _HUNTING, &"white_tiger": _HUNTING, &"cat": _HUNTING, &"wolf": _HUNTING, &"dog": _HUNTING, &"black_dog": _HUNTING, &"fox": _HUNTING, &"nine_tails": _HUNTING,
	&"deer": _GRAZING, &"doe": _GRAZING, &"boar": _GRAZING, &"bear": _HUNTING, &"rabbit": _TIMID, &"white_rabbit": _TIMID,
	&"rooster": _PECKING, &"hen": _PECKING, &"duck": _FLYING, &"white_duck": _FLYING, &"heron": _FLYING,
}
## Nobody does these on two legs.
const ANIMAL_ONLY: Array[StringName] = [&"act.voice", &"act.graze", &"act.creep", &"act.trot", &"act.fly", &"act.flap", &"act.rear", &"act.pounce"]
## What a rider's horse does when the rider is told to.
const ON_HORSE: Array[StringName] = [&"act.voice", &"act.graze", &"act.trot", &"act.rear"]
## Needs both feet on the ground.
const NOT_ON_HORSE: Array[StringName] = [
	&"act.roll", &"act.kneel", &"act.sit", &"act.jump", &"act.hop", &"act.spin", &"act.skip", &"act.trip", &"act.hide", &"act.draw", &"act.huddle", &"act.plead",
	&"act.sweep", &"act.sneak", &"act.slam", &"act.sweep_staff", &"act.brace", &"act.write", &"act.drink", &"act.turn_back", &"act.turn_front", &"act.face_us", &"act.shy", &"act.back_ache", &"act.pinwheel",
	&"act.knocked_back", &"act.collapse", &"act.wail", &"act.kneel_both", &"act.lie", &"act.sit_table", &"act.dine",
	&"act.climb_on", &"act.climb_over", &"act.climb_down", &"act.climb_out", &"act.mount",
	&"act.limp", &"act.crawl", &"act.take_out", &"act.put_away", &"act.pick_up", &"act.put_down", &"act.tear", &"act.tear_out", &"act.fold", &"act.pry", &"act.knock_over", &"act.trace", &"act.hold_hands", &"act.close_door", &"act.knock", &"act.pound",
	&"act.rope_down", &"act.rope_hang", &"act.cut_rope", &"act.climb_rock", &"act.cling", &"act.dragged", &"act.root_dragged", &"act.hit_leg", &"act.lifted", &"act.bandage", &"act.carry_back", &"act.carrying", &"act.set_down",
]
## Whom one can get on.
const RIDDEN: Array[StringName] = [&"horse", &"white_horse", &"black_horse"]
## However an animal is hurt, it flinches.
const _HURTS: Array[StringName] = [&"act.hit_face", &"act.hit_belly", &"act.hit_back", &"act.wounded"]


## Whether an animal does `action_id`.
static func can_do(beast_id: StringName, action_id: StringName) -> bool:
	return COMMON.has(action_id) or OWN[beast_id].has(action_id)


## The same said of an animal: "rón rén" is how a cat stalks. A wounded rider
## cannot go down on a knee.
static func get_own_action(actor: ScreenplayActor, action_id: StringName) -> StringName:
	if (actor.is_beast() and _HURTS.has(action_id)) or (actor.is_mounted() and action_id == &"act.wounded"):
		return &"act.hit"
	return &"act.creep" if action_id == &"act.sneak" and actor.is_beast() else action_id


## Why `actor` cannot do it, or "".
static func find_problem(actor: ScreenplayActor, action_id: StringName, phrase: String) -> String:
	if actor.is_beast():
		return "" if can_do(actor.beast_id, action_id) else "%s là con vật nên không \"%s\"." % [actor.name, phrase]
	if actor.is_mounted():
		if NOT_ON_HORSE.has(action_id):
			return "%s đang cưỡi ngựa nên không \"%s\"." % [actor.name, phrase]
		if ON_HORSE.has(action_id):
			return ""
	elif action_id == &"act.dismount":
		return "%s có cưỡi con ngựa nào đâu mà \"%s\"." % [actor.name, phrase]
	return "\"%s\" chỉ dành cho con vật, %s thì không." % [phrase, actor.name] if ANIMAL_ONLY.has(action_id) else ""


## What an animal was given that only people wear, or "".
static func find_dressing(actor: ScreenplayActor) -> String:
	var has_clothes := actor.dress_id != &"" or actor.hat_id != &"" or actor.coat_color.a > 0.0 or actor.has_beads or not actor.accessories.is_empty()
	if has_clothes or actor.is_armed_by_script or actor.is_mounted():
		return "%s là con vật nên không mặc đồ, cầm vũ khí hay cưỡi ngựa." % actor.name
	var has_looks := actor.hair_id != &"" or actor.hair_color.a > 0.0 or actor.skin_color.a > 0.0 or actor.eye_color.a > 0.0 or actor.has_beard or actor.visage_id != &"" or not actor.marks.is_empty()
	if has_looks or actor.body_id != &"" or actor.race_id != &"race.human":
		return "%s là con vật nên không có tóc, râu, màu da, vết thương trên mặt hay dáng của người." % actor.name
	return ""
