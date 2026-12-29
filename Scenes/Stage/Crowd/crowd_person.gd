class_name CrowdPerson
extends CrowdLook
## Somebody of a crowd: clothes, body and the one gesture they make.

var worn: SideLook
## What they do now and then while they stand.
var gesture_id: StringName


func _init(look: SideLook, own_gesture_id: StringName) -> void:
	worn = look
	gesture_id = own_gesture_id
	is_child = look.body == SideBodies.Kind.CHILD
	id = "person:%d" % look.get_instance_id()


func make_reel(act: Act, pixels: float) -> CrowdReel:
	match act:
		Act.WALK:
			return CrowdPersonReel.new(worn, &"", SideMotion.Gait.WALK, pixels)
		Act.RUN:
			return CrowdPersonReel.new(worn, &"", SideMotion.Gait.RUN, pixels, &"mood.fear")
		Act.GESTURE:
			return CrowdPersonReel.new(worn, _find_clip(gesture_id), SideMotion.Gait.NONE, pixels)
		Act.SHOCK:
			return CrowdPersonReel.new(worn, _find_clip(&"act.shock"), SideMotion.Gait.NONE, pixels, &"mood.fear")
		Act.FALL:
			return CrowdPersonReel.new(worn, _find_clip(&"act.fall"), SideMotion.Gait.NONE, pixels, &"mood.hurt")
	return CrowdPersonReel.new(worn, &"clip.stand", SideMotion.Gait.NONE, pixels)


func _find_clip(action_id: StringName) -> StringName:
	return SideMoves.find(action_id, SideWeapon.get_weapon(worn.weapon), SideBodies.get_body(worn.body)).clip_id
