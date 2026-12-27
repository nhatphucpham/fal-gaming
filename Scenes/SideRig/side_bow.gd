class_name SideBow
extends SideWeapon
## A bow slung over the back with a quiver. The clips take it in the far hand
## and put it away again, so between shots both hands are free; who comes too
## near is met like with bare hands.


func _init() -> void:
	is_ranged = true
	clips.merge({&"act.attack": &"clip.shoot", &"act.combo": &"clip.shoots", &"act.critical": &"clip.shoot_far"}, true)
