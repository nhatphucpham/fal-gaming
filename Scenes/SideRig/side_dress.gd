class_name SideDress
extends RefCounted
## An outfit as something that paints a whole figure back to front: body,
## cloth, and in between them the head (SideHeads) and the weapon in their
## right order. It measures everything from the joints it is given, so it
## goes with any adult body. A new outfit is one class and one entry in
## get_dress().
## [codeblock]
## SideDress.get_dress(look.outfit).paint(brush, subject)
## [/codeblock]

static var _dresses: Dictionary[SideLook.Outfit, SideDress] = {}

var _brush: SideBrush
var _s: SideSubject


static func get_dress(outfit: SideLook.Outfit) -> SideDress:
	if _dresses.is_empty():
		var robe := SideRobeDress.new()
		var scholar := SideScholarDress.new()
		var brawler := SideBrawlerDress.new()
		var child := SideChildDress.new()
		var stout := SideStoutDress.new()
		var pauper := SidePauperDress.new()
		var elder := SideElderDress.new()
		_dresses = {
			SideLook.Outfit.ROBE: robe, SideLook.Outfit.MODERN: robe,
			SideLook.Outfit.BARE_CHEST: brawler, SideLook.Outfit.WRAP: brawler,
			SideLook.Outfit.GOWN: scholar, SideLook.Outfit.TUNIC: scholar,
			SideLook.Outfit.CHILD_COAT: child, SideLook.Outfit.CHILD_SHIRT: child,
			SideLook.Outfit.APRON: stout, SideLook.Outfit.PLAIN_COAT: stout, SideLook.Outfit.SILK: stout, SideLook.Outfit.KASAYA: stout,
			SideLook.Outfit.RAGS: pauper, SideLook.Outfit.HOMESPUN: pauper,
			SideLook.Outfit.ELDER_COAT: elder, SideLook.Outfit.ELDER_LONG_COAT: elder,
		}
	return _dresses[outfit]


func paint(brush: SideBrush, subject: SideSubject) -> void:
	_brush = brush
	_s = subject
	if _s.is_full:
		var is_weapon_last := _s.is_front == _is_weapon_ahead()
		if not is_weapon_last:
			_paint_drawn_weapon()
		_paint_full()
		if is_weapon_last:
			_paint_drawn_weapon()
		_paint_clasped_staff()
	else:
		_paint_side()


## In profile and up to a good half turn away from it.
func _paint_side() -> void:
	pass


## From front or back.
func _paint_full() -> void:
	pass


# Of front and back views, which paint a hand and no weapon in it: a sword
# or a bow held out to where the figure looks is nearest to who it faces.
func _paint_drawn_weapon() -> void:
	if _s.v[SidePose.BOW] > 0.0:
		SideGearPainter.paint_bow_end_on(_brush, _s)
	elif not _s.has_spear and not _s.has_shield and SideGrip.holds(_s, SideRig.NEAR):
		_paint_sword()
		for side: int in [SideRig.FAR, SideRig.NEAR]:
			if SideGrip.holds(_s, side):
				SideGrip.paint_fist(_brush, _s, side)


func _is_weapon_ahead() -> bool:
	return _s.v[SidePose.BOW] > 0.0 or _s.frame.local[SideRig.HA].x > _s.frame.local[SideRig.SH].x


# Before everything else, see SideSubject.is_clasping.
func _paint_clasped_staff() -> void:
	if _s.is_clasping:
		SideSpearPainter.paint(_brush, _s)
		_paint_clasp()


# The hands on the staff that was just painted.
func _paint_clasp() -> void:
	SideGrip.paint_clasp(_brush, _s)


# A drawn sword; at the hip its blade lies behind the body, with the
# scabbard.
func _paint_sword() -> void:
	if _s.has_spear or not SideGrip.holds(_s, SideRig.NEAR):
		return
	if SideGearPainter.is_at_hip(_s):
		SideGrip.paint_hilt(_brush, _s)
	else:
		SideGrip.paint_sword(_brush, _s)


# Turned to or from us a figure holds its spear before itself.
func _paint_upright_spear() -> void:
	if _s.has_spear and not _s.is_clasping:
		SideSpearPainter.paint(_brush, _s)
