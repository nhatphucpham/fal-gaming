class_name SideRig
extends RefCounted
## Bones and measures of the side-view rig, and the maths clips and solver
## share. The rig is one skeleton for one TYPE of character (a grown woman);
## characters of the type differ by SideLook only. See Docs/systems/side_rig.md
## for the frozen reference it was ported from.

## Joints. Pairs are near (F) then far (B), so `EL + side` works.
enum {
	PELVIS, WAIST, NECK, MOUTH, HILT, SCABBARD_END, TIP, MID, NAPE, TEMPLE, CROWN, BELT_F, BELT_B,
	SH, SH_B, EL, EL_B, WR, WR_B, HA, HA_B, FI, FI_B, HIP, HIP_B, KN, KN_B, AN, AN_B, TOE, TOE_B, SOLE, SOLE_B,
	JOINT_COUNT,
}
const NEAR: int = 0
const FAR: int = 1

const ABDOMEN: float = 13.0
const CHEST: float = 15.0
const UPPER_ARM: float = 15.5
const FOREARM: float = 14.0
const THIGH: float = 23.0
const SHIN: float = 22.5
const ANKLE: float = 3.4
const BLADE: float = 48.0
const SCABBARD: float = 45.0


## What the arms and clips need of the body before the limbs are solved.
class Trunk:
	extends RefCounted
	var pelvis: Vector2
	var waist: Vector2
	var neck: Vector2
	var lean: float
	var shoulders: Array[Vector2] = [Vector2.ZERO, Vector2.ZERO]
	var mouth: Vector2
	var hilt: Vector2
	var scabbard_angle: float


## A step of `length` towards `angle` degrees (0 down, 90 ahead).
static func dir(angle: float, length: float) -> Vector2:
	var radians := deg_to_rad(angle)
	return Vector2(sin(radians), cos(radians)) * length


static func angle_of(step: Vector2) -> float:
	return rad_to_deg(atan2(step.x, step.y))


## `angle` brought to -180..180 degrees.
static func wrap(angle: float) -> float:
	return rad_to_deg(angle_difference(0.0, deg_to_rad(angle)))


## Angles (upper, lower) of two bones that reach from one point to another.
## `bend` 1 bends like an elbow, -1 like a knee.
static func two_bone(from: Vector2, to: Vector2, upper: float, lower: float, bend: float) -> Vector2:
	var step := to - from
	var dist := clampf(step.length(), absf(upper - lower) + 0.5, upper + lower - 0.05)
	var open := rad_to_deg(acos(clampf((upper * upper + dist * dist - lower * lower) / (2.0 * upper * dist), -1.0, 1.0)))
	var flex := 180.0 - rad_to_deg(acos(clampf((upper * upper + lower * lower - dist * dist) / (2.0 * upper * lower), -1.0, 1.0)))
	var first := angle_of(step) - bend * open
	return Vector2(first, first + bend * flex)


## Where a wrist goes for the hand to hold `grip` with the arm reaching from
## `shoulder`.
static func wrist_for(shoulder: Vector2, grip: Vector2) -> Vector2:
	return grip + dir(angle_of(grip - shoulder) + 180.0, 2.0)


static func trunk(pose: SidePose) -> Trunk:
	var v := pose.v
	var out := Trunk.new()
	var spine := v[SidePose.SP]
	out.pelvis = Vector2(v[SidePose.HX], -v[SidePose.HY])
	out.waist = out.pelvis + dir(180.0 - spine, ABDOMEN)
	out.lean = spine + v[SidePose.BD]
	out.neck = out.waist + dir(180.0 - out.lean, CHEST)
	var front := dir(90.0 - out.lean, 1.0)
	var down := dir(-out.lean, 3.4)
	var twist := v[SidePose.TW] * 5.0
	out.shoulders[NEAR] = out.neck + front * (twist - 0.8) + down
	out.shoulders[FAR] = out.neck + front * (1.2 - twist) + down
	out.scabbard_angle = -64.0 - spine * 0.35 + v[SidePose.SC]
	var tilt := deg_to_rad(spine)
	out.mouth = out.pelvis + Vector2(8.0 * cos(tilt), -2.0 + 8.0 * sin(tilt)) + dir(out.scabbard_angle, v[SidePose.SB])
	out.hilt = out.mouth + dir(out.scabbard_angle + 180.0, 5.5)
	return out
