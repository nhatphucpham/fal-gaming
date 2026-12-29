class_name SideCasting
extends RefCounted
## How the people of a screenplay's cast are dressed on the side-view rig,
## riders too; animals are BeastCasting's. Each type of body has a wardrobe
## (SideWardrobe): which clothes and hair are drawn for it, by the words of
## a script. For a word it has nothing for it wears its usual.
## [codeblock]
## figure = SideFigure.new(SideCasting.make_look(actor))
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
	&"hat.cap": SideLook.Hat.BASEBALL, &"hat.beanie": SideLook.Hat.BEANIE, &"hat.straw": SideLook.Hat.STRAW, &"hat.fedora": SideLook.Hat.FEDORA,
	&"hat.official": SideLook.Hat.OFFICIAL, &"hat.quai_thao": SideLook.Hat.QUAI_THAO, &"hat.halo": SideLook.Hat.HALO, &"hat.wreath": SideLook.Hat.WREATH, &"hat.imperial": SideLook.Hat.IMPERIAL,
}

const RACES: Dictionary[StringName, SideLook.Race] = {
	&"race.human": SideLook.Race.HUMAN, &"race.wolf": SideLook.Race.WOLF, &"race.fox": SideLook.Race.FOX, &"race.demon": SideLook.Race.DEMON,
	&"race.dragon": SideLook.Race.DRAGON, &"race.stone": SideLook.Race.STONE, &"race.wood": SideLook.Race.WOOD, &"race.ghost": SideLook.Race.GHOST,
}
## Skin, hair and eyes; people have their wardrobe's.
const RACE_COLORS: Dictionary[StringName, Array] = {
	&"race.wolf": [Color("8f7f6e"), Color("6b5d50"), Color("e0a02c")], &"race.fox": [Color("d98445"), Color("8c4322"), Color("4f8f4a")],
	&"race.demon": [Color("b8615a"), Color("2a1c2c"), Color("e8c02c")], &"race.dragon": [Color("6fa79a"), Color("23414a"), Color("d99a1e")],
	&"race.stone": [Color("a7a29a"), Color("6b665f"), Color("58b0c8")], &"race.wood": [Color("a98a62"), Color("4d6a34"), Color("5f8f3a")],
	&"race.ghost": [Color("cfdde6"), Color("e8eef2"), Color("6a8fc0")],
}


## Nothing to strike with for those who never do, whatever the script says.
static func get_weapon_kind(actor: ScreenplayActor) -> SideLook.Weapon:
	var kind := WEAPONS[actor.class_id]
	# A cane or a broom stands on the ground, which a rider cannot reach.
	if get_body(actor).is_harmless or (actor.is_mounted() and kind in [SideLook.Weapon.CANE, SideLook.Weapon.BROOM]):
		return SideLook.Weapon.NONE
	return kind


static func get_weapon(actor: ScreenplayActor) -> SideWeapon:
	return SideWeapon.get_weapon(get_weapon_kind(actor))


static func get_body(actor: ScreenplayActor) -> SideBody:
	return SideBodies.get_body(_get_kind(actor, _get_wardrobe(actor)))


# Who has a face of his own has a leading part's body too.
static func _get_kind(actor: ScreenplayActor, wardrobe: SideWardrobe) -> SideBodies.Kind:
	var visage := SideVisage.find(actor.visage_id)
	return SideBodies.get_lead(wardrobe.body) if visage != null and visage.fine != null else wardrobe.body


static func find_move(action_id: StringName, actor: ScreenplayActor) -> SideMoves.Move:
	return SideMoves.find(action_id, get_weapon(actor), get_body(actor))


static func make_look(actor: ScreenplayActor) -> SideLook:
	var wardrobe := _get_wardrobe(actor)
	var look := _dress(actor, wardrobe)
	look.body = _get_kind(actor, wardrobe)
	look.is_female = actor.gender == &"gender.female"
	look.race = RACES[actor.race_id]
	if look.race != SideLook.Race.HUMAN:
		_color_race(look.palette, RACE_COLORS[actor.race_id])
	_do_hair(look, actor, wardrobe)
	_put_hat(look, actor, wardrobe)
	look.has_flower = wardrobe.has_flower
	# Fur leaves no room for a beard.
	look.has_beard = (actor.has_beard or wardrobe.has_usual_beard) and not SideRace.has_fur(look.race)
	look.has_long_beard = look.has_beard and actor.has_long_beard
	look.has_beads = actor.has_beads
	for slot: StringName in actor.accessories:
		var worn := SideAccessory.find(actor.accessories[slot])
		var tone: Color = actor.accessory_colors.get(slot, ScreenplayActor.NO_COLOR)
		look.accessories.append(worn.dye(tone) if tone.a > 0.0 else worn)
	look.marks = SideMark.find_all(actor.marks)
	_give_visage(look, actor.visage_id)
	if actor.coat_color.a > 0.0:
		look.palette.dye_coat(actor.coat_color, look.is_modern())
		if look.costume != null:
			look.palette.dye(look.costume.accents)
	if actor.hair_color.a > 0.0:
		look.palette.dye_hair(actor.hair_color)
	if look.visage != null and look.visage.hair_accent.a > 0.0 and look.race == SideLook.Race.HUMAN:
		look.palette.colors[SidePalette.HAIR_ACCENT] = look.visage.hair_accent
	if actor.skin_color.a > 0.0:
		look.palette.tint_skin(actor.skin_color)
	if actor.eye_color.a > 0.0:
		look.palette.colors[SidePalette.IRIS] = actor.eye_color
	look.show_skin()
	if SideBodies.get_body(look.body).build != Vector3.ONE:
		look.palette.calm_shades(look.body == SideBodies.Kind.HERO)
	return look


# A person's own face brings its colours; the script's go over them, but
# for the second colour of the hair, which stays.
static func _give_visage(look: SideLook, visage_id: StringName) -> void:
	look.visage = SideVisage.find(visage_id)
	if look.visage == null or look.race != SideLook.Race.HUMAN:
		return
	if look.visage.skin.a > 0.0:
		look.palette.tint_skin(look.visage.skin)
	if look.visage.hair.a > 0.0:
		look.palette.dye_hair(look.visage.hair)
	if look.visage.ribbon.a > 0.0:
		look.palette.colors[SidePalette.RIBBON] = look.visage.ribbon
	if look.visage.iris.a > 0.0:
		look.palette.colors[SidePalette.IRIS] = look.visage.iris


static func _color_race(palette: SidePalette, colors: Array) -> void:
	palette.tint_skin(colors[0])
	palette.dye_hair(colors[1])
	palette.colors[SidePalette.IRIS] = colors[2]


# Who carries a shield and is given no clothes comes armoured.
static func _dress(actor: ScreenplayActor, wardrobe: SideWardrobe) -> SideLook:
	var has_color := actor.coat_color.a > 0.0
	var has_armor := actor.dress_id == &"build.armor" or _is_soldier(actor)
	var outfit := wardrobe.get_outfit(actor.dress_id)
	if has_armor:
		outfit = wardrobe.under_armor
	elif has_color and actor.dress_id == &"":
		outfit = wardrobe.coat
	# What a body's wardrobe has itself is better than a costume.
	var costume := SideCostume.find(actor.dress_id) if not wardrobe.dresses.has(actor.dress_id) else null
	if costume != null:
		outfit = costume.get_outfit(wardrobe.body)
	var look := SideLook.new(outfit, get_weapon_kind(actor))
	look.has_armor = has_armor
	look.palette.dye(wardrobe.dyes.get(outfit, {}))
	if costume != null:
		look.wear_costume(costume)
	if _is_soldier(actor) and wardrobe.body == SideBodies.Kind.WOMAN:
		look.palette.dye(SidePalette.SOLDIER_WOMAN)
	return look


static func _do_hair(look: SideLook, actor: ScreenplayActor, wardrobe: SideWardrobe) -> void:
	look.hair = wardrobe.get_hair(actor.hair_id)
	if actor.hair_id == &"":
		var is_modern := look.costume != null and look.costume.is_modern
		look.hair = wardrobe.outfit_hairs.get(SideLook.Outfit.MODERN if is_modern else look.outfit, look.hair)
	var is_cropped := look.costume != null and look.costume.is_modern and actor.gender == &"gender.male" and wardrobe.outfit_hairs.get(SideLook.Outfit.MODERN) == null
	var own := SideVisage.find(actor.visage_id)
	var usual: StringName = own.hairdo if own != null else (&"hair.side_part" if is_cropped else &"")
	look.wear_hairdo(actor.hair_id if actor.hair_id != &"" else usual)


static func _put_hat(look: SideLook, actor: ScreenplayActor, wardrobe: SideWardrobe) -> void:
	look.has_headband = actor.hat_id == &"hat.band"
	look.hat = HATS.get(actor.hat_id, SideLook.Hat.NONE)
	if actor.hat_id != &"" or actor.hair_id != &"":
		return
	if _is_soldier(actor):
		look.hat = SideLook.Hat.IRON
	elif look.costume != null and not look.is_female:
		look.hat = look.costume.usual_hat
	elif actor.body_id != &"" and not look.is_modern() and look.costume == null:
		look.hat = wardrobe.usual_hat


static func _is_soldier(actor: ScreenplayActor) -> bool:
	return SideLook.SHIELDS.has(get_weapon_kind(actor)) and actor.dress_id == &"" and actor.coat_color.a <= 0.0


# A man of no given type is slender: a swordsman when he is armed, but a
# mage is a scholar. Women are strong, stout or poor on one body, which
# only dresses differently.
static func _get_wardrobe(actor: ScreenplayActor) -> SideWardrobe:
	var type := actor.body_id
	if type == &"":
		type = &"body.scholar" if actor.class_id in [&"class.plain", &"class.mage", &"class.wand"] else &"body.swordsman"
	return SideWardrobe.get_wardrobe(type, actor.gender)
