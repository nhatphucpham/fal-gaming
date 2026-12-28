class_name AboveBird
extends AboveCreature
## A bird from above: the egg of its body, folded wings along both sides or
## spread ones, a fan of a tail, neck and head.


## A spread wing in space; BirdWing puts the feathers on it.
class WingSurface:
	extends BirdWing.Surface
	var _view: AboveView
	var _shoulder: Vector3
	var _along: Vector3
	var _across: Vector3
	var _droop: float

	func _init(frame: BirdFrame, is_far: bool, view: AboveView) -> void:
		super(frame, is_far)
		var kind := frame.kind
		var side := -1.0 if is_far else 1.0
		var turn := frame.pose.v[BirdPose.FLAP] * 1.15
		var length := kind.span * lerpf(0.45, 1.0, frame.pose.v[BirdPose.WING])
		_view = view
		_shoulder = AboveCreature.lift(frame.body * (kind.wing_at + Vector2(0.0, 0.6)), side * kind.half.y * 0.5)
		_along = Vector3(-0.22, cos(turn) * 0.96, side * sin(turn)) * length
		_across = Vector3(-0.98, -0.1, 0.0) * length * (0.62 if kind.is_wader else 0.8)
		_droop = length * (0.3 if cos(turn) < 0.0 else -0.3)
		across = Vector2(_across.x, -_across.y)

	func at(flat: Vector2) -> Vector2:
		var bent := maxf(0.0, flat.x - 0.5)
		return _view.project(_shoulder + _along * flat.x + _across * flat.y + Vector3(0.0, bent * bent * _droop, 0.0))


## Half the breadth of the egg beside half its height.
const _BREADTH: float = 0.95

var rig: BirdRig

var _frame: BirdFrame
var _coat: BirdCoat
var _line: float


func _init(of_rig: BirdRig) -> void:
	rig = of_rig


func paint(clock: float, _rider: BeastRider = null, _is_saddled: bool = false) -> void:
	_frame = rig.frame
	_coat = rig.coat
	_line = _frame.kind.line * 2.0
	var v := _frame.pose.v
	var is_spread := v[BirdPose.WING] > BirdWing.SPREAD_FROM
	if v[BirdPose.AFLOAT] < 0.5:
		for side: int in [1, 0]:
			_paint_leg(_frame.legs[side])
	# Lowered wings are under the body.
	var is_low := is_spread and cos(v[BirdPose.FLAP] * 1.15) < 0.0
	if is_low:
		_paint_wings()
	_paint_tail(sin(clock) * v[BirdPose.SWAY])
	_paint_body()
	if is_spread and not is_low:
		_paint_wings()
	elif not is_spread:
		_paint_folded(-1.0)
		_paint_folded(1.0)
	_paint_head(clock)


func get_shade() -> PackedVector2Array:
	var frame := rig.frame
	var up := frame.pose.v[BirdPose.Y] * rig.kind.unit
	if frame.pose.v[BirdPose.AFLOAT] > 0.5:
		return PackedVector2Array()
	var near := clampf(1.0 - up / 90.0, 0.45, 1.0)
	return view.project_all(AboveView.ring(Vector3(frame.body.origin.x, 0.0, 0.0), Vector3(rig.kind.half.x * 1.1 * near, 0.0, 0.0), Vector3(0.0, 0.0, rig.kind.half.y * near), 24))


## On the egg: shares of its half length, and round it from the back (0) to
## the belly (180), above 0 on our side.
func on(along: float, round_deg: float) -> Vector3:
	var half := _frame.kind.half
	var left := sqrt(maxf(0.0, 1.0 - minf(along * along, 1.0)))
	var angle := deg_to_rad(round_deg)
	return lift(_frame.body * Vector2(along * half.x, -cos(angle) * half.y * left), sin(angle) * half.y * _BREADTH * left)


func _paint_wings() -> void:
	for is_far: bool in [true, false]:
		BirdWing.paint_surface(rig.pen, WingSurface.new(_frame, is_far, view), _frame.kind.line, _coat, false)


func _paint_leg(leg: BirdFrame.Leg) -> void:
	const TOES: PackedFloat32Array = [-0.55, 0.0, 0.55]
	var kind := _frame.kind
	var side := (-1.0 if leg.is_far else 1.0) * kind.half.y * 0.42
	var color := _coat.leg_far if leg.is_far else _coat.leg
	var heel := lift(leg.toe, side)
	for turn: float in TOES:
		var tip := heel + Vector3(cos(turn) * cos(leg.turn), -sin(leg.turn), sin(turn)) * kind.toe
		tip.y = maxf(tip.y, 0.2)
		brush.add(view.limb(heel, tip, kind.shank_radius, kind.shank_radius * (1.2 if kind.is_webbed else 0.7)), color)
	brush.add(view.limb(lift(leg.knee, side), heel, kind.shank_radius, kind.shank_radius), color)
	brush.flush(_line * 0.8)
	brush.draw(view.limb(lift(leg.hip, side), lift(leg.knee, side), kind.half.y * 0.34, kind.shank_radius * 1.5), _coat.thigh, _line)


func _paint_body() -> void:
	var kind := _frame.kind
	var fore := lift(_frame.body.x) * kind.half.x
	var up := -lift(_frame.body.y) * kind.half.y * (1.0 + 0.12 * _frame.pose.v[BirdPose.PUFF])
	var egg := view.ball(lift(_frame.body.origin), Basis(fore, up, Vector3(0.0, 0.0, kind.half.y * _BREADTH)), 28)
	brush.draw(egg, _coat.base, _line)
	brush.canvas.push_clip(egg)
	if BeastCoat.has(_coat.breast):
		brush.fill(view.ball(lift(_frame.on(0.86, 0.1)), Basis(fore * 0.5, up * 0.9, Vector3(0.0, 0.0, kind.half.y))), _coat.breast)
	if BeastCoat.has(_coat.rump):
		brush.fill(view.ball(lift(_frame.on(-1.0, -0.2)), Basis(fore * 0.36, up, Vector3(0.0, 0.0, kind.half.y))), _coat.rump)
	for row: int in 3:
		for index: int in 5:
			var at := on(-0.5 + row * 0.34, -80.0 + index * 40.0)
			brush.trim(PackedVector2Array([view.project(at + Vector3(0.7, 0.0, -0.9)), view.project(at + Vector3(-0.7, 0.0, 0.0)), view.project(at + Vector3(0.7, 0.0, 0.9))]), _coat.scale, 0.45)
	brush.canvas.pop_clip(1)
	brush.shade_edge(egg, _coat.shade, Vector2(1.6, -2.0))


# Feathers from the shoulder back along the body to a point over the tail.
func _paint_folded(side: float) -> void:
	const RIM: PackedVector2Array = [Vector2(0.56, 44.0), Vector2(0.3, 16.0), Vector2(-0.2, 10.0), Vector2(-0.72, 12.0)]
	const LOW: PackedVector2Array = [Vector2(-0.6, 62.0), Vector2(-0.1, 96.0), Vector2(0.36, 88.0)]
	var points := PackedVector2Array()
	for point: Vector2 in RIM:
		points.append(view.project(on(point.x, point.y * side) + Vector3(0.0, 0.5, 0.4 * side)))
	points.append(view.project(lift(_frame.on(-1.28, -0.25), side * _frame.kind.half.y * 0.2)))
	for point: Vector2 in LOW:
		points.append(view.project(on(point.x, point.y * side) + Vector3(0.0, 0.0, 0.6 * side)))
	var wing := SideBrush.blob(points)
	brush.draw(wing, _coat.wing_shade, _line * 0.8)
	brush.canvas.push_clip(wing)
	for index: int in 4:
		var turn := lerpf(24.0, 84.0, index / 3.0) * side
		brush.trim(PackedVector2Array([view.project(on(0.0, turn)), view.project(on(-0.6, turn * 0.86)), view.project(lift(_frame.on(-1.24, -0.2), side * _frame.kind.half.y * 0.2))]), _coat.wing_light, 0.7)
	var cover := PackedVector2Array()
	for turn: float in [0.0, 30.0, 60.0, 90.0, 110.0]:
		cover.append(view.project(on(-0.12 - 0.08 * sin(deg_to_rad(turn * 2.0)), turn * side)))
	cover.append(view.project(on(0.8, 100.0 * side)))
	cover.append(view.project(on(0.8, 0.0)))
	if BeastCoat.has(_coat.wing_bar):
		brush.fill(SideBrush.shifted(cover, (view.project(on(-0.2, 40.0 * side)) - view.project(on(0.0, 40.0 * side)))), _coat.wing_bar)
	brush.fill(cover, _coat.wing)
	brush.line(cover, _coat.wing_edge, 0.6, true)
	brush.canvas.pop_clip(1)


func _paint_tail(sway: float) -> void:
	var kind := _frame.kind
	var root := lift(_frame.on(-0.8, -0.3))
	if kind.tail_id == &"sickle":
		_paint_sickles(root, sway)
		return
	var is_fan := kind.tail_id == &"fan"
	var count := 7 if is_fan else 5
	var length := kind.half.x * (1.0 if is_fan else 0.85)
	var rise := 0.6 if is_fan else 0.1
	rise -= _frame.tilt + _frame.pose.v[BirdPose.TAIL]
	for index: int in count:
		var off := (index - (count - 1) / 2.0) / count
		var tip := root + Vector3(-cos(rise), sin(rise), off * (1.5 if is_fan else 1.0) + sway * 0.05) * length * (1.0 - absf(off) * 0.2)
		brush.add(view.limb(root, tip, 1.2, 1.9), _coat.tail if index % 2 == 1 else _coat.tail_shade)
	brush.flush(_line)


func _paint_sickles(root: Vector3, sway: float) -> void:
	const FEATHERS: int = 7
	const JOINTS: int = 7
	for index: int in FEATHERS:
		var aside := (index - 3.0) * 0.16
		var length := 21.0 - absf(index - 3.0) * 2.2
		var angle := 1.9 - absf(aside) + _frame.tilt * -0.6 - _frame.pose.v[BirdPose.TAIL]
		var points := PackedVector2Array()
		var at := root
		for joint: int in JOINTS:
			points.append(view.project(at))
			var along := float(joint) / JOINTS
			var turn := angle + along * 1.9 + sway * 0.12 * along
			at += Vector3(cos(turn), sin(turn), aside * (0.6 + along)) * length / JOINTS
		var wide := func(t: float) -> float: return 0.4 + 1.8 * sin(PI * minf(1.0, 0.14 + t * 0.84))
		var feather := SideBrush.band(points, wide, wide)
		brush.draw(feather.get_outline(), _coat.tail_shade if index % 2 == 0 else _coat.tail, _line)
		brush.trim(feather.spine.slice(3, feather.spine.size() - 3), _coat.tail_light, 0.7)


func _paint_head(clock: float) -> void:
	var kind := _frame.kind
	var points := PackedVector3Array()
	var radii := PackedFloat32Array()
	for index: int in _frame.neck.size():
		points.append(lift(_frame.neck[index]))
		var along := float(index) / (_frame.neck.size() - 1)
		radii.append(lerpf(kind.neck_radii[0] * 0.86, lerpf(kind.neck_radii[1], kind.neck_radii[2], along), smoothstep(0.0, 0.58, along)))
	var neck := tube(points, radii)
	brush.draw(neck, _coat.neck, _line)
	brush.shade_edge(neck, _coat.neck_shade, Vector2(1.2, -1.4))
	if _coat.has_hackle:
		brush.canvas.push_clip(neck)
		for index: int in 5:
			brush.trim(PackedVector2Array([view.project(points[-1] + Vector3(0.0, 0.0, (index - 2) * 1.0)), view.project(points[0] + Vector3(0.0, 2.0, (index - 2) * 2.8))]), _coat.neck_middle, 0.9)
		brush.canvas.pop_clip(1)
	if _coat.has_ring:
		var at := points[0].lerp(points[1], 0.5)
		brush.trim(SideBrush.across(view.project(at), view.project(points[0]), view.project(points[1]), radii[0]), Color.WHITE, 1.6)
	_paint_skull(clock)


func _paint_skull(clock: float) -> void:
	var kind := _frame.kind
	var size := kind.get_head_scale()
	var at := func(x: float, y: float, z: float) -> Vector3: return lift(_frame.head * Vector2(x, y), z * size)
	var jaw := _frame.pose.v[BirdPose.JAW]
	var long := 18.0 if kind.is_wader else (9.6 if kind.head_id == &"duck" else 7.8)
	var broad := 1.9 if kind.head_id == &"duck" else 1.0
	if jaw > 0.1:
		brush.draw(view.limb(at.call(3.0, 1.6, 0.0), at.call(long * 0.9, 1.6 + jaw * 4.0, 0.0), 1.5 * size, broad * 0.8 * size), _coat.beak_shade, _line * 0.8)
	brush.draw(view.limb(at.call(2.6, 0.6, 0.0), at.call(long, 1.2, 0.0), 1.8 * size, broad * size * 0.8), _coat.beak, _line * 0.8)
	if _coat.has_crest:
		for side: float in [-0.6, 0.6]:
			brush.draw(view.limb(at.call(-2.0, -2.0, side), at.call(-13.0 + sin(clock) * 0.6, 0.6, side * 2.6), 0.9 * size, 0.3), _coat.head_shade, _line * 0.7)
	var fore := lift(Vector2.from_angle(_frame.pose.v[BirdPose.HEAD]))
	var up := lift(Vector2.from_angle(_frame.pose.v[BirdPose.HEAD] - PI / 2.0))
	var skull := view.ball(lift(_frame.head.origin), Basis(fore * 4.3 * size, up * 4.0 * size, Vector3(0.0, 0.0, 3.5 * size)))
	brush.draw(skull, _coat.head, _line)
	brush.shade_edge(skull, _coat.head_shade, Vector2(0.9, -1.0))
	for side: float in [-1.0, 1.0]:
		var spot: Vector3 = at.call(1.8, -1.7, 2.9 * side)
		var normal := up * 0.6 + Vector3(0.0, 0.0, side)
		if kind.head_id == &"chicken":
			paint_spot(spot, normal, Vector2(2.4, 2.0) * size, fore, _coat.red)
		paint_spot(spot, normal, Vector2(1.3, 1.2) * size, fore, SideBrush.INK)
		paint_spot(spot, normal, Vector2(0.95, 0.85) * size, fore, _coat.eye)
		if _frame.pose.v[BirdPose.EYE] > 0.2:
			paint_spot(spot, normal, Vector2(0.5, 0.5) * size, fore, SideBrush.INK)
			paint_spot(spot + (fore + up) * 0.35 * size, normal, Vector2(0.3, 0.3) * size, fore, Color.WHITE)
	if kind.head_id == &"chicken":
		_paint_comb(at)


func _paint_comb(at: Callable) -> void:
	var is_big := _coat.has_big_comb
	var high := 1.0 if is_big else 0.55
	for index: int in 5:
		var x := 4.0 - index * 2.2
		var top := -4.2 - high * (4.6 + 1.6 * sin(PI * index / 4.0))
		brush.add(view.limb(at.call(x, -3.4, 0.0), at.call(x - 0.6 * index * high, top, 0.0), 1.25, 0.7), _coat.red)
	brush.flush(_line * 0.8)
	for side: float in [-1.0, 1.0]:
		brush.draw(view.limb(at.call(2.4, 2.4, 1.2 * side), at.call(2.6, 5.0 + 2.0 * high, 1.4 * side), 0.9, 1.2), _coat.red, _line * 0.7)
