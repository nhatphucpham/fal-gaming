class_name StageLook
extends RefCounted
## Dresses a ScreenplayActor: builds its own RigKit (hair, hat, dress and a
## moving face) and palette from the class's kit, and registers them so the
## board's UnitFigure and PoseAnimator can draw it. Keep it as long as the
## figure lives, then call release().
## [codeblock]
## var look := StageLook.new(actor)
## figure.unit = look.unit
## look.face.mood_id = &"mood.angry"
## [/codeblock]

## Race colours: skin, hair, eyes; `has_fur` adds ears and a muzzle.
const RACES: Dictionary[StringName, Dictionary] = {
	&"race.human": {"skin": RigPalette.SKIN, "hair": RigPalette.HAIR, "eyes": Color("4a2f22")},
	&"race.wolf": {"skin": UnitPainter.FUR, "hair": UnitPainter.FUR_DARK, "eyes": Color("e0a02c"), "has_fur": true},
	&"race.fox": {"skin": Color("d98445"), "hair": Color("8c4322"), "eyes": Color("4f8f4a"), "has_fur": true},
	&"race.demon": {"skin": Color("b8615a"), "hair": Color("2a1c2c"), "eyes": Color("e8c02c")},
	&"race.dragon": {"skin": Color("6fa79a"), "hair": Color("23414a"), "eyes": Color("d99a1e")},
	&"race.stone": {"skin": Color("a7a29a"), "hair": Color("6b665f"), "eyes": Color("58b0c8")},
	&"race.wood": {"skin": Color("a98a62"), "hair": Color("4d6a34"), "eyes": Color("5f8f3a")},
	&"race.ghost": {"skin": Color("cfdde6"), "hair": Color("e8eef2"), "eyes": Color("6a8fc0")},
}
const HEADGEAR: Dictionary[StringName, Dictionary] = {
	&"hat.helm": {"plume": true}, &"hat.iron": {"iron": true, "cheeks": true}, &"hat.feather": {"feathers": true},
}
## Hats sitting on bare hair, painted by StageHair.
const BARE_HATS: Array[StringName] = [&"hat.none", &"hat.crown", &"hat.band", &"hat.scholar", &"hat.turban", &"hat.kerchief"]
const CLASS_HATS: Dictionary[StringName, StringName] = {
	&"class.sword": &"hat.helm", &"class.shield": &"hat.iron", &"class.spear": &"hat.cone", &"class.archer": &"hat.hood",
	&"class.mage": &"hat.wizard", &"class.cavalry": &"hat.feather", &"class.plain": &"hat.none",
}
## The archer's bow arm (elbow, fist) held out the way it looks: a stage
## fight goes across the frame, not down the board.
const BOW_ACROSS: Array[Vector2] = [Vector2(3.0, -12.5), Vector2(13.0, -15.5)]
## Begins the id of every look, in UnitPainter and the mesh cache.
const LOOK_PREFIX: String = "look."
const RED_HUE_SPAN: float = 0.06
const DARK_SASH := Color("2e2a3c")

var unit := UnitData.new()
var face := StageFace.new()

var _actor: ScreenplayActor
var _hair_id: StringName
var _hat_id: StringName


func _init(actor: ScreenplayActor) -> void:
	_actor = actor
	_hair_id = actor.hair_id
	_hat_id = actor.hat_id
	if _hat_id == &"":
		_hat_id = CLASS_HATS.get(actor.class_id, &"hat.none") if _hair_id == &"" else &"hat.none"
	if _hair_id == &"":
		_hair_id = &"hair.long" if actor.gender == &"gender.female" else &"hair.short"
	var race := RACES[actor.race_id]
	face.eye_color = actor.eye_color if actor.eye_color.a > 0.0 else race["eyes"]
	face.has_lashes = actor.gender == &"gender.female"
	face.has_beard = actor.has_beard
	unit.race_id = StringName(LOOK_PREFIX + "%s" % actor.get_look_key().md5_text())
	unit.class_id = StringName("stage.%d" % get_instance_id())
	UnitPainter.add_look(unit.race_id, _make_colors(race))
	RigKit.add_kit(unit.class_id, _make_kit())


## Lets go of the kit; the figure must be gone.
func release() -> void:
	RigKit.remove_kit(unit.class_id)


## Frees what was drawn for the stage's looks, once no stage is left.
static func forget_all() -> void:
	RigPainter.forget_looks(LOOK_PREFIX)


func get_coat_color() -> Color:
	return _actor.coat_color if _actor.coat_color.a > 0.0 else RigPalette.TUNIC


func _make_colors(race: Dictionary) -> Dictionary:
	var coat := get_coat_color()
	var coat_dark := RigPalette.mix(coat, RigPalette.SHADE, 0.28)
	var swaps: Array[Array] = []
	if _actor.coat_color.a > 0.0:
		swaps = [[RigPalette.PLUM, coat], [RigPalette.PLUM_DARK, coat_dark], [RigPalette.MOSS, coat], [RigPalette.MOSS_DARK, coat_dark], [RigPalette.VEST, coat_dark]]
		if _is_red(coat):
			# A red sash would vanish on a red coat.
			swaps.append([RigPalette.VERMILION, DARK_SASH])
	return {
		"skin": _actor.skin_color if _actor.skin_color.a > 0.0 else race["skin"],
		"hair": _actor.hair_color if _actor.hair_color.a > 0.0 else race["hair"],
		"tunic": coat, "tunic_dark": coat_dark, "mount": RigPalette.HORSE, "mount_dark": RigPalette.HORSE_DARK,
		"has_fur": race.get("has_fur", false), "swaps": swaps,
	}


func _make_kit() -> RigKit:
	var kit := RigKit.make_kit(_actor.class_id)
	var changes := {
		&"head": {"detail": Callable(StageLook, &"paint_head").bind(_hair_id, _hat_id, _actor.race_id), "depends": RigPiece.USES_VIEW | RigPiece.USES_SWAY, "sway_period_sec": 0.5},
		&"face": {"paint": Callable(face, &"paint"), "is_live": true},
	}
	var drop: Array[StringName] = []
	if _wears_robe():
		_put_on_robe(changes, drop)
	var extra: Array[RigPiece] = []
	if StageHair.FALLS.has(_hair_id):
		extra.append(_make_fall())
	kit.pieces = RigKit.remix(kit.pieces, changes, drop, extra)
	if _actor.class_id == &"class.archer":
		_aim_across(kit)
	return kit


# A coat colour asked for shows best on a robe; armour keeps the plate.
func _wears_robe() -> bool:
	if _actor.class_id == &"class.cavalry" or _actor.class_id == &"class.mage" or _actor.dress_id == &"build.armor":
		return false
	return _actor.dress_id == &"build.robe" or _actor.coat_color.a > 0.0 or _actor.class_id == &"class.plain"


func _put_on_robe(changes: Dictionary, drop: Array[StringName]) -> void:
	changes[&"torso"] = {"detail": Callable(RigTorso, &"dress").bind({"armor": &"robe"}), "depends": RigPiece.USES_VIEW}
	changes[&"skirt"] = {
		"color": RigPalette.TUNIC, "path": Callable(StageLook, &"robe_path").bind(_actor.dress_id == &"build.robe"),
		"detail": Callable(StageLook, &"robe_detail").bind(_actor.dress_id == &"build.robe"),
	}
	drop.append_array([&"pauldron", &"pauldronB", &"scarf"])


static func _aim_across(kit: RigKit) -> void:
	var stance := KitArcher.aim(BOW_ACROSS, Vector2(8.0, -7.5), Vector2(6.0, -14.8), {"head": 2})
	var full := KitArcher.aim(BOW_ACROSS, Vector2(2.0, -8.0), Vector2(-1.5, -14.8), {"head": 2, "hip": 25.4, "torso": -2})
	var loosed := KitArcher.aim(BOW_ACROSS, Vector2(0.5, -9.0), Vector2(-5.0, -16.0), {"head": 2, "hip": 25.4, "torso": -3, "draw": 0, "nock": 0})
	kit.stance[RigSolver.VIEW_FRONT] = stance
	kit.clips[&"attackDown"] = KitArcher.make_attack(stance, full, loosed)
	kit.clips[&"skillDown"] = KitArcher.make_skill(stance, full, loosed)


func _make_fall() -> RigPiece:
	var fall := RigPiece.make(&"hair_fall", RigSolver.HEAD, 1.5, 6.5)
	fall.paint = Callable(StageHair, &"paint_fall").bind(_hair_id)
	fall.depends = RigPiece.USES_SWAY
	fall.sway_period_sec = 0.55
	return fall.with_members({})


static func paint_head(mesh: RigMesh, args: RigPiece.Args, hair_id: StringName, hat_id: StringName, race_id: StringName) -> void:
	var gear := Callable(StageLook, &"_paint_gear").bind(hair_id, hat_id)
	RigHeads.dress_head(mesh, args, gear)
	StageHair.paint_horns(mesh, race_id)


static func _paint_gear(mesh: RigMesh, args: RigPiece.Args, hair_id: StringName, hat_id: StringName) -> void:
	if BARE_HATS.has(hat_id):
		StageHair.paint_bare(mesh, args, hair_id, hat_id)
	elif hat_id == &"hat.cone":
		RigHeads.war_hat(mesh, args)
	elif hat_id == &"hat.hood":
		RigHeads.hood(mesh, args)
	elif hat_id == &"hat.wizard":
		RigHeads.mage_hat(mesh, args, false)
	else:
		RigHeads.helm(mesh, args, HEADGEAR[hat_id])


## The lower robe: to the feet, or to the knees for a fighter's coat.
static func robe_path(path: RigPath, _args: RigPiece.Args, is_long: bool) -> void:
	var low := 20.6 if is_long else 12.6
	var half := 9.8 if is_long else 8.8
	path.move_to(-6.4, -1).line_to(6.4, -1).line_to(half, low).quad_to(0, low + 2, -half, low).close()


static func robe_detail(mesh: RigMesh, _args: RigPiece.Args, is_long: bool) -> void:
	var low := 19.0 if is_long else 11.0
	var half := 9.4 if is_long else 8.4
	mesh.stroke(RigPath.new().move_to(-half, low).quad_to(0, low + 2, half, low), RigPalette.GOLD, 1.0)
	mesh.stroke(RigPath.new().move_to(1.2, 1).line_to(1.7, low + 1).move_to(-4, 2).line_to(-half * 0.62, low), RigPalette.TUNIC_DARK, 0.8)


static func _is_red(color: Color) -> bool:
	return color.s > 0.45 and (color.h < RED_HUE_SPAN or color.h > 1.0 - RED_HUE_SPAN)
