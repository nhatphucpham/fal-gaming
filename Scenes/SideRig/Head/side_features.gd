class_name SideFeatures
extends RefCounted
## Eyes, brows, mouth, nose, ears and tears, drawn from a SideExpression the
## same way for every head; a head's numbers here make its face its own. In
## the head's own space. In profile there is one eye, close to the nose,
## with the iris at its front edge, so the look goes where the face goes.

## How red the angriest face gets, 0..1.
const _FLUSH_DEPTH: float = 0.4

const _INK := SidePalette.INK
const _EYE_AT := Vector2(4.5, -11.2)
const _EYE := "M2.3-10.7Q3-12.7 4.7-12.7Q6.2-12.5 6.6-11.2Q5.6-9.8 4.4-9.8Q3-9.9 2.3-10.7Z"
const _LID := "M2.2-11.1Q3-12.8 4.6-12.8Q6-12.7 6.7-11.5"
const _LASHES := "M2.2-11Q3-12.9 4.7-12.9Q6.2-12.8 7-11.5"
const _SIDE_EYE_AT := Vector2(8.4, -11.2)
const _SIDE_EYE := "M8.4-12.6Q8.9-11.2 8.2-9.9Q6.2-9.9 5-11.2Q6.2-12.7 8.4-12.6Z"
const _SIDE_LID := "M8.7-12.6Q6.5-13.2 4.8-11.5"
const _LOW_LID := "M2.9-10.2Q3.4-9.8 4.4-9.8Q5.4-9.8 6.1-10.5"
const _SIDE_LOW_LID := "M5.7-10.5Q6.7-9.9 8.2-9.9"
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
## Clenched and bared teeth, and a lip drawn up over them.
const _BARED: Dictionary[SideExpression.Mouth, String] = {
	SideExpression.Mouth.TEETH: "M-2-5.5Q0-6 2-5.5L1.7-3.7Q0-3.3-1.7-3.7Z",
	SideExpression.Mouth.GRIT: "M-2.1-5.5Q-1.7-6.2 0-6Q1.7-6.2 2.1-5.5L2.2-3.9Q1.5-3.1 0-3.4Q-1.5-3.1-2.2-3.9Z",
	SideExpression.Mouth.SNARL: "M-2.2-4.1Q-1.9-6.2-.7-5.9Q.3-5.1 1.3-5.3Q2.1-5.1 2.2-4.1Q1-4.5 0-4.2Q-1-3.8-2.2-4.1Z",
}
## Mouths of one line.
const _LINES: Dictionary[SideExpression.Mouth, String] = {
	SideExpression.Mouth.PRESSED: "M-1.8-4.7Q0-5.2 1.8-4.7", SideExpression.Mouth.WAVE: "M-1.9-4.5Q-1.2-5.5-.5-4.9Q.2-4.3 .8-4.9Q1.4-5.4 1.9-4.7",
	SideExpression.Mouth.TREMBLE: "M-1.8-4.3Q-.8-5.7 0-4.8Q.8-5.7 1.8-4.3",
}
## Those that show the upper teeth, and how far down.
const _TEETH_SHOWN: Dictionary[SideExpression.Mouth, float] = {SideExpression.Mouth.GRIN: -4.7, SideExpression.Mouth.SHOUT: -5.4}
const _TALKING := "M-1.6-5.6Q0-5.2 1.6-5.6Q1.1-3.5 0-3.5Q-1.1-3.5-1.6-5.6Z"
## The same with its corners down.
const _BITTER_TALKING := "M-1.7-4.1Q-1.3-5.8 0-5.8Q1.3-5.8 1.7-4.1Q.9-3.6 0-3.6Q-.9-3.6-1.7-4.1Z"
const _OPEN_MOUTHS: Dictionary[SideExpression.Mouth, String] = {
	SideExpression.Mouth.LAUGH: "M-2.3-5.8Q0-5.2 2.3-5.8Q1.8-2.9 0-2.9Q-1.8-2.9-2.3-5.8Z",
	SideExpression.Mouth.GRIN: "M-2.3-6.1Q0-5.3 2.3-6.1Q2-2.7 0-2.6Q-2-2.7-2.3-6.1Z",
	SideExpression.Mouth.SHOUT: "M-1.7-6.1Q0-6.9 1.7-6.1Q2.5-2.7 1.5-2.4Q0-2-1.5-2.4Q-2.5-2.7-1.7-6.1Z",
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
## Null for the face of its type.
var visage: SideVisage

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
	if _face.is_winking:
		_paint_shut_eye(place, 1, SideExpression.Eye.HAPPY)
	elif _face.eye == SideExpression.Eye.OPEN:
		_paint_open_eye(place, _SIDE_EYE, _SIDE_LASHES if has_lashes else _SIDE_LID, _SIDE_EYE_AT, true)
	elif _face.eye == SideExpression.Eye.SPIRAL:
		_paint_spiral(place * Vector2(6.5, -11.2))
	else:
		_paint_shut_eye(place, 1, _face.eye)
	var end := 8.8 + (brow_width - 0.75) * 0.3
	_paint_brow(_get_brow(Vector2(end, -14.4), Vector2(6.8, -15.7), Vector2(4.5 - _get_brow_reach(), -14.4), 0.85, _face.skew), Transform2D(0.0, by + Vector2(0.0, -1.6 * (eye_size - 1.0))))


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
		_paint_brow(_get_brow(inner, Vector2(4.4, -15.7), Vector2(6.8 + brow_width * 0.2 + _get_brow_reach(), -14.4), 1.0, _face.skew * -side * 0.6), place * Transform2D(0.0, Vector2(0.0, -1.6 * (eye_size - 1.0))))


func _paint_eye(place: Transform2D, gaze: float, side: float) -> void:
	if has_bags:
		_line("M2.7-8.6Q4.4-7.8 6.3-8.9", place, _shade, 0.65)
	if _face.is_winking and side < 0.0:
		_paint_shut_eye(place, 0, SideExpression.Eye.HAPPY)
	elif _face.eye == SideExpression.Eye.OPEN:
		_paint_open_eye(place, _EYE, _LASHES if has_lashes else _LID, _EYE_AT, false, gaze, side)
	elif _face.eye == SideExpression.Eye.SPIRAL:
		_paint_spiral(place * _EYE_AT)
	else:
		_paint_shut_eye(place, 0, _face.eye)


func _paint_open_eye(place: Transform2D, path: String, lid: String, center: Vector2, is_side: bool, gaze: float = 0.0, side: float = 1.0) -> void:
	const WIDE: float = 1.1
	var nose := 1.0 if is_side else -1.0
	var openness := _face.openness * (visage.openness if visage != null else 1.0)
	var is_wide := openness > WIDE
	var lids := place * _stretch(center, Vector2(openness if is_wide else 1.0, openness))
	var white := lids * _press_lids(_set_eye(SideOutline.read_shape(path), center, nose), center, nose)
	var small := (0.8 if is_wide else 1.0) * _face.iris
	var iris := Vector2(center.x + gaze * 0.7, center.y + clampf(_face.gaze.y, -1.0, SideExpression.LOWEST_GAZE) * 0.6)
	var pupil := iris + Vector2(0.0, -0.1)
	var glint := iris + Vector2(side * 0.45, -0.65)
	var size := Vector2(1.25, 1.65) * small
	if is_side:
		iris.x = 7.85 + clampf(_face.gaze.x, -1.0, 0.2)
		pupil = iris + Vector2(0.25, -0.1)
		glint = iris + Vector2(-0.4, -0.6)
		size = Vector2(1.05, 1.6) * small
	var eyes_id := _s.face.eyes_id
	_brush.fill(white, SidePalette.EYE_WHITE)
	_brush.canvas.push_clip(white)
	if eyes_id != &"":
		_paint_strange_iris(place * Transform2D(0.0, size, 0.0, iris))
	else:
		_paint_iris(place, iris, size, _s.colors[SidePalette.IRIS])
		_brush.fill(place * SideBrush.ellipse(pupil, size * Vector2(0.56, 0.63), 0.0, 20), _INK)
	if visage != null and visage.relief > 0.0:
		# The lid's shadow on the eye.
		_brush.canvas.push_cut(SideBrush.shifted(white, place.basis_xform(Vector2(0.0, 0.75))))
		_brush.fill(white, Color(_INK, 0.24 * visage.relief))
		_brush.canvas.pop_clip(1)
	if _face.has_wet_eyes:
		_brush.fill(place * PackedVector2Array([center + Vector2(-4.0, 0.7), center + Vector2(2.4, 0.7), center + Vector2(2.4, 2.4), center + Vector2(-4.0, 2.4)]), Color(SidePalette.TEAR, 0.9))
	if eyes_id != SideEyes.SOULLESS and visage != null and visage.has_deep_iris:
		_brush.fill(place * SideBrush.ellipse(iris * 2.0 - glint + Vector2(0.0, 0.1), Vector2(0.2, 0.22), 0.0, 6), Color(Color.WHITE, 0.85))
	_brush.canvas.pop_clip(1)
	if eyes_id != SideEyes.SOULLESS:
		_brush.fill(place * SideBrush.ellipse(glint, Vector2(0.38, 0.45), 0.0, 14), Color.WHITE)
	var lid_line := _press_lids(_set_eye(SideOutline.read_shape(lid), center, nose), center, nose)
	_paint_lid_color(lids, lid_line, is_side)
	_paint_liner(lids, lid_line, is_side)
	_brush.trim(lids * lid_line, _INK, 1.0)
	_paint_lashes(lids, lid_line, is_side)
	if visage != null and visage.has_crease and not is_wide:
		_brush.trim(lids * SideBrush.shifted(lid_line, Vector2(0.0, -1.15)), _shade, 0.5)
	if visage != null and visage.relief > 0.0 and not is_wide:
		_brush.trim(lids * SideBrush.shifted(_press_lids(_set_eye(SideOutline.read_shape(_SIDE_LOW_LID if is_side else _LOW_LID), center, nose), center, nose), Vector2(0.0, 0.3)), Color(_shade, minf(visage.relief * 1.2, 1.0)), 0.4)
	if _face.squint > 0.3:
		var low := _press_lids(_set_eye(SideOutline.read_shape(_SIDE_LOW_LID if is_side else _LOW_LID), center, nose), center, nose)
		_brush.trim(lids * SideBrush.shifted(low, Vector2(0.0, 0.75)), Color(_shade, minf(1.0, _face.squint * 1.4)), 0.6)
	if is_wide:
		_brush.line(white, _INK, 0.6, true)


# The lids of a mood: the upper one cut off at one end, the lower one
# pushed up. `nose`: which way the nose is.
func _press_lids(points: PackedVector2Array, center: Vector2, nose: float) -> PackedVector2Array:
	const HALF: float = 2.15
	const CUT: float = 1.5
	const PUSH: float = 0.95
	if _face.slant == 0.0 and _face.squint == 0.0:
		return points
	var out := points.duplicate()
	for index: int in out.size():
		var along := clampf((out[index].x - center.x) * nose / HALF, -1.0, 1.0)
		if out[index].y < center.y + 0.2:
			out[index].y = minf(out[index].y + CUT * maxf(0.0, _face.slant * (along + 0.25)), center.y + 0.5)
		else:
			out[index].y -= PUSH * _face.squint
	return out


func _paint_strange_iris(place: Transform2D) -> void:
	# In soft edges, one pixel each.
	const DETAIL_PX: float = 5.0
	var canvas := _brush.canvas
	var before := canvas.transform
	canvas.transform = before * place
	SideEyes.paint_iris(canvas, _s.face.eyes_id, _s.face.time, place.y.length() / canvas.feather > DETAIL_PX)
	canvas.transform = before


func _paint_shut_eye(place: Transform2D, view: int, eye: SideExpression.Eye) -> void:
	var center := _SIDE_EYE_AT if view == 1 else _EYE_AT
	for part: PackedVector2Array in SideOutline.read(_SHUT_EYES[eye][view]):
		var line := _set_eye(part, center, 1.0 if view == 1 else -1.0)
		_paint_liner(place, line, view == 1)
		_brush.trim(place * line, _INK, 1.05)
	if eye == SideExpression.Eye.DOWN:
		_line(["M3.7-9.5L5.3-9.5", "M6.6-9.6L8-9.7"][view], place, _s.colors[SidePalette.IRIS], 0.7)
	elif eye == SideExpression.Eye.STRAIN:
		_line(["M7.3-11.8L8.3-12.4M7.3-10.8L8.2-10.4", "M4.2-12L3.2-12.6M4.2-10.9L3.3-10.5"][view], place, _shade, 0.6)


func _paint_spiral(at: Vector2) -> void:
	const STEPS: int = 22
	var points := PackedVector2Array()
	for index: int in STEPS:
		points.append(at + Vector2.from_angle(index * 0.62) * Vector2(0.85, 1.0) * index / (STEPS - 1.0) * 2.4)
	_brush.trim(points, _INK, 0.75)


# From its end at the nose to the other.
func _get_brow(inner: Vector2, middle: Vector2, outer: Vector2, slant: float, raised: float) -> PackedVector2Array:
	var drop := _face.frown * slant
	var lift := _face.lift + raised
	if visage != null:
		lift -= visage.brow_drop
		outer.y -= visage.brow_tilt
	var points := PackedVector2Array([inner + Vector2(0.0, drop - lift)])
	# A slight frown slopes the whole brow, a strong one mostly its inner end.
	var strong := smoothstep(0.7, 1.4, absf(drop))
	SideOutline.add_curve(points, middle + Vector2(0.0, absf(drop) * lerpf(0.7, 0.45, strong) - lift), outer + Vector2(0.0, -drop * lerpf(1.0, 0.6, strong) - lift))
	return points


func _paint_brow(points: PackedVector2Array, place: Transform2D) -> void:
	if visage != null and visage.brow != Vector3.ZERO:
		_paint_own_brow(place * points)
		return
	var brow := place * points
	if has_brow_edge:
		_brush.line_around(brow, brow_width, 1.3)
	_brush.trim(brow, brow_color, brow_width)


# Thickest past its middle, then a point.
func _paint_own_brow(line: PackedVector2Array) -> void:
	const PEAK: float = 0.6
	var width := visage.brow
	var half := func(t: float) -> float: return lerpf(width.x, width.y, smoothstep(0.0, PEAK, t)) if t < PEAK else lerpf(width.y, width.z, (t - PEAK) / (1.0 - PEAK))
	_brush.fill(SideBrush.band(line, half, half).get_outline(), brow_color)


func _get_brow_reach() -> float:
	return 0.0 if visage == null else (visage.eye_length - 1.0) * 3.0


func _set_eye(points: PackedVector2Array, center: Vector2, nose: float) -> PackedVector2Array:
	return points if visage == null else visage.set_eye(points, center, nose)


# From the lid's outer end on, up to the temple.
func _paint_liner(place: Transform2D, lid: PackedVector2Array, is_side: bool) -> void:
	# The far eye of a half-turned face ends at its edge.
	const NARROW: float = 0.5
	if visage == null or visage.liner.a == 0.0 or place.x.length() < NARROW:
		return
	var way := -1.0 if is_side else 1.0
	var corner := lid[0] if (lid[0].x - lid[-1].x) * way > 0.0 else lid[-1]
	var back := lid[lid.size() / 2] - corner
	var wing := PackedVector2Array([corner + back * 0.8 + Vector2(0.0, -0.15)])
	SideOutline.add_curve(wing, corner + Vector2(way * 0.1, -0.1), corner + Vector2(way * 1.5, -1.45))
	var wide := func(t: float) -> float: return 0.05 + 0.5 * sin(PI * pow(t, 0.8)) * (1.0 - 0.45 * t)
	_brush.fill(place * SideBrush.band(wing, wide, wide).get_outline(), visage.liner)


# From the lid's line up to its fold, and a little past its outer end.
func _paint_lid_color(place: Transform2D, lid: PackedVector2Array, is_side: bool) -> void:
	if visage == null or visage.lid_color.a == 0.0:
		return
	var way := -1.0 if is_side else 1.0
	var line := lid.duplicate()
	if (line[0].x - line[-1].x) * way > 0.0:
		line.reverse()
	var color := visage.lid_color
	for layer: Vector3 in [Vector3(0.0, 1.5, 0.55), Vector3(0.45, 1.0, 0.7)]:
		var low := PackedVector2Array()
		var high := PackedVector2Array()
		for index: int in line.size():
			var t := float(index) / (line.size() - 1)
			if t < layer.x:
				continue
			var along := (t - layer.x) / (1.0 - layer.x)
			var out := Vector2(way * 1.1, -0.9) * pow(along, 4.0)
			low.append(line[index] + out)
			high.append(line[index] + out + Vector2(0.0, -layer.y * sin(PI * minf(0.12 + along * 0.88, 1.0)) - 0.02))
		high.reverse()
		_brush.fill(place * (low + high), Color(color, color.a * layer.z))


func _paint_iris(place: Transform2D, at: Vector2, size: Vector2, color: Color) -> void:
	if visage == null or not visage.has_deep_iris:
		_brush.fill(place * SideBrush.ellipse(at, size), color)
		return
	_brush.fill(place * SideBrush.ellipse(at, size * 1.08, 0.0, 22), color.lerp(_INK, 0.6))
	_brush.fill(place * SideBrush.ellipse(at, size * 0.9, 0.0, 22), color)
	_brush.fill(place * SideBrush.ellipse(at + Vector2(0.0, size.y * 0.42), size * Vector2(0.62, 0.42), 0.0, 18), color.lerp(Color("fff3cf"), 0.5))


# Fanned out from the outer end of the lid, the outermost longest.
func _paint_lashes(place: Transform2D, lid: PackedVector2Array, is_side: bool) -> void:
	if visage == null or visage.lashes == 0:
		return
	const GAP: float = 0.13
	var way := -1.0 if is_side else 1.0
	var starts_out := (lid[0].x - lid[-1].x) * way > 0.0
	for index: int in visage.lashes:
		var share := GAP * index
		var root := lid[roundi((share if starts_out else 1.0 - share) * (lid.size() - 1))]
		var long := 1.5 - 0.3 * index
		var out := root + Vector2(way * (0.85 - 0.22 * index), -0.75 - 0.12 * index) * long
		var side := Vector2(0.28, 0.34 * way)
		_brush.fill(place * PackedVector2Array([root + side, out, root - side]), _INK)


## `middle`: where the mouth's middle is; `wide`: 1 as seen from the front.
## In profile only its near half is there, so a broad one reaches further.
func paint_mouth(middle: float, wide: float, is_side: bool = false) -> void:
	const REACH: float = 0.32
	const SIDE_REACH: float = 0.75
	var broad := wide * (1.0 + _face.wide * (SIDE_REACH if is_side else REACH))
	var place := Transform2D(0.0, Vector2(broad, 1.0), -0.16 * _face.tilt * (0.0 if is_side else 1.0), Vector2(middle, _skull.get_drop(_MOUTH_Y)))
	if _face.tilt != 0.0 and not is_side:
		# It turns about its own middle, not the head's.
		place.origin += Vector2(0.0, _MOUTH_Y) - place.basis_xform(Vector2(0.0, _MOUTH_Y))
	match _face.mouth:
		SideExpression.Mouth.REST:
			_paint_shut_mouth(place)
		SideExpression.Mouth.SPEAK:
			_paint_speaking(place)
		SideExpression.Mouth.ROUND:
			var ring := place * SideBrush.ellipse(Vector2(0.0, -4.8), Vector2(0.85, 0.95) * maxf(_face.gape, 0.4), 0.0, 12)
			_brush.fill(ring, SidePalette.MOUTH)
			_brush.line(ring, _INK, 0.65, true)
		SideExpression.Mouth.TEETH, SideExpression.Mouth.GRIT, SideExpression.Mouth.SNARL:
			_paint_bared_teeth(place)
		SideExpression.Mouth.TREMBLE, SideExpression.Mouth.WAVE, SideExpression.Mouth.PRESSED:
			_paint_tense_mouth(place)
			if _face.mouth == SideExpression.Mouth.PRESSED:
				_line("M-.8-3.3Q0-3 .8-3.3", place, _shade, 0.6)
		_:
			var open := place * _stretch(Vector2(0.0, -5.6), Vector2(1.0, clampf(_face.gape, 0.4, 1.4)))
			var teeth: float = _TEETH_SHOWN.get(_face.mouth, NAN)
			_paint_open_mouth(open * SideOutline.read_shape(_OPEN_MOUTHS[_face.mouth]), open * Vector2(0.0, -2.9), wide, open, teeth)


func _paint_tense_mouth(place: Transform2D) -> void:
	if lip_color.a > 0.0:
		_line(_LINES[_face.mouth], place * Transform2D(0.0, Vector2(0.0, 0.1)), lip_color, 1.55)
	_line(_LINES[_face.mouth], place, _INK if lip_color.a == 0.0 else SidePalette.MOUTH, 0.85 if lip_color.a == 0.0 else 0.55)


func _paint_bared_teeth(place: Transform2D) -> void:
	var teeth := place * SideOutline.read_shape(_BARED[_face.mouth])
	_brush.fill(teeth, SidePalette.EYE_WHITE)
	if _face.mouth != SideExpression.Mouth.SNARL:
		_line("M-2-4.6Q0-4.8 2-4.6", place, _INK, 0.35)
	if _face.mouth == SideExpression.Mouth.GRIT:
		_line("M-1.2-5.8L-1.2-3.4M0-5.9L0-3.5M1.2-5.8L1.2-3.4", place, Color(_INK, 0.45), 0.25)
	_brush.line(teeth, _INK, 0.65, true)


func _paint_shut_mouth(place: Transform2D) -> void:
	var bend := _face.bend
	# Corner height, corner width and middle: flat, then smiling or sad.
	var way := maxf(bend, 0.0) * Vector3(-0.3, 0.4, 1.0) + maxf(-bend, 0.0) * Vector3(0.6, 0.2, -0.7)
	# A broad smile or a bitter mouth bends more.
	way += _face.wide * Vector3(-0.9 if bend > 0.0 else 0.7, 0.0, 0.4 if bend > 0.0 else -0.5)
	var corner := Vector2(1.6 + way.y, -4.8 + way.x)
	var points := PackedVector2Array([Vector2(-corner.x - 0.3 * _face.tilt, corner.y - 0.9 * _face.tilt)])
	SideOutline.add_curve(points, Vector2(0.0, -4.8 + way.z), corner + Vector2(0.0, 0.3 * _face.tilt))
	if lip_color.a == 0.0:
		_brush.trim(place * points, _INK, 0.85)
		return
	var lips := SideOutline.read_shape("M-2-4.9Q-.9-5.8 0-5.4Q.9-5.8 2-4.9Q0-3.1-2-4.9Z" if bend >= 0.0 else "M-1.9-4.5Q-.9-5.8 0-5.4Q.9-5.8 1.9-4.5Q0-3.7-1.9-4.5Z")
	if visage != null and visage.gloss > 0.0:
		_paint_full_lips(place, points)
		return
	_brush.fill(place * lips, lip_color)
	_brush.trim(place * points, SidePalette.MOUTH, 0.55)


# The upper lip in shade, light on the lower one.
func _paint_full_lips(place: Transform2D, line: PackedVector2Array) -> void:
	var left := line[0]
	var right := line[-1]
	var low := PackedVector2Array([right])
	SideOutline.add_curve(low, Vector2(1.0, -3.15), Vector2(0.0, -3.1))
	SideOutline.add_curve(low, Vector2(-1.0, -3.15), left)
	var high := PackedVector2Array([left])
	SideOutline.add_curve(high, Vector2(-0.8, -5.95), Vector2(0.0, -5.55))
	SideOutline.add_curve(high, Vector2(0.8, -5.95), right)
	var back := line.duplicate()
	back.reverse()
	_brush.fill(place * (line + low), lip_color)
	_brush.fill(place * (high + back), lip_color.lerp(SidePalette.MOUTH, 0.3))
	_brush.fill(place * SideBrush.ellipse(Vector2(0.15, -3.95), Vector2(0.6, 0.2), 0.0, 12), Color(Color.WHITE, visage.gloss))
	_brush.trim(place * line, SidePalette.MOUTH, 0.45)


func _paint_speaking(place: Transform2D) -> void:
	const TOP: float = -5.6
	var is_angry := _face.slant > 0.5
	if _face.voice >= 1.0:
		var wide_open := SideOutline.read_shape(_OPEN_MOUTHS[SideExpression.Mouth.SHOUT]) if is_angry else SideBrush.ellipse(Vector2(0.0, -4.4), Vector2(1.6, 1.8), 0.0, 16)
		_paint_open_mouth(place * wide_open, place * Vector2(0.0, -2.9), place.x.x, place, -5.4 if is_angry else NAN)
		return
	var open := place * _stretch(Vector2(0.0, TOP), Vector2(1.0, 0.35 + _face.voice))
	var is_bitter := _face.bend < -0.3
	_paint_open_mouth(open * SideOutline.read_shape(_BITTER_TALKING if is_bitter else _TALKING), open * Vector2(0.0, -3.5), place.x.x, place, -5.1 if is_angry else NAN)


# `teeth`: how far down the upper ones show, in the space of `place`; NAN
# for none.
func _paint_open_mouth(mouth: PackedVector2Array, tongue: Vector2, wide: float, place := Transform2D(), teeth: float = NAN) -> void:
	_brush.fill(mouth, SidePalette.MOUTH)
	_brush.canvas.push_clip(mouth)
	_brush.fill(SideBrush.ellipse(tongue, Vector2(1.5 * wide, 1.1), 0.0, 12), SidePalette.TONGUE)
	if not is_nan(teeth):
		_brush.fill(place * PackedVector2Array([Vector2(-3.0, -8.0), Vector2(3.0, -8.0), Vector2(3.0, teeth - 0.4), Vector2(0.0, teeth), Vector2(-3.0, teeth - 0.4)]), SidePalette.EYE_WHITE)
	_brush.canvas.pop_clip(1)
	_brush.line(mouth, _INK, 0.65, true)


## Furrows of a strong feeling, in dark skin: between the brows and beside
## the mouth.
func paint_side_folds() -> void:
	_paint_fold("M8.4-7.4Q6.9-6.6 6.5-4.6", Transform2D(), _face.fold)
	_paint_fold("M9.1-14.3Q9.6-13.6 9.2-12.7", Transform2D(), _face.crease)


## Seen from the front; `middle`: where the nose is.
func paint_folds(middle: float, wide: float) -> void:
	for side: float in [1.0, -1.0]:
		var place := Transform2D(0.0, Vector2(side * wide, 1.0), 0.0, Vector2(middle, 0.0))
		_paint_fold("M2.2-7.6Q3.6-6.8 3.7-4.6", place, _face.fold)
		_paint_fold("M.7-14.6Q.4-13.6 .8-12.7", place, _face.crease)


func _paint_fold(path: String, place: Transform2D, share: float) -> void:
	if share > 0.05:
		_line(path, _drop(-7.3) * place, Color(_shade, minf(share, 1.0)), 0.7)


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
	_brush.fill(place * SideOutline.read_shape(SideHeadLines.EAR_SIDE), _get_ear_color())
	_line("M-2.5-11.9Q-4.4-12.6-4.3-10.8Q-4-9.6-2.9-8.9", place, _shade, 0.7)
	_line("M-2.4-10.9Q-3.2-10-2.1-9.4", place, _shade, 0.8)


func ink_ears() -> void:
	for ear: PackedVector2Array in _get_ears():
		_brush.ink(ear, 2.6)


func fill_ears(is_front: bool) -> void:
	for ear: PackedVector2Array in _get_ears():
		_brush.fill(ear, _get_ear_color())
	if is_front and not SideRace.has_fur(_s.look.race):
		for side: float in [1.0, -1.0]:
			_line("M8.9-12Q9.8-12.4 9.6-10.6Q9.3-9.2 8.8-8.6", _drop(-10.2) * Transform2D(0.0, Vector2(side, 1.0), 0.0, Vector2.ZERO), _shade, 0.7)


## How much of SidePalette.FLUSH is in the skin now.
func get_flush_depth() -> float:
	return _FLUSH_DEPTH * _s.face.flush if _can_change_colour() else 0.0


## How far its skin has gone purple and lines hang down its brow, 0..1.
func get_dread() -> float:
	return _s.face.dread if _can_change_colour() else 0.0


func _can_change_colour() -> bool:
	return not SideRace.has_fur(_s.look.race) and _s.look.race != SideLook.Race.STONE


func _get_ear_color() -> Color:
	return _s.colors[SidePalette.SKIN].lerp(SidePalette.FLUSH, get_flush_depth())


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
