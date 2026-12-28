class_name SkillLookSet
extends Resource
## Every skill look, listed explicitly (nothing scans folders at runtime),
## and the fallback for a skill without one.
## [codeblock]
## var looks := load("res://Data/SkillLooks/skill_looks.tres") as SkillLookSet
## var look := looks.get_look(&"tactics_skill.fire_rain")
## [/codeblock]

@export var looks: Array[SkillLook] = []
@export var fallback: SkillLook


## The look of a skill, or the fallback.
func get_look(skill_id: StringName) -> SkillLook:
	for look: SkillLook in looks:
		if look.skill_id == skill_id:
			return look
	return fallback
