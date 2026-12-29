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
## with crossed collar. GOWN: to the ankles, wide sleeves. TUNIC: the same
## coat to the knees, bracers, boots. CHILD_COAT: to the knee, over trousers,
## with cloth shoes. CHILD_SHIRT: a short one, barefoot. APRON, PLAIN_COAT,
## SILK, KASAYA: a crossed coat round a stout man, an innkeeper's, anyone's,
## a rich man's with a jade pendant, or under a monk's robe. RAGS: a torn,
## patched shirt over trousers, a rope for a belt, straw sandals. HOMESPUN:
## the same clothes whole and closed. ELDER_COAT, ELDER_LONG_COAT: an old
## couple's wrapped coat over wide trousers, to the thigh or to the knee.
enum Outfit { ROBE, MODERN, BARE_CHEST, WRAP, GOWN, TUNIC, CHILD_COAT, CHILD_SHIRT, APRON, PLAIN_COAT, SILK, KASAYA, RAGS, HOMESPUN, ELDER_COAT, ELDER_LONG_COAT }
## SHIELD, SPEAR_SHIELD: a sword or a spear with a round shield; SLUNG: that
## hangs on the back until there is a fight. STAFF: a mage's, taller than he
## is, with a light on top. WAND: a short one with a crystal.
enum Weapon { NONE, SWORD, SPEAR, CANE, BROOM, BOW, SHIELD, STAFF, SPEAR_SHIELD, SLUNG_SHIELD, SLUNG_SPEAR_SHIELD, TORCH, WAND }
## LONG: falling down the back, tied at the nape. SHORT: to the chin. BUN:
## all of it up in a knot. CROPPED, TOPKNOT, SHAVED: men's cuts. PONYTAIL:
## tied high. HALF_UP: a knot on top, the rest down the back. BUNS: a girl's
## two, tied with ribbons. TUFT: a boy's shaved head with a lock before and
## one on top. A head that has no such cut wears its nearest.
enum Hair { LONG, SHORT, BUN, CROPPED, TOPKNOT, SHAVED, PONYTAIL, HALF_UP, BUNS, TUFT }
## CAP: a scholar's, with two ribbons. TURBAN: rolled round the head.
## RICH_CAP: tall, with a gold border and a jade. KERCHIEF: an old woman's,
## with a beak over the forehead. CONE: of straw. FEATHER, HELM: iron with
## pheasant's feathers or a plume. IRON: with guards for cheeks and nape.
## The last nine are SideTurnedHat's: OFFICIAL has two wings, IMPERIAL a board, QUAI_THAO is
## the wide disc of quan họ singers, HALO a bride's rolls of brocade.
enum Hat { NONE, CAP, TURBAN, RICH_CAP, KERCHIEF, CONE, CROWN, FEATHER, HELM, HOOD, IRON, WIZARD, BASEBALL, BEANIE, STRAW, FEDORA, OFFICIAL, QUAI_THAO, HALO, WREATH, IMPERIAL }
## GHOST: only its colours tell. What the others have, see SideRace.
enum Race { HUMAN, WOLF, FOX, DEMON, DRAGON, STONE, WOOD, GHOST }

const SHIELDS: Array[Weapon] = [Weapon.SHIELD, Weapon.SPEAR_SHIELD, Weapon.SLUNG_SHIELD, Weapon.SLUNG_SPEAR_SHIELD]
## Nothing of it hangs.
const CLOSE_CUTS: Array[Hair] = [Hair.CROPPED, Hair.TOPKNOT, Hair.SHAVED]
const AFTERIMAGE_FADES: Array[float] = [0.3, 0.5, 0.68, 0.8]

var body: SideBodies.Kind = SideBodies.Kind.WOMAN
var race: Race = Race.HUMAN
var outfit: Outfit = Outfit.ROBE
## For clothes that a man wears plainer.
var is_female: bool = false
## Its colours and details on the outfit it names; null for the outfit as is.
var costume: SideCostume
var weapon: Weapon = Weapon.NONE
var hair: Hair = Hair.LONG
## Worn instead of `hair`, on any head; null for the cuts above.
var hairdo: SideHairdo
var hat: Hat = Hat.NONE
## A face of its own; null for that of its type.
var visage: SideVisage
## In a girl's short hair.
var has_flower: bool = false
var has_headband: bool = false
var has_beard: bool = false
var has_long_beard: bool = false
var has_beads: bool = false
## At most one in each SideAccessory.Place.
var accessories: Array[SideAccessory] = []
## What blows have left on its face for good.
var marks: Array[SideMark] = []
## Plates over chest and shoulders, on any clothes but modern ones.
var has_armor: bool = false
var palette: SidePalette

var _faded: Array[SidePalette] = []


func _init(worn: Outfit = Outfit.ROBE, carried: Weapon = Weapon.NONE) -> void:
	outfit = worn
	weapon = carried
	palette = SidePalette.new(outfit)


func is_modern() -> bool:
	return outfit == Outfit.MODERN


func wear_costume(worn: SideCostume) -> void:
	costume = worn
	palette.dye_coat(worn.coat, not worn.has_sash)
	palette.dye(worn.accents)
	show_skin()


## Where the costume leaves the body bare. Again whenever the skin is dyed.
func show_skin() -> void:
	if costume == null:
		return
	if costume.has_bare_chest:
		palette.show_skin(SidePalette.CHEST_SKIN)
	if costume.has_bare_legs:
		palette.show_skin(SidePalette.LEG_SKIN)


## Puts on a hairdo by its word, or none. Whatever asks for `hair` then sees
## hair that is up: nothing of its own hangs.
func wear_hairdo(hair_id: StringName) -> void:
	hairdo = SideHairdo.find(hair_id)
	if hairdo != null:
		hair = Hair.TOPKNOT


## Tied high; under a hat that sits low the tail comes out below it.
func has_high_tail() -> bool:
	return hair == Hair.PONYTAIL and hat in [Hat.NONE, Hat.CAP, Hat.TURBAN]


func has_sword() -> bool:
	return weapon in [Weapon.SWORD, Weapon.SHIELD, Weapon.SLUNG_SHIELD]


func has_shield() -> bool:
	return SHIELDS.has(weapon)


## Colours of an afterimage, the older the paler (index 0 is the newest).
func get_faded(age: int) -> SidePalette:
	if _faded.is_empty():
		for fade: float in AFTERIMAGE_FADES:
			_faded.append(palette.make_faded(fade))
	return _faded[clampi(age, 0, _faded.size() - 1)]
