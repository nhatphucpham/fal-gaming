extends SceneTree

# Children on the side-view rig: scripts cast and dress them, they never
# hold a weapon or strike whatever is asked, their own actions keep faces,
# hands and feet in place, and they are as small as they should be.

const HARMLESS_TALL := Vector2(52.0, 66.0) ## Beside a woman of 100, buns not counted.

var _failures: int = 0


func _initialize() -> void:
	_test_words()
	_test_refusals()
	_test_harmless()
	_test_pace()
	_test_arms_rise_in_front()
	_test_clip_faces()
	_test_actor_size()
	if _failures == 0:
		print("side_child_test: OK")
	quit(1 if _failures > 0 else 0)


func _check(condition: bool, what: String) -> void:
	if not condition:
		_failures += 1
		push_error("side_child_test: " + what)


static func _parse(lines: String) -> Screenplay:
	return ScreenplayParser.parse(lines + "\nCảnh: rừng trúc\n")


func _test_words() -> void:
	var play := _parse("""Nhân vật Đậu: bé gái
Nhân vật Tí: cậu bé, áo xanh
Nhân vật Na: nữ, trẻ con, tóc ngắn
Nhân vật Tèo: em bé, nam, đầu trọc
Nhân vật Mận: nữ, trẻ em, tóc trái đào, áo choàng
Nhân vật Lùn: nam, nhỏ bé
Đậu vẫy tay
Tí nhảy chân sáo tới giữa
Na vẽ hoa trên đất
Tèo giận dỗi""")
	_check(play.is_valid(), "the cast reads: %s" % ", ".join(play.problems))
	var looks: Dictionary[String, SideLook] = {}
	for actor_name: String in ["Đậu", "Tí", "Na", "Tèo", "Mận"]:
		_check(SideCasting.fits(play.cast[actor_name]), "%s plays on the side rig" % actor_name)
		looks[actor_name] = SideCasting.make_look(play.cast[actor_name])
		_check(looks[actor_name].body == SideBodies.Kind.CHILD and looks[actor_name].weapon == SideLook.Weapon.NONE, "%s is an unarmed child" % actor_name)
	_check(looks["Đậu"].hair == SideLook.Hair.BUNS and looks["Đậu"].outfit == SideLook.Outfit.CHILD_COAT, "a girl has buns and a coat")
	_check(looks["Tí"].hair == SideLook.Hair.TUFT and looks["Tí"].outfit == SideLook.Outfit.CHILD_SHIRT, "a boy has a tuft and a shirt")
	_check(looks["Na"].hair == SideLook.Hair.SHORT and looks["Na"].has_flower, "a flower goes in short hair")
	_check(looks["Tèo"].hair == SideLook.Hair.SHAVED, "a shaved boy")
	_check(looks["Mận"].hair == SideLook.Hair.TUFT, "a girl with a tuft")
	_check(play.cast["Lùn"].body_id == &"" and play.cast["Lùn"].is_small, "a small man is no child")


# A script that arms a child, or makes it fight, is told so, and the child
# does neither.
func _test_refusals() -> void:
	var play := _parse("""Nhân vật Đậu: bé gái, kiếm
Nhân vật Hổ: nam, võ sĩ""")
	_check(play.problems.size() == 1 and play.problems[0].contains("vũ khí"), "an armed child is a problem: %s" % ", ".join(play.problems))
	_check(play.cast["Đậu"].class_id == &"class.plain", "and is not armed")
	var words := ScreenplayVocabulary.load_default()
	for action_id: StringName in ScreenplayParser.VIOLENT_ACTIONS:
		var phrase: String = words.actions.find_key(action_id)
		if action_id == &"act.skill":
			phrase += " " + words.skills.keys()[0]
		var told := _parse("Nhân vật Đậu: bé gái\nNhân vật Hổ: nam, võ sĩ\nĐậu %s" % phrase)
		_check(told.problems.size() == 1 and told.problems[0].contains("trẻ con"), "a child is not told to \"%s\"" % phrase)
		_check(not told.cues.any(func(cue: ScreenplayCue) -> bool: return cue.id == action_id), "and does not")
		var grown := _parse("Nhân vật Đậu: bé gái\nNhân vật Hổ: nam, võ sĩ\nHổ %s" % phrase)
		_check(grown.is_valid(), "a grown man may \"%s\": %s" % [phrase, ", ".join(grown.problems)])


# Even without the parser: no weapon, no blow, no fighting clip.
func _test_harmless() -> void:
	var fights: Array[StringName] = []
	for kind: SideLook.Weapon in SideLook.Weapon.values():
		var weapon := SideWeapon.get_weapon(kind)
		for action_id: StringName in [&"act.attack", &"act.combo", &"act.critical", &"act.block", &"act.shoot"]:
			fights.append(SideMoves.find(action_id, weapon, SideBodies.get_body(SideBodies.Kind.FIGHTER)).clip_id)
	for kind: SideLook.Weapon in SideLook.Weapon.values():
		var look := SideLook.new(SideLook.Outfit.CHILD_COAT, kind)
		look.body = SideBodies.Kind.CHILD
		var motion := SideMotion.new(look)
		_check(motion.weapon == SideWeapon.get_weapon(SideLook.Weapon.NONE), "a child given %d holds nothing" % kind)
		for action_id: StringName in SideMoves.CLIPS:
			var move := SideMoves.find(action_id, SideWeapon.get_weapon(kind), motion.body)
			_check(move.impacts.is_empty(), "%s of a child lands no blow" % action_id)
			_check(not fights.has(move.clip_id), "%s of a child is no fight: %s" % [action_id, move.clip_id])
	for action_id: StringName in ScreenplayParser.VIOLENT_ACTIONS:
		_check(SideMoves.CALM.has(action_id) or not SideMoves.has_move(action_id), "%s has a calm move" % action_id)


# Quick little steps, never as fast as a grown man; skipping in between.
func _test_pace() -> void:
	var play := _parse("Nhân vật Đậu: bé gái\nNhân vật Hổ: nam, võ sĩ")
	var walk := ScreenplayCue.new()
	var run := ScreenplayCue.new()
	run.is_running = true
	var skip := ScreenplayCue.new()
	skip.is_running = true
	skip.is_skipping = true
	var times: Array[float] = []
	for cue: ScreenplayCue in [walk, skip, run]:
		times.append(StageActions.get_travel_sec(100.0, play.cast["Đậu"], cue))
		_check(times[-1] > StageActions.get_travel_sec(100.0, play.cast["Hổ"], cue), "a child takes longer")
	_check(times[0] > times[1] and times[1] > times[2], "walking, skipping, running: %s" % [times])


# Hands go up past the face, never round behind the back.
func _test_arms_rise_in_front() -> void:
	for clip_id: StringName in [&"clip.child_cheer", &"clip.child_jump", &"clip.child_wave", &"clip.child_pinwheel"]:
		var motion := _make_motion(clip_id)
		for _step: int in int(SideClips.get_frames(clip_id)) * 2:
			motion.step(SideMotion.STEP_SEC)
			for side: int in 2:
				var upper := motion.frame.pose.v[SidePose.U + side]
				_check(upper > -115.0 and upper < 215.0, "%s keeps arm %d in front: %.0f" % [clip_id, side, upper])


# Crying shows tears, and a child is happy, not blank, when it cheers.
func _test_clip_faces() -> void:
	for expected: Array in [[&"clip.child_cry", SideChildFace.CRY], [&"clip.child_cheer", SideChildFace.LAUGH], [&"clip.child_sulk", SideChildFace.SULK]]:
		var motion := _make_motion(expected[0])
		var is_seen := false
		for _step: int in int(SideClips.get_frames(expected[0])) * 2:
			motion.step(SideMotion.STEP_SEC)
			is_seen = is_seen or motion.frame.pose.v[SidePose.LIPS] == expected[1]
		_check(is_seen, "%s makes its face" % expected[0])


func _test_actor_size() -> void:
	var play := _parse("Nhân vật Đậu: bé gái\nNhân vật Hổ: nam, võ sĩ\nNhân vật Ma: trẻ con, ma")
	var clock := func() -> float: return 0.0
	var child := StageActor.new(play.cast["Đậu"], clock)
	var man := StageActor.new(play.cast["Hổ"], clock)
	_check(child.get_scale_factor() < 0.65 and man.get_scale_factor() == 1.0, "the camera knows a child is small")
	_check(child.get_head_y() > man.get_head_y() * 0.8 and child.get_chest().y > child.get_head_y(), "head and chest are where they are drawn")
	var crown := _make_motion(&"clip.stand").frame.at[SideRig.CROWN].y
	var tall := (13.8 * SideChild.HEAD_SIZE - crown) * SideChild.FIGURE_SIZE
	_check(tall > HARMLESS_TALL.x and tall < HARMLESS_TALL.y, "a child is %.0f tall" % tall)
	if not SideCasting.fits(play.cast["Ma"]):
		var ghost := StageActor.new(play.cast["Ma"], clock)
		_check(ghost.get_scale_factor() == StageActor.SMALL_SCALE, "on the board's figures too a child is small")
		ghost.free()
	child.free()
	man.free()


static func _make_motion(clip_id: StringName) -> SideMotion:
	var look := SideLook.new(SideLook.Outfit.CHILD_COAT, SideLook.Weapon.NONE)
	look.body = SideBodies.Kind.CHILD
	var motion := SideMotion.new(look)
	motion.play(clip_id, false)
	return motion
