class_name SideCanePainter
extends RefCounted
## An old wooden cane, a little crooked with a rough knob, and a broom of
## bamboo twigs. Hands are the dress's to paint.

const _WOOD := Color("9b6238")
const _WOOD_LIGHT := Color("c98f55")
const _WOOD_DARK := Color("6d4029")
const _HANDLE := Color("c79a5a")
const _TWIGS := Color("d8b063")
const _TWIGS_DARK := Color("a47a3c")
const _BINDING := Color("a83f3a")
const _LINE: float = 2.6


static func paint(brush: SideBrush, s: SideSubject) -> void:
	var tip := s.at[SideRig.TIP]
	var knob := s.at[SideRig.BUTT]
	if tip.distance_to(knob) < 1.0:
		return
	if int(s.v[SidePose.HOLD]) == SideShaft.BROOM:
		_paint_broom(brush, tip, knob, s)
	else:
		_paint_cane(brush, tip, knob, s)


static func _paint_cane(brush: SideBrush, tip: Vector2, knob: Vector2, s: SideSubject) -> void:
	var along := knob - tip
	# Shares of its length from the tip; a unit aside is a unit.
	var place := Transform2D(along, along.normalized().orthogonal() * -s.frame.face, tip)
	var width := func(t: float) -> float: return 0.75 + t * 0.4
	var wood := s.colors[SidePalette.WOOD] if brush.is_plain else _WOOD
	brush.add(SideBrush.band(place * PackedVector2Array([Vector2.ZERO, Vector2(0.25, 0.5), Vector2(0.5, -0.3), Vector2(0.75, 0.4), Vector2(0.96, 0.0)]), width, width).get_outline(), wood)
	brush.add(SideBrush.blob(place * PackedVector2Array([Vector2(0.93, 1.4), Vector2(0.965, 2.1), Vector2(0.995, 1.7), Vector2(1.0, -0.5), Vector2(0.99, -2.7), Vector2(0.96, -3.0), Vector2(0.93, -1.4)])), wood)
	brush.flush(_LINE)
	brush.trim(place * PackedVector2Array([Vector2(0.3, 0.6), Vector2(0.5, 0.0), Vector2(0.7, 0.5)]), _WOOD_LIGHT, 0.7)
	brush.trim(place * PackedVector2Array([Vector2(0.985, 0.8), Vector2(0.985, -1.2)]), _WOOD_LIGHT, 0.7)
	for knot: float in [0.35, 0.62]:
		brush.trim(place * PackedVector2Array([Vector2(knot, 0.8), Vector2(knot + 0.01, -0.4)]), _WOOD_DARK, 0.7)


# The twigs drag along the ground they touch.
static func _paint_broom(brush: SideBrush, tip: Vector2, end: Vector2, s: SideSubject) -> void:
	const GROUND: float = 0.8
	var along := (end - tip).normalized()
	var place := Transform2D(along, along.orthogonal(), tip)
	var straw := func(aside: float) -> Vector2:
		var at := place * Vector2(-0.5, aside)
		return Vector2(at.x, minf(GROUND, at.y + 0.6)) if along.y < 0.0 else at
	brush.draw(SideBrush.limb(place * Vector2(8.0, 0.0), end, 0.95, 0.8), s.colors[SidePalette.WOOD] if brush.is_plain else _HANDLE, _LINE)
	brush.draw(SideBrush.blob(PackedVector2Array([place * Vector2(12.5, 1.4), place * Vector2(12.5, -1.4), place * Vector2(6.0, -3.0), straw.call(-5.0), straw.call(0.0), straw.call(5.0), place * Vector2(6.0, 3.0)])), s.colors[SidePalette.WOOD] if brush.is_plain else _TWIGS, _LINE)
	for row: float in [-3.0, -1.2, 0.8, 2.8]:
		brush.trim(PackedVector2Array([place * Vector2(10.0, row * 0.35), straw.call(row)]), _TWIGS_DARK, 0.6)
	brush.draw(SideBrush.limb(place * Vector2(10.4, -1.5), place * Vector2(10.4, 1.5), 0.8, 0.8), _BINDING, 2.0)
