class_name StageGrounds
extends RefCounted
## What the ground of each place is made of, for pictures that show it from
## other sides than the stage's own (StageAvenue, StageAerial).

## `soil`: a colour mixed into the light's ground, by `share`; `road`: the
## way through it, `half` as wide to each side; `paved`: it has slabs;
## `indoors`: tiles, and nothing grows there.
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
}

var soil: Color
var road: Color
var half: float
var trim: Color
var is_paved: bool
var is_indoors: bool
var has_water: bool
var water: Color


func _init(place_id: StringName, light: StageLight) -> void:
	var row: Dictionary = ROWS.get(place_id, ROWS[&"place.mountain"])
	soil = light.ground.lerp(light.lit(row["soil"]), row["share"])
	road = light.lit(row["road"])
	half = row["half"]
	trim = light.lit(row["trim"]) if row.has("trim") else Color(road.darkened(0.16), 0.6)
	is_paved = row.get("paved", false)
	is_indoors = row.get("indoors", false)
	has_water = row.get("water", false)
	water = light.sky_low.lerp(light.mid, 0.35)
