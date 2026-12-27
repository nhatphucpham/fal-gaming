class_name BeastCoats
extends RefCounted
## Every four-legged animal a script can cast: its kind and its colours. A
## new coat for a known kind is one entry here and a word in
## BeastCasting; see Docs/systems/beasts.md.
## [codeblock]
## var coat := BeastCoats.get_coat(&"white_tiger")
## [/codeblock]

const COATS: Dictionary[StringName, Dictionary] = {
	&"horse": {
		"kind_id": &"horse", "sock_from": 0.8,
		"base": Color("a4582f"), "shade": Color("7f3f2a"), "light": Color("c27743"), "far": Color("6b3527"), "far_shade": Color("542a24"), "hair": Color("2f2233"), "hair_shade": Color("241a2a"), "hair_light": Color("5a4660"), "muzzle": Color("7a4437"), "muzzle_shade": Color("5f3431"), "blaze": Color("f6ead6"), "crease": Color("7f3f2a"), "sock": Color("f6ead6"), "sock_shade": Color("d9c7b8"), "sock_far_shade": Color("b9a6a2"), "hoof": Color("4c3a3c"), "hoof_far": Color("3b2d33"),
	},
	&"white_horse": {
		"kind_id": &"horse",
		"base": Color("f3eee6"), "shade": Color("cbc3d0"), "light": Color("ffffff"), "far": Color("b3aabd"), "far_shade": Color("978ea6"), "hair": Color("d8d2e0"), "hair_shade": Color("b7afc6"), "hair_light": Color("ffffff"), "muzzle": Color("d8c4c4"), "muzzle_shade": Color("b79fa6"), "crease": Color("a9a0b6"), "hoof": Color("7d7180"), "hoof_far": Color("655a6b"), "hoof_rim": Color("a99daa"),
	},
	&"black_horse": {
		"kind_id": &"horse",
		"base": Color("3d3549"), "shade": Color("2b2437"), "light": Color("5b5170"), "far": Color("292234"), "far_shade": Color("1f1929"), "hair": Color("17121f"), "hair_shade": Color("17121f"), "hair_light": Color("4a4160"), "muzzle": Color("322b3d"), "muzzle_shade": Color("241d2f"), "crease": Color("211a2c"), "hoof": Color("6a5f6c"), "hoof_far": Color("50465a"),
	},
	&"buffalo": {
		"kind_id": &"buffalo", "sock_from": 0.76,
		"base": Color("6b6474"), "shade": Color("4d475a"), "light": Color("847c8c"), "far": Color("48425a"), "far_shade": Color("393349"), "hair": Color("2b2536"), "muzzle": Color("8d8590"), "muzzle_shade": Color("6f6776"), "horn": Color("574c55"), "horn_shade": Color("3f3643"), "sock": Color("a59b9b"), "sock_shade": Color("857b82"), "sock_far_shade": Color("675e6e"), "hoof": Color("3a3240"), "hoof_far": Color("2f2838"),
	},
	&"cow": {
		"kind_id": &"cow", "has_short_horns": true, "sock_from": 0.78,
		"base": Color("d3924e"), "shade": Color("ac6c3a"), "light": Color("e8b272"), "far": Color("935934"), "far_shade": Color("78462f"), "crease": Color("8d542f"), "hair": Color("4a2c2b"), "muzzle": Color("f0dcc0"), "muzzle_shade": Color("cfae94"), "horn": Color("e9ddc2"), "horn_shade": Color("b7a68c"), "sock": Color("f0dcc0"), "sock_shade": Color("cfb296"), "sock_far_shade": Color("a58570"), "hoof": Color("4c3a3c"), "hoof_far": Color("3b2d33"),
	},
	&"pig": {
		"kind_id": &"pig", "mark_id": &"patch",
		"base": Color("f0b9a8"), "shade": Color("d2908a"), "light": Color("fbd6c6"), "far": Color("b97b7c"), "far_shade": Color("9d6570"), "patch": Color("3b3344"), "ear": Color("4b4256"), "ear_inside": Color("2f2838"), "muzzle": Color("f7cdbd"), "blush": Color("e59a94"), "hoof": Color("5a4650"), "hoof_far": Color("473742"),
	},
	&"tiger": {
		"kind_id": &"tiger", "mark_id": &"tiger",
		"base": Color("ee9336"), "shade": Color("cc6d2b"), "light": Color("fbb45c"), "far": Color("a95a30"), "far_shade": Color("8c4730"), "belly": Color("fff3de"), "belly_shade": Color("dcc3b4"), "stripe": Color("2b1d2c"), "stripe_far": Color("241a2a"), "tail_tip": Color("2b1d2c"),
	},
	&"white_tiger": {
		"kind_id": &"tiger", "mark_id": &"tiger",
		"base": Color("f4f1f5"), "shade": Color("cdc6da"), "light": Color("ffffff"), "far": Color("aaa2bf"), "far_shade": Color("8f87a8"), "belly": Color("ffffff"), "belly_shade": Color("d9d3e4"), "stripe": Color("3a3350"), "stripe_far": Color("332c48"), "tail_tip": Color("3a3350"),
	},
	&"nine_tails": {
		"kind_id": &"nine_tails", "has_slit_eyes": true, "snout_thin": 1.2, "sock_from": 0.72,
		"base": Color("f7f4fc"), "shade": Color("c6c0de"), "light": Color("ffffff"), "far": Color("a29bc8"), "far_shade": Color("8a82b4"), "belly": Color("ffffff"), "belly_shade": Color("d3cde6"), "tail_tip": Color("b9b0e6"), "eye": Color("ffb52e"), "paint": Color("cf3a48"), "ear_inside": Color("e59aae"), "sock": Color("8d80b4"), "sock_shade": Color("6d5f92"), "sock_far_shade": Color("5b4f7e"),
	},
	&"fox": {
		"kind_id": &"fox", "has_dark_tail": true, "has_slit_eyes": true, "snout_thin": 1.2, "sock_from": 0.62,
		"base": Color("e2723a"), "shade": Color("b9512f"), "light": Color("f49a5c"), "far": Color("9c4330"), "far_shade": Color("80352d"), "belly": Color("fff1de"), "belly_shade": Color("dcbfae"), "tail_tip": Color("fff1de"), "eye": Color("f2c14a"), "ear_tip": Color("3a2430"), "ear_inside": Color("f3cdb0"), "sock": Color("4a2f3a"), "sock_shade": Color("372330"), "sock_far_shade": Color("2e1d29"),
	},
	&"wolf": {
		"kind_id": &"wolf", "mark_id": &"saddle", "has_dark_tail": true, "snout_length": 1.5,
		"base": Color("8a8794"), "shade": Color("66637a"), "light": Color("a9a6b2"), "far": Color("57546a"), "far_shade": Color("474458"), "belly": Color("dcd6d6"), "belly_shade": Color("b0a9b4"), "eye": Color("f2c14a"), "saddle": Color("5b586c"), "tail_tip": Color("4a475a"), "crown": Color("6b687c"), "ear_tip": Color("4a475a"),
	},
	&"dog": {
		"kind_id": &"dog", "ear_height": 20,
		"base": Color("dda052"), "shade": Color("b87a3f"), "light": Color("efbd77"), "far": Color("96613a"), "far_shade": Color("7d4e35"), "belly": Color("fbe7c6"), "belly_shade": Color("d8b893"), "mask": Color("6d4636"),
	},
	&"black_dog": {
		"kind_id": &"dog", "has_drooping_ears": true, "has_dark_tail": true,
		"base": Color("3f3848"), "shade": Color("2c2636"), "light": Color("5b5368"), "far": Color("29233a"), "far_shade": Color("201b2c"), "belly": Color("544b60"), "belly_shade": Color("3a3346"), "ear": Color("332c3d"), "ear_inside": Color("5b5368"), "eye": Color("c98a3c"), "brow": Color("b87a3f"),
	},
	&"cat": {
		"kind_id": &"cat", "mark_id": &"tabby",
		"base": Color("b99a72"), "shade": Color("92754f"), "light": Color("d2b48c"), "far": Color("7a6048"), "far_shade": Color("64503f"), "belly": Color("f6ead6"), "belly_shade": Color("cfbda6"), "stripe": Color("5f4738"), "stripe_far": Color("4b382f"), "tail_tip": Color("5f4738"),
	},
}

static var _coats: Dictionary[StringName, BeastCoat] = {}


static func get_coat(animal_id: StringName) -> BeastCoat:
	if not _coats.has(animal_id):
		assert(COATS.has(animal_id), "BeastCoats: there is no animal %s" % animal_id)
		_coats[animal_id] = BeastCoat.new(COATS[animal_id])
	return _coats[animal_id]
