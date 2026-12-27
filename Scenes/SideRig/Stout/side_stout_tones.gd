class_name SideStoutTones
extends RefCounted
## The colours of a stout man's clothes by what they are for: the coat he
## wears, what lies over it, and their far and shaded sides. A monk's robe
## is his coat, so a script's coat colour dyes it, and lies over the sleeves
## of another cloth.

var coat: Color
var coat_dark: Color
var coat_light: Color
var over: Color
var over_dark: Color
var trim: Color
var is_robed: bool

var _s: SideSubject


func _init(subject: SideSubject) -> void:
	_s = subject
	is_robed = subject.look.outfit == SideLook.Outfit.KASAYA
	coat = subject.colors[SidePalette.WRAP if is_robed else SidePalette.COAT]
	coat_dark = subject.colors[SidePalette.WRAP_DARK if is_robed else SidePalette.COAT_DARK]
	coat_light = coat if is_robed else subject.colors[SidePalette.COAT_LIGHT]
	over = subject.colors[SidePalette.COAT if is_robed else SidePalette.WRAP]
	over_dark = subject.colors[SidePalette.COAT_DARK if is_robed else SidePalette.WRAP_DARK]
	trim = subject.colors[SidePalette.GOLD]


## `id` turned towards `dark_id` by `share`: the further, the darker.
func get_mix(id: int, dark_id: int, share: float) -> Color:
	return _s.colors[id] if _s.is_plain else _s.colors[id].lerp(_s.colors[dark_id], share)


static func deepen(color: Color, share: float) -> Color:
	return color.lerp(SideBrush.INK, share)
