class_name SideElderFace
extends RefCounted
## What an old face shows, for SideFeatures to draw. A clip asks for LIPS,
## BROW and EYES; a voice moves the mouth over that, and the mood adds to
## it.

enum Lips { CALM, LAUGH, SAD, PURSED, OPEN, PRESSED }
enum Brow { CALM, SAD, FROWN, RAISED }

const _SQUINT: float = 0.6
const _EYES: Array[SideExpression.Eye] = [SideExpression.Eye.OPEN, SideExpression.Eye.SHUT, SideExpression.Eye.HAPPY, SideExpression.Eye.STRAIN]
const _LIPS: Dictionary[Lips, SideExpression.Mouth] = {
	Lips.LAUGH: SideExpression.Mouth.LAUGH, Lips.PURSED: SideExpression.Mouth.ROUND, Lips.OPEN: SideExpression.Mouth.SPEAK,
}


static func is_man(s: SideSubject) -> bool:
	return s.frame.body.head == SideBody.Head.OLD_MAN


static func read(s: SideSubject) -> SideExpression:
	const HALF_OPEN: float = 0.6
	# Old lids no longer open as wide.
	const WIDEST: float = 1.2
	var out := SideExpression.new(s)
	var v := s.v
	if out.mouth != SideExpression.Mouth.SPEAK:
		var lips := int(v[SidePose.LIPS]) as Lips
		if lips != Lips.CALM:
			out.mouth = _LIPS.get(lips, SideExpression.Mouth.REST)
		if lips == Lips.SAD:
			out.bend = -1.0
		elif lips == Lips.PRESSED:
			out.bend = 0.0
		elif lips == Lips.OPEN:
			out.voice = HALF_OPEN
	match int(v[SidePose.BROW]) as Brow:
		Brow.SAD:
			out.frown = -1.0
		Brow.FROWN:
			out.frown = 1.0
		Brow.RAISED:
			out.lift += 1.0
	if v[SidePose.EYES] > 0.0:
		out.eye = _EYES[int(v[SidePose.EYES])]
	elif v[SidePose.EYES] < 0.0:
		out.openness = _SQUINT
	out.openness = minf(out.openness, WIDEST)
	out.blush = maxf(out.blush, v[SidePose.PUFF])
	return out
