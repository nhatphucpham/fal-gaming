extends SceneTree
## How a shield is carried and fought with on the side-view rig: opened
## outwards, never pulled in, with a drawn weapon that stays below the
## chin, and slung on the back until there is a fight.
## Run: godot --headless --path . --script res://Tests/side_shield_test.gd

const FIGHTS: Array[StringName] = [&"act.attack", &"act.combo", &"act.critical", &"act.block", &"act.dodge", &"act.bash", &"act.stab", &"act.parry", &"act.brace"]
const STRIKES: Array[StringName] = [&"act.attack", &"act.combo", &"act.critical", &"act.stab"]
## Joints of the approved preview, from the figure's own place.
const REFERENCE: String = "res://Tests/side_shield_reference.json"
const JOINTS: Dictionary[String, int] = {
	"pelvis": SideRig.PELVIS, "neck": SideRig.NECK, "elF": SideRig.EL, "haF": SideRig.HA, "elB": SideRig.EL_B, "haB": SideRig.HA_B,
	"knF": SideRig.KN, "anF": SideRig.AN, "knB": SideRig.KN_B, "anB": SideRig.AN_B, "tip": SideRig.TIP,
}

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
	_test_like_the_preview()
	_test_going_up_to_a_target()
	_test_leaping_back()
	_test_blows_on_a_guard()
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


# Every pose is the approved one: that preview is drawn on the scholar's body.
func _test_like_the_preview() -> void:
	const FURTHEST: float = 5.5
	for entry: Dictionary in JSON.parse_string(FileAccess.get_file_as_string(REFERENCE)):
		var look := SideLook.new(SideLook.Outfit.TUNIC, SideLook.Weapon[entry["weapon"]])
		look.body = SideBodies.Kind.SCHOLAR
		var motion := SideMotion.new(look)
		motion._pose.v[SidePose.AIM] = entry["aim"]
		motion.play(motion.weapon.get_clip(StringName(entry["clip"]), motion.body))
		motion.step(float(entry["frame"]) / SideMotion.CLIP_FPS)
		for joint: String in entry["joints"]:
			var expected := Vector2(entry["joints"][joint][0], entry["joints"][joint][1])
			var off := motion.frame.at[JOINTS[joint]] - Vector2(motion.frame.pose.v[SidePose.X], 0.0) - expected
			_check(off.length() < FURTHEST, "%s %s, seen from %d, frame %d: %s is %s off" % [entry["weapon"], entry["clip"], entry["aim"], entry["frame"], joint, off])


# The clip itself is never stretched: what is left of the way comes first.
func _test_going_up_to_a_target() -> void:
	const NEARNESS: float = 0.5
	for weapon_kind: SideLook.Weapon in SideLook.SHIELDS:
		for action_id: StringName in [&"act.attack", &"act.bash"]:
			var near := SideMotion.new(SideLook.new(SideLook.Outfit.TUNIC, weapon_kind))
			var far := SideMotion.new(SideLook.new(SideLook.Outfit.TUNIC, weapon_kind))
			var move := SideMoves.find(action_id, near.weapon, near.body)
			var own := SideMoves.APPROACHES[move.clip_id]
			far.approach = SideMoves.get_approach(move.clip_id, 160.0, far.body)
			for motion: SideMotion in [near, far]:
				motion.play(move.clip_id)
				motion.step(move.impacts[0] + SideMotion.STEP_SEC)
			var what := "%s in %s" % [SideLook.Weapon.find_key(weapon_kind), move.clip_id]
			_check(absf(far.frame.pose.v[SidePose.X] + own.y - 160.0) < NEARNESS, "%s: strikes from %.1f" % [what, far.frame.pose.v[SidePose.X]])
			_check(absf(near.frame.pose.v[SidePose.X] - own.x) < NEARNESS, "%s: without a target it goes %.1f" % [what, near.frame.pose.v[SidePose.X]])
			for motion: SideMotion in [near, far]:
				motion.step(move.seconds)
				_check(absf(motion.frame.pose.v[SidePose.X]) < NEARNESS, "%s: comes back to %.1f" % [what, motion.frame.pose.v[SidePose.X]])


# A blow is taken on the shield within a parry, not in place of it.
func _test_blows_on_a_guard() -> void:
	for action_id: StringName in [&"act.parry", &"act.brace", &"act.block"]:
		var actor := ScreenplayActor.new()
		actor.class_id = &"class.shield"
		var puppet := SidePuppet.new(actor, func() -> float: return 0.0, 1.0)
		var cue := ScreenplayCue.new()
		cue.id = action_id
		puppet.perform(cue, -1.0)
		puppet.advance(0.3, 0.0)
		puppet.take_blocked_hit()
		_check((puppet.figure.motion.clip_id == &"clip.stagger") == (action_id == &"act.block"), "%s: a blocked blow leaves %s" % [action_id, puppet.figure.motion.clip_id])
		puppet.free()


# Cut short in the leap home, it goes on from where it is.
func _test_leaping_back() -> void:
	var motion := SideMotion.new(SideLook.new(SideLook.Outfit.TUNIC, SideLook.Weapon.SHIELD))
	motion.approach = 140.0
	motion.play(motion.weapon.get_clip(&"act.bash", motion.body))
	motion.step(0.9)
	while motion._pose.v[SidePose.CLOSE] > 0.5:
		motion.step(SideMotion.STEP_SEC)
	var before := Vector2(motion.frame.pose.v[SidePose.X], motion.frame.pose.v[SidePose.Y])
	motion.approach = 0.0
	motion.play(motion.weapon.get_clip(&"act.block", motion.body))
	motion.step(SideMotion.STEP_SEC)
	var after := Vector2(motion.frame.pose.v[SidePose.X], motion.frame.pose.v[SidePose.Y])
	_check(before.y > 3.0 and before.distance_to(after) < 2.0, "a leap cut short does not jump: %s, %s" % [before, after])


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
	_check(not SideShieldShape.new(motion.frame, motion.frame.project).is_outside_seen, "%s: the shield is open when the last blow lands" % what)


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
