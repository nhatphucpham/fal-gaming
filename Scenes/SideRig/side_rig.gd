class_name SideRig
extends RefCounted
## Bones and measures of the side-view rig, and the maths clips and solver
## share. A SideBody gives the measures of one TYPE of character; characters
## of the type differ by SideLook only. See Docs/systems/side_rig.md for the
## references it was ported from.

## Joints. Pairs are near (F) then far (B), so `EL + side` works.
enum {
	PELVIS, WAIST, NECK, MOUTH, HILT, SCABBARD_END, TIP, MID, NAPE, TEMPLE, CROWN, BELT_F, BELT_B,
	SH, SH_B, EL, EL_B, WR, WR_B, HA, HA_B, FI, FI_B, HIP, HIP_B, KN, KN_B, AN, AN_B, TOE, TOE_B, SOLE, SOLE_B,
	BUTT, KNOT, CHIN,
	JOINT_COUNT,
}
const NEAR: int = 0
const FAR: int = 1

## From wrist to palm, and on to the fingertips.
const HAND: float = 2.6
const FINGERS: float = 3.4
const BLADE: float = 48.0
const SCABBARD: float = 45.0


## What the arms and clips need of the body before the limbs are solved.
class Trunk:
	extends RefCounted
	var pelvis: Vector2
	var waist: Vector2
	## Where the back ends and the shoulders hang; the neck starts here.
	var nape: Vector2
	var neck: Vector2
	var lean: float
	var head_lean: float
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
	var dist := clampf(step.length(), absf(upper - lower) + 0.5, upper + lower - (0.012 if bend > 0.0 else 0.05))
	var open := rad_to_deg(acos(clampf((upper * upper + dist * dist - lower * lower) / (2.0 * upper * dist), -1.0, 1.0)))
	var flex := 180.0 - rad_to_deg(acos(clampf((upper * upper + lower * lower - dist * dist) / (2.0 * upper * lower), -1.0, 1.0)))
	var first := angle_of(step) - bend * open
	return Vector2(first, first + bend * flex)


## Where a wrist goes for the hand to hold `grip` with the arm reaching from
## `shoulder`.
static func wrist_for(shoulder: Vector2, grip: Vector2) -> Vector2:
	return grip + dir(angle_of(grip - shoulder) + 180.0, 2.0)


## Hip, knee and ankle of one leg.
static func leg(pose: SidePose, body: SideBody, pelvis: Vector2, side: int) -> PackedVector2Array:
	var v := pose.v
	var hip := pelvis + Vector2(body.hips[side], 1.5)
	var foot := Vector2(v[SidePose.FOOT_X + side], -v[SidePose.FOOT_Y + side]) * body.leg_scale - Vector2(0.0, body.ankle)
	var bones := two_bone(hip, foot, body.thigh, body.shin, -1.0)
	var knee := hip + dir(bones.x, body.thigh)
	return PackedVector2Array([hip, knee, knee + dir(bones.y, body.shin)])


static func trunk(pose: SidePose, body: SideBody) -> Trunk:
	const LEVEL: float = 12.0
	var v := pose.v
	var out := Trunk.new()
	var spine := v[SidePose.SP]
	out.pelvis = Vector2(v[SidePose.HX], -v[SidePose.HY]) * body.leg_scale
	out.waist = out.pelvis + dir(180.0 - spine, body.abdomen)
	out.lean = spine + v[SidePose.BD] + body.stoop + body.hump
	out.head_lean = (spine + v[SidePose.BD]) * 0.45 + v[SidePose.HD]
	out.nape = out.waist + dir(180.0 - out.lean, body.chest)
	out.neck = out.nape + dir(180.0 - out.lean - body.neck_jut, body.neck_length)
	var front := dir(90.0 - out.lean, 1.0)
	var down := dir(-out.lean, body.shoulder_drop)
	for side: int in 2:
		var at := body.shoulders[side]
		out.shoulders[side] = out.nape + front * clampf(at.x + v[SidePose.TW] * at.y, at.z, at.w) + down
	out.scabbard_angle = -64.0 - spine * 0.35 + v[SidePose.SC]
	# On the ground beside who lies on the back, not in the air over the hip.
	var hung := 1.0 - smoothstep(60.0, 85.0, -spine)
	out.mouth = out.pelvis + Vector2(0.0, body.scabbard_at.y * hung) + Vector2(body.scabbard_at.x, 0.0).rotated(deg_to_rad(spine)) + dir(out.scabbard_angle, v[SidePose.SB])
	out.mouth += body.scabbard_rise * hung * clampf(-v[SidePose.SC] / LEVEL, 0.0, 1.0)
	out.hilt = out.mouth + dir(out.scabbard_angle + 180.0, 5.5)
	return out
