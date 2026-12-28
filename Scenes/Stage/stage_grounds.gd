class_name StageGrounds
extends RefCounted
## What the ground of each place is made of, for pictures that show it from
## other sides than the stage's own (StageAvenue, StageAerial).

## `soil`: a colour mixed into the light's ground, by `share`; `road`: the
## way through it, `half` as wide to each side; `paved`: it has slabs;
## `indoors`: tiles, and nothing grows there; `bare`: nothing does, but it
## has no tiles either; `wet`: the colour of its water, `haze`: of the air
## over what is far, where they are not the sky's.
const ROWS: Dictionary[StringName, Dictionary] = {
	&"place.mountain": {"soil": Color("8f9160"), "share": 0.0, "road": Color("a08a60"), "half": 24.0},
	&"place.camp": {"soil": Color("9a7650"), "share": 0.55, "road": Color("a98458"), "half": 34.0},
	&"place.road": {"soil": Color("8f9160"), "share": 0.0, "road": Color("b3925f"), "half": 30.0},
	&"place.bamboo": {"soil": Color("6f7d48"), "share": 0.5, "road": Color("93905a"), "half": 24.0},
	&"place.forest": {"soil": Color("566634"), "share": 0.75, "road": Color("7d7448"), "half": 22.0},
	&"place.palace": {"soil": Color("6b4436"), "share": 1.0, "road": Color("a83226"), "half": 30.0, "trim": Color("c9a24b"), "indoors": true},
	&"place.gate": {"soil": Color("8f8a78"), "share": 0.6, "road": Color("8b8678"), "half": 44.0, "paved": true},
	&"place.river": {"soil": Color("b3a274"), "share": 1.0, "road": Color("c0ae7e"), "half": 26.0, "water": true},
	&"place.village": {"soil": Color("9a7650"), "share": 0.55, "road": Color("ad8a5e"), "half": 36.0},
	&"place.ruins": {"soil": Color("7f8066"), "share": 0.5, "road": Color("8b8678"), "half": 36.0, "paved": true},
	&"place.temple": {"soil": Color("a5613f"), "share": 1.0, "road": Color("ad6845"), "half": 34.0, "indoors": true},
	&"place.tent": {"soil": Color("9a7650"), "share": 0.6, "road": Color("a5835a"), "half": 40.0},
	&"place.market": {"soil": Color("a88258"), "share": 0.65, "road": Color("b8946a"), "half": 38.0},
	&"place.street": {"soil": Color("847b6e"), "share": 1.0, "road": Color("8d8375"), "half": 44.0, "paved": true, "bare": true},
	&"place.yard": {"soil": Color("a8674a"), "share": 1.0, "road": Color("b07052"), "half": 44.0, "paved": true, "bare": true},
	&"place.beach": {"soil": Color("e2c794"), "share": 1.0, "road": Color("ead2a2"), "half": 32.0, "water": true, "wet": Color("4f9aa6"), "bare": true},
	&"place.terraces": {"soil": Color("93a552"), "share": 0.55, "road": Color("b59a62"), "half": 22.0},
	&"place.falls": {"soil": Color("85897b"), "share": 0.65, "road": Color("949a8a"), "half": 28.0, "water": true, "wet": Color("5f9ea4")},
	&"place.lotus": {"soil": Color("4d8580"), "share": 0.85, "road": Color("a07650"), "half": 34.0, "bare": true},
	&"place.snow": {"soil": Color("e3ebf2"), "share": 1.0, "road": Color("d3deea"), "half": 26.0, "bare": true},
	&"place.desert": {"soil": Color("dfb271"), "share": 1.0, "road": Color("e6bd80"), "half": 26.0, "bare": true},
	&"place.graveyard": {"soil": Color("7a6a4e"), "share": 0.6, "road": Color("8a7a5c"), "half": 26.0},
	&"place.heaven": {"soil": Color("e9f0ea"), "share": 0.9, "road": Color("a9d3c3"), "half": 40.0, "trim": Color("e6cf8c"), "paved": true, "bare": true},
	&"place.cave": {"soil": Color("50505f"), "share": 1.0, "road": Color("5e5e70"), "half": 32.0, "bare": true},
	&"place.lava": {"soil": Color("41333a"), "share": 1.0, "road": Color("54434a"), "half": 28.0, "bare": true, "haze": Color("7a3a2a")},
	&"place.swamp": {"soil": Color("5c6348"), "share": 0.8, "road": Color("766a4e"), "half": 26.0},
	&"place.home": {"soil": Color("a07a52"), "share": 1.0, "road": Color("a8825a"), "half": 36.0, "indoors": true, "bare": true},
	&"place.inn": {"soil": Color("8f6242"), "share": 1.0, "road": Color("976a49"), "half": 36.0, "indoors": true},
	&"place.study": {"soil": Color("9c6a48"), "share": 1.0, "road": Color("4f6672"), "half": 30.0, "trim": Color("d2b985"), "indoors": true},
	&"place.chamber": {"soil": Color("8f5a48"), "share": 1.0, "road": Color("a83f4e"), "half": 32.0, "trim": Color("e0b970"), "indoors": true},
	&"place.dungeon": {"soil": Color("5e6068"), "share": 1.0, "road": Color("686a72"), "half": 38.0, "paved": true, "bare": true},
	&"place.forge": {"soil": Color("6f5647"), "share": 1.0, "road": Color("775d4d"), "half": 36.0, "indoors": true, "bare": true},
}

var soil: Color
var road: Color
var half: float
var trim: Color
var is_paved: bool
var is_indoors: bool
var is_bare: bool
var has_water: bool
var water: Color
var haze: Color


func _init(place_id: StringName, light: StageLight) -> void:
	var row: Dictionary = ROWS.get(place_id, ROWS[&"place.mountain"])
	soil = light.ground.lerp(light.lit(row["soil"]), row["share"])
	road = light.lit(row["road"])
	half = row["half"]
	trim = light.lit(row["trim"]) if row.has("trim") else Color(road.darkened(0.16), 0.6)
	is_paved = row.get("paved", false)
	is_indoors = row.get("indoors", false)
	is_bare = row.get("bare", false)
	has_water = row.get("water", false)
	water = light.sky_low.lerp(light.mid, 0.35)
	if row.has("wet"):
		water = water.lerp(light.lit(row["wet"]), 0.7)
	haze = light.sky_low
	if row.has("haze"):
		haze = row["haze"]
	elif StagePlaces.ROOFED.has(place_id):
		haze = soil.darkened(0.3)
