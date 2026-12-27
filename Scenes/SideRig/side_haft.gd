class_name SideHaft
extends RefCounted
## Keeps a weapon held in one hand out of the forearm. Forearm and weapon
## make an angle of less than 160 degrees; when a move asks for a
## straighter line the palm drops below the forearm, so that the end of the
## haft passes under the arm and not through it.
## [codeblock]
## var bend := SideHaft.get_bend(lower, blade, behind, body.haft_clearance)
## blade += bend.x
## hand += SideHaft.get_drop(lower, bend.y)
## [/codeblock]

const STRAIGHTEST: float = 160.0
## A weapon that droops would lift its end into the arm: it is turned up
## towards the arm's line as long as it droops less than this, and between
## here and `_FREE` it swings past quickly.
const _DROOP: float = 17.0
const _FREE: float = 27.0
const _KEPT: float = 0.3
const _AHEAD: float = 0.45


## How much the weapon turns (degrees) and how far the palm drops, for a
## forearm and a weapon pointing towards `lower` and `blade`, whose haft
## reaches `behind` past the palm.
static func get_bend(lower: float, blade: float, behind: float, clearance: float) -> Vector2:
	var droop := SideRig.wrap(lower - blade)
	if droop <= 0.0:
		return Vector2(0.0, maxf(0.0, clearance - behind * sin(deg_to_rad(minf(-droop, 90.0)))))
	if droop >= _FREE:
		return Vector2.ZERO
	var past := smoothstep(_DROOP, _FREE, droop)
	var kept := lerpf(droop * _KEPT, droop, past)
	return Vector2(droop - kept, (clearance + behind * sin(deg_to_rad(droop * _KEPT))) * (1.0 - past))


## Down and a little ahead, so that the wrist slopes instead of breaking.
static func get_drop(lower: float, by: float) -> Vector2:
	return SideRig.dir(lower - 90.0, by) + SideRig.dir(lower, by * _AHEAD)
