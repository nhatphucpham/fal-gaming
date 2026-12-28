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
## crying out loud.
enum Kind { NONE, PAIN, ACHE, SHOCK, NUMB, GRIEF, WAIL }

const MOODS: Dictionary[StringName, Kind] = {&"mood.shock": Kind.SHOCK, &"mood.grief": Kind.GRIEF}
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
	out.lift = 0.0
	out.bend = -1.0
	var mouth := SideExpression.Mouth.REST
	match kind:
		Kind.PAIN:
			out.eye = SideExpression.Eye.SQUINT
			out.frown = 1.1
			mouth = SideExpression.Mouth.TEETH
		Kind.ACHE:
			out.openness = 0.6
			out.frown = -1.0
			mouth = SideExpression.Mouth.TEETH
		Kind.SHOCK:
			out.openness = 1.28
			out.iris = 0.7
			out.frown = -0.5
			out.lift = 1.3
			mouth = SideExpression.Mouth.ROUND
		Kind.NUMB:
			out.openness = 1.0
			out.iris = 0.7
			out.frown = -0.9
			out.lift = 0.3
			out.has_wet_eyes = true
		Kind.GRIEF:
			out.openness = 0.62
			out.frown = -1.2
			out.has_wet_eyes = true
			mouth = SideExpression.Mouth.TREMBLE
		Kind.WAIL:
			out.eye = SideExpression.Eye.SHUT
			out.frown = -1.2
			mouth = SideExpression.Mouth.WAIL
	out.mouth = SideExpression.Mouth.SPEAK if out.voice > 0.0 else mouth
	if WEEPING.has(kind):
		out.is_crying = true
