class_name SideManFace
extends RefCounted
## Eyes, brows, mouth and tears of a man's face, in the head's own space.
## It shows the same moods and mouth levels as SideFacePainter.

const _EYE := "M4.9-8.2Q6.4-10 8.7-9.5Q9.2-8.3 8.5-7.1Q6.4-6.9 4.9-8.2Z"
const _MOUTH_OPEN := "M7.2-3.6Q9-4.1 11-3.7L10.6-1.6Q8-1.2 7.2-3.6Z"
const _GRIN := "M7.2-3.4Q9-4.1 11-3.7L10.6-1.6Q8-1.2 7.2-3.4Z"
const _SHOUT: float = 2.0
const _BROW: float = 1.6


static func paint_profile(brush: SideBrush, s: SideSubject) -> void:
	var mood := s.face.get_mood()
	var is_clenched := s.v[SidePose.MOOD] > 0.0
	if s.v[SidePose.EYES] > 0.0 or (s.face.is_blinking and not is_clenched):
		draw_curve(brush, Vector2(5.2, -8.2), Vector2(6.8, -7.2), Vector2(8.6, -7.9), 1.1)
	else:
		_paint_profile_eye(brush, s, 1.0 if is_clenched else mood.x)
	if is_clenched:
		draw_curve(brush, Vector2(4.0, -12.5), Vector2(7.0, -12.1), Vector2(9.8, -10.9), _BROW)
	else:
		draw_curve(brush, Vector2(4.2, -11.6 - mood.z - mood.y * 0.4), Vector2(6.8, -13.0 - mood.z + mood.y * 0.4), Vector2(9.7, -11.9 - mood.z + mood.y * 0.8), _BROW)
	if not s.look.has_beard:
		paint_profile_mouth(brush, s)
	if s.face.is_crying:
		paint_tear(brush, s, Vector2(6.6, -6.2), 4.6)


## Over the beard, when there is one.
static func paint_profile_mouth(brush: SideBrush, s: SideSubject) -> void:
	if s.v[SidePose.MOOD] >= _SHOUT:
		var teeth := SideOutline.read_shape(_GRIN)
		brush.fill(teeth, SidePalette.EYE_WHITE)
		brush.trim(teeth + PackedVector2Array([teeth[0]]), SidePalette.INK, 0.7)
		brush.trim(PackedVector2Array([Vector2(7.6, -2.7), Vector2(10.6, -2.7)]), SidePalette.INK, 0.4)
	elif s.v[SidePose.MOOD] > 0.0:
		draw_curve(brush, Vector2(7.6, -2.4), Vector2(9.0, -3.1), Vector2(10.6, -2.9), 0.8)
	elif s.face.mouth == 0:
		var bend := s.face.get_mood().w
		draw_curve(brush, Vector2(7.7, -2.6 - 0.5 * bend), Vector2(9.2, -2.4 + 0.25 * bend), Vector2(10.6, -2.9), 0.8)
	else:
		paint_open(brush, Transform2D(0.0, Vector2(1.0, get_openness(s)), 0.0, Vector2(0.0, -2.7 * (1.0 - get_openness(s)))) * SideOutline.read_shape(_MOUTH_OPEN))


static func paint_front(brush: SideBrush, s: SideSubject) -> void:
	var by := Vector2(s.v[SidePose.GAZE] * 0.5, s.v[SidePose.NOD])
	var mood := s.face.get_mood()
	var is_clenched := s.v[SidePose.MOOD] > 0.0
	for side: float in [-1.0, 1.0]:
		var eye := Vector2(4.0 * side, -8.4) + by
		if s.v[SidePose.EYES] > 0.0 or s.face.is_blinking:
			draw_curve(brush, eye + Vector2(-2.0, 0.2), eye + Vector2(0.0, 1.1), eye + Vector2(2.0, 0.2), 1.0)
		else:
			_paint_front_eye(brush, s, eye, 1.0 if is_clenched else mood.x)
		var flip := Vector2(side, 1.0)
		if is_clenched:
			brush.trim(PackedVector2Array([Vector2(6.6, -12.2) * flip + by, Vector2(2.0, -10.6) * flip + by]), SidePalette.INK, 1.5)
		else:
			draw_curve(brush, Vector2(6.6, -11.6 - mood.z - mood.y * 0.2) * flip + by, Vector2(4.4, -12.6 - mood.z + mood.y * 0.3) * flip + by, Vector2(2.2, -11.6 - mood.z + mood.y * 0.8) * flip + by, 1.5)
		if s.face.is_crying:
			paint_tear(brush, s, eye + Vector2(0.6 * side, 1.8), 4.2)
	draw_curve(brush, Vector2(-0.6, -5.6) + by, Vector2(0.2, -5.1) + by, Vector2(1.0, -5.6) + by, 0.8, s.colors[SidePalette.SKIN_DARK])


static func paint_front_mouth(brush: SideBrush, s: SideSubject) -> void:
	var by := Vector2(s.v[SidePose.GAZE] * 0.5, s.v[SidePose.NOD])
	if s.face.mouth > 0 or s.v[SidePose.MOOD] >= _SHOUT:
		var size := Vector2(1.9, 1.5 * get_openness(s))
		paint_open(brush, SideBrush.ellipse(by + Vector2(0.0, -3.2 + size.y), size))
		return
	var bend := s.face.get_mood().w
	draw_curve(brush, by + Vector2(-2.0, -3.0 - 0.3 * bend), by + Vector2(0.0, -2.6 + 0.4 * bend), by + Vector2(2.0, -3.0 - 0.3 * bend), 0.8)


static func get_openness(s: SideSubject) -> float:
	if s.v[SidePose.MOOD] >= _SHOUT:
		return 1.0
	return 0.3 + 0.7 * s.face.mouth / SideFace.MOUTH_LEVELS


static func paint_open(brush: SideBrush, mouth: PackedVector2Array) -> void:
	brush.fill(mouth, SidePalette.MOUTH)
	brush.trim(mouth + PackedVector2Array([mouth[0]]), SidePalette.INK, 0.6)


# The upper lid comes down as `open` falls below 1.
static func _paint_profile_eye(brush: SideBrush, s: SideSubject, open: float) -> void:
	const LID_LOW: float = -7.1
	var squeeze := Transform2D(0.0, Vector2(1.0, open), 0.0, Vector2(0.0, LID_LOW * (1.0 - open)))
	var eye := squeeze * SideOutline.read_shape(_EYE)
	brush.fill(eye, SidePalette.EYE_WHITE)
	brush.canvas.push_clip(eye)
	brush.fill(SideBrush.ellipse(Vector2(8.2, -8.3), Vector2(0.95, 1.45)), s.colors[SidePalette.IRIS])
	brush.canvas.pop_clip(1)
	draw_curve(brush, squeeze * Vector2(4.5, -8.5), squeeze * Vector2(6.3, -10.5), squeeze * Vector2(8.9, -9.8), 1.1)


static func _paint_front_eye(brush: SideBrush, s: SideSubject, at: Vector2, open: float) -> void:
	var white := SideBrush.ellipse(at, Vector2(1.7, 1.45 * open))
	brush.fill(white, SidePalette.EYE_WHITE)
	brush.canvas.push_clip(white)
	brush.fill(SideBrush.ellipse(at + Vector2(s.v[SidePose.GAZE] * 0.4, 0.1), Vector2(1.05, 1.3)), s.colors[SidePalette.IRIS])
	brush.canvas.pop_clip(1)
	draw_curve(brush, at + Vector2(-2.1, -0.8 * open), at + Vector2(0.0, -2.0 * open), at + Vector2(2.1, -0.8 * open), 1.0)


static func draw_curve(brush: SideBrush, from: Vector2, control: Vector2, to: Vector2, width: float, color: Color = SidePalette.INK) -> void:
	const STEPS: int = 6
	var points := PackedVector2Array()
	for index: int in STEPS + 1:
		var t := float(index) / STEPS
		points.append(from.lerp(control, t).lerp(control.lerp(to, t), t))
	brush.trim(points, color, width)


# One drop runs down the cheek and fades.
static func paint_tear(brush: SideBrush, s: SideSubject, from: Vector2, way: float) -> void:
	var phase := s.face.tear_phase
	brush.fill(SideBrush.ellipse(from + Vector2(0.0, way * phase), Vector2(0.7, 1.1)), Color(SidePalette.TEAR, 1.0 - phase * phase))
