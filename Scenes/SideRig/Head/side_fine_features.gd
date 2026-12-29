class_name SideFineFeatures
extends SideFeatures
## The features of a leading character, drawn from his SideFineFace in many
## fine layers: lids with a fold and lashes, an iris with fibres and a rim,
## brows hair by hair, a nose with nostrils, lips with their own light. Moods
## bend them like those of any other face.

const _BROWN := Color("3a2226")

var _fine: SideFineFace:
	get: return visage.fine


func paint_side_eye() -> void:
	super()


func _paint_open_eye(place: Transform2D, _path: String, _lid: String, center: Vector2, is_side: bool, gaze: float = 0.0, side: float = 1.0) -> void:
	const WIDE: float = 1.1
	var nose := 1.0 if is_side else -1.0
	var openness := _face.openness * visage.openness
	var is_wide := openness > WIDE
	var lids := place * _stretch(center, Vector2(1.0, openness))
	var white := _get_lid(_fine.side_eye if is_side else _fine.eye, lids, center, nose)
	var lid := _get_lid(_fine.side_lid if is_side else _fine.lid, lids, center, nose)
	var low := _get_lid(_fine.side_low_lid if is_side else _fine.low_lid, lids, center, nose)
	# The skin round it.
	_paint_powder(lid, is_side)
	if not is_wide:
		_paint_fold_line(lid)
	# The eyeball.
	_brush.fill(white, Color("f6f1ec"))
	_brush.canvas.push_clip(white)
	if not is_side:
		var corner := low[0]
		_brush.fill(SideBrush.ellipse(corner + place.basis_xform(Vector2(0.2, -0.05)), Vector2(0.26, 0.22), 0.0, 10), Color("e2a093", 0.7))
	var small := (0.82 if is_wide else 1.0) * _face.iris
	var at := Vector2(center.x + gaze * 0.75, center.y - 0.05 + clampf(_face.gaze.y, -1.0, SideExpression.LOWEST_GAZE) * 0.6)
	var size := _fine.iris_size * small
	if is_side:
		at.x = 7.75 + clampf(_face.gaze.x, -1.0, 0.2)
		size.x *= 0.72
	if _s.face.eyes_id != &"":
		_paint_strange_iris(place * Transform2D(0.0, size, 0.0, at))
	else:
		_paint_fine_iris(place, at, size, is_side)
	var top := lid[lid.size() / 2]
	_brush.fill_faded(white, top, top + Vector2(0.0, 1.5), Color(_BROWN, 0.3), Color(_BROWN, 0.0))
	if _face.has_wet_eyes:
		_brush.fill(low + _reverse(SideBrush.shifted(low, Vector2(0.0, -0.55))), Color(SidePalette.TEAR, 0.85))
	if _s.face.eyes_id != SideEyes.SOULLESS:
		var way := -1.0 if is_side else side
		_brush.fill(place * SideBrush.ellipse(at + Vector2(way * 0.42 * (0.7 if is_side else 1.0), -0.62) * small, Vector2(0.36 if is_side else 0.42, 0.46) * small, 0.3 * way, 16), Color.WHITE)
		_brush.fill(place * SideBrush.ellipse(at + Vector2(-way * 0.45 * (0.6 if is_side else 1.0), 0.72) * small, Vector2(0.17, 0.2) * small, 0.0, 10), Color(Color.WHITE, 0.8))
	_brush.canvas.pop_clip(1)
	_paint_lid_lines(lid, low, is_side, place.x.length())
	if is_wide:
		_brush.trim(low, _BROWN, 0.6)


func _get_lid(path: String, place: Transform2D, center: Vector2, nose: float) -> PackedVector2Array:
	return place * _press_lids(SideOutline.read_shape(path), center, nose)


static func _reverse(points: PackedVector2Array) -> PackedVector2Array:
	var out := points.duplicate()
	out.reverse()
	return out


# A dark rim, a well lit from below, fibres, and the pupil's soft edge.
func _paint_fine_iris(place: Transform2D, at: Vector2, size: Vector2, _is_side: bool) -> void:
	var color := _s.colors[SidePalette.IRIS]
	_brush.fill(place * SideBrush.ellipse(at, size, 0.0, 32), color.lerp(_INK, 0.6))
	_brush.fill_faded(place * SideBrush.ellipse(at, size * 0.88, 0.0, 32), place * (at - Vector2(0.0, size.y * 0.7)), place * (at + Vector2(0.0, size.y)), color.lerp(_INK, 0.35), color.lerp(Color("ffe9b8"), 0.22))
	_brush.fill(place * SideBrush.ellipse(at, size * 0.46, 0.0, 24), Color("120c14"))


# Drawn as shapes, so that they swell and thin out; a plain line below them
# stays when the figure is far away.
func _paint_lid_lines(lid: PackedVector2Array, low: PackedVector2Array, is_side: bool, broad: float) -> void:
	var weight := _fine.lid_weight * lerpf(0.75, 1.0, clampf(broad, 0.0, 1.0))
	var way := -1.0 if is_side else signf(lid[-1].x - lid[0].x)
	var line := lid.duplicate()
	if _fine.wing != Vector2.ZERO and broad > 0.5:
		SideOutline.add_curve(line, lid[-1] + Vector2(way * _fine.wing.x * 0.55, _fine.wing.y * 0.3), lid[-1] + Vector2(way * _fine.wing.x, _fine.wing.y))
	var wide := func(t: float) -> float: return lerpf(weight.x, weight.y, smoothstep(0.0, 0.55, t)) if t < 0.55 else lerpf(weight.y, 0.03 if line.size() > lid.size() else weight.z, smoothstep(0.55, 1.0, t))
	_brush.trim(lid, _INK, 0.5)
	_brush.fill(SideBrush.band(line, wide, wide).get_outline(), _INK)
	var thin := func(t: float) -> float: return 0.02 + 0.06 * smoothstep(0.1, 0.9, t)
	_brush.fill(SideBrush.band(low, thin, thin).get_outline(), Color(_BROWN, 0.5))
	if broad < 0.5:
		return
	for index: int in _fine.lashes:
		var t := 1.0 - 0.115 * index
		_paint_lash(lid, t, Vector2(way * lerpf(1.0, 0.25, index / maxf(1.0, _fine.lashes)), -0.62 - 0.09 * index) * _fine.lash_length, 0.13)
	for index: int in _fine.low_lashes:
		_paint_lash(low, 0.95 - 0.14 * index, Vector2(way * 0.3, 0.42) * _fine.lash_length, 0.06)


func _paint_lash(on: PackedVector2Array, t: float, by: Vector2, half: float) -> void:
	var root := on[roundi(t * (on.size() - 1))]
	var bent := root + by * 0.55 + Vector2(0.0, absf(by.y) * 0.22)
	var narrow := func(share: float) -> float: return half * (1.0 - share) + 0.015
	_brush.fill(SideBrush.band(PackedVector2Array([root, bent, root + by]), narrow, narrow).get_outline(), _INK)


func _paint_fold_line(lid: PackedVector2Array) -> void:
	var high := PackedVector2Array()
	for index: int in range(lid.size() / 8, lid.size()):
		var t := float(index) / (lid.size() - 1)
		high.append(lid[index] + Vector2(0.0, -_fine.fold * (0.55 + 0.45 * sin(PI * t))))
	var thin := func(t: float) -> float: return 0.02 + 0.06 * sin(PI * t)
	_brush.fill(SideBrush.band(high, thin, thin).get_outline(), _shade.lerp(_BROWN, 0.38))


# Colour on the lid, fading towards the brow.
func _paint_powder(lid: PackedVector2Array, is_side: bool) -> void:
	if visage.lid_color.a == 0.0:
		return
	var color := visage.lid_color
	var way := -1.0 if is_side else signf(lid[-1].x - lid[0].x)
	var high := PackedVector2Array()
	for index: int in lid.size():
		var t := float(index) / (lid.size() - 1)
		high.append(lid[index] + Vector2(way * 0.45 * t * t, -0.02 - 1.15 * sin(PI * pow(t, 1.5))))
	var middle := lid[lid.size() / 2]
	_brush.fill_faded(lid + _reverse(high), middle, middle + Vector2(0.0, -1.25), color, Color(color, 0.0))


func _paint_shut_eye(place: Transform2D, view: int, eye: SideExpression.Eye) -> void:
	if eye != SideExpression.Eye.SHUT and eye != SideExpression.Eye.DOWN and eye != SideExpression.Eye.HAPPY:
		super(place, view, eye)
		return
	var line := place * SideOutline.read_shape(_SHUT_EYES[eye][view])
	if view == 1:
		line.reverse()
	_paint_powder(line, view == 1)
	_paint_lid_lines(line, line, view == 1, place.x.length())


# One shape, thickest past its middle, then a point.
func _paint_own_brow(line: PackedVector2Array) -> void:
	const PEAK: float = 0.5
	var width := _fine.brow
	var half := func(t: float) -> float: return lerpf(width.x, width.y, smoothstep(0.0, PEAK, t)) if t < PEAK else lerpf(width.y, width.z, pow((t - PEAK) / (1.0 - PEAK), 1.3))
	_brush.fill(SideBrush.band(line, half, half, 5).get_outline(), brow_color)


func paint_side_nose() -> void:
	_taper("M9.75-7.05Q9.35-7.3 9.2-6.85", _drop(-7.3), _shade.lerp(_BROWN, 0.45), 0.09)


func paint_quarter_nose() -> void:
	var place := _drop(-7.3)
	_soft(place * SideOutline.read_shape("M7-9.4Q6.6-8 6.3-6.9Q7-6.4 7.7-6.7Q7.5-8 7-9.4Z"), Vector2(7.6, -7.4), Vector2(6.3, -7.4), Color(_shade, 0.16))
	_taper("M7.35-9.6Q7.75-8.4 8.2-7.45Q8.25-6.8 7.35-6.6", place, _shade.lerp(_BROWN, 0.5), 0.09)


func paint_front_nose() -> void:
	var place := _drop(-7.3)
	_soft(place * SideOutline.read_shape("M-.25-9.6Q-.6-8-1.05-6.9Q-.5-6.5 .3-6.6Q-.1-8-.25-9.6Z"), Vector2(0.2, -7.4), Vector2(-1.1, -7.4), Color(_shade, 0.2))
	_taper("M-.6-6.7Q0-6.35 .65-6.75", place, _shade.lerp(_BROWN, 0.5), 0.09)


func paint_mouth(middle: float, wide: float, is_side: bool = false) -> void:
	var before := _brush.canvas.transform
	_brush.canvas.transform = before * Transform2D(0.0, Vector2(0.0, _fine.mouth_down))
	super(middle, wide, is_side)
	_brush.canvas.transform = before


func paint_side_ear(by: float) -> void:
	super(by)
	if SideRace.has_fur(_s.look.race):
		return
	_paint_inner_ear(_drop(-10.2) * Transform2D(0.0, Vector2(by, 0.0)))


func _paint_inner_ear(place: Transform2D) -> void:
	var deep := _shade.lerp(_BROWN, 0.28)
	_soft(place * SideOutline.read_shape("M-2.2-11.5Q-3.9-11.9-3.8-10.3Q-3.5-9.2-2.6-8.7Q-1.7-9.4-1.9-10.2Q-2.6-10.5-2.2-11.5Z"), Vector2(-2.4, -11.0), Vector2(-3.6, -8.8), Color(deep, 0.35))
	_taper("M-2.2-12.5Q-4.7-13.1-4.75-10.9Q-4.4-9.3-3.3-8.4", place, deep, 0.09)


func fill_ears(is_front: bool) -> void:
	super(is_front)
	if not is_front or SideRace.has_fur(_s.look.race):
		return
	for side: float in [1.0, -1.0]:
		var place := _drop(-10.2) * Transform2D(0.0, Vector2(side * 0.89, 1.0), 0.0, Vector2.ZERO)
		_soft(place * SideOutline.read_shape("M9.4-12.2Q10.9-12.4 10.6-10.2Q10-8.6 9.2-8.4Z"), Vector2(10.6, -11.0), Vector2(9.2, -10.0), Color(_shade.lerp(_BROWN, 0.3), 0.7))


func _paint_shut_mouth(place: Transform2D) -> void:
	var bend := _face.bend
	var way := maxf(bend, 0.0) * Vector3(-0.3, 0.3, 0.75) + maxf(-bend, 0.0) * Vector3(0.6, 0.1, -0.6)
	way += _face.wide * Vector3(-0.9 if bend > 0.0 else 0.7, 0.0, 0.4 if bend > 0.0 else -0.5)
	var corner := Vector2(_fine.mouth_half + way.y, -4.85 + way.x)
	var left := Vector2(-corner.x - 0.3 * _face.tilt, corner.y - 0.9 * _face.tilt)
	var right := corner + Vector2(0.0, 0.3 * _face.tilt)
	# Between the lips: a dip under the upper one's middle.
	var line := PackedVector2Array([left])
	SideOutline.add_curve(line, Vector2(-1.0, -5.05 + way.z * 0.8), Vector2(-0.35, -4.95 + way.z * 0.62))
	SideOutline.add_curve(line, Vector2(0.0, -4.86 + way.z * 0.62), Vector2(0.35, -4.95 + way.z * 0.62))
	SideOutline.add_curve(line, Vector2(1.0, -5.05 + way.z * 0.8), right)
	var sink := Vector2(0.0, way.z * 0.4)
	var top := _bend_lip(_fine.lip_top, left, right, sink)
	var low := _bend_lip(_fine.lip_low, left, right, sink)
	var color := lip_color
	var strength := _fine.lip_strength
	_brush.fill_faded(place * (line + _reverse(low)), place * Vector2(0.0, -4.9 + way.z), place * Vector2(0.0, -3.1 + way.z * 0.4), Color(color.lightened(0.08), strength), Color(color.darkened(0.08), strength * 0.9))
	_brush.fill(place * (line + _reverse(top)), Color(color.darkened(0.2), strength))
	if _fine.gloss > 0.0:
		_brush.fill(place * SideBrush.ellipse(Vector2(0.45, -4.12) + sink, Vector2(0.5, 0.17), -0.08, 14), Color(Color.WHITE, _fine.gloss))
		_brush.fill(place * SideBrush.ellipse(Vector2(-0.5, -4.1) + sink, Vector2(0.22, 0.12), 0.08, 10), Color(Color.WHITE, _fine.gloss * 0.7))
	var under := place * Vector2(0.0, -2.95 + way.z * 0.4)
	_brush.fill(SideBrush.ellipse(under + Vector2(0.0, 0.05), Vector2(0.55 * place.x.x, 0.12), 0.0, 16), Color(_shade, 0.75))
	var thick := func(t: float) -> float: return 0.02 + 0.07 * pow(sin(PI * t), 0.6)
	_brush.trim(place * line, _BROWN.lerp(SidePalette.MOUTH, 0.5), 0.2)
	_brush.fill(place * SideBrush.band(line, thick, thick, 1).get_outline(), _BROWN.lerp(SidePalette.MOUTH, 0.5))


# The lips' edge ends at the corners of the mouth, wherever a mood has them.
static func _bend_lip(path: String, left: Vector2, right: Vector2, sink: Vector2) -> PackedVector2Array:
	var edge := SideOutline.read_shape(path).duplicate()
	var from := edge[0]
	var to := edge[-1]
	for index: int in edge.size():
		var t := (edge[index].x - from.x) / (to.x - from.x)
		var drag := (left - from).lerp(right - to, t)
		var hold := pow(absf(t * 2.0 - 1.0), 1.5)
		edge[index] += Vector2(drag.x, drag.y * hold) + sink * (1.0 - hold)
	return edge


# Both lips follow the wavering line, thinner than at rest, and end in points.
func _paint_tense_mouth(place: Transform2D) -> void:
	var line := SideOutline.read_shape(_LINES[_face.mouth])
	var top := PackedVector2Array()
	var low := PackedVector2Array()
	for index: int in line.size():
		var full := pow(sin(PI * index / (line.size() - 1.0)), 0.7)
		top.append(line[index] - Vector2(0.0, 0.55 * full))
		low.append(line[index] + Vector2(0.0, 0.85 * full))
	_brush.fill(place * (line + _reverse(low)), Color(lip_color, _fine.lip_strength))
	_brush.fill(place * (line + _reverse(top)), Color(lip_color.darkened(0.2), _fine.lip_strength))
	var thick := func(t: float) -> float: return 0.03 + 0.14 * pow(sin(PI * t), 0.6)
	_brush.fill(place * SideBrush.band(line, thick, thick, 1).get_outline(), _BROWN.lerp(SidePalette.MOUTH, 0.5))


func _paint_bared_teeth(place: Transform2D) -> void:
	_paint_lips_round(place * SideOutline.read_shape(_BARED[_face.mouth]))
	super(place)


func _paint_lips_round(mouth: PackedVector2Array) -> void:
	for ring: PackedVector2Array in Geometry2D.offset_polygon(mouth, 0.5, Geometry2D.JOIN_ROUND):
		_brush.fill(ring, Color(lip_color, _fine.lip_strength))


func _paint_open_mouth(mouth: PackedVector2Array, tongue: Vector2, wide: float, place := Transform2D(), teeth: float = NAN) -> void:
	_paint_lips_round(mouth)
	super(mouth, tongue, wide, place, teeth)


# A shape whose colour runs out towards `to`.
func _soft(points: PackedVector2Array, from: Vector2, to: Vector2, color: Color) -> void:
	_brush.fill_faded(points, from, to, color, Color(color, 0.0))


# A line that swells in the middle and thins out.
func _taper(path: String, place: Transform2D, color: Color, half: float) -> void:
	var wide := func(t: float) -> float: return half * (0.25 + 0.75 * sin(PI * t))
	_brush.fill(SideBrush.band(place * SideOutline.read_shape(path), wide, wide, 2).get_outline(), color)
