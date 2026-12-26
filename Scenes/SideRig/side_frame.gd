class_name SideFrame
extends RefCounted
## A solved pose: every joint of SideRig in the figure's own flat space
## (`local`) and as seen from the pose's direction (`at`, `depth`), after
## somersault, spin and turning. Painters and strands read it, nobody
## writes it but the solver and SideScabbard.
## [codeblock]
## var frame := SideFrame.new(pose)
## var hand := frame.at[SideRig.HA]
## [/codeblock]

enum View { SIDE, FRONT, BACK }

## Two hands on the hilt: how far apart, and how deep each joint then is.
const PAIR: float = 5.4
## How far below the scabbard's mouth the hand holds it, seen from behind.
const GRIP_BELOW: float = 6.0
const CUT_VIEW_COS: float = 0.55
const NONE: float = INF

# Sideways place of the joints, by joint: seen from the side, from the front,
# with hands met, and in the walk (1) and run (2).
static var _depth := _pairs({SideRig.SH: 7.4, SideRig.EL: 9.6, SideRig.WR: 9.0, SideRig.HA: 8.4, SideRig.FI: 8.2, SideRig.HIP: 3.5, SideRig.KN: 4.2, SideRig.AN: 4.0, SideRig.TOE: 5.0, SideRig.SOLE: 4.0},
	{SideRig.TIP: 8.4, SideRig.MID: 8.4, SideRig.MOUTH: -6.0, SideRig.HILT: -6.0, SideRig.SCABBARD_END: -8.0}, 0.0)
static var wide := _pairs({SideRig.SH: 8.1, SideRig.EL: 14.0, SideRig.WR: 16.2, SideRig.HA: 16.5, SideRig.FI: 16.3, SideRig.HIP: 4.6, SideRig.KN: 5.8, SideRig.AN: 6.3, SideRig.TOE: 6.3, SideRig.SOLE: 6.3},
	{SideRig.MOUTH: -11.2, SideRig.HILT: -9.9, SideRig.SCABBARD_END: -22.0}, NONE)
static var _narrow := _pairs({SideRig.EL: 13.4, SideRig.WR: 4.6, SideRig.HA: 2.2, SideRig.FI: 0.4}, {}, NONE)
static var _walk := _pairs({SideRig.EL: 13.6, SideRig.WR: 16.0, SideRig.HA: 16.5, SideRig.FI: 16.5, SideRig.KN: 4.7, SideRig.AN: 5.2, SideRig.TOE: 5.2, SideRig.SOLE: 5.2}, {}, NONE)
static var _run := _pairs({SideRig.EL: 14.4, SideRig.WR: 15.8, SideRig.HA: 15.8, SideRig.FI: 15.6, SideRig.KN: 4.8, SideRig.AN: 5.2, SideRig.TOE: 5.2, SideRig.SOLE: 5.2}, {}, NONE)
static var _show_behind := _pairs({SideRig.WR: 1.5, SideRig.HA: 2.2, SideRig.FI: 2.4}, {}, 0.0)
const CLASP: Dictionary[int, float] = {
	SideRig.EL: 8.0, SideRig.WR: 5.5, SideRig.HA: 3.2, SideRig.FI: 3.2, SideRig.TIP: 3.2, SideRig.MID: 3.2,
	SideRig.EL_B: -7.0, SideRig.WR_B: -1.5, SideRig.HA_B: 2.4, SideRig.FI_B: 2.4,
}
const ARM_ENDS: Array[int] = [SideRig.WR, SideRig.WR_B, SideRig.HA, SideRig.HA_B, SideRig.FI, SideRig.FI_B]

var pose: SidePose
var trunk: SideRig.Trunk
var local := PackedVector2Array()
var at := PackedVector2Array()
## Towards us is above 0.
var depth := PackedFloat32Array()
var view: View = View.SIDE
## -1 when the spin shows its other side.
var face: float = 1.0
## Turned enough to be seen from front or back.
var is_full: bool = false
## It has a viewing direction at all; a plain side pose has not.
var is_flat: bool = false
var cosine: float = 1.0
var sine: float = 0.0
var turn_deg: float = 0.0
## Radians.
var rotation: float = 0.0
var head_turn: float = 0.0
var head_facing: float = 0.0
## 1 when the far hand holds the scabbard.
var grab: float = 0.0

var _hip := Vector2.ZERO
var _spin := Vector2(1.0, 0.0)
var _root := Vector2.ZERO


func _init(solved_pose: SidePose) -> void:
	pose = solved_pose
	trunk = SideRig.trunk(pose)
	local.resize(SideRig.JOINT_COUNT)
	at.resize(SideRig.JOINT_COUNT)
	depth.resize(SideRig.JOINT_COUNT)
	_place_trunk()
	_place_arms()
	_place_legs()
	_place_sword()
	_place_head()
	_find_view()
	_adjust_for_view()
	_project_all()


## A point of the figure's flat space, `z` towards us at the side view, as
## seen.
func project(point: Vector2, z: float = 0.0) -> Vector2:
	var seen := _project(point, z)
	return Vector2(seen.x, seen.y)


func side_of(joint: int, side: int) -> Vector2:
	return at[joint + side]


func _project(point: Vector2, z: float) -> Vector3:
	var v := pose.v
	if is_flat:
		z += v[SidePose.HZ] * clampf(-point.y / 40.0, 0.0, 1.0)
	if v[SidePose.SWAY] != 0.0:
		# The hip goes sideways; shoulders and head stay near their place.
		var high := -point.y
		var share := clampf(high / 46.0, 0.0, 1.0) if high < 52.0 else 1.0 - 1.25 * clampf((high - 52.0) / 26.0, 0.0, 1.0)
		z += v[SidePose.SWAY] * share * absf(sine)
	var off := point - _hip
	var x := _hip.x + off.x * _spin.x - off.y * _spin.y
	var y := _hip.y + off.x * _spin.y + off.y * _spin.x
	return Vector3(_root.x + x * cosine - z * sine, y + x * sine * 0.2 - v[SidePose.Y] + _root.y, x * sine + z * cosine)


func _place_trunk() -> void:
	local[SideRig.PELVIS] = trunk.pelvis
	local[SideRig.WAIST] = trunk.waist
	local[SideRig.NECK] = trunk.neck
	local[SideRig.MOUTH] = trunk.mouth
	local[SideRig.HILT] = trunk.hilt
	local[SideRig.SCABBARD_END] = trunk.mouth + SideRig.dir(trunk.scabbard_angle, SideRig.SCABBARD)
	var tilt := deg_to_rad(pose.v[SidePose.SP])
	# The coat tails start hidden in the sash.
	local[SideRig.BELT_F] = trunk.pelvis + Vector2(4.7, -4.4).rotated(tilt)
	local[SideRig.BELT_B] = trunk.pelvis + Vector2(-4.7, -4.4).rotated(tilt)


func _place_arms() -> void:
	var v := pose.v
	for side: int in 2:
		var lower := v[SidePose.L + side]
		var wrist := v[SidePose.W + side]
		var short := v[SidePose.KF] if side == SideRig.NEAR else 1.0
		local[SideRig.SH + side] = trunk.shoulders[side]
		local[SideRig.EL + side] = trunk.shoulders[side] + SideRig.dir(v[SidePose.U + side], SideRig.UPPER_ARM * short)
		local[SideRig.WR + side] = local[SideRig.EL + side] + SideRig.dir(lower, SideRig.FOREARM)
		local[SideRig.HA + side] = local[SideRig.WR + side] + SideRig.dir(lower + wrist, 2.6)
		local[SideRig.FI + side] = local[SideRig.HA + side] + SideRig.dir(lower + wrist * 1.7 + 14.0, 3.4)


func _place_legs() -> void:
	var v := pose.v
	for side: int in 2:
		var hip := trunk.pelvis + Vector2(1.6 if side == SideRig.FAR else -1.6, 1.5)
		var foot := Vector2(v[SidePose.FOOT_X + side], -v[SidePose.FOOT_Y + side] - SideRig.ANKLE)
		var bones := SideRig.two_bone(hip, foot, SideRig.THIGH, SideRig.SHIN, -1.0)
		var knee := hip + SideRig.dir(bones.x, SideRig.THIGH)
		var ankle := knee + SideRig.dir(bones.y, SideRig.SHIN)
		local[SideRig.HIP + side] = hip
		local[SideRig.KN + side] = knee
		local[SideRig.AN + side] = ankle
		local[SideRig.TOE + side] = ankle + SideRig.dir(90.0 - v[SidePose.FOOT_A + side], 7.5)
		local[SideRig.SOLE + side] = ankle + SideRig.dir(-v[SidePose.FOOT_A + side], SideRig.ANKLE)


# The sword sits in the fist, so it always turns with forearm and wrist.
func _place_sword() -> void:
	var v := pose.v
	var hand := local[SideRig.HA]
	var blade := v[SidePose.L] + v[SidePose.W] * 0.5 + v[SidePose.GRIP]
	local[SideRig.TIP] = trunk.mouth if v[SidePose.PULL] > 0.0 else hand + SideRig.dir(blade, SideRig.BLADE)
	local[SideRig.MID] = hand + SideRig.dir(blade, 15.0)
	if v[SidePose.DUO] > 0.0:
		_hold_with_both(hand + SideRig.dir(blade + 180.0, PAIR), v[SidePose.DUO])


# The far hand takes the end of the hilt; its shoulder gives a little.
func _hold_with_both(pommel: Vector2, duo: float) -> void:
	var step := pommel - trunk.shoulders[SideRig.FAR]
	var reach := maxf(step.length(), 0.001)
	var shoulder := trunk.shoulders[SideRig.FAR] + step / reach * clampf(reach - 30.0, 0.0, 5.0) * duo
	var wrist_goal := local[SideRig.WR_B].lerp(SideRig.wrist_for(shoulder, pommel), duo)
	var bones := SideRig.two_bone(shoulder, wrist_goal, SideRig.UPPER_ARM, SideRig.FOREARM, 1.0)
	var elbow := shoulder + SideRig.dir(bones.x, SideRig.UPPER_ARM)
	var wrist := elbow + SideRig.dir(bones.y, SideRig.FOREARM)
	var hand := wrist + SideRig.dir(bones.y + pose.v[SidePose.W_B], 2.6).lerp(SideRig.dir(SideRig.angle_of(pommel - wrist), 2.4), duo)
	local[SideRig.SH_B] = shoulder
	local[SideRig.EL_B] = elbow
	local[SideRig.WR_B] = wrist
	local[SideRig.HA_B] = hand
	local[SideRig.FI_B] = hand + SideRig.dir(bones.y + 14.0 * (1.0 - duo), 3.4 - 1.4 * duo)


func _place_head() -> void:
	var lean := trunk.lean * 0.45 + pose.v[SidePose.HD]
	var tilt := deg_to_rad(lean)
	local[SideRig.NAPE] = trunk.neck + Vector2(-8.6, -8.5).rotated(tilt)
	local[SideRig.TEMPLE] = trunk.neck + Vector2(-1.2, -14.0).rotated(tilt)
	local[SideRig.CROWN] = trunk.neck + Vector2(0.0, -12.0).rotated(tilt)
	head_turn = deg_to_rad(lean + pose.v[SidePose.ROT])


func _find_view() -> void:
	var v := pose.v
	var aim := v[SidePose.AIM]
	turn_deg = v[SidePose.YAW] + aim
	cosine = cos(deg_to_rad(turn_deg))
	sine = sin(deg_to_rad(turn_deg))
	face = -1.0 if cosine < 0.0 else 1.0
	rotation = deg_to_rad(v[SidePose.ROT])
	_spin = Vector2(cos(rotation), sin(rotation))
	_hip = Vector2(v[SidePose.HX], -v[SidePose.HY] - 6.0)
	is_flat = aim != 0.0 or v[SidePose.TURNS] > 0.0
	is_full = is_flat and absf(cosine) <= CUT_VIEW_COS
	_root = Vector2(v[SidePose.X], 0.0)
	if is_flat:
		_root = Vector2(v[SidePose.X] * cos(deg_to_rad(aim)), 0.0 if v[SidePose.IN_PLACE] > 0.0 else v[SidePose.X] * sin(deg_to_rad(aim)) * 0.2)
	view = View.SIDE if absf(cosine) > CUT_VIEW_COS else (View.BACK if sine < 0.0 else View.FRONT)
	var lean := trunk.lean * 0.45 + v[SidePose.HD]
	head_facing = deg_to_rad(lean * absf(cosine) + v[SidePose.ROT] + v[SidePose.TILT] * sine)


func _adjust_for_view() -> void:
	if not is_flat:
		return
	var v := pose.v
	if v[SidePose.IN_PLACE] <= 0.0 and v[SidePose.BARE] <= 0.0:
		grab = clampf(1.6 - local[SideRig.HA_B].distance_to(local[SideRig.MOUTH]) / 4.0, 0.0, 1.0)
	if grab > 0.0 and sine < 0.0:
		_hold_scabbard(grab * -sine)
	# Sloping shoulders, never above the collar.
	for joint: int in [SideRig.SH, SideRig.SH_B]:
		local[joint].y += 1.7 * absf(sine)
	for joint: int in [SideRig.EL, SideRig.EL_B]:
		local[joint].y += 0.8 * absf(sine)
	if v[SidePose.ROLL] != 0.0:
		for side: int in 2:
			var up := (-1.0 if side == SideRig.NEAR else 1.0) * v[SidePose.ROLL] * absf(sine)
			local[SideRig.HIP + side].y += up * 4.6
			local[SideRig.SH + side].y -= up * 8.1 * 0.55


# Seen from behind the hand holds the scabbard just below its mouth.
func _hold_scabbard(weight: float) -> void:
	var grip := local[SideRig.MOUTH] + SideRig.dir(trunk.scabbard_angle, 2.0 + GRIP_BELOW * weight)
	var shoulder := local[SideRig.SH_B]
	var wrist := SideRig.wrist_for(shoulder, grip)
	var bones := SideRig.two_bone(shoulder, wrist, SideRig.UPPER_ARM, SideRig.FOREARM, 1.0)
	local[SideRig.EL_B] = local[SideRig.EL_B].lerp(shoulder + SideRig.dir(bones.x, SideRig.UPPER_ARM), weight)
	local[SideRig.WR_B] = local[SideRig.WR_B].lerp(wrist, weight)
	local[SideRig.HA_B] = local[SideRig.HA_B].lerp(grip, weight)
	local[SideRig.FI_B] = local[SideRig.FI_B].lerp(grip + SideRig.dir(bones.y, 2.5), weight)


func _project_all() -> void:
	var v := pose.v
	var duo := v[SidePose.DUO]
	for joint: int in SideRig.JOINT_COUNT:
		var z := _depth[joint]
		if duo > 0.0 and CLASP.has(joint):
			z += (CLASP[joint] - z) * duo
		if is_flat and wide[joint] != NONE:
			z += (_wide_of(joint) - _depth[joint]) * absf(sine)
		if grab > 0.0:
			z += _held_depth(joint) * grab * absf(sine)
		if is_flat and sine < 0.0 and _show_behind[joint] != 0.0:
			# From behind, a hand swung ahead opens a little, or it vanishes.
			var side := (joint - SideRig.SH) % 2
			z += _show_behind[joint] * clampf((v[SidePose.L + side] - 35.0) / 50.0, 0.0, 1.0) * -sine
		var seen := _project(local[joint], z)
		at[joint] = Vector2(seen.x, seen.y)
		depth[joint] = seen.z


func _wide_of(joint: int) -> float:
	var v := pose.v
	var gait := v[SidePose.FEM]
	if gait > 0.0:
		var soft := (_run if gait > 1.0 else _walk)[joint]
		if soft != NONE:
			return 15.4 * signf(soft) if gait > 1.0 and sine < 0.0 and ARM_ENDS.has(joint) else soft
	if joint >= SideRig.SH and _narrow[joint] != NONE:
		var together := v[SidePose.IN + (joint - SideRig.SH) % 2]
		return lerpf(wide[joint], _narrow[joint], together)
	if joint == SideRig.KN or joint == SideRig.KN_B:
		return wide[joint] * (1.0 - 0.32 * v[SidePose.KNEE])
	return wide[joint]


# How far the scabbard hand is moved to where the scabbard is.
func _held_depth(joint: int) -> float:
	var axis := wide[SideRig.MOUTH] + (wide[SideRig.SCABBARD_END] - wide[SideRig.MOUTH]) * (2.0 + GRIP_BELOW) / SideRig.SCABBARD
	var ahead := 0.0
	var behind := 0.0
	match joint:
		SideRig.EL_B:
			behind = -16.9
		SideRig.WR_B:
			ahead = 2.6
			behind = axis - 2.6
		SideRig.HA_B:
			ahead = 4.6
			behind = axis - 0.9
		SideRig.FI_B:
			ahead = 5.0
			behind = axis + 1.7
		_:
			return 0.0
	if sine >= 0.0:
		return ahead
	return ahead * (1.0 + sine) + (behind - wide[joint]) * -sine


static func _pairs(paired: Dictionary, single: Dictionary, missing: float) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	out.resize(SideRig.JOINT_COUNT)
	out.fill(missing)
	for joint: int in paired:
		out[joint + SideRig.NEAR] = paired[joint]
		out[joint + SideRig.FAR] = -paired[joint]
	for joint: int in single:
		out[joint] = single[joint]
	return out
