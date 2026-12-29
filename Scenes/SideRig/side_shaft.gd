class_name SideShaft
extends RefCounted
## Whatever is held along a shaft, by the pose's HOLD: how the hands find it
## and where its two ends are. SideFrame asks here, so a new kind of shaft is
## one constant and one entry.

const SPEAR: int = 1
const CANE: int = 2
const BROOM: int = 3
const STAFF: int = 4
const TORCH: int = 5
const WAND: int = 6
## Short rods, carried with the end that burns or shines ahead or up.
const RODS: Array[int] = [TORCH, WAND]
## What only an empty near hand does: spread wide, or draw on the ground.
const FREE_HAND: Array[String] = ["oF", "qF", "sketch"]


## Moves the arms so the hands are on it; returns how far apart they are.
static func hold(pose: SidePose, trunk: SideRig.Trunk, body: SideBody) -> float:
	if RODS.has(int(pose.v[SidePose.HOLD])):
		SideRod.open_out(pose)
		return 0.0
	if int(pose.v[SidePose.HOLD]) == STAFF:
		SideStaff.open_out(pose)
	if not _is_held_by_butt(pose.v):
		SideCane.stand(pose, trunk, body)
	if pose.v[SidePose.LOOSE] > 0.0:
		return 0.0
	if int(pose.v[SidePose.HOLD]) == STAFF:
		return SideStaff.hold_above(pose, trunk, body)
	return SideSpear.hold(pose, trunk, body)


## How far a pose that is seen turned is half turned (x) and turned fully to
## or from us (y), 0..1 each.
static func get_turned(v: PackedFloat32Array) -> Vector2:
	const HALF: float = 45.0
	if v[SidePose.AIM] == 0.0 and v[SidePose.TURNS] <= 0.0:
		return Vector2.ZERO
	var turned := rad_to_deg(asin(absf(sin(deg_to_rad(v[SidePose.YAW] + v[SidePose.AIM])))))
	return Vector2(1.0 - absf(turned - HALF) / HALF, maxf(0.0, turned - HALF) / HALF)


## Writes both ends and the middle into the frame.
static func place(frame: SideFrame) -> void:
	var held := int(frame.pose.v[SidePose.HOLD])
	if held == SPEAR:
		SideSpear.place(frame)
	elif RODS.has(held):
		SideRod.place(frame)
	else:
		SideCane.place(frame)


## Writes `butt` and `tip`, points of the figure's flat space, `aside` towards
## the near side, into the frame.
static func set_ends(frame: SideFrame, butt: Vector2, tip: Vector2, aside: float) -> void:
	frame.lone_shaft[0] = Vector3(butt.x, butt.y, aside)
	frame.lone_shaft[1] = Vector3(tip.x, tip.y, aside)
	frame.at[SideRig.BUTT] = frame.project(butt, aside)
	frame.at[SideRig.TIP] = frame.project(tip, aside)


## How far it reaches back past the near hand, as far as the elbow.
static func get_behind(v: PackedFloat32Array, body: SideBody) -> float:
	if _is_held_by_butt(v):
		return minf(v[SidePose.GF], body.forearm)
	if int(v[SidePose.HOLD]) == STAFF:
		return minf(SideCane.get_below(v, body), body.forearm)
	return minf(SideCane.get_above(v, body), body.forearm)


## Where the end that strikes or shines points: a staff's is the one its
## angle comes from.
static func get_aim(v: PackedFloat32Array) -> float:
	return v[SidePose.SA] + (180.0 if int(v[SidePose.HOLD]) == STAFF else 0.0)


## A torch, a wand or a staff: something shines at one end.
static func has_light(v: PackedFloat32Array) -> bool:
	return int(v[SidePose.HOLD]) >= STAFF


## The joint of the end that strikes or shines.
static func get_head(v: PackedFloat32Array) -> int:
	return SideRig.BUTT if int(v[SidePose.HOLD]) == STAFF else SideRig.TIP


## 1 where one hand alone swings it: SideHaft then keeps it out of the
## forearm. A planted shaft stands as the ground has it.
static func get_swung(v: PackedFloat32Array) -> float:
	if v[SidePose.HOLD] <= 0.0 or v[SidePose.LOOSE] > 0.0:
		return 0.0
	return minf(v[SidePose.HOLD], 1.0) * (1.0 - v[SidePose.TWO]) * (1.0 - v[SidePose.PLANT])


# "gF" counts from the butt, and "sa" points to the other end.
static func _is_held_by_butt(v: PackedFloat32Array) -> bool:
	return int(v[SidePose.HOLD]) == SPEAR or RODS.has(int(v[SidePose.HOLD]))
