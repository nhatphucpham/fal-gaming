class_name SideGait
extends RefCounted
## Walking, running and sprinting as poses of a step `phase` (whole steps of
## the near foot), so distance drives the feet and the standing foot never
## slides. Steps are at the clips' size, a body stretches them. This is how
## a woman goes; other manners extend it. `effort` goes from an easy run (0)
## to a full sprint (1). Arms swing against the legs on one beat, elbows
## easy, forearm and wrist a little late.
## [codeblock]
## phase += travelled / (body.gait.get_run_stride(effort) * body.leg_scale)
## var pose := body.gait.make_run(phase, effort, 0.0)
## [/codeblock]

## The clips' own; bodies scale the whole step.
const ANKLE: float = 3.4
const WALK_LAG: float = 1.732
const RUN_LAG: float = 1.108
## Share of a run step with the foot down; the walk's share, and when its
## heel lifts.
const RUN_DOWN: float = 0.34
const WALK_DOWN: float = 0.6
const HEEL_UP: float = 0.37
## Swinging feet: [phase, x, lift, toe drop].
const GLIDE: Array[Vector4] = [Vector4(RUN_DOWN, -17.9, 3.6, 38), Vector4(0.47, -21.5, 9.4, 58), Vector4(0.61, -11.5, 10.4, 44), Vector4(0.75, 4, 6.2, 14), Vector4(0.88, 13.4, 2.6, -5), Vector4(1, 10.7, 0, -6)]
const DASH: Array[Vector4] = [Vector4(RUN_DOWN, -26, 6, 52), Vector4(0.46, -31, 15.5, 80), Vector4(0.6, -17, 18, 62), Vector4(0.74, 9, 13.5, 20), Vector4(0.87, 25, 6.5, -8), Vector4(1, 18, 0, -9)]
const WALK_SWING: Array[Vector4] = [Vector4(WALK_DOWN, 0, 0, 0), Vector4(0.7, -11.5, 7.2, 54), Vector4(0.8, 3, 4.2, 16), Vector4(0.91, 15.6, 2.2, -11), Vector4(1, 0, 0, 0)]


## How long a creeping step is beside a walk's.
const SNEAK_SHARE: float = 0.72
## The same of a limp, and how far a crawl goes with both knees.
const LIMP_SHARE: float = 0.62
## The same of who carries somebody.
const CARRY_SHARE: float = 0.78
const CRAWL_STRIDE: float = 30.0

## Length of a whole walking step.
var walk_stride: float = 54.0
## The swinging foot of a walk; its ends come from the ground.
var walk_swing: Array[Vector4] = WALK_SWING
## The swinging foot of an easy run.
var glide: Array[Vector4] = GLIDE
## Where a running foot lands, how far it then goes back on the ground, and
## how high its toe is on landing; easy run (x) and sprint (y).
var run_ahead := Vector2(10.7, 18.0)
var run_back := Vector2(28.6, 44.0)
var run_heel := Vector2(6.0, 9.0)


func get_run_stride(effort: float) -> float:
	return lerpf(run_back.x, run_back.y, effort) / RUN_DOWN


func get_skip_stride() -> float:
	return get_run_stride(0.0)


## A step and a hop on each foot in turn. Grown people run instead.
func make_skip(phase: float) -> SidePose:
	return make_run(phase, 0.0, 0.0)


func make_walk(phase: float) -> SidePose:
	var pose := _start_walk(phase)
	var v := pose.v
	var swing := TAU * phase - WALK_LAG
	for side: int in 2:
		var at := swing + PI * side
		v[SidePose.U + side] = -4.0 + 18.0 * sin(at)
		v[SidePose.L + side] = v[SidePose.U + side] + 13.0 + 8.0 * sin(at - 0.6)
		v[SidePose.W + side] = -9.0 * cos(at - 0.7)
		v[SidePose.OPEN + side] = 0.65
	return pose


## A walk bent low, with short steps.
func make_sneak(phase: float) -> SidePose:
	const FIELDS: Dictionary[int, float] = {SidePose.HY: -4.2, SidePose.SP: 16.0, SidePose.BD: 7.0, SidePose.HD: 6.0}
	var pose := make_walk(phase)
	for field: int in FIELDS:
		pose.v[field] += FIELDS[field]
	for side: int in 2:
		pose.v[SidePose.FOOT_X + side] *= SNEAK_SHARE
		# Bent arms that hardly swing.
		var bend := pose.v[SidePose.L + side] - pose.v[SidePose.U + side]
		pose.v[SidePose.U + side] = 4.5 + 0.46 * pose.v[SidePose.U + side]
		pose.v[SidePose.L + side] = pose.v[SidePose.U + side] + 12.0 + 0.75 * bend
	return pose


## The near leg is hurt: it is drawn after stiff and low, the body sinks over
## it, and the hand holds the thigh.
func make_limp(phase: float) -> SidePose:
	const LEANS: Dictionary[int, float] = {SidePose.HY: -2.6, SidePose.SP: 11.0, SidePose.BD: 5.0, SidePose.HD: 2.0}
	const SINKS: float = 4.2
	const HURT_LIFT: float = 0.35
	var pose := make_walk(phase)
	var v := pose.v
	for field: int in LEANS:
		v[field] += LEANS[field]
	# 1 while all the weight is on the hurt leg.
	var part := fposmod(phase, 1.0)
	var share := sin(PI * part / WALK_DOWN) if part < WALK_DOWN else 0.0
	v[SidePose.HY] -= SINKS * share
	v[SidePose.SP] += 6.0 * share
	v[SidePose.HD] -= 5.0 * share
	for side: int in 2:
		v[SidePose.FOOT_X + side] *= LIMP_SHARE
	v[SidePose.FOOT_Y] *= HURT_LIFT
	v[SidePose.FOOT_A] *= HURT_LIFT
	v[SidePose.U] = 2.0 + 5.0 * share
	v[SidePose.L] = 34.0
	v[SidePose.OPEN] = 0.5
	v[SidePose.U_B] = 0.5 * v[SidePose.U_B] + 10.0 * share
	v[SidePose.L_B] = v[SidePose.U_B] + 26.0
	return pose


## Bent under somebody on the back, whose thighs both hands hold.
func make_carry(phase: float) -> SidePose:
	const LEANS: Dictionary[int, float] = {SidePose.HX: -3.0, SidePose.HY: -3.6, SidePose.SP: 24.0, SidePose.BD: 9.0, SidePose.HD: -18.0}
	const ARM := Vector2(-34.0, 6.0)
	var pose := make_walk(phase)
	var v := pose.v
	for field: int in LEANS:
		v[field] += LEANS[field]
	for side: int in 2:
		v[SidePose.FOOT_X + side] *= CARRY_SHARE
		v[SidePose.U + side] = ARM.x
		v[SidePose.L + side] = ARM.y
		v[SidePose.W + side] = 30.0
		v[SidePose.OPEN + side] = 0.4
	return pose


## On hands and knees: a hand goes with the knee of the other side.
func make_crawl(phase: float) -> SidePose:
	const DOWN: float = 0.62
	const KNEE_BEHIND: float = -21.5
	const LIFT: float = 3.0
	const ARM: float = 29.0
	var pose := SidePose.new()
	var v := pose.v
	for side: int in 2:
		for limb: int in 2:
			var part := fposmod(phase + 0.5 * side + 0.5 * limb, 1.0)
			var is_down := part < DOWN
			var swing := (part - DOWN) / (1.0 - DOWN)
			var reach := CRAWL_STRIDE * DOWN * 0.5
			var x := lerpf(reach, -reach, part / DOWN) if is_down else lerpf(-reach, reach, smoothstep(0.0, 1.0, swing))
			var up := 0.0 if is_down else sin(PI * swing)
			if limb == 0:
				v[SidePose.FOOT_X + side] = KNEE_BEHIND + x
				v[SidePose.FOOT_Y + side] = 0.8 + LIFT * 0.6 * up
				v[SidePose.FOOT_A + side] = 160.0
			else:
				var angle := rad_to_deg(asin(clampf(x / ARM, -0.9, 0.9)))
				v[SidePose.U + side] = angle - 12.0 - 16.0 * up
				v[SidePose.L + side] = angle + 12.0 + 26.0 * up
				v[SidePose.W + side] = 60.0
				v[SidePose.OPEN + side] = 0.9
	var beat := sin(TAU * phase * 2.0)
	v[SidePose.HX] = 0.0
	v[SidePose.HY] = 25.2 + 0.7 * beat
	v[SidePose.SP] = 74.0 + 1.5 * beat
	v[SidePose.BD] = 6.0
	v[SidePose.HD] = -34.0
	v[SidePose.TW] = 0.35 * sin(TAU * phase)
	return pose


## The same walk on the spot, seen from the front (`aim` 90) or back (-90).
func make_walk_facing(phase: float, aim: float) -> SidePose:
	var pose := _start_walk(phase)
	_swing_together(pose, sin(TAU * phase - WALK_LAG), Vector4(-4, 20, 5, 24), 0.6)
	_face(pose, aim)
	pose.v[SidePose.HZ] = 0.6 * 1.5 * cos(TAU * (phase - 0.28))
	return pose


## `low`: how far down it crouches to push off, 0..1.
func make_run(phase: float, effort: float, low: float) -> SidePose:
	var pose := SidePose.new()
	var v := pose.v
	var swing := TAU * phase - RUN_LAG
	for side: int in 2:
		_place_run_foot(pose, side, fposmod(phase + 0.5 * side, 1.0), effort)
		var at := swing + PI * side
		v[SidePose.U + side] = lerpf(-8.0 + 20.0 * sin(at), -12.0 + 54.0 * sin(at), effort)
		v[SidePose.L + side] = v[SidePose.U + side] + lerpf(40.0 + 14.0 * sin(at - 0.55), 56.0 + 24.0 * sin(at - 0.4), effort)
		v[SidePose.W + side] = -10.0 * cos(at - 0.7)
		v[SidePose.OPEN + side] = lerpf(0.6, 0.25, effort)
	v[SidePose.FEM] = 2.0
	v[SidePose.MOOD] = 1.0 if effort > 0.25 or low > 0.5 else 0.0
	v[SidePose.TW] = lerpf(0.7, 0.95, effort) * sin(swing)
	v[SidePose.SC] = lerpf(6.0, 13.0, effort)
	# Hips ahead of the feet, so the legs lean with the body.
	v[SidePose.HX] = 5.0 * effort + 2.5 * low
	v[SidePose.HY] = lerpf(49.15, 46.0, effort) - 4.4 * low
	v[SidePose.Y] = lerpf(0.8, 1.7, effort) * (1.0 - cos(TAU * (phase - RUN_DOWN / 2.0) * 2.0))
	v[SidePose.SP] = lerpf(5.0, 27.0, effort) + 11.0 * low
	v[SidePose.BD] = lerpf(2.0, 7.0, effort) + 3.0 * low
	v[SidePose.HD] = lerpf(-3.0, -19.0, effort) - 6.0 * low
	v[SidePose.GHOST] = 1.0 if effort > 0.85 else 0.0
	v[SidePose.RUSH] = effort
	return pose


func make_run_facing(phase: float, aim: float) -> SidePose:
	var pose := SidePose.new()
	var v := pose.v
	var beat := sin(TAU * phase - RUN_LAG)
	for side: int in 2:
		_place_run_foot(pose, side, fposmod(phase + 0.5 * side, 1.0), 0.0)
	_swing_together(pose, beat, Vector4(-8, 32, 38, 40), 0.45)
	_face(pose, aim)
	var stance := cos(TAU * (phase - RUN_DOWN / 2.0))
	v[SidePose.FEM] = 2.0
	v[SidePose.HY] = 49.15
	v[SidePose.Y] = 0.8 - 0.8 * cos(TAU * (phase - RUN_DOWN / 2.0) * 2.0)
	v[SidePose.SP] = 7.0
	v[SidePose.BD] = 2.0
	v[SidePose.HD] = -4.0
	v[SidePose.SC] = 6.0
	v[SidePose.TW] = 0.8 * beat
	v[SidePose.SWAY] = 0.7 * stance
	v[SidePose.ROLL] = 0.025 * stance
	v[SidePose.HZ] = 0.6 * 1.1 * stance
	if aim < 0.0:
		# From behind the forearm stays down longer, or only a hand shows.
		for side: int in 2:
			v[SidePose.L + side] -= 12.0 * sin(PI * clampf(v[SidePose.L + side] / 100.0, 0.0, 1.0))
	return pose


func _start_walk(phase: float) -> SidePose:
	var pose := SidePose.new()
	var v := pose.v
	_place_walk_feet(pose, phase, -1.8)
	# Lowest with both feet down, highest passing over the standing leg,
	# which is almost straight, unlike in a run.
	var dip := TAU * (phase - 0.02) * 2.0
	var stance := cos(TAU * phase - WALK_LAG)
	v[SidePose.FEM] = 1.0
	v[SidePose.HY] = 49.4 - 1.05 * cos(dip) - 0.2 * cos(dip * 2.0)
	v[SidePose.SP] = 0.5
	v[SidePose.BD] = -1.5
	v[SidePose.HD] = 1.0
	v[SidePose.SC] = 2.0 * sin(TAU * phase)
	v[SidePose.TW] = 0.3 * sin(TAU * phase - WALK_LAG)
	v[SidePose.SWAY] = stance
	v[SidePose.ROLL] = 0.03 * stance
	return pose


func _place_walk_feet(pose: SidePose, phase: float, ahead: float = 0.0) -> void:
	for side: int in 2:
		var foot := _walk_foot(fposmod(phase + 0.5 * side, 1.0))
		pose.v[SidePose.FOOT_X + side] = foot.x + ahead
		pose.v[SidePose.FOOT_Y + side] = foot.y
		pose.v[SidePose.FOOT_A + side] = foot.z


# Both arms on one beat, seen from the front: `swing` is upper arm base and
# swing, then forearm base and swing.
func _swing_together(pose: SidePose, beat: float, swing: Vector4, open: float) -> void:
	for side: int in 2:
		var way := beat if side == SideRig.NEAR else -beat
		pose.v[SidePose.U + side] = swing.x + swing.y * way
		pose.v[SidePose.L + side] = swing.z + swing.w * way
		pose.v[SidePose.OPEN + side] = open


func _face(pose: SidePose, aim: float) -> void:
	pose.v[SidePose.AIM] = aim
	pose.v[SidePose.IN_PLACE] = 1.0


# The side view's gait on the spot, hips over the standing leg.
func _turn(pose: SidePose, phase: float, aim: float, hip: float) -> SidePose:
	_face(pose, aim)
	pose.v[SidePose.HZ] = hip * sin(TAU * (phase - 0.05))
	return pose


func _place_run_foot(pose: SidePose, side: int, u: float, effort: float) -> void:
	var foot := _run_foot(u, glide, run_ahead.x, run_back.x, run_heel.x).lerp(_run_foot(u, DASH, run_ahead.y, run_back.y, run_heel.y), effort)
	pose.v[SidePose.FOOT_X + side] = foot.x
	pose.v[SidePose.FOOT_Y + side] = foot.y
	pose.v[SidePose.FOOT_A + side] = foot.z


# On the ground the foot goes back exactly as fast as the body goes ahead.
func _run_foot(u: float, swing: Array[Vector4], ahead: float, back: float, heel: float) -> Vector3:
	if u >= RUN_DOWN:
		return _glide(swing, u, Vector3.INF, Vector3.INF)
	var t := u / RUN_DOWN
	var up := clampf((t - 0.55) / 0.45, 0.0, 1.0)
	var toe := swing[0].w * pow(up, 1.4) if up > 0.0 else (-heel * (1.0 - t / 0.3) if t < 0.3 else 0.0)
	return Vector3(ahead - back * t, swing[0].z * up * up, toe)


# Heel first, then the whole sole, then up over the toes; the point that
# carries never moves.
func _roll_foot(u: float) -> Vector3:
	var toe := 0.0
	if u < 0.09:
		toe = -17.0 * pow(1.0 - u / 0.09, 1.5)
	elif u > HEEL_UP:
		toe = 50.0 * pow((u - HEEL_UP) / (WALK_DOWN - HEEL_UP), 2.1)
	var turned := deg_to_rad(toe)
	var pivot := -2.6 if toe < 0.0 else 7.6
	return Vector3(14.9 - walk_stride * u + pivot - (pivot * cos(turned) - ANKLE * sin(turned)), pivot * sin(turned) + ANKLE * cos(turned) - ANKLE, toe)


func _walk_foot(u: float) -> Vector3:
	const STEP: float = 0.002
	if u <= WALK_DOWN:
		return _roll_foot(u)
	var lift := _roll_foot(WALK_DOWN)
	var land := _roll_foot(0.0)
	var path := walk_swing.duplicate()
	path[0] = Vector4(WALK_DOWN, lift.x, lift.y, lift.z)
	path[4] = Vector4(1.0, land.x, land.y, land.z)
	return _glide(path, u, (lift - _roll_foot(WALK_DOWN - STEP)) / STEP, (_roll_foot(STEP) - land) / STEP)


# A smooth curve through `path`; the end speeds when given (not INF) join it
# to the foot on the ground.
func _glide(path: Array[Vector4], u: float, first_speed: Vector3, last_speed: Vector3) -> Vector3:
	var i := 1
	while i < path.size() - 1 and path[i].x < u:
		i += 1
	var a := path[i - 1]
	var b := path[i]
	var span := b.x - a.x
	var t := (u - a.x) / span
	var speed_a := _slope(path[maxi(0, i - 2)], b) if i > 1 or first_speed == Vector3.INF else first_speed
	var speed_b := _slope(a, path[mini(path.size() - 1, i + 1)]) if i < path.size() - 1 or last_speed == Vector3.INF else last_speed
	return _hermite(_point(a), _point(b), speed_a * span, speed_b * span, t)


func _hermite(a: Vector3, b: Vector3, speed_a: Vector3, speed_b: Vector3, t: float) -> Vector3:
	var t2 := t * t
	var t3 := t2 * t
	return a * (2.0 * t3 - 3.0 * t2 + 1.0) + speed_a * (t3 - 2.0 * t2 + t) + b * (3.0 * t2 - 2.0 * t3) + speed_b * (t3 - t2)


func _slope(a: Vector4, b: Vector4) -> Vector3:
	return (_point(b) - _point(a)) / (b.x - a.x)


func _point(entry: Vector4) -> Vector3:
	return Vector3(entry.y, entry.z, entry.w)
