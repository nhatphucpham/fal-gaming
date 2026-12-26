class_name SideGearPainter
extends RefCounted
## What a side-view figure carries: sword, scabbard, bow and arrow.

const _BOW_WOOD := Color("b4653f")
const _STRING := Color("fff6e2")
const _SHAFT := Color("ffe9c4")


## The sword near the scabbard's mouth lies at the far hip, behind the body.
static func is_at_hip(s: SideSubject) -> bool:
	return s.v[SidePose.PULL] > 0.0 or s.v[SidePose.GRIP] < -100.0


## Scabbard at the far hip, seen from the side.
static func paint_scabbard(brush: SideBrush, s: SideSubject) -> void:
	if s.is_bare:
		return
	var mouth := s.at[SideRig.MOUTH]
	var end := s.at[SideRig.SCABBARD_END]
	var gold := s.colors[SidePalette.GOLD]
	brush.draw(SideBrush.limb(mouth, end, 2.0, 1.5), s.colors[SidePalette.WOOD])
	brush.trim(PackedVector2Array([end, end.lerp(mouth, 0.1)]), gold, 2.4)
	brush.trim(PackedVector2Array([mouth, mouth.lerp(end, 0.08)]), gold, 3.0)
	if s.v[SidePose.SHEATHED] > 0.0:
		var hilt := s.at[SideRig.HILT]
		brush.add(SideBrush.limb(mouth, mouth.lerp(hilt, 2.0), 1.5, 1.5), s.colors[SidePalette.SASH])
		brush.add(SideBrush.limb(mouth.lerp(hilt, 0.02), mouth.lerp(hilt, 0.16), 2.9, 2.9), gold)
		brush.flush()
	elif is_at_hip(s):
		paint_sword(brush, s)


## From front and back: the hilt points at us from the front, and the
## scabbard's end from behind.
static func paint_scabbard_end(brush: SideBrush, s: SideSubject) -> void:
	if s.is_bare:
		return
	var mouth := s.at[SideRig.MOUTH]
	var end := s.at[SideRig.SCABBARD_END]
	var gold := s.colors[SidePalette.GOLD]
	brush.draw(SideBrush.limb(mouth, end, 1.9 if s.is_back else 2.1, 2.1 if s.is_back else 1.6), s.colors[SidePalette.WOOD])
	brush.trim(PackedVector2Array([end, end.lerp(mouth, 0.12)]), gold, 2.4)
	if s.is_back:
		brush.trim(SideBrush.across(mouth.lerp(end, 0.03), mouth, end, 1.5), gold, 1.6)


static func paint_front_hilt(brush: SideBrush, s: SideSubject) -> void:
	if s.is_bare or s.is_back:
		return
	var mouth := s.at[SideRig.MOUTH]
	var end := mouth.lerp(s.at[SideRig.HILT], 2.7)
	var turn := (end - mouth).angle()
	brush.draw(SideBrush.ellipse(mouth.lerp(end, 0.1), Vector2(1.6, 3.2), turn), s.colors[SidePalette.GOLD])
	brush.draw(SideBrush.limb(mouth.lerp(end, 0.25), end, 1.5, 1.6), s.colors[SidePalette.SASH])
	if not s.is_plain:
		brush.fill(SideBrush.ellipse(end, Vector2(1.0, 1.1), turn), s.colors[SidePalette.GOLD])


## The hilt in the near fist.
static func paint_hilt(brush: SideBrush, s: SideSubject) -> void:
	var hand := s.at[SideRig.HA]
	var along := (s.at[SideRig.TIP] - hand).normalized()
	brush.draw(SideBrush.limb(hand - along * (6.5 + 2.0 * s.v[SidePose.DUO]), hand + along * 3.0, 1.4, 1.4), s.colors[SidePalette.SASH])


static func paint_sword(brush: SideBrush, s: SideSubject) -> void:
	const SHORTEST: float = 7.0
	var hand := s.at[SideRig.HA]
	var length := maxf(hand.distance_to(s.at[SideRig.TIP]), 0.001)
	var place := Transform2D((s.at[SideRig.TIP] - hand).angle(), hand)
	if length > SHORTEST:
		# Half in the scabbard it has no point yet.
		var edge := length if s.v[SidePose.PULL] > 0.0 else length - 6.0
		brush.draw(place * PackedVector2Array([Vector2(4.0, -1.7), Vector2(edge, -1.5), Vector2(length, 0.0), Vector2(edge, 1.5), Vector2(4.0, 1.7)]), s.colors[SidePalette.STEEL])
		if not s.is_plain:
			brush.fill(place * PackedVector2Array([Vector2(4.0, 0.0), Vector2(length - 1.0, 0.0), Vector2(edge, 1.5), Vector2(4.0, 1.7)]), s.colors[SidePalette.STEEL_DARK])
	brush.draw(SideBrush.limb(place * Vector2(4.0, -3.4), place * Vector2(4.0, 3.4), 1.3, 1.3), s.colors[SidePalette.GOLD])


## The bow's limbs, behind the body.
static func paint_bow(brush: SideBrush, s: SideSubject) -> void:
	var grip := s.at[SideRig.HA_B]
	var face := s.frame.face
	var tips := _get_bow_tips(s)
	var path := _bezier(tips[0], tips[0] + Vector2(face * 9.0, 6.0), grip + Vector2(face * 3.0, -12.0), grip)
	path.append_array(_bezier(grip, grip + Vector2(face * 3.0, 12.0), tips[1] + Vector2(face * 9.0, -6.0), tips[1]))
	brush.line(path, SideBrush.INK, 5.4)
	brush.line(path, s.colors[SidePalette.WOOD] if s.is_plain else _BOW_WOOD, 2.7)


## String and arrow, before the chest.
static func paint_string(brush: SideBrush, s: SideSubject) -> void:
	const ARROW: float = 44.0
	var grip := s.at[SideRig.HA_B]
	var hand := s.at[SideRig.HA]
	var tips := _get_bow_tips(s)
	# The hand meets the string first, then the string bends.
	var nock := Vector2(tips[0].x, grip.y).lerp(hand, clampf(s.v[SidePose.DRAW] * 11.0 - 0.1, 0.0, 1.0))
	brush.line(PackedVector2Array([tips[0], nock, tips[1]]), _STRING, 0.8)
	if s.v[SidePose.BOW] >= 2.0:
		paint_arrow(brush, hand, hand + (grip - hand).normalized() * ARROW)


static func paint_arrow(brush: SideBrush, from: Vector2, to: Vector2) -> void:
	var place := Transform2D((to - from).angle(), Vector2.ZERO)
	var line := PackedVector2Array([from, to])
	brush.line(line, SideBrush.INK, 3.0)
	brush.line(line, _SHAFT, 1.3)
	var head := SideBrush.shifted(place * PackedVector2Array([Vector2(5.0, 0.0), Vector2(-1.0, -2.4), Vector2(-1.0, 2.4)]), to)
	brush.ink(head, 1.6)
	brush.fill(head, Color("eef4fb"))
	brush.fill(SideBrush.shifted(place * PackedVector2Array([Vector2.ZERO, Vector2(-3.0, -2.4), Vector2(4.0, -2.4), Vector2(7.0, 0.0), Vector2(4.0, 2.4), Vector2(-3.0, 2.4)]), from), Color("ff7a4d"))


static func _get_bow_tips(s: SideSubject) -> PackedVector2Array:
	var grip := s.at[SideRig.HA_B]
	var draw := s.v[SidePose.DRAW]
	var back := s.frame.face * (7.0 + draw * 5.0)
	var high := 31.0 - draw * 3.0
	return PackedVector2Array([grip + Vector2(-back, -high), grip + Vector2(-back, high)])


static func _bezier(a: Vector2, b: Vector2, c: Vector2, d: Vector2) -> PackedVector2Array:
	const STEPS: int = 8
	var out := PackedVector2Array()
	for index: int in STEPS + 1:
		out.append(a.bezier_interpolate(b, c, d, float(index) / STEPS))
	return out
