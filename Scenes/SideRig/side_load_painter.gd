class_name SideLoadPainter
extends RefCounted
## What is strapped to a figure whatever it wears: a shield on the far
## forearm, a quiver and the bow on the back, a beast's tail. It is painted before the whole
## figure or after it, by what lies nearer to us.
## [codeblock]
## SideLoadPainter.paint(brush, subject, SideLoadPainter.Place.BEHIND)
## [/codeblock]

enum Place { BEHIND, AHEAD }

const _RADIUS: float = 13.5
## Half as wide as this is a shield seen on its edge.
const _EDGE: float = 0.3
const _WOOD := Color("9a5a3a")
const _IRON := Color("a9b4c6")
const _LEATHER := Color("7a4632")
const _FLETCHING := Color("f3e3bd")
const _BOW_WOOD := Color("b4653f")


static func paint(brush: SideBrush, s: SideSubject, place: Place) -> void:
	if SideRace.has_fur(s.look.race) and s.is_back == (place == Place.AHEAD):
		_paint_tail(brush, s)
	if s.look.weapon == SideLook.Weapon.SHIELD:
		var is_ahead := s.is_front or (not s.is_full and s.near == SideRig.FAR)
		if is_ahead == (place == Place.AHEAD):
			_paint_shield(brush, s)
	elif s.look.weapon == SideLook.Weapon.BOW and s.is_back == (place == Place.AHEAD):
		_paint_quiver(brush, s)
		if s.v[SidePose.BOW] <= 0.0:
			_paint_slung_bow(brush, s)


# It swings with the feet and lifts when they are far apart. A fox's is the
# bushier one, with a pale tip.
static func _paint_tail(brush: SideBrush, s: SideSubject) -> void:
	const TIP: float = 0.7
	var is_fox := s.look.race == SideLook.Race.FOX
	var full := 5.6 if is_fox else 3.9
	var stride := s.frame.at[SideRig.AN].x - s.frame.at[SideRig.AN_B].x
	var swing := clampf(stride * 0.12, -5.0, 5.0)
	var lifted := clampf(absf(stride) * 0.3, 0.0, 12.0)
	var root := s.frame.trunk.pelvis
	var points := PackedVector2Array()
	for bend: Vector2 in [Vector2(-5.0, -2.0), Vector2(-11.0, 3.0), Vector2(-15.0 - lifted * 0.4, 14.0 - lifted * 0.5), Vector2(-17.0 - lifted, 25.0 - lifted + swing)]:
		points.append(s.frame.project(root + bend, swing * (1.0 if s.is_full else 0.0) + (6.0 if s.is_full else 0.0) * bend.y / 25.0))
	var spine := SideBrush.curve(points)
	var half := func(t: float) -> float: return 1.0 + full * sin(PI * pow(t, 0.75) * 0.94)
	var shape := SideBrush.band(spine, half, half).get_outline()
	var fur := s.colors[SidePalette.SKIN]
	brush.draw(shape, fur)
	if not is_fox or s.is_plain:
		return
	brush.canvas.push_clip(shape)
	var at := spine[int(spine.size() * TIP)]
	brush.fill(SideBrush.ellipse(spine[-1], Vector2.ONE * at.distance_to(spine[-1])), fur.lerp(Color.WHITE, 0.7))
	brush.canvas.pop_clip(1)


# On its edge when the forearm points along our view of it: raised in
# profile, hanging from the front.
static func _paint_shield(brush: SideBrush, s: SideSubject) -> void:
	const ALONG: float = 0.62
	var elbow := s.at[SideRig.EL_B]
	var wrist := s.at[SideRig.WR_B]
	var raised := absf((wrist - elbow).normalized().x) if not s.is_full else 1.0 - clampf(absf(s.get_lead(SideRig.EL, SideRig.WR, SideRig.FAR)) / 8.0, 0.0, 1.0)
	var half := Vector2(_RADIUS * lerpf(1.0, _EDGE, raised), _RADIUS)
	var out := (4.0 if s.is_side else 0.0) * raised * s.frame.face
	var center := elbow.lerp(wrist, ALONG) + Vector2(out, 0.0)
	var wood := s.colors[SidePalette.COAT_DARK] if s.is_plain else _WOOD
	brush.draw(SideBrush.ellipse(center, half, 0.0, 26), _IRON)
	brush.fill(SideBrush.ellipse(center, half - Vector2(half.x * 0.16, 2.2), 0.0, 26), wood)
	if s.is_plain:
		return
	brush.line(SideBrush.ellipse(center, half * 0.62, 0.0, 14), SideStoutTones.deepen(wood, 0.3), 0.9, true)
	brush.draw(SideBrush.ellipse(center, half * 0.27, 0.0, 12), s.colors[SidePalette.GOLD], 1.8)


# Slanting across the back, its mouth over the near shoulder.
static func _paint_quiver(brush: SideBrush, s: SideSubject) -> void:
	const ARROWS: Array[float] = [-1.9, 0.0, 1.9]
	const FEATHERS: float = 5.4
	var trunk := s.frame.trunk
	var back := deg_to_rad(trunk.lean)
	var top := s.frame.project(trunk.neck + Vector2(-9.0, -2.0).rotated(back), 7.0)
	var end := s.frame.project(trunk.waist + Vector2(-9.6, 2.0).rotated(back), -4.0)
	var along := (top - end).normalized()
	for aside: float in ARROWS:
		var from := top + along.orthogonal() * aside
		brush.draw(SideBrush.limb(from, from + along * FEATHERS, 0.9, 1.2), _FLETCHING, 1.6)
	brush.draw(SideBrush.limb(end, top, 2.6, 3.3), _LEATHER)
	brush.trim(SideBrush.across(top.lerp(end, 0.08), top, end, 3.2), s.colors[SidePalette.GOLD], 1.6)


static func _paint_slung_bow(brush: SideBrush, s: SideSubject) -> void:
	var trunk := s.frame.trunk
	var back := deg_to_rad(trunk.lean)
	var top := s.frame.project(trunk.neck + Vector2(-10.0, -9.0).rotated(back), -9.0)
	var middle := s.frame.project(trunk.waist + Vector2(-17.0, -6.0).rotated(back), 5.0)
	var end := s.frame.project(trunk.pelvis + Vector2(-9.0, 9.0).rotated(back), 9.0)
	var path := SideBrush.curve(PackedVector2Array([top, top.lerp(middle, 0.55), middle, end.lerp(middle, 0.55), end]))
	brush.line(PackedVector2Array([top, end]), _FLETCHING, 0.7)
	brush.line(path, SideBrush.INK, 5.0)
	brush.line(path, s.colors[SidePalette.WOOD] if s.is_plain else _BOW_WOOD, 2.4)
