class_name BirdGait
extends RefCounted
## How birds go: walk, run, fly and swim, as a pose for any moment of the
## stride.
## [codeblock]
## var pose := BirdGait.make_pose(kind, CreatureMoves.WALK, 0.3)
## [/codeblock]

const _SWIM := Vector2(40.0, 90.0)
const _FLIGHT := Vector2(90.0, 26.0)
const _WADER_FLIGHT := Vector2(130.0, 52.0)

static var _beats: Dictionary[StringName, BeastGait.Beat] = {
	CreatureMoves.WALK: BeastGait.Beat.new([0.0, 0.5], 0.62, Vector2(4.0, 4.0)),
	CreatureMoves.RUN: BeastGait.Beat.new([0.0, 0.5], 0.42, Vector2(5.0, 5.0)),
}


static func can_play(kind: BirdKind, gait_id: StringName) -> bool:
	match gait_id:
		CreatureMoves.FLY:
			return kind.can_fly
		CreatureMoves.SWIM:
			return kind.can_swim
	return kind.gaits.has(gait_id)

## Rig units ahead in one stride.
static func get_stride(kind: BirdKind, gait_id: StringName) -> float:
	return _get_pace(kind, gait_id).x

## Frames of one stride at its own pace, 60 a second.
static func get_frames(kind: BirdKind, gait_id: StringName) -> float:
	return _get_pace(kind, gait_id).y

## `phase` counts strides.
static func make_pose(kind: BirdKind, gait_id: StringName, phase: float) -> BirdPose:
	var pose := BirdPose.new()
	match gait_id:
		CreatureMoves.FLY:
			_fly(pose, kind, fposmod(phase, 1.0))
		CreatureMoves.SWIM:
			_swim(pose, phase)
		_:
			_step(pose, kind, gait_id, phase)
	return pose


static func _get_pace(kind: BirdKind, gait_id: StringName) -> Vector2:
	match gait_id:
		CreatureMoves.FLY:
			return _WADER_FLIGHT if kind.is_wader else _FLIGHT
		CreatureMoves.SWIM:
			return _SWIM
	return kind.gaits[gait_id]


static func _step(pose: BirdPose, kind: BirdKind, gait_id: StringName, phase: float) -> void:
	const WADER_LIFT: float = 1.8
	var v := pose.v
	var is_run := gait_id == CreatureMoves.RUN
	var stride := get_stride(kind, gait_id)
	for side: int in 2:
		var beat := _beats[gait_id]
		var foot := BeastGait.get_foot(beat, phase - beat.starts[side], stride / kind.unit, true, false)
		v[BirdPose.FOOT_X + side] = foot.x + (1.0 if is_run else 0.0)
		v[BirdPose.FOOT_Y + side] = foot.y * (WADER_LIFT if kind.is_wader else 1.0)
		v[BirdPose.FOOT_TURN + side] = foot.z
	v[BirdPose.PITCH] = (0.2 if is_run else 0.0) + (0.05 if kind.is_waddling else 0.02) * sin(phase * TAU)
	if is_run:
		v[BirdPose.Y] = 1.2 + 1.1 * cos((phase - 0.4) * 2.0 * TAU)
		v[BirdPose.NECK] = -0.32
		v[BirdPose.NECK_STRETCH] = 1.06
		if kind.can_fly:
			v[BirdPose.WING] = 0.56
			v[BirdPose.FLAP] = 0.9 + 0.25 * sin(phase * 2.0 * TAU)
		return
	v[BirdPose.Y] = 0.35 * cos(phase * 2.0 * TAU)
	v[BirdPose.HEAD_AHEAD] = _get_nod(fposmod(phase * 2.0, 1.0)) * minf(stride * 0.275, 5.0)


# The head stays where it is over the ground, then darts ahead.
static func _get_nod(t: float) -> float:
	const HOLD: float = 0.72
	return lerpf(0.5, -0.5, t / HOLD) if t < HOLD else lerpf(-0.5, 0.5, smoothstep(HOLD, 1.0, t))


# A quick beat down lifts the body, it sinks a little as the wings go up.
static func _fly(pose: BirdPose, kind: BirdKind, t: float) -> void:
	const DOWN: float = 0.42
	var v := pose.v
	var is_wader := kind.is_wader
	v[BirdPose.Y] = (12.0 if is_wader else 26.0) + 3.4 * cos((t - 0.55) * TAU)
	v[BirdPose.PITCH] = 0.28 if is_wader else 0.06
	v[BirdPose.WING] = 1.0
	v[BirdPose.FLAP] = lerpf(-0.15, 2.3, smoothstep(0.0, DOWN, t) if t < DOWN else 1.0 - smoothstep(DOWN, 1.0, t))
	v[BirdPose.TUCK] = 1.0
	v[BirdPose.NECK] = -0.72 if is_wader else -0.85
	v[BirdPose.NECK_STRETCH] = 0.72 if is_wader else 1.05
	v[BirdPose.NECK_CURVE] = 0.55 if is_wader else -0.3
	v[BirdPose.HEAD] = 0.04


static func _swim(pose: BirdPose, phase: float) -> void:
	var v := pose.v
	var turn := phase * 2.0 * TAU
	v[BirdPose.AFLOAT] = 1.0
	v[BirdPose.SINK] = 7.4 + 0.5 * sin(turn)
	v[BirdPose.PITCH] = 0.025 * sin(turn + 1.0)
	v[BirdPose.HEAD_AHEAD] = 0.9 * sin(turn)
	v[BirdPose.TAIL] = 0.12 * sin(turn * 2.0)
