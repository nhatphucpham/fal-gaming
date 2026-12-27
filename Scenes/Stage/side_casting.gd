class_name SideCasting
extends RefCounted
## Who of a screenplay's cast is played by the side-view rig, and dressed
## how. Each type of body has a wardrobe (SideWardrobe): which clothes and
## hair are drawn for it, by the words of a script. For a word it has
## nothing for it wears its usual. Riders keep the board's figure, a horse
## is not drawn from the side.
## [codeblock]
## if SideCasting.fits(actor):
## 	figure = SideFigure.new(SideCasting.make_look(actor))
## [/codeblock]

const WEAPONS: Dictionary[StringName, SideLook.Weapon] = {
	&"class.plain": SideLook.Weapon.NONE, &"class.sword": SideLook.Weapon.SWORD, &"class.spear": SideLook.Weapon.SPEAR,
	&"class.cane": SideLook.Weapon.CANE, &"class.broom": SideLook.Weapon.BROOM,
	&"class.archer": SideLook.Weapon.BOW, &"class.shield": SideLook.Weapon.SHIELD, &"class.mage": SideLook.Weapon.STAFF,
	&"class.torch": SideLook.Weapon.TORCH, &"class.wand": SideLook.Weapon.WAND,
	&"class.shield_spear": SideLook.Weapon.SPEAR_SHIELD, &"class.shield_back": SideLook.Weapon.SLUNG_SHIELD, &"class.shield_spear_back": SideLook.Weapon.SLUNG_SPEAR_SHIELD,
}
## A headband is no hat, see SideLook.has_headband.
const HATS: Dictionary[StringName, SideLook.Hat] = {
	&"hat.scholar": SideLook.Hat.CAP, &"hat.turban": SideLook.Hat.TURBAN, &"hat.rich": SideLook.Hat.RICH_CAP, &"hat.kerchief": SideLook.Hat.KERCHIEF,
	&"hat.cone": SideLook.Hat.CONE, &"hat.crown": SideLook.Hat.CROWN, &"hat.feather": SideLook.Hat.FEATHER, &"hat.helm": SideLook.Hat.HELM,
	&"hat.hood": SideLook.Hat.HOOD, &"hat.iron": SideLook.Hat.IRON, &"hat.wizard": SideLook.Hat.WIZARD,
}

const RACES: Dictionary[StringName, SideLook.Race] = {
	&"race.human": SideLook.Race.HUMAN, &"race.wolf": SideLook.Race.WOLF, &"race.fox": SideLook.Race.FOX, &"race.demon": SideLook.Race.DEMON,
	&"race.dragon": SideLook.Race.DRAGON, &"race.stone": SideLook.Race.STONE, &"race.wood": SideLook.Race.WOOD, &"race.ghost": SideLook.Race.GHOST,
}


static func fits(actor: ScreenplayActor) -> bool:
	return RACES.has(actor.race_id) and WEAPONS.has(actor.class_id)


static func get_weapon(actor: ScreenplayActor) -> SideWeapon:
	return SideWeapon.get_weapon(_get_weapon_kind(actor))


static func get_body(actor: ScreenplayActor) -> SideBody:
	return SideBodies.get_body(_get_wardrobe(actor).body)


static func find_move(action_id: StringName, actor: ScreenplayActor) -> SideMoves.Move:
	return SideMoves.find(action_id, get_weapon(actor), get_body(actor))


static func make_look(actor: ScreenplayActor) -> SideLook:
	var wardrobe := _get_wardrobe(actor)
	var look := _dress(actor, wardrobe)
	look.body = wardrobe.body
	look.race = RACES[actor.race_id]
	if look.race != SideLook.Race.HUMAN:
		_color_race(look.palette, StageLook.RACES[actor.race_id])
	_do_hair(look, actor, wardrobe)
	_put_hat(look, actor, wardrobe)
	look.has_flower = wardrobe.has_flower
	# Fur leaves no room for a beard.
	look.has_beard = (actor.has_beard or wardrobe.has_usual_beard) and not SideRace.has_fur(look.race)
	look.has_long_beard = look.has_beard and actor.has_long_beard
	look.has_beads = actor.has_beads
	if actor.coat_color.a > 0.0:
		look.palette.dye_coat(actor.coat_color, look.is_modern())
	if actor.hair_color.a > 0.0:
		look.palette.dye_hair(actor.hair_color)
	if actor.skin_color.a > 0.0:
		look.palette.tint_skin(actor.skin_color)
	if actor.eye_color.a > 0.0:
		look.palette.colors[SidePalette.IRIS] = actor.eye_color
	return look


static func _color_race(palette: SidePalette, race: Dictionary) -> void:
	palette.tint_skin(race["skin"])
	palette.dye_hair(race["hair"])
	palette.colors[SidePalette.IRIS] = race["eyes"]


# Who carries a shield and is given no clothes comes armoured.
static func _dress(actor: ScreenplayActor, wardrobe: SideWardrobe) -> SideLook:
	var has_color := actor.coat_color.a > 0.0
	var has_armor := actor.dress_id == &"build.armor" or _is_soldier(actor)
	var outfit := wardrobe.get_outfit(actor.dress_id)
	if has_armor:
		outfit = wardrobe.under_armor
	elif has_color and actor.dress_id == &"":
		outfit = wardrobe.coat
	var look := SideLook.new(outfit, _get_weapon_kind(actor))
	look.has_armor = has_armor
	look.palette.dye(wardrobe.dyes.get(outfit, {}))
	if _is_soldier(actor) and wardrobe.body == SideBodies.Kind.WOMAN:
		look.palette.dye(SidePalette.SOLDIER_WOMAN)
	return look


static func _do_hair(look: SideLook, actor: ScreenplayActor, wardrobe: SideWardrobe) -> void:
	look.hair = wardrobe.get_hair(actor.hair_id)
	if actor.hair_id == &"":
		look.hair = wardrobe.outfit_hairs.get(look.outfit, look.hair)


static func _put_hat(look: SideLook, actor: ScreenplayActor, wardrobe: SideWardrobe) -> void:
	look.has_headband = actor.hat_id == &"hat.band"
	look.hat = HATS.get(actor.hat_id, SideLook.Hat.NONE)
	if actor.hat_id != &"" or actor.hair_id != &"":
		return
	if _is_soldier(actor):
		look.hat = SideLook.Hat.IRON
	elif actor.body_id != &"" and not look.is_modern():
		look.hat = wardrobe.usual_hat


static func _is_soldier(actor: ScreenplayActor) -> bool:
	return SideLook.SHIELDS.has(_get_weapon_kind(actor)) and actor.dress_id == &"" and actor.coat_color.a <= 0.0


# A man of no given type is slender: a swordsman when he is armed, but a
# mage is a scholar. Women are strong, stout or poor on one body, which
# only dresses differently.
static func _get_wardrobe(actor: ScreenplayActor) -> SideWardrobe:
	var type := actor.body_id
	if type == &"":
		type = &"body.scholar" if actor.class_id in [&"class.plain", &"class.mage", &"class.wand"] else &"body.swordsman"
	return SideWardrobe.get_wardrobe(type, actor.gender)


# Nothing to strike with for those who never do, whatever the script says.
static func _get_weapon_kind(actor: ScreenplayActor) -> SideLook.Weapon:
	return SideLook.Weapon.NONE if get_body(actor).is_harmless else WEAPONS[actor.class_id]
