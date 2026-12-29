class_name SideGrip
extends RefCounted
## A sword's hilt in one or two fists, or what carries a light (SideShaft.
## has_light), drawn as a hand really holds it: the
## back of the hand runs on from the wrist, four fingers lie across the
## hilt from the knuckles, the thumb along it towards the guard.

const _FAR_ALONG: float = -7.4 ## Of the second fist, down the hilt.
## From here on the far hand holds on as well.
const TWO_HANDS: float = 0.6
const _PALM: float = 3.0 ## Half of what one fist covers.
const _FINGERS: Array[Vector2] = [Vector2(2.5, 2.5), Vector2(0.95, 2.75), Vector2(-0.6, 2.55), Vector2(-2.05, 2.05)]


static func holds(s: SideSubject, side: int) -> bool:
	const REACH: float = 5.5
	if s.has_light:
		return s.v[SidePose.LOOSE] <= 0.0 and (side == SideRig.NEAR or s.v[SidePose.TWO] > TWO_HANDS)
	if s.is_bare or s.v[SidePose.SHEATHED] > 0.0:
		return false
	if side == SideRig.NEAR:
		return true
	# On its way to the hilt it is still a hand of its own.
	return s.v[SidePose.DUO] > TWO_HANDS and s.at[SideRig.HA_B].distance_to(_get_place(s) * Vector2(_FAR_ALONG, 0.0)) < REACH


## The near hand lies on the hilt of a sword that is put away.
static func rests(s: SideSubject) -> bool:
	const REACH: float = 4.0
	return not s.is_bare and s.v[SidePose.SHEATHED] > 0.0 and s.at[SideRig.HA].distance_to(s.at[SideRig.HILT]) < REACH


static func _get_guard(s: SideSubject) -> float:
	return lerpf(s.frame.body.guard_at.x, s.frame.body.guard_at.y, s.v[SidePose.DUO])


## How much of the near hand's fingers is seen, 0..1: from the side we look
## at the back of the hand and only their ends show, from the front at all
## of them, from behind at none. The far hand shows us its fingers.
static func get_shown(s: SideSubject, side: int) -> float:
	return clampf(0.3 + 0.7 * s.frame.sine, 0.0, 1.0) if side == s.near else 1.0


# The palm, with x along the blade.
static func _get_place(s: SideSubject) -> Transform2D:
	var hand := s.at[SideRig.HA]
	if s.has_light:
		return Transform2D((s.at[SideShaft.get_head(s.v)] - hand).angle(), hand)
	var ahead := s.at[SideRig.MOUTH] if s.v[SidePose.SHEATHED] > 0.0 else s.at[SideRig.TIP]
	return Transform2D((ahead - hand).angle(), hand)


static func paint_sword(brush: SideBrush, s: SideSubject) -> void:
	paint_blade(brush, s)
	paint_hilt(brush, s)


static func paint_blade(brush: SideBrush, s: SideSubject) -> void:
	const FULL: float = 41.0
	var place := _get_place(s)
	var guard := _get_guard(s)
	var tip := maxf(s.at[SideRig.HA].distance_to(s.at[SideRig.TIP]), guard + 1.0)
	var thin := clampf((tip - guard) / FULL, 0.4, 1.0)
	brush.draw(place * PackedVector2Array([Vector2(guard, 1.5 * thin), Vector2(tip - 5.0, 1.3 * thin), Vector2(tip, 0.0), Vector2(tip - 5.0, -1.3 * thin), Vector2(guard, -1.5 * thin)]), s.colors[SidePalette.STEEL])
	if not s.is_plain:
		brush.fill(place * PackedVector2Array([Vector2(guard, 0.0), Vector2(tip - 1.0, 0.0), Vector2(tip - 5.0, 1.3 * thin), Vector2(guard, 1.5 * thin)]), s.colors[SidePalette.STEEL_DARK])


static func paint_hilt(brush: SideBrush, s: SideSubject) -> void:
	_paint_hilt_at(brush, s, _get_place(s), _get_guard(s))


## The hilt of a sword that is put away, its guard at the scabbard's mouth.
static func paint_sheathed(brush: SideBrush, s: SideSubject) -> void:
	var mouth := s.at[SideRig.MOUTH]
	_paint_hilt_at(brush, s, Transform2D((s.at[SideRig.SCABBARD_END] - mouth).angle(), mouth), -0.4)


static func _paint_hilt_at(brush: SideBrush, s: SideSubject, place: Transform2D, guard: float) -> void:
	var gold := s.colors[SidePalette.GOLD]
	var pommel := guard - s.frame.body.hilt_length
	var end := place * Vector2(pommel, 0.0)
	var back := -place.x
	if s.look.outfit == SideLook.Outfit.TUNIC:
		brush.trim(ShapeCanvas.smooth(PackedVector2Array([end, end + back * 2.4 + Vector2(0.0, 3.0), end + back * 2.0 + Vector2(0.0, 8.5)]), 4), s.colors[SidePalette.RIBBON], 1.7)
	brush.draw(SideBrush.limb(end, place * Vector2(guard - 1.0, 0.0), 1.35, 1.35), s.colors[SidePalette.SASH_DARK])
	var is_held := s.v[SidePose.SHEATHED] <= 0.0
	var last := _FAR_ALONG if s.v[SidePose.DUO] > TWO_HANDS else 0.0
	for share: float in [0.16, 0.4, 0.64, 0.88]:
		var x := lerpf(pommel, guard, share)
		if is_held and x > last - _PALM and x < _PALM:
			continue # Fists cover it.
		brush.trim(place * PackedVector2Array([Vector2(x - 0.5, -1.2), Vector2(x + 0.5, 1.2)]), gold, 0.45)
	brush.draw(SideBrush.dot(end, 1.7), gold)
	brush.draw(SideBrush.limb(place * Vector2(guard, -3.1), place * Vector2(guard, 3.1), 0.9, 0.9), gold)


static func paint_fist(brush: SideBrush, s: SideSubject, side: int) -> void:
	if not s.is_clasping:
		_paint_fist(brush, s, side)


## The fists on a staff, over it.
static func paint_clasp(brush: SideBrush, s: SideSubject) -> void:
	for side: int in [SideRig.FAR, SideRig.NEAR]:
		if holds(s, side):
			_paint_fist(brush, s, side)


# Which way the fingers curl follows from the forearm.
static func _paint_fist(brush: SideBrush, s: SideSubject, side: int) -> void:
	var place := _get_place(s)
	var wrist := s.joint(SideRig.WR, side)
	if side == SideRig.NEAR and is_round_waist(s):
		_paint_turned_fist(brush, s, place, wrist)
		return
	var forearm := (wrist - s.joint(SideRig.EL, side)).normalized()
	var along := forearm.dot(place.x)
	var across := place.x.cross(forearm)
	var mirror := -1.0 if s.frame.cosine < 0.0 else 1.0
	var curl := -mirror if across * mirror < -0.8 or (along < 0.0 and across * mirror < 0.0) else mirror
	place.y = place.x.orthogonal() * -curl
	var at := 0.0
	if side == SideRig.FAR:
		at = (s.at[SideRig.HA_B] - place.origin).dot(place.x) if s.has_light else _FAR_ALONG
	var shown := get_shown(s, side)
	var hidden := 1.0 - shown
	var skin := s.colors[SidePalette.SKIN] if side == SideRig.NEAR else s.colors[SidePalette.SKIN].lerp(s.colors[SidePalette.SKIN_FAR], 0.7)
	brush.add(SideBrush.limb(place * Vector2(at + 0.6, -2.1 + 0.5 * hidden), place * Vector2(at + 2.7 + 1.3 * shown, -1.75 + 0.35 * hidden), 1.25, 1.05), skin)
	brush.add(SideBrush.limb(wrist, place * Vector2(at - 0.1, -0.7 + 0.8 * hidden), 2.0, 2.75), skin)
	var ends := PackedVector2Array()
	for finger: Vector2 in _FINGERS:
		ends.append(Vector2(at + finger.x + 0.32 * along * finger.y, 0.1 + finger.y * (0.86 + 0.14 * shown)))
		brush.add(SideBrush.limb(place * Vector2(at + finger.x, 0.1), place * ends[-1], 1.15, 1.02), skin)
	brush.flush()
	_paint_creases(brush, place, at, ends, shown if side == s.near else -1.0)


# The near arm goes round the waist to the scabbard at the far hip.
static func is_round_waist(s: SideSubject) -> bool:
	return s.frame.across > 0.5 and not s.is_full and s.frame.body.scabbard_rise != Vector2.ZERO


# Reaching round to the far hip the hand turns its back to us: knuckles on
# top, fingers gone over the far side, the thumb along the hilt to the guard.
static func _paint_turned_fist(brush: SideBrush, s: SideSubject, place: Transform2D, wrist: Vector2) -> void:
	const KNUCKLES: Array[Vector2] = [Vector2(2.3, 1.9), Vector2(0.75, 2.3), Vector2(-0.8, 2.15), Vector2(-2.2, 1.6)]
	var skin := s.colors[SidePalette.SKIN]
	place.y = place.x.orthogonal()
	if place.y.y > 0.0:
		place.y = -place.y
	for knuckle: Vector2 in KNUCKLES:
		brush.add(SideBrush.dot(place * knuckle, 1.25), skin)
	brush.add(SideBrush.limb(place * Vector2(1.9, 0.2), place * Vector2(-1.7, 0.1), 2.5, 2.2), skin)
	brush.add(SideBrush.limb(wrist, place * Vector2(0.8, -0.1), 2.1, 2.6), skin)
	brush.add(SideBrush.limb(place * Vector2(0.2, -1.5), place * Vector2(4.4, -0.9), 1.3, 1.0), skin)
	brush.flush()
	for index: int in 3:
		var between := (KNUCKLES[index] + KNUCKLES[index + 1]) / 2.0
		brush.trim(place * PackedVector2Array([between + Vector2(0.0, 1.3), between + Vector2(0.1, -0.5)]), SideBrush.INK, 0.42)
	brush.trim(place * PackedVector2Array([Vector2(0.4, -0.5), Vector2(3.4, 0.0)]), SideBrush.INK, 0.42)


# Between the fingers, and along the thumb. `shown`: -1 for the far hand.
static func _paint_creases(brush: SideBrush, place: Transform2D, at: float, ends: PackedVector2Array, shown: float) -> void:
	const NO_LINES: float = 0.12
	const THUMB: float = 0.5
	if shown >= 0.0 and shown <= NO_LINES:
		return
	var start := 0.12 + 0.72 * pow(1.0 - shown, 0.6) if shown >= 0.0 else -0.25
	for index: int in 3:
		var from := Vector2(at + (_FINGERS[index].x + _FINGERS[index + 1].x) / 2.0, 0.1)
		var to := (ends[index] + ends[index + 1]) / 2.0
		brush.trim(place * PackedVector2Array([from.lerp(to, start), from.lerp(to, 1.25)]), SideBrush.INK, 0.42)
	if shown < 0.0 or shown > THUMB:
		brush.trim(place * PackedVector2Array([Vector2(at + 1.2, -1.35), Vector2(at + 3.3, -1.0)]), SideBrush.INK, 0.36)
