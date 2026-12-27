class_name SidePauperFace
extends RefCounted
## Eyes, brows, mouth and tears of the hollow face, in the head's own space.
## It shows the same moods and mouth levels as SideManFace, but the brows
## droop at their ends even at rest.

const _SHOUT: float = 2.0
const _EYE_Y: float = -11.5
const _EYE := "M4.8-11Q6.6-13.2 8.8-12.6Q9.3-11.3 8.6-10.2Q6.4-9.8 4.8-11Z"
## How far the brows' ends hang at rest.
const _DROOP: float = 0.8


static func paint_profile(brush: SideBrush, s: SideSubject) -> void:
	var mood := s.face.get_mood()
	var is_clenched := s.v[SidePose.MOOD] > 0.0
	_curve(brush, Vector2(5.0, _EYE_Y + 2.5), Vector2(6.8, _EYE_Y + 3.3), Vector2(8.5, _EYE_Y + 2.3), 0.8, s.colors[SidePalette.SKIN_DARK])
	if s.v[SidePose.EYES] > 0.0 or (s.face.is_blinking and not is_clenched):
		_curve(brush, Vector2(4.8, _EYE_Y + 0.3), Vector2(6.8, _EYE_Y + 1.6), Vector2(8.7, _EYE_Y + 0.5), 1.05)
	else:
		_paint_profile_eye(brush, s, 1.0 if is_clenched else mood.x)
	var droop := -0.6 if is_clenched else _DROOP - mood.y * 0.7
	_curve(brush, Vector2(4.4, -14.9 - mood.z + droop * 0.7), Vector2(6.4, -15.4 - mood.z), Vector2(9.2, -15.0 - mood.z - droop * 0.7), 1.15, s.colors[SidePalette.HAIR])
	_paint_profile_mouth(brush, s)
	if s.face.is_crying:
		_paint_tear(brush, s, Vector2(6.6, -9.6), 5.0)


static func paint_front(brush: SideBrush, s: SideSubject) -> void:
	var mood := s.face.get_mood()
	var by := Vector2(s.v[SidePose.GAZE] * 0.5, s.v[SidePose.NOD])
	var is_clenched := s.v[SidePose.MOOD] > 0.0
	var droop := -0.6 if is_clenched else _DROOP - mood.y * 0.7
	for side: float in [-1.0, 1.0]:
		var eye := Vector2(4.2 * side, _EYE_Y + 0.1) + by
		_curve(brush, eye + Vector2(-1.6, 2.5), eye + Vector2(0.0, 3.4), eye + Vector2(1.6, 2.4), 0.8, s.colors[SidePalette.SKIN_DARK])
		if s.v[SidePose.EYES] > 0.0 or s.face.is_blinking:
			_curve(brush, eye + Vector2(-1.75, 0.2), eye + Vector2(0.0, 1.5), eye + Vector2(1.75, 0.2), 1.0)
		else:
			_paint_front_eye(brush, s, eye, 1.0 if is_clenched else mood.x)
		_curve(brush, Vector2((4.2 - 2.1) * side, -15.0 - mood.z - droop * 0.7) + by, Vector2(4.5 * side, -15.5 - mood.z) + by, Vector2((4.2 + 2.1) * side, -15.0 - mood.z + droop * 0.8) + by, 1.05, s.colors[SidePalette.HAIR])
		if s.face.is_crying:
			_paint_tear(brush, s, eye + Vector2(0.4 * side, 1.8), 5.0)
	_curve(brush, Vector2(-0.9, -7.6) + by, Vector2(0.0, -7.0) + by, Vector2(1.0, -7.6) + by, 0.75, s.colors[SidePalette.SKIN_DARK])
	if s.face.mouth > 0 or s.v[SidePose.MOOD] >= _SHOUT:
		_paint_open(brush, by + Vector2(0.0, -4.3), Vector2(1.9, 1.7 * _get_openness(s)))
	else:
		var bend := mood.w - 0.4
		_curve(brush, by + Vector2(-1.8, -4.4 - 0.3 * bend), by + Vector2(0.0, -4.4 + 0.7 * bend), by + Vector2(1.8, -4.4 - 0.3 * bend), 0.9)


static func _paint_profile_mouth(brush: SideBrush, s: SideSubject) -> void:
	if s.face.mouth > 0 or s.v[SidePose.MOOD] >= _SHOUT:
		_paint_open(brush, Vector2(9.4, -4.3), Vector2(1.5, 1.6 * _get_openness(s)))
		return
	var bend := s.face.get_mood().w - 0.4
	_curve(brush, Vector2(7.8, -4.4 - 0.4 * bend), Vector2(9.3, -4.4 + 0.5 * bend), Vector2(10.8, -4.7), 0.9)


static func _get_openness(s: SideSubject) -> float:
	if s.v[SidePose.MOOD] >= _SHOUT:
		return 1.0
	return 0.3 + 0.7 * s.face.mouth / SideFace.MOUTH_LEVELS


static func _paint_open(brush: SideBrush, at: Vector2, size: Vector2) -> void:
	var mouth := SideBrush.ellipse(at, size)
	brush.fill(mouth, SidePalette.MOUTH)
	brush.trim(mouth + PackedVector2Array([mouth[0]]), SidePalette.INK, 0.7)


# One wedge behind the bridge of the nose, the pupil at its front edge.
static func _paint_profile_eye(brush: SideBrush, s: SideSubject, open: float) -> void:
	const LID_LOW: float = -10.2
	var squeeze := Transform2D(0.0, Vector2(1.0, open), 0.0, Vector2(0.0, LID_LOW * (1.0 - open)))
	var eye := squeeze * SideOutline.read_shape(_EYE)
	brush.fill(eye, SidePalette.EYE_WHITE)
	brush.canvas.push_clip(eye)
	brush.fill(SideBrush.ellipse(Vector2(8.5, _EYE_Y + 0.1), Vector2(0.9, 1.35)), s.colors[SidePalette.IRIS])
	brush.canvas.pop_clip(1)
	_curve(brush, squeeze * Vector2(4.6, -10.9), squeeze * Vector2(6.5, -13.3), squeeze * Vector2(8.9, -12.7), 1.1)


static func _paint_front_eye(brush: SideBrush, s: SideSubject, at: Vector2, open: float) -> void:
	var white := SideBrush.ellipse(at, Vector2(1.75, 1.5 * open))
	brush.fill(white, SidePalette.EYE_WHITE)
	brush.canvas.push_clip(white)
	brush.fill(SideBrush.ellipse(at + Vector2(s.v[SidePose.GAZE] * 0.4, 0.2), Vector2(1.08, 1.15)), s.colors[SidePalette.IRIS])
	brush.canvas.pop_clip(1)
	_curve(brush, at + Vector2(-1.9, -0.6 * open), at + Vector2(0.0, -1.9 * open), at + Vector2(1.9, -0.6 * open), 1.05)


static func _curve(brush: SideBrush, from: Vector2, control: Vector2, to: Vector2, width: float, color: Color = SidePalette.INK) -> void:
	const STEPS: int = 6
	var points := PackedVector2Array()
	for index: int in STEPS + 1:
		var t := float(index) / STEPS
		points.append(from.lerp(control, t).lerp(control.lerp(to, t), t))
	brush.trim(points, color, width)


# One drop runs down the cheek and fades.
static func _paint_tear(brush: SideBrush, s: SideSubject, from: Vector2, way: float) -> void:
	var phase := s.face.tear_phase
	brush.fill(SideBrush.ellipse(from + Vector2(0.0, way * phase), Vector2(0.7, 1.1)), Color(SidePalette.TEAR, 1.0 - phase * phase))
