extends SceneTree
## Dying, fainting, hunger and thirst on the side-view rig, for every body: who has died does not move again, who has fainted still
## breathes, a shaft slips out of the hand and stays on the ground, and hunger
## and thirst go on. Who is down already does not stand up first.
## Run: godot --headless --path . --script res://Tests/side_frail_test.gd

const WORDS: Dictionary[String, StringName] = {
	"chết": &"act.die", "gục chết": &"act.die", "trút hơi thở cuối cùng": &"act.die", "ngã": &"act.fall", "gục ngã": &"act.fall",
	"xỉu": &"act.faint", "bất tỉnh": &"act.faint", "khát": &"act.thirsty", "khát nước": &"act.thirsty", "đói": &"act.hungry", "đói bụng": &"act.hungry",
}
## The clips are the same for all: with these every weapon is tried, and how
## it goes on from lying.
const _BODIES_FOR_ALL: Array[SideBodies.Kind] = [SideBodies.Kind.CHILD, SideBodies.Kind.OLD_MAN]
const _FEW_WEAPONS: Array[SideLook.Weapon] = [SideLook.Weapon.NONE, SideLook.Weapon.SPEAR, SideLook.Weapon.STAFF]
const LOWEST_HIP: float = 12.0
## The ends of a shaft on the ground are this near to it.
const ON_GROUND: float = 7.0
## No elbow or hand goes further than this into it.
const IN_GROUND: float = 8.0

var _failures: int = 0


func _initialize() -> void:
	for body_kind: SideBodies.Kind in SideBodies.Kind.values():
		var has_all := _BODIES_FOR_ALL.has(body_kind)
		for weapon_kind: SideLook.Weapon in SideLook.Weapon.values() if has_all else _FEW_WEAPONS:
			if weapon_kind != SideLook.Weapon.NONE and SideBodies.get_body(body_kind).is_harmless:
				continue
			var look := SideLook.new(SideLook.Outfit.ROBE, weapon_kind)
			look.body = body_kind
			for action_id: StringName in [&"act.die", &"act.faint"]:
				_test_down(look, action_id, SideMotion.Posture.STANDING)
				if has_all:
					_test_down(look, action_id, SideMotion.Posture.LYING)
			if weapon_kind <= SideLook.Weapon.SPEAR:
				_test_want(look)
	_test_belly()
	_test_words()
	_test_puppet()
	if _failures == 0:
		print("side_frail_test: OK")
	quit(1 if _failures > 0 else 0)


func _check(condition: bool, what: String) -> void:
	if not condition:
		_failures += 1
		push_error("side_frail_test: " + what)


static func _name(look: SideLook, action_id: StringName) -> String:
	return "%s with %s in %s" % [SideBodies.Kind.find_key(look.body), SideLook.Weapon.find_key(look.weapon), action_id]


static func _run(motion: SideMotion, seconds: float) -> void:
	for _step: int in int(seconds / SideMotion.STEP_SEC):
		motion.step(SideMotion.STEP_SEC)


func _test_down(look: SideLook, action_id: StringName, posture: SideMotion.Posture) -> void:
	const DOWN_SEC: float = 5.0
	const HIGHEST_FROM_LYING: float = 16.0
	const BREATH_SEC: float = 1.4
	var is_lying := posture == SideMotion.Posture.LYING
	var who := _name(look, action_id) + (" from lying" if is_lying else "")
	var motion := SideMotion.new(look)
	if is_lying:
		motion.play(SideMoves.find(&"act.lie", motion.weapon, motion.body).clip_id)
		_run(motion, 2.5)
	var id := SideMoves.find(action_id, motion.weapon, motion.body).clip_id
	motion.play(SideGestures.get_instead(id, posture), true, posture)
	var highest := 0.0
	for _step: int in int(DOWN_SEC / SideMotion.STEP_SEC):
		motion.step(SideMotion.STEP_SEC)
		highest = maxf(highest, motion.frame.pose.v[SidePose.HY])
	var v := motion.frame.pose.v
	_check(v[SidePose.HY] < LOWEST_HIP, "%s is not down: %.1f" % [who, v[SidePose.HY]])
	_check(not is_lying or highest < HIGHEST_FROM_LYING, "%s stands up first: %.1f" % [who, highest])
	_check(roundi(v[SidePose.FEEL]) == SideFeeling.Kind.LIFELESS, "%s has a living face" % who)
	if int(v[SidePose.HOLD]) > 0 and not SideShaft.RODS.has(int(v[SidePose.HOLD])):
		_check(v[SidePose.LOOSE] > 0.0, "%s still holds the shaft" % who)
		for end: int in [SideRig.BUTT, SideRig.TIP]:
			_check(absf(motion.frame.at[end].y) < ON_GROUND, "%s: an end of the shaft is %.1f off the ground" % [who, -motion.frame.at[end].y])
	for joint: int in [SideRig.EL, SideRig.WR, SideRig.EL_B, SideRig.WR_B]:
		_check(motion.frame.at[joint].y < IN_GROUND, "%s: an arm is %.1f in the ground" % [who, motion.frame.at[joint].y])
	var chest := v[SidePose.BD]
	var most := 0.0
	for _step: int in int(BREATH_SEC / SideMotion.STEP_SEC):
		motion.step(SideMotion.STEP_SEC)
		most = maxf(most, absf(motion.frame.pose.v[SidePose.BD] - chest))
	if action_id == &"act.die":
		_check(most < 0.01, "%s moves again: %.2f" % [who, most])
	else:
		_check(most > 0.3, "%s does not breathe: %.2f" % [who, most])


# A round trunk lying down stays whole: as thick as a body everywhere, and
# pressed flat on the ground when the belly is under it.
func _test_belly() -> void:
	const THINNEST: float = 12.0
	const LOWEST: float = 12.0
	var look := SideLook.new(SideLook.Outfit.APRON, SideLook.Weapon.NONE)
	look.body = SideBodies.Kind.STOUT
	for action_id: StringName in [&"act.lie", &"act.fall", &"act.die", &"act.faint"]:
		var motion := SideMotion.new(look)
		motion.play(SideMoves.find(action_id, motion.weapon, motion.body).clip_id)
		_run(motion, 3.0)
		var thinnest := INF
		var lowest := -INF
		for _step: int in 120:
			motion.step(SideMotion.STEP_SEC)
			var shape := SideStoutShape.new(motion.frame)
			for index: int in range(4, SideStoutShape.RINGS + 1):
				var t := SideStoutShape.HEM * index / SideStoutShape.RINGS
				thinnest = minf(thinnest, shape.across(t, 0.0).distance_to(shape.across(t, 1.0)))
				lowest = maxf(lowest, maxf(shape.across(t, 0.0).y, shape.across(t, 1.0).y))
		_check(thinnest > THINNEST, "%s: a trunk %.1f thick" % [_name(look, action_id), thinnest])
		_check(lowest < LOWEST, "%s: the trunk is %.1f in the ground" % [_name(look, action_id), lowest])


# On their feet, and it does not end.
func _test_want(look: SideLook) -> void:
	for action_id: StringName in [&"act.hungry", &"act.thirsty"]:
		var motion := SideMotion.new(look)
		motion.play(SideMoves.find(action_id, motion.weapon, motion.body).clip_id)
		_run(motion, 7.0)
		_check(not motion.has_ended() and SideFrailClips.clips.has(motion.clip_id), "%s ends" % _name(look, action_id))
		_check(motion.frame.pose.v[SidePose.HY] > 40.0, "%s is not standing" % _name(look, action_id))


func _test_words() -> void:
	for words: String in WORDS:
		var play := ScreenplayParser.parse("Nhân vật Na: nữ\nCảnh: rừng trúc\nNa %s\n" % words)
		_check(play.problems.is_empty(), "'%s': %s" % [words, play.problems])
		var found: Array = play.cues.map(func(cue: ScreenplayCue) -> StringName: return cue.id)
		_check(found.has(WORDS[words]), "'%s' means %s" % [words, found])


# The dead stay down, whatever hits them, until told to rise.
func _test_puppet() -> void:
	var actor: ScreenplayActor = ScreenplayParser.parse("Nhân vật Na: nữ\nCảnh: rừng trúc\nNa: Chào.").cast["Na"]
	var puppet := SidePuppet.new(actor, func() -> float: return 0.0, 1.0)
	for action_id: StringName in [&"act.die", &"act.rise"]:
		var cue := ScreenplayCue.new()
		cue.id = action_id
		puppet.perform(cue, -1.0)
		for _step: int in 360:
			puppet.advance(1.0 / 60.0, 0.0)
		_check(puppet.is_down() == (action_id == &"act.die"), "after %s down is %s" % [action_id, puppet.is_down()])
	puppet.free()
