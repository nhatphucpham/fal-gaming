extends SceneTree

# The side-view rig: poses against frames of the approved reference drawing
# (Tests/side_rig_reference.json), clips that begin and end where the next
# move can take over, blows that reach their target at any distance, the
# sword put away by itself, feet that do not slide, and painting: every
# outfit, view and clip gives a sound triangle array of bearable size.

const REFERENCE_PATH: String = "res://Tests/side_rig_reference.json"
## Clips by the reference's names, and how many frames it stands still
## before them.
const CLIPS: Dictionary[String, StringName] = {
	"dung": &"clip.stand", "thu": &"clip.guard", "chem": &"clip.combo", "chimang": &"clip.critical", "ne": &"clip.dodge", "lon": &"clip.roll", "cung": &"clip.shoot", "ethen": &"clip.shy",
}
const LEADS: Dictionary[String, int] = {"chem": 14, "chimang": 10, "ne": 16, "lon": 8, "cung": 8}
const WALK_FRAMES: float = 64.0
const RUN_FRAMES: float = 42.0
## Rig units (the figure is 100 tall).
const JOINT_SLACK: float = 1.6
const STRAND_SLACK: float = 8.0
## Drawn at two pixels a unit, the size it has on the stage.
const MOST_TRIANGLES: int = 9500
const PIXEL: float = 0.5

var _failures: int = 0


func _initialize() -> void:
	_test_canvas()
	_test_line()
	_test_reference()
	_test_every_clip()
	_test_reach()
	_test_sword()
	_test_sheathing()
	_test_walk()
	_test_painting()
	_test_look()
	_test_modern_cast()
	_test_nothing_floats()
	_test_puppet_states()
	_test_interruptions()
	_test_pain()
	if _failures == 0:
		print("side_rig_test: OK")
	quit(1 if _failures > 0 else 0)


func _check(condition: bool, what: String) -> void:
	if not condition:
		_failures += 1
		push_error("side_rig_test: " + what)


func _test_canvas() -> void:
	var canvas := ShapeCanvas.new()
	canvas.feather = 0.0
	var square := PackedVector2Array([Vector2(0, 0), Vector2(10, 0), Vector2(10, 10), Vector2(0, 10)])
	canvas.fill(square, Color.WHITE)
	_check(canvas.get_triangle_count() == 2, "a square is two triangles, got %d" % canvas.get_triangle_count())
	_check(is_equal_approx(_get_area(canvas), 100.0), "of its area")
	canvas.clear()
	canvas.push_clip(PackedVector2Array([Vector2(5, -5), Vector2(20, -5), Vector2(20, 20), Vector2(5, 20)]))
	canvas.fill(square, Color.WHITE)
	_check(is_equal_approx(_get_area(canvas), 50.0), "a clip keeps what is inside: %s" % _get_area(canvas))
	canvas.pop_clip(1)
	canvas.clear()
	canvas.push_cut(PackedVector2Array([Vector2(2, 2), Vector2(4, 2), Vector2(4, 4), Vector2(2, 4)]))
	canvas.fill(square, Color.WHITE)
	_check(is_equal_approx(_get_area(canvas), 96.0), "a cut leaves a hole: %s" % _get_area(canvas))
	canvas.clear()
	canvas.stroke(PackedVector2Array([Vector2(0, 0), Vector2(10, 0)]), false, Color.WHITE, 2.0)
	var area := _get_area(canvas)
	_check(area > 22.0 and area < 20.0 + PI + 0.01, "a line has round ends: %s" % area)
	canvas.clear()
	canvas.fill(PackedVector2Array([Vector2(0, 0), Vector2(10, 10), Vector2(10, 0), Vector2(0, 10)]), Color.WHITE)
	_check(canvas.get_triangle_count() >= 2, "a shape that crosses itself is filled too")
	canvas.clear()
	_check(canvas.get_triangle_count() == 0 and canvas.get_points().is_empty(), "clear() empties it")


static func _get_area(canvas: ShapeCanvas) -> float:
	var points := canvas.get_points()
	var indices := canvas.get_indices()
	var area := 0.0
	for corner: int in range(0, indices.size(), 3):
		var a := points[indices[corner]]
		area += absf((points[indices[corner + 1]] - a).cross(points[indices[corner + 2]] - a)) / 2.0
	return area


# Fine lines close by, never lost far away, and ink under a coloured line
# always shows beside it.
func _test_line() -> void:
	const FAR_PIXEL: float = 5.0
	SideLine.set_pixel(0.01)
	_check(is_equal_approx(SideLine.outline(3.0), 3.0 * SideLine.WEIGHT), "an outline close by is a quarter as wide")
	_check(SideLine.line(SidePalette.INK, 1.0) > SideLine.WEIGHT and SideLine.line(SidePalette.INK, 1.0) < 1.0, "a line of the face thins less")
	_check(SideLine.line(Color.RED, 2.0) == 2.0, "a coloured band stays as wide")
	_check(SideLine.around(2.0, 1.5) > 2.0, "ink shows beside the colour on it")
	for pixel: float in [0.05, 0.2, 0.5]:
		SideLine.set_pixel(pixel)
		_check(SideLine.outline(SideLine.FULL) >= minf(SideLine.FULL, SideLine.LEAST_PX * pixel) - 0.001, "an outline is seen when a pixel is %s units" % pixel)
	SideLine.set_pixel(FAR_PIXEL)
	_check(is_equal_approx(SideLine.outline(3.0), 3.0), "a line never grows past the one asked for")


func _test_reference() -> void:
	var reference: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(REFERENCE_PATH))
	_check(reference.size() >= 10, "the reference is there")
	for key: String in reference:
		var id := key.get_slice("@", 0)
		var aim := key.get_slice("@", 1).to_float()
		var motion := _make_reference_motion(id, aim) if CLIPS.has(id) else null
		for expected: Dictionary in reference[key]:
			var frame := _get_gait_frame(id, aim, expected["frame"])
			if motion != null:
				var until := float(expected["frame"]) + 0.49 + (0.0 if LEADS.has(id) else 1.0)
				while motion._clip_frame < until:
					motion._tick(0.0)
				frame = motion.frame
				_check(_get_strand_error(motion, expected["strands"]) < STRAND_SLACK, "%s frame %d: hair and cloth hang alike" % [key, expected["frame"]])
			var error := _get_joint_error(frame, expected["joints"], motion == null)
			_check(error < JOINT_SLACK, "%s frame %d: joints are %.2f off" % [key, expected["frame"], error])


# The reference stands first, then plays; a loop starts at its first key.
func _make_reference_motion(id: String, aim: float) -> SideMotion:
	var motion := SideMotion.new(_make_look(SideLook.Weapon.SWORD))
	var keys := SideClips.get_keys(CLIPS[id], id == "thu")
	var start: Dictionary = {"hF": SideClips.AT_SIDE, "hB": SideKeys.HAND_SCABBARD}
	var options: Dictionary = {}
	if not LEADS.has(id):
		start = (keys[0][2] as Dictionary).duplicate()
		options = keys[0][3] if keys[0].size() > 3 else {}
		keys = keys.slice(1)
	else:
		keys = [[LEADS[id], "l", {}]] + keys
	if aim != 0.0:
		start.merge({"aim": aim, "fx": 1.5, "gx": 1.5}, true)
	motion._keys = SideKeys.new([[1, "l", start, options]] + keys, motion.body, motion.weapon)
	motion.clip_id = &"clip.reference" if LEADS.has(id) else CLIPS[id]
	motion._loop_frames = 0.0 if LEADS.has(id) else SideClips.get_loop_frames(CLIPS[id])
	motion._clip_frame = 0.25
	motion._arms.reset()
	motion.strands.forget_travel()
	return motion


func _get_gait_frame(id: String, aim: float, at: float) -> SideFrame:
	var now := at + 0.75
	var pose: SidePose
	var body := SideBodies.get_body(SideBodies.Kind.WOMAN)
	if id == "dibo":
		pose = body.gait.make_walk(now / WALK_FRAMES) if aim == 0.0 else body.gait.make_walk_facing(now / WALK_FRAMES, aim)
		pose.v[SidePose.X] = body.gait.walk_stride / WALK_FRAMES * now
	elif id == "chay":
		pose = body.gait.make_run(now / RUN_FRAMES, 0.0, 0.0) if aim == 0.0 else body.gait.make_run_facing(now / RUN_FRAMES, aim)
		pose.v[SidePose.X] = 2.0 * now
	else:
		return null
	return SideFrame.new(pose, body)


func _get_joint_error(frame: SideFrame, joints: Array, is_gait: bool) -> float:
	const SWORD: Array[int] = [SideRig.TIP, SideRig.MID]
	# Placed by the scabbard's swing and by the head's painter.
	const NOT_IN_GAITS: Array[int] = [SideRig.HILT, SideRig.SCABBARD_END, SideRig.NAPE, SideRig.TEMPLE, SideRig.CROWN]
	# The reference keeps an arm that goes to the scabbard flat; SideCross does not.
	const ACROSS: Array[int] = [SideRig.EL, SideRig.WR, SideRig.HA, SideRig.FI, SideRig.TIP, SideRig.MID]
	var worst := 0.0
	for joint: int in joints.size() / 2:
		if (is_gait and NOT_IN_GAITS.has(joint)) or (SWORD.has(joint) and frame.pose.v[SidePose.SHEATHED] > 0.0):
			continue
		if ACROSS.has(joint) and frame.pose.v[SidePose.ACROSS] > 0.0:
			continue
		worst = maxf(worst, frame.at[joint].distance_to(Vector2(joints[joint * 2], joints[joint * 2 + 1])))
	return worst


func _get_strand_error(motion: SideMotion, strands: Array) -> float:
	var worst := 0.0
	for kind: int in strands.size():
		for index: int in motion.strands.points[kind].size():
			worst = maxf(worst, motion.strands.points[kind][index].distance_to(Vector2(strands[kind][index * 2], strands[kind][index * 2 + 1])))
	return worst


# Whatever is played after whatever, joints stay near the figure and move
# without a jump.
func _test_every_clip() -> void:
	const FASTEST: float = 45.0
	const FASTEST_HOME: float = 9.0
	for has_sword: bool in [true, false]:
		var motion := SideMotion.new(_make_look(SideLook.Weapon.SWORD if has_sword else SideLook.Weapon.NONE))
		for action_id: StringName in SideMoves.CLIPS:
			var clip_id := SideMoves.find(action_id, motion.weapon, motion.body).clip_id
			_check(SideClips.has_clip(clip_id), "%s has the clip %s" % [action_id, clip_id])
			motion.play(clip_id, SideMoves.FACING_CLIPS.has(clip_id))
			if clip_id == &"clip.rope_down":
				# It begins up on the rope, wherever its owner was seen last.
				motion.step(SideMotion.STEP_SEC)
			var hand := motion.frame.at[SideRig.HA]
			for _step: int in int(SideClips.get_frames(clip_id)) * 2 + 20:
				motion.step(SideMotion.STEP_SEC)
				var now := motion.frame.at[SideRig.HA]
				_check(now.is_finite() and absf(now.x) < 330.0 and now.y > -260.0, "%s keeps its hand near: %s" % [clip_id, now])
				_check(now.distance_to(hand) < FASTEST, "%s moves its hand without a jump: %.1f" % [clip_id, now.distance_to(hand)])
				hand = now
			_check(motion.has_ended() or SideClips.get_loop_frames(clip_id) > 0.0, "%s ends" % clip_id)
			motion.play(&"clip.stand", false)
			for _step: int in 24:
				motion.step(SideMotion.STEP_SEC)
				var now := motion.frame.at[SideRig.HA]
				_check(now.distance_to(hand) < FASTEST_HOME, "%s ends without whirling its arm: %.1f" % [clip_id, now.distance_to(hand)])
				hand = now


# Struck from near or far, the blade gets to the target.
func _test_reach() -> void:
	for clip_id: StringName in SideMoves.LUNGES:
		var has_sword := not (clip_id == &"clip.strike" or clip_id == &"clip.strikes")
		for distance: float in [75.0, 100.0, 134.0]:
			var weapon := SideLook.Weapon.SWORD if has_sword else SideLook.Weapon.NONE
			if clip_id.begins_with("clip.shield_spear"):
				weapon = SideLook.Weapon.SPEAR_SHIELD
			var motion := SideMotion.new(_make_look(weapon))
			motion.play(clip_id)
			motion.reach = SideMoves.get_reach(clip_id, distance)
			var farthest := 0.0
			for _step: int in int(SideClips.get_hits(clip_id)[0]) * 2 + 8:
				motion.step(SideMotion.STEP_SEC)
				farthest = maxf(farthest, motion.frame.at[SideRig.TIP if has_sword else SideRig.HA].x)
			_check(farthest > distance - 16.0, "%s reaches %d: %d" % [clip_id, distance, farthest])


func _test_sword() -> void:
	var motion := SideMotion.new(_make_look(SideLook.Weapon.SWORD))
	motion.play(&"clip.guard")
	motion.step(1.0)
	_check(motion.is_sword_out(), "a guard draws the sword")
	motion.go(SideMotion.Gait.WALK)
	motion.step(1.0)
	_check(not motion.is_sword_out(), "walking on puts it away")
	motion.play(&"clip.cut")
	motion.step(SideClips.get_frames(&"clip.cut") / SideMotion.CLIP_FPS + 0.1)
	_check(not motion.is_sword_out() and motion.has_ended(), "a cut ends with the sword away")
	var bare := SideMotion.new(_make_look(SideLook.Weapon.NONE))
	bare.play(&"clip.guard_bare")
	bare.step(1.0)
	_check(bare.frame.pose.v[SidePose.SHEATHED] > 0.0, "without a sword none is drawn")


# Whoever puts a sword away, seen from anywhere: the hand that holds it goes
# to the scabbard and the blade runs down it, with a wrist that is not folded
# back; the other hand holds the scabbard's mouth.
func _test_sheathing() -> void:
	const OFF_LINE: float = 0.6
	const OFF_MOUTH: float = 4.0
	const FOLDED: float = 145.0
	for kind: SideBodies.Kind in SideBodies.Kind.values():
		if SideBodies.get_body(kind).is_harmless:
			continue
		for aim: float in [0.0, 45.0, 90.0]:
			var look := _make_look(SideLook.Weapon.SWORD)
			look.body = kind
			var what := "%s from %d" % [SideBodies.Kind.find_key(kind), aim]
			var motion := SideMotion.new(look)
			motion.view_aim = aim
			motion.play(&"clip.guard")
			motion.step(1.0)
			motion.play(&"clip.stand")
			var slid := 0
			while motion.is_sword_out():
				motion.step(SideMotion.STEP_SEC)
				var frame := motion.frame
				if frame.pose.v[SidePose.PULL] <= 0.0:
					continue
				slid += 1
				var mouth := frame.local[SideRig.MOUTH]
				var axis := SideRig.dir(frame.trunk.scabbard_angle, 1.0)
				var hand := frame.local[SideRig.HA]
				_check(absf(axis.cross(hand - mouth)) < OFF_LINE and axis.dot(hand - mouth) < 0.0, "%s: the blade runs down the scabbard: %s" % [what, hand - mouth])
				_check(frame.local[SideRig.HA_B].distance_to(mouth) < OFF_MOUTH or aim != 0.0, "%s: the other hand is at the mouth: %.1f" % [what, frame.local[SideRig.HA_B].distance_to(mouth)])
				var fore := _stand(frame, SideRig.WR) - _stand(frame, SideRig.EL)
				var fold := rad_to_deg(fore.angle_to(_stand(frame, SideRig.TIP) - _stand(frame, SideRig.HA)))
				_check(fold < FOLDED, "%s: the wrist is not folded back: %.0f" % [what, fold])
				_check_sheathing_above(AboveSolid.new(frame), what)
			_check(slid > 6, "%s: the sword slides home" % what)


# From above the scabbard hangs further out than from the side.
func _check_sheathing_above(solid: AboveSolid, what: String) -> void:
	const OFF_LINE: float = 0.6
	const OFF_MOUTH: float = 5.0
	var mouth := solid.at[SideRig.MOUTH]
	var axis := (solid.at[SideRig.SCABBARD_END] - mouth).normalized()
	var off := axis.cross(solid.at[SideRig.HA] - mouth).length()
	_check(off < OFF_LINE, "%s, above: the hand is on the line of the scabbard: %.1f" % [what, off])
	_check(solid.at[SideRig.TIP].distance_to(mouth) < OFF_LINE, "%s, above: the point is in the scabbard" % what)
	var apart := solid.at[SideRig.HA_B].distance_to(mouth)
	_check(apart < OFF_MOUTH or solid.frame.turn_deg != 0.0, "%s, above: the other hand is at the mouth: %.1f" % [what, apart])


static func _stand(frame: SideFrame, joint: int) -> Vector3:
	return Vector3(frame.local[joint].x, frame.local[joint].y, frame.aside[joint])


# A foot on the ground stays where it is while the body goes on, also half
# turned, where a stride looks shorter.
func _test_walk() -> void:
	for view_aim: float in [0.0, 45.0]:
		_check_walk(view_aim)


func _check_walk(view_aim: float) -> void:
	const SPEED: float = 60.0
	var motion := SideMotion.new(_make_look(SideLook.Weapon.SWORD))
	motion.view_aim = view_aim
	motion.go(SideMotion.Gait.WALK)
	motion.step(0.5)
	var slid := 0.0
	var last := Vector2.INF
	for _step: int in 120:
		motion.travel += SPEED * SideMotion.STEP_SEC
		motion.step(SideMotion.STEP_SEC)
		var sole := motion.frame.at[SideRig.SOLE] + Vector2(motion.travel, 0.0)
		var is_flat := motion.frame.pose.v[SidePose.FOOT_Y] < 0.01 and absf(motion.frame.pose.v[SidePose.FOOT_A]) < 0.5
		if is_flat and last != Vector2.INF:
			slid = maxf(slid, absf(sole.x - last.x))
		last = sole if is_flat else Vector2.INF
	_check(slid < 0.05, "seen at %d degrees a standing foot slides %.2f a step" % [view_aim, slid])
	_check(motion.get_step_sec() > 0.3 and motion.get_step_sec() < 0.6, "footfalls follow the speed: %.2f" % motion.get_step_sec())


func _test_painting() -> void:
	var face := SideFace.new()
	for kind: Vector2i in [Vector2i(SideLook.Outfit.ROBE, SideLook.Weapon.SWORD), Vector2i(SideLook.Outfit.ROBE, SideLook.Weapon.NONE), Vector2i(SideLook.Outfit.MODERN, SideLook.Weapon.NONE), Vector2i(SideLook.Outfit.MODERN, SideLook.Weapon.SWORD)]:
		for hair: SideLook.Hair in [SideLook.Hair.LONG, SideLook.Hair.SHORT, SideLook.Hair.BUN]:
			var look := SideLook.new(kind.x, kind.y)
			look.hair = hair
			for clip_id: StringName in [&"clip.stand", &"clip.combo", &"clip.shoot", &"clip.shy", &"clip.turn_back", &"clip.turn_us"]:
				var motion := SideMotion.new(look)
				motion.play(clip_id)
				for _look: int in 6:
					motion.step(0.13)
					for mood_id: StringName in [&"mood.neutral", &"mood.angry"]:
						face.mood_id = mood_id
						face.mouth = (face.mouth + 1) % (SideFace.MOUTH_LEVELS + 1)
						_check_painting(motion, look, face, "%s in outfit %s" % [clip_id, kind])


func _check_painting(motion: SideMotion, look: SideLook, face: SideFace, what: String) -> void:
	var painter := SidePainter.new()
	painter.canvas.feather = PIXEL
	painter.canvas.tolerance = PIXEL * SideFigure.STRAY_PX
	painter.paint(motion.frame, motion.strands.points, look, face)
	var count := painter.canvas.get_triangle_count()
	_check(count > 1500 and count < MOST_TRIANGLES, "%s is %d triangles" % [what, count])
	# Nothing floats over somebody who only stands there.
	var highest := 115.0 if motion.clip_id == &"clip.stand" else 260.0
	for point: Vector2 in painter.canvas.get_points():
		if not point.is_finite() or absf(point.x) > 330.0 or absf(point.y) > highest:
			_check(false, "%s paints at %s" % [what, point])
			break
	painter.canvas.clear()
	painter.paint(motion.frame, motion.strands.points, look, face, 0)
	_check(painter.canvas.get_triangle_count() < count * 0.6, "an afterimage of %s is lighter" % what)


# A film's cast: who plays on this rig, and in which clothes.
func _test_look() -> void:
	var play := ScreenplayParser.parse("Nhân vật Mi: nữ, kiếm, áo xanh\nNhân vật Na: nữ, đồ hiện đại, tóc ngắn\nNhân vật Vân: nữ, tay không\nNhân vật Ba: sói, kiếm\nNhân vật Nam: nam, kiếm\nCảnh: rừng trúc\nMi: Chào.\n")
	_check(play.is_valid(), "the cast reads: %s" % ", ".join(play.problems))
	var fits := play.cast.values().filter(func(actor: ScreenplayActor) -> bool: return not BeastCasting.fits(actor)).map(func(actor: ScreenplayActor) -> String: return actor.name)
	_check(fits == ["Mi", "Na", "Vân", "Ba", "Nam"], "all who walk play on the side rig: %s" % [fits])
	var mi := SideCasting.make_look(play.cast["Mi"])
	_check(mi.has_sword() and mi.palette.colors[SidePalette.COAT] == play.cast["Mi"].coat_color, "a sword and the coat asked for")
	var na := SideCasting.make_look(play.cast["Na"])
	_check(na.is_modern() and na.hair == SideLook.Hair.SHORT and not na.has_sword(), "modern clothes and short hair")
	_check(not SideCasting.make_look(play.cast["Vân"]).has_sword(), "bare hands")
	var armed := ScreenplayParser.parse("Nhân vật Na: nữ, đồ hiện đại, kiếm\nCảnh: rừng trúc\nNa: Chào.\n")
	var armed_look := SideCasting.make_look(armed.cast["Na"])
	_check(armed_look.is_modern() and armed_look.has_sword(), "a sword goes with modern clothes when the script says so")


# Whoever the parser lets wear modern clothes is really drawn in them.
func _test_modern_cast() -> void:
	var words := ScreenplayVocabulary.load_default()
	var traits: Array = [""] + words.weapons.keys() + words.races.keys() + words.genders.keys() + words.builds.keys()
	for hair: String in words.hairs:
		traits.append("tóc " + hair)
	for hat: String in words.hats:
		traits.append("mũ " + hat)
	for more: String in traits:
		for gender: String in ["nam", "nữ"]:
			var play := ScreenplayParser.parse("Nhân vật Na: %s, tay không, %s, đồ hiện đại\nCảnh: rừng trúc\nNa: Chào.\n" % [gender, more])
			var na: ScreenplayActor = play.cast["Na"]
			if na.dress_id == &"build.modern":
				var is_modern := SideCasting.make_look(na).is_modern()
				_check(play.is_valid() == is_modern, "%s in modern clothes with \"%s\": %s" % [gender, more, play.problems])


# Whoever stands there has nothing drawn far above their head.
func _test_nothing_floats() -> void:
	const HIGHEST: float = -125.0
	for person: String in ["nữ", "nữ, áo đỏ", "nam, tay không", "bé gái", "bà lão", "nam, mập", "nam, ăn mày"]:
		var play := ScreenplayParser.parse("Nhân vật Na: %s\nCảnh: làng quê\nNa: Chào.\n" % person)
		var figure := SideFigure.new(SideCasting.make_look(play.cast["Na"]))
		figure.record()
		var highest := 0.0
		for point: Vector2 in figure._painter.canvas.get_points():
			highest = minf(highest, point.y)
		_check(highest > HIGHEST, "%s is drawn up to %.0f" % [person, highest])
		figure.free()


# What stays as it is while the script goes on: a fall, a kneel, stone and
# a guard.
func _test_puppet_states() -> void:
	var puppet := _make_puppet()
	_act(puppet, &"act.kneel")
	_act(puppet, &"act.cry")
	_check(puppet.figure.motion.clip_id == &"clip.kneel" and _get_hip(puppet) > -32.0, "cries on her knees: %s" % _get_hip(puppet))
	_act(puppet, &"act.jump")
	_check(_get_hip(puppet) < -44.0, "stands up to jump")
	_act(puppet, &"act.fall")
	_act(puppet, &"act.cry")
	_check(puppet.is_down(), "stays on the ground")
	_act(puppet, &"act.rise")
	_check(not puppet.is_down() and _get_hip(puppet) < -44.0, "and rises when told")
	_act(puppet, &"act.block")
	_check(not puppet.is_calm() and puppet.figure.motion.is_sword_out(), "a guard is no time for gestures")
	_act(puppet, &"act.raise", 0.6)
	_check(puppet.figure.motion.clip_id == &"clip.raise_drawn" and puppet.figure.motion.is_sword_out(), "raises the sword it holds")
	_act(puppet, &"act.nod")
	puppet.figure.motion.is_frozen = true
	puppet.take_hit()
	_act(puppet, &"act.point")
	_check(puppet.figure.motion.clip_id == &"clip.stand", "stone feels nothing: %s" % puppet.figure.motion.clip_id)
	puppet.free()


# Struck, sent off or stopped in the middle of something else.
func _test_interruptions() -> void:
	var puppet := _make_puppet()
	var motion := puppet.figure.motion
	var cue := ScreenplayCue.new()
	cue.id = &"act.combo"
	puppet.perform(cue, 44.0)
	while motion.frame.pose.v[SidePose.X] < 20.0:
		puppet.advance(SideMotion.STEP_SEC, 0.0)
	var before := motion.frame.pose.v[SidePose.X]
	puppet.take_hit()
	puppet.advance(SideMotion.STEP_SEC, 0.0)
	_check(motion.clip_id == &"clip.hit" and absf(motion.frame.pose.v[SidePose.X] - before) < 8.0, "a hit in a short lunge starts where it is: %.1f, %.1f" % [before, motion.frame.pose.v[SidePose.X]])
	cue.id = &"act.walk"
	cue.move_seconds = 2.0
	puppet.start_moving(cue)
	puppet.advance(1.0 / 60.0, 0.05)
	_check(puppet.get_step_sec() < 0.7, "the first steps are heard: %.2f" % puppet.get_step_sec())
	puppet.take_hit()
	puppet.take_blocked_hit()
	_check(motion.gait == SideMotion.Gait.WALK, "a hit on the way does not stop the legs")
	cue.id = &"act.nod"
	cue.move_seconds = 0.0
	puppet.perform(cue, -1.0)
	_check(motion.gait == SideMotion.Gait.WALK, "a nod waits until she is there")
	puppet.stop_moving()
	_check(motion.clip_id == &"clip.nod", "and comes then")
	_act(puppet, &"act.kneel")
	_act(puppet, &"act.skill", 1.0)
	puppet.release()
	for _step: int in 90:
		puppet.advance(1.0 / 30.0, 0.0)
	_check(motion.clip_id == &"clip.stand", "stands after a skill: %s" % motion.clip_id)
	puppet.free()


# Hurt and grief: what lasts, who weeps, and who is on the ground already.
func _test_pain() -> void:
	var puppet := _make_puppet()
	var motion := puppet.figure.motion
	for action_id: StringName in [&"act.wounded", &"act.collapse", &"act.grieve", &"act.clutch_head", &"act.wail"]:
		_act(puppet, action_id, 15.0)
		_check(motion.clip_id == SideMoves.CLIPS[action_id], "%s goes on: %s" % [action_id, motion.clip_id])
	_check(puppet._is_weeping(), "who wails weeps")
	_act(puppet, &"act.collapse", 3.0)
	_act(puppet, &"act.wail", 0.0)
	var highest := 0.0
	for _step: int in 60:
		puppet.advance(1.0 / 30.0, 0.0)
		highest = minf(highest, _get_hip(puppet))
	_check(highest > -22.0, "wails without standing up first: %.1f" % highest)
	_act(puppet, &"act.knocked_back", 1.5)
	_check(puppet.is_down(), "a blow that throws leaves her on the ground")
	puppet.take_hit()
	_check(puppet.is_down(), "where another changes nothing")
	_act(puppet, &"act.rise")
	_check(not puppet.is_down() and _get_hip(puppet) < -44.0, "until she rises")
	_act(puppet, &"act.shock", 0.5)
	_check(int(motion.frame.pose.v[SidePose.FEEL]) == SideFeeling.Kind.SHOCK, "shock shows on the face")
	_act(puppet, &"act.shock")
	_check(motion.clip_id == &"clip.stand" and motion.frame.pose.v[SidePose.FEEL] == 0.0, "and passes")
	puppet.free()


func _make_puppet() -> SidePuppet:
	var play := ScreenplayParser.parse("Nhân vật Mi: nữ, kiếm\nCảnh: rừng trúc\nMi: Chào.\n")
	return SidePuppet.new(play.cast["Mi"], func() -> float: return 0.0, 1.0)


func _act(puppet: SidePuppet, action_id: StringName, seconds: float = 6.0) -> void:
	var cue := ScreenplayCue.new()
	cue.id = action_id
	puppet.perform(cue, -1.0)
	for _step: int in int(seconds * 30.0):
		puppet.advance(1.0 / 30.0, 0.0)


func _get_hip(puppet: SidePuppet) -> float:
	return puppet.figure.motion.frame.at[SideRig.HIP].y


func _make_look(weapon: SideLook.Weapon) -> SideLook:
	return SideLook.new(SideLook.Outfit.ROBE, weapon)
