class_name SideRodPainter
extends RefCounted
## A torch, a short wand and a mage's staff, without their light (SideLight).
## Hands are the dress's to paint. Shapes are drawn along x from the end
## away from the light, as long as they are in the hand; pointed at us they
## look shorter.

const _WOOD := Color("96603c")
const _WOOD_LIGHT := Color("c58d5a")
const _WOOD_DARK := Color("6a4029")
const _CLOTH := Color("7d5a48")
const _CLOTH_LIGHT := Color("c9a27c")
const _IRON := Color("8d97a8")
const _HANDLE := Color("5b3550")
const _LENGTHS: Dictionary[int, float] = {SideShaft.TORCH: 37.0, SideShaft.WAND: 35.0, SideShaft.STAFF: 104.0}
const _LEAST_SHARE: float = 0.16
const _LINE: float = 2.8


static func paint(brush: SideBrush, s: SideSubject) -> void:
	var held := int(s.v[SidePose.HOLD])
	var head := SideShaft.get_head(s.v)
	var end := s.at[SideRig.TIP if head == SideRig.BUTT else SideRig.BUTT]
	var along := s.at[head] - end
	if along.length() < 1.0:
		return
	var way := along.normalized()
	var place := Transform2D(way * maxf(_LEAST_SHARE, along.length() / _LENGTHS[held]), way.orthogonal() * -s.frame.face, end)
	match held:
		SideShaft.TORCH:
			_paint_torch(brush, place, s)
		SideShaft.WAND:
			_paint_wand(brush, place, s)
		_:
			_paint_staff(brush, place, s)


# Its head is wound with cloth soaked in oil.
static func _paint_torch(brush: SideBrush, place: Transform2D, s: SideSubject) -> void:
	brush.draw(SideBrush.limb(place.origin, place * Vector2(29.0, 0.0), 1.35, 1.75), _get_wood(brush, s), _LINE)
	brush.trim(place * PackedVector2Array([Vector2(3.0, 0.6), Vector2(24.0, 0.8)]), _WOOD_DARK, 0.6)
	brush.draw(SideBrush.blob(place * PackedVector2Array([Vector2(25.6, -2.0), Vector2(29.0, -3.3), Vector2(34.0, -3.7), Vector2(37.4, -2.2), Vector2(37.4, 2.2), Vector2(34.0, 3.7), Vector2(29.0, 3.3), Vector2(25.6, 2.0)])), _CLOTH, _LINE)
	for turn: float in [28.6, 31.6, 34.6]:
		brush.trim(place * PackedVector2Array([Vector2(turn - 1.0, -3.0), Vector2(turn + 1.2, 3.0)]), _CLOTH_LIGHT, 0.8)
	brush.draw(SideBrush.limb(place * Vector2(26.0, -2.1), place * Vector2(26.0, 2.1), 0.8, 0.8), _IRON, _LINE)


static func _paint_wand(brush: SideBrush, place: Transform2D, s: SideSubject) -> void:
	var gold := s.colors[SidePalette.GOLD]
	brush.add(SideBrush.limb(place * Vector2(14.0, 0.0), place * Vector2(31.0, 0.0), 1.4, 0.95), _get_wood(brush, s))
	brush.add(SideBrush.limb(place * Vector2(0.6, 0.0), place * Vector2(14.5, 0.0), 1.7, 1.6), _HANDLE)
	brush.flush(_LINE)
	brush.trim(place * PackedVector2Array([Vector2(17.0, -0.4), Vector2(29.0, -0.2)]), _WOOD_LIGHT, 0.5)
	brush.add(SideBrush.limb(place * Vector2(14.6, -1.6), place * Vector2(14.6, 1.6), 0.8, 0.8), gold)
	brush.add(SideBrush.dot(place.origin, 1.9, 12), gold)
	brush.add(place * PackedVector2Array([Vector2(30.0, -1.4), Vector2(34.0, -2.6), Vector2(39.0, 0.0), Vector2(34.0, 2.6), Vector2(30.0, 1.4)]), SideLight.MAGIC)
	brush.flush(_LINE)
	if not brush.is_plain:
		brush.fill(place * PackedVector2Array([Vector2(31.0, -0.7), Vector2(34.0, -1.8), Vector2(37.6, 0.0), Vector2(34.0, -0.2)]), SideLight.MAGIC_PALE)


# Its wood curls round a light that floats at the top.
static func _paint_staff(brush: SideBrush, place: Transform2D, s: SideSubject) -> void:
	const TOP: float = 104.0
	const LIGHT: float = 3.5
	var gold := s.colors[SidePalette.GOLD]
	var wood := _get_wood(brush, s)
	brush.add(SideBrush.limb(place * Vector2(1.0, 0.0), place * Vector2(TOP - 10.0, 0.0), 1.3, 1.6), wood)
	brush.add(SideBrush.limb(place.origin, place * Vector2(4.0, 0.0), 1.6, 1.6), gold)
	brush.flush(_LINE)
	var curl := SideBrush.curve(place * PackedVector2Array([Vector2(TOP - 11.0, 0.0), Vector2(TOP - 7.5, -4.6), Vector2(TOP - 1.0, -6.4), Vector2(TOP + 5.0, -4.0), Vector2(TOP + 6.0, 1.0), Vector2(TOP + 3.4, 4.4)]))
	brush.trim(curl, SideBrush.INK, 5.4)
	brush.trim(curl, wood, 2.9)
	brush.trim(place * PackedVector2Array([Vector2(8.0, 0.7), Vector2(TOP - 14.0, 0.8)]), _WOOD_DARK, 0.6)
	brush.trim(place * PackedVector2Array([Vector2(TOP - 34.0, -0.6), Vector2(TOP - 16.0, -0.7)]), _WOOD_LIGHT, 0.6)
	brush.draw(SideBrush.limb(place * Vector2(TOP - 13.0, -1.4), place * Vector2(TOP - 13.0, 1.4), 0.9, 0.9), gold, _LINE)
	var light := place * Vector2(TOP, 0.0)
	brush.draw(SideBrush.dot(light, LIGHT), SideLight.MAGIC, _LINE)
	if not brush.is_plain:
		brush.fill(SideBrush.dot(light + Vector2(-1.0, -1.1), 1.3, 10), SideLight.MAGIC_PALE)


static func _get_wood(brush: SideBrush, s: SideSubject) -> Color:
	return s.colors[SidePalette.WOOD] if brush.is_plain else _WOOD
