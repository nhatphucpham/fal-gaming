class_name SideElderBeard
extends RefCounted
## An old man's long white beard: it grows along the jaw, hangs from the
## chin as a strand that thins to a point, and the moustache lies over it.

## Along the jaw, in the head's space.
const _JAWS: Dictionary[SideHead.View, Array] = {
	SideHead.View.SIDE: [
		Vector2(-1.3, -9.4), Vector2(-1.5, -5.2), Vector2(2.4, -1.4), Vector2(8.2, 0.2), Vector2(9.8, -2.2), Vector2(9.2, -3.4), Vector2(7.2, -3.4), Vector2(4.0, -4.8), Vector2(1.0, -8.0)],
	SideHead.View.QUARTER: [
		Vector2(-4.6, -9.0), Vector2(-4.8, -5.4), Vector2(-1.2, -1.4), Vector2(4.0, 0.4), Vector2(7.4, -0.6), Vector2(8.9, -5.4), Vector2(7.6, -3.8), Vector2(4.8, -3.6), Vector2(1.0, -4.4), Vector2(-2.6, -7.2)],
	SideHead.View.FRONT: [
		Vector2(-8.6, -9.6), Vector2(-7.8, -5.0), Vector2(-4.8, -1.0), Vector2(0.0, 0.4), Vector2(4.8, -1.0), Vector2(7.8, -5.0), Vector2(8.6, -9.6),
		Vector2(6.4, -6.0), Vector2(3.6, -3.8), Vector2(0.0, -3.4), Vector2(-3.6, -3.8), Vector2(-6.4, -6.0)],
}
const _MOUSTACHES: Dictionary[SideHead.View, String] = {
	SideHead.View.SIDE: "M10.6-7.2Q8.4-7.6 6.6-5.8Q4.6-3.8 4.6-.4Q6.4 0 7.6-2.4Q8.8-5 10.8-5.7Z",
	SideHead.View.QUARTER: "M6.2-7.2Q3.4-7.8 1.8-5.2Q.6-3 .8 .4Q2.6 0 3.6-2.4Q4.6-4.6 6.4-5.2Q7.6-4.4 8-2.4Q8.4-.6 9.4-.2Q9.7-3 9-5Q8-7.6 6.2-7.2Z",
	SideHead.View.FRONT: "M0-7.2Q-2.8-7.7-4.6-5.2Q-6-3-5.6 .6Q-3.8 0-2.9-2.2Q-1.9-4.4 0-5.2Q1.9-4.4 2.9-2.2Q3.8 0 5.6 .6Q6-3 4.6-5.2Q2.8-7.7 0-7.2Z",
}
## How far behind the chin's point it hangs.
const _BEHIND: Dictionary[SideHead.View, float] = {SideHead.View.SIDE: 1.6, SideHead.View.QUARTER: 3.0, SideHead.View.FRONT: 0.0}


## In the figure's space.
static func paint(brush: SideBrush, s: SideSubject, head: SideHead) -> void:
	var is_front := head.view == SideHead.View.FRONT
	var wide := 4.9 if is_front else 4.0
	var chain := SideBrush.shifted(s.strands[SideStrands.BEARD], Vector2(-_BEHIND[head.view] * s.frame.face, -0.6))
	if is_front:
		chain = SideBrush.shifted(chain, Vector2(s.at[SideRig.NECK].x - chain[0].x, 0.0))
		chain[0].y -= 1.0
	var half := func(t: float) -> float: return wide * (1.0 - pow(t, 1.6)) + 0.15
	var band := SideBrush.band(chain, half, half)
	brush.add(band.get_outline(), s.colors[SidePalette.HAIR])
	brush.shade_area(_get_shade(band, wide), Color(s.colors[SidePalette.HAIR_LIGHT], 0.75))
	brush.add(SideBrush.blob(head.get_place() * PackedVector2Array(_JAWS[head.view])), s.colors[SidePalette.HAIR])
	brush.flush()
	for off: float in [0.15, 0.55]:
		var line := band.spine.slice(3, floori(band.spine.size() * 0.75))
		for index: int in line.size():
			line[index].x += off * wide * (1.0 - float(index) / line.size())
		brush.trim(line, s.colors[SidePalette.HAIR_LIGHT], 0.7)


static func get_moustache(view: SideHead.View) -> PackedVector2Array:
	return SideOutline.read_shape(_MOUSTACHES[view])


# The left of it, away from the light.
static func _get_shade(band: SideBrush.Band, wide: float) -> PackedVector2Array:
	var inner := PackedVector2Array()
	var outer := PackedVector2Array()
	for index: int in band.spine.size():
		var share := 1.0 - float(index) / band.spine.size()
		inner.append(band.spine[index] - Vector2(wide * 0.35 * share, 0.0))
		outer.append(band.spine[index] - Vector2(wide * 2.0, 0.0))
	outer.reverse()
	return inner + outer
