class_name BeastLeg
extends RefCounted
## One leg of a BeastFrame: where its joints are when its foot is asked to
## stand, swing or fold. Hips and the tops of the shoulder blades are fixed
## in the body, bones keep their length, and a planted foot does not move.

var is_hind: bool
var is_far: bool
## Hip or shoulder, stifle or elbow, hock or wrist, ankle, toe.
var root: Vector2
var upper: Vector2
var lower: Vector2
var ankle: Vector2
var toe: Vector2
## How the foot is turned; 0 stands flat.
var turn: float
## Hind legs: the seat bone, where the rump is roundest.
var seat: Vector2

var _frame: BeastFrame
var _kind: BeastKind
var _limb: BeastKind.Limb
var _side: int


func _init(frame: BeastFrame, index: int) -> void:
	_frame = frame
	_kind = frame.kind
	is_hind = index < BeastFrame.FORE
	_side = index % 2
	is_far = _side == 1
	_limb = _kind.hind if is_hind else _kind.fore
	_plant(index)
	BeastFold.fold(self, frame, _limb)
	_frame = null


func get_limb() -> BeastKind.Limb:
	return _limb


func get_far_up() -> float:
	return _kind.far_up if is_far else 0.0


func _plant(index: int) -> void:
	var v := _frame.pose.v
	var unit := _kind.unit
	turn = v[BeastPose.FOOT_TURN + index]
	var lift := v[BeastPose.FOOT_Y + index] * unit
	var home := (_kind.hip.x if is_hind else _kind.elbow.x) + _limb.offset + (_kind.gap if is_far else 0.0)
	home += v[BeastPose.STAGGER] * _limb.spread * (0.5 if is_far else -0.5)
	# A foot turned down stands on its tip.
	var tip := 5.4 * _limb.paw * minf(1.0, maxf(0.0, turn) * 4.0)
	toe = Vector2(home + v[BeastPose.FOOT_X + index] * unit + tip * (1.0 - cos(turn)), -lift - get_far_up() - tip * sin(maxf(0.0, turn)))
	ankle = toe + (-_limb.foot).rotated(turn)
	var fold := minf(1.0, lift / (7.0 * unit) + maxf(0.0, turn - 0.35) * 1.2)
	if is_hind:
		_solve_hind(fold)
	elif _limb.upper_arm > 0.0:
		_solve_clawed_fore(fold)
	else:
		_solve_hoofed_fore(fold)


# The elbow slides a little with the foot, deep in the body.
func _solve_hoofed_fore(fold: float) -> void:
	var unit := _kind.unit
	var at := _frame.elbow
	var forearm := _limb.bones[0]
	var cannon := _limb.bones[1]
	var length := (forearm + cannon) * 0.994
	var ahead := ankle.x - at.x
	var elbow := Vector2(at.x + clampf(ahead * 0.4, -9.0 * unit, 9.0 * unit), at.y)
	var across := ankle.x - elbow.x
	var needed := ankle.y - sqrt(maxf(0.0, length * length - across * across))
	elbow.y = lerpf(clampf(needed, at.y - 5.0 * unit, at.y + 11.0 * unit), at.y + 0.5 * unit, fold)
	if needed > elbow.y + 0.01:
		elbow.y = maxf(elbow.y, minf(needed, at.y + 16.0 * unit))
	elbow.y = minf(elbow.y, -_kind.elbow_min * unit)
	root = _frame.shoulder + Vector2(_kind.gap * 0.5 if is_far else 0.0, 0.0)
	upper = elbow
	lower = BeastCurve.joint(elbow, ankle, forearm, cannon, 1.0)
	_pull_foot(elbow, forearm + cannon)


# Too far away for its bones: the foot comes along.
func _pull_foot(from: Vector2, length: float) -> void:
	var distance := from.distance_to(ankle)
	if distance > length:
		var reached := from.lerp(ankle, length / distance)
		toe += reached - ankle
		ankle = reached


# Four bones: the shoulder blade swings round its fixed top, the upper arm
# slants back to the elbow, the forearm goes ahead and the foot stands
# nearly upright.
func _solve_clawed_fore(fold: float) -> void:
	const TURN: float = 0.03
	const TRIES: int = 50
	var v := _frame.pose.v
	var arm := _limb.upper_arm
	var forearm := _limb.bones[0]
	var foot := _limb.bones[1]
	var bone := _frame.shoulder - _frame.blade
	var ahead := (ankle.x - _frame.shoulder.x) / -_kind.hip.y
	var top := _frame.blade + Vector2(_kind.gap * 0.5 if is_far else 0.0, 0.0)
	var shoulder := BeastCurve.hang(top, bone.length(), BeastCurve.hang_angle(Vector2.ZERO, bone) + 0.5 * tanh(ahead * 1.9))
	# Standing it leans a little ahead, lifted it bends back; far ahead foot
	# and forearm are one line.
	var lean := 0.2 - 0.75 * maxf(0.0, turn) - 0.5 * minf(0.0, turn) + 0.42 * smoothstep(0.0, 1.0, (ahead - 0.12) / 0.36) * (1.0 - 0.6 * fold)
	var stretch := v[BeastPose.STRETCH + _side]
	if not is_far:
		stretch = maxf(stretch, v[BeastPose.REACH])
	if stretch > 0.0:
		lean = lerpf(lean, BeastCurve.hang_angle(shoulder, ankle) + 0.12, stretch)
	var longest := (arm + forearm) * 0.985
	var wrist := BeastCurve.hang(ankle, -foot, lean)
	for _try: int in TRIES:
		if shoulder.distance_to(wrist) <= longest:
			break
		lean += -TURN if (shoulder.x - ankle.x) * cos(lean) - (shoulder.y - ankle.y) * sin(lean) > 0.0 else TURN
		wrist = BeastCurve.hang(ankle, -foot, lean)
	var distance := shoulder.distance_to(wrist)
	if distance > longest:
		shoulder = shoulder.move_toward(wrist, minf(distance - longest, 15.0 * _kind.unit))
		distance = shoulder.distance_to(wrist)
	if distance > longest:
		var reached := shoulder.lerp(wrist, longest / distance)
		ankle += reached - wrist
		toe += reached - wrist
		wrist = reached
	root = shoulder
	upper = BeastCurve.joint(shoulder, wrist, arm, forearm, -1.0)
	upper.y = minf(upper.y, -_kind.elbow_min * _kind.unit)
	lower = wrist


func _solve_hind(fold: float) -> void:
	const TURN: float = 0.03
	const TRIES: int = 40
	var v := _frame.pose.v
	var unit := _kind.unit
	var thigh := _limb.bones[0]
	var shin := _limb.bones[1]
	var cannon := _limb.bones[2]
	root = _frame.hip + Vector2(_kind.gap * 0.5 if is_far else 0.0, 0.0)
	var hip := root
	var ahead := (ankle.x - hip.x) / _limb.get_length()
	var lean := _limb.cannon + ahead * 0.95 - turn * 0.75
	var hock := BeastCurve.hang(ankle, -cannon, lean)
	for _try: int in TRIES:
		if hip.distance_to(hock) <= (thigh + shin) * 0.985:
			break
		lean += -TURN if (hip.x - ankle.x) * cos(lean) - (hip.y - ankle.y) * sin(lean) > 0.0 else TURN
		hock = BeastCurve.hang(ankle, -cannon, lean)
	var distance := hip.distance_to(hock)
	if distance > thigh + shin:
		var reached := hip.lerp(hock, (thigh + shin) / distance)
		ankle += reached - hock
		toe += reached - hock
		hock = reached
	hock.y = minf(hock.y, -_kind.hock_min)
	var stifle := BeastCurve.joint(hip, hock, thigh, shin, 1.0)
	stifle.y = maxf(stifle.y, hip.y + (5.0 if is_far else -2.0) * unit)
	stifle.y = minf(stifle.y, -_limb.radii[1] * 0.92 - 0.6)
	root.y = minf(hip.y, -_limb.radii[0] * 0.8)
	upper = stifle
	lower = hock
	# Standing and going, the thigh swings quietly below the hip and shin and
	# cannon do the rest; sitting and lying (the hip low) keep the way above.
	var share := smoothstep(0.0, 1.0, (root.y / _kind.hip.y - 0.55) / 0.2) * (1.0 - v[BeastPose.CROUCH])
	if share > 0.0:
		var angle := lerpf(BeastCurve.hang_angle(root, stifle), _find_thigh(ahead, fold), share)
		upper = BeastCurve.hang(root, thigh, angle)
		lower = BeastCurve.joint(upper, ankle, shin, cannon, -1.0)
	var haunch := _limb.radii[0]
	seat = Vector2(root.x, minf(_frame.hip.y, -haunch * 1.16)) + Vector2(-haunch * 0.47, haunch * 0.5).rotated(v[BeastPose.PITCH] - v[BeastPose.BEND])


func _find_thigh(ahead: float, fold: float) -> float:
	const HIGHEST: float = 1.3
	var v := _frame.pose.v
	var lean := 0.35 if _kind.is_hoofed else -0.02
	var bent := 0.3 if _kind.is_hoofed else 0.12
	var wanted := lean + 0.4 * tanh((0.05 + ahead * 1.3 + fold * bent) / 0.4) + v[BeastPose.BEND] * 0.7
	var angle := _search(func(tried: float) -> float: return _cost_of_thigh(tried, wanted, fold), -0.4, HIGHEST)
	var hold := v[BeastPose.THIGH_HOLD + _side]
	if hold > 0.0:
		# In flight it follows a curve of its own, so it never jumps.
		var flying := v[BeastPose.THIGH + _side]
		angle = lerpf(angle, _search(func(tried: float) -> float: return _cost_of_flight(tried, flying), -0.7, HIGHEST), hold)
	return angle


# Near the wanted angle, with the ground in reach and the shin not flat.
func _cost_of_thigh(angle: float, wanted: float, fold: float) -> float:
	var thigh := _limb.bones[0]
	var shin := _limb.bones[1]
	var cannon := _limb.bones[2]
	var stifle := BeastCurve.hang(root, thigh, angle)
	var distance := stifle.distance_to(ankle)
	var missed := maxf(0.0, maxf(distance - (shin + cannon) * 0.985, (shin + cannon) * 0.6 - distance)) / thigh
	var flat := maxf(0.0, 0.5 - (BeastCurve.joint(stifle, ankle, shin, cannon, -1.0).y - stifle.y) / shin)
	var back := maxf(0.0, -angle)
	return (angle - wanted) * (angle - wanted) + 400.0 * missed * missed + 0.7 * flat * flat + (0.3 + 8.0 * fold) * back * back


func _cost_of_flight(angle: float, wanted: float) -> float:
	var length := _limb.bones[1] + _limb.bones[2]
	var distance := BeastCurve.hang(root, _limb.bones[0], angle).distance_to(ankle)
	var missed := maxf(0.0, maxf(distance - length * 0.985, length * 0.36 - distance)) / _limb.bones[0]
	return (angle - wanted) * (angle - wanted) + 60.0 * missed * missed


# The cheapest angle: wide steps first, then ever finer ones round the best.
static func _search(cost: Callable, from: float, to: float) -> float:
	const STEPS: PackedFloat32Array = [0.1, 0.02, 0.004]
	var best := from
	var least := INF
	for step: float in STEPS:
		var middle := best
		var low := from if step == STEPS[0] else maxf(from, middle - step * 5.0)
		var high := to if step == STEPS[0] else minf(to, middle + step * 5.0)
		for index: int in roundi((high - low) / step) + 1:
			var angle := low + index * step
			var price: float = cost.call(angle)
			if price < least:
				least = price
				best = angle
	return best
