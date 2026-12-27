class_name SideTorch
extends SideRod
## A burning torch, to see by, to keep beasts off and to strike with.


func _init() -> void:
	super(SideShaft.TORCH)
	gap = 84.0
	clips = {
		&"act.attack": &"clip.torch_strike", &"act.combo": &"clip.torch_sweeps", &"act.critical": &"clip.torch_critical",
		&"act.block": &"clip.torch_guard", &"act.dodge": &"clip.torch_slip", &"act.raise": &"clip.torch_raise", &"act.look": &"clip.torch_look",
		&"act.light": &"clip.torch_light",
		&"clip.stagger": &"clip.hit",
	}
