class_name SideCasting
extends RefCounted
## Who of a screenplay's cast is played by the side-view rig, and dressed
## how. Each type of body has a wardrobe: which clothes, hair, hats and
## weapons are drawn for it, by the words of a script. Whoever asks for
## something else keeps the board's figure.
## [codeblock]
## if SideCasting.fits(actor):
## 	figure = SideFigure.new(SideCasting.make_look(actor))
## [/codeblock]

const WEAPONS: Dictionary[StringName, SideLook.Weapon] = {
	&"class.plain": SideLook.Weapon.NONE, &"class.sword": SideLook.Weapon.SWORD, &"class.spear": SideLook.Weapon.SPEAR,
	&"class.cane": SideLook.Weapon.CANE, &"class.broom": SideLook.Weapon.BROOM,
}

const HATS: Dictionary[StringName, SideLook.Hat] = {&"hat.scholar": SideLook.Hat.CAP, &"hat.turban": SideLook.Hat.TURBAN, &"hat.rich": SideLook.Hat.RICH_CAP, &"hat.kerchief": SideLook.Hat.KERCHIEF}


## What fits one type of body.
class Wardrobe:
	extends RefCounted
	var body: SideBodies.Kind
	var gender: StringName
	## By a script's word; &"" is what it wears when the script is silent.
	var dresses: Dictionary[StringName, SideLook.Outfit]
	var hairs: Dictionary[StringName, SideLook.Hair]
	var hats: Array[StringName] = [&"", &"hat.none"]
	## Worn when the script gives the body word and neither hat nor hair.
	var usual_hat: SideLook.Hat = SideLook.Hat.NONE
	## The hair that goes with an outfit when the script names none.
	var outfit_hairs: Dictionary[SideLook.Outfit, SideLook.Hair]
	## Worn instead of the usual when the script only gives a coat colour.
	var coat: SideLook.Outfit
	var takes_beard: bool = false
	var takes_beads: bool = false
	## Words that make others small only say again what it is.
	var takes_small: bool = false
	## Wears a flower in short hair.
	var has_flower: bool = false
	## Grown without being asked for.
	var has_usual_beard: bool = false
	## Colours of its own for an outfit, see SidePalette.dye.
	var dyes: Dictionary[SideLook.Outfit, Dictionary]


## By a script's body word; &"" is a woman. Where men and women of a body
## dress differently, the word is followed by the gender.
static var _wardrobes: Dictionary[StringName, Wardrobe] = {
	&"": _make_womans(), &"body.fighter": _make_fighters(), &"body.scholar": _make_scholars(), &"body.swordsman": _make_swordsmen(),
	&"body.child:gender.female": _make_girls(), &"body.child:gender.male": _make_boys(),
	&"body.stout": _make_stout(),
	&"body.poor": _make_paupers(),
	&"body.old_man": _make_old_men(), &"body.old_woman": _make_old_women(),
}


static func fits(actor: ScreenplayActor) -> bool:
	var wardrobe := _get_wardrobe(actor)
	return wardrobe != null and actor.gender == wardrobe.gender and actor.race_id == &"race.human" \
		and (wardrobe.takes_small or not actor.is_small) and (wardrobe.takes_beard or not actor.has_beard) and (wardrobe.takes_beads or not actor.has_beads) \
		and WEAPONS.has(actor.class_id) and wardrobe.dresses.has(actor.dress_id) and wardrobe.hairs.has(actor.hair_id) and wardrobe.hats.has(actor.hat_id)


static func get_weapon(actor: ScreenplayActor) -> SideWeapon:
	return SideWeapon.get_weapon(_get_weapon_kind(actor))


static func get_body(actor: ScreenplayActor) -> SideBody:
	return SideBodies.get_body(_get_wardrobe(actor).body)


static func find_move(action_id: StringName, actor: ScreenplayActor) -> SideMoves.Move:
	return SideMoves.find(action_id, get_weapon(actor), get_body(actor))


static func make_look(actor: ScreenplayActor) -> SideLook:
	var wardrobe := _get_wardrobe(actor)
	var has_color := actor.coat_color.a > 0.0
	var outfit := wardrobe.coat if has_color and actor.dress_id == &"" else wardrobe.dresses[actor.dress_id]
	var look := SideLook.new(outfit, _get_weapon_kind(actor))
	look.body = wardrobe.body
	look.hair = wardrobe.hairs[actor.hair_id]
	if actor.hair_id == &"":
		look.hair = wardrobe.outfit_hairs.get(outfit, look.hair)
	look.hat = HATS.get(actor.hat_id, SideLook.Hat.NONE)
	if actor.hat_id == &"" and actor.hair_id == &"" and actor.body_id != &"":
		look.hat = wardrobe.usual_hat
	look.has_flower = wardrobe.has_flower
	look.has_headband = actor.hat_id == &"hat.band"
	look.has_beard = actor.has_beard or wardrobe.has_usual_beard
	look.has_long_beard = actor.has_long_beard
	look.has_beads = actor.has_beads
	look.palette.dye(wardrobe.dyes.get(outfit, {}))
	if has_color:
		look.palette.dye_coat(actor.coat_color, look.is_modern())
	if actor.hair_color.a > 0.0:
		look.palette.dye_hair(actor.hair_color)
	if actor.skin_color.a > 0.0:
		look.palette.tint_skin(actor.skin_color)
	if actor.eye_color.a > 0.0:
		look.palette.colors[SidePalette.IRIS] = actor.eye_color
	return look


static func get_wardrobes() -> Array[Wardrobe]:
	return _wardrobes.values()


# A man of no given type is slender: a swordsman when he is armed. A woman
# called a swordsman or a scholar stays a woman.
static func _get_wardrobe(actor: ScreenplayActor) -> Wardrobe:
	var is_slender := actor.body_id in [&"", &"body.scholar", &"body.swordsman"]
	if is_slender and actor.gender == &"gender.female":
		return _wardrobes[&""]
	if actor.body_id == &"":
		return _wardrobes[&"body.scholar" if actor.class_id == &"class.plain" else &"body.swordsman"]
	if actor.body_id == &"body.elder":
		return _wardrobes[&"body.old_woman" if actor.gender == &"gender.female" else &"body.old_man"]
	return _wardrobes.get(StringName("%s:%s" % [actor.body_id, actor.gender]), _wardrobes.get(actor.body_id))


# Nothing to strike with for those who never do, whatever the script says.
static func _get_weapon_kind(actor: ScreenplayActor) -> SideLook.Weapon:
	return SideLook.Weapon.NONE if get_body(actor).is_harmless else WEAPONS[actor.class_id]


# The rig's long hair is tied at the nape, so it is a ponytail too.
static func _make_womans() -> Wardrobe:
	var out := Wardrobe.new()
	out.body = SideBodies.Kind.WOMAN
	out.gender = &"gender.female"
	out.dresses = {&"": SideLook.Outfit.ROBE, &"build.robe": SideLook.Outfit.ROBE, &"build.modern": SideLook.Outfit.MODERN}
	out.hairs = {
		&"": SideLook.Hair.LONG, &"hair.long": SideLook.Hair.LONG, &"hair.tail": SideLook.Hair.LONG,
		&"hair.short": SideLook.Hair.SHORT, &"hair.bun": SideLook.Hair.BUN,
	}
	out.coat = SideLook.Outfit.ROBE
	return out


static func _make_fighters() -> Wardrobe:
	var out := Wardrobe.new()
	out.body = SideBodies.Kind.FIGHTER
	out.gender = &"gender.male"
	out.dresses = {&"": SideLook.Outfit.BARE_CHEST, &"build.bare": SideLook.Outfit.BARE_CHEST, &"build.wrap": SideLook.Outfit.WRAP}
	out.hairs = {
		&"": SideLook.Hair.CROPPED, &"hair.short": SideLook.Hair.CROPPED, &"hair.wild": SideLook.Hair.CROPPED,
		&"hair.bun": SideLook.Hair.TOPKNOT, &"hair.bald": SideLook.Hair.SHAVED,
	}
	out.hats.append(&"hat.band")
	out.coat = SideLook.Outfit.WRAP
	out.takes_beard = true
	out.takes_beads = true
	return out


static func _make_scholars() -> Wardrobe:
	var out := Wardrobe.new()
	out.body = SideBodies.Kind.SCHOLAR
	out.gender = &"gender.male"
	out.dresses = {&"": SideLook.Outfit.GOWN, &"build.robe": SideLook.Outfit.GOWN, &"build.tunic": SideLook.Outfit.TUNIC}
	out.hairs = {
		&"": SideLook.Hair.TOPKNOT, &"hair.bun": SideLook.Hair.TOPKNOT, &"hair.long": SideLook.Hair.HALF_UP, &"hair.tail": SideLook.Hair.PONYTAIL,
		&"hair.short": SideLook.Hair.CROPPED, &"hair.wild": SideLook.Hair.CROPPED, &"hair.bald": SideLook.Hair.SHAVED,
	}
	out.hats.append_array([&"hat.scholar", &"hat.turban", &"hat.band"])
	out.usual_hat = SideLook.Hat.CAP
	out.coat = SideLook.Outfit.GOWN
	out.takes_beard = true
	return out


# The scholar's body in clothes to fight in.
static func _make_swordsmen() -> Wardrobe:
	var out := _make_scholars()
	out.dresses[&""] = SideLook.Outfit.TUNIC
	out.hairs[&""] = SideLook.Hair.PONYTAIL
	out.usual_hat = SideLook.Hat.NONE
	out.coat = SideLook.Outfit.TUNIC
	return out


static func _make_girls() -> Wardrobe:
	var out := _make_childrens()
	out.gender = &"gender.female"
	out.dresses = {&"": SideLook.Outfit.CHILD_COAT, &"build.robe": SideLook.Outfit.CHILD_COAT}
	out.hairs = {
		&"": SideLook.Hair.BUNS, &"hair.bun": SideLook.Hair.BUNS, &"hair.long": SideLook.Hair.BUNS, &"hair.tail": SideLook.Hair.BUNS,
		&"hair.short": SideLook.Hair.SHORT, &"hair.tuft": SideLook.Hair.TUFT,
	}
	out.coat = SideLook.Outfit.CHILD_COAT
	out.has_flower = true
	return out


static func _make_boys() -> Wardrobe:
	var out := _make_childrens()
	out.gender = &"gender.male"
	out.dresses = {&"": SideLook.Outfit.CHILD_SHIRT, &"build.robe": SideLook.Outfit.CHILD_COAT}
	out.hairs = {
		&"": SideLook.Hair.TUFT, &"hair.tuft": SideLook.Hair.TUFT, &"hair.short": SideLook.Hair.SHORT,
		&"hair.bun": SideLook.Hair.BUNS, &"hair.bald": SideLook.Hair.SHAVED,
	}
	out.coat = SideLook.Outfit.CHILD_SHIRT
	return out


static func _make_childrens() -> Wardrobe:
	var out := Wardrobe.new()
	out.body = SideBodies.Kind.CHILD
	out.takes_small = true
	return out


static func _make_stout() -> Wardrobe:
	var out := Wardrobe.new()
	out.body = SideBodies.Kind.STOUT
	out.gender = &"gender.male"
	out.dresses = {
		&"": SideLook.Outfit.APRON, &"build.apron": SideLook.Outfit.APRON, &"build.robe": SideLook.Outfit.PLAIN_COAT,
		&"build.silk": SideLook.Outfit.SILK, &"build.monk": SideLook.Outfit.KASAYA,
	}
	out.hairs = {
		&"": SideLook.Hair.TOPKNOT, &"hair.bun": SideLook.Hair.TOPKNOT, &"hair.short": SideLook.Hair.CROPPED, &"hair.bald": SideLook.Hair.SHAVED,
	}
	out.outfit_hairs = {SideLook.Outfit.KASAYA: SideLook.Hair.SHAVED}
	out.hats.append_array([&"hat.band", &"hat.rich"])
	out.coat = SideLook.Outfit.PLAIN_COAT
	out.takes_beard = true
	out.takes_beads = true
	return out


static func _make_paupers() -> Wardrobe:
	var out := Wardrobe.new()
	out.body = SideBodies.Kind.PAUPER
	out.gender = &"gender.male"
	out.dresses = {
		&"": SideLook.Outfit.RAGS, &"build.rags": SideLook.Outfit.RAGS, &"build.homespun": SideLook.Outfit.HOMESPUN,
		&"build.robe": SideLook.Outfit.GOWN, &"build.tunic": SideLook.Outfit.TUNIC,
	}
	out.hairs = {
		&"": SideLook.Hair.TOPKNOT, &"hair.bun": SideLook.Hair.TOPKNOT, &"hair.short": SideLook.Hair.CROPPED, &"hair.wild": SideLook.Hair.CROPPED,
		&"hair.long": SideLook.Hair.LONG, &"hair.tail": SideLook.Hair.LONG, &"hair.bald": SideLook.Hair.SHAVED,
	}
	out.hats.append(&"hat.band")
	out.coat = SideLook.Outfit.HOMESPUN
	out.takes_beard = true
	return out


static func _make_old_men() -> Wardrobe:
	var out := Wardrobe.new()
	out.body = SideBodies.Kind.OLD_MAN
	out.gender = &"gender.male"
	out.dresses = {&"": SideLook.Outfit.ELDER_COAT, &"build.tunic": SideLook.Outfit.ELDER_COAT, &"build.robe": SideLook.Outfit.ELDER_LONG_COAT}
	out.hairs = {
		&"": SideLook.Hair.TOPKNOT, &"hair.bun": SideLook.Hair.TOPKNOT, &"hair.long": SideLook.Hair.TOPKNOT,
		&"hair.short": SideLook.Hair.SHAVED, &"hair.bald": SideLook.Hair.SHAVED,
	}
	out.hats.append(&"hat.turban")
	out.coat = SideLook.Outfit.ELDER_COAT
	out.takes_beard = true
	out.has_usual_beard = true
	return out


static func _make_old_women() -> Wardrobe:
	var out := Wardrobe.new()
	out.body = SideBodies.Kind.OLD_WOMAN
	out.gender = &"gender.female"
	out.dresses = {&"": SideLook.Outfit.ELDER_COAT, &"build.tunic": SideLook.Outfit.ELDER_COAT, &"build.robe": SideLook.Outfit.ELDER_LONG_COAT}
	out.hairs = {&"": SideLook.Hair.BUN, &"hair.bun": SideLook.Hair.BUN, &"hair.long": SideLook.Hair.BUN}
	out.hats.append_array([&"hat.kerchief", &"hat.turban"])
	out.coat = SideLook.Outfit.ELDER_COAT
	out.dyes = SideElderColors.HERS
	return out
