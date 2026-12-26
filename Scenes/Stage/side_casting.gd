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
}

## What fits one type of body.
class Wardrobe:
	extends RefCounted
	var body: SideBodies.Kind
	var gender: StringName
	## By a script's word; &"" is what it wears when the script is silent.
	var dresses: Dictionary[StringName, SideLook.Outfit]
	var hairs: Dictionary[StringName, SideLook.Hair]
	var hats: Array[StringName] = [&"", &"hat.none"]
	## The hats of `hats` that are more than a headband.
	var hat_shapes: Dictionary[StringName, SideLook.Hat]
	## The hair that goes with an outfit when the script names none.
	var outfit_hairs: Dictionary[SideLook.Outfit, SideLook.Hair]
	## Worn instead of the usual when the script only gives a coat colour.
	var coat: SideLook.Outfit
	var takes_beard: bool = false
	var takes_beads: bool = false


## By a script's body word; &"" is anyone else.
static var _wardrobes: Dictionary[StringName, Wardrobe] = {&"": _make_womans(), &"body.fighter": _make_fighters(), &"body.stout": _make_stout()}


static func fits(actor: ScreenplayActor) -> bool:
	var wardrobe := _get_wardrobe(actor)
	return wardrobe != null and actor.gender == wardrobe.gender and actor.race_id == &"race.human" and not actor.is_small \
		and (wardrobe.takes_beard or not actor.has_beard) and (wardrobe.takes_beads or not actor.has_beads) \
		and WEAPONS.has(actor.class_id) and wardrobe.dresses.has(actor.dress_id) and wardrobe.hairs.has(actor.hair_id) and wardrobe.hats.has(actor.hat_id)


static func get_weapon(actor: ScreenplayActor) -> SideWeapon:
	return SideWeapon.get_weapon(WEAPONS[actor.class_id])


static func get_body(actor: ScreenplayActor) -> SideBody:
	return SideBodies.get_body(_get_wardrobe(actor).body)


static func find_move(action_id: StringName, actor: ScreenplayActor) -> SideMoves.Move:
	return SideMoves.find(action_id, get_weapon(actor), get_body(actor))


static func make_look(actor: ScreenplayActor) -> SideLook:
	var wardrobe := _get_wardrobe(actor)
	var has_color := actor.coat_color.a > 0.0
	var outfit := wardrobe.coat if has_color and actor.dress_id == &"" else wardrobe.dresses[actor.dress_id]
	var look := SideLook.new(outfit, WEAPONS[actor.class_id])
	look.body = wardrobe.body
	look.hair = wardrobe.hairs[actor.hair_id]
	if actor.hair_id == &"":
		look.hair = wardrobe.outfit_hairs.get(outfit, look.hair)
	look.hat = wardrobe.hat_shapes.get(actor.hat_id, SideLook.Hat.NONE)
	look.has_headband = actor.hat_id == &"hat.band" and look.hat == SideLook.Hat.NONE
	look.has_beard = actor.has_beard
	look.has_long_beard = actor.has_long_beard
	look.has_beads = actor.has_beads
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


static func _get_wardrobe(actor: ScreenplayActor) -> Wardrobe:
	return _wardrobes.get(actor.body_id)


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
	out.hat_shapes = {&"hat.band": SideLook.Hat.HEADCLOTH, &"hat.rich": SideLook.Hat.RICH_CAP}
	out.coat = SideLook.Outfit.PLAIN_COAT
	out.takes_beard = true
	out.takes_beads = true
	return out
