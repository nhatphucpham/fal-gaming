class_name SideChildHair
extends RefCounted
## The cut a child wears, and what hangs of it: hair on the neck and the
## ribbons of two buns.

## What a child wears for a cut that is not its own.
const _LIKE: Dictionary[SideLook.Hair, SideLook.Hair] = {
	SideLook.Hair.LONG: SideLook.Hair.BUNS, SideLook.Hair.BUN: SideLook.Hair.BUNS, SideLook.Hair.CROPPED: SideLook.Hair.TUFT, SideLook.Hair.TOPKNOT: SideLook.Hair.TUFT,
}


static func get_cut(hair: SideLook.Hair) -> SideLook.Hair:
	return _LIKE.get(hair, hair)


## A bun's ribbon; painted before or after the head by the outfit.
static func paint_ribbon(brush: SideBrush, s: SideSubject, strand: int) -> void:
	if get_cut(s.look.hair) != SideLook.Hair.BUNS:
		return
	var width := func(t: float) -> float: return 0.6 + 0.8 * t
	# Half turned, the bun it is tied to stands further ahead.
	var line := SideBrush.shifted(s.strands[strand], Vector2(3.2 * s.frame.face if s.is_quarter and strand == SideStrands.RIBBON_A else 0.0, 0.0))
	brush.draw(SideBrush.band(line, width, width).get_outline(), s.colors[SidePalette.RIBBON], SideChildDress.LINE)


## The hair that falls on the neck.
static func paint(brush: SideBrush, s: SideSubject) -> void:
	SideHeads.paint_hairdo_fall(brush, s)
	var cut := get_cut(s.look.hair)
	if cut != SideLook.Hair.BUNS and cut != SideLook.Hair.SHORT:
		return
	var strand := s.strands[SideStrands.HAIR]
	var hair := s.colors[SidePalette.HAIR]
	if cut == SideLook.Hair.BUNS:
		brush.draw(SideBrush.band(strand, func(t: float) -> float: return 2.8 * (1.0 - t * t) + 0.1, func(t: float) -> float: return 2.5 * (1.0 - t * t) + 0.1).get_outline(), hair, SideChildDress.LINE)
	elif s.is_side:
		var width := func(t: float) -> float: return 4.9 - 0.9 * t
		brush.draw(SideBrush.band(SideBrush.shifted(strand, Vector2(2.6 * s.frame.face, -0.8)), width, width).get_outline(), hair, SideChildDress.LINE)
	else:
		var middle := s.at[SideRig.NECK] - Vector2(0.0, 3.0)
		brush.draw(SideBrush.limb(middle - Vector2(5.6, 0.0), middle + Vector2(5.6, 0.0), 3.8, 3.8), hair, SideChildDress.LINE)
