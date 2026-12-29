class_name SideSpearPainter
extends RefCounted
## A spear: wooden shaft, iron butt, steel blade and a red tassel that hangs
## and trails. Hands are the dress's to paint, before and after it.

const _LIGHT := Color("a9b8ca")
const _GROOVE := Color("6d4230")
const _SHAFT := Color("9a6440")
const _CAP := Color("8d97a8")
const _TWO_HANDS: float = 0.5


static func has_far_hand(s: SideSubject) -> bool:
	return s.has_spear and s.v[SidePose.TWO] > _TWO_HANDS


## The spear, and over it the far hand when that holds it too.
static func paint_with_far_hand(brush: SideBrush, s: SideSubject, paint_hand: Callable) -> void:
	paint(brush, s)
	if has_far_hand(s) and not SideGrip.holds(s, s.far):
		paint_hand.call()


## Whatever shaft it is: canes and brooms are SideCanePainter's, what has
## a light SideRodPainter's.
static func paint(brush: SideBrush, s: SideSubject) -> void:
	if s.has_light:
		SideRodPainter.paint(brush, s)
		return
	if int(s.v[SidePose.HOLD]) > SideShaft.SPEAR:
		SideCanePainter.paint(brush, s)
		return
	paint_at(brush, s.at[SideRig.BUTT], s.at[SideRig.TIP], s.colors)


static func paint_at(brush: SideBrush, butt: Vector2, tip: Vector2, colors: PackedColorArray, sway: float = 0.0) -> void:
	# Pointing at us its head is seen as shortened as the shaft.
	const WHOLE: float = 75.0
	var length := maxf(butt.distance_to(tip), 24.0)
	var seen := minf(1.0, length / WHOLE)
	var turn := (tip - butt).angle()
	var place := Transform2D(turn, butt)
	brush.add(SideBrush.limb(place * Vector2(1.0, 0.0), place * Vector2(length - 17.0 * seen, 0.0), 1.35, 1.25), colors[SidePalette.WOOD] if brush.is_plain else _SHAFT)
	brush.add(place * PackedVector2Array([Vector2(-2.4, 0.0), Vector2(0.0, -1.8), Vector2(5.0, -1.7), Vector2(5.0, 1.7), Vector2(0.0, 1.8)]), colors[SidePalette.WOOD] if brush.is_plain else _CAP)
	brush.add(_get_tassel(place * Vector2(length - 21.5 * seen, 0.0), sway), colors[SidePalette.RIBBON])
	brush.add(place * PackedVector2Array([Vector2(length - 18.0 * seen, -1.5), Vector2(length - 14.5 * seen, -3.5), Vector2(length - 9.0 * seen, -2.7), Vector2(length, 0.0), Vector2(length - 9.0 * seen, 2.7), Vector2(length - 14.5 * seen, 3.5), Vector2(length - 18.0 * seen, 1.5)]), colors[SidePalette.STEEL])
	brush.add(place * PackedVector2Array([Vector2(length - 21.0 * seen, -1.9), Vector2(length - 17.4 * seen, -1.7), Vector2(length - 17.4 * seen, 1.7), Vector2(length - 21.0 * seen, 1.9)]), colors[SidePalette.GOLD])
	brush.flush()
	if brush.is_plain:
		return
	var low := 1.0 if cos(turn) >= 0.0 else -1.0
	brush.fill(place * PackedVector2Array([Vector2(length - 18.0 * seen, 0.0), Vector2(length, 0.0), Vector2(length - 9.0 * seen, 2.7 * low), Vector2(length - 14.5 * seen, 3.5 * low), Vector2(length - 18.0 * seen, 1.5 * low)]), _LIGHT)
	brush.trim(place * PackedVector2Array([Vector2(6.0, 0.7 * low), Vector2(length - 22.0 * seen, 0.7 * low)]), _GROOVE, 0.9)


# Hangs straight down, leaning back by `sway` radians.
static func _get_tassel(from: Vector2, sway: float) -> PackedVector2Array:
	var down := Vector2.DOWN.rotated(sway)
	var width := func(t: float) -> float: return 1.1 + t * 1.5
	return SideBrush.band(PackedVector2Array([from, from + down * 4.5, from + down * 10.5]), width, width).get_outline()
