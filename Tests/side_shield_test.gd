extends SceneTree
## How a shield is carried and fought with on the side-view rig: opened
## outwards, never pulled in, with a drawn weapon that stays below the
## chin, and slung on the back until there is a fight.
## Run: godot --headless --path . --script res://Tests/side_shield_test.gd

const FIGHTS: Array[StringName] = [&"act.attack", &"act.combo", &"act.critical", &"act.block", &"act.dodge"]
const STRIKES: Array[StringName] = [&"act.attack", &"act.combo", &"act.critical"]

var _failures: int = 0


func _initialize() -> void:
	for body_kind: SideBodies.Kind in SideBodies.Kind.values():
		if SideBodies.get_body(body_kind).is_harmless:
			continue
		for weapon_kind: SideLook.Weapon in SideLook.SHIELDS:
			var look := SideLook.new(SideLook.Outfit.ROBE, weapon_kind)
			look.body = body_kind
			_test_fights(look)
			_test_carrying(look)
	for body_kind: SideBodies.Kind in [SideBodies.Kind.WOMAN, SideBodies.Kind.STOUT]:
		_test_above_ground(body_kind)
	for weapon_kind: SideLook.Weapon in SideLook.SHIELDS:
		_test_leaving_a_guard(weapon_kind)
	if _failures == 0:
		print("side_shield_test: OK")
	quit(1 if _failures > 0 else 0)


func _check(condition: bool, what: String) -> void:
	if not condition:
		_failures += 1
		push_error("side_shield_test: " + what)


static func _name(look: SideLook) -> String:
	return "%s with %s" % [SideBodies.Kind.find_key(look.body), SideLook.Weapon.find_key(look.weapon)]


# The hand stays by the shoulder, a thrust ends at the chin at most, and the shield before the chest; when a
# blow lands the shield is open or, struck with, seen from outside.
func _test_fights(look: SideLook) -> void:
	const OVER_SHOULDER: float = 8.0
	const NEAREST: float = 4.0
	const SETTLED_SEC: float = 0.25
	for action_id: StringName in FIGHTS:
		var motion := SideMotion.new(look)
		var move := SideMoves.find(action_id, motion.weapon, motion.body)
		var what := "%s in %s" % [_name(look), move.clip_id]
		motion.play(move.clip_id)
		var highest := INF
		var nearest := INF
		while not motion.has_ended() and motion._clip_frame / SideMotion.CLIP_FPS < move.seconds:
			motion.step(SideMotion.STEP_SEC)
			var frame := motion.frame
			highest = minf(highest, frame.at[SideRig.HA].y - frame.at[SideRig.SH].y)
			if motion._clip_frame / SideMotion.CLIP_FPS > SETTLED_SEC:
				nearest = minf(nearest, frame.at[SideRig.HA_B].x - frame.at[SideRig.NECK].x)
		_check(highest > -OVER_SHOULDER, "%s: the weapon hand is %.1f over the shoulder" % [what, -highest])
		_check(nearest > NEAREST, "%s: the shield is pulled in to %.1f" % [what, nearest])
		if STRIKES.has(action_id):
			_check_opened(look, move, what)


# With no scabbard to go to, the sword never goes into the ground, whatever
# its bearer does and however low.
func _test_above_ground(body_kind: SideBodies.Kind) -> void:
	const NEAR_LINE: float = 8.0
	const LONGEST_SEC: float = 3.5
	var look := SideLook.new(SideLook.Outfit.ROBE, SideLook.Weapon.SHIELD)
	look.body = body_kind
	var postures: Dictionary[SideMotion.Posture, Array] = {SideMotion.Posture.STANDING: [], SideMotion.Posture.KNEELING: SideGestures.KNEELING, SideMotion.Posture.SEATED: SideGestures.SEATED}
	for action_id: StringName in SideMoves.CLIPS:
		for posture: SideMotion.Posture in postures:
			var motion := SideMotion.new(look)
			var id := SideMoves.find(action_id, motion.weapon, motion.body).clip_id
			if posture != SideMotion.Posture.STANDING and not postures[posture].has(id):
				continue
			motion.play(id, true, posture)
			var lowest := -INF
			while not motion.has_ended() and motion.get_seconds() < LONGEST_SEC:
				motion.step(SideMotion.STEP_SEC)
				lowest = maxf(lowest, motion.frame.at[SideRig.TIP].y)
			_check(lowest < NEAR_LINE, "%s in %s, posture %d: the point is %.1f in the ground" % [_name(look), id, posture, lowest])


# Turned to us, a guard eases into the walk like any other pose.
func _test_leaving_a_guard(weapon_kind: SideLook.Weapon) -> void:
	const MOST: float = 2.5
	var motion := SideMotion.new(SideLook.new(SideLook.Outfit.ROBE, weapon_kind))
	motion.play(&"clip.turn_us")
	motion.step(1.5)
	motion.play(motion.weapon.get_clip(&"act.block", motion.body))
	motion.step(1.0)
	motion.go(SideMotion.Gait.WALK)
	for joint: int in [SideRig.TIP, SideRig.TOE, SideRig.TOE_B]:
		var before := motion.frame.at[joint]
		motion.step(SideMotion.STEP_SEC)
		_check(motion.frame.at[joint].distance_to(before) < MOST, "%s: joint %d jumps %.1f" % [SideLook.Weapon.find_key(weapon_kind), joint, motion.frame.at[joint].distance_to(before)])


# A critical begins with a push of the shield's face.
func _check_opened(look: SideLook, move: SideMoves.Move, what: String) -> void:
	var motion := SideMotion.new(look)
	motion.play(move.clip_id)
	motion.step(move.impacts[-1])
	_check(motion.frame.pose.v[SidePose.SLUNG] == 0.0, "%s: the shield is in the hand" % what)
	_check(not SideShieldShape.new(motion.frame).is_outside_seen, "%s: the shield is open when the last blow lands" % what)


func _test_carrying(look: SideLook) -> void:
	const PLUMB: float = 3.0
	var is_slung := look.weapon in [SideLook.Weapon.SLUNG_SHIELD, SideLook.Weapon.SLUNG_SPEAR_SHIELD]
	var motion := SideMotion.new(look)
	_check(motion.weapon.is_worn == false and not motion.is_sword_out(), "%s: there is nothing to put away" % _name(look))
	for gait: SideMotion.Gait in [SideMotion.Gait.NONE, SideMotion.Gait.WALK, SideMotion.Gait.RUN]:
		if gait != SideMotion.Gait.NONE:
			motion.go(gait)
		for _step: int in 120:
			motion.travel += 0.5
			motion.step(SideMotion.STEP_SEC)
		var frame := motion.frame
		var v := frame.pose.v
		var what := "%s, gait %d" % [_name(look), gait]
		_check(v[SidePose.SLUNG] == (1.0 if is_slung else 0.0), "%s: the shield is where it belongs" % what)
		_check(v[SidePose.SHEATHED] == 0.0 or v[SidePose.HOLD] > 0.0, "%s: the weapon is drawn" % what)
		var tip := frame.at[SideRig.TIP]
		if gait == SideMotion.Gait.RUN:
			_check(tip.x > frame.at[SideRig.HA].x + 10.0, "%s: the point goes ahead" % what)
		elif v[SidePose.HOLD] > 0.0:
			_check(absf(tip.x - frame.at[SideRig.BUTT].x) < PLUMB * 2.0, "%s: the spear stands upright" % what)
			_check(frame.at[SideRig.HA].x > frame.at[SideRig.SH].x + 8.0, "%s: held out before the body" % what)
