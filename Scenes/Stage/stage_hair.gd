class_name StageHair
extends RefCounted
## Hair and hats of stage characters, over RigHeads' own headgear: hair
## styles for bare heads, crowns, headbands, horns and fur ears. Head
## space, see RigHeads; colours go through the character's palette.

const HORN := Color("efe0c0")
const LEAF := Color("6f9a4a")
## The mane behind the body, by hair style: how far down it falls.
const FALLS: Dictionary[StringName, float] = {&"hair.long": 17.0, &"hair.tail": 12.0, &"hair.wild": 5.0}


## The top of a bare head: `hair_id` and what sits on it (`hat_id`).
static func paint_bare(mesh: RigMesh, args: RigPiece.Args, hair_id: StringName, hat_id: StringName) -> void:
	var is_back := args.view == RigSolver.VIEW_BACK
	if hair_id != &"hair.bald":
		if is_back:
			mesh.fill_stroke(RigPath.new().ellipse(0, -9, 7.8, 8.0, 0, 0, 7), RigPalette.HAIR, 0.7)
		else:
			_cap(mesh, hair_id == &"hair.wild")
	match hair_id:
		&"hair.long":
			if not is_back:
				# A lock before each ear.
				mesh.fill_stroke(RigPath.new().move_to(-7.7, -9).quad_to(-8.6, -2, -7.4, 3.4).quad_to(-5.6, -1, -5.4, -7).close(), RigPalette.HAIR, 0.6)
				mesh.fill_stroke(RigPath.new().move_to(7.9, -9).quad_to(8.8, -3, 7.9, 1.6).quad_to(6.8, -2, 6.8, -7).close(), RigPalette.HAIR, 0.6)
		&"hair.bun":
			mesh.fill_stroke(RigPath.new().ellipse(-0.4, -18.4, 3.6, 3.0, 0, 0, 7), RigPalette.HAIR, 0.7)
			mesh.stroke(RigPath.new().move_to(-5.2, -20.0).line_to(4.6, -17.0), RigPalette.GOLD, 1.0, true)
			mesh.fill(RigPath.new().arc(-5.4, -20.1, 1.0, 0, 7), RigPalette.VERMILION)
		&"hair.tail":
			mesh.fill_stroke(RigPath.new().ellipse(-3.0, -16.6, 2.4, 1.9, -0.5, 0, 7), RigPalette.VERMILION, 0.6)
	match hat_id:
		&"hat.crown":
			_crown(mesh)
		&"hat.band":
			mesh.fill(RigPath.new().move_to(-7.6, -12.2).quad_to(0.4, -10.4, 7.8, -12.0).line_to(7.8, -10.0).quad_to(0.4, -8.6, -7.6, -10.2).close(), RigPalette.VERMILION)
			mesh.fill(RigPath.new().arc(2.2, -10.4, 1.1, 0, 7), RigPalette.GOLD)


## The hair falling behind the body (a piece of its own, swaying).
static func paint_fall(mesh: RigMesh, args: RigPiece.Args, hair_id: StringName) -> void:
	var length: float = FALLS[hair_id]
	var sway := args.sway * 1.4
	if hair_id == &"hair.tail":
		mesh.shape(RigPath.new().move_to(-3.0, -18.4).quad_to(-13.4, -20.0, -12.6 + sway * 0.6, -6.0).quad_to(-11.8 + sway, length * 0.5, -14.6 + sway * 1.6, length)
			.quad_to(-7.0 + sway, length * 0.6, -8.0 + sway * 0.4, -7.0).quad_to(-7.4, -12.6, -2.4, -14.6).close(), RigPalette.HAIR, 1.4)
		return
	var half := 8.4 if hair_id == &"hair.long" else 9.8
	mesh.shape(RigPath.new().move_to(-7.4, -12).quad_to(-half - 1.4, -2, -half + sway * 0.5, length * 0.55).quad_to(-half + 1.0 + sway, length * 0.9, -half + 2.6 + sway * 1.5, length)
		.quad_to(-1.0 + sway, length * 0.86, 1.4 + sway, length * 0.94).quad_to(half - 2.0 + sway, length * 0.8, half - 0.8 + sway * 0.5, length * 0.5)
		.quad_to(half + 1.2, -2, 7.4, -12).close(), RigPalette.HAIR, 1.4)


## What a race wears on its head by nature, over any hair or hat.
static func paint_horns(mesh: RigMesh, race_id: StringName) -> void:
	match race_id:
		&"race.demon":
			for side: float in [-1.0, 1.0]:
				mesh.shape(RigPath.new().move_to(side * 2.8, -14.8).quad_to(side * 5.6, -21, side * 11.0, -22.6).quad_to(side * 9.6, -16.6, side * 6.2, -12.4).close(), HORN, 1.4)
		&"race.dragon":
			for side: float in [-1.0, 1.0]:
				mesh.shape(RigPath.new().move_to(side * 2.2, -15.0).quad_to(side * 3.2, -21, side * 7.4, -25.4).line_to(side * 7.2, -20.4).line_to(side * 10.4, -20.6)
					.quad_to(side * 7.6, -17.4, side * 5.0, -13.4).close(), HORN, 1.4)
		&"race.wood":
			for leaf: Vector3 in [Vector3(-4.6, -17.0, -0.9), Vector3(0.4, -18.8, 0.0), Vector3(5.0, -17.0, 0.9)]:
				var at := Vector2(leaf.x, leaf.y)
				mesh.fill_stroke(RigPath.new().ellipse(at.x, at.y, 1.7, 3.6, leaf.z, 0, 7), LEAF, 0.7)


static func _cap(mesh: RigMesh, is_wild: bool) -> void:
	var path := RigPath.new().move_to(-7.6, -5.6)
	if is_wild:
		path.line_to(-10.4, -9.6).line_to(-8.2, -11.4).line_to(-11.0, -16.0).line_to(-6.4, -15.4).line_to(-6.2, -20.4).line_to(-1.8, -17.0) \
			.line_to(1.4, -21.4).line_to(3.4, -16.8).line_to(8.6, -18.6).line_to(7.6, -13.6).line_to(10.4, -11.4).line_to(7.9, -7.2)
	else:
		path.quad_to(-9.2, -17.0, 0.4, -17.2).quad_to(9.0, -16.8, 8.0, -7.2)
	path.quad_to(6.9, -10.8, 3.6, -11.6).quad_to(2.0, -10.0, 0.2, -10.2).quad_to(-1.4, -9.2, -3.4, -9.4).quad_to(-5.4, -8.6, -5.6, -4.6).close()
	mesh.fill_stroke(path, RigPalette.HAIR, 0.7)
	mesh.alpha = 0.22
	mesh.stroke(RigPath.new().move_to(-4.4, -14.2).quad_to(0.4, -16.4, 5.0, -14.0), Color.WHITE, 1.1, true)
	mesh.alpha = 1.0


static func _crown(mesh: RigMesh) -> void:
	mesh.shape(RigPath.new().move_to(-5.4, -14.2).line_to(-6.4, -20.6).line_to(-2.8, -17.6).line_to(0.3, -22.4).line_to(3.4, -17.6).line_to(7.0, -20.6).line_to(6.0, -14.2)
		.quad_to(0.3, -12.8, -5.4, -14.2).close(), RigPalette.GOLD, 1.3)
	mesh.fill(RigPath.new().arc(0.3, -16.2, 1.2, 0, 7), RigPalette.VERMILION)
