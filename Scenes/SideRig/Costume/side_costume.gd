class_name SideCostume
extends RefCounted
## A set of clothes that every body has its own cut of: it names the outfit
## each one wears it as, the colours, and what is drawn on the plain cloth
## (SideTrims). A new costume is an entry in `_make_all` and a word
## in the vocabulary.
## [codeblock]
## var costume := SideCostume.find(&"build.suit")
## look.wear_costume(costume)
## [/codeblock]

## LONG: to the ankles or the shins. KNEE: a coat to the knees. JACKET: to
## the thigh, with a sash. SHIRT: to the hips, over trousers and shoes.
## SKIRT: down to just above the knees.
enum Cut { LONG, KNEE, JACKET, SHIRT, SKIRT }

const _OUTFITS: Dictionary[SideBodies.Kind, Array] = {
	SideBodies.Kind.WOMAN: [SideLook.Outfit.ROBE, SideLook.Outfit.ROBE, SideLook.Outfit.ROBE, SideLook.Outfit.MODERN, SideLook.Outfit.ROBE],
	SideBodies.Kind.SCHOLAR: [SideLook.Outfit.GOWN, SideLook.Outfit.TUNIC, SideLook.Outfit.TUNIC, SideLook.Outfit.MODERN, SideLook.Outfit.TUNIC],
	SideBodies.Kind.PAUPER: [SideLook.Outfit.GOWN, SideLook.Outfit.TUNIC, SideLook.Outfit.TUNIC, SideLook.Outfit.MODERN, SideLook.Outfit.TUNIC],
	SideBodies.Kind.FIGHTER: [SideLook.Outfit.WRAP, SideLook.Outfit.WRAP, SideLook.Outfit.WRAP, SideLook.Outfit.WRAP, SideLook.Outfit.WRAP],
	SideBodies.Kind.CHILD: [SideLook.Outfit.CHILD_COAT, SideLook.Outfit.CHILD_COAT, SideLook.Outfit.CHILD_SHIRT, SideLook.Outfit.CHILD_SHIRT, SideLook.Outfit.CHILD_COAT],
	SideBodies.Kind.STOUT: [SideLook.Outfit.PLAIN_COAT, SideLook.Outfit.PLAIN_COAT, SideLook.Outfit.PLAIN_COAT, SideLook.Outfit.PLAIN_COAT, SideLook.Outfit.PLAIN_COAT],
	SideBodies.Kind.OLD_MAN: [SideLook.Outfit.ELDER_LONG_COAT, SideLook.Outfit.ELDER_LONG_COAT, SideLook.Outfit.ELDER_COAT, SideLook.Outfit.ELDER_COAT, SideLook.Outfit.ELDER_COAT],
	SideBodies.Kind.OLD_WOMAN: [SideLook.Outfit.ELDER_LONG_COAT, SideLook.Outfit.ELDER_LONG_COAT, SideLook.Outfit.ELDER_COAT, SideLook.Outfit.ELDER_COAT, SideLook.Outfit.ELDER_COAT],
}
## Of the long robe's length, by cut.
const _LENGTHS: Array[float] = [1.24, 0.72, 0.42, 0.0, 0.67]
const _COAT_SHARES: Array[float] = [1.3, 1.05, 0.75, 0.42, 0.75]
## From above, how far down the leg the coat goes, by cut.
const _HEMS: Array[float] = [0.86, 0.5, 0.28, 0.0, 0.45]

var id: StringName
var cut: Cut
## The colour a script's own replaces.
var coat: Color
## Every other colour, by its use in SidePalette.
var accents: Dictionary[int, Color] = {}
var has_sash: bool = false
var has_bracers: bool = false
var has_boots: bool = false
var has_wide_sleeves: bool = false
var has_short_sleeves: bool = false
## Of today: who wears it carries no sword and no scholar's cap unasked.
var is_modern: bool = false
## Only for women and girls.
var is_womans: bool = false
## Shows a grown man's skin where a coat would be, or a grown woman's below
## a short skirt. The wearer's own colour, see SideLook.show_skin.
var has_bare_chest: bool = false
var has_bare_legs: bool = false
## How much further out a hem stands than cloth that just falls.
var flare: float = 0.0
## What a man wears on his head with it when the script names nothing.
var usual_hat := SideLook.Hat.NONE
## func(on: SideCostumePainter, cloth: SideClothChart), for each part.
var trunk: Callable
var skirt: Callable

static var _all: Dictionary[StringName, SideCostume] = {}


func _init(costume_id: StringName, of_cut: Cut, cloth: Color) -> void:
	id = costume_id
	cut = of_cut
	coat = cloth


static func find(costume_id: StringName) -> SideCostume:
	return get_all().get(costume_id)


static func get_all() -> Dictionary[StringName, SideCostume]:
	if _all.is_empty():
		for costume: SideCostume in SideCostumes.make_all():
			_all[costume.id] = costume
	return _all


func get_outfit(body: SideBodies.Kind) -> SideLook.Outfit:
	return _OUTFITS[body][cut]


## The strong man's shins and arms are always bandaged, which goes with
## fighting clothes and farmer's ones only.
func fits(body: SideBodies.Kind, gender: StringName) -> bool:
	if is_womans and gender != &"gender.female":
		return false
	if has_bare_legs:
		return body == SideBodies.Kind.WOMAN
	if has_bare_chest:
		return gender == &"gender.male" and body != SideBodies.Kind.CHILD
	return body != SideBodies.Kind.FIGHTER or cut == Cut.JACKET


func get_length() -> float:
	return _LENGTHS[cut]


## On the old and on children, beside their own coats' length.
func get_coat_share() -> float:
	return _COAT_SHARES[cut]


## What it changes in its outfit's row of AboveDress.CUTS.
func get_above_cut() -> Dictionary:
	var out := {"is_crossed": false, "has_sash": has_sash, "edge": SidePalette.GOLD}
	out["feet"] = AboveDress.Feet.BOOTS if has_boots else AboveDress.Feet.SHOES
	out["cuff"] = AboveDress.Cuff.BRACER if has_bracers else (AboveDress.Cuff.WIDE if has_wide_sleeves else AboveDress.Cuff.PLAIN)
	out["trousers"] = 1.0
	if has_short_sleeves:
		out["sleeve"] = 0.55
	if has_bare_chest:
		out["sleeve"] = 0.0
	return out


func get_above_hem(usual: float) -> float:
	if has_bare_chest:
		return 0.0
	return usual if usual <= 0.0 else _HEMS[cut] if cut != Cut.SHIRT else usual


# ---- Setting one up ----

## Trousers, shoes, sash and what edges the cloth.
func dye(trousers: Color, shoes: Color, edge: Color, sash: Color = Color.TRANSPARENT) -> SideCostume:
	SidePalette.add_tones(accents, SidePalette.TROUSER_TONES, trousers)
	SidePalette.add_tones(accents, SidePalette.SHOE_TONES, shoes)
	SidePalette.add_tones(accents, SidePalette.BOOT_TONES, shoes)
	accents[SidePalette.GOLD] = edge
	accents[SidePalette.GOLD_SHADE] = edge.darkened(0.2)
	accents[SidePalette.TRIM] = edge
	accents[SidePalette.TRIM_LIGHT] = edge.lightened(0.25)
	accents[SidePalette.LINING] = Color("fffaf0")
	if sash.a > 0.0:
		has_sash = true
		SidePalette.add_tones(accents, SidePalette.SASH_TONES, sash)
	return self


## `names`: which of the has_ and is_ flags are set.
func with(names: Array[StringName]) -> SideCostume:
	for flag: StringName in names:
		set(flag, true)
	return self


func draw(on_trunk: Callable, on_skirt: Callable = Callable()) -> SideCostume:
	trunk = on_trunk
	skirt = on_skirt
	return self


func go_with(hat: SideLook.Hat) -> SideCostume:
	usual_hat = hat
	return self


## `shorts`: the colour of those worn under a short skirt.
func flared(more: float, shorts: Color) -> SideCostume:
	flare = more
	SidePalette.add_tones(accents, SidePalette.SASH_TONES, shorts)
	return self
