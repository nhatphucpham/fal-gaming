class_name SideFineHand
extends RefCounted
## The open hand of a leading part: a palm, four fingers laid together and a
## thumb, hanging easily from the wrist.
## [codeblock]
## SideFineHand.paint(brush, subject, SideRig.NEAR, skin)
## [/codeblock]

## Along the hand from the wrist, across it towards the thumb.
const _OUTLINE: Array[Vector2] = [
	Vector2(-0.6, -1.3), Vector2(1.2, -1.5), Vector2(3.0, -1.85), Vector2(5.0, -1.75), Vector2(6.7, -1.35), Vector2(7.5, -0.8), Vector2(8.1, -0.1),
	Vector2(8.0, 0.7), Vector2(7.0, 1.25), Vector2(5.4, 1.5), Vector2(4.3, 1.65),
]
const _THUMB: Array[Vector2] = [Vector2(0.4, 0.4), Vector2(2.0, 1.35), Vector2(3.8, 1.75), Vector2(5.6, 1.55)]
const _FINGERS: Array[Array] = [[Vector2(4.9, 0.75), Vector2(6.6, 0.65), Vector2(7.7, 0.4)], [Vector2(4.8, -0.15), Vector2(6.6, -0.2), Vector2(7.8, -0.3)], [Vector2(4.6, -1.0), Vector2(5.9, -1.0), Vector2(7.0, -0.95)]]


static func paint(brush: SideBrush, s: SideSubject, side: int, skin: Color) -> void:
	var place := _get_place(s, side)
	var palm := _OUTLINE.duplicate()
	palm.append_array([Vector2(1.6, 1.55), Vector2(-0.6, 1.2)])
	var outline := SideBrush.blob(place * PackedVector2Array(palm))
	var thumb := SideBrush.band(place * PackedVector2Array(_THUMB), _thumb_width, _thumb_width).get_outline()
	var hand := SideBrush.join([outline, thumb])[0]
	brush.draw(hand, skin)
	if s.is_plain:
		return
	brush.shade_edge(hand, Color(s.colors[SidePalette.SKIN_DARK], 0.55), Vector2(0.75, -0.45))
	for finger: Array in _FINGERS:
		brush.trim(SideBrush.curve(place * PackedVector2Array(finger)), s.colors[SidePalette.SKIN_DARK].darkened(0.2), 0.45)


## Closed: four knuckles in a row and the thumb laid over them.
static func paint_closed(brush: SideBrush, s: SideSubject, side: int, skin: Color) -> void:
	var place := _get_place(s, side)
	var fist := SideBrush.blob(place * PackedVector2Array([Vector2(-0.6, -1.4), Vector2(1.4, -1.9), Vector2(3.4, -2.3), Vector2(4.8, -2.1), Vector2(5.4, -1.2), Vector2(5.5, 0.2), Vector2(5.1, 1.5), Vector2(3.8, 2.1), Vector2(1.8, 1.9), Vector2(-0.6, 1.3)]))
	brush.draw(fist, skin)
	if s.is_plain:
		return
	var line := s.colors[SidePalette.SKIN_DARK].darkened(0.2)
	brush.shade_edge(fist, Color(s.colors[SidePalette.SKIN_DARK], 0.55), Vector2(0.75, -0.45))
	for across: float in [-1.15, -0.2, 0.75]:
		brush.trim(SideBrush.curve(place * PackedVector2Array([Vector2(5.4, across), Vector2(4.3, across + 0.1), Vector2(3.4, across + 0.25)])), line, 0.45)
	brush.trim(SideBrush.curve(place * PackedVector2Array([Vector2(1.0, 1.1), Vector2(2.6, 1.2), Vector2(3.6, 0.5), Vector2(3.5, -0.4)])), line, 0.55)


# The thumb is ahead, or on the body's side when we see it from front or back.
static func _get_place(s: SideSubject, side: int) -> Transform2D:
	var wrist := s.joint(SideRig.WR, side)
	var along := (s.joint(SideRig.HA, side) - wrist).normalized()
	var curl := (s.joint(SideRig.FI, side) - s.joint(SideRig.HA, side)).normalized()
	along = along.lerp(curl, 0.4).normalized()
	var ahead := Vector2(s.frame.face, 0.0)
	if s.is_full:
		ahead.x = signf(s.at[SideRig.NECK].x - s.joint(SideRig.SH, side).x)
	var across := along.orthogonal()
	if absf(along.y) > 0.35 and across.dot(ahead) < 0.0 or absf(along.y) <= 0.35 and across.y > 0.0:
		across = -across
	var size := s.frame.body.hand_scale * (0.88 if s.frame.body.head == SideBody.Head.WOMAN else 1.0)
	# Hanging arms show us the edge of the hand, from front and back.
	var edge := lerpf(1.0, 0.82, absf(s.frame.sine))
	return Transform2D(along * size, across * size * edge, wrist)


static func _thumb_width(t: float) -> float:
	return 1.05 - 0.3 * t
