class_name SideFeeling
extends RefCounted
## Faces of pain, shock and grief, the same for every head. A clip asks for
## one with the pose field "feel", a script with a mood of MOODS; the clip's
## wins. The mouth still moves with a voice.
## [codeblock]
## SideFeeling.lay_over(expression, subject)
## [/codeblock]

## PAIN: a blow lands, teeth clenched. ACHE: it goes on hurting. SHOCK: eyes
## wide, pupils small. NUMB: staring at nothing. GRIEF: weeping. WAIL:
## crying out loud. DIZZY: the eyes swim upwards. PARCHED: heavy lids, dry
## mouth open. LIFELESS: out of one's senses, or dead.
enum Kind { NONE, PAIN, ACHE, SHOCK, NUMB, GRIEF, WAIL, DIZZY, PARCHED, LIFELESS }

const MOODS: Dictionary[StringName, Kind] = {&"mood.shock": Kind.SHOCK, &"mood.grief": Kind.GRIEF}
## What the mood below has no say in.
const _PLAIN: Dictionary[String, float] = {"openness": 1.0, "slant": 0.0, "squint": 0.0, "iris": 1.0, "lift": 0.0, "skew": 0.0, "crease": 0.0, "fold": 0.0, "bend": -1.0, "tilt": 0.0, "wide": 0.0, "gape": 1.0}
const WEEPING: Array[Kind] = [Kind.GRIEF, Kind.WAIL]


static func get_kind(s: SideSubject) -> Kind:
	var asked := int(s.v[SidePose.FEEL]) as Kind
	return asked if asked != Kind.NONE else MOODS.get(s.face.mood_id, Kind.NONE)


static func is_weeping(s: SideSubject) -> bool:
	return WEEPING.has(get_kind(s))


static func lay_over(out: SideExpression, s: SideSubject) -> void:
	var kind := get_kind(s)
	if kind == Kind.NONE:
		return
	out.eye = SideExpression.Eye.SHUT if s.face.is_blinking or s.v[SidePose.EYES] == 1.0 else SideExpression.Eye.OPEN
	out.voice = float(s.face.mouth) / SideFace.MOUTH_LEVELS
	out.is_winking = false
	for field: String in _PLAIN:
		out.set(field, _PLAIN[field])
	var mouth := SideExpression.Mouth.REST
	match kind:
		Kind.PAIN:
			out.eye = SideExpression.Eye.SQUINT
			out.frown = 2.0
			out.crease = 1.0
			out.fold = 1.0
			out.wide = 0.4
			mouth = SideExpression.Mouth.GRIT
		Kind.ACHE:
			out.openness = 0.56
			out.slant = -0.5
			out.squint = 0.6
			out.frown = -1.5
			out.crease = 0.8
			out.fold = 0.7
			out.wide = 0.2
			mouth = SideExpression.Mouth.GRIT
		Kind.SHOCK:
			out.openness = 1.34
			out.iris = 0.62
			out.frown = -0.9
			out.lift = 2.2
			out.gape = 1.3
			mouth = SideExpression.Mouth.ROUND
		Kind.NUMB:
			out.openness = 1.0
			out.iris = 0.7
			out.frown = -1.4
			out.lift = 0.5
			out.has_wet_eyes = true
		Kind.GRIEF:
			out.openness = 0.62
			out.slant = -1.0
			out.squint = 0.3
			out.frown = -2.1
			out.lift = 0.4
			out.crease = 0.6
			out.fold = 0.5
			out.wide = 0.3
			out.has_wet_eyes = true
			mouth = SideExpression.Mouth.TREMBLE
		Kind.WAIL:
			out.eye = SideExpression.Eye.SHUT
			out.frown = -2.0
			out.crease = 0.8
			out.fold = 1.0
			out.wide = 0.3
			out.gape = 1.25
			mouth = SideExpression.Mouth.WAIL
		Kind.DIZZY:
			out.openness = 0.5
			out.slant = -0.4
			out.iris = 0.9
			out.gaze = Vector2(0.2, -1.0)
			out.frown = -1.4
			out.lift = 1.0
			mouth = SideExpression.Mouth.WAVE
		Kind.PARCHED:
			out.openness = 0.5
			out.slant = -0.6
			out.squint = 0.3
			out.frown = -1.5
			out.crease = 0.4
			out.fold = 0.5
			out.gape = 0.7
			mouth = SideExpression.Mouth.ROUND
		Kind.LIFELESS:
			out.eye = SideExpression.Eye.SHUT
			out.frown = -0.3
			out.lift = 0.2
			out.bend = -0.3
	if s.face.is_speaking:
		mouth = SideExpression.Mouth.REST
	out.mouth = SideExpression.Mouth.SPEAK if out.voice > 0.0 else mouth
	if WEEPING.has(kind):
		out.is_crying = true
