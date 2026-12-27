class_name SideFeatures
extends RefCounted
## Eyes, brows, mouth, nose, ears and tears, drawn from a SideExpression the
## same way for every head; a head's numbers here make its face its own. In
## the head's own space. In profile there is one eye, close to the nose,
## with the iris at its front edge, so the look goes where the face goes.

const _INK := SidePalette.INK
const _EYE_AT := Vector2(4.5, -11.2)
const _EYE := "M2.3-10.7Q3-12.7 4.7-12.7Q6.2-12.5 6.6-11.2Q5.6-9.8 4.4-9.8Q3-9.9 2.3-10.7Z"
const _LID := "M2.2-11.1Q3-12.8 4.6-12.8Q6-12.7 6.7-11.5"
const _LASHES := "M2.2-11Q3-12.9 4.7-12.9Q6.2-12.8 7-11.5"
const _SIDE_EYE_AT := Vector2(8.4, -11.2)
const _SIDE_EYE := "M8.4-12.6Q8.9-11.2 8.2-9.9Q6.2-9.9 5-11.2Q6.2-12.7 8.4-12.6Z"
const _SIDE_LID := "M8.7-12.6Q6.5-13.2 4.8-11.5"
const _SIDE_LASHES := "M8.7-12.6Q6.4-13.3 4.2-11.3"
## By way of shutting: seen from the front, and from the side.
const _SHUT_EYES: Dictionary[SideExpression.Eye, Array] = {
	SideExpression.Eye.SHUT: ["M2.4-11Q4.4-9.6 6.6-11", "M4.8-11.3Q6.6-10 8.5-10.9"],
	SideExpression.Eye.DOWN: ["M2.4-11Q4.4-9.6 6.6-11", "M4.8-11.3Q6.6-10 8.5-10.9"],
	SideExpression.Eye.HAPPY: ["M2.4-10.4Q4.5-13.2 6.6-10.4", "M4.8-10.4Q6.8-13.2 8.5-10.6"],
	SideExpression.Eye.SQUINT: ["M6.6-12.4L2.8-11L6.6-9.8", "M5-12.5L8.3-11.1L5-9.8"],
	SideExpression.Eye.STRAIN: ["M2.4-10.8Q4.6-10.4 6.8-11.6", "M4.8-11.6Q6.6-10.4 8.5-10.9"],
	SideExpression.Eye.LINE: ["M2.4-11.1L6.7-10.9", "M4.8-11L8.5-11.1"],
}
const _MOUTH_Y: float = -4.9
const _TALKING := "M-1.6-5.6Q0-5.2 1.6-5.6Q1.1-3.5 0-3.5Q-1.1-3.5-1.6-5.6Z"
const _OPEN_MOUTHS: Dictionary[SideExpression.Mouth, String] = {
	SideExpression.Mouth.LAUGH: "M-2.3-5.8Q0-5.2 2.3-5.8Q1.8-2.9 0-2.9Q-1.8-2.9-2.3-5.8Z",
	SideExpression.Mouth.WAIL: "M0-6.2Q2.3-5.9 2.1-3.4Q0-4.1-2.1-3.4Q-2.3-5.9 0-6.2Z",
}

## The brow's line, and whether hair so pale needs an ink edge.
var brow_width: float = 0.75
var brow_color := _INK
var has_brow_edge: bool = false
## Of painted lips; clear: only a line.
var lip_color := Color.TRANSPARENT
var has_lashes: bool = false
var has_bags: bool = false
var eye_size: float = 1.0
## A head whose beard covers the mouth paints it later.
var hides_mouth: bool = false
var nose_color: Color

var _brush: SideBrush
var _s: SideSubject
var _skull: SideSkull
var _face: SideExpression
var _shade: Color


func _init(brush: SideBrush, s: SideSubject, skull: SideSkull, expression: SideExpression) -> void:
	_brush = brush
	_s = s
	_skull = skull
	_face = expression
	_shade = s.colors[SidePalette.SKIN_DARK]
	nose_color = _shade


func paint_side_eye() -> void:
	var by := Vector2(0.0, _skull.get_drop(_SIDE_EYE_AT.y))
	var place := _grow(Vector2(8.6, -11.2), eye_size, by)
	if has_bags:
		_line("M5.2-8.7Q6.8-7.9 8.2-8.9", place, _shade, 0.65)
	if _face.eye == SideExpression.Eye.OPEN:
		_paint_open_eye(place, _SIDE_EYE, _SIDE_LASHES if has_lashes else _SIDE_LID, _SIDE_EYE_AT, true)
	elif _face.eye == SideExpression.Eye.SPIRAL:
		_paint_spiral(place * Vector2(6.5, -11.2))
	else:
		_paint_shut_eye(place, 1)
	var end := 8.8 + (brow_width - 0.75) * 0.3
	_paint_brow(_get_brow(Vector2(end, -14.4), Vector2(6.8, -15.7), Vector2(4.5, -14.4), 0.85), Transform2D(0.0, by + Vector2(0.0, -1.6 * (eye_size - 1.0))))


## Both eyes of a face seen from the front or half turned; there the far one
## is narrow behind the bridge of the nose.
func paint_eyes(is_quarter: bool) -> void:
	for side: float in [1.0, -1.0]:
		var place := Transform2D(0.0, Vector2(side * 0.87, 1.0), 0.0, Vector2.ZERO)
		var gaze := _face.gaze.x * side
		if is_quarter:
			place = Transform2D(0.0, Vector2(0.42 if side > 0.0 else -0.92, 1.0), 0.0, Vector2(6.3 if side > 0.0 else 6.4, 0.0))
			gaze = (_face.gaze.x * 0.6 + 0.45) * side
		place.origin += Vector2(0.0, _skull.get_drop(_EYE_AT.y))
		_paint_eye(place * _grow(_EYE_AT, eye_size), gaze, side)
		var inner := Vector2(2.3 - brow_width * 0.2, -14.5)
		_paint_brow(_get_brow(inner, Vector2(4.4, -15.7), Vector2(6.8 + brow_width * 0.2, -14.4), 1.0), place * Transform2D(0.0, Vector2(0.0, -1.6 * (eye_size - 1.0))))


func _paint_eye(place: Transform2D, gaze: float, side: float) -> void:
	if has_bags:
		_line("M2.7-8.6Q4.4-7.8 6.3-8.9", place, _shade, 0.65)
	if _face.eye == SideExpression.Eye.OPEN:
		_paint_open_eye(place, _EYE, _LASHES if has_lashes else _LID, _EYE_AT, false, gaze, side)
	elif _face.eye == SideExpression.Eye.SPIRAL:
		_paint_spiral(place * _EYE_AT)
	else:
		_paint_shut_eye(place, 0)


func _paint_open_eye(place: Transform2D, path: String, lid: String, center: Vector2, is_side: bool, gaze: float = 0.0, side: float = 1.0) -> void:
	const WIDE: float = 1.1
	var openness := _face.openness
	var is_wide := openness > WIDE
	var lids := place * _stretch(center, Vector2(openness if is_wide else 1.0, openness))
	var white := lids * SideOutline.read_shape(path)
	var small := 0.8 if is_wide else 1.0
	var iris := Vector2(center.x + gaze * 0.7, center.y + clampf(_face.gaze.y, -1.0, 1.2) * 0.6)
	var pupil := iris + Vector2(0.0, -0.1)
	var glint := iris + Vector2(side * 0.45, -0.65)
	var size := Vector2(1.25, 1.65) * small
	if is_side:
		iris.x = 7.85 + clampf(_face.gaze.x, -1.0, 0.2)
		pupil = iris + Vector2(0.25, -0.1)
		glint = iris + Vector2(-0.4, -0.6)
		size = Vector2(1.05, 1.6) * small
	var eyes_id := _s.face.eyes_id
	_note_eye(place * iris, size.y)
	_brush.fill(white, SideEyes.get_colors(eyes_id)[SideEyes.WHITE] if eyes_id != &"" else SidePalette.EYE_WHITE)
	_brush.canvas.push_clip(white)
	if eyes_id != &"":
		_paint_strange_iris(place * Transform2D(0.0, size, 0.0, iris))
	else:
		_brush.fill(place * SideBrush.ellipse(iris, size, 0.0, 14), _s.colors[SidePalette.IRIS])
		_brush.fill(place * SideBrush.ellipse(pupil, size * Vector2(0.56, 0.63), 0.0, 10), _INK)
	if _face.has_wet_eyes:
		_brush.fill(place * PackedVector2Array([center + Vector2(-4.0, 0.7), center + Vector2(2.4, 0.7), center + Vector2(2.4, 2.4), center + Vector2(-4.0, 2.4)]), Color(SidePalette.TEAR, 0.9))
	_brush.canvas.pop_clip(1)
	if eyes_id != SideEyes.SOULLESS:
		_brush.fill(place * SideBrush.ellipse(glint, Vector2(0.38, 0.45), 0.0, 8), Color.WHITE)
	_line(lid, lids, _INK, 1.0)
	if is_wide:
		_brush.line(white, _INK, 0.6, true)


# For the light the stage puts around an eye.
func _note_eye(center: Vector2, radius: float) -> void:
	var spot := _brush.canvas.transform * center
	_s.face.eye_spots.append(Vector3(spot.x, spot.y, radius))


func _paint_strange_iris(place: Transform2D) -> void:
	# In soft edges, one pixel each.
	const DETAIL_PX: float = 5.0
	var canvas := _brush.canvas
	var before := canvas.transform
	canvas.transform = before * place
	SideEyes.paint_iris(canvas, _s.face.eyes_id, _s.face.eyes_time, place.y.length() / canvas.feather > DETAIL_PX)
	canvas.transform = before


func _paint_shut_eye(place: Transform2D, view: int) -> void:
	_line(_SHUT_EYES[_face.eye][view], place, _INK, 1.05)
	if _face.eye == SideExpression.Eye.DOWN:
		_line(["M3.7-9.5L5.3-9.5", "M6.6-9.6L8-9.7"][view], place, _s.colors[SidePalette.IRIS], 0.7)
	elif _face.eye == SideExpression.Eye.STRAIN:
		_line(["M7.3-11.8L8.3-12.4M7.3-10.8L8.2-10.4", "M4.2-12L3.2-12.6M4.2-10.9L3.3-10.5"][view], place, _shade, 0.6)


func _paint_spiral(at: Vector2) -> void:
	const STEPS: int = 22
	var points := PackedVector2Array()
	for index: int in STEPS:
		points.append(at + Vector2.from_angle(index * 0.62) * Vector2(0.85, 1.0) * index / (STEPS - 1.0) * 2.4)
	_brush.trim(points, _INK, 0.75)


# From its end at the nose to the other.
func _get_brow(inner: Vector2, middle: Vector2, outer: Vector2, slant: float) -> PackedVector2Array:
	var drop := _face.frown * slant
	var points := PackedVector2Array([inner + Vector2(0.0, drop - _face.lift)])
	SideOutline.add_curve(points, middle + Vector2(0.0, absf(drop) * 0.7 - _face.lift), outer + Vector2(0.0, -drop - _face.lift))
	return points


func _paint_brow(points: PackedVector2Array, place: Transform2D) -> void:
	var brow := place * points
	if has_brow_edge:
		_brush.trim(brow, _INK, brow_width + 1.3)
	_brush.trim(brow, brow_color, brow_width)


## `middle`: where the mouth's middle is; `wide`: 1 as seen from the front.
func paint_mouth(middle: float, wide: float) -> void:
	var place := Transform2D(0.0, Vector2(wide, 1.0), 0.0, Vector2(middle, _skull.get_drop(_MOUTH_Y)))
	match _face.mouth:
		SideExpression.Mouth.REST:
			_paint_shut_mouth(place)
		SideExpression.Mouth.SPEAK:
			_paint_speaking(place)
		SideExpression.Mouth.ROUND:
			var ring := place * SideBrush.ellipse(Vector2(0.0, -4.8), Vector2(0.85, 0.95), 0.0, 12)
			_brush.fill(ring, SidePalette.MOUTH)
			_brush.line(ring, _INK, 0.65, true)
		SideExpression.Mouth.TEETH:
			var teeth := place * SideOutline.read_shape("M-2-5.5Q0-6 2-5.5L1.7-3.7Q0-3.3-1.7-3.7Z")
			_brush.fill(teeth, SidePalette.EYE_WHITE)
			_brush.line(teeth, _INK, 0.65, true)
			_line("M-1.7-4.6L1.7-4.6", place, _INK, 0.35)
		SideExpression.Mouth.TREMBLE:
			_line("M-1.8-4.3Q-.8-5.7 0-4.8Q.8-5.7 1.8-4.3", place, _INK, 0.85)
		_:
			_paint_open_mouth(place * SideOutline.read_shape(_OPEN_MOUTHS[_face.mouth]), place * Vector2(0.0, -3.2), wide)


func _paint_shut_mouth(place: Transform2D) -> void:
	var bend := _face.bend
	# Corner height, corner width and middle: flat, then smiling or sad.
	var way := maxf(bend, 0.0) * Vector3(-0.3, 0.4, 1.0) + maxf(-bend, 0.0) * Vector3(0.6, 0.2, -0.7)
	var corner := Vector2(1.6 + way.y, -4.8 + way.x)
	var points := PackedVector2Array([Vector2(-corner.x, corner.y)])
	SideOutline.add_curve(points, Vector2(0.0, -4.8 + way.z), corner)
	if lip_color.a == 0.0:
		_brush.trim(place * points, _INK, 0.85)
		return
	var lips := SideOutline.read_shape("M-2-4.9Q-.9-5.8 0-5.4Q.9-5.8 2-4.9Q0-3.1-2-4.9Z" if bend >= 0.0 else "M-1.9-4.5Q-.9-5.8 0-5.4Q.9-5.8 1.9-4.5Q0-3.7-1.9-4.5Z")
	_brush.fill(place * lips, lip_color)
	_brush.trim(place * points, SidePalette.MOUTH, 0.55)


func _paint_speaking(place: Transform2D) -> void:
	const TOP: float = -5.6
	if _face.voice >= 1.0:
		_paint_open_mouth(place * SideBrush.ellipse(Vector2(0.0, -4.4), Vector2(1.6, 1.8), 0.0, 16), place * Vector2(0.0, -2.9), place.x.x)
		return
	var open := place * _stretch(Vector2(0.0, TOP), Vector2(1.0, 0.35 + _face.voice))
	_paint_open_mouth(open * SideOutline.read_shape(_TALKING), open * Vector2(0.0, -3.5), place.x.x)


func _paint_open_mouth(mouth: PackedVector2Array, tongue: Vector2, wide: float) -> void:
	_brush.fill(mouth, SidePalette.MOUTH)
	_brush.canvas.push_clip(mouth)
	_brush.fill(SideBrush.ellipse(tongue, Vector2(1.5 * wide, 1.1), 0.0, 12), SidePalette.TONGUE)
	_brush.canvas.pop_clip(1)
	_brush.line(mouth, _INK, 0.65, true)


func paint_side_nose() -> void:
	_line("M8.9-7.5Q8.8-8.5 9.5-8.7", _drop(-7.3), _shade, 0.7)


func paint_quarter_nose() -> void:
	var place := _drop(-7.3)
	_line("M5.1-8.3Q4.7-7.5 5.4-7.3Q6-7.2 6.4-7.5", place, _shade, 0.65)
	# The bridge hides some of the far eye; the tip stands out beyond it.
	_line("M6.7-12.2Q6.9-10.6 7.8-9.3Q8.4-8.4 7.9-7.8Q7.5-7.3 6.8-7.4", place, nose_color, 0.55)


func paint_front_nose() -> void:
	var place := _drop(-7.3)
	_line("M-1.7-7.7Q-1.1-7-.4-7.3Q0-6.9 .4-7.3Q1.1-7 1.7-7.7", place, _shade, 0.7)
	_line("M-1.2-10.6Q-1-9.2-1.5-8.3", place, _shade, 0.5)


## An ear lies in line with brow and nose. Where it meets the cheek it has
## no line, only shade.
func paint_side_ear(by: float) -> void:
	if SideRace.has_fur(_s.look.race):
		return
	var place := _drop(-10.2) * Transform2D(0.0, Vector2(by, 0.0))
	_line(SideHeadLines.EAR_RIM, place, _INK, 1.6)
	_brush.fill(place * SideOutline.read_shape(SideHeadLines.EAR_SIDE), _s.colors[SidePalette.SKIN])
	_line("M-2.5-11.9Q-4.4-12.6-4.3-10.8Q-4-9.6-2.9-8.9", place, _shade, 0.7)
	_line("M-2.4-10.9Q-3.2-10-2.1-9.4", place, _shade, 0.8)


func ink_ears() -> void:
	for ear: PackedVector2Array in _get_ears():
		_brush.ink(ear, 2.6)


func fill_ears(is_front: bool) -> void:
	for ear: PackedVector2Array in _get_ears():
		_brush.fill(ear, _s.colors[SidePalette.SKIN])
	if is_front and not SideRace.has_fur(_s.look.race):
		for side: float in [1.0, -1.0]:
			_line("M8.9-12Q9.8-12.4 9.6-10.6Q9.3-9.2 8.8-8.6", _drop(-10.2) * Transform2D(0.0, Vector2(side, 1.0), 0.0, Vector2.ZERO), _shade, 0.7)


# A beast's are on top, SideRace has them.
func _get_ears() -> Array[PackedVector2Array]:
	if SideRace.has_fur(_s.look.race):
		return []
	const NARROW: float = 0.89
	var out: Array[PackedVector2Array] = []
	for side: float in [NARROW, -NARROW]:
		out.append(_drop(-10.2) * Transform2D(0.0, Vector2(side, 1.0), 0.0, Vector2.ZERO) * SideOutline.read_shape(SideHeadLines.EAR_FRONT))
	return out


func paint_blush(x: float, width: float, color: Color) -> void:
	_brush.fill(SideBrush.ellipse(Vector2(x, _skull.get_height(-7.6)), Vector2(width, 1.2), 0.0, 14), color)


## One drop runs down the cheek from the eye and fades.
func paint_tear(x: float) -> void:
	const WAY: float = 5.0
	var phase := _s.face.tear_phase
	var from := Vector2(x, _skull.get_height(-9.0))
	_brush.fill(SideBrush.ellipse(from + Vector2(0.0, WAY * phase), Vector2(0.75, 1.15), 0.0, 12), Color(SidePalette.TEAR, 1.0 - phase * phase))


func _line(path: String, place: Transform2D, color: Color, width: float) -> void:
	for part: PackedVector2Array in SideOutline.read(path):
		_brush.trim(place * part, color, width)


func _drop(height: float) -> Transform2D:
	return Transform2D(0.0, Vector2(0.0, _skull.get_drop(height)))


static func _grow(center: Vector2, by: float, shift := Vector2.ZERO) -> Transform2D:
	var out := _stretch(center, Vector2(by, by))
	out.origin += shift
	return out


static func _stretch(center: Vector2, by: Vector2) -> Transform2D:
	return Transform2D(0.0, by, 0.0, center - center * by)
