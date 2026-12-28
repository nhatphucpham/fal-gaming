class_name StagePlaces
extends RefCounted
## The places a screenplay can be set in: for each, a painter per layer
## (StageBackdrop's far, mid, near, ground) with a StageBrush. A new place
## is a StagePlace of its own, registered in OWN, plus its ground
## (StageGrounds) and its words in the vocabulary.

## Places that are one flat colour (green to cut the figures out).
const PLAIN: Dictionary[StringName, Color] = {
	&"place.green": Color("00b140"), &"place.white": Color("f4f1ea"), &"place.black": Color("0c0c10"),
}
## No cloud drifts between these and a camera above.
const ROOFED: Array[StringName] = [
	&"place.palace", &"place.temple", &"place.tent", &"place.cave", &"place.home", &"place.inn", &"place.study", &"place.chamber", &"place.dungeon", &"place.forge",
]
## Places with a script of their own.
const OWN: Dictionary[StringName, GDScript] = {
	&"place.market": preload("res://Scenes/Stage/Places/place_market.gd"),
	&"place.street": preload("res://Scenes/Stage/Places/place_street.gd"),
	&"place.yard": preload("res://Scenes/Stage/Places/place_yard.gd"),
	&"place.beach": preload("res://Scenes/Stage/Places/place_beach.gd"),
	&"place.terraces": preload("res://Scenes/Stage/Places/place_terraces.gd"),
	&"place.falls": preload("res://Scenes/Stage/Places/place_falls.gd"),
	&"place.lotus": preload("res://Scenes/Stage/Places/place_lotus.gd"),
	&"place.snow": preload("res://Scenes/Stage/Places/place_snow.gd"),
	&"place.desert": preload("res://Scenes/Stage/Places/place_desert.gd"),
	&"place.graveyard": preload("res://Scenes/Stage/Places/place_graveyard.gd"),
	&"place.heaven": preload("res://Scenes/Stage/Places/place_heaven.gd"),
	&"place.cave": preload("res://Scenes/Stage/Places/place_cave.gd"),
	&"place.lava": preload("res://Scenes/Stage/Places/place_lava.gd"),
	&"place.swamp": preload("res://Scenes/Stage/Places/place_swamp.gd"),
	&"place.home": preload("res://Scenes/Stage/Places/place_home.gd"),
	&"place.inn": preload("res://Scenes/Stage/Places/place_inn.gd"),
	&"place.study": preload("res://Scenes/Stage/Places/place_study.gd"),
	&"place.chamber": preload("res://Scenes/Stage/Places/place_chamber.gd"),
	&"place.dungeon": preload("res://Scenes/Stage/Places/place_dungeon.gd"),
	&"place.forge": preload("res://Scenes/Stage/Places/place_forge.gd"),
}
## Painters of the others: func(brush: StageBrush) per layer, far to ground.
const PAINTERS: Dictionary[StringName, Array] = {
	&"place.mountain": [&"_far_peaks", &"_mid_peaks", &"_near_pines", &"_ground_pass"],
	&"place.camp": [&"_far_hills", &"_mid_hills", &"_near_tents", &"_ground_dirt"],
	&"place.road": [&"_far_hills", &"_mid_hills", &"_near_fields", &"_ground_road"],
	&"place.bamboo": [&"_far_hills", &"_mid_bamboo", &"_near_bamboo", &"_ground_leaves"],
	&"place.forest": [&"_far_woods", &"_mid_woods", &"_near_woods", &"_ground_woods"],
	&"place.palace": [&"_far_hall", &"_mid_hall", &"_near_columns", &"_ground_tiles"],
	&"place.gate": [&"_far_peaks", &"_mid_hills", &"_near_wall", &"_ground_flags"],
	&"place.river": [&"_far_peaks", &"_mid_river", &"_near_reeds", &"_ground_bank"],
	&"place.village": [&"_far_hills", &"_mid_hills", &"_near_houses", &"_ground_dirt"],
	&"place.ruins": [&"_far_peaks", &"_mid_hills", &"_near_ruins", &"_ground_flags"],
	&"place.temple": [&"_far_temple", &"_mid_temple", &"_near_temple", &"_ground_temple"],
	&"place.tent": [&"_far_tent", &"_mid_tent", &"_near_tent", &"_ground_tent"],
}


static func has(place_id: StringName) -> bool:
	return OWN.has(place_id) or PAINTERS.has(place_id) or PLAIN.has(place_id)


## The place's own script at work, or null for one of PAINTERS or PLAIN.
static func find(place_id: StringName) -> StagePlace:
	return OWN[place_id].new() if OWN.has(place_id) else null


static func paint(place_id: StringName, depth: int, brush: StageBrush) -> void:
	var place := find(place_id)
	if place != null:
		place.paint(depth, brush)
		return
	var painters: Array = PAINTERS.get(place_id, PAINTERS[&"place.mountain"])
	Callable(StagePlaces, painters[depth]).call(brush)


# --- Far ---

static func _far_peaks(b: StageBrush) -> void:
	b.sky_disc()
	b.ridge(-20, 112, 30, 0.6, true, b.light.far.lerp(b.light.sky_low, 0.45))
	b.mist(-34, 14, 0.35)
	b.ridge(-8, 74, 22, 2.1, true, b.light.far)


static func _far_hills(b: StageBrush) -> void:
	b.sky_disc()
	b.ridge(-16, 52, 34, 0.4, false, b.light.far.lerp(b.light.sky_low, 0.4))
	b.ridge(-8, 34, 25, 2.4, false, b.light.far)


static func _far_woods(b: StageBrush) -> void:
	StageWoods.paint_far(b)


# --- Middle ---

static func _mid_peaks(b: StageBrush) -> void:
	b.mist(-18, 12, 0.4)
	b.ridge(-2, 48, 17, 3.3, true, b.light.mid)


static func _mid_hills(b: StageBrush) -> void:
	b.mist(-16, 10, 0.35)
	b.ridge(-4, 24, 24, 4.0, false, b.light.mid)


static func _mid_bamboo(b: StageBrush) -> void:
	b.mist(-30, 24, 0.4)
	for index: int in 46:
		StageProps.bamboo(b, -300 + index * 13.2 + b.dice.randf_range(-4, 4), 2.0, 1.6, b.light.mid.lerp(Color("6f9a62"), 0.25))


static func _mid_river(b: StageBrush) -> void:
	b.ridge(-20, 20, 26, 1.0, false, b.light.mid)
	b.quad(-StageBrush.REACH, -22, StageBrush.REACH * 2, 200, b.light.sky_low.lerp(b.light.mid, 0.35))
	for index: int in 40:
		var at := Vector2(b.dice.randf_range(-260, 260), b.dice.randf_range(-20, -6))
		b.line(at, at + Vector2(b.dice.randf_range(6, 18), 0), Color(b.light.sky_low.lightened(0.3), 0.5), 0.5)


static func _mid_woods(b: StageBrush) -> void:
	StageWoods.paint_middle(b)


# --- Near ---

static func _near_pines(b: StageBrush) -> void:
	b.ridge(2, 12, 30, 0.9, false, b.light.near)
	for spot: Vector2 in [Vector2(-118, 84), Vector2(-92, 58), Vector2(-70, 40), Vector2(76, 48), Vector2(98, 72), Vector2(128, 92), Vector2(-160, 70), Vector2(164, 66), Vector2(200, 84), Vector2(-204, 88)]:
		b.pine(spot.x, 0, spot.y, b.light.near.darkened(0.08))


static func _near_tents(b: StageBrush) -> void:
	b.quad(-StageBrush.REACH, -7, StageBrush.REACH * 2, 80, b.light.near)
	for x: float in [-128.0, -66.0, 70.0, 134.0]:
		StageProps.tent(b, x)
	b.lantern(-30, -30)
	b.lantern(32, -30)


static func _near_fields(b: StageBrush) -> void:
	b.ridge(4, 9, 40, 0.0, false, b.light.near)
	b.pine(-112, 0, 66, b.light.near.darkened(0.1))
	b.pine(120, 0, 56, b.light.near.darkened(0.1))
	for index: int in 14:
		var x := -230.0 + index * 36.0
		b.line(Vector2(x, -2), Vector2(x, -13), b.light.lit(Palette.WOOD), 1.5)
	b.line(Vector2(-240, -10), Vector2(260, -10), b.light.lit(Palette.WOOD), 1.0)


static func _near_bamboo(b: StageBrush) -> void:
	b.quad(-StageBrush.REACH, -6, StageBrush.REACH * 2, 80, b.light.near)
	for x: float in [-150.0, -128.0, -104.0, -84.0, -60.0, 58.0, 80.0, 96.0, 122.0, 148.0, -186.0, 184.0, 208.0, -212.0]:
		StageProps.bamboo(b, x, 0.0, 3.4, b.light.lit(Color("5d8a4c")))


static func _near_woods(b: StageBrush) -> void:
	StageWoods.paint_near(b)


static func _near_wall(b: StageBrush) -> void:
	var stone := b.light.lit(Color("8d8a84"))
	b.quad(-StageBrush.REACH, -78, StageBrush.REACH * 2, 80, stone)
	for index: int in 44:
		b.quad(-StageBrush.REACH + index * 15.0, -87, 9, 10, stone)
	for row: int in 9:
		b.line(Vector2(-StageBrush.REACH, -70 + row * 8.0), Vector2(StageBrush.REACH, -70 + row * 8.0), stone.darkened(0.16), 0.5)
		for column: int in 40:
			var x := -StageBrush.REACH + column * 17.0 + (row % 2) * 8.5
			b.line(Vector2(x, -70 + row * 8.0), Vector2(x, -62 + row * 8.0), stone.darkened(0.16), 0.5)
	b.quad(-27, -64, 54, 64, stone.darkened(0.3))
	b.quad(-22, -59, 44, 59, b.light.lit(Color("6b3b26")))
	b.line(Vector2(0, -59), Vector2(0, 0), Palette.INK, 1.0)
	for x: float in [-16.0, -6.0, 6.0, 16.0]:
		for y: float in [-50.0, -38.0, -26.0, -14.0]:
			b.disc(Vector2(x, y), 1.3, b.light.lit(Palette.GOLD))
	b.quad(-38, -108, 76, 24, b.light.lit(Color("7c3a2c")))
	b.roof(0, -104, 60, 24, b.light.lit(Color("3f4a58")))
	b.lantern(-34, -48)
	b.lantern(34, -48)


static func _near_reeds(b: StageBrush) -> void:
	for index: int in 70:
		var x := b.dice.randf_range(-230, 230)
		if absf(x) < 46.0:
			continue
		var tall := b.dice.randf_range(16, 38)
		var tip := Vector2(x + b.dice.randf_range(-5, 7), -tall)
		b.line(Vector2(x, 4), tip, b.light.near, 0.9)
		b.oval(tip, Vector2(1.2, 3.6), b.light.lit(Color("a07a4c")))


static func _near_houses(b: StageBrush) -> void:
	b.quad(-StageBrush.REACH, -6, StageBrush.REACH * 2, 80, b.light.near)
	if not b.is_without_houses:
		StageHouses.paint_whole(b)
		b.lantern(-46, -34)
		b.lantern(50, -34)


static func _near_ruins(b: StageBrush) -> void:
	b.quad(-StageBrush.REACH, -6, StageBrush.REACH * 2, 80, b.light.near)
	var stone := b.light.lit(Color("8a867d"))
	for column: Vector2 in [Vector2(-136, 80), Vector2(-98, 44), Vector2(-66, 66), Vector2(70, 34), Vector2(100, 76), Vector2(140, 52)]:
		StageProps.broken_column(b, column.x, column.y)
	b.quad(-140, -86, 46, 8, stone.darkened(0.06))
	for spark: int in 5:
		b.oval(Vector2(-40 + spark * 22, -3), Vector2(8, 4), stone.darkened(0.2))


# --- Palace ---

static func _far_hall(b: StageBrush) -> void:
	b.quad(-StageBrush.REACH, -330, StageBrush.REACH * 2, 640, b.light.lit(Color("5a2a26")))
	for index: int in 23:
		b.quad(-264 + index * 24.0, -330, 2.0, 330, b.light.lit(Color("7a3a30")))
	# Over it the eaves, for a camera that looks up.
	b.quad(-StageBrush.REACH, -368, StageBrush.REACH * 2, 34, b.light.lit(Color("3f4a58")))
	b.quad(-StageBrush.REACH, -338, StageBrush.REACH * 2, 9, b.light.lit(Palette.GOLD).darkened(0.2))
	b.disc(Vector2(0, -72), 30, b.light.lit(Palette.GOLD))
	b.disc(Vector2(0, -72), 27, b.light.lit(Color("8c2f26")))
	for index: int in 8:
		var at := Vector2(0, -72) + Vector2.from_angle(TAU * index / 8.0) * 17.0
		b.disc(at, 5.0, b.light.lit(Palette.GOLD))
	b.disc(Vector2(0, -72), 9.0, b.light.lit(Palette.GOLD))


static func _mid_hall(b: StageBrush) -> void:
	for x: float in [-150.0, -84.0, 84.0, 150.0]:
		b.poly(PackedVector2Array([Vector2(x - 13, -330), Vector2(x + 13, -330), Vector2(x + 13, -44), Vector2(x, -34), Vector2(x - 13, -44)]), b.light.lit(Palette.VERMILION).darkened(0.1))
		b.quad(x - 13, -60, 26, 2.4, b.light.lit(Palette.GOLD))
	b.quad(-34, -14, 68, 14, b.light.lit(Color("7c4a2c")))
	b.quad(-24, -28, 48, 15, b.light.lit(Color("8f5a34")))


static func _near_columns(b: StageBrush) -> void:
	for x: float in [-182.0, -112.0, 112.0, 182.0]:
		StageProps.palace_column(b, x)
	b.lantern(-62, -84)
	b.lantern(62, -84)


# --- Rooms ---

static func _far_temple(b: StageBrush) -> void:
	StageRooms.paint_temple_far(b)


static func _mid_temple(b: StageBrush) -> void:
	StageRooms.paint_temple_middle(b)


static func _near_temple(b: StageBrush) -> void:
	StageRooms.paint_temple_near(b)


static func _ground_temple(b: StageBrush) -> void:
	StageRooms.paint_temple_ground(b)


static func _far_tent(b: StageBrush) -> void:
	StageRooms.paint_tent_far(b)


static func _mid_tent(b: StageBrush) -> void:
	StageRooms.paint_tent_middle(b)


static func _near_tent(b: StageBrush) -> void:
	StageRooms.paint_tent_near(b)


static func _ground_tent(b: StageBrush) -> void:
	StageRooms.paint_tent_ground(b)


# --- Ground ---

static func _ground_pass(b: StageBrush) -> void:
	b.floor_plane(b.light.ground)
	b.stones(26, b.light.ground.darkened(0.18))
	b.grass(46, b.light.near.lerp(b.light.ground, 0.35))


static func _ground_dirt(b: StageBrush) -> void:
	b.floor_plane(b.light.ground.lerp(b.light.lit(Color("9a7650")), 0.55))
	b.stones(20, b.light.ground.darkened(0.12))
	b.grass(16, b.light.near.lerp(b.light.ground, 0.4))


static func _ground_road(b: StageBrush) -> void:
	b.floor_plane(b.light.ground)
	b.quad(-StageBrush.REACH, -5, StageBrush.REACH * 2, 25, b.light.lit(Color("b3925f")))
	for wheel: float in [2.0, 13.0]:
		b.quad(-StageBrush.REACH, wheel, StageBrush.REACH * 2, 1.4, b.light.lit(Color("94764a")))
	b.grass(40, b.light.near.lerp(b.light.ground, 0.4))


static func _ground_leaves(b: StageBrush) -> void:
	b.floor_plane(b.light.ground.lerp(b.light.lit(Color("6f7d48")), 0.5))
	for index: int in 90:
		var at := Vector2(b.dice.randf_range(-190, 190), b.dice.randf_range(-6, 44))
		b.oval(at, Vector2(b.dice.randf_range(1.5, 3.2), 0.6), b.light.lit(Color("a8a45a")))
	for index: int in 90:
		var at := Vector2(b.dice.randf_range(-260, 260), b.dice.randf_range(StageBrush.GROUND_TOP + 1.0, -6.0))
		b.oval(at, Vector2(b.dice.randf_range(1.5, 3.2), 0.6) * StageBrush.get_size_at(at.y), b.light.lit(Color("a8a45a")))


static func _ground_woods(b: StageBrush) -> void:
	StageWoods.paint_ground(b)


static func _ground_flags(b: StageBrush) -> void:
	var stone := b.light.lit(Color("8b8678"))
	b.floor_plane(stone)
	for row: float in [-24.5, -21.6, -18.2, -14.2, -9.6, -4.0, 5.0, 17.0, 33.0, 54.0]:
		b.line(Vector2(-StageBrush.REACH, row), Vector2(StageBrush.REACH, row), stone.darkened(0.2), 0.7)
	for index: int in 61:
		var x := (index - 30) * 19.0
		b.line(Vector2(StageBrush.get_x_at(x, StageBrush.GROUND_TOP), StageBrush.GROUND_TOP), Vector2(StageBrush.get_x_at(x, 80.0), 80), stone.darkened(0.2), 0.6)


static func _ground_tiles(b: StageBrush) -> void:
	var tile := b.light.lit(Color("6b4436"))
	b.floor_plane(tile)
	b.poly(PackedVector2Array([Vector2(-26, StageBrush.GROUND_TOP), Vector2(26, StageBrush.GROUND_TOP), Vector2(96, 120), Vector2(-96, 120)]), b.light.lit(Color("a83226")))
	for side: float in [-1.0, 1.0]:
		b.line(Vector2(side * 23.5, StageBrush.GROUND_TOP), Vector2(side * 88, 120), b.light.lit(Palette.GOLD), 1.6)


static func _ground_bank(b: StageBrush) -> void:
	b.floor_plane(b.light.lit(Color("b3a274")))
	b.stones(44, b.light.lit(Color("8d8672")))
	b.grass(20, b.light.near.lerp(b.light.ground, 0.4))
