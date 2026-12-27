class_name SideElderBeard
extends RefCounted
## An old man's long white beard: it grows along the jaw, hangs from the
## chin as a strand that thins to a point, and the moustache lies over it.

const _JAW: Array[Vector2] = [
	Vector2(-0.6, -8.4), Vector2(0.2, -3.4), Vector2(4.0, 0.4), Vector2(9.4, 0.4), Vector2(12.0, -2.0), Vector2(10.8, -3.0), Vector2(8.0, -2.9), Vector2(4.0, -4.4), Vector2(1.6, -7.4),
]
const _JAW_FRONT: Array[Vector2] = [
	Vector2(-8.8, -8.4), Vector2(-8.0, -3.6), Vector2(-4.6, 0.6), Vector2(0.0, 1.6), Vector2(4.6, 0.6), Vector2(8.0, -3.6), Vector2(8.8, -8.4),
	Vector2(6.6, -5.0), Vector2(3.6, -2.6), Vector2(0.0, -2.0), Vector2(-3.6, -2.6), Vector2(-6.6, -5.0),
]
const _MOUSTACHE := "M12.2-6.9Q9.6-7.2 7.6-5.2Q5.4-3.4 5.6 .4Q7.4 1 8.6-1.6Q10-4.6 12.6-5.2Z"
const _MOUSTACHE_FRONT := "M0-6.9Q-3-7.4-5-4.6Q-6.4-2.4-6 1.6Q-4 1-3-1.4Q-2-3.8 0-4.6Q2-3.8 3-1.4Q4 1 6 1.6Q6.4-2.4 5-4.6Q3-7.4 0-6.9Z"


## `head`: from the head's space to the figure's.
static func paint(brush: SideBrush, s: SideSubject, head: Transform2D) -> void:
	var wide := 5.6 if s.is_front else 4.1
	var chain := s.strands[SideStrands.BEARD].duplicate()
	if s.is_front:
		chain = SideBrush.shifted(chain, Vector2(s.at[SideRig.NECK].x - chain[0].x, 0.0))
		chain[0].y -= 1.0
	var half := func(t: float) -> float: return wide * (1.0 - pow(t, 1.6)) + 0.15
	var band := SideBrush.band(chain, half, half)
	var fall := band.get_outline()
	var jaw := SideBrush.blob(head * PackedVector2Array(_JAW_FRONT if s.is_front else _JAW))
	brush.add(fall, s.colors[SidePalette.HAIR])
	brush.shade_area(_get_shade(band, wide), Color(s.colors[SidePalette.HAIR_LIGHT], 0.75))
	brush.add(jaw, s.colors[SidePalette.HAIR])
	brush.flush()
	for off: float in [0.15, 0.55]:
		var line := band.spine.slice(3, floori(band.spine.size() * 0.75))
		for index: int in line.size():
			line[index].x += off * wide * (1.0 - float(index) / line.size())
		brush.trim(line, s.colors[SidePalette.HAIR_LIGHT], 0.7)


## In the head's own space, with the mouth under it.
static func paint_moustache(brush: SideBrush, s: SideSubject) -> void:
	if not s.is_plain and (s.is_front or SideElderFace.get_lips(s) in [SideElderFace.Lips.LAUGH, SideElderFace.Lips.OPEN, SideElderFace.Lips.PURSED]):
		SideElderFace.paint_mouth(brush, s, 0.0 if s.is_front else 9.6, 1.0 if s.is_front else 0.8)
	brush.draw(SideOutline.read_shape(_MOUSTACHE_FRONT if s.is_front else _MOUSTACHE), s.colors[SidePalette.HAIR], 1.7)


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
