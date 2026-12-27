class_name SideStoutFace
extends RefCounted
## Eyes, brows, mouth, cheeks, beard and tears of a stout man's face, in the
## head's own space. It shows the same moods and mouth levels as
## SideManFace; eyes shut in a happy mood are laughing ones.

const _EYE := "M4.8-12Q6.4-14.75 8.6-13Q9.2-11.7 8.3-10.3Q6.2-9.8 4.8-12Z"
const _LID_LOW: float = -10.3
const _SHOUT: float = 2.0
const _HAPPY: float = 0.5
const _BROW: float = 1.7
const _BALD_BROW := Color("6b4433")
const _MOUSTACHE := "M11.6-7.2Q9.4-8.2 7-6.4Q5.4-5 3.2-5.6Q4.4-3.8 7-4.4Q9.4-5 11.8-6Z"
const _MOUSTACHE_FRONT := "M0-7Q-3.4-7.8-5-5.8Q-6.4-4.6-8-5.4Q-6.8-3.4-4.4-4Q-2-4.8 0-5.6Q2-4.8 4.4-4Q6.8-3.4 8-5.4Q6.4-4.6 5-5.8Q3.4-7.8 0-7Z"
## The tuft on the chin from the side and before: short, and long.
const _TUFT: Array[String] = ["M9.4-1.4Q8.2-1.8 7.4-1.2Q8 1 9.6 1.6Q10.4 .2 9.4-1.4Z", "M-1.3-1.4Q0-2 1.3-1.4Q1 1 0 1.8Q-1 1-1.3-1.4Z"]
const _LONG_BEARD: Array[String] = ["M10.6-2Q7-2.6 4.6-1Q5.6 6 10 13Q12.6 6 10.6-2Z", "M-4.6-1.6Q0-3 4.6-1.6Q4 7 0 13Q-4 7-4.6-1.6Z"]
const _NOSE_FRONT := "M-2.3-8.4Q-2.6-10.8 0-11Q2.6-10.8 2.3-8.4Q0-7.2-2.3-8.4Z"


static func paint_cheek(brush: SideBrush, s: SideSubject, at: Vector2, half: float) -> void:
	brush.fill(SideBrush.ellipse(at, Vector2(half, 1.9)), Color(SidePalette.BLUSH, 0.55 + 0.3 * s.v[SidePose.BLUSH]))


static func paint_profile(brush: SideBrush, s: SideSubject) -> void:
	var mood := s.face.get_mood()
	var is_clenched := s.v[SidePose.MOOD] > 0.0
	if _is_shut(s):
		var bow := -1.9 if mood.w > _HAPPY else 1.9
		_curve(brush, Vector2(4.8, -11.7 - bow * 0.3), Vector2(7.0, -11.7 + bow), Vector2(8.6, -11.4), 1.2)
	else:
		_paint_profile_eye(brush, s, 1.0 if is_clenched else mood.x)
	var drop := 0.9 if is_clenched else mood.y * 0.8
	var lift := 0.0 if is_clenched else mood.z
	_curve(brush, Vector2(4.6, -15.8 - lift - drop), Vector2(7.0, -17.1 - lift + absf(drop) * 0.8), Vector2(9.4, -16.1 - lift + drop), _BROW, _get_brow_color(s))
	_paint_mouth(brush, s, Vector2(8.7, -4.0), 0.9)
	_paint_beard(brush, s, 0)
	if s.face.is_crying:
		_paint_tear(brush, s, Vector2(6.6, -9.4), 6.0)


static func paint_front(brush: SideBrush, s: SideSubject) -> void:
	const EYES_Y: float = -12.6
	var by := Vector2(s.v[SidePose.GAZE] * 0.5, s.v[SidePose.NOD])
	var mood := s.face.get_mood()
	var is_clenched := s.v[SidePose.MOOD] > 0.0
	var drop := 0.9 if is_clenched else mood.y * 0.8
	var lift := 0.0 if is_clenched else mood.z
	for way: float in [-1.0, 1.0]:
		var eye := Vector2(4.5 * way, EYES_Y) + by
		if _is_shut(s):
			var bow := -1.9 if mood.w > _HAPPY else 1.9
			_curve(brush, eye + Vector2(-1.7, -bow * 0.3), eye + Vector2(0.0, bow), eye + Vector2(1.7, -bow * 0.3), 1.2)
		else:
			_paint_front_eye(brush, s, eye, 1.0 if is_clenched else mood.x)
		var flip := Vector2(way, 1.0)
		_curve(brush, Vector2(6.7, -16.4 - lift - drop) * flip + by, Vector2(4.5, -17.4 - lift + absf(drop) * 0.8) * flip + by, Vector2(2.3, -16.4 - lift + drop) * flip + by, _BROW, _get_brow_color(s))
		if s.face.is_crying:
			_paint_tear(brush, s, eye + Vector2(0.8 * way, 2.4), 6.0)
	_paint_mouth(brush, s, Vector2(0.0, -4.0) + by, 1.1)
	brush.fill(SideOutline.read_shape(_NOSE_FRONT), s.colors[SidePalette.SKIN].lerp(SidePalette.BLUSH, 0.25))
	_curve(brush, Vector2(-2.3, -9.2), Vector2(0.0, -6.8), Vector2(2.3, -9.2), 1.0, s.colors[SidePalette.SKIN_DARK])
	_paint_beard(brush, s, 1)


static func _is_shut(s: SideSubject) -> bool:
	return s.v[SidePose.EYES] > 0.0 or (s.face.is_blinking and s.v[SidePose.MOOD] <= 0.0)


static func _get_brow_color(s: SideSubject) -> Color:
	return _BALD_BROW if s.look.hair == SideLook.Hair.SHAVED else s.colors[SidePalette.HAIR]


# One eye close to the nose, looking where it points. The upper lid comes
# down as `open` falls below 1.
static func _paint_profile_eye(brush: SideBrush, s: SideSubject, open: float) -> void:
	var squeeze := Transform2D(0.0, Vector2(1.0, open), 0.0, Vector2(0.0, _LID_LOW * (1.0 - open)))
	var eye := squeeze * SideOutline.read_shape(_EYE)
	brush.fill(eye, SidePalette.EYE_WHITE)
	brush.canvas.push_clip(eye)
	brush.fill(SideBrush.ellipse(Vector2(8.25, -11.7), Vector2(0.95, 1.65)), s.colors[SidePalette.IRIS])
	brush.fill(SideBrush.ellipse(Vector2(8.45, -12.3), Vector2(0.32, 0.42)), Color.WHITE)
	brush.canvas.pop_clip(1)
	_curve(brush, squeeze * Vector2(4.8, -12.0), squeeze * Vector2(6.4, -14.75), squeeze * Vector2(8.6, -13.0), 1.2)
	_curve(brush, Vector2(5.8, -10.0), Vector2(7.0, -9.6), Vector2(8.3, -10.0), 0.7, s.colors[SidePalette.SKIN_DARK])


static func _paint_front_eye(brush: SideBrush, s: SideSubject, at: Vector2, open: float) -> void:
	var half := Vector2(1.6, 1.8 * open)
	var white := SideBrush.ellipse(at, half)
	var iris := at + Vector2(0.2 + s.v[SidePose.GAZE] * 0.4, 0.1)
	brush.fill(white, SidePalette.EYE_WHITE)
	brush.canvas.push_clip(white)
	brush.fill(SideBrush.ellipse(iris, Vector2(1.2, 1.45)), s.colors[SidePalette.IRIS])
	brush.fill(SideBrush.dot(iris + Vector2(0.35, -0.55), 0.4), Color.WHITE)
	brush.canvas.pop_clip(1)
	_curve(brush, at + Vector2(-half.x, -half.y * 0.35), at + Vector2(0.0, -half.y * 1.3), at + Vector2(half.x, -half.y * 0.35), 1.2)
	_curve(brush, at + Vector2(-1.3, 2.2), at + Vector2(0.0, 2.9), at + Vector2(1.3, 2.2), 0.7, s.colors[SidePalette.SKIN_DARK])


static func _paint_mouth(brush: SideBrush, s: SideSubject, at: Vector2, size: float) -> void:
	var bend := s.face.get_mood().w
	var is_clenched := s.v[SidePose.MOOD] > 0.0
	if s.v[SidePose.MOOD] >= _SHOUT or s.face.mouth > 0:
		_paint_open_mouth(brush, s, at, size, not is_clenched and bend > _HAPPY)
	elif is_clenched:
		_curve(brush, at + Vector2(-1.7 * size, 0.6), at + Vector2(0.0, -0.4), at + Vector2(1.7 * size, 0.3), 1.1)
	else:
		_curve(brush, at + Vector2(-2.1 * size, -0.1 - 0.5 * bend), at + Vector2(0.0, 0.5 + 0.9 * bend), at + Vector2(2.1 * size, -0.2 - 0.5 * bend), 1.0)


static func _paint_open_mouth(brush: SideBrush, s: SideSubject, at: Vector2, size: float, is_laughing: bool) -> void:
	var open := 1.0 if s.v[SidePose.MOOD] >= _SHOUT else 0.3 + 0.7 * s.face.mouth / SideFace.MOUTH_LEVELS
	var mouth := SideBrush.ellipse(at + Vector2(0.0, 2.3 * open - 1.6), Vector2(1.9 * size, 2.3 * open))
	if is_laughing:
		mouth = SideBrush.blob(PackedVector2Array([Vector2(-3.0 * size, -1.3), Vector2(0.0, -0.8), Vector2(3.0 * size, -1.3), Vector2(1.9 * size, 3.2 * open - 1.0), Vector2(-1.9 * size, 3.2 * open - 1.0)]))
		mouth = SideBrush.shifted(mouth, at)
	brush.fill(mouth, SidePalette.MOUTH)
	brush.canvas.push_clip(mouth)
	brush.fill(SideBrush.ellipse(at + Vector2(0.0, 4.4 * open - 1.2), Vector2(2.0 * size, 1.4)), SidePalette.TONGUE)
	brush.canvas.pop_clip(1)
	brush.trim(mouth + PackedVector2Array([mouth[0]]), SidePalette.INK, 0.9)


static func _paint_beard(brush: SideBrush, s: SideSubject, view: int) -> void:
	if not s.look.has_beard:
		return
	var hair := s.colors[SidePalette.HAIR]
	var is_long := s.look.has_long_beard
	var tuft := SideOutline.read_shape(_LONG_BEARD[view] if is_long else _TUFT[view])
	brush.ink(tuft, SideBrush.LINE * 1.5 if is_long else 1.0)
	brush.fill(tuft, hair)
	brush.fill(SideOutline.read_shape(_MOUSTACHE_FRONT if view == 1 else _MOUSTACHE), hair)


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
	brush.fill(SideBrush.ellipse(from + Vector2(0.0, way * phase), Vector2(0.8, 1.2)), Color(SidePalette.TEAR, 1.0 - phase * phase))
