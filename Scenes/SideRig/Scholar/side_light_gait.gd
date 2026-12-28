class_name SideLightGait
extends SideScholarGait
## The slender man's walk and run with a torch, a wand or a staff: longer
## steps that roll from heel to toe, so the light goes ahead evenly. With
## empty hands and with a sword he goes as SideScholarGait has it.

const _WALK: Array[Vector4] = [Vector4(WALK_DOWN, 0, 0, 0), Vector4(0.7, -9.6, 5.8, 48), Vector4(0.82, 2.9, 3.3, 12), Vector4(0.92, 12.5, 1.9, -11), Vector4(1, 0, 0, 0)]
## Where a foot turns on the ground, from the ankle: heel and ball.
const _HEEL: float = -2.5
const _BALL: float = 6.35
const _HIGH: float = 3.08 ## The ankle over the sole.
const _LANDS_AT: float = 15.6

static var _shared: SideLightGait


static func get_shared() -> SideLightGait:
	if _shared == null:
		_shared = SideLightGait.new()
	return _shared


func _init() -> void:
	super()
	walk_stride = 57.7
	walk_swing = _WALK
	run_ahead.x = 15.6
	run_back.x = 37.9


func make_run(phase: float, effort: float, low: float) -> SidePose:
	var pose := super(phase, effort, low)
	pose.v[SidePose.HY] += (0.36 * cos(TAU * (phase - 0.17) * 2.0) - 0.55) * (1.0 - effort)
	return pose


func _roll_foot(u: float) -> Vector3:
	var toe := 0.0
	if u < 0.09:
		toe = -15.0 * pow(1.0 - u / 0.09, 1.5)
	elif u > 0.38:
		toe = 42.0 * pow((u - 0.38) / 0.22, 2.0)
	return _roll(_LANDS_AT - walk_stride * u, toe)


func _run_foot(u: float, swing: Array[Vector4], ahead: float, back: float, heel: float) -> Vector3:
	const STEP: float = 0.03
	if swing != glide:
		return super(u, swing, ahead, back, heel)
	if u < RUN_DOWN:
		return _run_on_ground(u)
	var lift := _run_on_ground(RUN_DOWN)
	var land := _run_on_ground(0.0)
	var path := swing.duplicate()
	path[0] = Vector4(RUN_DOWN, lift.x, lift.y, lift.z)
	path[-1] = Vector4(1.0, land.x, land.y, land.z)
	var after := _run_on_ground(STEP)
	var first: Vector3 = (_point(path[1]) - _run_on_ground(RUN_DOWN - STEP)) / (path[1].x - RUN_DOWN + STEP)
	return _glide(path, u, first, (after - _point(path[-2])) / (1.0 + STEP - path[-2].x))


func _run_on_ground(u: float) -> Vector3:
	return _roll(run_ahead.x - run_back.x * u / RUN_DOWN, 42.0 * pow(maxf(0.0, u - 0.17) / 0.17, 1.6))


# The foot at `x`, turned by `toe` degrees on its heel or ball.
func _roll(x: float, toe: float) -> Vector3:
	var turned := deg_to_rad(toe)
	var pivot := _HEEL if toe < 0.0 else _BALL
	return Vector3(x + pivot - (pivot * cos(turned) - _HIGH * sin(turned)), pivot * sin(turned) + _HIGH * cos(turned) - _HIGH, toe)
