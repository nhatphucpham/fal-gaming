class_name SideScholarFace
extends RefCounted
## A gentle man's face: fine brows and long eyes, one of them in profile.
## Mouth and tears are SideManFace's. In the head's own space.

const _EYE := "M4.3-7.6Q5.4-10.1 7.7-9.9Q8.7-7.9 7.7-6Q5.3-6 4.3-7.6Z"
const _LID_LOW: float = -6.0
const _BROW: float = 0.95


static func paint_profile(brush: SideBrush, s: SideSubject) -> void:
	var mood := s.face.get_mood()
	var is_clenched := s.v[SidePose.MOOD] > 0.0
	if s.v[SidePose.EYES] > 0.0 or (s.face.is_blinking and not is_clenched):
		SideManFace.draw_curve(brush, Vector2(4.4, -7.9), Vector2(6.2, -6.3), Vector2(8.1, -7.4), 1.0)
	else:
		_paint_profile_eye(brush, s, 0.86 if is_clenched else mood.x)
	var frown := 1.0 if is_clenched else mood.y * 0.8
	var lift := 0.0 if is_clenched else mood.z
	SideManFace.draw_curve(brush, Vector2(4.0, -11.8 - lift - frown), Vector2(6.2, -13.0 - lift), Vector2(8.6, -12.0 - lift + frown), _BROW, s.colors[SidePalette.HAIR])
	SideManFace.paint_profile_mouth(brush, s)
	brush.trim(PackedVector2Array([Vector2(9.6, -5.4), Vector2(10.0, -5.1), Vector2(10.4, -5.1)]), s.colors[SidePalette.SKIN_DARK], 0.75)
	if s.face.is_crying:
		SideManFace.paint_tear(brush, s, Vector2(6.0, -5.6), 4.6)


static func paint_front(brush: SideBrush, s: SideSubject) -> void:
	var by := Vector2(s.v[SidePose.GAZE] * 0.5, s.v[SidePose.NOD])
	var mood := s.face.get_mood()
	var is_clenched := s.v[SidePose.MOOD] > 0.0
	var frown := 1.0 if is_clenched else mood.y * 0.8
	var lift := 0.0 if is_clenched else mood.z
	for side: float in [-1.0, 1.0]:
		var eye := Vector2(3.9 * side, -8.5) + by
		if s.v[SidePose.EYES] > 0.0 or s.face.is_blinking:
			SideManFace.draw_curve(brush, eye + Vector2(-1.8, 0.1), eye + Vector2(0.0, 1.5), eye + Vector2(1.8, 0.1), 1.0)
		else:
			_paint_front_eye(brush, s, eye, 0.86 if is_clenched else mood.x)
		var flip := Vector2(side, 1.0)
		SideManFace.draw_curve(brush, Vector2(6.1, -12.6 - lift - frown) * flip + by, Vector2(3.9, -13.8 - lift) * flip + by, Vector2(1.7, -12.6 - lift + frown) * flip + by, _BROW, s.colors[SidePalette.HAIR])
		if s.face.is_crying:
			SideManFace.paint_tear(brush, s, eye + Vector2(0.6 * side, 2.4), 4.2)
	SideManFace.draw_curve(brush, Vector2(-0.5, -5.6) + by, Vector2(0.2, -5.1) + by, Vector2(1.0, -5.6) + by, 0.8, s.colors[SidePalette.SKIN_DARK])
	SideManFace.paint_front_mouth(brush, s)


# Pointed at its tail, flat ahead, the iris at the front edge: it looks
# where the face does.
static func _paint_profile_eye(brush: SideBrush, s: SideSubject, open: float) -> void:
	var squeeze := Transform2D(0.0, Vector2(1.0, open), 0.0, Vector2(0.0, _LID_LOW * (1.0 - open)))
	var eye := squeeze * SideOutline.read_shape(_EYE)
	brush.fill(eye, SidePalette.EYE_WHITE)
	brush.canvas.push_clip(eye)
	brush.fill(SideBrush.ellipse(Vector2(7.15, -7.9), Vector2(1.12, 1.85)), s.colors[SidePalette.IRIS])
	brush.fill(SideBrush.dot(Vector2(7.3, -8.6), 0.45), SidePalette.EYE_WHITE)
	brush.canvas.pop_clip(1)
	SideManFace.draw_curve(brush, squeeze * Vector2(3.9, -7.8), squeeze * Vector2(5.2, -10.4), squeeze * Vector2(8.2, -9.9), 1.05)


static func _paint_front_eye(brush: SideBrush, s: SideSubject, at: Vector2, open: float) -> void:
	var white := SideBrush.ellipse(at, Vector2(1.8, 2.1 * open))
	var look := at + Vector2(0.25 + s.v[SidePose.GAZE] * 0.5, 0.1)
	brush.fill(white, SidePalette.EYE_WHITE)
	brush.canvas.push_clip(white)
	brush.fill(SideBrush.ellipse(look, Vector2(1.3, 1.8)), s.colors[SidePalette.IRIS])
	brush.fill(SideBrush.dot(look + Vector2(-0.3, -0.6), 0.5), SidePalette.EYE_WHITE)
	brush.canvas.pop_clip(1)
	SideManFace.draw_curve(brush, at + Vector2(-2.1, -0.5 * open), at + Vector2(0.0, -2.8 * open), at + Vector2(2.1, -0.7 * open), 1.05)
