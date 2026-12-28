class_name SideSword
extends SideWeapon
## A straight sword in a scabbard at the far hip. It is drawn and put away
## by its own clips; sprinting, the far hand keeps the scabbard still.


func _init() -> void:
	clips = {
		&"act.attack": &"clip.cut", &"act.combo": &"clip.combo", &"act.critical": &"clip.critical",
		&"act.block": &"clip.guard", &"act.dodge": &"clip.dodge", &"act.raise": &"clip.raise",
		&"act.sword_wave": &"clip.draw_cut",
	}
	is_worn = true
	is_firm = false
	gap = SideClips.TARGET_X


func carry(pose: SidePose, body: SideBody, _phase: float, is_running: bool, low: float) -> void:
	if not is_running:
		return
	hold_scabbard(pose, body, maxf(smoothstep(0.1, 0.6, pose.v[SidePose.RUSH]), low))


## The far hand of any pose goes to the scabbard's mouth, by `weight`.
static func hold_scabbard(pose: SidePose, body: SideBody, weight: float) -> void:
	var trunk := SideRig.trunk(pose, body)
	var shoulder := trunk.shoulders[SideRig.FAR]
	var grip := trunk.mouth + SideRig.dir(trunk.scabbard_angle, 2.0)
	var bones := SideRig.two_bone(shoulder, SideRig.wrist_for(shoulder, grip), body.upper_arm, body.forearm, 1.0)
	var v := pose.v
	v[SidePose.U_B] = lerpf(v[SidePose.U_B], bones.x, weight)
	v[SidePose.L_B] = lerpf(v[SidePose.L_B], bones.y, weight)
	v[SidePose.W_B] *= 1.0 - weight
	v[SidePose.OPEN_B] *= 1.0 - weight
