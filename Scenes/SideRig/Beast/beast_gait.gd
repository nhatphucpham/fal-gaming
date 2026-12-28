class_name BeastGait
extends RefCounted
## How four-legged animals go: walk, trot, gallop and the hunter's creep, as
## a pose for any moment of the stride. Every leg has its own turn in it, and
## a foot on the ground goes back exactly as fast as the body goes ahead.
## Clawed kinds gallop in bounds: both hind feet push, the body flies
## stretched out, and the back rounds until the hind feet pass the fore ones.
## [codeblock]
## var pose := BeastGait.make_pose(kind, CreatureMoves.GALLOP, 0.3)
## [/codeblock]

## A creep is a short, slow walk.
const CREEP_FRAMES: float = 110.0
const CREEP_STRIDE: float = 0.8


class Beat:
	extends RefCounted
	## When each leg sets down, as a part of the stride, in the order of
	## BeastFrame.
	var starts: PackedFloat32Array
	## How long a foot stays down.
	var on_ground: float
	## Hind and fore feet, in units.
	var lift: Vector2

	func _init(leg_starts: PackedFloat32Array, share: float, height: Vector2) -> void:
		starts = leg_starts
		on_ground = share
		lift = height

## The two bounds of a clawed gallop, one entry per moment of the flight:
## [when, x from where the foot left the ground or will touch it, lift,
## turn].
const _HIND_FLIGHT: Array[Vector4] = [
	Vector4(0.14, -13.0, 7.0, 1.25), Vector4(0.32, -21.0, 15.0, 1.4), Vector4(0.46, -10.0, 14.0, 1.45), Vector4(0.72, 14.0, 12.0, 0.9), Vector4(0.87, 14.0, 13.0, -0.1),
]
const _FORE_FLIGHT: Array[Vector4] = [
	Vector4(0.14, -14.0, 7.0, 1.35), Vector4(0.3, -14.0, 13.0, 1.7), Vector4(0.48, 0.0, 21.0, 1.6), Vector4(0.62, 6.0, 40.0, 0.3), Vector4(0.8, 36.0, 40.0, -0.6),
]
const _BOUND_STARTS: PackedFloat32Array = [0.05, 0.0, 0.54, 0.45]
const _BOUND_ON_GROUND := Vector2(0.16, 0.15)
## Hind feet a little back, fore feet a little ahead.
const _BOUND_SHIFT := Vector2(-3.0, 2.0)
const _THIGH_FLIGHT: PackedVector2Array = [
	Vector2(0.0, -0.3), Vector2(0.16, -0.4), Vector2(0.34, -0.34), Vector2(0.5, -0.02), Vector2(0.64, 0.46), Vector2(0.78, 0.76), Vector2(0.9, 0.66), Vector2(1.0, 0.46),
]
## Feet of kinds with shorter legs are lifted less: full lift from here on.
const _LONG_LEG: float = 66.0
const _LONG_BOUND_LEG: float = 72.0

static var _beats: Dictionary[StringName, Beat] = {
	CreatureMoves.WALK: Beat.new([0.0, 0.5, 0.25, 0.75], 0.62, Vector2(9.0, 9.0)),
	CreatureMoves.TROT: Beat.new([0.0, 0.5, 0.52, 0.02], 0.38, Vector2(11.5, 15.0)),
	CreatureMoves.GALLOP: Beat.new([0.12, 0.0, 0.58, 0.44], 0.155, Vector2(15.0, 22.0)),
	CreatureMoves.CREEP: Beat.new([0.0, 0.5, 0.25, 0.75], 0.72, Vector2(6.0, 7.0)),
}

## Rig units the body goes ahead in one stride.
static func get_stride(kind: BeastKind, gait_id: StringName) -> float:
	return kind.gaits[CreatureMoves.WALK].x * CREEP_STRIDE if gait_id == CreatureMoves.CREEP else kind.gaits[gait_id].x

## Frames of one stride at its own pace, 60 a second.
static func get_frames(kind: BeastKind, gait_id: StringName) -> float:
	return CREEP_FRAMES if gait_id == CreatureMoves.CREEP else kind.gaits[gait_id].y

## `phase` counts strides.
static func make_pose(kind: BeastKind, gait_id: StringName, phase: float) -> BeastPose:
	var pose := BeastPose.new()
	pose.v[BeastPose.STAGGER] = 0.0
	if gait_id == CreatureMoves.CREEP:
		_creep(pose, kind, phase)
	elif not kind.is_hoofed and (gait_id == CreatureMoves.GALLOP or kind.is_hopping):
		_bound(pose, kind, phase)
	else:
		_step_feet(pose, kind, gait_id, phase)
		match gait_id:
			CreatureMoves.WALK:
				_walk(pose, kind, phase)
			CreatureMoves.TROT:
				_trot(pose, kind, phase)
			CreatureMoves.GALLOP:
				_gallop(pose, kind, phase)
	if kind.is_hoofed and not kind.has_long_neck():
		pose.v[BeastPose.NECK] *= 0.5
		pose.v[BeastPose.HEAD] = pose.v[BeastPose.HEAD] * 0.5 - (0.1 if gait_id == CreatureMoves.GALLOP else 0.0)
	return pose


static func _step_feet(pose: BeastPose, kind: BeastKind, gait_id: StringName, phase: float) -> void:
	var v := pose.v
	var beat := _beats[gait_id]
	var is_walk := gait_id == CreatureMoves.WALK
	var short := minf(1.0, kind.hind.get_length() / kind.unit / _LONG_LEG)
	for leg: int in BeastFrame.LEGS:
		var is_hind := leg < BeastFrame.FORE
		# Clawed kinds lift the hind foot a little before the reference beat.
		var early := 0.055 if is_walk and is_hind and not kind.is_hoofed else 0.0
		var foot := get_foot(beat, phase - beat.starts[leg] + early, get_stride(kind, gait_id) / kind.unit, is_hind, not kind.is_hoofed)
		var height := 1.0
		if not kind.is_hoofed:
			height = (1.1 if is_hind else 0.62) if is_walk else 0.85
		v[BeastPose.FOOT_X + leg] = foot.x + ((3.0 if is_hind else 5.0) if gait_id == CreatureMoves.GALLOP else 0.0)
		v[BeastPose.FOOT_Y + leg] = foot.y * height * short
		v[BeastPose.FOOT_TURN + leg] = foot.z

## One foot at `phase` of its own step: x from below its joint, lift, turn.
## On the ground it goes straight back; in the air it leaves and lands at the
## speed of the ground. `stride` is in units.
static func get_foot(beat: Beat, phase: float, stride: float, is_hind: bool, is_clawed: bool) -> Vector3:
	phase = fposmod(phase, 1.0)
	var down := beat.on_ground
	var is_soft := is_clawed and down > 0.5
	var leaving := 0.42 if is_soft else 0.62
	var folded := 1.15 if is_hind else (0.75 if is_soft else 1.5)
	var half := down * stride / 2.0
	if phase < down:
		var gone := phase / down
		return Vector3(lerpf(half, -half, gone), 0.0, leaving * smoothstep(0.0, 1.0, (gone - 0.72) / 0.28))
	var t := (phase - down) / (1.0 - down)
	var speed := -stride * (1.0 - down)
	# Galloping, a hind leg stretches out behind before it comes back.
	var x := BeastCurve.hermite(-half, speed * (1.05 if is_hind and down < 0.2 else 0.7), half, speed * 0.7, t)
	var y := (beat.lift.x if is_hind else beat.lift.y) * pow(maxf(0.0, sin(PI * pow(t, 0.82))), 1.25)
	var turn := lerpf(leaving, folded, smoothstep(0.0, 1.0, t / 0.3)) if t < 0.3 else lerpf(folded, -0.12, smoothstep(0.0, 1.0, (t - 0.3) / 0.6))
	return Vector3(x, y, lerpf(-0.12, 0.0, (t - 0.9) / 0.1) if t > 0.9 else turn)


# Shoulder blades rise over the leg that carries.
static func _raise_blades(pose: BeastPose, phase: float, starts: PackedFloat32Array, height: float) -> void:
	for side: int in 2:
		pose.v[BeastPose.BLADE + side] = height * (0.32 - 0.68 * _wave(phase - starts[BeastFrame.FORE + side] + 0.08))


static func _wave(phase: float) -> float:
	return cos(phase * TAU)


# The chest sinks as a forefoot takes the weight, the hips rise as a hind
# foot leaves.
static func _walk(pose: BeastPose, kind: BeastKind, phase: float) -> void:
	var v := pose.v
	var roll := 1.3 if kind.is_hoofed else 2.5
	v[BeastPose.Y] = 0.3 * _wave(phase * 2.0)
	v[BeastPose.HIP_UP] = roll * _wave((phase - 0.31) * 2.0)
	v[BeastPose.CHEST_UP] = -roll * 1.1 * _wave((phase - 0.28) * 2.0) - kind.sink / kind.unit
	if not kind.is_hoofed:
		_raise_blades(pose, phase, _beats[CreatureMoves.WALK].starts, 3.5)
	v[BeastPose.NECK] = 0.05 * sin(phase * 2.0 * TAU) - kind.prowl
	v[BeastPose.HEAD] = 0.03 * _wave(phase * 2.0)
	v[BeastPose.PITCH] = 0.012 * sin(phase * 2.0 * TAU)
	v[BeastPose.TAIL_TURN] = 0.1 * sin(phase * TAU)
	v[BeastPose.SWAY] = 0.8


static func _trot(pose: BeastPose, kind: BeastKind, phase: float) -> void:
	var v := pose.v
	var turn := sin(phase * 2.0 * TAU)
	v[BeastPose.SWAY] = 0.5
	v[BeastPose.WIND] = 0.35
	v[BeastPose.PITCH] = 0.012 * turn
	v[BeastPose.BEND] = 0.045 * _wave((phase - 0.12) * 2.0)
	if kind.is_hoofed:
		v[BeastPose.Y] = 1.5 + 2.6 * _wave((phase - 0.42) * 2.0)
		v[BeastPose.NECK] = 0.06 + 0.02 * turn
		v[BeastPose.HEAD] = -0.02
		v[BeastPose.TAIL_UP] = 0.5
		return
	# Low and level, the head ahead.
	v[BeastPose.Y] = -1.5 + 1.3 * _wave((phase - 0.42) * 2.0)
	v[BeastPose.CHEST_UP] = -4.0 - 1.6 * _wave((phase - 0.3) * 2.0)
	v[BeastPose.HIP_UP] = -2.0 + 1.4 * _wave((phase - 0.3) * 2.0)
	v[BeastPose.NECK] = -0.26
	v[BeastPose.HEAD] = 0.08
	v[BeastPose.TAIL_UP] = 0.22
	_raise_blades(pose, phase, _beats[CreatureMoves.TROT].starts, 3.5)
	for side: int in 2:
		v[BeastPose.FOOT_Y_F + side] *= 0.62
		v[BeastPose.FOOT_TURN_F + side] *= 0.75


# Hoofed kinds: one moment in the air, all feet gathered under the belly.
static func _gallop(pose: BeastPose, kind: BeastKind, phase: float) -> void:
	var v := pose.v
	var gathered := _wave(phase - 0.86)
	var nod := sin((phase + 0.05) * TAU)
	v[BeastPose.Y] = 2.0 + 4.4 * _wave(phase - 0.92) + 2.2 * gathered
	v[BeastPose.PITCH] = -0.075 * sin((phase - 0.02) * TAU)
	v[BeastPose.ARCH] = 2.0 * gathered
	v[BeastPose.BEND] = 0.17 * gathered + 0.02
	v[BeastPose.FAN] = 0.6
	v[BeastPose.NECK] = -0.34 + 0.09 * nod
	v[BeastPose.HEAD] = (-0.42 if kind.has_long_neck() else -0.22) - 0.05 * nod
	v[BeastPose.TAIL_UP] = 0.86
	v[BeastPose.SWAY] = 0.45
	v[BeastPose.WIND] = 1.0
	v[BeastPose.EAR] = -0.7


static func _bound(pose: BeastPose, kind: BeastKind, phase: float) -> void:
	var v := pose.v
	var short := minf(1.0, kind.hind.get_length() / kind.unit / _LONG_BOUND_LEG)
	var stride := get_stride(kind, CreatureMoves.GALLOP) / kind.unit
	for leg: int in BeastFrame.LEGS:
		var is_hind := leg < BeastFrame.FORE
		var own := fposmod(phase - _BOUND_STARTS[leg], 1.0)
		var foot := _get_bound_foot(own, stride, is_hind)
		v[BeastPose.FOOT_X + leg] = foot.x + (_BOUND_SHIFT.x if is_hind else _BOUND_SHIFT.y)
		v[BeastPose.FOOT_Y + leg] = foot.y * short
		v[BeastPose.FOOT_TURN + leg] = foot.z
		var down := _BOUND_ON_GROUND.x if is_hind else _BOUND_ON_GROUND.y
		var t := (own - down) / (1.0 - down)
		if is_hind:
			v[BeastPose.THIGH + leg] = BeastCurve.through(_THIGH_FLIGHT, t)
			v[BeastPose.THIGH_HOLD + leg] = smoothstep(0.0, 1.0, t / 0.16) * smoothstep(0.0, 1.0, (1.0 - t) / 0.12)
		else:
			v[BeastPose.STRETCH + leg - BeastFrame.FORE] = smoothstep(0.0, 1.0, (t - 0.5) / 0.22) * smoothstep(0.0, 1.0, (1.0 - t) / 0.16)
	var gathered := _wave(phase - 0.84)
	var tilt := _wave(phase - 0.27)
	v[BeastPose.Y] = 0.5 + 4.0 * _wave((phase - 0.31) * 2.0) + 3.0 * gathered
	v[BeastPose.BEND] = (0.42 if gathered > 0.0 else 0.2) * gathered
	v[BeastPose.ARCH] = (5.0 if gathered > 0.0 else 1.5) * gathered
	v[BeastPose.PITCH] = -0.1 * tilt
	_raise_blades(pose, phase, _BOUND_STARTS, 2.2)
	v[BeastPose.NECK] = -0.4 + 0.1 * gathered + 0.05 * tilt
	v[BeastPose.HEAD] = 0.04 + 0.05 * tilt - 0.05 * gathered
	v[BeastPose.TAIL_UP] = 0.55 + 0.32 * _wave(phase - 0.62)
	v[BeastPose.FAN] = 0.6
	v[BeastPose.SWAY] = 0.45
	v[BeastPose.WIND] = 1.0
	v[BeastPose.EAR] = -0.7


static func _get_bound_foot(phase: float, stride: float, is_hind: bool) -> Vector3:
	const LEAVING: float = 0.62
	var down := _BOUND_ON_GROUND.x if is_hind else _BOUND_ON_GROUND.y
	var half := down * stride / 2.0
	if phase < down:
		var gone := phase / down
		return Vector3(lerpf(half, -half, gone), 0.0, LEAVING * smoothstep(0.0, 1.0, (gone - 0.66) / 0.34))
	var t := (phase - down) / (1.0 - down)
	var speed := -stride * (1.0 - down) * 0.55
	var keys: Array[Vector4] = [Vector4(0.0, -half, 0.0, LEAVING)]
	for key: Vector4 in _HIND_FLIGHT if is_hind else _FORE_FLIGHT:
		if key.x > 0.6:
			key.y += half
		elif (key.y < 0.0) if is_hind else (key.x < 0.45):
			key.y -= half
		keys.append(key)
	keys.append(Vector4(1.0, half, 0.0, 0.0))
	var index := 0
	while index < keys.size() - 2 and t > keys[index + 1].x:
		index += 1
	var span := keys[index + 1].x - keys[index].x
	var out := Vector3.ZERO
	for axis: int in 3:
		var from := _get_flight_slope(keys, index, axis + 1, speed) * span
		var to := _get_flight_slope(keys, index + 1, axis + 1, speed) * span
		out[axis] = BeastCurve.hermite(keys[index][axis + 1], from, keys[index + 1][axis + 1], to, (t - keys[index].x) / span)
	out.y = maxf(0.0, out.y)
	return out


# Along the ground a foot leaves and lands at its speed.
static func _get_flight_slope(keys: Array[Vector4], index: int, field: int, speed: float) -> float:
	var last := keys.size() - 1
	if field == 1 and (index == 0 or index == last):
		return speed
	var before := keys[maxi(index - 1, 0)]
	var after := keys[mini(index + 1, last)]
	return (after[field] - before[field]) / (after.x - before.x)


# Low, the blades high, the head kept at one height.
static func _creep(pose: BeastPose, kind: BeastKind, phase: float) -> void:
	var v := pose.v
	var beat := _beats[CreatureMoves.CREEP]
	for leg: int in BeastFrame.LEGS:
		var is_hind := leg < BeastFrame.FORE
		var foot := get_foot(beat, phase - beat.starts[leg], get_stride(kind, CreatureMoves.CREEP) / kind.unit, is_hind, false)
		v[BeastPose.FOOT_X + leg] = foot.x + (4.0 if is_hind else 5.0)
		v[BeastPose.FOOT_Y + leg] = foot.y
		v[BeastPose.FOOT_TURN + leg] = foot.z * 0.8
	v[BeastPose.CROUCH] = 1.0
	v[BeastPose.HIP_UP] = -9.0 + 1.4 * _wave((phase - 0.31) * 2.0)
	v[BeastPose.CHEST_UP] = -12.0 - 1.5 * _wave((phase - 0.28) * 2.0)
	_raise_blades(pose, phase, beat.starts, 4.5)
	v[BeastPose.NECK] = -0.46 + 0.02 * _wave(phase * 2.0)
	v[BeastPose.HEAD] = 0.22
	v[BeastPose.EAR] = 0.7
	v[BeastPose.RAGE] = 0.6
	v[BeastPose.TAIL_TURN] = 0.25
	v[BeastPose.SWAY] = 0.7
