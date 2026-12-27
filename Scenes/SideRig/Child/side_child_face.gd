class_name SideChildFace
extends RefCounted
## Eyes, brows, mouth, cheeks and tears of a child's face, in the head's own
## space. A clip may make a face of its own (the fields EYES, LIPS and BROW
## of a pose); otherwise the mood of the script shows, and the mouth moves
## with the voice.

## Eyes; 0 is open.
const SHUT: float = 1.0
const SMILING: float = 2.0
const TIGHT: float = 3.0
const DIZZY: float = 4.0
## Lips; 0 is a small smile.
const LAUGH: float = 1.0
const SULK: float = 2.0
const POUT: float = 3.0
const CRY: float = 4.0
const PRESSED: float = 5.0
## Brows; 0 is calm.
const SAD: float = 1.0
const CROSS: float = 2.0

## Lips and brow by mood.
const _MOODS: Dictionary[StringName, Vector2] = {
	&"mood.happy": Vector2(0, 0), &"mood.angry": Vector2(SULK, CROSS), &"mood.sad": Vector2(SULK, SAD), &"mood.fear": Vector2(POUT, SAD),
	&"mood.surprise": Vector2(POUT, 0), &"mood.cold": Vector2(PRESSED, 0), &"mood.hurt": Vector2(SULK, SAD), &"mood.shout": Vector2(PRESSED, CROSS),
}
const _WHITE := SidePalette.EYE_WHITE
const _INK := SidePalette.INK
const _BLUSH := Color("ff9285")
const _MOUTH := Color("a8324a")
const _TONGUE := Color("ff8f8a")
const _WATER := Color("c4ecff")
const _WATER_EDGE := Color("69b7e3")
const _WET := Color("bfe9ff")
## When a tear leaves the chin, of its way from the eye to the ground.
const _LEAVES_CHIN: float = 0.56
const _TEARS: Array[float] = [0.0, 0.5]


## What a face shows just now.
class Look:
	extends RefCounted
	var eyes: float
	var lips: float
	var brow: float
	## How wide a talking mouth is open, 0..1; 0 leaves it to `lips`.
	var talk: float
	var gaze: Vector2
	var puff: float
	var has_wet_eyes: bool

	func _init(s: SideSubject) -> void:
		var v := s.v
		var mood: Vector2 = _MOODS.get(s.face.mood_id, Vector2.ZERO)
		eyes = v[SidePose.EYES]
		lips = v[SidePose.LIPS] if v[SidePose.LIPS] > 0.0 else mood.x
		brow = v[SidePose.BROW] if v[SidePose.BROW] > 0.0 else mood.y
		if eyes == 0.0 and v[SidePose.MOOD] >= 2.0:
			eyes = TIGHT
		if s.face.is_crying:
			lips = CRY
			brow = SAD
		if eyes == 0.0 and s.face.is_blinking:
			eyes = SHUT
		talk = 0.0 if SideChildFace.is_weeping(s) else float(s.face.mouth) / SideFace.MOUTH_LEVELS
		gaze = Vector2(v[SidePose.LOOK_X] + 0.4 * v[SidePose.GAZE], v[SidePose.LOOK_Y] + 0.3 * v[SidePose.NOD])
		puff = v[SidePose.PUFF]
		has_wet_eyes = v[SidePose.TEAR] > 0.0


static func is_weeping(s: SideSubject) -> bool:
	return s.face.is_crying or s.v[SidePose.LIPS] == CRY


static func paint_profile(brush: SideBrush, s: SideSubject) -> void:
	const EYE := Vector2(8.8, -8.9)
	const SIZE := Vector2(2.1, 2.8)
	var look := Look.new(s)
	brush.canvas.push_clip(SideOutline.read_shape(SideChildHead.FACE))
	_paint_cheek(brush, Vector2(5.6, -5.2), 2.2, look)
	if look.lips == 0.0 and look.talk == 0.0:
		_curve(brush, Vector2(9.9, -4.5), Vector2(10.8, -3.0), Vector2(13.0, -3.7), 0.9)
	else:
		_paint_mouth(brush, Vector2(11.3, -3.9), 1.05, look)
	brush.canvas.pop_clip(1)
	if look.eyes == 0.0:
		_paint_profile_eye(brush, s, EYE, SIZE, look)
	else:
		_paint_shut_eye(brush, Vector2(EYE.x, -8.6), SIZE, look.eyes)
	_paint_brow(brush, s, EYE.x, -1.0, look)
	_curve(brush, Vector2(12.7, -6.9), Vector2(12.3, -7.1), Vector2(12.2, -7.5), 0.6, s.colors[SidePalette.SKIN_DARK])
	if is_weeping(s):
		_paint_running_tears(brush, s)


static func paint_front(brush: SideBrush, s: SideSubject) -> void:
	const SIZE := Vector2(2.0, 2.5)
	var look := Look.new(s)
	for side: float in [-1.0, 1.0]:
		_paint_cheek(brush, Vector2(7.0 * side, -5.2), 2.1, look)
	for side: float in [-1.0, 1.0]:
		var eye := Vector2(4.7 * side, -8.6)
		if look.eyes == 0.0:
			_paint_front_eye(brush, s, eye, SIZE, look)
		else:
			_paint_shut_eye(brush, eye, SIZE, look.eyes)
		_paint_brow(brush, s, eye.x, side, look)
		if is_weeping(s):
			_paint_front_tears(brush, s, eye, side)
	_paint_mouth(brush, Vector2(0.0, -3.9), 1.1, look)
	_curve(brush, Vector2(-0.6, -6.4), Vector2(0.0, -6.0), Vector2(0.6, -6.4), 0.8, s.colors[SidePalette.SKIN_DARK])


## Drops that have left the chin, in the figure's space: they fall straight
## down whatever the head does.
static func paint_falling_tears(brush: SideBrush, s: SideSubject) -> void:
	const FALL: float = 17.0
	if s.is_plain or not s.is_side or not is_weeping(s):
		return
	var chin := (Vector2(7.7, 0.2) * SideChild.HEAD_SIZE + Vector2(0.0, 1.0)).rotated(s.frame.head_turn)
	var from := s.at[SideRig.NECK] + chin * Vector2(s.frame.face, 1.0)
	for start: float in _TEARS:
		var way := (fposmod(s.face.tear_phase + start, 1.0) - _LEAVES_CHIN) / (1.0 - _LEAVES_CHIN)
		if way < 0.0:
			continue
		var alpha := minf(1.0, (1.0 - way) * 4.0)
		var drop := SideBrush.shifted(SideOutline.read_shape("M0-2Q1.7 .3 0 1.4Q-1.7 .3 0-2Z"), from + Vector2(0.0, 1.0 + FALL * way * way))
		brush.trim(drop, Color(_INK, alpha), 1.1)
		brush.fill(drop, Color(_WATER, alpha))


static func _curve(brush: SideBrush, from: Vector2, control: Vector2, to: Vector2, width: float, color: Color = _INK) -> void:
	const STEPS: int = 6
	var points := PackedVector2Array()
	for index: int in STEPS + 1:
		var t := float(index) / STEPS
		points.append(from.lerp(control, t).lerp(control.lerp(to, t), t))
	brush.trim(points, color, width)


static func _paint_cheek(brush: SideBrush, at: Vector2, radius: float, look: Look) -> void:
	brush.fill(SideBrush.ellipse(at, Vector2(radius * (1.0 + 0.2 * look.puff), 1.5 * (1.0 + 0.4 * look.puff))), _BLUSH)


static func _paint_brow(brush: SideBrush, s: SideSubject, x: float, side: float, look: Look) -> void:
	const Y: float = -12.6
	var tilt := side * (0.8 if look.brow == CROSS else (-0.8 if look.brow == SAD else 0.0))
	_curve(brush, Vector2(x - 1.6, Y + tilt), Vector2(x, Y - (0.0 if look.brow > 0.0 else 0.8)), Vector2(x + 1.6, Y - tilt), 0.9, s.colors[SidePalette.HAIR])


# In profile there is one eye, a wedge close to the nose, with the iris at
# its front edge: the look goes where the face goes.
static func _paint_profile_eye(brush: SideBrush, s: SideSubject, at: Vector2, size: Vector2, look: Look) -> void:
	var back := at.x - size.x
	var ahead := at.x + size.x * 0.8
	var eye := PackedVector2Array([Vector2(back, at.y + size.y * 0.05)])
	SideOutline.add_curve(eye, Vector2(at.x - size.x * 0.8, at.y - size.y * 1.02), Vector2(ahead - 0.2, at.y - size.y * 0.86))
	SideOutline.add_curve(eye, Vector2(ahead + 0.75, at.y), Vector2(ahead - 0.4, at.y + size.y * 0.95))
	SideOutline.add_curve(eye, Vector2(at.x - size.x * 0.75, at.y + size.y * 0.98), eye[0])
	brush.fill(eye, _WHITE)
	brush.canvas.push_clip(eye)
	var iris := at + Vector2(size.x * (0.34 + look.gaze.x * 0.22), 0.1 + look.gaze.y * size.y * 0.4)
	brush.fill(SideBrush.ellipse(iris, size * Vector2(0.56, 0.84)), s.colors[SidePalette.IRIS])
	brush.fill(SideBrush.ellipse(iris + size * Vector2(0.1, -0.34), size * 0.22), Color.WHITE)
	brush.fill(SideBrush.ellipse(iris + size * Vector2(-0.16, 0.38), size * 0.11), Color.WHITE)
	_paint_wet(brush, Vector2(back, at.y), ahead + 1.0, size.y, look)
	brush.canvas.pop_clip(1)
	_curve(brush, Vector2(back - 0.5, at.y - size.y * 0.22), Vector2(at.x - size.x * 0.5, at.y - size.y * 1.3), Vector2(ahead + 0.1, at.y - size.y * 0.78), 1.15)


static func _paint_front_eye(brush: SideBrush, s: SideSubject, at: Vector2, size: Vector2, look: Look) -> void:
	var eye := SideBrush.ellipse(at, size, 0.0, 30)
	brush.fill(eye, _WHITE)
	brush.canvas.push_clip(eye)
	var iris := at + Vector2((0.3 + look.gaze.x) * size.x * 0.5, 0.15 + look.gaze.y * size.y * 0.42)
	brush.fill(SideBrush.ellipse(iris, size * Vector2(0.76, 0.8)), s.colors[SidePalette.IRIS])
	brush.fill(SideBrush.ellipse(iris + size * Vector2(-0.18, -0.3), size * Vector2(0.3, 0.24)), Color.WHITE)
	brush.fill(SideBrush.ellipse(iris + size * Vector2(0.3, 0.36), size * Vector2(0.15, 0.12)), Color.WHITE)
	_paint_wet(brush, at - Vector2(size.x, 0.0), at.x + size.x, size.y, look)
	brush.canvas.pop_clip(1)
	_curve(brush, at + size * Vector2(-1.0, -0.4), at + size * Vector2(0.0, -1.28), at + size * Vector2(1.0, -0.4), 1.1)


static func _paint_wet(brush: SideBrush, from: Vector2, to_x: float, height: float, look: Look) -> void:
	if look.has_wet_eyes:
		brush.fill(PackedVector2Array([from + Vector2(0.0, height * 0.55), Vector2((from.x + to_x) / 2.0, from.y + height * 0.38), Vector2(to_x, from.y + height * 0.55), Vector2(to_x, from.y + height), from + Vector2(0.0, height)]), _WET)


static func _paint_shut_eye(brush: SideBrush, at: Vector2, size: Vector2, kind: float) -> void:
	if kind == SMILING:
		_curve(brush, at + Vector2(-size.x, 0.7), at + Vector2(0.0, -2.2), at + Vector2(size.x, 0.7), 1.15)
	elif kind == TIGHT:
		brush.trim(PackedVector2Array([at + Vector2(-size.x, -1.2), at + Vector2(size.x * 0.6, 0.2), at + Vector2(-size.x, 1.5)]), _INK, 1.05)
	elif kind == DIZZY:
		const STEPS: int = 21
		var spiral := PackedVector2Array()
		for index: int in STEPS + 1:
			spiral.append(at + Vector2.from_angle(index * 0.62) * size * index / STEPS)
		brush.trim(spiral, _INK, 0.75)
	else:
		_curve(brush, at + Vector2(-size.x, 0.3), at + Vector2(0.0, 1.9), at + Vector2(size.x, 0.3), 1.05)


static func _paint_mouth(brush: SideBrush, at: Vector2, width: float, look: Look) -> void:
	if look.talk > 0.0 and look.lips != LAUGH:
		_paint_open(brush, at, Vector2(width * 0.8, look.talk), "M-2.3-.9Q0-1.4 2.3-.9Q1.6 2.4 0 2.4Q-1.8 2.2-2.3-.9Z")
	elif look.lips == LAUGH:
		_paint_open(brush, at, Vector2(width, 1.0), "M-2.3-.9Q0-.3 2.3-.9Q1.6 2.4 0 2.4Q-1.8 2.2-2.3-.9Z")
	elif look.lips == CRY:
		_paint_open(brush, at, Vector2(width, 1.0), "M0-1.5Q2.4-1.2 2.2 1.7Q0 .9-2.2 1.7Q-2.4-1.2 0-1.5Z")
	elif look.lips == SULK:
		_curve(brush, at + Vector2(-1.7 * width, 0.7), at + Vector2(-0.6 * width, -0.7), at, 0.9)
		_curve(brush, at, at + Vector2(0.8 * width, -0.7), at + Vector2(1.7 * width, 0.7), 0.9)
	elif look.lips == POUT:
		var lips := SideBrush.ellipse(at + Vector2(0.8 * width, 0.0) * (1.0 if at.x > 0.0 else 0.0), Vector2(0.95 * width, 1.1))
		brush.fill(lips, _MOUTH.lerp(_TONGUE, 0.3))
		brush.trim(lips + PackedVector2Array([lips[0]]), _INK, 0.8)
	elif look.lips == PRESSED:
		brush.trim(PackedVector2Array([at + Vector2(-1.2 * width, 0.0), at + Vector2(1.2 * width, -0.1)]), _INK, 1.0)
	else:
		_curve(brush, at + Vector2(-1.7 * width, -0.2), at + Vector2(0.0, 1.3), at + Vector2(1.7 * width, -0.3), 0.9)


static func _paint_open(brush: SideBrush, at: Vector2, size: Vector2, path: String) -> void:
	var mouth := Transform2D(0.0, size, 0.0, at) * SideOutline.read_shape(path)
	brush.fill(mouth, _MOUTH)
	brush.canvas.push_clip(mouth)
	brush.fill(SideBrush.ellipse(at + Vector2(0.0, 2.2 * size.y), Vector2(1.6 * size.x, 1.2)), _TONGUE)
	brush.canvas.pop_clip(1)
	brush.trim(mouth, _INK, 0.8)


# A stream from the lower lid down the cheek, with drops running in it.
static func _paint_running_tears(brush: SideBrush, s: SideSubject) -> void:
	var stream := SideOutline.read_shape("M7.4-7.5Q8.6-6.9 9.4-7.4Q8.7-6.6 8.5-5.4Q8.3-2.6 8.4 1L6.9 1Q7.1-2.8 7.4-5.2Q7.6-6.6 7.4-7.5Z")
	brush.canvas.push_clip(SideOutline.read_shape(SideChildHead.FACE))
	_paint_stream(brush, s, stream, 7.75)
	brush.canvas.pop_clip(1)


static func _paint_front_tears(brush: SideBrush, s: SideSubject, eye: Vector2, side: float) -> void:
	var x := eye.x + 0.6 * side
	var stream := PackedVector2Array([Vector2(x - 0.8, -6.6), Vector2(x + 0.8, -6.6), Vector2(x + 0.7, 1.0), Vector2(x - 0.7, 1.0)])
	brush.canvas.push_clip(SideOutline.read_shape(SideChildHead.FACE_FRONT))
	_paint_stream(brush, s, stream, x)
	brush.canvas.pop_clip(1)


static func _paint_stream(brush: SideBrush, s: SideSubject, stream: PackedVector2Array, x: float) -> void:
	var water: Array[PackedVector2Array] = [stream]
	var glints: Array[PackedVector2Array] = []
	for start: float in _TEARS:
		var way := fposmod(s.face.tear_phase + start, 1.0)
		if way < _LEAVES_CHIN:
			var y := -5.7 + 5.4 * pow(way / _LEAVES_CHIN, 1.5)
			var size := minf(1.0, 0.3 + way * 5.0)
			water.append(SideBrush.ellipse(Vector2(x, y), Vector2(1.2, 1.5) * size))
			glints.append(SideBrush.ellipse(Vector2(x - 0.35, y - 0.3), Vector2(0.35, 0.55) * size))
	for shape: PackedVector2Array in water:
		brush.trim(shape + PackedVector2Array([shape[0]]), _WATER_EDGE, 0.7)
	for shape: PackedVector2Array in water:
		brush.fill(shape, _WATER)
	for shape: PackedVector2Array in glints:
		brush.fill(shape, _WHITE)
