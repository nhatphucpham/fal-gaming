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
		var brawler := SideBrawlerDress.new()
		_dresses = {
			SideLook.Outfit.ROBE: robe, SideLook.Outfit.MODERN: robe,
			SideLook.Outfit.BARE_CHEST: brawler, SideLook.Outfit.WRAP: brawler,
		}
	return _dresses[outfit]


func paint(brush: SideBrush, subject: SideSubject) -> void:
	_brush = brush
	_s = subject
	if _s.is_full:
		_paint_full()
	else:
		_paint_side()


## In profile and up to a good half turn away from it.
func _paint_side() -> void:
	pass


## From front or back.
func _paint_full() -> void:
	pass
