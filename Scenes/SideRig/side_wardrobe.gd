class_name SideWardrobe
extends RefCounted
## What fits one type of body in a screenplay, by the words of its script.
## Clothes that only one gender or body has are the parser's to refuse.
## [codeblock]
## var wardrobe := SideWardrobe.get_wardrobe(&"body.stout", &"gender.male")
## look.hair = wardrobe.get_hair(&"hair.bun")
## [/codeblock]

var body: SideBodies.Kind
## By a script's word; &"" is what it wears when the script is silent.
var dresses: Dictionary[StringName, SideLook.Outfit]
var hairs: Dictionary[StringName, SideLook.Hair]
## Worn when the script gives the body word and neither hat nor hair.
var usual_hat: SideLook.Hat = SideLook.Hat.NONE
## The hair that goes with an outfit when the script names none.
var outfit_hairs: Dictionary[SideLook.Outfit, SideLook.Hair]
## Worn instead of the usual when the script only gives a coat colour.
var coat: SideLook.Outfit
var under_armor: SideLook.Outfit
## Wears a flower in short hair.
var has_flower: bool = false
## Grown without being asked for.
var has_usual_beard: bool = false
## Colours of its own for an outfit, see SidePalette.dye.
var dyes: Dictionary[SideLook.Outfit, Dictionary]

## By a script's body word and gender.
static var _wardrobes: Dictionary[StringName, SideWardrobe] = _make_all()


static func get_wardrobe(type: StringName, gender: StringName) -> SideWardrobe:
	return _wardrobes[StringName("%s:%s" % [type, gender])]


static func get_wardrobes() -> Array[SideWardrobe]:
	return _wardrobes.values()


func get_outfit(dress_id: StringName) -> SideLook.Outfit:
	return dresses.get(dress_id, dresses[&""])


func get_hair(hair_id: StringName) -> SideLook.Hair:
	return hairs.get(hair_id, hairs[&""])


static func _make_all() -> Dictionary[StringName, SideWardrobe]:
	var woman := _make_womans()
	return {
		&"body.scholar:gender.female": woman, &"body.swordsman:gender.female": woman, &"body.fighter:gender.female": woman,
		&"body.stout:gender.female": woman, &"body.poor:gender.female": _make_poor_womans(),
		&"body.scholar:gender.male": _make_scholars(), &"body.swordsman:gender.male": _make_swordsmen(), &"body.fighter:gender.male": _make_fighters(),
		&"body.stout:gender.male": _make_stout(), &"body.poor:gender.male": _make_paupers(),
		&"body.child:gender.female": _make_girls(), &"body.child:gender.male": _make_boys(),
		&"body.elder:gender.female": _make_old_women(), &"body.elder:gender.male": _make_old_men(),
	}


# The rig's long hair is tied at the nape, so it is a ponytail too.
static func _make_womans() -> SideWardrobe:
	var out := SideWardrobe.new()
	out.body = SideBodies.Kind.WOMAN
	out.under_armor = SideLook.Outfit.ROBE
	out.dresses = {&"": SideLook.Outfit.ROBE, &"build.robe": SideLook.Outfit.ROBE, &"build.modern": SideLook.Outfit.MODERN}
	out.hairs = {
		&"": SideLook.Hair.LONG, &"hair.long": SideLook.Hair.LONG, &"hair.tail": SideLook.Hair.LONG,
		&"hair.short": SideLook.Hair.SHORT, &"hair.bun": SideLook.Hair.BUN, &"hair.bald": SideLook.Hair.SHAVED,
	}
	out.coat = SideLook.Outfit.ROBE
	return out


# The same robe, of undyed cloth that was washed too often.
static func _make_poor_womans() -> SideWardrobe:
	var out := _make_womans()
	out.dyes = {SideLook.Outfit.ROBE: SidePalette.THREADBARE}
	return out


static func _make_fighters() -> SideWardrobe:
	var out := SideWardrobe.new()
	out.body = SideBodies.Kind.FIGHTER
	out.under_armor = SideLook.Outfit.WRAP
	out.dresses = {&"": SideLook.Outfit.BARE_CHEST, &"build.bare": SideLook.Outfit.BARE_CHEST, &"build.wrap": SideLook.Outfit.WRAP}
	out.hairs = {
		&"": SideLook.Hair.CROPPED, &"hair.short": SideLook.Hair.CROPPED, &"hair.wild": SideLook.Hair.CROPPED,
		&"hair.bun": SideLook.Hair.TOPKNOT, &"hair.bald": SideLook.Hair.SHAVED,
	}
	out.coat = SideLook.Outfit.WRAP
	return out


static func _make_scholars() -> SideWardrobe:
	var out := SideWardrobe.new()
	out.body = SideBodies.Kind.SCHOLAR
	out.under_armor = SideLook.Outfit.TUNIC
	out.dresses = {&"": SideLook.Outfit.GOWN, &"build.robe": SideLook.Outfit.GOWN, &"build.tunic": SideLook.Outfit.TUNIC, &"build.modern": SideLook.Outfit.MODERN}
	out.hairs = {
		&"": SideLook.Hair.TOPKNOT, &"hair.bun": SideLook.Hair.TOPKNOT, &"hair.long": SideLook.Hair.HALF_UP, &"hair.tail": SideLook.Hair.PONYTAIL,
		&"hair.short": SideLook.Hair.CROPPED, &"hair.wild": SideLook.Hair.CROPPED, &"hair.bald": SideLook.Hair.SHAVED,
	}
	out.outfit_hairs = {SideLook.Outfit.MODERN: SideLook.Hair.CROPPED}
	out.usual_hat = SideLook.Hat.CAP
	out.coat = SideLook.Outfit.GOWN
	return out


# The scholar's body in clothes to fight in.
static func _make_swordsmen() -> SideWardrobe:
	var out := _make_scholars()
	out.dresses[&""] = SideLook.Outfit.TUNIC
	out.hairs[&""] = SideLook.Hair.PONYTAIL
	out.usual_hat = SideLook.Hat.NONE
	out.coat = SideLook.Outfit.TUNIC
	return out


static func _make_girls() -> SideWardrobe:
	var out := _make_childrens()
	out.dresses = {&"": SideLook.Outfit.CHILD_COAT, &"build.robe": SideLook.Outfit.CHILD_COAT}
	out.hairs = {
		&"": SideLook.Hair.BUNS, &"hair.bun": SideLook.Hair.BUNS, &"hair.long": SideLook.Hair.BUNS, &"hair.tail": SideLook.Hair.BUNS,
		&"hair.short": SideLook.Hair.SHORT, &"hair.tuft": SideLook.Hair.TUFT,
	}
	out.coat = SideLook.Outfit.CHILD_COAT
	out.has_flower = true
	return out


static func _make_boys() -> SideWardrobe:
	var out := _make_childrens()
	out.dresses = {&"": SideLook.Outfit.CHILD_SHIRT, &"build.robe": SideLook.Outfit.CHILD_COAT}
	out.hairs = {
		&"": SideLook.Hair.TUFT, &"hair.tuft": SideLook.Hair.TUFT, &"hair.short": SideLook.Hair.SHORT,
		&"hair.bun": SideLook.Hair.BUNS, &"hair.bald": SideLook.Hair.SHAVED,
	}
	out.coat = SideLook.Outfit.CHILD_SHIRT
	return out


static func _make_childrens() -> SideWardrobe:
	var out := SideWardrobe.new()
	out.body = SideBodies.Kind.CHILD
	out.under_armor = SideLook.Outfit.CHILD_SHIRT
	return out


static func _make_stout() -> SideWardrobe:
	var out := SideWardrobe.new()
	out.body = SideBodies.Kind.STOUT
	out.under_armor = SideLook.Outfit.PLAIN_COAT
	out.dresses = {
		&"": SideLook.Outfit.APRON, &"build.apron": SideLook.Outfit.APRON, &"build.robe": SideLook.Outfit.PLAIN_COAT,
		&"build.silk": SideLook.Outfit.SILK, &"build.monk": SideLook.Outfit.KASAYA,
	}
	out.hairs = {
		&"": SideLook.Hair.TOPKNOT, &"hair.bun": SideLook.Hair.TOPKNOT, &"hair.short": SideLook.Hair.CROPPED, &"hair.bald": SideLook.Hair.SHAVED,
	}
	out.outfit_hairs = {SideLook.Outfit.KASAYA: SideLook.Hair.SHAVED}
	out.coat = SideLook.Outfit.PLAIN_COAT
	return out


static func _make_paupers() -> SideWardrobe:
	var out := SideWardrobe.new()
	out.body = SideBodies.Kind.PAUPER
	out.under_armor = SideLook.Outfit.TUNIC
	out.dresses = {
		&"": SideLook.Outfit.RAGS, &"build.rags": SideLook.Outfit.RAGS, &"build.homespun": SideLook.Outfit.HOMESPUN,
		&"build.robe": SideLook.Outfit.GOWN, &"build.tunic": SideLook.Outfit.TUNIC,
	}
	out.hairs = {
		&"": SideLook.Hair.TOPKNOT, &"hair.bun": SideLook.Hair.TOPKNOT, &"hair.short": SideLook.Hair.CROPPED, &"hair.wild": SideLook.Hair.CROPPED,
		&"hair.long": SideLook.Hair.LONG, &"hair.tail": SideLook.Hair.LONG, &"hair.bald": SideLook.Hair.SHAVED,
	}
	out.coat = SideLook.Outfit.HOMESPUN
	return out


static func _make_old_men() -> SideWardrobe:
	var out := SideWardrobe.new()
	out.body = SideBodies.Kind.OLD_MAN
	out.under_armor = SideLook.Outfit.ELDER_COAT
	out.dresses = {&"": SideLook.Outfit.ELDER_COAT, &"build.tunic": SideLook.Outfit.ELDER_COAT, &"build.robe": SideLook.Outfit.ELDER_LONG_COAT}
	out.hairs = {
		&"": SideLook.Hair.TOPKNOT, &"hair.bun": SideLook.Hair.TOPKNOT, &"hair.long": SideLook.Hair.TOPKNOT,
		&"hair.short": SideLook.Hair.SHAVED, &"hair.bald": SideLook.Hair.SHAVED,
	}
	out.coat = SideLook.Outfit.ELDER_COAT
	out.has_usual_beard = true
	return out


static func _make_old_women() -> SideWardrobe:
	var out := SideWardrobe.new()
	out.body = SideBodies.Kind.OLD_WOMAN
	out.under_armor = SideLook.Outfit.ELDER_COAT
	out.dresses = {&"": SideLook.Outfit.ELDER_COAT, &"build.tunic": SideLook.Outfit.ELDER_COAT, &"build.robe": SideLook.Outfit.ELDER_LONG_COAT}
	out.hairs = {&"": SideLook.Hair.BUN, &"hair.bun": SideLook.Hair.BUN, &"hair.long": SideLook.Hair.BUN}
	out.coat = SideLook.Outfit.ELDER_COAT
	out.dyes = SideElderColors.HERS
	return out
