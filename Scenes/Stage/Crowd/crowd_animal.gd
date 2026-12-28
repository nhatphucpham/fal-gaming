class_name CrowdAnimal
extends CrowdLook
## One kind of animal in a herd or a flock. What it eats decides how it
## spends its time: grazers mostly have their heads down.

# By path, so nothing of an animal is loaded until one is on stage.
const _REEL := "res://Scenes/Stage/Crowd/crowd_animal_reel.gd"
## Birds seen in the air rather than on the ground.
const FLIERS: Array[StringName] = [&"heron"]

var animal_id: StringName


func _init(of_animal: StringName) -> void:
	animal_id = of_animal
	id = "animal:%s" % of_animal
	is_flying = FLIERS.has(of_animal)
	stop_share = 0.6
	gesture_share = 0.75 if ScreenplayBeasts.can_do(of_animal, &"act.graze") else 0.0
	stop_sec = Vector2(1.5, 5.0)
	# A flock keeps together.
	pace_spread = 0.03 if is_flying else 0.15


func make_reel(act: Act, pixels: float) -> CrowdReel:
	return load(_REEL).new(animal_id, act, is_flying, pixels)
