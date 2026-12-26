class_name SideFacePainter
extends RefCounted
## Eyes, brows, mouth, blush and tears of a side-view figure, in the head's
## own space. In profile there is one eye, close to the nose, with the iris
## at its front edge, so the look goes where the face goes.

const _INK := SidePalette.INK
const _EYE := "M8.6-10.8Q9.3-8.8 8.4-6.7Q6.2-6.8 5.1-8.3Q6.3-10.5 8.6-10.8Z"
const _MOUTH_OPEN := "M10.6-4.8Q8.8-5.1 8-4.2Q8.6-2.6 10.2-2.9Z"
const _SHOUT: float = 2.0


static func paint_profile(brush: SideBrush, s: SideSubject, face: PackedVector2Array) -> void:
	var canvas := brush.canvas
	var shade := s.colors[SidePalette.SKIN_DARK]
	canvas.push_clip(face)
	brush.fill(SideOutline.read_shape("M-4-18L9-18L10.5-12.4Q3-10.6-1-7.2L2-2L-5-2Z"), shade)
	brush.fill(SideOutline.read_shape("M-1.2-12L11-13.6L13-6.4L11-.2L6-.2L2-1.8L-1.4-7Z"), s.colors[SidePalette.SKIN])
	brush.fill(SideOutline.read_shape("M-3-14Q4-9.8 10.6-13L10-18L-4-18Z"), shade)
	canvas.pop_clip(1)
	_paint_blush(brush, s, Vector2(5.8, -5.3), Vector2(2.1, 1.15))
	var mood := s.face.get_mood()
	var is_clenched := s.v[SidePose.MOOD] > 0.0
	if s.v[SidePose.EYES] > 0.0 or (s.face.is_blinking and not is_clenched):
		_curve(brush, Vector2(5.0, -8.6), Vector2(6.8, -7.2), Vector2(8.7, -8.2), 0.95)
	else:
		_paint_profile_eye(brush, s, 1.0 if is_clenched else mood.x)
	if is_clenched:
		brush.trim(PackedVector2Array([Vector2(4.8, -13.1), Vector2(9.0, -11.8)]), _INK, 0.95)
	else:
		var rise := -mood.z
		_curve(brush, Vector2(4.7, -12.5 + rise - mood.y * 0.4), Vector2(6.8, -13.5 + rise + mood.y * 0.4), Vector2(8.9, -12.7 + rise + mood.y * 0.8), 0.75 + 0.1 * absf(mood.y))
	_paint_profile_mouth(brush, s, 0.0 if is_clenched else mood.w)
	if s.face.is_crying:
		_paint_tear(brush, s, Vector2(6.6, -6.4), 5.0)


static func paint_front(brush: SideBrush, s: SideSubject) -> void:
	var gaze := s.v[SidePose.GAZE]
	var nod := s.v[SidePose.NOD]
	var mood := s.face.get_mood()
	var is_shut := s.v[SidePose.EYES] > 0.0 or s.face.is_blinking
	for side: float in [-1.0, 1.0]:
		_paint_blush(brush, s, Vector2(5.6 * side + gaze * 0.4, -5.6 + nod), Vector2(1.9, 1.1))
	for side: float in [-1.0, 1.0]:
		var eye := Vector2(4.2 * side + gaze * 0.5, -8.4 + nod)
		if is_shut:
			_curve(brush, eye + Vector2(-1.9, 0.6), eye + Vector2(0.0, -1.5), eye + Vector2(1.9, 0.6), 1.0)
		else:
			_paint_front_eye(brush, s, eye, Vector2(gaze * 0.5, nod * 0.25), mood.x)
		_paint_front_brow(brush, s, side, Vector2(gaze * 0.5, nod), mood)
		if s.face.is_crying:
			_paint_tear(brush, s, eye + Vector2(0.6 * side, 2.0), 4.6)
	_paint_front_mouth(brush, s, Vector2(gaze * 0.5, nod), mood.w)


static func _curve(brush: SideBrush, from: Vector2, control: Vector2, to: Vector2, width: float) -> void:
	const STEPS: int = 6
	var points := PackedVector2Array()
	for index: int in STEPS + 1:
		var t := float(index) / STEPS
		points.append(from.lerp(control, t).lerp(control.lerp(to, t), t))
	brush.trim(points, _INK, width)


static func _paint_blush(brush: SideBrush, s: SideSubject, at: Vector2, size: Vector2) -> void:
	var blush := s.v[SidePose.BLUSH]
	if blush > 0.02:
		brush.fill(SideBrush.ellipse(at, size), Color(SidePalette.BLUSH, 0.55 * blush))


# The upper lid comes down as `open` falls below 1.
static func _paint_profile_eye(brush: SideBrush, s: SideSubject, open: float) -> void:
	const LID_LOW: float = -6.7
	var squeeze := Transform2D(0.0, Vector2(1.0, open), 0.0, Vector2(0.0, LID_LOW * (1.0 - open)))
	var eye := squeeze * SideOutline.read_shape(_EYE)
	brush.fill(eye, SidePalette.EYE_WHITE)
	brush.canvas.push_clip(eye)
	brush.fill(SideBrush.ellipse(Vector2(8.1, -8.6), Vector2(1.15, 1.95)), s.colors[SidePalette.IRIS])
	brush.fill(SideBrush.ellipse(Vector2(8.35, -8.7), Vector2(0.65, 1.2)), _INK)
	brush.canvas.pop_clip(1)
	brush.fill(SideBrush.ellipse(squeeze * Vector2(7.65, -9.4), Vector2(0.42, 0.5)), Color.WHITE)
	_curve(brush, squeeze * Vector2(9.0, -10.7), squeeze * Vector2(6.6, -11.3), squeeze * Vector2(4.5, -8.7), 1.1)


static func _paint_profile_mouth(brush: SideBrush, s: SideSubject, bend: float) -> void:
	var level := SideFace.MOUTH_LEVELS if s.v[SidePose.MOOD] >= _SHOUT else s.face.mouth
	if level == 0:
		_curve(brush, Vector2(10.4, -4.2), Vector2(9.4, -3.7 + 0.25 * bend), Vector2(8.3, -4.1 - 0.5 * bend), 0.65)
		return
	var open := float(level) / SideFace.MOUTH_LEVELS
	var mouth := Transform2D(0.0, Vector2(1.0, 0.25 + 0.75 * open), 0.0, Vector2(0.0, -4.4 * (0.75 - 0.75 * open))) * SideOutline.read_shape(_MOUTH_OPEN)
	brush.fill(mouth, SidePalette.MOUTH)
	brush.trim(mouth + PackedVector2Array([mouth[0]]), _INK, 0.5)


static func _paint_front_eye(brush: SideBrush, s: SideSubject, at: Vector2, look: Vector2, open: float) -> void:
	var white := SideBrush.ellipse(at, Vector2(1.75, 2.0 * open))
	brush.fill(white, SidePalette.EYE_WHITE)
	brush.canvas.push_clip(white)
	brush.fill(SideBrush.ellipse(at + look + Vector2(0.0, 0.2), Vector2(1.3, 1.7)), s.colors[SidePalette.IRIS])
	brush.fill(SideBrush.ellipse(at + look * Vector2(1.1, 1.0) + Vector2(0.0, -0.1), Vector2(0.75, 1.1)), _INK)
	brush.canvas.pop_clip(1)
	_curve(brush, at + Vector2(-2.1, -open), at + Vector2(0.0, -2.8 * open), at + Vector2(2.1, -open), 1.0)


static func _paint_front_brow(brush: SideBrush, s: SideSubject, side: float, by: Vector2, mood: Vector4) -> void:
	var outer := Vector2(6.0, -12.2 - mood.z - mood.y * 0.2)
	var middle := Vector2(4.2, -12.9 - mood.z + mood.y * 0.3)
	var inner := Vector2(2.4, -12.2 - mood.z + mood.y * 0.8)
	if s.v[SidePose.BLUSH] > 0.5:
		outer.y = -11.7
		middle = Vector2(4.4, -13.0)
		inner = Vector2(2.6, -12.7)
	elif s.v[SidePose.MOOD] > 0.0:
		outer = Vector2(6.2, -12.2)
		inner = Vector2(2.6, -11.0)
		middle = outer.lerp(inner, 0.5)
	var flip := Vector2(side, 1.0)
	_curve(brush, outer * flip + by, middle * flip + by, inner * flip + by, 0.8)


static func _paint_front_mouth(brush: SideBrush, s: SideSubject, by: Vector2, bend: float) -> void:
	var level := SideFace.MOUTH_LEVELS if s.v[SidePose.MOOD] >= _SHOUT else s.face.mouth
	if level > 0:
		var size := Vector2(1.5, 0.35 + 0.4 * level)
		var mouth := SideBrush.ellipse(by + Vector2(0.0, -3.9 + size.y), size)
		brush.fill(mouth, SidePalette.MOUTH)
		brush.trim(mouth + PackedVector2Array([mouth[0]]), _INK, 0.5)
		return
	if s.v[SidePose.BLUSH] > 0.5:
		bend = 1.0
	var half := 1.4 - 0.2 * bend
	var corner := -3.6 - 0.2 * bend
	_curve(brush, by + Vector2(-half, corner), by + Vector2(0.0, -3.0 + 0.2 * bend), by + Vector2(half, corner), 0.7)


# One drop runs down the cheek and fades.
static func _paint_tear(brush: SideBrush, s: SideSubject, from: Vector2, way: float) -> void:
	var phase := s.face.tear_phase
	brush.fill(SideBrush.ellipse(from + Vector2(0.0, way * phase), Vector2(0.7, 1.1)), Color(SidePalette.TEAR, 1.0 - phase * phase))
