class_name SideShaft
extends RefCounted
## Whatever is held along a shaft, by the pose's HOLD: how the hands find it
## and where its two ends are. SideFrame asks here, so a new kind of shaft is
## one constant and one entry.

const SPEAR: int = 1
const CANE: int = 2
const BROOM: int = 3
## What only an empty near hand does: spread wide, or draw on the ground.
const FREE_HAND: Array[String] = ["oF", "qF", "sketch"]


## Moves the arms so the hands are on it; returns how far apart they are.
static func hold(pose: SidePose, trunk: SideRig.Trunk, body: SideBody) -> float:
	if int(pose.v[SidePose.HOLD]) != SPEAR:
		SideCane.stand(pose, trunk, body)
		if pose.v[SidePose.LOOSE] > 0.0:
			return 0.0
	return SideSpear.hold(pose, trunk, body)


## Writes both ends and the middle into the frame.
static func place(frame: SideFrame) -> void:
	if int(frame.pose.v[SidePose.HOLD]) == SPEAR:
		SideSpear.place(frame)
	else:
		SideCane.place(frame)
