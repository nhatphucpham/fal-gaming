class_name SideChildFace
extends RefCounted
## What a child's face shows, for SideFeatures to draw, and its tears. A
## clip may make a face of its own (the fields EYES, LIPS and BROW of a
## pose); otherwise the mood of the script shows, and the mouth moves with
## the voice.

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
const _EYES: Array[SideExpression.Eye] = [SideExpression.Eye.OPEN, SideExpression.Eye.SHUT, SideExpression.Eye.HAPPY, SideExpression.Eye.SQUINT, SideExpression.Eye.SPIRAL]
const _LIPS: Array[SideExpression.Mouth] = [
	SideExpression.Mouth.REST, SideExpression.Mouth.LAUGH, SideExpression.Mouth.TREMBLE, SideExpression.Mouth.ROUND, SideExpression.Mouth.WAIL, SideExpression.Mouth.REST,
]
const _WATER := Color("c4ecff")
const _WATER_EDGE := Color("69b7e3")
## When a tear leaves the chin, of its way from the eye to the ground.
const _LEAVES_CHIN: float = 0.56
const _TEARS: Array[float] = [0.0, 0.5]


static func read(s: SideSubject) -> SideExpression:
	var out := SideExpression.new(s)
	var v := s.v
	var mood: Vector2 = _MOODS.get(s.face.mood_id, Vector2.ZERO)
	var lips := v[SidePose.LIPS] if v[SidePose.LIPS] > 0.0 else mood.x
	var brow := v[SidePose.BROW] if v[SidePose.BROW] > 0.0 else mood.y
	if is_weeping(s):
		lips = CRY
		brow = SAD
	out.openness = 1.0
	out.lift = 0.0
	out.frown = 1.0 if brow == CROSS else (-1.0 if brow == SAD else 0.0)
	if out.mouth != SideExpression.Mouth.SPEAK or lips in [LAUGH, CRY]:
		out.mouth = _LIPS[int(lips)]
	out.bend = 0.0 if lips == PRESSED else 1.0
	if v[SidePose.EYES] > 0.0:
		out.eye = _EYES[int(v[SidePose.EYES])]
	elif v[SidePose.MOOD] >= SideExpression.SHOUTING:
		out.eye = SideExpression.Eye.SQUINT
	out.gaze = Vector2(v[SidePose.LOOK_X] + 0.4 * v[SidePose.GAZE], v[SidePose.LOOK_Y] + 0.3 * v[SidePose.NOD])
	out.has_wet_eyes = v[SidePose.TEAR] > 0.0
	# From the side they run in a stream of their own.
	out.is_crying = is_weeping(s) and not s.is_side
	return out


static func is_weeping(s: SideSubject) -> bool:
	return s.face.is_crying or s.v[SidePose.LIPS] == CRY or SideFeeling.is_weeping(s)


## Drops that have left the chin, in the figure's space: they fall straight
## down whatever the head does.
static func paint_falling_tears(brush: SideBrush, s: SideSubject) -> void:
	const FALL: float = 17.0
	if s.is_plain or not s.is_side or not is_weeping(s):
		return
	var chin := (Vector2(7.7, 0.2) * SideChild.HEAD_SIZE + Vector2(0.0, 1.0 - SideChild.NECK_UP)).rotated(s.frame.head_turn)
	var from := s.at[SideRig.NECK] + chin * Vector2(s.frame.face, 1.0)
	for start: float in _TEARS:
		var way := (fposmod(s.face.tear_phase + start, 1.0) - _LEAVES_CHIN) / (1.0 - _LEAVES_CHIN)
		if way < 0.0:
			continue
		var alpha := minf(1.0, (1.0 - way) * 4.0)
		var drop := SideBrush.shifted(SideOutline.read_shape("M0-2Q1.7 .3 0 1.4Q-1.7 .3 0-2Z"), from + Vector2(0.0, 1.0 + FALL * way * way))
		brush.trim(drop, Color(SidePalette.INK, alpha), 1.1)
		brush.fill(drop, Color(_WATER, alpha))


## Seen from the side: a stream from the lower lid down the cheek, with
## drops running in it. In the head's space.
static func paint_running_tears(brush: SideBrush, s: SideSubject) -> void:
	const X: float = 7.15
	var water: Array[PackedVector2Array] = [SideOutline.read_shape("M6.8-8.4Q8-7.8 8.8-8.3Q8.1-7.5 7.9-6.3Q7.7-3.5 7.8 .1L6.3 .1Q6.5-3.7 6.8-6.1Q7-7.5 6.8-8.4Z")]
	var glints: Array[PackedVector2Array] = []
	for start: float in _TEARS:
		var way := fposmod(s.face.tear_phase + start, 1.0)
		if way < _LEAVES_CHIN:
			var y := -6.6 + 5.4 * pow(way / _LEAVES_CHIN, 1.5)
			var size := minf(1.0, 0.3 + way * 5.0)
			water.append(SideBrush.ellipse(Vector2(X, y), Vector2(1.2, 1.5) * size))
			glints.append(SideBrush.ellipse(Vector2(X - 0.35, y - 0.3), Vector2(0.35, 0.55) * size))
	for shape: PackedVector2Array in water:
		brush.line(shape, _WATER_EDGE, 0.7, true)
	for shape: PackedVector2Array in water:
		brush.fill(shape, _WATER)
	for shape: PackedVector2Array in glints:
		brush.fill(shape, SidePalette.EYE_WHITE)
