class_name SideShield
extends SideSword
## A sword with a round shield strapped to the far forearm (SideShieldPainter),
## so that hand still reaches the hilt. It guards with the shield.


func _init() -> void:
	super()
	clips[&"act.block"] = &"clip.shield_guard"


## Running it holds the shield before the chest instead of the scabbard.
func carry(pose: SidePose, _body: SideBody, phase: float, is_running: bool, _low: float) -> void:
	if not is_running:
		return
	const HELD := Vector2(12.0, 74.0)
	var sway := 5.0 * sin(TAU * phase)
	pose.v[SidePose.U_B] = HELD.x + sway
	pose.v[SidePose.L_B] = HELD.y + sway
	pose.v[SidePose.W_B] = 0.0
