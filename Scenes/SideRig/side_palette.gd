class_name SidePalette
extends RefCounted
## The colours of a side-view figure, one per use. FAR names are the limb
## away from us, DARK the side away from the light, MID the leg behind seen
## from the front. Made from the few colours a script names; without them it
## is the reference look: red coat, cream trousers, dark hair.
## [codeblock]
## var palette := SidePalette.make_coat(Color("3a6ea5"))
## brush.fill(points, palette.colors[SidePalette.COAT])
## [/codeblock]

enum {
	SKIN, SKIN_DARK, SKIN_FAR, SKIN_SHADE, COAT, COAT_DARK, COAT_LIGHT, COAT_FAR, COAT_LIT, TAIL_FAR, GOLD, GOLD_SHADE,
	PANTS, PANTS_DARK, PANTS_FAR, PANTS_FAR_DARK, PANTS_MID, PANTS_MID_DARK, KNEE_SHADE, SEAM,
	BOOT, BOOT_DARK, BOOT_LIGHT, BOOT_FAR, BOOT_FAR_DARK, SHOE, SHOE_DARK, SHOE_FAR, SHOE_MID, SHOE_MID_DARK, SOLE, SOLE_FAR,
	SASH, SASH_DARK, SASH_SHADE, SASH_FAR, SASH_FOLD, HAIR, HAIR_LIGHT, IRIS, STEEL, STEEL_DARK, WOOD, RIBBON,
	SKIN_LIGHT, SKIN_MID, STUBBLE, WRAP, WRAP_DARK, KNOT, BEADS,
	TRIM, TRIM_LIGHT, LINING, JADE, GUARD, HAT, HAT_DARK, HAT_LIGHT, HAIR_ACCENT, COUNT,
}

const INK := Color("21162b")
const EYE_WHITE := Color("fffaf2")
const BLUSH := Color("ec5c5c")
## What skin turns towards in anger.
const FLUSH := Color("d3241c")
## The same in dread, and the lines that hang down the brow then.
const DREAD := Color("6a45a8")
const DREAD_LINE := Color("35205e")
const CAST := Color("210e32")
const MOUTH := Color("7c2233")
const TONGUE := Color("d9736f")
const TEAR := Color("a8dcf5")
const _REFERENCE: Dictionary[int, Color] = {
	SKIN: Color("f4c4a0"), SKIN_DARK: Color("d8906f"), SKIN_FAR: Color("dda184"), SKIN_SHADE: Color("cf8f78"),
	COAT: Color("cf3430"), COAT_DARK: Color("97203a"), COAT_LIGHT: Color("ec6a50"), COAT_FAR: Color("a92a35"), COAT_LIT: Color("ff8062"), TAIL_FAR: Color("b12b34"),
	GOLD: Color("f3c35a"), GOLD_SHADE: Color("b98f4c"),
	PANTS: Color("f1e6d6"), PANTS_DARK: Color("bfa9ae"), PANTS_FAR: Color("cdbcc0"), PANTS_FAR_DARK: Color("a08c9c"), PANTS_MID: Color("c9b4ba"), PANTS_MID_DARK: Color("9c8595"),
	KNEE_SHADE: Color("b7a0aa"), SEAM: Color("8d7683"),
	BOOT: Color("4b2f3f"), BOOT_DARK: Color("33202f"), BOOT_LIGHT: Color("6b4553"), BOOT_FAR: Color("3f2836"), BOOT_FAR_DARK: Color("2e1c2a"),
	SHOE: Color("94503f"), SHOE_DARK: Color("673338"), SHOE_FAR: Color("743f39"), SHOE_MID: Color("6c3936"), SHOE_MID_DARK: Color("4e2830"), SOLE: Color("dcb88e"), SOLE_FAR: Color("a98a72"),
	SASH: Color("34305e"), SASH_DARK: Color("25213f"), SASH_SHADE: Color("211d3b"), SASH_FAR: Color("211c40"), SASH_FOLD: Color("5f58a0"),
	HAIR: Color("2c2238"), HAIR_LIGHT: Color("5a4a72"), IRIS: Color("7a2f35"), STEEL: Color("eef4fb"), STEEL_DARK: Color("9fb2cf"), WOOD: Color("5a3340"), RIBBON: Color("ff7a4d"),
	SKIN_LIGHT: Color("ffe3cc"), SKIN_MID: Color("ecb592"), STUBBLE: Color("e2a784"), WRAP: Color("f3e8d6"), WRAP_DARK: Color("c3aeae"), KNOT: Color("f3c35a"), BEADS: Color("7d3b2a"),
	TRIM: Color("27406f"), TRIM_LIGHT: Color("4c6da6"), LINING: Color("fffaf0"), JADE: Color("5cc49a"), GUARD: Color("5a4256"),
	HAT: Color("2c3a63"), HAT_DARK: Color("1d2748"), HAT_LIGHT: Color("506399"),
}
## Cropped knit sweater with a coral hem, jeans, white sneakers.
const _MODERN: Dictionary[int, Color] = {
	COAT: Color("f4e4d0"), COAT_DARK: Color("cfa79b"), COAT_LIGHT: Color("fffaf1"), COAT_FAR: Color("dcc3b2"), COAT_LIT: Color("fffaf1"), GOLD: Color("ee6d5a"),
	SASH: Color("f4e4d0"), SASH_DARK: Color("cfa79b"), SASH_SHADE: Color("cfa79b"), SASH_FAR: Color("d2b6a8"),
	PANTS: Color("5476b5"), PANTS_DARK: Color("39508c"), PANTS_FAR: Color("415f99"), PANTS_FAR_DARK: Color("2f4377"), PANTS_MID: Color("46659f"), PANTS_MID_DARK: Color("2f4377"),
	KNEE_SHADE: Color("415f99"), SEAM: Color("33477c"), BOOT: Color("5476b5"), BOOT_DARK: Color("39508c"), BOOT_LIGHT: Color("5476b5"), BOOT_FAR: Color("415f99"), BOOT_FAR_DARK: Color("2f4377"),
	SHOE: Color("fdf8f0"), SHOE_DARK: Color("cbbccb"), SHOE_FAR: Color("ddd0d6"), SHOE_MID: Color("ddd0d6"), SHOE_MID_DARK: Color("b3a3b8"), SOLE: Color("ee6d5a"), SOLE_FAR: Color("b8554e"),
}
## Sun-tanned skin, ochre knee trousers, dark red sash.
const _BARE_CHEST: Dictionary[int, Color] = {
	PANTS: Color("dba04a"), PANTS_DARK: Color("a8662f"), SASH: Color("8f2b3d"), SASH_DARK: Color("5c1a33"), SASH_SHADE: Color("5c1a33"), SASH_FOLD: Color("c4596a"),
	HAIR: Color("2a2028"), HAIR_LIGHT: Color("5d4a55"), IRIS: Color("4a2c22"), RIBBON: Color("e8492f"),
}
const _WRAP: Dictionary[int, Color] = {
	COAT: Color("f0eadb"), COAT_DARK: Color("b7a9a8"), GOLD: Color("8c2f3a"), PANTS: Color("6f4a4a"), PANTS_DARK: Color("4b303a"), BOOT: Color("33262f"), BOOT_DARK: Color("221821"),
	SASH: Color("c23b3b"), SASH_DARK: Color("7f2436"), SASH_SHADE: Color("7f2436"), SASH_FOLD: Color("ec7a66"), WRAP: Color("d9b27a"), WRAP_DARK: Color("a77d4e"),
	HAIR: Color("2a2028"), HAIR_LIGHT: Color("5d4a55"), IRIS: Color("4a2c22"), RIBBON: Color("c23b3b"),
}
## Sky-blue gown with navy hems, pale trousers, cloth shoes.
const _GOWN: Dictionary[int, Color] = {
	SKIN: Color("ffdcbd"), SKIN_DARK: Color("e0a188"), SKIN_FAR: Color("efbd9f"),
	COAT: Color("8fc3e6"), COAT_DARK: Color("5f93c4"), COAT_LIGHT: Color("c3e3f5"), COAT_FAR: Color("74a9d2"),
	PANTS: Color("f4efe6"), PANTS_DARK: Color("cdc3cf"), PANTS_FAR: Color("d5cdd6"), PANTS_FAR_DARK: Color("b0a5b8"), SHOE: Color("2f3354"), SHOE_DARK: Color("1f2140"), SOLE: Color("f6efe0"),
	SASH: Color("27406f"), SASH_DARK: Color("192b50"), HAIR: Color("2a2433"), HAIR_LIGHT: Color("5f5873"), IRIS: Color("463049"), RIBBON: Color("3a4f84"), GOLD: Color("e9bd5b"),
}
## Jade-green coat with gold lines, red sash, leather boots.
const _TUNIC: Dictionary[int, Color] = {
	SKIN: Color("fbd0aa"), SKIN_DARK: Color("d9957a"), SKIN_FAR: Color("e6b08f"),
	COAT: Color("4d9088"), COAT_DARK: Color("2f6569"), COAT_LIGHT: Color("8cc4b4"), COAT_FAR: Color("3d7a77"), TRIM: Color("20404a"), TRIM_LIGHT: Color("c9a25a"), LINING: Color("f6efe0"),
	PANTS: Color("6a6480"), PANTS_DARK: Color("4c4766"), PANTS_FAR: Color("57516e"), PANTS_FAR_DARK: Color("3f3a57"), BOOT: Color("4a3a4e"), SHOE: Color("4a3a4e"), SHOE_DARK: Color("35293a"), SOLE: Color("c9b7a2"),
	SASH: Color("c9483f"), SASH_DARK: Color("8f2c33"), HAIR: Color("2f2833"), HAIR_LIGHT: Color("6d6070"), IRIS: Color("463049"), RIBBON: Color("c9483f"), GOLD: Color("d9a94e"), WOOD: Color("3a3350"),
}
## Children. Pink coat, cream trousers, teal sash.
const _CHILD_COAT: Dictionary[int, Color] = {
	SKIN: Color("ffd0a6"), SKIN_DARK: Color("e79a7c"), SKIN_FAR: Color("f0b48f"), COAT: Color("f27a92"), COAT_DARK: Color("c84d72"), COAT_LIGHT: Color("ffb0b8"), COAT_FAR: Color("d96081"), GOLD: Color("fff0d2"),
	PANTS: Color("fbe9cf"), PANTS_DARK: Color("e8c9bb"), PANTS_FAR: Color("d9bcc0"), PANTS_FAR_DARK: Color("bb9aa4"), SOLE: Color("f3d9a8"), SHOE: Color("8e3b5a"), SHOE_DARK: Color("6b2b48"),
	SASH: Color("2fa392"), SASH_DARK: Color("1d766f"), HAIR: Color("3b2438"), HAIR_LIGHT: Color("80546c"), RIBBON: Color("2fa392"), IRIS: Color("4e2a26"),
}
## Blue shirt, brown trousers, red sash, bare feet.
const _CHILD_SHIRT: Dictionary[int, Color] = {
	SKIN: Color("eeb383"), SKIN_DARK: Color("c97f5c"), SKIN_FAR: Color("d59a70"), COAT: Color("4c84c4"), COAT_DARK: Color("2f5a99"), COAT_LIGHT: Color("86b4e4"), COAT_FAR: Color("3b6cab"), GOLD: Color("ffe6ae"),
	PANTS: Color("8a6a55"), PANTS_DARK: Color("634537"), PANTS_FAR: Color("6f5243"), PANTS_FAR_DARK: Color("543a30"),
	SASH: Color("e2563d"), SASH_DARK: Color("a83a2c"), HAIR: Color("33262c"), HAIR_LIGHT: Color("75606a"), RIBBON: Color("e2563d"), IRIS: Color("4e2a26"),
}
## Blue coat with a cream border, apron, red sash and headcloth.
const _APRON: Dictionary[int, Color] = {
	SKIN: Color("f6bf94"), SKIN_DARK: Color("d98a68"), SKIN_FAR: Color("e0a47e"), COAT: Color("3d69b0"), COAT_DARK: Color("294a87"), COAT_LIGHT: Color("6f9ad6"),
	GOLD: Color("f6e3b8"), GOLD_SHADE: Color("e3c5a2"), WRAP: Color("fff1d4"), WRAP_DARK: Color("e3c5a2"), PANTS: Color("7a5a4c"), PANTS_DARK: Color("573c38"),
	BOOT: Color("4b2c30"), BOOT_DARK: Color("341d25"), SOLE: Color("e2c394"), SASH: Color("c9472f"), SASH_DARK: Color("92302a"),
	HAIR: Color("33222c"), HAIR_LIGHT: Color("6d5260"), IRIS: Color("4a2a22"), RIBBON: Color("c9472f"), KNOT: Color("34264a"),
}
## Purple silk with gold, dark trousers.
const _SILK: Dictionary[int, Color] = {
	SKIN: Color("fbcda6"), SKIN_DARK: Color("e0977a"), SKIN_FAR: Color("e8b38f"), COAT: Color("7d3b86"), COAT_DARK: Color("582661"), COAT_LIGHT: Color("ab6bb4"),
	GOLD: Color("f2bf4a"), GOLD_SHADE: Color("c78a2b"), PANTS: Color("463a63"), PANTS_DARK: Color("30264a"), BOOT: Color("2c2338"), BOOT_DARK: Color("1d1628"), SOLE: Color("fff1d4"),
	SASH: Color("f2bf4a"), SASH_DARK: Color("c78a2b"), HAIR: Color("4a3b3c"), HAIR_LIGHT: Color("8c7772"), RIBBON: Color("34264a"),
}
## A monk's orange robe (the coat) over brown sleeves (WRAP).
const _KASAYA: Dictionary[int, Color] = {
	SKIN: Color("e9ad7e"), SKIN_DARK: Color("c57d58"), SKIN_FAR: Color("d3966c"), COAT: Color("f08a2c"), COAT_DARK: Color("c2611f"), WRAP: Color("a86f3d"), WRAP_DARK: Color("7e4d2b"),
	GOLD: Color("7e4d2b"), GOLD_SHADE: Color("7e4d2b"), PANTS: Color("8b7a62"), PANTS_DARK: Color("665745"), BOOT: Color("5b4638"), BOOT_DARK: Color("403029"), SOLE: Color("e8d3aa"),
	SASH: Color("7e4d2b"), SASH_DARK: Color("5b351f"), RIBBON: Color("7e4d2b"), BEADS: Color("5a2f22"),
}
## Washed-out blue shirt, straw belt and sandals; hair without gloss.
const _RAGS: Dictionary[int, Color] = {
	SKIN: Color("dba984"), SKIN_DARK: Color("a86f55"), SKIN_FAR: Color("bd8a6c"), SKIN_SHADE: Color("b67d62"), SKIN_LIGHT: Color("f0c9a6"), SKIN_MID: Color("cb987a"), STUBBLE: Color("b98d74"),
	COAT: Color("7f93a6"), COAT_DARK: Color("54657c"), COAT_FAR: Color("66798e"), COAT_LIGHT: Color("a9bac6"), COAT_LIT: Color("a9bac6"), TAIL_FAR: Color("66798e"),
	PANTS: Color("a08a6e"), PANTS_DARK: Color("6e5a4a"), PANTS_FAR: Color("83705b"), PANTS_FAR_DARK: Color("5b4a41"),
	SASH: Color("e2c480"), SASH_DARK: Color("a5813f"), SASH_SHADE: Color("a5813f"), SASH_FAR: Color("a5813f"), SASH_FOLD: Color("f0dba6"),
	SOLE: Color("e0c07c"), SOLE_FAR: Color("a9843f"), HAIR: Color("37292d"), HAIR_LIGHT: Color("77636a"), IRIS: Color("4a2c22"), RIBBON: Color("8d5648"),
}
## What homespun has of its own: undyed brown.
const _HOMESPUN: Dictionary[int, Color] = {
	COAT: Color("a87f5a"), COAT_DARK: Color("745040"), COAT_FAR: Color("8b674c"), COAT_LIGHT: Color("cda67c"), COAT_LIT: Color("cda67c"), TAIL_FAR: Color("8b674c"),
	PANTS: Color("6b5a55"), PANTS_DARK: Color("483a3d"), PANTS_FAR: Color("574848"), PANTS_FAR_DARK: Color("3c3035"),
}
## A poor woman's robe: undyed, washed thin, a rope for a sash.
const THREADBARE: Dictionary[int, Color] = {
	COAT: Color("b49a7c"), COAT_DARK: Color("7d6555"), COAT_FAR: Color("97806a"), COAT_LIGHT: Color("d3bd9f"), COAT_LIT: Color("d3bd9f"), TAIL_FAR: Color("97806a"),
	SASH: Color("6b5a55"), SASH_DARK: Color("483a3d"), SASH_SHADE: Color("483a3d"), SASH_FAR: Color("483a3d"), SASH_FOLD: Color("8d7a70"), GOLD: Color("8d7058"), RIBBON: Color("8d5648"), TRIM: Color("6b5a55"),
}
## Under a woman's armour: blue coat, dark trousers, red sash.
const SOLDIER_WOMAN: Dictionary[int, Color] = {
	COAT: Color("4a7fc0"), COAT_DARK: Color("2f5590"), COAT_LIGHT: Color("8db8e6"), COAT_FAR: Color("3a68a4"), COAT_LIT: Color("8db8e6"), TAIL_FAR: Color("3a68a4"), TRIM: Color("22325a"),
	PANTS: Color("5b5478"), PANTS_DARK: Color("40395c"), PANTS_FAR: Color("4a4466"), PANTS_FAR_DARK: Color("353050"), PANTS_MID: Color("4a4466"), PANTS_MID_DARK: Color("353050"), KNEE_SHADE: Color("4a4466"), SEAM: Color("353050"),
	SASH: Color("c9483f"), SASH_DARK: Color("8f2c33"), SASH_SHADE: Color("8f2c33"), SASH_FAR: Color("8f2c33"), SASH_FOLD: Color("e0836c"), RIBBON: Color("c9483f"), GUARD: Color("4b2f3f"),
}
const _TANNED: Dictionary[int, Color] = {
	SKIN: Color("e6a77c"), SKIN_DARK: Color("b96f52"), SKIN_FAR: Color("c88b67"), SKIN_SHADE: Color("c47a5d"), SKIN_LIGHT: Color("f6d3b4"),
	SKIN_MID: Color("d99770"), STUBBLE: Color("c98f70"),
}
## Skin colours besides the skin itself, by how much of it is left.
const _SKIN_TONES: Dictionary[int, Color] = {
	SKIN_DARK: Color(0.885, 0.735, 0.694), SKIN_FAR: Color(0.906, 0.82, 0.825), SKIN_SHADE: Color(0.848, 0.73, 0.75),
	SKIN_MID: Color(0.945, 0.906, 0.904), STUBBLE: Color(0.874, 0.856, 0.903),
}
## Families of colours made from one, for `add_tones`: how much light is left.
const TROUSER_TONES: Dictionary[int, float] = {PANTS: 1.0, PANTS_DARK: 0.74, PANTS_FAR: 0.83, PANTS_FAR_DARK: 0.66, PANTS_MID: 0.82, PANTS_MID_DARK: 0.64, KNEE_SHADE: 0.8, SEAM: 0.6}
const SHOE_TONES: Dictionary[int, float] = {SHOE: 1.0, SHOE_DARK: 0.72, SHOE_FAR: 0.82, SHOE_MID: 0.8, SHOE_MID_DARK: 0.62}
const BOOT_TONES: Dictionary[int, float] = {BOOT: 1.0, BOOT_DARK: 0.7, BOOT_LIGHT: 1.3, BOOT_FAR: 0.84, BOOT_FAR_DARK: 0.62, GUARD: 1.15}
const SASH_TONES: Dictionary[int, float] = {SASH: 1.0, SASH_DARK: 0.7, SASH_SHADE: 0.64, SASH_FAR: 0.74, SASH_FOLD: 1.4, KNOT: 1.0}
## Skin where a coat or trousers would be, for `show_skin`.
const CHEST_SKIN: Dictionary[int, int] = {COAT: SKIN, COAT_DARK: SKIN_DARK, COAT_LIGHT: SKIN_LIGHT, COAT_LIT: SKIN_LIGHT, COAT_FAR: SKIN_FAR, TAIL_FAR: SKIN_FAR}
const LEG_SKIN: Dictionary[int, int] = {PANTS: SKIN, PANTS_DARK: SKIN_DARK, PANTS_FAR: SKIN_FAR, PANTS_FAR_DARK: SKIN_SHADE, PANTS_MID: SKIN_FAR, PANTS_MID_DARK: SKIN_SHADE, KNEE_SHADE: SKIN_FAR, SEAM: SKIN_DARK}
const _SHADE := Color("4a0848")
const _WARM_LIGHT := Color("ffcf96")
const _MOONLIGHT := Color("c4d6f6")
## Drawn alike in an afterimage, which has no shading.
const _PLAIN: Dictionary[int, int] = {
	SKIN_DARK: SKIN, SKIN_FAR: SKIN, SKIN_SHADE: SKIN, COAT_DARK: COAT, COAT_FAR: COAT, TAIL_FAR: COAT, COAT_LIT: COAT, GOLD_SHADE: GOLD,
	PANTS_DARK: PANTS, PANTS_FAR: PANTS, PANTS_FAR_DARK: PANTS, PANTS_MID: PANTS, PANTS_MID_DARK: PANTS, KNEE_SHADE: PANTS,
	BOOT_DARK: BOOT, BOOT_LIGHT: BOOT, BOOT_FAR: BOOT, BOOT_FAR_DARK: BOOT, SHOE_DARK: SHOE, SHOE_FAR: SHOE, SHOE_MID: SHOE, SHOE_MID_DARK: SHOE,
	SOLE: SHOE, SOLE_FAR: SHOE, SASH_DARK: SASH, SASH_SHADE: SASH, SASH_FAR: SASH, HAIR_LIGHT: HAIR, STEEL_DARK: STEEL,
	SKIN_LIGHT: SKIN, SKIN_MID: SKIN, STUBBLE: SKIN, WRAP_DARK: WRAP, HAT_DARK: HAT, HAT_LIGHT: HAT,
}
const _DARK_LUMINANCE: float = 0.16

var colors := PackedColorArray()


func _init(outfit: SideLook.Outfit = SideLook.Outfit.ROBE) -> void:
	colors.resize(COUNT)
	for id: int in _REFERENCE:
		colors[id] = _REFERENCE[id]
	var presets: Dictionary[SideLook.Outfit, Dictionary] = {
		SideLook.Outfit.MODERN: _MODERN, SideLook.Outfit.BARE_CHEST: _BARE_CHEST, SideLook.Outfit.WRAP: _WRAP,
		SideLook.Outfit.GOWN: _GOWN, SideLook.Outfit.TUNIC: _TUNIC,
		SideLook.Outfit.CHILD_COAT: _CHILD_COAT, SideLook.Outfit.CHILD_SHIRT: _CHILD_SHIRT,
		SideLook.Outfit.APRON: _APRON, SideLook.Outfit.PLAIN_COAT: _APRON, SideLook.Outfit.SILK: _APRON.merged(_SILK, true), SideLook.Outfit.KASAYA: _APRON.merged(_KASAYA, true),
		SideLook.Outfit.RAGS: _RAGS, SideLook.Outfit.HOMESPUN: _RAGS.merged(_HOMESPUN, true),
	}
	presets.merge(SideElderColors.HIS)
	var preset: Dictionary = presets.get(outfit, {})
	if outfit == SideLook.Outfit.BARE_CHEST or outfit == SideLook.Outfit.WRAP:
		preset = preset.merged(_TANNED)
	dye(preset)
	colors[HAIR_ACCENT] = colors[HAIR_LIGHT]


## Takes over every colour `table` names, by its use.
func dye(table: Dictionary) -> void:
	for id: int in table:
		colors[id] = table[id]


## Clothes that `table` names take the colours of the skin.
func show_skin(table: Dictionary[int, int]) -> void:
	for id: int in table:
		colors[id] = colors[table[id]]


## A coat of another colour, with its own shade, light and far side.
func dye_coat(coat: Color, is_modern: bool) -> void:
	# Light cloth needs less purple in its shade.
	var depth := 1.0 - 0.4 * coat.get_luminance()
	colors[COAT] = coat
	colors[COAT_DARK] = coat.lerp(_SHADE, 0.42 * depth)
	colors[COAT_FAR] = coat.lerp(_SHADE, 0.28 * depth)
	colors[TAIL_FAR] = coat.lerp(_SHADE, 0.22 * depth)
	colors[COAT_LIGHT] = coat.lerp(_WARM_LIGHT, 0.36)
	colors[COAT_LIT] = coat.lerp(_WARM_LIGHT, 0.55)
	colors[TRIM] = coat.lerp(Color("1d1838"), 0.72)
	if is_modern:
		for id: int in [SASH, SASH_DARK, SASH_SHADE, SASH_FAR]:
			colors[id] = colors[{SASH: COAT, SASH_DARK: COAT_DARK, SASH_SHADE: COAT_DARK, SASH_FAR: COAT_FAR}[id]]
	elif coat.get_luminance() < _DARK_LUMINANCE:
		# A dark sash and dark hems would vanish on a dark coat.
		colors[TRIM] = Color("c9a25a")
		colors[SASH] = Color("8c3140")
		colors[SASH_DARK] = Color("64203a")
		colors[SASH_SHADE] = Color("5a1c36")
		colors[SASH_FAR] = Color("64203a")
		colors[SASH_FOLD] = Color("c06a6a")


## Adds a family of tones of `color` to `table`, darker ones towards violet.
static func add_tones(table: Dictionary, family: Dictionary[int, float], color: Color) -> void:
	const VIOLET := Color("3a2350")
	for id: int in family:
		var light := family[id]
		table[id] = color.lerp(VIOLET, (1.0 - light) * 0.9) if light <= 1.0 else color.lerp(_WARM_LIGHT, light - 1.0)


func dye_hair(hair: Color) -> void:
	colors[HAIR] = hair
	colors[HAIR_LIGHT] = hair.lerp(Color("b9a4d8"), 0.32)
	colors[HAIR_ACCENT] = colors[HAIR_LIGHT]


## Warm skin has reddish shades; stone and scales have plain ones.
func tint_skin(skin: Color) -> void:
	const WARM: float = 0.25
	var warmth := clampf((skin.r - skin.b) / WARM, 0.0, 1.0)
	colors[SKIN] = skin
	for id: int in _SKIN_TONES:
		var tone := _SKIN_TONES[id]
		var plain := Color.WHITE * tone.get_luminance()
		plain.a = 1.0
		colors[id] = skin * plain.lerp(tone, warmth)
	colors[SKIN_LIGHT] = skin.lerp(Color.WHITE, 0.42)


## Few colours, faded towards moonlight by `fade`: an afterimage.
func make_faded(fade: float) -> SidePalette:
	var out := SidePalette.new()
	for id: int in COUNT:
		out.colors[id] = colors[_PLAIN.get(id, id)].lerp(_MOONLIGHT, fade)
	return out


## Shades of the coat nearer to its own hue, for large quiet areas.
## `is_man`: quieter still, his sash too.
func calm_shades(is_man: bool = false) -> void:
	const TROUSERS: Array[int] = [PANTS, PANTS_DARK, PANTS_FAR, PANTS_FAR_DARK]
	const SASHES: Array[int] = [SASH, SASH_DARK, SASH_SHADE, SASH_FAR, SASH_FOLD]
	var share := 0.9 if is_man else 0.55
	for shade: Vector2 in [Vector2(COAT_DARK, 0.26), Vector2(COAT_FAR, 0.2), Vector2(TAIL_FAR, 0.13)]:
		colors[int(shade.x)] = colors[int(shade.x)].lerp(colors[COAT].darkened(shade.y), share)
	if is_man:
		for place: int in TROUSERS:
			colors[place] = colors[place].lerp(colors[COAT_DARK], 0.35)
		for place: int in SASHES:
			colors[place] = colors[place].lerp(colors[COAT_DARK], 0.3)
