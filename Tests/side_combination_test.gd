extends SceneTree

# The standard that lets bodies, weapons, clothes and hair be combined
# freely on the side-view rig: every body with every weapon has a sound clip
# for every action, keeps the weapon in its hands, reaches its target and
# keeps its feet on the ground; and every wardrobe of the casting is drawn.
# A new body, weapon, outfit or hair is tested by being in its enum. The
# bodies can be tested side by side, each in a process of its own:
# `-- --body=OLD_MAN`; `-- --body=NONE` is what is left without them.

const FASTEST: float = 60.0 ## Rig units a step of 1/120 s.
const GRIP_SLACK: float = 1.0
const REACH_SLACK: float = 18.0
const DEEPEST: float = 7.0 ## A toe may be this far under the ground line.
const MOST_TRIANGLES: int = 9500
const PIXEL: float = 0.5

var _failures: int = 0
var _bodies: Array[SideBodies.Kind] = []


func _initialize() -> void:
	_read_arguments()
	for body_kind: SideBodies.Kind in _bodies:
		for weapon_kind: SideLook.Weapon in SideLook.Weapon.values():
			var look := SideLook.new(SideLook.Outfit.ROBE, weapon_kind)
			look.body = body_kind
			if not SideBodies.get_body(body_kind).is_harmless:
				_test_standard(look)
				_test_reach(look)
			_test_actions(look)
			_test_gaits(look)
			if weapon_kind != SideLook.Weapon.NONE:
				_test_hafts(look)
	_test_throw()
	_test_effects()
	_test_props()
	_test_wardrobes()
	_test_fighter_words()
	_test_slender_words()
	_test_poor_words()
	_test_poor_clips()
	_test_elder_words()
	_test_cane()
	if _failures == 0:
		print("side_combination_test: OK")
	quit(1 if _failures > 0 else 0)


func _read_arguments() -> void:
	_bodies.assign(SideBodies.Kind.values())
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--body="):
			_bodies.clear()
			if argument != "--body=NONE":
				_bodies.append(SideBodies.Kind[argument.trim_prefix("--body=")])


func _check(condition: bool, what: String) -> void:
	if not condition:
		_failures += 1
		push_error("side_combination_test: " + what)


static func _name(look: SideLook) -> String:
	return "%s with %s" % [SideBodies.Kind.find_key(look.body), SideLook.Weapon.find_key(look.weapon)]


# What a weapon must bring: a clip for each fighting action, with blows.
func _test_standard(look: SideLook) -> void:
	var weapon := SideWeapon.get_weapon(look.weapon)
	for action_id: StringName in SideWeapon.REQUIRED:
		var move := SideMoves.find(action_id, weapon, SideBodies.get_body(look.body))
		_check(SideClips.has_clip(move.clip_id), "%s has a clip for %s: %s" % [_name(look), action_id, move.clip_id])
		var strikes := action_id in [&"act.attack", &"act.combo", &"act.critical"]
		_check(not strikes or not move.impacts.is_empty(), "%s lands a blow in %s" % [_name(look), action_id])
		_check(not strikes or SideMoves.LUNGES.has(move.clip_id), "%s can be made to reach" % move.clip_id)


func _test_actions(look: SideLook) -> void:
	var motion := SideMotion.new(look)
	for action_id: StringName in SideMoves.CLIPS:
		var clip_id := SideMoves.find(action_id, motion.weapon, motion.body).clip_id
		var what := "%s in %s" % [_name(look), clip_id]
		_check(SideClips.has_clip(clip_id), "%s has its clip" % what)
		motion.play(clip_id, SideMoves.FACING_CLIPS.has(clip_id))
		var last := motion.frame.at.duplicate()
		var fastest := 0.0
		var lowest := 0.0
		for _step: int in int(SideClips.get_frames(clip_id)) * 2 + 20:
			motion.step(SideMotion.STEP_SEC)
			var at := motion.frame.at
			for joint: int in [SideRig.HA, SideRig.HA_B, SideRig.TOE, SideRig.TOE_B, SideRig.CROWN]:
				fastest = maxf(fastest, at[joint].distance_to(last[joint]))
			lowest = maxf(lowest, maxf(at[SideRig.TOE].y, at[SideRig.TOE_B].y))
			_check_grip(motion, what)
			last = at.duplicate()
		_check(fastest < FASTEST, "%s moves without a jump: %.1f" % [what, fastest])
		_check(lowest < DEEPEST, "%s stays on the ground: %.1f" % [what, lowest])


# The hand is on the shaft, wherever along it, unless it lets go or is on its
# way from the belly.
func _check_grip(motion: SideMotion, what: String) -> void:
	var frame := motion.frame
	if frame.is_weapon_free or frame.pose.v[SidePose.HOLD] < 0.99 or frame.pose.v[SidePose.LOOSE] > 0.0 or frame.pose.v[SidePose.IN] > 0.0:
		return
	var butt := frame.at[SideRig.BUTT]
	var tip := frame.at[SideRig.TIP]
	var hands: Array[int] = [SideRig.HA]
	if frame.pose.v[SidePose.TWO] > 0.99:
		hands.append(SideRig.HA_B)
	for joint: int in hands:
		var near := Geometry2D.get_closest_point_to_segment(frame.at[joint], butt, tip)
		var off := near.distance_to(frame.at[joint])
		_check(off < GRIP_SLACK + absf(frame.sine) * 14.0, "%s at %.2f s keeps hand %d on the shaft: %.1f" % [what, motion._clip_frame / SideMotion.CLIP_FPS, joint, off])


# Held in one hand, a haft passes under the forearm. Swinging past it may
# cross it for a moment.
func _test_hafts(look: SideLook) -> void:
	const CROSSING_SEC: float = 0.09
	const SPARE: float = 0.75
	var motion := SideMotion.new(look)
	for action_id: StringName in SideWeapon.REQUIRED:
		var clip_id := SideMoves.find(action_id, motion.weapon, motion.body).clip_id
		motion.play(clip_id)
		var crossing := 0.0
		var longest := 0.0
		while not motion.has_ended() and motion._clip_frame < SideClips.get_frames(clip_id):
			motion.step(SideMotion.STEP_SEC)
			crossing = crossing + SideMotion.STEP_SEC if _get_haft_gap(motion.frame) < motion.body.haft_clearance * SPARE else 0.0
			longest = maxf(longest, crossing)
		_check(longest < CROSSING_SEC, "%s in %s keeps the haft out of the arm: %.2f s in it" % [_name(look), clip_id, longest])


# From the haft's end, or from beside the elbow, to the forearm's line.
func _get_haft_gap(frame: SideFrame) -> float:
	var v := frame.pose.v
	var is_shaft := v[SidePose.HOLD] > 0.0
	if (SideShaft.get_swung(v) < 1.0 if is_shaft else v[SidePose.DUO] > 0.0) or frame.is_weapon_free or v[SidePose.PULL] > 0.0 or v[SidePose.BARE] > 0.0 or (not is_shaft and v[SidePose.SHEATHED] > 0.0):
		return INF
	var hand := frame.local[SideRig.HA]
	var ahead := SideRig.dir(v[SidePose.SA], 1.0) if is_shaft else (frame.local[SideRig.TIP] - hand).normalized()
	var behind := SideShaft.get_behind(v, frame.body) if is_shaft else frame.body.hilt_length - frame.body.guard_at.x
	var end := hand - ahead * behind
	return end.distance_to(Geometry2D.get_closest_point_to_segment(end, frame.local[SideRig.EL], frame.local[SideRig.WR]))


# Every effect a clip asks for is known, comes at its time and goes away.
func _test_effects() -> void:
	var look := SideLook.new(SideLook.Outfit.BARE_CHEST)
	look.body = SideBodies.Kind.FIGHTER
	_check(_count_effects(look, &"clip.fist_critical") > 5, "a fighter's critical breaks stone")
	look = SideLook.new(SideLook.Outfit.TUNIC, SideLook.Weapon.SWORD)
	look.body = SideBodies.Kind.SCHOLAR
	_check(_count_effects(look, &"clip.blade_critical") > 2, "a swordsman's critical has its effects")
	var motion := SideMotion.new(look)
	motion.play(&"clip.blade_critical")
	motion.step(2.3)
	_check(motion.fx.ink != null and motion.fx.ink.burst_age < 0.0, "his blows hang in the air as ink")
	motion.play(&"clip.stand")
	_check(motion.fx.ink == null, "ink does not outlive a clip that was left")


func _count_effects(look: SideLook, clip_id: StringName) -> int:
	var motion := SideMotion.new(look)
	var seen: Dictionary[SideFx, bool] = {}
	motion.play(clip_id)
	while not motion.has_ended():
		motion.step(SideMotion.STEP_SEC)
		for fx: SideFx in motion.fx._effects:
			seen[fx] = true
	motion.step(2.0)
	_check(not motion.fx.is_busy(), "the effects of %s end" % clip_id)
	return seen.size()


# The brush is where the word is being written, on every body.
func _test_props() -> void:
	for body_kind: SideBodies.Kind in SideBodies.Kind.values():
		var look := SideLook.new(SideLook.Outfit.GOWN)
		look.body = body_kind
		var motion := SideMotion.new(look)
		motion.play(&"clip.write")
		var farthest := 0.0
		while motion.frame.pose.v[SidePose.WORD] < 1.0:
			motion.step(SideMotion.STEP_SEC)
			var word := motion.frame.pose.v[SidePose.WORD]
			if word > 0.0:
				var tip := SideWriting.get_tip(word)
				var goal := (SideWriting.DESK * Vector2(tip.x, tip.y) + SideWriting.HAND - Vector2(0.0, tip.z * SideWriting.LIFT)) * SideProps.SIZE * motion.body.leg_scale
				farthest = maxf(farthest, motion.frame.at[SideRig.HA].distance_to(goal))
		_check(farthest < 5.0, "%s writes on the paper: %.1f off" % [SideBodies.Kind.find_key(body_kind), farthest])


# Struck from near or far, the blow gets to the target.
func _test_reach(look: SideLook) -> void:
	for action_id: StringName in [&"act.attack", &"act.combo", &"act.critical"]:
		for distance: float in [80.0, 134.0]:
			var motion := SideMotion.new(look)
			var move := SideMoves.find(action_id, motion.weapon, motion.body)
			motion.play(move.clip_id)
			motion.reach = SideMoves.get_reach(move.clip_id, distance)
			var farthest := -INF
			while motion._clip_frame / SideMotion.CLIP_FPS < move.impacts[0] + 0.07:
				motion.step(SideMotion.STEP_SEC)
				farthest = maxf(farthest, maxf(motion.frame.at[SideRig.HA].x, motion.frame.at[SideRig.HA_B].x))
				if look.weapon != SideLook.Weapon.NONE:
					farthest = maxf(farthest, motion.frame.at[SideRig.TIP].x)
			_check(farthest > distance - REACH_SLACK, "%s in %s reaches %d: %d" % [_name(look), move.clip_id, distance, farthest])


# On the way nothing jumps, and a standing foot does not slide.
func _test_gaits(look: SideLook) -> void:
	for speed: float in [60.0, 150.0, 240.0]:
		var gait := SideMotion.Gait.WALK if speed < 100.0 else SideMotion.Gait.RUN
		var motion := SideMotion.new(look)
		motion.effort_goal = 1.0 if speed > 200.0 else 0.0
		motion.go(gait)
		motion.step(0.5)
		var slid := 0.0
		var last := Vector2.INF
		for _step: int in 160:
			motion.travel += speed * SideMotion.STEP_SEC
			motion.step(SideMotion.STEP_SEC)
			_check_grip(motion, "%s at %d" % [_name(look), speed])
			var sole := motion.frame.at[SideRig.SOLE] + Vector2(motion.travel, 0.0)
			var is_flat := motion.frame.pose.v[SidePose.FOOT_Y] < 0.01 and absf(motion.frame.pose.v[SidePose.FOOT_A]) < 0.5
			if is_flat and last != Vector2.INF:
				slid = maxf(slid, absf(sole.x - last.x))
			last = sole if is_flat else Vector2.INF
		_check(slid < 0.6, "%s: a standing foot slides %.2f a step at %d" % [_name(look), slid, speed])


# A thrown spear leaves the hand, flies ahead and is in the hand at the end.
func _test_throw() -> void:
	for body_kind: SideBodies.Kind in SideBodies.Kind.values():
		if SideBodies.get_body(body_kind).is_harmless:
			continue
		var look := SideLook.new(SideLook.Outfit.ROBE, SideLook.Weapon.SPEAR)
		look.body = body_kind
		var motion := SideMotion.new(look)
		motion.play(&"clip.spear_throw")
		var farthest := 0.0
		for _step: int in int(SideClips.get_frames(&"clip.spear_throw")) * 2 + 10:
			motion.step(SideMotion.STEP_SEC)
			if motion.frame.is_weapon_free:
				farthest = maxf(farthest, motion.frame.at[SideRig.TIP].x)
		_check(farthest > 180.0, "%s: the spear flies %d" % [_name(look), farthest])
		_check(not motion.frame.is_weapon_free and motion.frame.pose.v[SidePose.HOLD] > 0.99, "%s: and is taken up again" % _name(look))


# Everything a script can put together is painted, from every side.
func _test_wardrobes() -> void:
	var face := SideFace.new()
	for wardrobe: SideCasting.Wardrobe in SideCasting.get_wardrobes():
		if not _bodies.has(wardrobe.body):
			continue
		for outfit: SideLook.Outfit in _unique(wardrobe.dresses.values()):
			for hair: SideLook.Hair in _unique(wardrobe.hairs.values()):
				for weapon: SideLook.Weapon in SideLook.Weapon.values():
					var look := SideLook.new(outfit, weapon)
					look.body = wardrobe.body
					look.hair = hair
					look.has_headband = wardrobe.hats.has(&"hat.band")
					look.has_beard = wardrobe.takes_beard
					look.has_beads = wardrobe.takes_beads
					look.has_flower = wardrobe.has_flower
					_check_painting(look, face)
			for hat_id: StringName in wardrobe.hats:
				var look := SideLook.new(outfit)
				look.body = wardrobe.body
				look.hair = wardrobe.hairs[&""]
				look.hat = SideCasting.HATS.get(hat_id, SideLook.Hat.NONE)
				_check_painting(look, face)
			if SideBodies.get_body(wardrobe.body).is_harmless:
				continue
			for weapon: SideLook.Weapon in SideLook.Weapon.values():
				_check_weapon_is_seen(wardrobe.body, outfit, weapon, face)


static func _unique(values: Array) -> Array:
	var out: Array = []
	for value: Variant in values:
		if not out.has(value):
			out.append(value)
	return out


func _check_painting(look: SideLook, face: SideFace) -> void:
	var motion := SideMotion.new(look)
	var painter := SidePainter.new()
	painter.canvas.feather = PIXEL
	painter.canvas.tolerance = PIXEL * SideFigure.STRAY_PX
	for clip_id: StringName in [motion.weapon.get_clip(&"clip.stand", motion.body), motion.weapon.get_clip(&"act.combo", motion.body), &"clip.turn_back", &"clip.turn_us"]:
		motion.play(clip_id)
		for _look: int in 4:
			motion.step(0.17)
			painter.canvas.clear()
			painter.paint(motion.frame, motion.strands.points, look, face)
			var count := painter.canvas.get_triangle_count()
			var what := "%s, outfit %d, hair %d, %s" % [_name(look), look.outfit, look.hair, clip_id]
			_check(count > 1500 and count < MOST_TRIANGLES, "%s is %d triangles" % [what, count])
			for point: Vector2 in painter.canvas.get_points():
				if not point.is_finite() or absf(point.x) > 420.0 or absf(point.y) > 320.0:
					_check(false, "%s paints at %s" % [what, point])
					break


# Whatever the outfit, a drawn weapon is painted up to its point.
func _check_weapon_is_seen(body: SideBodies.Kind, outfit: SideLook.Outfit, weapon: SideLook.Weapon, face: SideFace) -> void:
	var look := SideLook.new(outfit, weapon)
	look.body = body
	var motion := SideMotion.new(look)
	motion.play(motion.weapon.get_clip(&"act.block", motion.body))
	motion.step(1.0)
	_check_tip_is_painted(motion, look, face)
	if weapon == SideLook.Weapon.SPEAR:
		motion = SideMotion.new(look)
		for clip_id: StringName in [&"clip.turn_us", &"clip.turn_back"]:
			motion.play(clip_id)
			motion.step(1.0)
			_check_tip_is_painted(motion, look, face)


func _check_tip_is_painted(motion: SideMotion, look: SideLook, face: SideFace) -> void:
	var painter := SidePainter.new()
	painter.paint(motion.frame, motion.strands.points, look, face)
	var tip := motion.frame.at[SideRig.TIP]
	var is_seen := false
	for point: Vector2 in painter.canvas.get_points():
		is_seen = is_seen or point.distance_to(tip) < 1.5
	_check(is_seen or look.weapon == SideLook.Weapon.NONE, "%s in outfit %d shows its weapon in %s" % [_name(look), look.outfit, motion.clip_id])


# The words of a script that dress a fighter.
func _test_fighter_words() -> void:
	var play := ScreenplayParser.parse("""Nhân vật Hổ: nam, võ sĩ, băng trán, thương
Nhân vật Tăng: nam, lực lưỡng, võ phục, đầu trọc, chuỗi hạt
Nhân vật Lam: nam, đô vật, áo xanh, có râu
Nhân vật Đá: nam, mình trần
Nhân vật Nữ: nữ, võ sĩ
Cảnh: rừng trúc
Hổ: Chào.
""")
	_check(play.is_valid(), "the cast reads: %s" % ", ".join(play.problems))
	for actor_name: String in ["Hổ", "Tăng", "Lam", "Đá"]:
		_check(SideCasting.fits(play.cast[actor_name]), "%s plays on the side rig" % actor_name)
	_check(not SideCasting.fits(play.cast["Nữ"]), "a woman is not put into a man's body")
	var ho := SideCasting.make_look(play.cast["Hổ"])
	_check(ho.body == SideBodies.Kind.FIGHTER and ho.outfit == SideLook.Outfit.BARE_CHEST and ho.weapon == SideLook.Weapon.SPEAR and ho.has_headband, "bare chest, spear and headband")
	var tang := SideCasting.make_look(play.cast["Tăng"])
	_check(tang.outfit == SideLook.Outfit.WRAP and tang.hair == SideLook.Hair.SHAVED and tang.weapon == SideLook.Weapon.NONE and tang.has_beads, "a wrapped coat, shaved, beads, bare hands")
	var lam := SideCasting.make_look(play.cast["Lam"])
	_check(lam.outfit == SideLook.Outfit.WRAP and lam.has_beard, "a coat colour alone means a coat")


# The words of a script that dress a slender man.
func _test_slender_words() -> void:
	var play := ScreenplayParser.parse("""Nhân vật An: nam, thư sinh
Nhân vật Phong: nam, kiếm khách
Nhân vật Đồ: nam, tay không, khăn xếp, có râu, áo tím
Nhân vật Tử: nam, thư sinh, áo ngắn, thương, tóc dài
Nhân vật Yên: nữ, kiếm khách
Cảnh: rừng trúc
An: Chào.
""")
	_check(play.is_valid(), "the cast reads: %s" % ", ".join(play.problems))
	for actor_name: String in play.cast:
		_check(SideCasting.fits(play.cast[actor_name]), "%s plays on the side rig" % actor_name)
	var an := SideCasting.make_look(play.cast["An"])
	_check(an.body == SideBodies.Kind.SCHOLAR and an.outfit == SideLook.Outfit.GOWN and an.hat == SideLook.Hat.CAP and an.weapon == SideLook.Weapon.NONE, "a gown, a cap, no weapon")
	var phong := SideCasting.make_look(play.cast["Phong"])
	_check(phong.outfit == SideLook.Outfit.TUNIC and phong.hair == SideLook.Hair.PONYTAIL and phong.has_sword(), "a tunic, a high tail, a sword")
	var teacher := SideCasting.make_look(play.cast["Đồ"])
	_check(teacher.outfit == SideLook.Outfit.GOWN and teacher.hat == SideLook.Hat.TURBAN and teacher.has_beard, "a gown, a turban, a beard")
	var tu := SideCasting.make_look(play.cast["Tử"])
	_check(tu.outfit == SideLook.Outfit.TUNIC and tu.weapon == SideLook.Weapon.SPEAR and tu.hair == SideLook.Hair.HALF_UP, "clothes, hair and weapon are free")
	_check(SideCasting.make_look(play.cast["Yên"]).body == SideBodies.Kind.WOMAN, "a swordswoman is a woman")


func _test_poor_words() -> void:
	var play := ScreenplayParser.parse("""Nhân vật Còm: nam, nghèo
Nhân vật Đói: nam, áo rách, tóc rối, có râu
Nhân vật Nâu: nam, gầy yếu, áo vải thô, băng trán, kiếm
Nhân vật Xám: nam, ăn xin, áo xanh, đầu trọc, thương
Nhân vật Bà: nữ, nghèo
Cảnh: rừng trúc
Còm: Chào.
Còm xin ăn
Còm ăn bánh
Đói ngồi bó gối
Đói ho
Nâu ngất xỉu
Xám cảm ơn
Xám van xin
""")
	_check(play.is_valid(), "the poor read: %s" % ", ".join(play.problems))
	for actor_name: String in ["Còm", "Đói", "Nâu", "Xám"]:
		var actor: ScreenplayActor = play.cast[actor_name]
		_check(SideCasting.fits(actor) and SideCasting.make_look(actor).body == SideBodies.Kind.PAUPER, "%s has the thin body" % actor_name)
	_check(not SideCasting.fits(play.cast["Bà"]), "a poor woman is not put into a man's body")
	var com := SideCasting.make_look(play.cast["Còm"])
	_check(com.outfit == SideLook.Outfit.RAGS and com.hair == SideLook.Hair.TOPKNOT and com.weapon == SideLook.Weapon.NONE, "rags, a knot, nothing in his hands")
	var nau := SideCasting.make_look(play.cast["Nâu"])
	_check(nau.outfit == SideLook.Outfit.HOMESPUN and nau.has_headband and nau.weapon == SideLook.Weapon.SWORD, "whole clothes, headband and sword")
	var xam := SideCasting.make_look(play.cast["Xám"])
	_check(xam.outfit == SideLook.Outfit.HOMESPUN and xam.hair == SideLook.Hair.SHAVED and xam.weapon == SideLook.Weapon.SPEAR, "a coat colour, shaved, a spear")


# What he holds comes and goes, he shivers only when told to, and he stays
# down once he has fainted or sat down.
func _test_poor_clips() -> void:
	var actor: ScreenplayActor = ScreenplayParser.parse("Nhân vật Còm: nam, nghèo\nCảnh: rừng trúc\nCòm: Chào.").cast["Còm"]
	var held := {}
	var motion := SideMotion.new(SideCasting.make_look(actor))
	motion.play(&"clip.eat")
	while not motion.has_ended():
		motion.step(SideMotion.STEP_SEC)
		held[roundi(motion.frame.pose.v[SidePose.PROP])] = true
	_check(held.has(SideProps.Held.BUN) and held.has(SideProps.Held.BUN + 3) and held.has(SideProps.Held.NOTHING), "a bun is eaten bite by bite: %s" % [held.keys()])
	var puppet := SidePuppet.new(actor, func() -> float: return 0.0, 1.0)
	for action_id: StringName in [&"act.faint", &"act.huddle"]:
		var cue := ScreenplayCue.new()
		cue.id = action_id
		puppet.perform(ScreenplayCue.new(), -1.0)
		puppet.perform(cue, -1.0)
		for _step: int in 900:
			puppet.advance(1.0 / 60.0, 0.0)
		_check(puppet.figure.motion.clip_id == SideMoves.CLIPS[action_id], "%s lasts: %s" % [action_id, puppet.figure.motion.clip_id])
		_check(puppet.get_head_y() > SidePuppet.HEAD_Y + 15.0, "the camera finds a low head after %s" % action_id)
		if puppet.is_down():
			cue = ScreenplayCue.new()
			cue.id = &"act.rise"
			puppet.perform(cue, -1.0)
			puppet.advance(0.1, 0.0)
			_check(not puppet.is_down(), "he gets up again")
	puppet.free()


# The words of a script that dress the old.
func _test_elder_words() -> void:
	var play := ScreenplayParser.parse("""Nhân vật Ông Bách: ông lão
Nhân vật Bà Mận: bà lão, áo đỏ
Nhân vật Ông Lang: nam, người già, áo dài, khăn xếp, tay không
Nhân vật Bà Tú: cụ bà, áo dài, khăn mỏ quạ, chổi
Nhân vật Cụ Tổ: ông cụ, thương, đầu trọc
Nhân vật Mi: nữ, gậy
Cảnh: rừng trúc
Ông Bách ngồi xuống
Bà Mận nhai trầu
Ông Bách vuốt râu
Bà Tú quét sân
Ông Bách mắng Bà Mận
Bà Mận: Ông ngồi xuống đi.
""")
	_check(play.is_valid(), "the cast reads: %s" % ", ".join(play.problems))
	for actor_name: String in play.cast:
		_check(SideCasting.fits(play.cast[actor_name]), "%s plays on the side rig" % actor_name)
	var bach := SideCasting.make_look(play.cast["Ông Bách"])
	_check(bach.body == SideBodies.Kind.OLD_MAN and bach.weapon == SideLook.Weapon.CANE and bach.hair == SideLook.Hair.TOPKNOT and bach.has_beard, "white topknot, beard and cane")
	var man := SideCasting.make_look(play.cast["Bà Mận"])
	_check(man.body == SideBodies.Kind.OLD_WOMAN and man.weapon == SideLook.Weapon.NONE and man.hair == SideLook.Hair.BUN and not man.has_beard, "a bun and empty hands")
	var lang := SideCasting.make_look(play.cast["Ông Lang"])
	_check(lang.outfit == SideLook.Outfit.ELDER_LONG_COAT and lang.hat == SideLook.Hat.TURBAN and lang.weapon == SideLook.Weapon.NONE, "a long coat, a turban, bare hands")
	var tu := SideCasting.make_look(play.cast["Bà Tú"])
	_check(tu.outfit == SideLook.Outfit.ELDER_LONG_COAT and tu.hat == SideLook.Hat.KERCHIEF and tu.weapon == SideLook.Weapon.BROOM, "a long coat, a kerchief, a broom")
	var founder := SideCasting.make_look(play.cast["Cụ Tổ"])
	_check(founder.weapon == SideLook.Weapon.SPEAR and founder.hair == SideLook.Hair.SHAVED, "an old man takes any weapon")
	_check(SideCasting.make_look(play.cast["Mi"]).weapon == SideLook.Weapon.CANE, "anybody takes a cane")


# A cane on the ground stays where it is while its owner walks past it.
func _test_cane() -> void:
	const SLOW: float = 60.0
	for body_kind: SideBodies.Kind in SideBodies.Kind.values():
		if SideBodies.get_body(body_kind).is_harmless:
			continue
		var look := SideLook.new(SideLook.Outfit.ROBE, SideLook.Weapon.CANE)
		look.body = body_kind
		var motion := SideMotion.new(look)
		motion.go(SideMotion.Gait.WALK)
		motion.step(0.5)
		var slid := 0.0
		var last := Vector2.INF
		for _step: int in 160:
			motion.travel += SLOW * SideMotion.STEP_SEC
			motion.step(SideMotion.STEP_SEC)
			var tip := motion.frame.at[SideRig.TIP] + Vector2(motion.travel, 0.0)
			var is_planted := tip.y > -0.05
			if is_planted and last != Vector2.INF:
				slid = maxf(slid, absf(tip.x - last.x))
			last = tip if is_planted else Vector2.INF
		_check(slid < 0.6, "%s: the cane slides %.2f a step" % [_name(look), slid])
