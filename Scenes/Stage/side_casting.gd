class_name SideCasting
extends RefCounted
## Who of a screenplay's cast is played by the side-view rig, and dressed
## how: so far human women with a sword or bare hands, in a robe or in
## modern clothes. Everyone else keeps the board's figure.
## [codeblock]
## if SideCasting.fits(actor):
## 	figure = SideFigure.new(SideCasting.make_look(actor))
## [/codeblock]

const CLASSES: Array[StringName] = [&"class.sword", &"class.plain"]
const DRESSES: Array[StringName] = [&"", &"build.robe", &"build.modern"]
## By a screenplay's word for it. The rig's long hair is tied at the nape,
## so it is a ponytail too.
const HAIRS: Dictionary[StringName, SideLook.Hair] = {
	&"": SideLook.Hair.LONG, &"hair.long": SideLook.Hair.LONG, &"hair.tail": SideLook.Hair.LONG,
	&"hair.short": SideLook.Hair.SHORT, &"hair.bun": SideLook.Hair.BUN,
}
const HATS: Array[StringName] = [&"", &"hat.none"]


static func fits(actor: ScreenplayActor) -> bool:
	return actor.gender == &"gender.female" and actor.race_id == &"race.human" and not actor.has_beard and not actor.is_small \
		and CLASSES.has(actor.class_id) and DRESSES.has(actor.dress_id) and HAIRS.has(actor.hair_id) and HATS.has(actor.hat_id)


static func has_sword(actor: ScreenplayActor) -> bool:
	return actor.class_id == &"class.sword"


static func make_look(actor: ScreenplayActor) -> SideLook:
	var look := SideLook.new(
		SideLook.Outfit.MODERN if actor.dress_id == &"build.modern" else SideLook.Outfit.ROBE,
		SideLook.Weapon.SWORD if has_sword(actor) else SideLook.Weapon.NONE)
	look.hair = HAIRS[actor.hair_id]
	if actor.coat_color.a > 0.0:
		look.palette.dye_coat(actor.coat_color, look.is_modern())
	if actor.hair_color.a > 0.0:
		look.palette.dye_hair(actor.hair_color)
	if actor.skin_color.a > 0.0:
		look.palette.tint_skin(actor.skin_color)
	if actor.eye_color.a > 0.0:
		look.palette.colors[SidePalette.IRIS] = actor.eye_color
	return look
