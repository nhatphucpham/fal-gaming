class_name StageSkills
extends RefCounted
## The skill looks a screenplay may use: those of the tactics leaders
## (Data/Tactics/Looks), by tactics skill id.

const LOOKS_PATH: String = "res://Data/Tactics/Looks/skill_looks.tres"
## The stage effect added when a skill lands; one, or they hide who is hit.
const EXTRA_EFFECTS: Dictionary[StringName, Array] = {
	&"tactics_skill.fire_rain": [&"fx.explosion"], &"tactics_skill.chain_arrows": [&"fx.hit"],
	&"tactics_skill.piercing_thrust": [&"fx.slash"], &"tactics_skill.blood_oath": [&"fx.dark_aura"], &"tactics_skill.rally_banner": [&"fx.aura"],
}
## Skills that strengthen the one who casts them.
const ON_CASTER: Array[StringName] = [&"tactics_skill.blood_oath", &"tactics_skill.rally_banner"]

static var _looks: TacticsSkillLookSet


static func get_look(skill_id: StringName) -> TacticsSkillLook:
	if _looks == null:
		_looks = load(LOOKS_PATH) as TacticsSkillLookSet
	return _looks.get_look(skill_id)


static func get_extra_effects(skill_id: StringName) -> Array:
	return EXTRA_EFFECTS.get(skill_id, [])


static func is_on_caster(skill_id: StringName) -> bool:
	return ON_CASTER.has(skill_id)
