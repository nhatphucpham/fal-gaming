class_name SideGrip
extends RefCounted
## A long hilt in one or two fists, drawn as a hand really holds it: the
## back of the hand runs on from the wrist, four fingers lie across the
## hilt from the knuckles, the thumb along it towards the guard.

const HILT: float = 17.1
const _FAR_ALONG: float = -7.4 ## Of the second fist, down the hilt.
const _DUO: float = 0.6
const _FINGERS: Array[Vector2] = [Vector2(2.5, 2.5), Vector2(0.95, 2.75), Vector2(-0.6, 2.55), Vector2(-2.05, 2.05)]


static func holds(s: SideSubject, side: int) -> bool:
	if s.is_bare or s.v[SidePose.SHEATHED] > 0.0:
		return false
	return side == SideRig.NEAR or s.v[SidePose.DUO] > _DUO


## Hand to guard: one hand holds the middle, two make room for each other.
static func _get_guard(s: SideSubject) -> float:
	return 7.8 - 3.2 * s.v[SidePose.DUO]


static func _get_place(s: SideSubject) -> Transform2D:
	var hand := s.at[SideRig.HA]
	return Transform2D((s.at[SideRig.TIP] - hand).angle(), hand)


static func paint_sword(brush: SideBrush, s: SideSubject) -> void:
	const FULL: float = 41.0
	var place := _get_place(s)
	var guard := _get_guard(s)
	var tip := maxf(s.at[SideRig.HA].distance_to(s.at[SideRig.TIP]), guard + 1.0)
	var thin := clampf((tip - guard) / FULL, 0.4, 1.0)
	brush.draw(place * PackedVector2Array([Vector2(guard, 1.5 * thin), Vector2(tip - 5.0, 1.3 * thin), Vector2(tip, 0.0), Vector2(tip - 5.0, -1.3 * thin), Vector2(guard, -1.5 * thin)]), s.colors[SidePalette.STEEL])
	if not s.is_plain:
		brush.fill(place * PackedVector2Array([Vector2(guard, 0.0), Vector2(tip - 1.0, 0.0), Vector2(tip - 5.0, 1.3 * thin), Vector2(guard, 1.5 * thin)]), s.colors[SidePalette.STEEL_DARK])
	paint_hilt(brush, s)


static func paint_hilt(brush: SideBrush, s: SideSubject) -> void:
	var place := _get_place(s)
	var guard := _get_guard(s)
	var gold := s.colors[SidePalette.GOLD]
	var pommel := guard - HILT
	var end := place * Vector2(pommel, 0.0)
	var back := -place.x
	brush.trim(ShapeCanvas.smooth(PackedVector2Array([end, end + back * 2.4 + Vector2(0.0, 3.0), end + back * 2.0 + Vector2(0.0, 8.5)]), 4), s.colors[SidePalette.RIBBON], 1.7)
	brush.draw(SideBrush.limb(end, place * Vector2(guard - 1.0, 0.0), 1.35, 1.35), s.colors[SidePalette.SASH_DARK])
	for share: float in [0.16, 0.4, 0.64, 0.88]:
		var x := lerpf(pommel, guard, share)
		brush.trim(place * PackedVector2Array([Vector2(x - 0.5, -1.2), Vector2(x + 0.5, 1.2)]), gold, 0.45)
	brush.draw(SideBrush.dot(end, 1.7), gold)
	brush.draw(SideBrush.limb(place * Vector2(guard, -3.1), place * Vector2(guard, 3.1), 0.9, 0.9), gold)


## Which way the fingers curl follows from the forearm.
static func paint_fist(brush: SideBrush, s: SideSubject, side: int) -> void:
	var place := _get_place(s)
	var wrist := s.joint(SideRig.WR, side)
	var forearm := (wrist - s.joint(SideRig.EL, side)).normalized()
	var along := forearm.dot(place.x)
	var across := place.x.cross(forearm)
	var mirror := -1.0 if s.frame.cosine < 0.0 else 1.0
	var curl := -mirror if across * mirror < -0.8 or (along < 0.0 and across * mirror < 0.0) else mirror
	place.y = place.x.orthogonal() * -curl
	var at := 0.0 if side == SideRig.NEAR else _FAR_ALONG
	var skin := s.colors[SidePalette.SKIN] if side == SideRig.NEAR else s.colors[SidePalette.SKIN].lerp(s.colors[SidePalette.SKIN_FAR], 0.7)
	brush.add(SideBrush.limb(place * Vector2(at + 0.6, -2.1), place * Vector2(at + 4.0, -1.75), 1.25, 1.05), skin)
	brush.add(SideBrush.limb(wrist, place * Vector2(at - 0.1, -0.7), 2.0, 2.75), skin)
	var ends := PackedVector2Array()
	for finger: Vector2 in _FINGERS:
		ends.append(Vector2(at + finger.x + 0.32 * along * finger.y, 0.1 + finger.y))
		brush.add(SideBrush.limb(place * Vector2(at + finger.x, 0.1), place * ends[-1], 1.15, 1.02), skin)
	brush.flush()
	for index: int in 3:
		var from := Vector2(at + (_FINGERS[index].x + _FINGERS[index + 1].x) / 2.0, 0.1)
		var to := (ends[index] + ends[index + 1]) / 2.0
		brush.trim(place * PackedVector2Array([from.lerp(to, 0.12 if side == SideRig.NEAR else -0.35), from.lerp(to, 1.25)]), SideBrush.INK, 0.42)
	brush.trim(place * PackedVector2Array([Vector2(at + 1.2, -1.35), Vector2(at + 3.3, -1.0)]), SideBrush.INK, 0.36)
