class_name SideElderFace
extends RefCounted
## What an old face shows, in the head's own space: heavy lids, bags under
## the eyes, bushy or thin brows and a sunken mouth. A clip asks for LIPS,
## BROW and EYES; a voice moves the mouth over that, and the mood adds to it.

enum Lips { CALM, LAUGH, SAD, PURSED, OPEN, PRESSED }
enum Brow { CALM, SAD, FROWN, RAISED }

const _EYE_Y: float = -11.2
const _PROFILE_EYE := "M-2 .5Q-.7-1.7 1.1-1.75Q1.9 0 1 1.6Q-.8 1.7-2 .5Z"
const _SHOUT: float = 2.0
const _MAN_MOUTH := Color("7e2f38")
const _WOMAN_MOUTH := Color("a03a48")
const _TONGUE := Color("e0797a")
const _SQUINT: float = 0.52


static func is_man(s: SideSubject) -> bool:
	return s.frame.body.head == SideBody.Head.OLD_MAN


static func paint_profile_eye(brush: SideBrush, s: SideSubject) -> void:
	var at := Vector2(8.6 if is_man(s) else 8.4, _EYE_Y)
	var size := Vector2(1.8, 1.75)
	var shut := _get_shut(s)
	if shut > 0:
		_paint_shut(brush, s, at, size.x, shut)
	else:
		# One wedge right behind the nose, its corner towards the ear.
		var open := _get_openness(s)
		var place := Transform2D(0.0, Vector2(1.0, open), 0.0, at + Vector2(0.0, 0.6 * (1.0 - open)))
		var eye := place * SideOutline.read_shape(_PROFILE_EYE)
		brush.fill(eye, SidePalette.EYE_WHITE)
		brush.canvas.push_clip(eye)
		var iris := place * Vector2(0.8 + clampf(s.v[SidePose.GAZE], -1.0, 0.3) * 0.9, 0.0)
		brush.fill(SideBrush.ellipse(iris, Vector2(0.85, 1.5)), s.colors[SidePalette.IRIS])
		brush.fill(SideBrush.ellipse(iris + Vector2(0.2, -0.6 * open), Vector2(0.3, 0.4 * open)), SidePalette.EYE_WHITE)
		brush.canvas.pop_clip(1)
		SideManFace.draw_curve(brush, place * Vector2(-2.5, 0.9), place * Vector2(-0.9, -1.8), place * Vector2(1.5, -1.8), 1.1)
	_paint_around(brush, s, at, size.x, -1.0)
	if s.face.is_crying:
		SideManFace.paint_tear(brush, s, at + Vector2(-0.6, 2.4), 5.0)


static func paint_front_eyes(brush: SideBrush, s: SideSubject) -> void:
	const SIZE := Vector2(1.9, 1.8)
	var shut := _get_shut(s)
	for side: float in [-1.0, 1.0]:
		var at := Vector2(4.7 * side, _EYE_Y)
		if shut > 0:
			_paint_shut(brush, s, at, SIZE.x, shut)
		else:
			_paint_front_eye(brush, s, at, SIZE, side)
		_paint_around(brush, s, at, SIZE.x, side)
		if s.face.is_crying:
			SideManFace.paint_tear(brush, s, at + Vector2(0.5 * side, 2.4), 4.6)


## `wide`: 1 seen from the front, less from the side.
static func paint_mouth(brush: SideBrush, s: SideSubject, x: float, wide: float) -> void:
	var man := is_man(s)
	var at := Vector2(x, (-3.1 if man else -4.4) + s.v[SidePose.JAW] * 0.5)
	var lips := get_lips(s)
	match lips:
		Lips.LAUGH, Lips.OPEN:
			_paint_open(brush, at, wide, 1.0 if lips == Lips.LAUGH else _get_voice(s), lips == Lips.LAUGH, _MAN_MOUTH if man else _WOMAN_MOUTH)
			return
		Lips.SAD:
			_curve(brush, at, wide, [Vector2(-1.9, 0.6), Vector2(0.0, -1.3), Vector2(1.9, 0.7)])
		Lips.PURSED:
			var ring := SideBrush.ellipse(at + Vector2(0.6 * wide, -0.1), Vector2(0.95 * wide, 1.0))
			brush.fill(ring, _MAN_MOUTH if man else _WOMAN_MOUTH)
			brush.trim(ring + PackedVector2Array([ring[0]]), SidePalette.INK, 0.85)
		Lips.PRESSED:
			_curve(brush, at, wide, [Vector2(-1.6, 0.0), Vector2(0.0, -0.4), Vector2(1.5, 0.0)])
		_:
			_curve(brush, at, wide, [Vector2(-2.0, -0.4), Vector2(0.0, 1.0), Vector2(2.0, -0.5)])
	if not man:
		SideManFace.draw_curve(brush, at + Vector2(-1.5 * wide, 1.5), at + Vector2(0.0, 2.1), at + Vector2(1.2 * wide, 1.5), 0.6, s.colors[SidePalette.SKIN_DARK])


static func paint_cheek(brush: SideBrush, s: SideSubject, x: float, wide: float) -> void:
	var puff := s.v[SidePose.PUFF]
	var warm := s.colors[SidePalette.SKIN].lerp(SidePalette.BLUSH, 0.42)
	brush.fill(SideBrush.ellipse(Vector2(x, -6.6), Vector2(wide * (1.0 + puff * 0.25), 1.6 * (1.0 + puff * 0.5))), Color(warm, 0.6))


## The mouth as it is now: voice before clip before mood.
static func get_lips(s: SideSubject) -> Lips:
	const CLEAR: float = 0.3
	if s.face.mouth > 0 or s.v[SidePose.MOOD] >= _SHOUT:
		return Lips.OPEN
	var asked := int(s.v[SidePose.LIPS]) as Lips
	if asked != Lips.CALM:
		return asked
	if s.v[SidePose.MOOD] > 0.0:
		return Lips.PRESSED
	return Lips.SAD if s.face.get_mood().w < -CLEAR else Lips.CALM


static func _get_voice(s: SideSubject) -> float:
	const STILL: float = 0.62
	return STILL if s.face.mouth == 0 else 0.3 + 0.55 * s.face.mouth / SideFace.MOUTH_LEVELS


# 0: open; else how it is shut, as SidePose.EYES.
static func _get_shut(s: SideSubject) -> int:
	var eyes := int(s.v[SidePose.EYES])
	if eyes > 0:
		return eyes
	return 1 if s.face.is_blinking and s.v[SidePose.MOOD] <= 0.0 else 0


static func _get_openness(s: SideSubject) -> float:
	return (_SQUINT if s.v[SidePose.EYES] < 0.0 else 1.0) * minf(1.0, s.face.get_mood().x)


static func _paint_shut(brush: SideBrush, s: SideSubject, at: Vector2, half: float, how: int) -> void:
	const LAUGHING: int = 2
	const SQUEEZED: int = 3
	if how == LAUGHING:
		SideManFace.draw_curve(brush, at + Vector2(-half, 0.6), at + Vector2(0.0, -1.9), at + Vector2(half, 0.6), 1.15)
	elif how == SQUEEZED:
		SideManFace.draw_curve(brush, at + Vector2(-half, -1.0), at + Vector2(0.0, 1.1), at + Vector2(half, -0.2), 1.2)
		SideManFace.draw_curve(brush, at + Vector2(-half * 0.8, 1.2), at + Vector2(0.0, 0.6), at + Vector2(half * 0.8, 1.1), 0.7, s.colors[SidePalette.SKIN_DARK])
	else:
		SideManFace.draw_curve(brush, at + Vector2(-half, 0.0), at + Vector2(0.0, 1.6), at + Vector2(half, 0.0), 1.05)


# Its lid hangs at the outer corner.
static func _paint_front_eye(brush: SideBrush, s: SideSubject, at: Vector2, size: Vector2, side: float) -> void:
	var open := _get_openness(s)
	var tall := size.y * open
	var white := SideBrush.ellipse(at + Vector2(0.0, 0.6 * (1.0 - open)), Vector2(size.x, tall))
	var iris := at + Vector2((0.25 + s.v[SidePose.GAZE]) * size.x * 0.5, 0.1)
	brush.fill(white, SidePalette.EYE_WHITE)
	brush.canvas.push_clip(white)
	brush.fill(SideBrush.ellipse(iris, size * Vector2(0.62, 0.78)), s.colors[SidePalette.IRIS])
	brush.fill(SideBrush.ellipse(iris + Vector2(-0.35, -size.y * 0.3), size * 0.2), SidePalette.EYE_WHITE)
	brush.canvas.pop_clip(1)
	var outer := at + Vector2((size.x + 0.5) * side, 0.2)
	SideManFace.draw_curve(brush, at + Vector2(-size.x * side, -tall * 0.35), at + Vector2(0.0, -tall * 1.35), outer, 1.1)


# The bag under an eye and the brow over it; `side`: where its outer end is.
static func _paint_around(brush: SideBrush, s: SideSubject, at: Vector2, half: float, side: float) -> void:
	SideManFace.draw_curve(brush, at + Vector2(-half * 0.8, 2.5), at + Vector2(0.0, 3.5), at + Vector2(half * 0.8, 2.4), 0.65, s.colors[SidePalette.SKIN_DARK])
	var man := is_man(s)
	var asked := int(s.v[SidePose.BROW]) as Brow
	var mood := s.face.get_mood()
	var tilt := mood.y
	var high := 15.2 if man else 15.0
	high += mood.z
	if asked == Brow.SAD:
		tilt = -1.0
	elif asked == Brow.FROWN or s.v[SidePose.MOOD] > 0.0:
		tilt = 1.0
		high -= 0.8
	elif asked == Brow.RAISED:
		high += 1.6
	var ends: Array[Vector2] = []
	for way: float in [-1.0, 1.0]:
		var hang := 0.7 if man and way * side > 0.0 else 0.0
		ends.append(Vector2(at.x + (half + 0.5) * way, -high - side * way * tilt * 0.9 + hang))
	var middle := Vector2(at.x, -high - lerpf(1.2, 0.2, minf(1.0, absf(tilt))))
	if man:
		SideManFace.draw_curve(brush, ends[0], middle, ends[1], 3.0)
	SideManFace.draw_curve(brush, ends[0], middle, ends[1], 1.7 if man else 1.2, s.colors[SidePalette.HAIR if man else SidePalette.HAIR_LIGHT])


static func _curve(brush: SideBrush, at: Vector2, wide: float, points: Array[Vector2]) -> void:
	var size := Vector2(wide, 1.0)
	SideManFace.draw_curve(brush, at + points[0] * size, at + points[1] * size, at + points[2] * size, 1.0)


# Laughing it shows its one tooth.
static func _paint_open(brush: SideBrush, at: Vector2, wide: float, open: float, has_tooth: bool, color: Color) -> void:
	const SHAPE := "M-2.6-1Q0-.4 2.6-1Q1.9 2.6 0 2.6Q-2 2.5-2.6-1Z"
	var mouth := Transform2D(0.0, Vector2(wide * maxf(open, 0.55), open), 0.0, at) * SideOutline.read_shape(SHAPE)
	brush.fill(mouth, color)
	brush.canvas.push_clip(mouth)
	brush.fill(SideBrush.ellipse(at + Vector2(0.0, 2.3), Vector2(1.7 * wide, 1.1)), _TONGUE)
	if has_tooth:
		brush.fill(PackedVector2Array([at + Vector2(-0.2, -1.2), at + Vector2(0.9, -1.2), at + Vector2(0.9, 0.0), at + Vector2(-0.2, 0.0)]), SidePalette.EYE_WHITE)
	brush.canvas.pop_clip(1)
	brush.trim(mouth + PackedVector2Array([mouth[0]]), SidePalette.INK, 0.85)
