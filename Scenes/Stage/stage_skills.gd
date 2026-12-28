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

const _FROM_SKY: StringName = &"path.fall"
const _FROM_HAND: StringName = &"path.throw"

static var _looks: TacticsSkillLookSet
static var _own_looks: Dictionary[String, TacticsSkillLook] = {}


## Only what is chanted comes down from the sky; the rest leaves the hand.
static func get_look(skill_id: StringName, is_chanted: bool = false) -> TacticsSkillLook:
	var look := _get_board_look(skill_id)
	var path := look.path
	if is_chanted and not is_on_caster(skill_id):
		path = _FROM_SKY
	elif not is_chanted and path == _FROM_SKY:
		path = _FROM_HAND
	if path == look.path:
		return look
	var key := "%s %s" % [skill_id, path]
	if not _own_looks.has(key):
		_own_looks[key] = look.duplicate()
		_own_looks[key].path = path
	return _own_looks[key]


static func _get_board_look(skill_id: StringName) -> TacticsSkillLook:
	if _looks == null:
		_looks = load(LOOKS_PATH) as TacticsSkillLookSet
	return _looks.get_look(skill_id)


static func get_extra_effects(skill_id: StringName) -> Array:
	return EXTRA_EFFECTS.get(skill_id, [])


static func is_on_caster(skill_id: StringName) -> bool:
	return ON_CASTER.has(skill_id)
