class_name SideElderColors
extends RefCounted
## What the old couple's clothes are dyed in, by outfit: earth brown and
## indigo for him, plum and turmeric for her. White hair for both.

const _HIS_SHORT: Dictionary[int, Color] = {
	SidePalette.SKIN: Color("e3a87f"), SidePalette.SKIN_DARK: Color("b9745a"), SidePalette.SKIN_FAR: Color("c98f6d"),
	SidePalette.COAT: Color("8a6a4e"), SidePalette.COAT_DARK: Color("5f4538"), SidePalette.COAT_LIGHT: Color("ad8b69"), SidePalette.COAT_FAR: Color("735641"),
	SidePalette.GOLD: Color("e9d9b8"), SidePalette.WRAP: Color("f2e8d3"),
	SidePalette.PANTS: Color("ece2cf"), SidePalette.PANTS_DARK: Color("c4b1a4"), SidePalette.PANTS_FAR: Color("cbbcb0"), SidePalette.PANTS_FAR_DARK: Color("a89790"),
	SidePalette.SHOE: Color("4a3338"), SidePalette.SHOE_DARK: Color("33232b"), SidePalette.SOLE: Color("d8b98a"), SidePalette.SASH: Color("3f6670"), SidePalette.SASH_DARK: Color("2b4853"),
	SidePalette.HAIR: Color("eeebe6"), SidePalette.HAIR_LIGHT: Color("bdb6bb"), SidePalette.IRIS: Color("4a2f2a"), SidePalette.RIBBON: Color("8a5a35"),
	SidePalette.HAT: Color("26202a"), SidePalette.HAT_LIGHT: Color("5a4d5e"),
}
const _HIS_LONG: Dictionary[int, Color] = {
	SidePalette.SKIN: Color("d99a70"), SidePalette.SKIN_DARK: Color("ab6a4e"), SidePalette.SKIN_FAR: Color("bd835f"),
	SidePalette.COAT: Color("3f5f86"), SidePalette.COAT_DARK: Color("2a4163"), SidePalette.COAT_LIGHT: Color("6585ad"), SidePalette.COAT_FAR: Color("344f71"),
	SidePalette.GOLD: Color("d9c48c"), SidePalette.WRAP: Color("f4efe2"),
	SidePalette.PANTS: Color("f0e9da"), SidePalette.PANTS_DARK: Color("c7bab0"), SidePalette.PANTS_FAR: Color("cfc3b8"), SidePalette.PANTS_FAR_DARK: Color("aa9c98"),
	SidePalette.SHOE: Color("2f2a33"), SidePalette.SHOE_DARK: Color("211d26"), SidePalette.SOLE: Color("cfae7c"), SidePalette.SASH: Color("2c3f5b"), SidePalette.SASH_DARK: Color("1f2d44"),
	SidePalette.HAIR: Color("dcd9da"), SidePalette.HAIR_LIGHT: Color("a49fa8"), SidePalette.IRIS: Color("4a2f2a"), SidePalette.RIBBON: Color("8a5a35"),
	SidePalette.HAT: Color("26202a"), SidePalette.HAT_LIGHT: Color("5a4d5e"),
}
const _HER_SHORT: Dictionary[int, Color] = {
	SidePalette.SKIN: Color("eebb94"), SidePalette.SKIN_DARK: Color("c78368"), SidePalette.SKIN_FAR: Color("d6a07c"),
	SidePalette.COAT: Color("7d4a63"), SidePalette.COAT_DARK: Color("583048"), SidePalette.COAT_LIGHT: Color("a56d86"), SidePalette.COAT_FAR: Color("683c54"),
	SidePalette.GOLD: Color("e6c9a0"), SidePalette.WRAP: Color("f6ead6"),
	SidePalette.PANTS: Color("413741"), SidePalette.PANTS_DARK: Color("2b242f"), SidePalette.PANTS_FAR: Color("383039"), SidePalette.PANTS_FAR_DARK: Color("252029"),
	SidePalette.SHOE: Color("9a5b3c"), SidePalette.SHOE_DARK: Color("71402f"), SidePalette.SOLE: Color("e0c08e"), SidePalette.SASH: Color("4f8a72"), SidePalette.SASH_DARK: Color("356452"),
	SidePalette.HAIR: Color("e4e0e0"), SidePalette.HAIR_LIGHT: Color("ada5ae"), SidePalette.RIBBON: Color("2f9c86"), SidePalette.HAT: Color("3a2a33"), SidePalette.HAT_LIGHT: Color("6b5562"),
}
const _HER_LONG: Dictionary[int, Color] = {
	SidePalette.SKIN: Color("dfa27a"), SidePalette.SKIN_DARK: Color("b16f55"), SidePalette.SKIN_FAR: Color("c48b68"),
	SidePalette.COAT: Color("a9713d"), SidePalette.COAT_DARK: Color("7b4b2b"), SidePalette.COAT_LIGHT: Color("cb9761"), SidePalette.COAT_FAR: Color("8f5d33"),
	SidePalette.GOLD: Color("5c3626"), SidePalette.WRAP: Color("f3e2c4"),
	SidePalette.PANTS: Color("3a3a4a"), SidePalette.PANTS_DARK: Color("262735"), SidePalette.PANTS_FAR: Color("313140"), SidePalette.PANTS_FAR_DARK: Color("21222e"),
	SidePalette.SHOE: Color("5a4038"), SidePalette.SHOE_DARK: Color("402c29"), SidePalette.SOLE: Color("d6b482"), SidePalette.SASH: Color("a83b3f"), SidePalette.SASH_DARK: Color("782a34"),
	SidePalette.HAIR: Color("dedadc"), SidePalette.HAIR_LIGHT: Color("aaa3ab"), SidePalette.RIBBON: Color("2f9c86"), SidePalette.HAT: Color("3a2a33"), SidePalette.HAT_LIGHT: Color("6b5562"),
}
const HIS: Dictionary[SideLook.Outfit, Dictionary] = {SideLook.Outfit.ELDER_COAT: _HIS_SHORT, SideLook.Outfit.ELDER_LONG_COAT: _HIS_LONG}
## Worn over the outfit's own colours, which are his.
const HERS: Dictionary[SideLook.Outfit, Dictionary] = {SideLook.Outfit.ELDER_COAT: _HER_SHORT, SideLook.Outfit.ELDER_LONG_COAT: _HER_LONG}
