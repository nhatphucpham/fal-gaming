class_name BirdCoats
extends RefCounted
## Every bird a script can cast: its kind and its colours, like BeastCoats.
## [codeblock]
## var coat := BirdCoats.get_coat(&"white_duck")
## [/codeblock]

const COATS: Dictionary[StringName, Dictionary] = {
	&"rooster": {
		"kind_id": &"rooster", "has_big_comb": true, "has_hackle": true, "has_spur": true, "has_saddle": true,
		"red_shade": Color("a82738"), "red_light": Color("f2706a"), "neck_middle": Color("e08a35"), "beak_light": Color("fbe3a4"), "leg_line": Color("b57e3a"), "wing_tip": Color("5a2a2e"), "wing_edge": Color("5f2230"), "thigh_line": Color("99444a"), "scale": Color("7d3340"), "shine": Color("f8c470"), "base": Color("a8402c"), "shade": Color("5a2636"), "far": Color("4b2233"), "far_shade": Color("381a2a"), "thigh": Color("6e2c34"), "neck": Color("f0a23a"), "neck_shade": Color("c8702c"), "wing": Color("8c3230"), "wing_bar": Color("e08a35"), "wing_shade": Color("245a5c"), "wing_light": Color("3f8a80"), "tail": Color("1f5a5e"), "tail_shade": Color("173f49"), "tail_light": Color("4fa394"), "head": Color("f0a23a"), "head_shade": Color("c8702c"), "red": Color("dc3a3a"), "lobe": Color("f7e6d2"), "beak": Color("f2c35a"), "beak_shade": Color("c98f3a"), "leg": Color("eab14a"), "leg_far": Color("b57e3a"), "eye": Color("f7a72e"),
	},
	&"hen": {
		"kind_id": &"hen", "has_hackle": true,
		"red_shade": Color("ad3038"), "red_light": Color("f2706a"), "neck_middle": Color("cb9150"), "beak_light": Color("fbe3a4"), "leg_line": Color("b57e3a"), "wing_tip": Color("5f3a2c"), "wing_edge": Color("8a5433"), "thigh_line": Color("c98a4e"), "scale": Color("7d4d34"), "tail_edge": Color("b0764a"), "shine": Color("edc389"), "base": Color("c98a4e"), "shade": Color("a0663b"), "far": Color("7d4d34"), "far_shade": Color("633b2c"), "neck": Color("dba765"), "neck_shade": Color("a96f40"), "wing": Color("b87843"), "wing_shade": Color("8a5433"), "wing_light": Color("d9a263"), "tail": Color("8a5433"), "tail_shade": Color("6d4030"), "head": Color("dba765"), "head_shade": Color("b87b48"), "red": Color("dc4a44"), "lobe": Color("f7e6d2"), "beak": Color("f2c35a"), "beak_shade": Color("c98f3a"), "leg": Color("eab14a"), "leg_far": Color("b57e3a"), "eye": Color("f7a72e"),
	},
	&"duck": {
		"kind_id": &"duck", "has_ring": true,
		"wing_bar_edge": Color("ffffff"), "wing_tip": Color("5d5260"), "wing_edge": Color("857870"), "leg_line": Color("a9522a"), "scale": Color("8b818f"), "rump": Color("352d3d"), "tail_curl": Color("4a4152"), "tail_edge": Color("a99b94"), "shine": Color("63b98d"), "thigh_line": Color("d9d3d0"), "base": Color("d9d3d0"), "shade": Color("aba2ab"), "far": Color("8b818f"), "far_shade": Color("736a7a"), "breast": Color("8a4f3c"), "neck": Color("2f8a63"), "neck_shade": Color("1f6150"), "wing": Color("a99b94"), "wing_bar": Color("3f66b8"), "wing_shade": Color("7d7079"), "wing_light": Color("cfc5c0"), "tail": Color("efeae6"), "tail_shade": Color("d3cbc9"), "head": Color("2f8a63"), "head_shade": Color("1f6150"), "beak": Color("f2b93c"), "beak_shade": Color("c98a2e"), "leg": Color("f0853a"), "leg_far": Color("b9602f"), "eye": Color("3a1c1c"),
	},
	&"white_duck": {
		"kind_id": &"duck",
		"wing_edge": Color("c4bccb"), "leg_line": Color("a9522a"), "scale": Color("b3aabb"), "tail_edge": Color("b9b0c0"), "base": Color("f7f3ea"), "shade": Color("cfc7d0"), "far": Color("aca3b3"), "far_shade": Color("938a9d"), "neck": Color("f7f3ea"), "neck_shade": Color("cfc7d0"), "wing": Color("ffffff"), "wing_shade": Color("d8d1da"), "wing_light": Color("b9b0c0"), "tail": Color("ffffff"), "tail_shade": Color("d8d1da"), "head": Color("f7f3ea"), "head_shade": Color("d8d1da"), "beak": Color("f29a3c"), "beak_shade": Color("c8702e"), "leg": Color("f0853a"), "leg_far": Color("b9602f"), "eye": Color("3a1c1c"),
	},
	&"heron": {
		"kind_id": &"heron", "has_crest": true, "has_long_plumes": true,
		"neck_down": Color("ffffff"), "lore": Color("a9c06a"), "wing_edge": Color("b9b5ce"), "leg_line": Color("75697f"), "scale": Color("b4b0c9"), "tail_edge": Color("a6a2bf"), "base": Color("f8f6f4"), "shade": Color("c9c6da"), "far": Color("a6a2bf"), "far_shade": Color("8f8bab"), "neck": Color("f8f6f4"), "neck_shade": Color("c9c6da"), "wing": Color("ffffff"), "wing_shade": Color("d3d0e2"), "wing_light": Color("b4b0c9"), "tail": Color("ffffff"), "tail_shade": Color("d3d0e2"), "head": Color("f8f6f4"), "head_shade": Color("d3d0e2"), "beak": Color("f2b93c"), "beak_shade": Color("c48a35"), "leg": Color("4a4152"), "leg_far": Color("352d3d"), "eye": Color("f7d23e"),
	},
}

static var _coats: Dictionary[StringName, BirdCoat] = {}


static func get_coat(animal_id: StringName) -> BirdCoat:
	if not _coats.has(animal_id):
		assert(COATS.has(animal_id), "BirdCoats: there is no bird %s" % animal_id)
		_coats[animal_id] = BirdCoat.new(COATS[animal_id])
	return _coats[animal_id]
