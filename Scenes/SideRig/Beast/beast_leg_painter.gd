class_name BeastLegPainter
extends RefCounted
## Paints the legs of a four-legged animal. Far legs lie behind the body;
## near legs lie on it: where they grow out of it their ink is painted over,
## so hip and shoulder melt into the flank and a line is left only from where
## the leg parts from the body.

## How far the melting goes beyond the leg's own outline.
const _MELT: float = 2.6
const _CLAW := Color("fff6e2")

var pen: BeastPen

var _kind: BeastKind
var _coat: BeastCoat
var _marks: BeastMarks
var _pose: BeastPose
var _shape: BeastLegShape
var _leg: BeastLeg
var _color: Color
var _shade: Color
var _line: float


func paint(leg: BeastLeg, frame: BeastFrame, coat: BeastCoat, marks: BeastMarks, body: PackedVector2Array) -> void:
	_kind = frame.kind
	_pose = frame.pose
	_coat = coat
	_marks = marks
	_leg = leg
	_line = _kind.line
	_shape = BeastLegShape.new(leg, _kind, _pose)
	_color = coat.far if leg.is_far else coat.base
	_shade = coat.far_shade if leg.is_far else coat.shade
	_ink()
	_fill()
	_shade_leg()
	_paint_foot()
	if not leg.is_far:
		pen.clip(body)
		_melt_into_body()
		pen.unclip()
	_paint_folds()


func _ink() -> void:
	for area: PackedVector2Array in _shape.get_areas() + _shape.rounds:
		pen.ink(area, _line)
	if _kind.is_hoofed:
		pen.ink(_shape.pastern, _line)
	pen.ink(_shape.foot, _line)
	if _pose.v[BeastPose.CLAW] > 0.3 and not _leg.is_hind:
		for claw: PackedVector2Array in _shape.claws:
			pen.shape(claw, _CLAW, _line * 0.6)


func _fill() -> void:
	for area: PackedVector2Array in _shape.get_areas() + _shape.rounds:
		pen.fill(area, _color)
	if _shape.ham == null:
		return
	var back := _shape.ham.spine.duplicate()
	back.reverse()
	pen.fill(_shape.tube.spine.slice(0, 13) + back, _color)
	if _shape.is_tight:
		# Folded: no ink is left between thigh and shin.
		var whole := BeastCurve.hull(_shape.tube.spine.slice(0, 16) + _shape.ham.spine)
		pen.fill(whole, _color)
		pen.canvas.stroke(whole, true, _color, _line * 4.0)


func _shade_leg() -> void:
	var tube := _shape.tube
	var last := tube.size() - 1
	for area: PackedVector2Array in _shape.get_areas():
		pen.clip(area)
		if _leg.is_far:
			if _shape.ham != null:
				pen.fill(_shape.ham.outline, _shade)
			pen.fill(tube.taper(0.25 if _leg.is_hind else 0.2, 0, last, 1.0), _shade)
		else:
			pen.fill(tube.taper(0.25 if _leg.is_hind else 0.2, 16 if _leg.is_hind else 8, last, 5.0 if _leg.is_hind else 7.0), _shade)
			if _shape.ham != null:
				pen.fill(_shape.ham.taper(0.35, 2, 10, 8.0), _shade)
		if not _shape.is_tight:
			_marks.paint_leg(pen, _shape)
		if BeastCoat.has(_coat.sock):
			var from := roundi(tube.size() * _coat.sock_from)
			pen.fill(tube.strip(1.4, -1.4, from, last), _get_sock())
			pen.fill(tube.strip(1.4, 0.3, from, last), _get_sock_shade())
		pen.unclip()


func _get_sock() -> Color:
	if not BeastCoat.has(_coat.sock):
		return _color
	return _coat.sock_shade if _leg.is_far else _coat.sock


func _get_sock_shade() -> Color:
	if not BeastCoat.has(_coat.sock):
		return _shade
	return _coat.sock_far_shade if _leg.is_far and BeastCoat.has(_coat.sock_far_shade) else _coat.sock_shade


func _paint_foot() -> void:
	var sock := _get_sock()
	if BeastCoat.has(_coat.sock):
		pen.dot(_leg.ankle, _leg.get_limb().radii[5], sock)
	if _kind.is_hoofed:
		pen.fill(_shape.pastern, sock)
		pen.fill(_shape.foot, _coat.hoof_far if _leg.is_far else _coat.hoof)
		pen.clip(_shape.foot)
		pen.line(_shape.rim, _coat.hoof_rim, 1.1)
		pen.unclip()
		if not _shape.cleft.is_empty():
			pen.line(_shape.cleft, BeastPen.INK, 0.9)
		return
	pen.fill(_shape.foot, sock)
	pen.clip(_shape.foot)
	pen.fill(Transform2D(0.0, Vector2(0.0, 3.4 * _kind.fore.paw)) * _shape.foot, _get_sock_shade())
	pen.unclip()
	for toe: PackedVector2Array in _shape.toes:
		pen.line(toe, BeastPen.INK, _line * 0.6)


func _melt_into_body() -> void:
	var areas := SideBrush.join(_get_melting())
	for area: PackedVector2Array in areas:
		pen.fill(area, _coat.base)
		pen.clip(area)
		pen.fill(_shape.ham.taper(0.35, 2, 10, 8.0) if _leg.is_hind else _shape.tube.taper(0.3, 2, _shape.tube.size() - 1, 8.0), _coat.shade)
		if not _shape.is_tight:
			_marks.paint_leg(pen, _shape)
		pen.unclip()
	_marks.paint_body(pen)
	if not _leg.is_hind and _leg.get_limb().upper_arm > 0.0:
		_cover_body()
	elif _shape.is_tight:
		_paint_thigh_line()
	else:
		_paint_parting_line()


# The upper half of the leg, a little larger than it is.
func _get_melting() -> Array[PackedVector2Array]:
	var tube := _shape.tube
	var count := 10 if _leg.is_hind else 8
	var by := PackedFloat32Array()
	for index: int in count:
		by.append(_MELT if index < count - 3 else _MELT * (count - 1 - index) / 3.0)
	var out: Array[PackedVector2Array] = [tube.grown(0, count, by).outline]
	var ham := _shape.ham
	if ham == null:
		return out
	if _shape.is_tight:
		out.append(BeastCurve.grown(BeastCurve.hull(tube.spine.slice(0, 12) + ham.spine), _kind.hind.radii[0] * 1.2))
	out.append(BeastPen.oval(_leg.seat, Vector2.ONE * (_kind.hind.radii[0] * 0.64 + _MELT)))
	out.append(ham.grown(0, 5, [_MELT, _MELT, _MELT, 0.8, 0.8]).outline)
	# Between ham and thigh.
	for gap: Vector3 in [Vector3(5, 7, 0.7), Vector3(4, 5, 0.5), Vector3(6, 6, 0.5), Vector3(7, 9, 0.5)]:
		out.append(BeastPen.oval(ham.spine[int(gap.x)].lerp(tube.spine[int(gap.y)], 0.5), Vector2.ONE * tube.radii[6] * gap.z))
	return out


# The foreleg of a clawed kind hides the flank's belly colour and stripes,
# with a fine line round the shoulder.
func _cover_body() -> void:
	const BACK_POINTS: int = 8
	const ROUND_POINTS: int = 4
	var tube := _shape.tube
	pen.fill(tube.outline, _coat.base)
	pen.clip(tube.outline)
	pen.fill(tube.taper(0.3, 2, tube.size() - 1, 8.0), _coat.shade)
	_marks.paint_leg(pen, _shape)
	_marks.paint_arm(pen, tube)
	pen.unclip()
	var edge := tube.edge(0.99, 0, BACK_POINTS)
	edge.reverse()
	var arm := edge[-1] - tube.spine[0]
	var way := -1.0 if (tube.spine[1] - tube.spine[0]).dot(arm.orthogonal() * -1.0) > 0.0 else 1.0
	for index: int in range(1, ROUND_POINTS + 1):
		edge.append(tube.spine[0] + arm.rotated(way * index * PI / 7.0))
	var widths := PackedFloat32Array()
	for index: int in edge.size():
		widths.append(_line * 0.42 * (1.0 if index < 5 else maxf(0.06, 1.0 - (index - 4) / 8.0)))
	pen.fill(BeastTube.new(edge, widths, 2).outline, _coat.far_shade)


# The thigh of a folded leg: from the hip round the stifle to the belly.
func _paint_thigh_line() -> void:
	var stifle := _leg.upper
	if _pose.v[BeastPose.FOLD_HIND] > 0.5:
		var r := _kind.hind.radii[0] * 0.62
		var points: PackedVector2Array = [
			Vector2(lerpf(_leg.root.x, stifle.x, 0.62), minf(_leg.root.y, stifle.y) - r * 1.25), stifle + Vector2(0.5, -0.95) * r, stifle + Vector2(0.98, -0.1) * r, stifle + Vector2(0.7, 0.72) * r,
		]
		_paint_growing_line(ShapeCanvas.smooth(points, 5), 0.12, 0.8, 9.0, 1.0)
		return
	var q := _kind.hind.radii[1]
	var from := stifle + Vector2(0.7, -1.3) * q
	pen.line(PackedVector2Array([from]) + BeastCurve.quad(from, stifle + Vector2(1.7, 0.0) * q, stifle + Vector2(0.8, 0.9) * q), _coat.far_shade, _line * 0.8)


# Where the leg starts to part from the body.
func _paint_parting_line() -> void:
	var points := _shape.tube.edge(-0.98, 4, 11) if _leg.is_hind else _shape.tube.edge(0.98, 3, 8)
	_paint_growing_line(points, 0.15, 0.75, points.size() - 1.0, 1.5)


func _paint_growing_line(points: PackedVector2Array, thin: float, by: float, over: float, power: float) -> void:
	var widths := PackedFloat32Array()
	for index: int in points.size():
		widths.append(thin + by * pow(minf(1.0, index / over), power))
	pen.fill(BeastTube.new(points, widths, 2).outline, _coat.far_shade)


# Lying: the forearm lies on the upper arm, the hind cannon on the ground.
func _paint_folds() -> void:
	var v := _pose.v
	var tube := _shape.tube
	if _leg.is_hind:
		if v[BeastPose.FOLD_HIND] > 0.5 and not _leg.is_far:
			var edge := PackedVector2Array()
			for index: int in range(roundi(tube.size() * 0.7), tube.size()):
				edge.append(tube.left[index] if tube.left[index].y < tube.right[index].y else tube.right[index])
			pen.line(edge, BeastPen.INK, _line * 0.8)
		return
	var across := _leg.lower - _leg.upper
	var kneeling := v[BeastPose.FOLD_FORE] * (1.0 - v[BeastPose.OUT_B if _leg.is_far else BeastPose.OUT])
	if kneeling <= 0.02 or across.y >= absf(across.x) * 1.6:
		return
	const KNEE_POINT: int = 18
	var forearm := tube.grown(6, KNEE_POINT + 1, _get_zeros(KNEE_POINT - 5))
	var knee := BeastPen.oval(_leg.lower, Vector2.ONE * _kind.fore.radii[3] * 1.15)
	var from := lerpf(_leg.upper.x, _leg.lower.x, 0.5)
	pen.clip([Vector2(from, -400.0), Vector2(from + 400.0, -400.0), Vector2(from + 400.0, 400.0), Vector2(from, 400.0)])
	pen.ink(forearm.outline, _line)
	pen.ink(knee, _line)
	pen.unclip()
	pen.fill(forearm.outline, _color)
	pen.fill(knee, _color)
	pen.clip(forearm.outline)
	pen.fill(forearm.strip(1.4, 0.35), _shade)
	pen.unclip()


static func _get_zeros(count: int) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	out.resize(count)
	return out
