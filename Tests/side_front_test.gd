extends SceneTree
## Actions of the side-view rig filmed from the front: for every body, hands
## come to the face and to each other, heads stay above the ground, who falls
## lies across the picture, and a drawn sword and a bow are painted. Who has
## turned to us stays so for a gesture, not for a fight.
## Run: godot --headless --path . --script res://Tests/side_front_test.gd

const FRONT_DEG: float = 90.0
## Actions with a hand at the face, and with both hands together.
const AT_FACE: Array[StringName] = [&"act.cry", &"act.think"]
const MET: Array[StringName] = [&"act.bow", &"act.pray", &"act.thank"]
const LOW: Array[StringName] = [&"act.sit", &"act.kneel_both", &"act.huddle", &"act.plead", &"act.wail"]
## A body for every dress that carries weapons.
const DRESSES: Dictionary[SideBodies.Kind, SideLook.Outfit] = {
	SideBodies.Kind.WOMAN: SideLook.Outfit.ROBE, SideBodies.Kind.FIGHTER: SideLook.Outfit.BARE_CHEST, SideBodies.Kind.SCHOLAR: SideLook.Outfit.GOWN,
	SideBodies.Kind.STOUT: SideLook.Outfit.APRON, SideBodies.Kind.PAUPER: SideLook.Outfit.RAGS, SideBodies.Kind.OLD_MAN: SideLook.Outfit.ELDER_COAT,
}
const LYING: Array[StringName] = [&"act.fall", &"act.faint"]

var _failures: int = 0


func _initialize() -> void:
	for body_kind: SideBodies.Kind in SideBodies.Kind.values():
		_test_hands(body_kind)
		_test_low(body_kind)
	_test_side_is_left_alone()
	_test_weapons()
	_test_facing()
	if _failures == 0:
		print("side_front_test: OK")
	quit(1 if _failures > 0 else 0)


func _check(condition: bool, what: String) -> void:
	if not condition:
		_failures += 1
		push_error("side_front_test: " + what)


static func _play(look: SideLook, action_id: StringName, share: float, view_aim: float = FRONT_DEG) -> SideMotion:
	var motion := SideMotion.new(look)
	motion.view_aim = view_aim
	var clip_id := SideMoves.find(action_id, motion.weapon, motion.body).clip_id
	motion.play(clip_id)
	for _step: int in int(SideClips.get_frames(clip_id) / SideMotion.CLIP_FPS / SideMotion.STEP_SEC * share):
		motion.step(SideMotion.STEP_SEC)
	return motion


static func _make_look(body_kind: SideBodies.Kind, weapon := SideLook.Weapon.NONE) -> SideLook:
	var look := SideLook.new(DRESSES.get(body_kind, SideLook.Outfit.ROBE), weapon)
	look.body = body_kind
	return look


func _test_hands(body_kind: SideBodies.Kind) -> void:
	const FACE: float = 14.0
	const APART: float = 13.0
	var who: String = SideBodies.Kind.find_key(body_kind)
	for action_id: StringName in AT_FACE:
		var nearest := INF
		for share: float in [0.4, 0.6, 0.8]:
			var frame := _play(_make_look(body_kind), action_id, share).frame
			var face := frame.at[SideRig.NECK].lerp(frame.at[SideRig.CROWN], 0.4)
			nearest = minf(nearest, minf(frame.at[SideRig.HA].distance_to(face), frame.at[SideRig.HA_B].distance_to(face)) / frame.body.head_size)
		_check(nearest < FACE, "%s in %s keeps the hands %.1f off the face" % [who, action_id, nearest])
	# A child bows with the arms at its sides.
	for action_id: StringName in MET.slice(1) if body_kind == SideBodies.Kind.CHILD else MET:
		var frame := _play(_make_look(body_kind), action_id, 0.5).frame
		var apart := absf(frame.at[SideRig.HA].x - frame.at[SideRig.HA_B].x)
		_check(apart < APART, "%s in %s has the hands %.1f apart" % [who, action_id, apart])


func _test_low(body_kind: SideBodies.Kind) -> void:
	const LONGER: float = 1.5
	var who: String = SideBodies.Kind.find_key(body_kind)
	for action_id: StringName in LOW:
		for share: float in [0.5, 1.0]:
			var look := _make_look(body_kind)
			var motion := _play(look, action_id, share)
			_check(motion.frame.at[SideRig.CROWN].y < 0.0, "%s in %s has the head in the ground" % [who, action_id])
			var painter := SidePainter.new()
			painter.paint(motion.frame, motion.strands.points, look, SideFace.new())
			_check(painter.canvas.get_triangle_count() > 0, "%s in %s is not painted" % [who, action_id])
	_test_folded(body_kind)
	if SideBodies.get_body(body_kind).is_harmless:
		return
	for action_id: StringName in LYING:
		var at := _play(_make_look(body_kind), action_id, 1.0).frame.at
		var along := (at[SideRig.CROWN] - at[SideRig.AN]).abs()
		_check(along.x > along.y * LONGER, "%s in %s lies end on: %s" % [who, action_id, along])


# Bowed down to the ground, the hips show beside the head, not behind it.
func _test_folded(body_kind: SideBodies.Kind) -> void:
	const BESIDE: float = 9.0
	for view_aim: float in [FRONT_DEG, -FRONT_DEG]:
		var motion := _play(_make_look(body_kind), &"act.plead", 0.62, view_aim)
		var at := motion.frame.at
		var apart := at[SideRig.CROWN].x - at[SideRig.PELVIS].x
		_check(apart > BESIDE, "%s begs end on, seen from %.0f: hips %.1f from the head" % [SideBodies.Kind.find_key(body_kind), view_aim, apart])


# The approved drawings from the side know nothing of the front's rules.
func _test_side_is_left_alone() -> void:
	var frame := _play(_make_look(SideBodies.Kind.WOMAN), &"act.cry", 0.5, 0.0).frame
	_check(not frame.is_flat, "seen from the side somebody is turned")


# The blade's point and the bow's upper end, not only the hand.
func _test_weapons() -> void:
	const BOW_END: float = 29.0
	for body_kind: SideBodies.Kind in DRESSES:
		var who: String = SideBodies.Kind.find_key(body_kind)
		var swordsman := _make_look(body_kind, SideLook.Weapon.SWORD)
		var sword := _play(swordsman, &"act.raise", 0.4)
		_check(_is_painted_at(swordsman, sword, sword.frame.at[SideRig.TIP]), "%s shows no sword from the front" % who)
		var archer := _make_look(body_kind, SideLook.Weapon.BOW)
		var bow := _play(archer, &"act.shoot", 0.25)
		_check(_is_painted_at(archer, bow, bow.frame.at[SideRig.HA_B] + Vector2(0.0, -BOW_END)), "%s shows no bow from the front" % who)


static func _is_painted_at(look: SideLook, motion: SideMotion, place: Vector2) -> bool:
	const NEAR: float = 5.0
	var painter := SidePainter.new()
	painter.paint(motion.frame, motion.strands.points, look, SideFace.new())
	for point: Vector2 in painter.canvas.get_points():
		if point.distance_to(place) < NEAR:
			return true
	return false


func _test_facing() -> void:
	for clip_id: StringName in SideMoves.TO_US_CLIPS + SideMoves.AIMED_CLIPS:
		_check(SideClips.has_clip(clip_id), "there is no clip %s" % clip_id)
	_check(SideMoves.keeps_facing(&"clip.cry", FRONT_DEG), "who faces us turns aside to cry")
	_check(not SideMoves.keeps_facing(&"clip.cry", -FRONT_DEG), "who faces away cries with their back to us")
	_check(SideMoves.keeps_facing(&"clip.bow", -FRONT_DEG), "a bow does not go with every turn")
	_check(not SideMoves.keeps_facing(&"clip.combo", FRONT_DEG), "a fight goes towards us")
	_check(SideMoves.keeps_facing(&"clip.point", FRONT_DEG), "who faces us does not point at us")
	_check(not SideMoves.keeps_facing(&"clip.point", FRONT_DEG, true), "who points at somebody points at us")
