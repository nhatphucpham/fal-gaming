class_name SideFrame
extends RefCounted
## A solved pose: every joint of SideRig in the figure's own flat space
## (`local`) and as seen from the pose's direction (`at`, `depth`), after
## somersault, spin and turning. Painters and strands read it, nobody
## writes it but the solver and SideScabbard.
## [codeblock]
## var frame := SideFrame.new(pose, body)
## var hand := frame.at[SideRig.HA]
## [/codeblock]

enum View { SIDE, FRONT, BACK }

## Two hands on the hilt: how far apart, and how deep each joint then is.
const PAIR: float = 5.4
## How far below the scabbard's mouth the hand holds it, seen from behind.
const GRIP_BELOW: float = 6.0
## Seen from the front, how much lower in the picture a thing is for every
## unit it is nearer: we look down on the ground a little.
const GROUND_RISE: float = 0.2
const CUT_VIEW_COS: float = 0.55
const QUARTER_FROM_COS: float = 0.42
const QUARTER_TO_COS: float = 0.88

const CLASP: Dictionary[int, float] = {
	SideRig.EL: 8.0, SideRig.WR: 5.5, SideRig.HA: 3.2, SideRig.FI: 3.2, SideRig.TIP: 3.2, SideRig.MID: 3.2,
	SideRig.EL_B: -7.0, SideRig.WR_B: -1.5, SideRig.HA_B: 2.4, SideRig.FI_B: 2.4,
}
const FAR_ARM: Array[int] = [SideRig.SH_B, SideRig.EL_B, SideRig.WR_B, SideRig.HA_B, SideRig.FI_B]
## With a shield, how far out arms and shoulders are held, seen from front or
## back, and how far apart legs then stand.
const HELD_OUT: Dictionary[int, float] = {SideRig.SH: 2.0, SideRig.EL: 6.4, SideRig.WR: 11.0, SideRig.HA: 11.6, SideRig.FI: 11.6}
const STAGGER: Dictionary[int, float] = {SideRig.KN: 2.4, SideRig.AN: 3.6, SideRig.TOE: 3.6, SideRig.SOLE: 3.6}
## With a shield the blade stays in the hand's plane, out from the body.
const BLADE: Array[int] = [SideRig.TIP, SideRig.MID]
## The joints that move when the near arm reaches across the body.
const REACHING: Array[int] = [SideRig.EL, SideRig.WR, SideRig.HA, SideRig.FI]
const ARM_ENDS: Array[int] = [SideRig.WR, SideRig.WR_B, SideRig.HA, SideRig.HA_B, SideRig.FI, SideRig.FI_B]

var pose: SidePose
var body: SideBody
var trunk: SideRig.Trunk
var local := PackedVector2Array()
var lips: Vector2 ## In the same space, where food goes in.
var at := PackedVector2Array()
## Towards us is above 0.
var depth := PackedFloat32Array()
## The same before the figure is turned: how far to its own near side.
var aside := PackedFloat32Array()
var view: View = View.SIDE
## -1 when the spin shows its other side.
var face: float = 1.0
## Half turned towards us: head and far arm have a drawing of their own.
var is_quarter: bool = false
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
## How far apart two hands are on a spear.
var spear_gap: float = 0.0
## Half turned, the far arm is seen smaller and closer to the body: from the
## joints of a full arm to those in `at`.
var far_arm := Transform2D.IDENTITY

## How a heavy belly lags behind the body, and how far the hem over it is
## lifted (degrees ahead and behind, units sideways); see SideBelly.
var belly := Vector3.ZERO
var hem := Vector3.ZERO
## Of the flame or magic at the end of what it holds; see SideFlame.
var light := SideLight.State.new()

## The weapon was thrown: its joints are where it flies or sticks.
var is_weapon_free: bool = false
## Butt and tip of a shaft that is in no hand, in the figure's flat space, z
## to the near side; see `stand`.
var lone_shaft: PackedVector3Array = [Vector3.ZERO, Vector3.ZERO]

## How much nearer to its own side an arm's joint is spread, by joint.
var _spread: Dictionary[int, float] = {}
## Where an arm that reaches across the body has its joints, sideways.
var _crossed: Dictionary[int, float] = {}
## How far the near arm is on its way across, 0..1, and its elbow, wrist, hand
## and fingertips as they were before, with z to its own side.
var across: float = 0.0
var uncrossed := PackedVector3Array()
## The prop in its hands, or null.
var held: SideHeld
## The blade is on its way in or out of the scabbard: its tip is at the mouth.
var is_blade_sliding: bool = false
## Hands of a pose seen from the front, or null.
var front: SideFront
## How much lower the ground under it is seen: it has come towards us.
var ground_y: float = 0.0
var _hip := Vector2.ZERO
var _spin := Vector2(1.0, 0.0)
var _root := Vector2.ZERO
# How far a shield opens the arms, 0..1.
var _opened: float = 0.0


func _init(solved_pose: SidePose, of_body: SideBody, carried: SideCarried = null) -> void:
	pose = solved_pose
	body = of_body
	trunk = SideRig.trunk(pose, body)
	if pose.v[SidePose.HOLD] > 0.0:
		spear_gap = SideShaft.hold(pose, trunk, body)
	local.resize(SideRig.JOINT_COUNT)
	at.resize(SideRig.JOINT_COUNT)
	depth.resize(SideRig.JOINT_COUNT)
	aside.resize(SideRig.JOINT_COUNT)
	_place_trunk()
	_place_arms()
	_place_legs()
	_place_sword()
	_place_head()
	_find_view()
	_adjust_for_view()
	_rest_knees()
	if is_flat and sine > 0.0:
		front = SideFront.new(self)
	_reach_across()
	if carried != null:
		_hold(carried)
	_stay_above_ground()
	if pose.v[SidePose.SHIELD] > 0.0 and pose.v[SidePose.HOLD] <= 0.0:
		_keep_blade_up()
	_project_all()
	if pose.v[SidePose.HOLD] > 0.0:
		SideShaft.place(self)
	if pose.v[SidePose.HOLD] <= 0.0 or pose.v[SidePose.SHIELD] > 0.0:
		_draw_in_far_arm()


## A point of the figure's flat space, `z` towards us at the side view, as
## seen.
func project(point: Vector2, z: float = 0.0) -> Vector2:
	var seen := _project(point, z)
	return Vector2(seen.x, seen.y)


## Where a point of the figure's flat space stands: x along the stage, y up
## and z towards us, without what a drawing of it adds or leaves out.
func stand(point: Vector2, z: float) -> Vector3:
	var off := point - _hip
	var x := _hip.x + off.x * _spin.x - off.y * _spin.y
	var y := _hip.y + off.x * _spin.y + off.y * _spin.x
	return Vector3(_root.x + x * cosine - z * sine, pose.v[SidePose.Y] - y - _root.y, x * sine + z * cosine)


## From the figure's flat space to the ground it stands on, which stays when
## the figure lies down or is thrown; y down in both.
func to_ground(point: Vector3) -> Vector3:
	var at_hip := (Vector2(point.x, point.y) - _hip).rotated(rotation) + _hip
	return Vector3(at_hip.x + pose.v[SidePose.X], at_hip.y - pose.v[SidePose.Y], point.z)


## The other way round.
func from_ground(point: Vector3) -> Vector3:
	var at_hip := (Vector2(point.x - pose.v[SidePose.X], point.y + pose.v[SidePose.Y]) - _hip).rotated(-rotation) + _hip
	return Vector3(at_hip.x, at_hip.y, point.z)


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
	return Vector3(_root.x + x * cosine - z * sine, y + x * sine * GROUND_RISE - v[SidePose.Y] + _root.y, x * sine + z * cosine)


func _place_trunk() -> void:
	local[SideRig.PELVIS] = trunk.pelvis
	local[SideRig.WAIST] = trunk.waist
	local[SideRig.NECK] = trunk.neck
	local[SideRig.MOUTH] = trunk.mouth
	local[SideRig.HILT] = trunk.hilt
	local[SideRig.SCABBARD_END] = trunk.mouth + SideRig.dir(trunk.scabbard_angle, SideRig.SCABBARD * get_blade_scale())
	var tilt := deg_to_rad(pose.v[SidePose.SP])
	# The coat tails start hidden in the sash.
	local[SideRig.BELT_F] = trunk.pelvis + body.belt.rotated(tilt)
	local[SideRig.BELT_B] = trunk.pelvis + Vector2(-body.belt.x, body.belt.y).rotated(tilt)


func _place_arms() -> void:
	var v := pose.v
	for side: int in 2:
		var lower := v[SidePose.L + side]
		var wrist := v[SidePose.W + side]
		var upper := body.upper_arm * (v[SidePose.KF] if side == SideRig.NEAR else 1.0)
		var fore := body.forearm
		var hand := SideRig.HAND * body.hand_scale
		var fingers := SideRig.FINGERS * body.hand_scale
		if v[SidePose.O + side] != 0.0 or v[SidePose.Q + side] != 0.0:
			var up := Vector2.from_angle(deg_to_rad(v[SidePose.O + side]))
			var low := Vector2.from_angle(deg_to_rad(v[SidePose.Q + side]))
			_spread_arm(side, upper * up.y, fore * low.y, hand * low.y, fingers * low.y)
			upper *= up.x
			fore *= low.x
			hand *= low.x
			fingers *= low.x
		local[SideRig.SH + side] = trunk.shoulders[side]
		local[SideRig.EL + side] = trunk.shoulders[side] + SideRig.dir(v[SidePose.U + side], upper)
		local[SideRig.WR + side] = local[SideRig.EL + side] + SideRig.dir(lower, fore)
		local[SideRig.HA + side] = local[SideRig.WR + side] + SideRig.dir(lower + wrist, hand)
		local[SideRig.FI + side] = local[SideRig.HA + side] + SideRig.dir(lower + wrist * 1.7 + 14.0, fingers)


# Each joint of the arm goes on from the one before.
func _spread_arm(side: int, upper: float, fore: float, hand: float, fingers: float) -> void:
	var way := 1.0 if side == SideRig.NEAR else -1.0
	_spread[SideRig.EL + side] = way * upper
	_spread[SideRig.WR + side] = way * (upper + fore)
	_spread[SideRig.HA + side] = way * (upper + fore + hand)
	_spread[SideRig.FI + side] = way * (upper + fore + hand + fingers)


func _place_legs() -> void:
	var v := pose.v
	for side: int in 2:
		# In the saddle the far leg is behind the horse: the near one hides it.
		var leg := SideRig.leg(pose, body, trunk.pelvis, SideRig.NEAR if v[SidePose.ASTRIDE] > 0.0 else side)
		var ankle := leg[2]
		local[SideRig.HIP + side] = leg[0]
		local[SideRig.KN + side] = leg[1]
		local[SideRig.AN + side] = ankle
		local[SideRig.TOE + side] = ankle + SideRig.dir(90.0 - v[SidePose.FOOT_A + side], body.foot)
		local[SideRig.SOLE + side] = ankle + SideRig.dir(-v[SidePose.FOOT_A + side], body.ankle)


# The sword sits in the fist, so it always turns with forearm and wrist.
func _place_sword() -> void:
	var v := pose.v
	var blade := v[SidePose.L] + v[SidePose.W] * 0.5 + v[SidePose.GRIP]
	if v[SidePose.HOLD] > 0.0:
		v[SidePose.SA] += _pass_haft_under(SideShaft.get_aim(v), SideShaft.get_behind(v, body), SideShaft.get_swung(v))
	elif v[SidePose.BARE] <= 0.0 and v[SidePose.SHEATHED] <= 0.0 and v[SidePose.PULL] <= 0.0:
		blade += _pass_haft_under(blade, body.hilt_length - body.guard_at.x, 1.0 - v[SidePose.DUO])
	var hand := local[SideRig.HA]
	is_blade_sliding = v[SidePose.PULL] > 0.0
	var length := SideRig.BLADE * get_blade_scale()
	var seen := _get_seen_blade(blade, length)
	local[SideRig.TIP] = trunk.mouth if is_blade_sliding else hand + SideRig.dir(blade, length * seen)
	local[SideRig.MID] = hand + SideRig.dir(blade, 15.0 * seen)
	if seen < 1.0 and not is_blade_sliding:
		var way := -1.0 if v[SidePose.AWAY] < 0.0 else 1.0
		_spread[SideRig.TIP] = way * length * sqrt(1.0 - seen * seen)
		_spread[SideRig.MID] = way * 15.0 * sqrt(1.0 - seen * seen)
	if v[SidePose.DUO] > 0.0:
		_hold_with_both(hand + SideRig.dir(blade + 180.0, PAIR), v[SidePose.DUO])


## How long the sword is: beside a shield it is a short one.
func get_blade_scale() -> float:
	return 1.0 if pose.v[SidePose.SHIELD] > 0.0 else body.blade_scale


# The share of a blade that lies along the picture. A long one is turned out
# to the side where it would go through the ground.
func _get_seen_blade(blade: float, length: float) -> float:
	const MARGIN: float = 1.5
	const LEAST: float = 0.3
	var v := pose.v
	var seen := cos(deg_to_rad(v[SidePose.AWAY]))
	if get_blade_scale() == 1.0 or v[SidePose.HOLD] > 0.0 or v[SidePose.BARE] > 0.0:
		return seen
	var down := SideRig.dir(blade, length).y
	var room := v[SidePose.Y] - local[SideRig.HA].y - MARGIN
	return clampf(room / down, LEAST, seen) if down * seen > room else seen


# Drops the palm so that the haft clears the forearm; returns how much the
# weapon turns for it.
func _pass_haft_under(blade: float, behind: float, weight: float) -> float:
	var lower := pose.v[SidePose.L]
	var bend := SideHaft.get_bend(lower, blade, behind, body.haft_clearance) * weight
	var drop := SideHaft.get_drop(lower, bend.y)
	local[SideRig.HA] += drop
	local[SideRig.FI] += drop
	return bend.x


# The far hand takes the end of the hilt; its shoulder gives a little.
func _hold_with_both(pommel: Vector2, duo: float) -> void:
	var step := pommel - trunk.shoulders[SideRig.FAR]
	var reach := maxf(step.length(), 0.001)
	var shoulder := trunk.shoulders[SideRig.FAR] + step / reach * clampf(reach - body.upper_arm - body.forearm - 0.5, 0.0, 5.0) * duo
	var wrist_goal := local[SideRig.WR_B].lerp(SideRig.wrist_for(shoulder, pommel), duo)
	var bones := SideRig.two_bone(shoulder, wrist_goal, body.upper_arm, body.forearm, 1.0)
	var elbow := shoulder + SideRig.dir(bones.x, body.upper_arm)
	var wrist := elbow + SideRig.dir(bones.y, body.forearm)
	var hand := wrist + SideRig.dir(bones.y + pose.v[SidePose.W_B], 2.6).lerp(SideRig.dir(SideRig.angle_of(pommel - wrist), 2.4), duo)
	local[SideRig.SH_B] = shoulder
	local[SideRig.EL_B] = elbow
	local[SideRig.WR_B] = wrist
	local[SideRig.HA_B] = hand
	local[SideRig.FI_B] = hand + SideRig.dir(bones.y + 14.0 * (1.0 - duo), 3.4 - 1.4 * duo)


func _place_head() -> void:
	var lean := trunk.head_lean
	var tilt := deg_to_rad(lean)
	local[SideRig.NAPE] = trunk.neck + body.nape.rotated(tilt)
	local[SideRig.TEMPLE] = trunk.neck + body.temple.rotated(tilt)
	local[SideRig.CROWN] = trunk.neck + body.crown.rotated(tilt)
	local[SideRig.CHIN] = trunk.neck + body.chin.rotated(tilt)
	lips = trunk.neck + body.lips.rotated(tilt)
	local[SideRig.KNOT] = trunk.neck + body.knot.rotated(tilt)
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
	_hip = trunk.pelvis - Vector2(0.0, 6.0)
	is_flat = aim != 0.0 or v[SidePose.TURNS] > 0.0
	is_full = is_flat and absf(cosine) <= CUT_VIEW_COS
	is_quarter = is_flat and sine > 0.4 and absf(cosine) > QUARTER_FROM_COS and absf(cosine) < QUARTER_TO_COS
	_root = Vector2(v[SidePose.X], 0.0)
	if is_flat:
		_root = Vector2(v[SidePose.X] * cos(deg_to_rad(aim)), 0.0 if v[SidePose.IN_PLACE] > 0.0 else v[SidePose.X] * sin(deg_to_rad(aim)) * GROUND_RISE)
	ground_y = _root.y
	view = View.SIDE if absf(cosine) > CUT_VIEW_COS else (View.BACK if sine < 0.0 else View.FRONT)
	head_facing = deg_to_rad(trunk.head_lean * absf(cosine) + v[SidePose.ROT] + v[SidePose.TILT] * sine)


func _adjust_for_view() -> void:
	if not is_flat:
		return
	var v := pose.v
	if v[SidePose.IN_PLACE] <= 0.0 and v[SidePose.BARE] <= 0.0 and v[SidePose.SHIELD] <= 0.0:
		grab = clampf(1.6 - local[SideRig.HA_B].distance_to(local[SideRig.MOUTH]) / 4.0, 0.0, 1.0)
	if grab > 0.0 and sine < 0.0:
		_hold_scabbard(grab * -sine)
	# Sloping shoulders, never above the collar.
	for joint: int in [SideRig.SH, SideRig.SH_B]:
		local[joint].y += body.slope.x * absf(sine)
	for joint: int in [SideRig.EL, SideRig.EL_B]:
		local[joint].y += body.slope.y * absf(sine)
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
	var bones := SideRig.two_bone(shoulder, wrist, body.upper_arm, body.forearm, 1.0)
	local[SideRig.EL_B] = local[SideRig.EL_B].lerp(shoulder + SideRig.dir(bones.x, body.upper_arm), weight)
	local[SideRig.WR_B] = local[SideRig.WR_B].lerp(wrist, weight)
	local[SideRig.HA_B] = local[SideRig.HA_B].lerp(grip, weight)
	local[SideRig.FI_B] = local[SideRig.FI_B].lerp(grip + SideRig.dir(bones.y, 2.5), weight)


# The near hand goes to the scabbard at the far hip and takes the sword along.
func _reach_across() -> void:
	const LET_GO: float = 4.0
	var v := pose.v
	# Lets go early, so that a blow out of the scabbard has its full reach.
	var weight := pow(v[SidePose.ACROSS], LET_GO)
	if weight <= 0.0 or v[SidePose.BARE] > 0.0 or v[SidePose.SHIELD] > 0.0 or v[SidePose.HOLD] > 0.0:
		return
	across = weight
	var mouth := _with_aside(SideRig.MOUTH)
	var axis := (_with_aside(SideRig.SCABBARD_END) - mouth).normalized()
	var hand := Vector3(local[SideRig.HA].x, local[SideRig.HA].y, mouth.z)
	var arm := SideCross.reach(_with_aside(SideRig.SH), hand, mouth, axis, is_blade_sliding, body)
	var before := local[SideRig.HA]
	for index: int in REACHING.size():
		var joint := REACHING[index]
		uncrossed.append(_with_aside(joint))
		var place := uncrossed[index].lerp(arm[index], weight)
		local[joint] = Vector2(place.x, place.y)
		_crossed[joint] = place.z
	var moved := local[SideRig.HA] - before
	if not is_blade_sliding:
		local[SideRig.TIP] += moved
		is_blade_sliding = weight > 0.5 and _is_in_scabbard()
	local[SideRig.MID] += moved
	for joint: int in BLADE:
		_crossed[joint] = _crossed[SideRig.HA]
	if is_blade_sliding:
		local[SideRig.TIP] = trunk.mouth


# The point is past the scabbard's mouth and the blade lies along it.
func _is_in_scabbard() -> bool:
	const ALONG: float = 0.94
	var axis := SideRig.dir(trunk.scabbard_angle, 1.0)
	var blade := local[SideRig.TIP] - local[SideRig.HA]
	return blade.normalized().dot(axis) > ALONG and (local[SideRig.TIP] - trunk.mouth).dot(axis) > 0.0


# Both arms go to the prop, as far as they are free for it.
func _hold(carried: SideCarried) -> void:
	held = carried.solve(self)
	if held == null:
		return
	for side: int in 2:
		if held.hands[side] != null:
			held.hands[side].weight *= carried.get_weight(side)
	held.come_within_reach(PackedVector3Array([_with_aside(SideRig.SH), _with_aside(SideRig.SH_B)]), body)
	# It goes with the hands that have it most.
	var with_it := Vector3.ZERO
	var grip := 0.0
	for side: int in 2:
		if held.hands[side] == null:
			continue
		var arm := held.reach(_with_aside(SideRig.SH + side), side, body)
		for index: int in SideHeld.ARM.size():
			var joint := SideHeld.ARM[index] + side
			var place := _with_aside(joint).lerp(arm[index], held.hands[side].weight)
			local[joint] = Vector2(place.x, place.y)
			_crossed[joint] = place.z
			if SideHeld.ARM[index] == SideRig.HA:
				var hold := maxf(pow(held.hands[side].weight, 4.0), 0.0001)
				with_it += (place - arm[index]) * hold
				grip += hold
	if grip > 0.0 and not carried.is_loose():
		held.shift(with_it / grip)
		carried.remember(self)


func _with_aside(joint: int) -> Vector3:
	return Vector3(local[joint].x, local[joint].y, _get_aside(joint))


# Clips let the far knee sink into the ground behind the near one, where it
# shows below a short coat or a turned body.
func _rest_knees() -> void:
	const ABOVE: float = 3.0
	if rotation != 0.0 or pose.v[SidePose.Y] != 0.0:
		return
	for knee: int in [SideRig.KN, SideRig.KN_B]:
		local[knee].y = minf(local[knee].y, -ABOVE)


# A body that tips over swings its feet through the ground: it is lifted by
# as much. A little below the line is right, the near foot stands there.
func _stay_above_ground() -> void:
	const NEAR_LINE: float = 3.0
	if rotation == 0.0:
		return
	var lowest := NEAR_LINE
	for joint: int in [SideRig.TOE, SideRig.TOE_B, SideRig.SOLE, SideRig.SOLE_B]:
		lowest = maxf(lowest, _project(local[joint], 0.0).y)
	if body.head_depth > 0.0:
		lowest = maxf(lowest, _project(local[SideRig.CROWN], 0.0).y + body.head_depth)
	_root.y -= lowest - NEAR_LINE


# Beside a shield the sword has no scabbard to go to: on one's knees, on a
# bench or lying down it points ahead, only as low as the ground lets it.
func _keep_blade_up() -> void:
	const MARGIN: float = 1.0
	const LEVEL: float = 94.0
	const UPRIGHT: float = 10.0
	const TIPPED: float = 60.0
	const BEHIND: float = -60.0
	var hand := local[SideRig.HA]
	var tilt := rad_to_deg(rotation)
	var held := SideRig.angle_of(local[SideRig.TIP] - hand)
	var angle := lerpf(SideRig.wrap(held - tilt), LEVEL, smoothstep(UPRIGHT, TIPPED, absf(SideRig.wrap(tilt))))
	var lowest := rad_to_deg(acos(clampf((-_project(hand, 0.0).y - MARGIN) / (SideRig.BLADE * get_blade_scale()), 0.0, 1.0)))
	if absf(angle) < lowest:
		angle = lowest if angle > BEHIND else -lowest
	var turned := SideRig.wrap(angle + tilt - held)
	for joint: int in BLADE:
		local[joint] = hand + (local[joint] - hand).rotated(-deg_to_rad(turned))


# Half turned, we look down on the ground a little: the near foot stands lower
# in the picture than the far one, and a sole hardly slopes.
func _stand_on_floor() -> void:
	const FLOOR: float = 0.2
	const LEVEL_SOLE: float = 0.09
	const LEG: Dictionary[int, float] = {SideRig.KN: 0.4, SideRig.AN: 1.0, SideRig.TOE: 1.0, SideRig.SOLE: 1.0}
	var half := absf(2.0 * sine * cosine)
	if not is_flat or half < 0.001 or pose.v[SidePose.ASTRIDE] > 0.0:
		return
	for side: int in 2:
		var lower := aside[SideRig.AN + side] * cosine * FLOOR * half
		for joint: int in LEG:
			at[joint + side].y += lower * LEG[joint]
		at[SideRig.TOE + side].y -= (local[SideRig.TOE + side].x - local[SideRig.AN + side].x) * sine * LEVEL_SOLE * half


func _project_all() -> void:
	var v := pose.v
	if v[SidePose.SHIELD] > 0.0:
		_opened = clampf((absf(sine) - 0.75) / 0.25, 0.0, 1.0) * (1.0 - 0.45 * v[SidePose.SLUNG])
	for joint: int in SideRig.JOINT_COUNT:
		var z := _get_aside(SideRig.HA if v[SidePose.SHIELD] > 0.0 and BLADE.has(joint) else joint)
		aside[joint] = z
		var seen := _project(local[joint], z)
		at[joint] = Vector2(seen.x, seen.y)
		depth[joint] = seen.z
	_stand_on_floor()


## How far the hands that hold a prop are from where they should: more than
## a hair means arms too short for it.
func get_hold_miss() -> float:
	var farthest := 0.0
	for side: int in 2:
		if held != null and held.hands[side] != null:
			farthest = maxf(farthest, _with_aside(SideRig.HA + side).distance_to(held.hands[side].at))
	return farthest


func _get_aside(joint: int) -> float:
	if _crossed.has(joint):
		return _crossed[joint]
	var v := pose.v
	var duo := v[SidePose.DUO]
	var z: float = body.depth[joint] + _spread.get(joint, 0.0)
	if duo > 0.0 and CLASP.has(joint):
		z += (CLASP[joint] - z) * duo
	if is_flat and body.wide[joint] != SideBody.NONE:
		z += (_wide_of(joint) - body.depth[joint]) * absf(sine) * (1.0 - _get_clasped(joint))
		if body.tuck[joint] != 0.0 and front == null:
			z -= body.tuck[joint] * (sine if sine > 0.0 else -0.55 * sine) * clampf((v[SidePose.L + (joint - SideRig.SH) % 2] - 30.0) / 60.0, 0.0, 1.0)
	if grab > 0.0:
		z += _held_depth(joint) * grab * absf(sine)
	if is_flat and sine < 0.0 and body.show_behind[joint] != 0.0:
		# From behind, a hand swung ahead opens a little, or it vanishes.
		var side := (joint - SideRig.SH) % 2
		z += body.show_behind[joint] * clampf((v[SidePose.L + side] - 35.0) / 50.0, 0.0, 1.0) * -sine
	if v[SidePose.SHIELD] > 0.0 and joint >= SideRig.SH and joint < SideRig.BUTT:
		var pair := (joint - SideRig.SH) % 2
		if joint >= SideRig.WR and is_flat and body.wide[joint] != SideBody.NONE:
			# A hand before the body is not pushed out again.
			var own: float = (body.depth[joint] + _spread.get(joint, 0.0)) / body.depth[SideRig.SH + pair]
			z -= (_wide_of(joint) - body.depth[joint]) * absf(sine) * (1.0 - clampf(own, 0.0, 1.0))
		var out: float = HELD_OUT.get(joint - pair, 0.0) * _opened + STAGGER.get(joint - pair, 0.0) * v[SidePose.APART]
		z += out if pair == SideRig.NEAR else -out
	if is_flat and (v[SidePose.HOLD] <= 0.0 or v[SidePose.LOOSE] > 0.0):
		z = _bring_to_page(joint, z)
	return z


# Hands that hold a book or a letter are at its two edges, those with a bowl
# and chopsticks before the mouth.
func _bring_to_page(joint: int, z: float) -> float:
	const FOLLOWS: Dictionary[int, float] = {SideRig.WR: 0.8, SideRig.HA: 1.0, SideRig.FI: 1.0}
	const THERE: float = 0.7 ## All the way from this turn on.
	const DRAWN_IN: float = 6.0 ## Half turned: the far leaf stands up to the reader.
	var pair := (joint - SideRig.SH) % 2
	var prop := int(pose.v[SidePose.PROP])
	if joint < SideRig.SH or not FOLLOWS.has(joint - pair):
		return z
	if prop == SideProps.Held.RICE:
		var place: float = SideMeal.ASIDE[pair] * body.arm_scale
		return lerpf(z, place, FOLLOWS[joint - pair] * minf(absf(sine) / THERE, 1.0))
	if not SideReading.is_read(prop):
		return z
	var edge := SideReading.get_half_width(prop) * body.arm_scale
	if pair == SideRig.FAR:
		edge = -(edge - DRAWN_IN * absf(cosine) * body.arm_scale)
	return lerpf(z, edge, FOLLOWS[joint - pair] * minf(absf(sine) / THERE, 1.0))


# Not for hands that meet, lie on the face or hold a weapon together.
func _draw_in_far_arm() -> void:
	const SHRINK: float = 0.18
	const CLOSER: float = 0.3
	const FROM: float = 0.3
	const FULL: float = 0.45
	const FADE: float = 6.0
	const HANDS_APART: float = 6.0
	const HEAD_APART: float = 12.0
	if not is_flat or cosine <= 0.0 or pose.v[SidePose.BOW] > 0.0 or (held != null and held.hands[SideRig.FAR] != null):
		return
	var hand := at[SideRig.HA_B]
	var weight := clampf(inverse_lerp(FROM, FULL, sine * cosine), 0.0, 1.0)
	# Swinging arms pass each other twice a stride: the far one stays as it is.
	var is_swinging := pose.v[SidePose.SWING] > 0.0 and pose.v[SidePose.HOLD] <= 0.0 and pose.v[SidePose.DUO] <= 0.0
	if not is_swinging:
		weight *= clampf((hand.distance_to(at[SideRig.HA]) - HANDS_APART) / FADE, 0.0, 1.0)
		weight *= clampf((hand.distance_to(at[SideRig.NECK] - Vector2(0.0, 10.0)) - HEAD_APART) / FADE, 0.0, 1.0)
	if weight <= 0.0:
		return
	var shoulder := at[SideRig.SH_B]
	var size := 1.0 - SHRINK * weight
	var root := Vector2(lerpf(shoulder.x, at[SideRig.NECK].x, CLOSER * weight), shoulder.y)
	far_arm = Transform2D(0.0, Vector2(size, size), 0.0, root - shoulder * size)
	for joint: int in FAR_ARM:
		at[joint] = far_arm * at[joint]
	for joint: int in [SideRig.MOUTH, SideRig.HILT, SideRig.SCABBARD_END]:
		at[joint] += (at[SideRig.HA_B] - hand) * grab


func _wide_of(joint: int) -> float:
	if front != null and joint >= SideRig.EL and joint < SideRig.HIP:
		var side := (joint - SideRig.SH) % 2
		return front.get_aside(joint - side, side, _get_open_wide(joint))
	return _get_open_wide(joint)


# With the arms open.
func _get_open_wide(joint: int) -> float:
	var v := pose.v
	var gait := v[SidePose.FEM]
	if gait > 0.0:
		var soft := (body.run if gait > 1.0 else body.walk)[joint]
		if soft != SideBody.NONE:
			return 15.4 * signf(soft) if gait > 1.0 and sine < 0.0 and ARM_ENDS.has(joint) else soft
	if joint >= SideRig.SH and body.narrow[joint] != SideBody.NONE:
		var together := v[SidePose.IN + (joint - SideRig.SH) % 2]
		return lerpf(body.wide[joint], body.narrow[joint], together)
	if joint == SideRig.KN or joint == SideRig.KN_B:
		return body.wide[joint] * (1.0 - 0.32 * v[SidePose.KNEE])
	return body.wide[joint]


# Arms that hold a staff together know themselves how far out they are.
func _get_clasped(joint: int) -> float:
	var v := pose.v
	return v[SidePose.TWO] if int(v[SidePose.HOLD]) == SideShaft.STAFF and joint >= SideRig.EL and joint < SideRig.HIP else 0.0


# How far the scabbard hand is moved to where the scabbard is.
func _held_depth(joint: int) -> float:
	var axis := body.wide[SideRig.MOUTH] + (body.wide[SideRig.SCABBARD_END] - body.wide[SideRig.MOUTH]) * (2.0 + GRIP_BELOW) / (SideRig.SCABBARD * get_blade_scale())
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
	return ahead * (1.0 + sine) + (behind - body.wide[joint]) * -sine
