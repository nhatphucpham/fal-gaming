class_name SideLook
extends RefCounted
## How one character of the side rig's type looks: outfit, hair, weapon and
## colours, each chosen apart from the others. The skeleton and the moves stay the same.
## [codeblock]
## var look := SideLook.new(SideLook.Outfit.MODERN, SideLook.Weapon.SWORD)
## look.hair = SideLook.Hair.SHORT
## [/codeblock]

## ROBE: long coat, sash, boots. MODERN: knit sweater, jeans, sneakers.
enum Outfit { ROBE, MODERN }
enum Weapon { NONE, SWORD }
## LONG: falling down the back, tied at the nape. SHORT: to the chin. BUN:
## all of it up in a knot.
enum Hair { LONG, SHORT, BUN }

const AFTERIMAGE_FADES: Array[float] = [0.3, 0.5, 0.68, 0.8]

var outfit: Outfit = Outfit.ROBE
var weapon: Weapon = Weapon.NONE
var hair: Hair = Hair.LONG
var palette: SidePalette

var _faded: Array[SidePalette] = []


func _init(worn: Outfit = Outfit.ROBE, carried: Weapon = Weapon.NONE) -> void:
	outfit = worn
	weapon = carried
	palette = SidePalette.new(is_modern())


func is_modern() -> bool:
	return outfit == Outfit.MODERN


func has_sword() -> bool:
	return weapon == Weapon.SWORD


## Colours of an afterimage, the older the paler (index 0 is the newest).
func get_faded(age: int) -> SidePalette:
	if _faded.is_empty():
		for fade: float in AFTERIMAGE_FADES:
			_faded.append(palette.make_faded(fade))
	return _faded[clampi(age, 0, _faded.size() - 1)]
