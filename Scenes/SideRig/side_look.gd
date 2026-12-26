class_name SideLook
extends RefCounted
## Who a character of the side rig is: body, outfit, hair, weapon and
## colours, each chosen apart from the others.
## [codeblock]
## var look := SideLook.new(SideLook.Outfit.MODERN, SideLook.Weapon.SWORD)
## look.hair = SideLook.Hair.SHORT
## [/codeblock]

## ROBE: long coat, sash, boots. MODERN: knit sweater, jeans, sneakers.
## BARE_CHEST: knee trousers and bandages. WRAP: the same under a jacket
## with crossed collar. APRON, PLAIN_COAT, SILK, KASAYA: a crossed coat
## round a stout man, an innkeeper's, anyone's, a rich man's with a jade
## pendant, or under a monk's robe.
enum Outfit { ROBE, MODERN, BARE_CHEST, WRAP, APRON, PLAIN_COAT, SILK, KASAYA }
enum Weapon { NONE, SWORD, SPEAR }
## LONG: falling down the back, tied at the nape. SHORT: to the chin. BUN:
## all of it up in a knot. CROPPED, TOPKNOT, SHAVED: men's cuts. A head
## that has no such cut wears its nearest.
enum Hair { LONG, SHORT, BUN, CROPPED, TOPKNOT, SHAVED }

## Worn by the stout man so far.
enum Hat { NONE, HEADCLOTH, RICH_CAP }

## Nothing of it hangs.
const CLOSE_CUTS: Array[Hair] = [Hair.CROPPED, Hair.TOPKNOT, Hair.SHAVED]
const AFTERIMAGE_FADES: Array[float] = [0.3, 0.5, 0.68, 0.8]

var body: SideBodies.Kind = SideBodies.Kind.WOMAN
var outfit: Outfit = Outfit.ROBE
var weapon: Weapon = Weapon.NONE
var hair: Hair = Hair.LONG
## Worn by men so far.
var has_headband: bool = false
var has_beard: bool = false
var has_long_beard: bool = false
var has_beads: bool = false
var hat: Hat = Hat.NONE
var palette: SidePalette

var _faded: Array[SidePalette] = []


func _init(worn: Outfit = Outfit.ROBE, carried: Weapon = Weapon.NONE) -> void:
	outfit = worn
	weapon = carried
	palette = SidePalette.new(outfit)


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
