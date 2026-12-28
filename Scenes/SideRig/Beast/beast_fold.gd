class_name BeastFold
extends RefCounted
## Folds a solved BeastLeg for sitting and lying: the hind leg with its
## stifle ahead and the cannon flat on the ground, the foreleg kneeling or
## stretched out. On the way down the foot stays on the ground and slides to
## its place, so no leg ever hangs in the air.

## How a kneeling foreleg turns its foot under.
const _KNEEL_TURN: float = 2.35


static func fold(leg: BeastLeg, frame: BeastFrame, limb: BeastKind.Limb) -> void:
	var v := frame.pose.v
	var weight := v[BeastPose.FOLD_HIND if leg.is_hind else BeastPose.FOLD_FORE]
	if weight <= 0.0:
		return
	if leg.is_hind:
		_fold_hind(leg, frame, limb, weight)
		return
	# A shoulder does not sink into the ground.
	leg.root.y = minf(leg.root.y, -limb.radii[0] - 1.5)
	if v[BeastPose.OUT_B if leg.is_far else BeastPose.OUT] > 0.5:
		_stretch_out(leg, frame, limb, weight)
	else:
		_kneel(leg, frame, limb, weight)


static func _fold_hind(leg: BeastLeg, frame: BeastFrame, limb: BeastKind.Limb, weight: float) -> void:
	var kind := frame.kind
	var thigh := limb.bones[0]
	var shin := limb.bones[1]
	var cannon := limb.bones[2]
	var up := leg.get_far_up()
	var turn := -0.55 if kind.is_hoofed else 0.0
	var stifle := BeastCurve.hang(leg.root, thigh, frame.pose.v[BeastPose.FOLD_THIGH] + (0.12 if leg.is_far else 0.0))
	if stifle.y > -limb.radii[1] * 1.05:
		stifle = _lay(leg.root, thigh, -limb.radii[1] * 1.05, 1.0)
	var hock := _lay(stifle, shin, -limb.radii[3] - 0.9 - up, -1.0)
	var ankle := _lay(hock, cannon, -_get_sole(kind, limb, turn) - up, 1.0)
	if weight < 1.0:
		var angle := lerpf(BeastCurve.hang_angle(leg.root, leg.upper), BeastCurve.hang_angle(leg.root, stifle), weight)
		stifle = BeastCurve.hang(leg.root, thigh, angle)
		turn = lerpf(leg.turn, turn, weight)
		ankle = Vector2(lerpf(leg.ankle.x, ankle.x, weight), lerpf(leg.ankle.y, -_get_sole(kind, limb, turn) - up, weight))
		var nearest := absf(shin - cannon) + 1.5
		if stifle.distance_to(ankle) < nearest:
			var high := ankle.y - stifle.y
			ankle.x = stifle.x + (-1.0 if ankle.x < stifle.x else 1.0) * sqrt(maxf(0.0, nearest * nearest - high * high))
		var bent := BeastCurve.joint(stifle, ankle, shin, cannon, -1.0)
		hock = Vector2(bent.x, minf(bent.y, hock.y))
	leg.upper = stifle
	leg.lower = hock
	leg.ankle = ankle
	_turn_foot(leg, limb, turn)


# Forelegs flat ahead, the paws walking out to their place.
static func _stretch_out(leg: BeastLeg, frame: BeastFrame, limb: BeastKind.Limb, weight: float) -> void:
	var kind := frame.kind
	var length := limb.bones[0] + limb.bones[1]
	var down := _get_low_elbow(leg, frame, limb)
	var elbow := leg.upper.lerp(down, weight)
	var turn := lerpf(leg.turn, -0.5 if kind.is_hoofed else 0.0, weight)
	var early := minf(1.0, weight * 2.2)
	var ankle := Vector2(
		lerpf(leg.ankle.x, down.x + length * 0.99, smoothstep(0.0, 1.0, early) * 0.75 + 0.25 * weight),
		lerpf(leg.ankle.y, -_get_sole(kind, limb, turn) - leg.get_far_up(), weight) - 2.5 * kind.unit * sin(PI * early))
	var high := ankle.y - elbow.y
	ankle.x = minf(ankle.x, elbow.x + sqrt(maxf(1.0, pow(length * 0.995, 2.0) - high * high)))
	leg.upper = elbow
	leg.lower = BeastCurve.joint(elbow, ankle, limb.bones[0], limb.bones[1], 1.0)
	leg.ankle = ankle
	_turn_foot(leg, limb, turn)


# The wrist goes down ahead of the elbow, the foot folds back under it.
static func _kneel(leg: BeastLeg, frame: BeastFrame, limb: BeastKind.Limb, weight: float) -> void:
	const TRIES: int = 8
	const UPRIGHT: float = 0.3
	var kind := frame.kind
	var forearm := limb.bones[0]
	var cannon := limb.bones[1]
	var up := leg.get_far_up()
	var down := _get_low_elbow(leg, frame, limb)
	var knee := _lay(down, forearm, -limb.radii[3] * 1.15 - 0.7 - up, 1.0)
	var foot := _lay(knee, cannon, -maxf(limb.radii[3] + 1.2, _get_sole(kind, limb, _KNEEL_TURN)) - up, -1.0)
	var elbow := leg.upper.lerp(down, weight)
	var ankle := Vector2(lerpf(leg.ankle.x, foot.x, weight), leg.ankle.y)
	var wrist := leg.lower
	var turn := leg.turn
	for _try: int in TRIES:
		ankle.y = -_get_sole(kind, limb, turn) - up
		if weight <= 0.02:
			ankle.y = lerpf(leg.ankle.y, 0.0, weight) + weight * ankle.y
		var ahead := BeastCurve.joint(elbow, ankle, forearm, cannon, 1.0)
		var behind := BeastCurve.joint(elbow, ankle, forearm, cannon, -1.0)
		wrist = ahead if ahead.x + ahead.y > behind.x + behind.y else behind
		if wrist.y > knee.y:
			var high := knee.y - elbow.y
			wrist = Vector2(elbow.x + sqrt(maxf(1.0, forearm * forearm - high * high)), knee.y)
		var lean := atan2(wrist.x - ankle.x, ankle.y - wrist.y)
		turn = lerpf(turn, clampf((lean - UPRIGHT) * (_KNEEL_TURN / (PI / 2.0 - UPRIGHT)), 0.0, _KNEEL_TURN), 0.6)
	leg.upper = elbow
	leg.lower = wrist
	leg.ankle = BeastCurve.hang(wrist, cannon, BeastCurve.hang_angle(wrist, ankle))
	_turn_foot(leg, limb, turn)


static func _get_low_elbow(leg: BeastLeg, frame: BeastFrame, limb: BeastKind.Limb) -> Vector2:
	return Vector2(frame.elbow.x + (2.0 * frame.kind.unit if leg.is_far else 0.0), minf(frame.elbow.y, -limb.radii[1] * 0.95))


static func _turn_foot(leg: BeastLeg, limb: BeastKind.Limb, turn: float) -> void:
	leg.turn = turn
	leg.toe = leg.ankle + limb.foot.rotated(turn)


# From `from` to the height `y`, a bone of `length` ahead (`way` 1) or back.
static func _lay(from: Vector2, length: float, y: float, way: float) -> Vector2:
	var high := clampf(y - from.y, -length * 0.96, length * 0.96)
	return from + Vector2(way * sqrt(length * length - high * high), high)


# From the ankle to the lowest point of a foot turned like this.
static func _get_sole(kind: BeastKind, limb: BeastKind.Limb, turn: float) -> float:
	var sole := limb.foot.x * sin(turn) + limb.foot.y * cos(turn)
	return sole + (maxf(-4.4 * sin(turn), 5.4 * sin(turn)) * limb.paw if kind.is_hoofed else 0.0)
