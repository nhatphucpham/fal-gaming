class_name SideScholarHair
extends RefCounted
## What hangs from a slender man's head: hair half up or in a high tail,
## and the ribbons of a cap, a tail or a headband.

## The tail of hair is tied this much above the cap's knot.
const _TAIL_ABOVE: float = 4.4


## Hair that hangs, with the ribbon behind it.
static func paint(brush: SideBrush, s: SideSubject) -> void:
	paint_ribbon(brush, s, SideStrands.RIBBON_B)
	var chain := s.strands[SideStrands.HAIR]
	if chain.is_empty():
		return
	var is_tail := s.look.has_high_tail()
	var wide := 3.4 + 3.6 * absf(s.frame.sine)
	var half := func(t: float) -> float: return wide * (1.0 - 0.75 * pow(t, 1.6)) * minf(1.0, 0.4 + t * 5.0) + 0.5
	if is_tail:
		chain = SideBrush.shifted(chain, _get_tail_shift(s))
		wide = 2.0
		half = func(t: float) -> float: return (1.5 + 2.6 * sin(PI * minf(1.0, t * 0.8 + 0.12))) * (1.0 - 0.86 * t * t * t)
	var band := SideBrush.band(chain, half, half)
	brush.draw(band.get_outline(), s.colors[SidePalette.HAIR])
	if s.is_back and not is_tail:
		_melt_root(brush, s)
	for off: float in [-0.5, 0.45]:
		var line := band.spine.slice(3, -4)
		for index: int in line.size():
			line[index].x += off * wide * (1.0 - float(index) / line.size() / 1.4)
		brush.trim(line, s.colors[SidePalette.HAIR_LIGHT], 0.7)


static func paint_ribbon(brush: SideBrush, s: SideSubject, kind: int) -> void:
	var chain := s.strands[kind]
	if chain.is_empty():
		return
	var start := 1.1
	if s.look.hat == SideLook.Hat.NONE and s.look.hair == SideLook.Hair.PONYTAIL:
		chain = SideBrush.shifted(chain.slice(0, 5), _get_tail_shift(s))
		start = 0.8
	var half := func(t: float) -> float: return start + t * 0.65
	brush.draw(SideBrush.band(chain, half, half).get_outline(), s.colors[SidePalette.RIBBON])


static func _get_tail_shift(s: SideSubject) -> Vector2:
	return (s.at[SideRig.CROWN] - s.at[SideRig.NECK]).normalized() * _TAIL_ABOVE


# Hair falls out of the hair above it: no line between the two.
static func _melt_root(brush: SideBrush, s: SideSubject) -> void:
	const UNDER_HAT := Rect2(-30.0, -14.5, 60.0, 40.0)
	var head := SideHeads.make(brush, s)
	if head.cut.is_bald:
		return
	var has_hat := not SideHat.is_bare_topped(s.look.hat)
	if has_hat:
		brush.canvas.push_clip(head.get_place() * PackedVector2Array([UNDER_HAT.position, Vector2(UNDER_HAT.end.x, UNDER_HAT.position.y), UNDER_HAT.end, Vector2(UNDER_HAT.position.x, UNDER_HAT.end.y)]))
	for part: PackedVector2Array in head.cut.back:
		brush.fill(head.get_place() * part, s.colors[SidePalette.HAIR])
	if has_hat:
		brush.canvas.pop_clip(1)
