class_name SideHipPainter
extends RefCounted
## Both legs seen from front or back. The trousers are one piece: no ink
## between the thighs, only a soft shade, and a line that grows from nothing
## where the legs really part. Shoes point at us or show their heels.

const LINE := SideBrush.LINE


class Leg:
	extends RefCounted
	var hip: Vector2
	var knee: Vector2
	var ankle: Vector2
	var thigh: PackedVector2Array
	var knee_shape: PackedVector2Array
	var shaft: PackedVector2Array
	var crease: PackedVector2Array
	var shoe: PackedVector2Array
	## Shown by a lifted heel; may be empty.
	var sole: PackedVector2Array
	var sole_edge: PackedVector2Array
	var shoe_side: PackedVector2Array
	## Leaning away from us, 0..1.
	var thigh_slope: float
	var shin_slope: float
	## The shin is folded back behind the thigh.
	var is_folded: bool
	## 0 the leg nearer to us, up to 1 the one far behind it.
	var deep: float
	var top: float = 5.8
	var taper: float = 2.5

	func get_shapes() -> Array[PackedVector2Array]:
		var out: Array[PackedVector2Array] = [thigh, knee_shape, shaft, shoe]
		if not sole.is_empty():
			out.append(sole)
		return out

	## Middle (x, y) and half width (z) of the thigh at height `y`.
	func at_height(y: float) -> Vector3:
		var t := clampf((y - hip.y) / maxf(1.0, knee.y - hip.y), 0.0, 1.0)
		return Vector3(hip.x + (knee.x - hip.x) * t, y, top - taper * t)


## The trousers right under the coat, to take its shadow.
var yoke: PackedVector2Array

var _brush: SideBrush
var _s: SideSubject
var _front_leg: Leg
var _back_leg: Leg
var _left: Leg
var _right: Leg
var _top: float ## Where the trousers come out of the coat.
var _part: float ## Height at which the legs part.
var _thigh_top: float = 5.8 ## Half a thigh at the hip, and how much less at the knee.
var _thigh_taper: float = 2.5
var _way: float ## 1 when the leg behind is on the right.


func _init(brush: SideBrush, subject: SideSubject, skirt: PackedVector2Array) -> void:
	_brush = brush
	_s = subject
	if _s.is_lead:
		_thigh_top = 4.7
		_thigh_taper = 1.4
	var gap := _s.depth[SideRig.AN] - _s.depth[SideRig.AN_B]
	var ahead := SideRig.NEAR if gap > 0.5 else SideRig.FAR
	_front_leg = _make_leg(ahead, 0.0)
	_back_leg = _make_leg(1 - ahead, clampf((absf(gap) - 3.0) / 22.0, 0.0, 1.0))
	var is_behind_right := _back_leg.hip.x > _front_leg.hip.x
	_right = _back_leg if is_behind_right else _front_leg
	_left = _front_leg if is_behind_right else _back_leg
	_way = 1.0 if is_behind_right else -1.0
	_paint_leg(_back_leg)
	_cast_skirt(_back_leg, skirt, Vector2(1.4, 4.4))
	_paint_leg(_front_leg)
	_cast_skirt(_front_leg, skirt, Vector2(1.2, 3.6))
	if not _s.is_plain:
		_paint_seat()
	if _s.has_bare_legs:
		_paint_shorts()


func _cast_skirt(leg: Leg, skirt: PackedVector2Array, shift: Vector2) -> void:
	if not skirt.is_empty():
		_brush.cast(leg.get_shapes(), [skirt], shift, 1.0)


# Short trousers under a short skirt, for a leg thrown high.
func _paint_shorts() -> void:
	for leg: Leg in [_back_leg, _front_leg]:
		_brush.fill(SideBrush.limb(leg.hip, leg.hip.lerp(leg.knee, SideLegPainter.SHORTS), _thigh_top, _thigh_top - _thigh_taper * SideLegPainter.SHORTS), _s.colors[SidePalette.SASH_DARK])


func _make_leg(side: int, deep: float) -> Leg:
	var leg := Leg.new()
	var is_front := _s.is_front
	leg.deep = deep
	leg.top = _thigh_top
	leg.taper = _thigh_taper
	leg.knee = _s.joint(SideRig.KN, side)
	leg.hip = _s.joint(SideRig.HIP, side)
	leg.hip.y += clampf((leg.knee.y - leg.hip.y) * 0.1, 0.0, 2.2)
	leg.ankle = _s.joint(SideRig.AN, side)
	var toe := _s.joint(SideRig.TOE, side)
	var drop := leg.ankle.y - leg.knee.y - 6.0
	if is_front:
		# Fully folded, the toes still show under the knee: no stump.
		var hang := (sqrt(drop * drop + 9.0) - drop) / 2.0
		leg.ankle.y += hang
		toe.y += hang
	leg.thigh_slope = _s.get_slope(SideRig.HIP, SideRig.KN, side, _s.frame.body.thigh)
	leg.shin_slope = _s.get_slope(SideRig.KN, SideRig.AN, side, _s.frame.body.shin)
	leg.is_folded = is_front and _s.get_lead(SideRig.KN, SideRig.AN, side) < -13.0
	leg.thigh = SideBrush.limb(leg.hip, leg.knee, _thigh_top, 4.2 if _s.is_sturdy else 3.3, 0.1)
	leg.knee_shape = SideBrush.limb(leg.knee, leg.knee.lerp(leg.ankle, 0.5), 4.15 if _s.is_sturdy else 3.25, 3.4 if _s.is_sturdy else 2.6, 0.1)
	leg.shaft = SideBrush.limb(leg.knee, leg.knee.lerp(leg.ankle, 0.97), 4.0 if _s.is_sturdy else 3.1, 3.7 if _s.is_sturdy else 2.0 if _s.has_bare_legs else 2.9) if _s.has_shoes else _get_shaft(leg)
	var crease := PackedVector2Array([Vector2(-1.9, 1.4), Vector2(-0.9, 2.4), Vector2(0.9, 2.5), Vector2(1.8, 1.5)])
	if not is_front:
		crease = PackedVector2Array([Vector2(-2.0, 2.2), Vector2(-0.7, 1.6), Vector2(0.7, 1.6), Vector2(2.0, 2.2)])
	leg.crease = SideBrush.shifted(SideBrush.curve(crease), leg.knee)
	_shape_shoe(leg, toe, _s.joint(SideRig.SOLE, side))
	return leg


func _shape_shoe(leg: Leg, toe: Vector2, heel: Vector2) -> void:
	var width := (3.4 if _s.is_front else 3.0) * (1.22 if _s.is_sturdy else 1.0)
	var top := leg.ankle + Vector2(0.0, 0.4)
	var low := maxf(leg.ankle.y + 2.0, toe.y - 1.1) if _s.is_front else maxf(leg.ankle.y + 1.4, heel.y - 1.6)
	var length := maxf(low - top.y, 0.001)
	var outline := PackedVector2Array([Vector2(0.0, -1.9)])
	for half: Vector2 in [Vector2(2.3, -0.8), Vector2(width * 0.88, length * 0.55), Vector2(width, length), Vector2(width * 0.82, length + width * 0.72)]:
		outline.append(half)
	outline.append(Vector2(0.0, length + width * 0.86))
	for half: Vector2 in [Vector2(-width * 0.82, length + width * 0.72), Vector2(-width, length), Vector2(-width * 0.88, length * 0.55), Vector2(-2.3, -0.8)]:
		outline.append(half)
	leg.shoe = SideBrush.shifted(SideBrush.blob(outline), top)
	leg.shoe_side = SideBrush.shifted(PackedVector2Array([Vector2(-2.4, -4.0), Vector2(-width * 0.82, length + 6.0)]), top)
	leg.sole_edge = SideBrush.shifted(PackedVector2Array([Vector2(-6.0, length + width * 0.86), Vector2(6.0, length + width * 0.86)]), top)
	if _s.is_back and toe.y - heel.y > 1.5:
		leg.sole = SideBrush.limb(Vector2(leg.ankle.x, low), Vector2(leg.ankle.x, toe.y - 1.4), 2.6, 2.7)


# Where the boot's cuff is, and the direction across it.
static func _get_cuff(leg: Leg) -> PackedVector2Array:
	var down := Vector2(leg.ankle.x - leg.knee.x, maxf(8.0, leg.ankle.y - leg.knee.y)).normalized()
	return PackedVector2Array([leg.knee.lerp(leg.ankle, 0.4), Vector2(-down.y, down.x)])


static func _get_shaft(leg: Leg) -> PackedVector2Array:
	var cuff := _get_cuff(leg)
	var middle := leg.knee.lerp(leg.ankle, 0.6)
	var end := leg.knee.lerp(leg.ankle, 0.98)
	var side := cuff[1]
	var left := ShapeCanvas.smooth(PackedVector2Array([cuff[0] + side * 3.1, middle + side * 3.05, end + side * 2.1]), 8)
	left.append_array(ShapeCanvas.smooth(PackedVector2Array([end - side * 2.1, middle - side * 3.05, cuff[0] - side * 3.1]), 8))
	return left


## `color` turning to `dark` the further behind the leg is.
func _tone(leg: Leg, color: int, dark: int, more: float = 0.0) -> Color:
	return _s.colors[color].lerp(_s.colors[dark], clampf(leg.deep * 0.55 + more, 0.0, 1.0))


# Cloth is lit at the hips and darkens towards the knee, so both thighs have
# the same colour where they meet.
func _get_cloth_end(leg: Leg) -> Color:
	var more := leg.shin_slope * 0.6 if _s.has_shoes else leg.thigh_slope * 0.3
	return _s.colors[SidePalette.PANTS].lerp(_s.colors[SidePalette.PANTS_MID], clampf(leg.deep * 0.45 + more, 0.0, 1.0))


func _get_cloth_start(leg: Leg) -> Color:
	return _get_cloth_end(leg) if _s.has_shoes else _s.colors[SidePalette.PANTS]


func _fill_cloth(points: PackedVector2Array, leg: Leg) -> void:
	_brush.fill_faded(points, leg.hip, leg.knee, _get_cloth_start(leg), _get_cloth_end(leg))


func _add_thigh(leg: Leg) -> void:
	_brush.add(leg.thigh, _get_cloth_start(leg))
	_brush.fade_piece(leg.hip, leg.knee, _get_cloth_end(leg))
	if leg == _left:
		# The right leg's dark side faces the other leg: _shade_inside.
		_brush.shade_area(SideSubject.form(leg.hip, leg.knee, _thigh_top, 3.3), _get_shade(leg))


func _get_shade(leg: Leg) -> Color:
	return _tone(leg, SidePalette.PANTS_DARK, SidePalette.PANTS_MID_DARK, leg.thigh_slope * 0.5)


func _paint_leg(leg: Leg) -> void:
	if _s.has_shoes:
		_paint_jeans(leg)
		return
	_brush.add(leg.knee_shape, _tone(leg, SidePalette.PANTS, SidePalette.KNEE_SHADE, 0.3 + leg.shin_slope * 0.6))
	_add_thigh(leg)
	_brush.flush()
	_brush.trim(leg.crease, _get_shade(leg), 0.9)
	_paint_sole(leg)
	if leg.is_folded:
		_paint_shoe(leg)
	_paint_boot(leg)
	if leg.is_folded:
		_add_thigh(leg)
		_brush.flush()
		_brush.trim(leg.crease, _get_shade(leg), 0.9)
	else:
		_paint_shoe(leg)


func _paint_jeans(leg: Leg) -> void:
	_paint_sole(leg)
	if leg.is_folded:
		_paint_shoe(leg)
	var cloth := _get_cloth_end(leg)
	_brush.add(leg.shaft, cloth)
	_brush.shade_area(SideSubject.form(leg.knee.lerp(leg.ankle, 0.1), leg.ankle, 3.3, 2.9), _get_shade(leg))
	_brush.add(leg.knee_shape, cloth)
	_add_thigh(leg)
	_brush.flush()
	if not leg.is_folded:
		_paint_shoe(leg)


func _paint_sole(leg: Leg) -> void:
	if not leg.sole.is_empty():
		_brush.draw(leg.sole, _s.colors[SidePalette.SHOE].lightened(0.28) if _s.is_lead and _s.has_shoes else _tone(leg, SidePalette.SOLE, SidePalette.SOLE_FAR))


func _paint_boot(leg: Leg) -> void:
	var dark := 0.15 + leg.shin_slope * 0.7
	_brush.add(leg.shaft, _tone(leg, SidePalette.BOOT_LIGHT, SidePalette.BOOT_FAR, dark))
	_brush.shade_area(SideSubject.form(leg.knee.lerp(leg.ankle, 0.3), leg.ankle, 3.2, 2.2), _tone(leg, SidePalette.BOOT, SidePalette.BOOT_FAR_DARK, dark))
	_brush.flush()
	var cuff := _get_cuff(leg)
	var reach := 2.8 + SideLine.outline(0.3)
	_brush.line_around(PackedVector2Array([cuff[0] - cuff[1] * reach, cuff[0] + cuff[1] * reach]), 1.7, 1.7)
	_brush.trim(PackedVector2Array([cuff[0] - cuff[1] * 2.8, cuff[0] + cuff[1] * 2.8]), _tone(leg, SidePalette.GOLD, SidePalette.GOLD_SHADE, leg.shin_slope * 0.5), 1.7)


func _paint_shoe(leg: Leg) -> void:
	_brush.add(leg.shoe, _tone(leg, SidePalette.BOOT_LIGHT if _s.is_lead and not _s.has_shoes else SidePalette.SHOE, SidePalette.BOOT_FAR if _s.is_lead and not _s.has_shoes else SidePalette.SHOE_MID, leg.shin_slope * 0.4))
	_brush.shade_line(leg.shoe_side, 2.2, _tone(leg, SidePalette.BOOT if _s.is_lead and not _s.has_shoes else SidePalette.SHOE_DARK, SidePalette.BOOT_FAR_DARK if _s.is_lead and not _s.has_shoes else SidePalette.SHOE_MID_DARK, leg.shin_slope * 0.4))
	_brush.flush()
	if _s.is_plain:
		return
	_brush.canvas.push_clip(leg.shoe)
	if _s.is_lead and _s.has_shoes:
		_brush.trim(leg.sole_edge, _s.colors[SidePalette.SHOE].lightened(0.28), 1.3)
	else:
		_brush.trim(leg.sole_edge, _tone(leg, SidePalette.SOLE, SidePalette.SOLE_FAR), 2.4)
	_brush.canvas.pop_clip(1)


# Middle (x) between the thighs at a height, and the gap there (z).
func _get_seam(y: float) -> Vector3:
	var right := _right.at_height(y)
	var left := _left.at_height(y)
	return Vector3((right.x - right.z + left.x + left.z) / 2.0, y, right.x - right.z - left.x - left.z)


# The edge of the leg behind that shows beside the one ahead of it.
func _get_wipe(y: float) -> float:
	if y < _part:
		return _get_seam(y).x - _way * 0.3
	var ahead := _front_leg.at_height(y)
	var full := ahead.x + _way * (ahead.z + LINE)
	var start := _get_seam(_part).x
	if _way * (full - start) <= 0.0:
		return full
	return lerpf(start, full, clampf((y - _part) / 6.0, 0.0, 1.0))


func _paint_seat() -> void:
	const PART_GAP: float = 2.6
	const RAISED: float = 0.7
	_top = minf(_front_leg.hip.y, _back_leg.hip.y) - 2.0
	var end := INF
	for leg: Leg in [_front_leg, _back_leg]:
		end = minf(end, leg.knee.y + 1.5)
		if _s.is_back:
			end = minf(end, leg.ankle.y - 6.0)
	_part = _top + 4.0
	while _part < end and _get_seam(_part).z < PART_GAP:
		_part += 0.5
	_part = _top + (_part - _top) * RAISED
	_fill_seat(_left, 0.3)
	_fill_seat(_right, -0.3)
	var run := minf(6.0, _back_leg.knee.y + 2.0 - _part)
	if run > 0.5:
		_sharpen_part(run)
	if not _s.has_shoes:
		_brush.trim(_back_leg.crease, _tone(_back_leg, SidePalette.PANTS_DARK, SidePalette.PANTS_MID_DARK), 0.9)
		if _s.is_front:
			_brush.trim(_front_leg.crease, _s.colors[SidePalette.PANTS_DARK], 0.9)
	_shade_inside()
	_paint_crease(run)
	var low := _top + 14.0
	yoke = PackedVector2Array([_get_edge(_left, _top, -1.0), _get_edge(_right, _top, 1.0), _get_edge(_right, low, 1.0), _get_edge(_left, low, -1.0)])


static func _get_edge(leg: Leg, y: float, way: float) -> Vector2:
	var at := leg.at_height(y)
	return Vector2(at.x + way * at.z, y)


# Covers the ink between the thighs down to where the legs part.
func _fill_seat(leg: Leg, over: float) -> void:
	const STEPS: int = 8
	var points := PackedVector2Array()
	var outer := PackedVector2Array()
	for index: int in STEPS + 1:
		var y := _top + (_part - _top) * index / STEPS
		var middle := _get_seam(y).x
		if index < STEPS:
			points.append(Vector2(middle + over, y))
		var at := leg.at_height(y)
		var way := signf(over)
		var x := at.x
		if y >= leg.knee.y - 4.0:
			x += way * clampf(minf(at.z - 1.6, (middle - at.x) * way - 3.4), 0.0, 9.0)
		outer.append(Vector2(x, y))
	points.append(Vector2(_get_seam(_part - 2.5).x + over, _part - 2.5))
	points.append(Vector2(_get_seam(_part).x - over * 4.0, _part))
	outer.reverse()
	_fill_cloth(points + outer, leg)


# Wipes the ink's edge on the leg behind, so the line starts at a point.
func _sharpen_part(run: float) -> void:
	const STEPS: int = 8
	var points := PackedVector2Array()
	var outer := PackedVector2Array()
	for index: int in STEPS:
		var y := _part - 2.8 + 2.7 * index if index < 2 else _part + run * (index - 2) / 5.0
		var x := _get_wipe(y)
		points.append(Vector2(x, y))
		outer.append(Vector2(x + _way * 4.0, y))
	outer.reverse()
	_brush.canvas.push_clip(_back_leg.thigh)
	_fill_cloth(points + outer, _back_leg)
	_brush.canvas.pop_clip(1)


func _get_inner(y: float) -> float:
	var right := _right.at_height(y)
	var edge := right.x - right.z
	if _left != _front_leg:
		return edge
	var left := _left.at_height(y)
	return maxf(edge, left.x + left.z + LINE)


# The dark inside of the right leg, like the left leg's dark side.
func _shade_inside() -> void:
	const STEPS: int = 8
	var from := _part - 2.5
	var to := _right.knee.y - 0.5
	if to <= from + 4.0:
		return
	var tip := _get_seam(from)
	var part := _get_seam(_part - 0.01)
	var points := PackedVector2Array([Vector2(tip.x, tip.y), Vector2(part.x, part.y)])
	for index: int in STEPS + 1:
		var y := _part + (to - _part) * index / STEPS
		var edge := _get_edge(_right, y, -1.0).x
		points.append(Vector2(maxf(_get_wipe(y), edge - 1.0) if _left == _front_leg else _get_inner(y) - 1.0, y))
	var right := PackedVector2Array([Vector2(tip.x, tip.y)])
	for bulge: Vector2 in [Vector2(0.3, 2.2), Vector2(0.6, 2.1), Vector2(0.85, 1.1), Vector2(1.0, 0.0)]:
		var y := lerpf(from, to, bulge.x)
		right.append(Vector2(_get_inner(y) + bulge.y, y))
	right = SideBrush.curve(right)
	right.reverse()
	_brush.canvas.push_clip(_right.thigh)
	_brush.fill(points + right, _get_shade(_right))
	_brush.canvas.pop_clip(1)


# The line up the middle, sharp and pale at its upper end.
func _paint_crease(run: float) -> void:
	const STEPS: int = 6
	var peak := _part - clampf(_part - _top - 5.0, 1.5, 5.5)
	var base := _part + minf(3.0, maxf(0.5, run))
	var left := PackedVector2Array()
	var right := PackedVector2Array()
	for index: int in STEPS + 1:
		var t := float(index) / STEPS
		var y := lerpf(peak, base, t)
		var ahead := _front_leg.at_height(y)
		var open := clampf((y - _part) / 1.5, 0.0, 1.0)
		var x := lerpf(_get_seam(minf(y, _part)).x, (_get_wipe(y) + ahead.x + _way * ahead.z) / 2.0, open)
		var half := 0.42 * pow(minf(1.0, t * 1.6), 0.7) * (1.0 - 0.6 * open)
		left.append(Vector2(x - half, y))
		right.append(Vector2(x + half, y))
	right.reverse()
	_brush.canvas.fill_gradient(left + right, Vector2(0.0, peak), Vector2(0.0, base), [0.0, 0.45], [_s.colors[SidePalette.SEAM], SideBrush.INK])
