class_name SideWand
extends SideRod
## A short wand with a crystal, held in the whole fist like a torch. Its
## light is the stage's to fly, like a staff's.


func _init() -> void:
	super(SideShaft.WAND)
	rest = Vector3(60.0, 128.0, 186.0)
	running = Vector3(62.0, 124.0, 182.0)
	is_ranged = true
	clips = {
		&"act.shoot": &"clip.wand_bolt",
		&"act.attack": &"clip.wand_bolt", &"act.combo": &"clip.wand_bolts", &"act.critical": &"clip.wand_critical",
		&"act.block": &"clip.wand_guard", &"act.dodge": &"clip.wand_slip", &"act.raise": &"clip.wand_raise", &"act.rune": &"clip.wand_rune",
		&"act.point": &"clip.wand_point", &"clip.stagger": &"clip.hit",
	}
