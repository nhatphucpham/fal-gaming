class_name SideCostumes
extends RefCounted
## The costumes themselves: Vietnamese and court dress, what monks and
## fighters wear, and clothes of today. See SideCostume for what an entry
## says and SideTrims for the parts they are drawn with.

const _WHITE := SideTrims.WHITE
const _GOLD := SideTrims.GOLD
const _BLACK := SideTrims.BLACK
const _RED := Color("c8352f")
const _JADE := Color("4fa58a")
const _DENIM := Color("46619c")



static func make_all() -> Array[SideCostume]:
	return _make_vietnamese() + _make_courtly() + _make_plain() + _make_modern()


static func _new(id: StringName, cut: SideCostume.Cut, coat: Color) -> SideCostume:
	return SideCostume.new(id, cut, coat)


static func _make_vietnamese() -> Array[SideCostume]:
	return [
		_new(&"build.ao_dai", SideCostume.Cut.LONG, Color("f3eee6")).dye(_WHITE, Color("d9b18a"), _RED).draw(_ao_dai, _ao_dai_skirt),
		_new(&"build.ba_ba", SideCostume.Cut.SHIRT, Color("7a5aa0")).dye(_BLACK, Color("6b4a35"), Color("5b4180")).draw(_ba_ba),
		_new(&"build.four_flaps", SideCostume.Cut.LONG, Color("7d4a2f")).dye(_BLACK, Color("3a2a2c"), _GOLD, Color("e58a2f")).with([&"is_womans"]).draw(_four_flaps, _four_flaps_skirt),
		_new(&"build.nhat_binh", SideCostume.Cut.LONG, Color("c22f3c")).dye(_WHITE, Color("8c2430"), _GOLD).with([&"is_womans", &"has_wide_sleeves"]).draw(_nhat_binh, _nhat_binh_skirt),
	]


static func _make_courtly() -> Array[SideCostume]:
	return [
		_new(&"build.hanfu", SideCostume.Cut.LONG, Color("9ccfc4")).dye(_WHITE, Color("5a7f86"), Color("e78aa0"), Color("e78aa0")).with([&"has_wide_sleeves"]).draw(_hanfu, _hanfu_skirt),
		_new(&"build.dragon", SideCostume.Cut.LONG, Color("e2a01f")).dye(Color("6a2430"), Color("2a2433"), Color("26305c")).with([&"has_wide_sleeves", &"has_boots"]).draw(_dragon, _dragon_skirt).go_with(SideLook.Hat.IMPERIAL),
		_new(&"build.official", SideCostume.Cut.LONG, Color("2f4f86")).dye(_WHITE, _BLACK, Color("27324f"), Color("8c2f3a")).with([&"has_wide_sleeves"]).draw(_official, _official_skirt),
	]


static func _make_plain() -> Array[SideCostume]:
	const SOLE := Color("dcb88e")
	var out: Array[SideCostume] = [
		_new(&"build.pilgrim", SideCostume.Cut.LONG, Color("8d7a6b")).dye(Color("8d7a6b"), Color("6b5648"), Color("6f5d52")).draw(_pilgrim, _pilgrim_skirt),
		_new(&"build.karate", SideCostume.Cut.JACKET, _WHITE).dye(_WHITE, Color("d9b18a"), Color("d6cfc4"), _BLACK).draw(_karate, _karate_skirt),
		_new(&"build.bare", SideCostume.Cut.SHIRT, Color("e6a77c")).dye(Color("7a6250"), Color("4a3a3a"), Color("54413c"), Color("8c3a3a")).with([&"has_bare_chest"]).draw(_bare_chest),
		_new(&"build.night", SideCostume.Cut.JACKET, Color("343047")).dye(Color("2b2739"), Color("231f30"), Color("565070"), Color("7f2436")).with([&"has_bracers", &"has_boots"]).draw(_night),
	]
	for costume: SideCostume in out:
		costume.accents[SidePalette.SOLE] = SOLE
		costume.accents[SidePalette.SOLE_FAR] = SOLE.darkened(0.25)
	return out


static func _make_modern() -> Array[SideCostume]:
	var out: Array[SideCostume] = [
		_new(&"build.shirt", SideCostume.Cut.SHIRT, _WHITE).dye(Color("3c4663"), _BLACK, Color("dcd6d2")).draw(_shirt),
		_new(&"build.suit", SideCostume.Cut.SHIRT, Color("3b4560")).dye(Color("343d56"), _BLACK, Color("2c3448")).draw(_suit),
		_new(&"build.tee", SideCostume.Cut.SHIRT, Color("e2574c")).dye(Color("5476b5"), _WHITE, Color("fff3e2")).with([&"has_short_sleeves"]).draw(_tee),
		_new(&"build.hoodie", SideCostume.Cut.SHIRT, Color("6d8f77")).dye(Color("4a4a5e"), _WHITE, Color("52705c")).draw(_hoodie),
		_new(&"build.trench", SideCostume.Cut.KNEE, Color("c9a26d")).dye(Color("4a4258"), Color("4b2f2f"), Color("a47f4f"), Color("a98150")).draw(_trench, _trench_skirt),
		_new(&"build.frock", SideCostume.Cut.LONG, Color("e98fa4")).dye(_WHITE, Color("c85f78"), _WHITE, Color("c85f78")).with([&"is_womans", &"has_short_sleeves"]).draw(_frock, _frock_skirt),
		_new(&"build.short_skirt", SideCostume.Cut.SKIRT, _WHITE).dye(Color("f4c4a0"), Color("8a3b44"), Color("d8545a")).with([&"is_womans", &"has_short_sleeves", &"has_bare_legs"]).draw(_blouse, _short_skirt).flared(1.6, _DENIM),
		_new(&"build.short_frock", SideCostume.Cut.SKIRT, Color("d2455c")).dye(Color("f4c4a0"), Color("fbf6ec"), _WHITE).with([&"is_womans", &"has_short_sleeves", &"has_bare_legs"]).draw(_short_frock, _short_frock_skirt).flared(4.6, Color("d2455c")),
		_new(&"build.pupil", SideCostume.Cut.SHIRT, _WHITE).dye(Color("2f4478"), _BLACK, Color("2f4478")).draw(_pupil),
		_new(&"build.doctor", SideCostume.Cut.KNEE, _WHITE).dye(Color("6b86a5"), Color("f0ece6"), Color("dcdde2")).draw(_doctor, _doctor_skirt),
		_new(&"build.army", SideCostume.Cut.SHIRT, Color("6a7a45")).dye(Color("59683b"), Color("33302a"), Color("4c5a32")).draw(_army),
		_new(&"build.sport", SideCostume.Cut.SHIRT, Color("2f62a8")).dye(Color("2b3350"), _WHITE, _WHITE).draw(_sport),
	]
	for costume: SideCostume in out:
		costume.is_modern = true
	return out


# ---- Vietnamese ----

static func _ao_dai(on: SideCostumePainter, cloth: SideClothChart) -> void:
	SideTrims.stand_collar(on, cloth, on.color(SidePalette.COAT))
	SideTrims.side_fastening(on, cloth, on.color(SidePalette.GOLD))
	_spray(on, cloth, 0.42, 1.0)


static func _ao_dai_skirt(on: SideCostumePainter, cloth: SideClothChart) -> void:
	SideTrims.side_slits(on, cloth, 0.06)
	_spray(on, cloth, 0.62, 1.7)


# A branch of blossoms in front.
static func _spray(on: SideCostumePainter, cloth: SideClothChart, down: float, size: float) -> void:
	if not on.s.look.is_female:
		return
	var red := on.color(SidePalette.GOLD)
	on.line(cloth, [Vector2(down + 0.2 * size, 30.0), Vector2(down + 0.08, 14.0), Vector2(down - 0.12 * size, -4.0), Vector2(down - 0.2 * size, -26.0)], Color("6f8f56"), 0.9)
	for flower: Vector3 in [Vector3(down + 0.12 * size, 22.0, 1.3), Vector3(down - 0.02, 4.0, 1.0), Vector3(down - 0.18 * size, -22.0, 0.8)]:
		var place := Vector2(flower.x, flower.y)
		if cloth.get_lead(place) < 0.15:
			continue
		on.brush.fill(SideBrush.blossom(cloth.at(place), 2.05 * flower.z * on.unit), red)
		on.brush.fill(SideBrush.dot(cloth.at(place), 0.6 * flower.z * on.unit, 8), _GOLD)


static func _ba_ba(on: SideCostumePainter, cloth: SideClothChart) -> void:
	SideTrims.round_neck(on, cloth, on.color(SidePalette.GOLD))
	SideTrims.buttons(on, cloth, _WHITE, 5)
	for way: float in [-1.0, 1.0]:
		SideTrims.pocket(on, cloth, Vector2(0.72, way * 22.0), Vector2(0.9, way * 54.0), on.color(SidePalette.COAT_DARK))
	on.level(cloth, 0.97, on.color(SidePalette.GOLD), 1.6)


# A red bodice and its strings under an open coat.
static func _four_flaps(on: SideCostumePainter, cloth: SideClothChart) -> void:
	on.field(cloth, [Vector2(-0.14, -44.0), Vector2(0.2, -40.0), Vector2(1.05, -30.0), Vector2(1.05, 30.0), Vector2(0.2, 40.0), Vector2(-0.14, 44.0)], on.color(SidePalette.SKIN))
	on.field(cloth, [Vector2(0.12, -16.0), Vector2(0.24, -42.0), Vector2(1.05, -32.0), Vector2(1.05, 32.0), Vector2(0.24, 42.0), Vector2(0.12, 16.0)], _RED, true)
	for way: float in [-1.0, 1.0]:
		on.line(cloth, [Vector2(0.13, way * 15.0), Vector2(-0.1, way * 34.0)], _RED, 1.2)
		if on.s.is_lead:
			continue
		on.border(cloth, [Vector2(-0.06, way * 50.0), Vector2(0.3, way * 43.0), Vector2(1.05, way * 32.0)], on.color(SidePalette.COAT_LIGHT), 1.4)
	if on.s.is_lead:
		SideTrims.open_edges(on, cloth, on.color(SidePalette.COAT_LIGHT), 1.7, _RED)
	else:
		SideTrims.nape(on, cloth, on.color(SidePalette.COAT_LIGHT), 1.4)


static func _four_flaps_skirt(on: SideCostumePainter, cloth: SideClothChart) -> void:
	on.field(cloth, [Vector2(-0.05, -26.0), Vector2(1.2, -40.0), Vector2(1.2, 40.0), Vector2(-0.05, 26.0)], on.color(SidePalette.PANTS), true)
	for tail: Array in [[-11.0, Color("e8537a")], [0.0, Color("5fae6e")], [11.0, _GOLD]]:
		on.border(cloth, [Vector2(-0.05, tail[0] * 0.5), Vector2(0.3, tail[0]), Vector2(0.62, tail[0] * 1.2)], tail[1], 1.9)
	SideTrims.side_slits(on, cloth, 0.12)
	on.line(cloth, [Vector2(0.05, 180.0), Vector2(1.0, 180.0)], on.color(SidePalette.COAT_DARK), 1.0)
	on.level(cloth, 0.95, on.color(SidePalette.COAT_LIGHT), 1.2)


# The broad straight collar down both sides of the front.
static func _nhat_binh(on: SideCostumePainter, cloth: SideClothChart) -> void:
	on.field(cloth, [Vector2(-0.14, -30.0), Vector2(1.05, -14.0), Vector2(1.05, 14.0), Vector2(-0.14, 30.0)], _WHITE)
	SideTrims.stand_collar(on, cloth, _WHITE)
	for way: float in [-1.0, 1.0]:
		on.field(cloth, [Vector2(0.05 if on.s.is_lead else -0.05, way * 44.0), Vector2(1.05, way * 34.0), Vector2(1.05, way * 8.0), Vector2(0.06, way * 14.0)], _JADE, true)
		for down: float in [0.16, 0.36, 0.56, 0.76]:
			on.dot(cloth, Vector2(down, way * 25.0), 1.0, _GOLD, false)
	for place: Vector2 in [Vector2(0.44, 68.0), Vector2(0.44, -68.0), Vector2(0.4, 180.0)]:
		SideTrims.dragon_round(on, cloth, place.x, place.y, 17.0, _GOLD)
	SideTrims.blossoms(on, cloth, _GOLD, _RED, 1, 0.6)


static func _nhat_binh_skirt(on: SideCostumePainter, cloth: SideClothChart) -> void:
	for way: float in [-1.0, 1.0]:
		on.field(cloth, [Vector2(-0.1, way * 28.0), Vector2(1.2, way * 24.0), Vector2(1.2, way * 5.0), Vector2(-0.1, way * 5.0)], _JADE, true)
	on.field(cloth, [Vector2(-0.1, -5.0), Vector2(1.2, -5.0), Vector2(1.2, 5.0), Vector2(-0.1, 5.0)], _WHITE)
	SideTrims.blossoms(on, cloth, _GOLD, _WHITE, 2)
	SideTrims.waves(on, cloth, 0.84, [_GOLD, _JADE, _WHITE])


# ---- At court ----

static func _hanfu(on: SideCostumePainter, cloth: SideClothChart) -> void:
	SideTrims.crossed_collar(on, cloth, on.color(SidePalette.GOLD), 2.6)


static func _hanfu_skirt(on: SideCostumePainter, cloth: SideClothChart) -> void:
	SideTrims.pleats(on, cloth, 30.0)
	SideTrims.blossoms(on, cloth, _WHITE, on.color(SidePalette.GOLD), 2, 0.4)
	SideTrims.hem(on, cloth, on.color(SidePalette.GOLD), 0.07, _WHITE)
	on.border(cloth, [Vector2(-0.05, 6.0), Vector2(0.3, 9.0), Vector2(0.66, 7.0)], on.color(SidePalette.SASH), 2.2)


static func _dragon(on: SideCostumePainter, cloth: SideClothChart) -> void:
	SideCourtTrims.round_collar(on, cloth, on.color(SidePalette.TRIM))
	for middle: float in [0.0, 180.0]:
		SideCourtTrims.dragon_round(on, cloth, Vector2(0.48, middle), 0.26)
	for side: float in [-90.0, 90.0]:
		SideCourtTrims.cloud(on, cloth, Vector2(0.45, side), _RED)
	SideCourtTrims.jade_belt(on, cloth, 0.83, 1.0)


static func _dragon_skirt(on: SideCostumePainter, cloth: SideClothChart) -> void:
	SideTrims.pleats(on, cloth, 60.0)
	SideCourtTrims.sea(on, cloth, 0.66)
	for turn: float in [0.0, 90.0, 180.0, 270.0]:
		SideCourtTrims.dragon_round(on, cloth, Vector2(0.34, turn), 0.135)
		SideCourtTrims.cloud(on, cloth, Vector2(0.18, turn + 45.0), _RED)
		SideCourtTrims.cloud(on, cloth, Vector2(0.52, turn + 45.0), _RED)


static func _official(on: SideCostumePainter, cloth: SideClothChart) -> void:
	if on.s.is_lead:
		SideTrims.stand_collar(on, cloth, _WHITE)
	else:
		on.band(cloth, -0.1, 0.06, _WHITE, true)
	on.line(cloth, [Vector2(0.08, 60.0), Vector2(0.13, 0.0), Vector2(0.08, -60.0)], on.color(SidePalette.COAT_DARK), 1.2)
	SideTrims.rank_badge(on, cloth, Color("b5383c"), _GOLD)


static func _official_skirt(on: SideCostumePainter, cloth: SideClothChart) -> void:
	for turn: float in [90.0, -90.0]:
		on.line(cloth, [Vector2(0.04, turn), Vector2(1.0, turn)], on.color(SidePalette.COAT_DARK), 1.1)
	SideTrims.waves(on, cloth, 0.76, [_GOLD, _JADE, _GOLD])
	SideTrims.hem(on, cloth, on.color(SidePalette.TRIM), 0.07)


# ---- Monks and fighters ----

static func _pilgrim(on: SideCostumePainter, cloth: SideClothChart) -> void:
	SideTrims.crossed_collar(on, cloth, on.color(SidePalette.GOLD), 2.6)


static func _pilgrim_skirt(on: SideCostumePainter, cloth: SideClothChart) -> void:
	on.line(cloth, [Vector2(-0.08, -50.0), Vector2(0.4, -54.0), Vector2(1.0, -56.0)], on.color(SidePalette.COAT_DARK), 1.2)
	on.level(cloth, 0.95, on.color(SidePalette.GOLD), 1.1)


static func _karate(on: SideCostumePainter, cloth: SideClothChart) -> void:
	SideTrims.crossed_collar(on, cloth, on.color(SidePalette.GOLD), 2.6)
	on.line(cloth, [Vector2(0.45, 60.0), Vector2(0.9, 40.0)], on.color(SidePalette.COAT_DARK), 0.9)


# The knot of the belt and its two ends.
static func _karate_skirt(on: SideCostumePainter, cloth: SideClothChart) -> void:
	for way: float in [-1.0, 1.0]:
		on.border(cloth, [Vector2(-0.1, 0.0), Vector2(0.35, way * 12.0), Vector2(0.8, way * 17.0)], on.color(SidePalette.SASH), 2.0)
	on.level(cloth, 0.93, on.color(SidePalette.COAT_DARK), 0.8)


# Trousers up to the waist where no sash covers it, and a body's few lines.
static func _bare_chest(on: SideCostumePainter, cloth: SideClothChart) -> void:
	const WAIST: float = 0.79
	const UNDER_SASH: float = 1.1
	var dark := on.color(SidePalette.SKIN_DARK)
	for way: float in [-1.0, 1.0]:
		on.line(cloth, [Vector2(0.07, way * 12.0), Vector2(0.05, way * 38.0), Vector2(0.09, way * 66.0)], dark, 0.9)
		on.line(cloth, [Vector2(0.34, way * 6.0), Vector2(0.385, way * 32.0), Vector2(0.33, way * 62.0)], dark, 1.0)
		on.line(cloth, [Vector2(0.14, 180.0 + way * 30.0), Vector2(0.27, 180.0 + way * 44.0), Vector2(0.36, 180.0 + way * 24.0)], dark, 0.9)
	on.line(cloth, [Vector2(0.18, 0.0), Vector2(0.34, 0.0)], dark, 0.7)
	on.line(cloth, [Vector2(0.16, 180.0), Vector2(0.72, 180.0)], dark, 1.0)
	on.dot(cloth, Vector2(0.67, 0.0), 0.6, dark, false)
	on.below(cloth, UNDER_SASH if on.s.has_sash else WAIST, on.color(SidePalette.PANTS))
	if not on.s.has_sash:
		on.line(cloth, [Vector2(WAIST, -89.0), Vector2(1.1, -89.0)], on.color(SidePalette.PANTS_DARK), 0.9)
		on.band(cloth, WAIST - 0.02, WAIST + 0.09, on.color(SidePalette.SASH), true)


static func _night(on: SideCostumePainter, cloth: SideClothChart) -> void:
	SideTrims.crossed_collar(on, cloth, on.color(SidePalette.GOLD), 1.8)
	# A strap over the shoulder, for what is carried on the back.
	on.border(cloth, [Vector2(0.02, 62.0), Vector2(0.5, 0.0), Vector2(1.02, -60.0)], Color("6b4a3a"), 2.0)
	on.border(cloth, [Vector2(0.02, 118.0), Vector2(0.5, 180.0), Vector2(1.02, 240.0)], Color("6b4a3a"), 2.0)


# ---- Of today ----

static func _shirt(on: SideCostumePainter, cloth: SideClothChart) -> void:
	SideTrims.buttons(on, cloth, on.color(SidePalette.COAT_DARK), 6)
	SideTrims.shirt_collar(on, cloth, on.color(SidePalette.COAT))
	SideTrims.pocket(on, cloth, Vector2(0.34, 28.0), Vector2(0.5, 58.0), on.color(SidePalette.COAT_DARK))
	on.line(cloth, [Vector2(0.18, 130.0), Vector2(0.2, 180.0), Vector2(0.18, 230.0)], on.color(SidePalette.COAT_DARK), 0.9)


static func _suit(on: SideCostumePainter, cloth: SideClothChart) -> void:
	on.line(cloth, [Vector2(0.5, 2.0), Vector2(0.8, 0.0), Vector2(1.05, 10.0)], SideBrush.INK, 1.0)
	SideTrims.lapels(on, cloth, on.color(SidePalette.COAT_LIGHT).lerp(on.color(SidePalette.COAT), 0.55), Color("b3343c"), 0.52)
	for down: float in [0.6, 0.76]:
		on.dot(cloth, Vector2(down, -4.0), 0.9, on.color(SidePalette.TRIM), true)
	for way: float in [-1.0, 1.0]:
		on.line(cloth, [Vector2(0.8, way * 34.0), Vector2(0.8, way * 66.0)], SideBrush.INK, 1.0)
	if on.s.is_lead:
		on.field(cloth, [Vector2(0.355, 49.0), Vector2(0.335, 53.0), Vector2(0.35, 59.0), Vector2(0.38, 59.0), Vector2(0.385, 49.0)], _WHITE)
	else:
		on.field(cloth, [Vector2(0.33, 44.0), Vector2(0.28, 50.0), Vector2(0.33, 60.0), Vector2(0.38, 60.0), Vector2(0.38, 44.0)], _WHITE)
	on.line(cloth, [Vector2(0.7, 180.0), Vector2(1.05, 180.0)], SideBrush.INK, 0.9)


static func _tee(on: SideCostumePainter, cloth: SideClothChart) -> void:
	SideTrims.round_neck(on, cloth, on.color(SidePalette.GOLD))
	on.field(cloth, [Vector2(0.42, -180.0), Vector2(0.42, 180.0), Vector2(0.56, 180.0), Vector2(0.56, -180.0)], on.color(SidePalette.GOLD))
	on.band(cloth, 0.42, 0.56, on.color(SidePalette.GOLD))


static func _hoodie(on: SideCostumePainter, cloth: SideClothChart) -> void:
	var dark := on.color(SidePalette.COAT_DARK)
	on.line(cloth, [Vector2(0.94, -52.0), Vector2(0.78, -50.0), Vector2(0.64, -26.0), Vector2(0.64, 26.0), Vector2(0.78, 50.0), Vector2(0.94, 52.0)], dark, 1.2)
	on.band(cloth, 0.94, 1.2, on.color(SidePalette.GOLD))
	SideTrims.hood(on, cloth, on.color(SidePalette.COAT), dark)
	if on.s.is_lead:
		SideTrims.stand_collar(on, cloth, on.color(SidePalette.COAT), 1.0)


static func _trench(on: SideCostumePainter, cloth: SideClothChart) -> void:
	on.line(cloth, [Vector2(0.4, -14.0), Vector2(1.05, -14.0)], SideBrush.INK, 1.0)
	SideTrims.lapels(on, cloth, on.color(SidePalette.COAT_LIGHT), Color.TRANSPARENT, 0.4)
	for down: float in [0.52, 0.76]:
		for turn: float in [-26.0, 14.0]:
			on.dot(cloth, Vector2(down, turn), 0.9, Color("5b3a2c"), true)
	on.line(cloth, [Vector2(0.24, 100.0), Vector2(0.36, 180.0), Vector2(0.24, 260.0)], on.color(SidePalette.COAT_DARK), 1.1)


static func _trench_skirt(on: SideCostumePainter, cloth: SideClothChart) -> void:
	on.line(cloth, [Vector2(-0.05, -14.0), Vector2(1.05, -16.0)], SideBrush.INK, 1.0)
	on.line(cloth, [Vector2(0.4, 180.0), Vector2(1.05, 180.0)], SideBrush.INK, 1.0)
	for turn: float in [-26.0, 14.0]:
		on.dot(cloth, Vector2(0.14, turn), 0.9, Color("5b3a2c"), true)
	for way: float in [-1.0, 1.0]:
		on.border(cloth, [Vector2(0.18, way * 44.0), Vector2(0.36, way * 60.0)], on.color(SidePalette.COAT_LIGHT), 1.4)


static func _frock(on: SideCostumePainter, cloth: SideClothChart) -> void:
	SideTrims.round_neck(on, cloth, on.color(SidePalette.GOLD))
	for way: float in [-1.0, 1.0]:
		on.field(cloth, [Vector2(-0.06, way * 70.0), Vector2(0.12, way * 66.0), Vector2(0.2, way * 30.0), Vector2(0.1, way * 2.0), Vector2(0.0, way * 30.0)], on.color(SidePalette.GOLD), true)
	on.line(cloth, [Vector2(0.2, 180.0), Vector2(1.0, 180.0)], on.color(SidePalette.COAT_DARK), 0.9)


static func _frock_skirt(on: SideCostumePainter, cloth: SideClothChart) -> void:
	SideTrims.pleats(on, cloth, 36.0)
	SideTrims.blossoms(on, cloth, _WHITE, _GOLD, 3)
	SideTrims.hem(on, cloth, on.color(SidePalette.GOLD), 0.05)


# Tucked into the waistband of a skirt of another colour.
static func _blouse(on: SideCostumePainter, cloth: SideClothChart) -> void:
	const WAIST: float = 0.76
	SideTrims.buttons(on, cloth, on.color(SidePalette.GOLD), 4, 0.2, 0.64)
	SideTrims.shirt_collar(on, cloth, on.color(SidePalette.COAT))
	on.below(cloth, WAIST, _DENIM)
	on.band(cloth, WAIST, WAIST + 0.13, _DENIM.darkened(0.3), true)


static func _short_skirt(on: SideCostumePainter, cloth: SideClothChart) -> void:
	on.brush.fill(cloth.outline, _DENIM)
	on.shade(cloth, _DENIM.darkened(0.3))
	for turn: int in range(-168, 180, 24):
		on.line(cloth, [Vector2(0.0, turn), Vector2(1.1, turn)], _DENIM.darkened(0.35), 1.0)
	on.level(cloth, 0.86, _WHITE, 1.1)


# One piece from the shoulders to the hem: no belt, no seam at the waist.
static func _short_frock(on: SideCostumePainter, cloth: SideClothChart) -> void:
	_strew_dots(on, cloth, [0.34, 0.68], 60)
	SideTrims.round_neck(on, cloth, on.color(SidePalette.GOLD))


static func _short_frock_skirt(on: SideCostumePainter, cloth: SideClothChart) -> void:
	_strew_dots(on, cloth, [0.2, 0.44, 0.68], 40)
	on.level(cloth, 0.82, on.color(SidePalette.COAT_DARK), 1.2)
	SideTrims.hem(on, cloth, on.color(SidePalette.GOLD), 0.06)


static func _strew_dots(on: SideCostumePainter, cloth: SideClothChart, rows: Array[float], gap: int) -> void:
	for row: int in rows.size():
		for turn: int in range(-180 + gap / 2 * (row % 2), 180, gap):
			on.dot(cloth, Vector2(rows[row], turn), 0.85, _WHITE, false)


static func _pupil(on: SideCostumePainter, cloth: SideClothChart) -> void:
	SideTrims.buttons(on, cloth, on.color(SidePalette.GOLD), 5, 0.4)
	SideTrims.shirt_collar(on, cloth, on.color(SidePalette.COAT))
	on.field(cloth, [Vector2(0.32, 34.0), Vector2(0.32, 56.0), Vector2(0.4, 56.0), Vector2(0.4, 34.0)], on.color(SidePalette.GOLD))
	SideTrims.pocket(on, cloth, Vector2(0.44, 28.0), Vector2(0.58, 58.0), on.color(SidePalette.COAT_DARK))


static func _doctor(on: SideCostumePainter, cloth: SideClothChart) -> void:
	on.line(cloth, [Vector2(0.4, 0.0), Vector2(1.05, 0.0)], SideBrush.INK, 0.9)
	on.field(cloth, [Vector2(-0.12, -44.0), Vector2(0.4, 0.0), Vector2(-0.12, 44.0)], Color("8fb6d8"))
	SideTrims.lapels(on, cloth, on.color(SidePalette.COAT), Color.TRANSPARENT, 0.4)
	for down: float in [0.52, 0.72, 0.92]:
		on.dot(cloth, Vector2(down, -6.0), 0.7, on.color(SidePalette.COAT_DARK), false)
	SideTrims.pocket(on, cloth, Vector2(0.4, 28.0), Vector2(0.56, 58.0), on.color(SidePalette.COAT_DARK))
	on.line(cloth, [Vector2(0.34, 38.0), Vector2(0.48, 38.0)], Color("3f7fb0"), 1.1)


static func _doctor_skirt(on: SideCostumePainter, cloth: SideClothChart) -> void:
	on.line(cloth, [Vector2(-0.1, 0.0), Vector2(1.05, 0.0)], SideBrush.INK, 0.9)
	for way: float in [-1.0, 1.0]:
		SideTrims.pocket(on, cloth, Vector2(0.16, way * 34.0), Vector2(0.46, way * 68.0), on.color(SidePalette.COAT_DARK))
	on.line(cloth, [Vector2(0.5, 180.0), Vector2(1.05, 180.0)], on.color(SidePalette.COAT_DARK), 1.0)


static func _army(on: SideCostumePainter, cloth: SideClothChart) -> void:
	SideTrims.buttons(on, cloth, _GOLD, 5, 0.2)
	SideTrims.shirt_collar(on, cloth, on.color(SidePalette.COAT))
	if on.s.is_lead:
		SideTrims.collar_tabs(on, cloth, _RED)
	for way: float in [-1.0, 1.0]:
		if not on.s.is_lead:
			on.field(cloth, [Vector2(0.03, way * 58.0), Vector2(0.13, way * 48.0), Vector2(0.17, way * 60.0), Vector2(0.07, way * 72.0)], Color("c8352f"), true)
		SideTrims.pocket(on, cloth, Vector2(0.32, way * 24.0), Vector2(0.5, way * 58.0), SideBrush.INK)
		on.line(cloth, [Vector2(0.38, way * 24.0), Vector2(0.38, way * 58.0)], SideBrush.INK, 0.8)
	on.band(cloth, 0.76, 0.86, Color("5b4030"), true)
	on.dot(cloth, Vector2(0.81, 0.0), 1.6, _GOLD)


static func _sport(on: SideCostumePainter, cloth: SideClothChart) -> void:
	on.field(cloth, [Vector2(-0.1, -180.0), Vector2(-0.1, 180.0), Vector2(0.3, 180.0), Vector2(0.24, 90.0), Vector2(0.38, 0.0), Vector2(0.24, -90.0), Vector2(0.3, -180.0)], on.color(SidePalette.COAT_LIGHT))
	on.line(cloth, [Vector2(0.3, 180.0), Vector2(0.24, 90.0), Vector2(0.38, 0.0), Vector2(0.24, -90.0), Vector2(0.3, -180.0)], _WHITE, 1.5)
	SideTrims.stand_collar(on, cloth, on.color(SidePalette.COAT))
	on.line(cloth, [Vector2(-0.08, 0.0), Vector2(1.05, 0.0)], _WHITE, 1.1)
	for turn: float in [84.0, 96.0, -84.0, -96.0]:
		on.line(cloth, [Vector2(0.36, turn), Vector2(1.05, turn)], _WHITE, 1.0)
