extends SceneTree

# Headless test of the screenplay engine: the parser reads every kind of
# line and names the line of each mistake, the timeline puts cues one after
# another (or together after "+") with characters apart, voices get the
# right style, every shipped script is valid and every id of the vocabulary
# is one the stage can perform, and the stage plays a script to its end
# with blows landing and mouths moving. Scripts are saved to TEST_DIR only.

const TEST_DIR: String = "user://screenplays_test"
const STEP_SEC: float = 1.0 / 20.0
const BEASTS: String = "Nhân vật Ngựa: con ngựa\nNhân vật Hổ: con hổ\nNhân vật Vịt: con vịt\n"
const CAST: String = "Nhân vật Lan: nữ, kiếm, tóc dài đen, áo đỏ, giọng Mai Anh\nNhân vật Hùng: sói, khiên, to lớn, giọng Thái Sơn trầm\nCảnh: đèo núi, đêm, mưa\n"

var _failures: int = 0


func _initialize() -> void:
	await process_frame
	_test_parser()
	_test_memory()
	_test_jump()
	_test_unseen()
	_test_problems()
	_test_timeline()
	_test_pace()
	_test_fights()
	_test_sword_wave()
	_test_palm_and_chant()
	_test_effects()
	_test_mood_effects()
	_test_marks()
	_test_faces()
	_test_turns()
	_test_blow_effects()
	_test_vocabulary()
	_test_own_places()
	_test_samples()
	_test_shelf()
	await _test_performance()
	await _test_studio()
	print("screenplay_test: %s" % ("OK" if _failures == 0 else "%d failures" % _failures))
	quit(1 if _failures > 0 else 0)


# A line read before is not read again, and must say the same, also among
# other lines than then.
func _test_memory() -> void:
	const RIDERS: String = "Nhân vật Lan: nữ, kiếm\nNhân vật Hùng: nam, thương\nNhân vật Ngựa: con ngựa\nCảnh: đồng cỏ, ngày\nLan vái chào\n%sLan chém Hùng\nLan vái chào\nHùng: Hay lắm!\n"
	var texts: Array[String] = [RIDERS % "", RIDERS % "Lan cưỡi Ngựa\n", RIDERS % ""]
	for path: String in DirAccess.get_files_at("res://Screenplays"):
		if path.ends_with(".txt"):
			var text := FileAccess.get_file_as_string("res://Screenplays/" + path)
			texts.append(text)
			var lines := text.split("\n")
			lines.reverse()
			texts.append("\n".join(lines))
	for text: String in texts:
		var recalled := ScreenplayParser.parse(text)
		var again := ScreenplayParser.parse(text)
		ScreenplayLineMemory.forget()
		var fresh := ScreenplayParser.parse(text)
		var told := _tell_cues(fresh)
		_check(_tell_cues(recalled) == told and _tell_cues(again) == told and again.problems == fresh.problems, "remembered lines say the same: %s" % text.left(60))
	# A new word makes another line of the same letters.
	var asked := CAST + "Đạo cụ: quả thử nghiệm ở Lan\n"
	var words := ScreenplayVocabulary.load_default()
	_check(not ScreenplayParser.parse(asked).is_valid(), "nobody knows this prop")
	words.add_prop(&"prop.lute", ["quả thử nghiệm"])
	_check(ScreenplayParser.parse(asked).is_valid(), "now it is known")
	words.props.erase("quả thử nghiệm")
	words.revision += 1
	words._indices.clear()
	_check(not ScreenplayParser.parse(asked).is_valid(), "and forgotten")


func _tell_cues(play: Screenplay) -> Array[String]:
	var told: Array[String] = []
	for cue: ScreenplayCue in play.cues:
		var fields: Array = []
		for property: Dictionary in cue.get_property_list():
			if property["usage"] & PROPERTY_USAGE_SCRIPT_VARIABLE:
				var value: Variant = cue.get(property["name"])
				fields.append("%s=%s" % [property["name"], value.key_text() if value is VoiceStyle else value])
		told.append(",".join(fields))
	return told


# On its way to a moment the stage paints nobody, and it is there only once
# the people of the street can be painted at once.
func _test_unseen() -> void:
	var stage := StageView.new()
	var picture := StagePicture.new(stage)
	picture.size = Vector2(360, 640)
	root.add_child(picture)
	stage.open(ScreenplayParser.parse(CAST + "Đám đông: 6 người đi lại\nLan vái chào\nHùng cười\nChờ 3 giây\n"))
	picture.hold(true)
	_check(not stage._troupe.visible and not stage._crowd.rows[0].visible and stage.visible, "a picture that is held paints nobody")
	stage.start_seek(2.0)
	var turns := 0
	while not stage.go_on_seeking(1.0) and turns < 2000:
		turns += 1
	var walkers: Array[Node] = []
	for row: Node2D in stage._crowd.rows:
		walkers.append_array(row.get_children())
	_check(absf(stage.time - 2.0) < 0.01 and walkers.size() == 6, "it arrives: %s, %d in the street" % [stage.time, walkers.size()])
	_check(walkers.all(func(walker: CrowdWalker) -> bool: return walker.is_filmed()), "with everyone filmed")
	picture.hold(false)
	_check(stage._troupe.visible and stage._crowd.rows[0].visible, "and paints them again")
	picture.queue_free()


# A jump leaves out most of the way, and must end as if it had not.
func _test_jump() -> void:
	const MOMENTS: Array[float] = [8.0, 29.0, 47.0]
	var text := FileAccess.get_file_as_string("res://Screenplays/ke_giu_cua_ai.txt")
	var stages: Array[StageView] = []
	for index: int in 2:
		var stage := StageView.new()
		stage.size = Vector2(360, 640)
		root.add_child(stage)
		stage.open(ScreenplayParser.parse(text))
		stages.append(stage)
	for moment: float in MOMENTS:
		stages[0].seek(moment)
		stages[1].seek_scene(stages[1]._find_scene_line(moment))
		while moment - stages[1].time >= 0.001:
			stages[1].advance(minf(StageView.SEEK_STEP_SEC, moment - stages[1].time))
		_check(not stages[0]._cast.is_empty() and stages[0]._cast.keys() == stages[1]._cast.keys(), "the same people at %s" % moment)
		for actor_name: String in stages[0]._cast:
			var jumped := (stages[0]._cast[actor_name].puppet as SidePuppet).figure.motion
			var walked := (stages[1]._cast[actor_name].puppet as SidePuppet).figure.motion
			var farthest := absf(stages[0].get_actor_x(actor_name) - stages[1].get_actor_x(actor_name))
			for joint: int in walked.frame.at.size():
				farthest = maxf(farthest, jumped.frame.at[joint].distance_to(walked.frame.at[joint]))
			for strand: int in walked.strands.points.size():
				for link: int in walked.strands.points[strand].size():
					farthest = maxf(farthest, jumped.strands.points[strand][link].distance_to(walked.strands.points[strand][link]))
			_check(jumped.clip_id == walked.clip_id and not jumped.is_hurried and farthest < 0.1, "%s is the same after a jump to %s: %f off" % [actor_name, moment, farthest])
	for stage: StageView in stages:
		stage.queue_free()


func _check(condition: bool, what: String) -> void:
	if not condition:
		_failures += 1
		printerr("FAIL: %s" % what)


func _test_parser() -> void:
	var play := ScreenplayParser.parse("Tên: Thử\nKhung: ngang\n# ghi chú\n" + CAST + "Lan chạy vào từ trái\n+ Hùng vào từ phải\nLan (giận, hét): Dừng lại: ngay!\nLan tung mưa lửa vào Hùng\nMáy quay: cận Lan\nHiệu ứng: sét ở Hùng\nChờ: 1.5\nLời dẫn (giọng Thiện Minh): Hết.\n")
	_check(play.is_valid(), "a full script reads without problems: %s" % ", ".join(play.problems))
	_check(play.title == "Thử" and play.get_frame_size() == Vector2i(1280, 720), "title and frame")
	var lan := play.cast["Lan"]
	_check(lan.gender == &"gender.female" and lan.class_id == &"class.sword" and lan.hair_id == &"hair.long" and lan.voice == "Mai Anh", "Lan's looks and voice")
	var hung := play.cast["Hùng"]
	_check(hung.race_id == &"race.wolf" and hung.is_big and hung.voice_tones.has(&"tone.low"), "Hùng's looks and tone")
	var kinds := play.cues.map(func(cue: ScreenplayCue) -> StringName: return cue.kind)
	_check(kinds == [ScreenplayCue.SCENE, ScreenplayCue.ACT, ScreenplayCue.ACT, ScreenplayCue.SAY, ScreenplayCue.ACT, ScreenplayCue.CAMERA, ScreenplayCue.EFFECT, ScreenplayCue.WAIT, ScreenplayCue.NARRATE], "cue kinds in order: %s" % [kinds])
	var line := play.cues[3]
	_check(line.text == "Dừng lại: ngay!" and line.mood_id == &"mood.shout", "a line keeps its own colon and mood")
	_check(line.voice_style != null and line.voice_style.effort > 0.0, "a shout is spoken with effort")
	_check(play.cues[4].id == &"act.skill" and play.cues[4].skill_id == &"tactics_skill.fire_rain" and play.cues[4].target == "Hùng", "a skill, its name and its target")
	_check(play.cues[2].is_with_previous and not play.cues[1].is_with_previous, "\"+\" starts with the line before")


func _test_problems() -> void:
	var play := ScreenplayParser.parse(CAST + "Lan nhảy múa ba lê\nCảnh: hỏa tinh, đêm\nBay lên trời\n")
	_check(play.problems.size() == 3, "three mistakes, three problems: %s" % [play.problems])
	for index: int in play.problems.size():
		_check(play.problems[index].begins_with("Dòng %d:" % (index + 4)), "problem names its line: %s" % play.problems[index])
	_check(not ScreenplayParser.parse("").is_valid(), "an empty script is not playable")
	_check(ScreenplayParser.parse("::::\n+\n()").problems.size() > 0, "rubbish is reported, not crashed on")


func _test_timeline() -> void:
	var play := ScreenplayParser.parse(CAST + "Lan vào từ trái\n+ Hùng vào từ phải\nLan: Một hai ba bốn năm.\nLan chém Hùng\nHùng đỡ đòn\nLan chém liên hoàn Hùng\n")
	var plan := StageTimeline.new(play, func(cue: ScreenplayCue) -> float: return 2.0 if cue.kind == ScreenplayCue.SAY else 0.0)
	var cues := play.cues
	_check(cues[1].start == cues[2].start, "entering together")
	_check(cues[1].to_x < 0.0 and cues[2].to_x > 0.0, "each on the side it came from")
	_check(is_equal_approx(cues[3].seconds, 2.0 + StageTimeline.LINE_PAUSE_SEC), "a line lasts as long as its voice")
	_check(cues[4].start >= cues[3].get_end() - 0.001, "one thing after another")
	_check(absf(cues[4].to_x - cues[2].to_x) >= StageTimeline.MIN_GAP, "a swordsman stops before the target")
	_check(cues[4].impacts[0] > cues[4].move_seconds, "the blow lands after the run")
	_check(not cues[4].is_blocked and cues[6].is_blocked, "a guard blocks the next blow only")
	for weapon: String in ["khiên", "kiếm"]:
		var kneeling := ScreenplayParser.parse("Nhân vật Lan: nữ, kiếm\nNhân vật Hùng: nam, %s\nCảnh: rừng trúc\nHùng quỳ đỡ\n+ Lan chém Hùng\n" % weapon)
		StageTimeline.new(kneeling, func(_cue: ScreenplayCue) -> float: return 0.0)
		_check(kneeling.cues[-1].is_blocked == (weapon == "khiên"), "kneeling blocks behind a shield only: %s" % weapon)
	_check(plan.total_seconds > cues[-1].get_end(), "the film runs a little past the last cue")
	_test_side_moves()
	_test_answers()
	var staging := StageTimeline.new(ScreenplayParser.parse(CAST + "Chờ: 2\nLan hiện ra\nHùng: Ta ở đây từ đầu.\nHùng ra\nHùng: Ta quay lại.\n"), func(_cue: ScreenplayCue) -> float: return 1.0)
	var times := staging.placements.map(func(placement: StageTimeline.Placement) -> String: return "%s %s" % [placement.actor, "at once" if placement.time == 0.0 else "later"])
	_check(times == ["Hùng at once", "Lan later", "Hùng later"], "who speaks was there, who appears or returns was not: %s" % [times])


# The pace of a film stretches the moves and rests after them, and nothing else.
func _test_pace() -> void:
	const FIGHT: String = "Lan chém liên hoàn Hùng\nHùng gật đầu\n+ Lan gật đầu\nLan bắn cung Hùng\nChờ: 0.1\nLan ra bên phải\n"
	var ends: Array[float] = []
	for pace: String in ["nhanh", "vừa", "chậm"]:
		var play := ScreenplayParser.parse("Nhịp: %s\n" % pace + CAST + FIGHT)
		_check(play.is_valid(), "a pace reads: %s" % ", ".join(play.problems))
		ends.append(StageTimeline.new(play, func(_cue: ScreenplayCue) -> float: return 0.0).total_seconds)
		var speed := play.get_move_speed()
		var rest := play.get_rest_sec()
		var cues := play.cues
		var combo := StageActions.find_move(&"act.combo", play.cast["Lan"])
		_check(is_equal_approx(cues[1].seconds - cues[1].move_seconds, combo.seconds / speed) and is_equal_approx(cues[1].impacts[2] - cues[1].move_seconds, combo.impacts[2] / speed), "%s: blows land as late as the move is slow" % pace)
		_check(is_equal_approx(cues[2].start, cues[1].get_end() + rest) and cues[3].start == cues[2].start, "%s: a rest after an action, not before what goes along" % pace)
		var shot := StageActions.find_move(&"act.shoot", play.cast["Lan"])
		_check(is_equal_approx(cues[4].impacts[0] - StageActions.FLIGHT_SEC, (shot.impacts[0] - StageActions.FLIGHT_SEC) / speed), "%s: an arrow flies as fast as ever" % pace)
		_check(is_equal_approx(cues[5].start, cues[4].get_end()) and is_equal_approx(cues[6].start, cues[5].get_end()), "%s: a pause of the writer's own takes the place of the rest" % pace)
	_check(ends[0] < ends[1] and ends[1] < ends[2], "slower films are longer: %s" % [ends])
	_check(ScreenplayParser.parse(CAST).pace_id == &"pace.normal" and ScreenplayParser.parse("Nhịp: bay\n" + CAST).problems.size() >= 1, "a film without a pace has the usual one, an unknown one is a problem")


func _test_fights() -> void:
	const FIGHTERS: String = "Nhân vật Lan: nữ, kiếm\nNhân vật Hùng: nam, kiếm khách, kiếm\nCảnh: rừng trúc\nLan đứng sẵn bên trái\nHùng đứng sẵn bên phải\n"
	var fight := "Lan chém Hùng\nHùng chém Lan\nLan né đòn\nLan chém liên hoàn Hùng\n+ Hùng đỡ đòn\nHùng chém Lan\nLan ngã\n"
	var play := ScreenplayParser.parse(FIGHTERS + fight + "Hùng cúi chào\n")
	_check(play.is_valid(), "the fight reads: %s" % ", ".join(play.problems))
	var plan := StageTimeline.new(play, func(_cue: ScreenplayCue) -> float: return 0.0)
	var cues := play.cues.slice(3)
	var cut := StageActions.find_move(&"act.attack", play.cast["Lan"])
	_check(plan.fights.size() == 7 and not plan.fights.has(cues[7]), "seven steps are one fight, the bow is not of it")
	_check(cues[0].seconds < cut.seconds / play.get_move_speed() and cues[1].start < cues[0].get_end(), "a counter starts while the blow is recovered from")
	var landed: Array[float] = []
	for index: int in [0, 1, 3, 5]:
		landed.append(cues[index].start + cues[index].impacts[-1])
		var gap: float = cues[index].start + cues[index].impacts[0] - landed[-2] if landed.size() > 1 else 1.0
		_check(gap > 0.4 and gap < 1.6, "blows follow at a pace the eye can keep: %.2f" % gap)
	_check(cues[2].start < landed[1] and cues[1].missed_until > cues[1].impacts[0], "a dodge begins before the blow, which misses")
	_check(cues[3].is_blocked and cues[3].missed_until == 0.0 and cues[4].start < landed[2], "a guard is up when the blow comes")
	_check(cues[5].guard_sec == 0.0 and cues[5].seconds > cues[1].seconds, "the last blow is shown to its end")
	_check(cues[6].start > landed[3] and cues[6].start < cues[5].get_end(), "who falls does so from the blow")
	_check(is_equal_approx(cues[7].start, plan.fights[cues[0]].get_end() + play.get_rest_sec()), "then comes the rest")
	for index: int in range(1, cues.size()):
		_check(cues[index].start >= cues[index - 1].start, "steps start in the order of the script")
	var lone := StageTimeline.new(ScreenplayParser.parse(FIGHTERS + "Lan chém Hùng\nLan: Xong.\nHùng chém Lan\n"), func(_cue: ScreenplayCue) -> float: return 0.0)
	_check(lone.fights.is_empty(), "a line between two blows keeps them apart")
	const FACE: String = "Hùng tỏ vẻ sợ hãi\n"
	var faced := ScreenplayParser.parse(FIGHTERS + fight.insert(fight.find("Hùng chém"), FACE) + FACE + "Hùng cúi chào\n")
	var faced_plan := StageTimeline.new(faced, func(_cue: ScreenplayCue) -> float: return 0.0)
	var faces := faced.cues.filter(func(cue: ScreenplayCue) -> bool: return cue.id == &"act.face")
	_check(faced.is_valid() and faces.size() == 2 and faced_plan.fights.has(faces[0]) and not faced_plan.fights.has(faces[1]), "a face changes within a fight, and after it on its own")
	_check(is_equal_approx(faced.cues[5].start, cues[1].start) and is_equal_approx(faced.cues[8].start, cues[4].start), "a change of face holds nobody up")
	_test_fighting_stage(play, cues, landed[1])


func _test_fighting_stage(play: Screenplay, cues: Array[ScreenplayCue], missed: float) -> void:
	var stage := StageView.new()
	stage.size = Vector2(360, 640)
	root.add_child(stage)
	stage.set_process(false)
	stage.open(play)
	stage.play()
	while stage.time < cues[0].start + cues[0].impacts[-1]:
		stage.advance(STEP_SEC)
	var lan: SidePuppet = stage._cast["Lan"].puppet
	var stays_out := true
	var was_hit := false
	while stage.time < cues[5].start:
		stage.advance(STEP_SEC)
		stays_out = stays_out and lan.figure.motion.is_sword_out() and lan.figure.motion._put_away == null
		was_hit = was_hit or (absf(stage.time - missed) < 0.2 and lan.figure.motion.clip_id == &"clip.hit")
	_check(stays_out, "the sword stays in the hand as long as they fight")
	_check(not was_hit, "a dodged blow does not hurt")
	while stage.is_playing:
		stage.advance(STEP_SEC)
	_check(not (stage._cast["Hùng"].puppet as SidePuppet)._is_fighting, "after the fight nobody is on guard")
	stage.queue_free()


# Actors of the side-view rig bring their own times, distances and speeds.
func _test_side_moves() -> void:
	var play := ScreenplayParser.parse(CAST.replace("sói, khiên, to lớn", "nam, cưỡi ngựa") + "Lan chí mạng Hùng\nLan bắn cung Hùng\nHùng chí mạng Lan\nLan bứt tốc\nLan né\nHùng né\nLan e thẹn\n")
	_check(play.is_valid(), "the new actions read: %s" % ", ".join(play.problems))
	StageTimeline.new(play, func(_cue: ScreenplayCue) -> float: return 0.0)
	var cues := play.cues
	var critical := SideMoves.find(&"act.critical", SideWeapon.get_weapon(SideLook.Weapon.SWORD), SideBodies.get_body(SideBodies.Kind.WOMAN))
	_check(cues[1].impacts.size() == critical.impacts.size() and cues[1].seconds >= critical.impacts[-1], "every blow of the critical chain lands within it")
	_check(cues[2].impacts.size() == 1 and cues[2].move_seconds == 0.0, "a bow is shot from where one stands")
	_check(cues[3].impacts.size() == SideCasting.find_move(&"act.critical", play.cast["Hùng"]).impacts.size(), "a rider fights with the weapon's own moves")
	_check(cues[4].is_sprinting and absf(cues[4].to_x - cues[4].from_x) > 60.0, "a dash without a goal crosses the stage")
	_check(cues[5].to_x == cues[5].from_x, "a dodge comes back by itself")
	_check(cues[7].seconds > 2.0, "being shy takes its time")


# Who is hit and then said to be struck is struck by that very blow.
func _test_answers() -> void:
	var play := ScreenplayParser.parse(CAST + "Lan vào từ trái\n+ Hùng vào từ phải\nLan chém liên hoàn Hùng\nHùng bị đánh văng\nHùng đứng dậy\nLan trúng bụng\nHùng chém Lan\nLan khóc\n")
	_check(play.is_valid(), "the ways to be struck read: %s" % ", ".join(play.problems))
	StageTimeline.new(play, func(_cue: ScreenplayCue) -> float: return 0.0)
	var cues := play.cues
	var blow := cues[3]
	_check(blow.answer_id == &"act.knocked_back" and is_equal_approx(cues[4].start, blow.start + blow.impacts[-1]), "flies off as the last blow lands")
	_check((cues[4].to_x - cues[4].from_x) * (cues[4].from_x - blow.to_x) > 0.0, "and away from who struck")
	_check(cues[5].start >= cues[4].get_end() - 0.001 and cues[5].from_x == cues[4].to_x, "rises where he fell")
	_check(cues[6].start >= cues[5].get_end() - 0.001, "a hurt without a blow waits for its turn")
	var riding := ScreenplayParser.parse(CAST + "Nhân vật Hổ: con hổ\nNhân vật Mai: nữ, kiếm, cưỡi ngựa\nHổ bị thương\nMai bị thương\nMai trúng mặt\n")
	_check(riding.is_valid() and riding.cues.slice(-3).map(func(cue: ScreenplayCue) -> StringName: return cue.id) == [&"act.hit", &"act.hit", &"act.hit_face"], "animals and riders are hurt their own way: %s" % ", ".join(riding.problems))
	_check(not ScreenplayParser.parse(CAST + "Nhân vật Mai: nữ, cưỡi ngựa\nMai bị đánh văng\n").is_valid(), "nobody is thrown out of the saddle")
	_check(cues[7].answer_id == &"" and cues[8].start >= cues[7].get_end() - 0.001, "crying is no answer to a blow")


# A sword wave flies fast, and later into who stands farther.
func _test_sword_wave() -> void:
	var play := ScreenplayParser.parse(CAST + "Lan đứng sẵn bên trái\nHùng đứng sẵn bên phải\nLan phóng kiếm khí Hùng\nHiệu ứng: kiếm khí ở Lan\n")
	StageTimeline.new(play, func(_cue: ScreenplayCue) -> float: return 0.0)
	var wave := play.cues[3]
	_check(play.is_valid() and wave.to_x == wave.from_x and wave.launch_sec > 0.0, "a sword wave leaves from where its sender stands")
	_check(wave.impacts[0] > wave.launch_sec and wave.impacts[0] < wave.launch_sec + 0.25, "and is there in a blink: %.2f after %.2f" % [wave.impacts[0], wave.launch_sec])
	_check(play.cues[4].kind == ScreenplayCue.ACT and play.cues[4].id == &"act.sword_wave", "as an effect of a character it is the same cut")


# The force of a palm flies out of the hand; only a chant falls from the sky.
func _test_palm_and_chant() -> void:
	var play := ScreenplayParser.parse(CAST + """Lan đứng sẵn bên trái
Hùng đứng sẵn bên phải
Lan tung chưởng Hùng
Lan niệm phép Hùng
Lan niệm mưa lửa vào Hùng
Lan tung mưa lửa vào Hùng
Hiệu ứng: chưởng ở Lan
""")
	_check(play.is_valid(), "palms and chants read: %s" % ", ".join(play.problems))
	StageTimeline.new(play, func(_cue: ScreenplayCue) -> float: return 0.0)
	var palm := play.cues[3]
	_check(palm.id == SideMoves.PALM and palm.to_x == palm.from_x and palm.impacts[0] > palm.launch_sec + 0.05, "a palm strikes from where it stands")
	_check(play.cues[4].id == SideMoves.CHANT and play.cues[4].skill_id == &"" and play.cues[4].impacts[0] > FxHeaven.FALL_SEC, "a chant needs no skill")
	_check(play.cues[5].id == SideMoves.CHANT and play.cues[5].skill_id == &"tactics_skill.fire_rain" and play.cues[5].target == "Hùng", "but may name one")
	_check(play.cues[7].id == SideMoves.PALM and play.cues[7].actor == "Lan", "as an effect of a character it is the same strike")
	for skill_id: StringName in ScreenplayVocabulary.load_default().skills.values():
		_check(StageSkills.get_look(skill_id).path != &"path.fall", "%s does not fall from the sky" % skill_id)
		_check(StageSkills.is_on_caster(skill_id) or StageSkills.get_look(skill_id, true).path == &"path.fall", "but does when it is chanted")
	_check(ScreenplayWriter.write_cue(play.cues[5]).contains("mưa lửa vào Hùng"), "it is written back with its skill")
	_test_elements()
	var stage := StageView.new()
	stage.size = Vector2(360, 640)
	root.add_child(stage)
	stage.set_process(false)
	stage.open(play)
	stage.play()
	var seen: Dictionary[StringName, FxShot] = {}
	var hand := Vector2.ZERO
	while stage.is_playing:
		stage.advance(STEP_SEC)
		for shot: FxShot in stage._fx._shots:
			if not seen.has(shot.effect.id):
				seen[shot.effect.id] = shot
				if shot.effect.id == &"fx.palm":
					hand = stage._cast["Lan"].get_palm()
	_check(seen.has(&"fx.palm") and seen[&"fx.palm"].place.distance_to(hand) < 3.0, "it leaves the palm")
	_check(seen.has(&"fx.heaven") and absf(seen[&"fx.heaven"].place.x - stage.get_actor_x("Hùng")) < 1.0, "the sky falls on who it is meant for")
	stage.queue_free()


# "tung chưởng lửa", "tung hỏa chưởng", "niệm phép sét".
func _test_elements() -> void:
	var words := ScreenplayVocabulary.load_default()
	for word: String in words.elements:
		_check(FxElement.COLORS.has(words.elements[word]) and FxHeaven.OWN.has(words.elements[word]), "\"%s\" is an element" % word)
	for id: StringName in FxElement.COLORS:
		var word: String = words.elements.find_key(id)
		_check(FxPalette.SETS.has(FxElement.COLORS[id]), "%s has colours" % id)
		for line: String in ["Lan tung chưởng %s vào Hùng", "Lan niệm phép %s vào Hùng", "Lan tung %s chưởng vào Hùng"]:
			var read := ScreenplayParser.parse(CAST + line % word)
			var is_right := read.is_valid() and read.cues[-1].element_id == id and read.cues[-1].target == "Hùng" and read.cues[-1].id in [SideMoves.PALM, SideMoves.CHANT]
			_check(is_right, "%s: %s" % [line % word, ", ".join(read.problems)])
			if is_right:
				_check(ScreenplayParser.parse(CAST + ScreenplayWriter.write_cue(read.cues[-1])).cues[-1].element_id == id, "%s is written back" % word)
	var named := ScreenplayParser.parse(CAST + "Nhân vật Phong: nam\nLan tung chưởng Phong\nLan niệm mưa lửa vào Hùng")
	_check(named.is_valid() and named.cues[-2].element_id == &"" and named.cues[-2].target == "Phong", "somebody called Phong is not the wind")
	_check(named.is_valid() and named.cues[-1].skill_id == &"tactics_skill.fire_rain" and named.cues[-1].element_id == &"", "a skill is not an element")


# The light of a cut hangs on the blade, wherever the move takes it.
func _test_slash_on_blade() -> void:
	const NEAR: float = 4.0
	for weapon: String in ["kiếm", "khiên", "kiếm, cưỡi ngựa"]:
		var play := ScreenplayParser.parse("Nhân vật Mai: nữ, %s\nNhân vật Hùng: nam\nMai đứng sẵn bên trái\nHùng đứng sẵn bên phải\nMai chém Hùng\n" % weapon)
		var stage := StageView.new()
		stage.size = Vector2(360, 640)
		root.add_child(stage)
		stage.set_process(false)
		stage.open(play)
		stage.play()
		var slash: FxShot = null
		while stage.is_playing and slash == null:
			stage.advance(STEP_SEC)
			for shot: FxShot in stage._fx._shots:
				slash = shot if shot.effect.id == &"fx.slash" and not shot.awaits_blade() else slash
		var swing := stage._cast["Mai"].get_swing()
		_check(slash != null and slash.swing != null and swing != null and slash.swing.tips[-1].distance_to(swing.tips[-1]) < NEAR, "%s: the slash ends at the point of the blade" % weapon)
		stage.queue_free()


# Light washes over a memory as it comes, and as it goes if it does.
func _test_memory_effect() -> void:
	var painter := FxFrame.new()
	var shot := FxShot.new()
	shot.seconds = 6.0
	var veils: Array[float] = []
	for time: float in [0.0, 3.0, 6.0]:
		shot.time = time
		veils.append(painter.memory_grade(shot).veil)
	_check(veils == ([1.0, 0.0, 1.0] as Array[float]), "a memory comes and goes through light: %s" % [veils])
	shot.seconds = INF
	shot.time = 60.0
	_check(painter.memory_grade(shot).veil == 0.0, "one that stays is clear")
	var gone := painter.memory_grade(shot)
	gone.fade(0.0)
	_check(gone.memory == 0.0 and not gone.is_seen(), "faded out, nothing of it is left")


# Fear shows where the face is, also after the camera has cut to another side.
func _test_fear_from_every_side() -> void:
	var stage := StageView.new()
	stage.size = Vector2(360, 640)
	root.add_child(stage)
	stage.set_process(false)
	stage.open(ScreenplayParser.parse(CAST + "Lan đứng sẵn\nLan (sợ): Một hai ba bốn năm.\n"))
	stage.play()
	while stage.is_playing and stage._fx._shots.is_empty():
		stage.advance(STEP_SEC)
	_check(stage._fx._shots.size() == 1 and stage._fx._shots[0].effect.id == &"fx.dread", "a line in fear brings dread")
	if not stage._fx._shots.is_empty():
		var shot := stage._fx._shots[0]
		for view: Array in [[0.0, 0.0, false], [45.0, sqrt(0.5), false], [90.0, 1.0, false], [-90.0, -1.0, true]]:
			shot.actor.puppet.view_aim = view[0]
			shot.look_at_actor()
			_check(is_equal_approx(shot.frontness, view[1]) and shot.is_from_behind() == view[2], "at %d degrees the effect knows where the face is: %s" % [view[0], shot.frontness])
		var face := (shot.actor.puppet as SidePuppet).figure.face
		var deepest := 0.0
		while stage.is_playing and stage._fx._shots.has(shot):
			stage.advance(STEP_SEC)
			deepest = maxf(deepest, face.dread)
		_check(is_equal_approx(deepest, 1.0) and face.dread == 0.0, "the face goes purple and calms down again: %s, %s" % [deepest, face.dread])
	stage.queue_free()


func _test_effects() -> void:
	_test_slash_on_blade()
	_test_fear_from_every_side()
	_test_memory_effect()
	for effect_id: StringName in StageEffects.table:
		var mood := StageEffects.find(effect_id).mood
		_check(mood == &"" or SideMoodFaces.has_face(mood), "%s has a face that exists" % effect_id)
		_check(mood != &"" or StageEffects.find(effect_id).eyes_id == &"", "%s, being eyes, has a face" % effect_id)
		_check(StageEffects.find(effect_id).needs_actor() == ScreenplayParser.PERSONAL_EFFECTS.has(effect_id), "the parser knows whether %s needs a character" % effect_id)
	var read := ScreenplayParser.parse(CAST + "Hiệu ứng: lửa màu xanh dương ở Lan trong 2 giây\nHiệu ứng: nổ màu #20ff80\n")
	_check(read.is_valid() and read.cues[1].color.a > 0.0 and read.cues[1].target == "Lan" and read.cues[1].asked_seconds == 2.0, "an effect takes a colour: %s" % ", ".join(read.problems))
	_check(read.cues[2].color.is_equal_approx(Color("20ff80")), "also a written one")
	_check(not ScreenplayParser.parse(CAST + "Hiệu ứng: mắt quỷ\n").is_valid(), "eyes need someone to have them")
	var beasts := CAST + "Nhân vật Hổ: con hổ\n"
	_check(not ScreenplayParser.parse(beasts + "Hiệu ứng: mắt quỷ ở Hổ\n").is_valid(), "an animal keeps its eyes")
	_check(ScreenplayParser.parse(beasts + "Hiệu ứng: tan biến ở Hổ\n").is_valid(), "but may dissolve")
	var stage := StageView.new()
	stage.size = Vector2(360, 640)
	root.add_child(stage)
	stage.set_process(false)
	stage.open(ScreenplayParser.parse(CAST + "Lan đứng sẵn\nHiệu ứng: mắt quỷ ở Lan trong 1 giây\nHiệu ứng: tan thành tro ở Lan\nHiệu ứng: mực loang\nCảnh: làng quê\nChờ: 2\n"))
	stage.play()
	var face: SideFace
	while stage.is_playing:
		if stage._scene_count == 1 and stage._cast.has("Lan"):
			face = (stage._cast["Lan"].puppet as SidePuppet).figure.face
		var before := stage._scene_count
		stage.advance(STEP_SEC)
		if stage._scene_count == 2 and before == 1:
			_check(stage._fx.has_cover() and stage._screen_fx._dark == 0.0, "a scene opens under the ink, not out of the black")
	_check(face != null and face.eyes_id == &"eyes.demon", "changed eyes stay changed")
	_check(face != null and face.mood_id == &"mood.hurt", "an effect shows in the face of whoever it happens to")
	_check(not stage._fx.has_cover(), "the ink draws back")
	stage.queue_free()


func _test_mood_effects() -> void:
	const LINES: String = "Lan đứng sẵn\nLan (giận): Một.\nLan (giận): Hai.\nLan (buồn): Ba.\nChờ: 4\nLan (buồn): Bốn.\nLan (giận): Năm.\nLan khóc\n"
	for setting: String in ["", "Hiệu ứng cảm xúc: tắt\n"]:
		var stage := StageView.new()
		stage.size = Vector2(360, 640)
		root.add_child(stage)
		stage.set_process(false)
		stage.open(ScreenplayParser.parse(setting + CAST + LINES))
		stage.play()
		var shown: Array[FxShot] = []
		var reddest := 0.0
		var face: SideFace
		while stage.is_playing:
			stage.advance(STEP_SEC)
			if stage._cast.has("Lan"):
				face = (stage._cast["Lan"].puppet as SidePuppet).figure.face
				reddest = maxf(reddest, face.flush)
			for shot: FxShot in stage._fx._shots:
				if not shown.has(shot):
					shown.append(shot)
		var ids := shown.map(func(shot: FxShot) -> StringName: return shot.effect.id)
		_check(ids == ([&"fx.anger", &"fx.gloom", &"fx.gloom"] if setting == "" else []), "lines show a feeling once and not in a row, crying always, unless turned off: %s" % [ids])
		_check(shown.all(func(shot: FxShot) -> bool: return shot.is_quiet), "and quietly")
		_check(is_equal_approx(reddest, 1.0 if setting == "" else 0.0), "anger reddens the face, unless turned off: %s" % reddest)
		_check(face != null and face.flush == 0.0, "which calms down again")
		if shown.size() == 3:
			_check(shown[1].get_form(3) != shown[2].get_form(3), "the second time in another form")
		stage.queue_free()


# A blade wounds and a fist does not; a series ends in a heavy cut; who is
# struck by nobody is seen to be hurt all the same.
func _test_blow_effects() -> void:
	for fight: Array in [
		["kiếm", "Lan liên hoàn Hùng\nHùng trúng mặt\n", [&"fx.slash", &"fx.wound", &"fx.slash", &"fx.wound", &"fx.slash", &"fx.wound"]],
		["tay không", "Lan đánh Hùng\nHùng trúng bụng\n", [&"fx.hit"]],
		["kiếm", "Lan trọng thương\n", [&"fx.wound"]],
	]:
		var stage := StageView.new()
		stage.size = Vector2(360, 640)
		root.add_child(stage)
		stage.set_process(false)
		stage.open(ScreenplayParser.parse("Nhân vật Lan: nữ, %s\nNhân vật Hùng: nam, kiếm\nCảnh: rừng trúc, đêm\nLan đứng sẵn bên trái\nHùng đứng sẵn bên phải\n%s" % [fight[0], fight[1]]))
		stage.play()
		var shown: Array[FxShot] = []
		while stage.is_playing:
			stage.advance(STEP_SEC)
			for shot: FxShot in stage._fx._shots:
				if not shown.has(shot):
					shown.append(shot)
		var ids := shown.map(func(shot: FxShot) -> StringName: return shot.effect.id)
		_check(ids == fight[2], "%s: %s" % [fight[1], ids])
		if ids.size() == 6:
			_check(shown[0].blow == FxShot.Blow.CUT and shown[4].blow == FxShot.Blow.HEAVY, "the last cut is the heavy one")
			_check(shown[5].ground > shown[3].ground, "and lands in the face")
			_check(shown[0].get_form(6) != shown[2].get_form(6), "cuts look different")
		stage.queue_free()


# A face changes smoothly without a line, a blow only passes over it.
# What blows leave on a face is there from the moment it is told of until it
# is taken off, also in a film opened in the middle.
func _test_marks() -> void:
	const FILM: String = "Nhân vật Lan: nữ\nNhân vật Hùng: nam, sẹo\nCảnh: rừng trúc\nLan đứng sẵn\nHùng đứng sẵn\nChờ: 1\nHiệu ứng: bầm mắt ở Lan\nHùng bị u đầu\nLan bị chảy máu mũi.\nChờ: 1\nCảnh: làng quê\nLan đứng sẵn\nHùng đứng sẵn\nChờ: 2\nLan hết vết thương\nChờ: 2\n"
	var play := ScreenplayParser.parse(FILM)
	_check(play.is_valid(), "marks read: %s" % ", ".join(play.problems))
	_check(play.cast["Hùng"].marks == [&"mark.scar"], "one there from the start is a trait")
	var stage := StageView.new()
	stage.size = Vector2(360, 640)
	root.add_child(stage)
	stage.set_process(false)
	stage.open(play)
	var told: Array[ScreenplayCue] = play.cues.filter(func(cue: ScreenplayCue) -> bool: return ScreenplayVocabulary.is_mark(cue.id))
	_check(told.size() == 4 and told[1].target == "Hùng" and told[1].id == &"mark.lump_head", "\"bị\" is an effect on that one")
	var second_scene: ScreenplayCue = play.cues.filter(func(cue: ScreenplayCue) -> bool: return cue.kind == ScreenplayCue.SCENE)[-1]
	for case: Array in [[told[0].start - 0.2, [], [&"mark.scar"]], [told[2].start + 0.2, [&"mark.black_eye", &"mark.nosebleed"], [&"mark.scar", &"mark.lump_head"]], [second_scene.start + 1.5, [&"mark.black_eye", &"mark.nosebleed"], [&"mark.scar", &"mark.lump_head"]], [told[3].start + 0.2, [], [&"mark.scar", &"mark.lump_head"]], [told[0].start + 0.2, [&"mark.black_eye"], [&"mark.scar"]]]:
		stage.seek(case[0])
		for index: int in 2:
			var actor := stage._find_actor(["Lan", "Hùng"][index])
			var seen: Array = [] if actor == null else (actor.puppet as SidePuppet).figure.face.marks.map(func(mark: SideMark) -> StringName: return mark.id)
			_check(actor != null and seen == case[index + 1], "at %.1f s %s has %s" % [case[0], ["Lan", "Hùng"][index], seen])
	_test_growths(stage)
	stage.queue_free()
	for wrong: String in ["Hiệu ứng: bầm mắt", "Hiệu ứng: bầm mắt ở Hổ", "Hổ bị bầm mắt", "Lan bị xanh lè"]:
		_check(not ScreenplayParser.parse(BEASTS + CAST + wrong).is_valid(), "\"%s\" is a problem" % wrong)


# One that somebody came with or was given drops to the ground, and leaves
# sore skin on the same side, also in later scenes.
func _test_growths(stage: StageView) -> void:
	var play := ScreenplayParser.parse("Nhân vật Duệ: nam, sẹo, bướu thái dương trái\nCảnh: rừng trúc\nDuệ đứng sẵn\nDuệ có bướu sau tai\nChờ: 1\nDuệ bị rụng bướu\nChờ: 3\nDuệ hết vết thương\nCảnh: làng quê\nDuệ đứng sẵn\nChờ: 2\n")
	_check(play.is_valid(), "growths read: %s" % ", ".join(play.problems))
	stage.open(play)
	var shed: ScreenplayCue = play.cues.filter(func(cue: ScreenplayCue) -> bool: return cue.id == SideMark.SHED)[0]
	for case: Array in [[shed.start - 0.2, [&"mark.scar", &"mark.growth_temple_left", &"mark.growth_ear"], 0], [shed.start + 2.5, [&"mark.scar", &"mark.bare_temple_left", &"mark.bare_ear"], 2], [stage.timeline.story_end - 1.0, [&"mark.scar", &"mark.bare_temple_left"], 0]]:
		stage.seek(case[0])
		var figure := (stage._find_actor("Duệ").puppet as SidePuppet).figure
		var seen := figure.face.marks.map(func(mark: SideMark) -> StringName: return mark.id)
		_check(seen == case[1] and figure.look.marks.is_empty(), "at %.1f s he has %s" % [case[0], seen])
		var falling := stage._fx._shots.filter(func(shot: FxShot) -> bool: return shot.effect.id == &"fx.falling_growth")
		_check(falling.size() == case[2] and falling.all(func(shot: FxShot) -> bool: return shot.ground > 50.0), "%d growths have dropped from the head" % falling.size())
	_check(SideMark.find(&"mark.growth_temple_left").get_lump_at(true).z > 0.0 and SideMark.find(&"mark.growth_temple_left").get_lump_at(false).z < 0.0, "his left stays his left when he turns round")


func _test_faces() -> void:
	for wrong: String in ["Lan tỏ vẻ", "Lan tỏ vẻ xanh lè", "Lan ngồi (xanh lè)", "Hổ tỏ vẻ buồn"]:
		_check(not ScreenplayParser.parse(BEASTS + CAST + wrong).is_valid(), "\"%s\" is a problem" % wrong)
	var play := ScreenplayParser.parse(CAST + "Hiệu ứng cảm xúc: tắt\nLan đứng sẵn\nHùng đứng sẵn\nLan tỏ vẻ nghi ngờ\nChờ: 1\nLan chém Hùng (căm hận)\nChờ: 1\nLan tỏ vẻ lo lắng\nLan chém Hùng\nChờ: 6\n")
	_check(play.is_valid(), "faces read: %s" % ", ".join(play.problems))
	var stage := StageView.new()
	stage.size = Vector2(360, 640)
	root.add_child(stage)
	stage.set_process(false)
	stage.open(play)
	stage.play()
	stage.advance(STEP_SEC)
	var figure := (stage._find_actor("Lan").puppet as SidePuppet).figure
	var face := figure.face
	var seen: Array[StringName] = []
	var has_flowed := false
	for _step: int in 700:
		stage.advance(STEP_SEC)
		figure.record()
		has_flowed = has_flowed or face.is_flowing()
		if seen.is_empty() or seen[-1] != face.mood_id:
			seen.append(face.mood_id)
	_check(has_flowed and not face.is_flowing(), "a face takes time to change, and comes to rest")
	var expected: Array[StringName] = [&"mood.neutral", &"mood.doubt", &"mood.hate", &"mood.worry", &"mood.angry", &"mood.worry"]
	_check(seen == expected, "a blow gives the face back: %s" % [seen])
	stage.queue_free()


func _test_turns() -> void:
	const LEFT := &"act.turn_left"
	const RIGHT := &"act.turn_right"
	const KEPT: String = "Lan đứng sẵn chỗ -40\nHùng đứng sẵn chỗ 40\n"
	# What happens, and how Lan is turned at the end.
	var cases: Array[Array] = [
		[KEPT + "Lan quay sang trái", LEFT], [KEPT + "Lan xoay trái\nLan quay sang phải", RIGHT],
		[KEPT + "Lan quay sang trái\nHùng: Quay lại đây nghe ta nói.", LEFT], [KEPT + "Lan quay sang trái\nLan cười\nHùng: Này!", LEFT],
		[KEPT + "Lan đi tới chỗ -10\n+ Lan quay sang trái", LEFT], [KEPT + "Lan quay sang trái\nLan đi tới chỗ -10", RIGHT],
		[KEPT + "Lan quay sang trái\nLan nhìn Hùng", RIGHT], [KEPT + "Lan quay ra trước\nLan quay sang trái", LEFT],
		[KEPT + "Lan quay sang trái\nLan quay lưng", &"act.turn_back"], [KEPT + "Lan quay sang trái\nLan quay lưng\nLan quay lại", LEFT],
		[KEPT + "Lan ngồi\nLan quay sang trái", LEFT],
	]
	for case: Array in cases:
		var play := ScreenplayParser.parse(CAST + case[0] + "\nChờ: 2")
		_check(play.is_valid(), "turns read: %s" % ", ".join(play.problems))
		var stage := StageView.new()
		stage.size = Vector2(360, 640)
		root.add_child(stage)
		stage.set_process(false)
		stage.open(play)
		stage.play()
		while stage.time < stage.timeline.total_seconds - 1.0:
			stage.advance(STEP_SEC)
		_check(stage.get_actor_turn("Lan") == case[1], "%s: %s" % [case[0], stage.get_actor_turn("Lan")])
		if String(case[0]).contains("ngồi"):
			_check((stage._find_actor("Lan").puppet as SidePuppet)._posture != SideMotion.Posture.STANDING, "she keeps her seat")
		stage.free()


# Every word a writer can use must have something behind it.
func _test_vocabulary() -> void:
	var words := ScreenplayVocabulary.load_default()
	for action_id: StringName in words.actions.values():
		_check(StageActions.ACTIONS.has(action_id), "action %s is known to the stage" % action_id)
	for effect_id: StringName in words.effects.values():
		_check(StageFx.has_effect(effect_id) or StageDisasters.has(effect_id) or effect_id in [&"fx.flash", &"fx.shake", &"fx.fade_out", &"fx.fade_in", &"fx.blood_moon", &"fx.eyes_normal"], "effect %s has a painter" % effect_id)
	for phrase: String in words.marks:
		_check(words.marks[phrase] in ScreenplayVocabulary.MARK_CHANGES or SideMark.find(words.marks[phrase]) != null, "mark %s is drawn" % words.marks[phrase])
		_check(not words.effects.has(phrase), "\"%s\" is either a mark or an effect" % phrase)
	_check(StageDisasters.table.keys().all(func(id: StringName) -> bool: return words.effects.values().has(id)), "every disaster has a word")
	for place_id: StringName in words.places.values():
		_check(StagePlaces.has(place_id), "place %s has painters" % place_id)
	for time_id: StringName in words.times.values():
		_check(StageLight.TIMES.has(time_id), "time %s has colours" % time_id)
	for weather_id: StringName in words.weathers.values():
		_check(weather_id == &"weather.clear" or (StageEffects.has(weather_id) and StageEffects.find(weather_id).over.is_valid()), "weather %s has a painter" % weather_id)
	for race_id: StringName in words.races.values():
		_check(race_id == &"race.human" or SideCasting.RACE_COLORS.has(race_id), "race %s has colours" % race_id)
	for mood_id: StringName in words.moods.values():
		_check(SideMoodFaces.has_face(mood_id), "mood %s has a face" % mood_id)
	var bank := load(AudioService.BANK_PATH) as SoundBank
	for sound_id: StringName in words.sounds.values() + words.musics.values() + words.ambiences.values() + StageAudio.EFFECT_SOUNDS.values() + StageAudio.ACTION_SOUNDS.values():
		_check(sound_id == &"" or bank.get_sound(sound_id) != null, "sound %s is in the bank" % sound_id)
	for cue_id: StringName in [&"act.vanish", &"fx.dissolve", &"fx.ashes"]:
		_check(not StageAudio.ACTION_SOUNDS.has(cue_id) and not StageAudio.EFFECT_SOUNDS.has(cue_id), "%s is silent" % cue_id)


# A place with a script of its own fills every layer and shows from the road.
func _test_own_places() -> void:
	var words := ScreenplayVocabulary.load_default()
	var light := StageLight.new(&"time.day")
	for place_id: StringName in StagePlaces.OWN:
		_check(words.places.values().has(place_id), "place %s has a word" % place_id)
		_check(StageGrounds.ROWS.has(place_id), "place %s has a ground" % place_id)
		for depth: int in 4:
			var brush := StageBrush.new(light)
			StagePlaces.paint(place_id, depth, brush)
			_check(brush.make_mesh().get_surface_count() > 0, "place %s has something at depth %d" % [place_id, depth])
		var roadside := StageBrush.new(light)
		for turn: int in 4:
			StagePlaces.find(place_id).paint_roadside(roadside, 30.0, 1.0 if turn % 2 == 0 else -1.0, turn)
		_check(roadside.make_mesh().get_surface_count() > 0, "place %s has something beside its road" % place_id)


func _test_samples() -> void:
	var names := ScreenplayShelf.list_files()
	_check(names.size() > 0, "samples are shipped")
	for file_name: String in names:
		var play := ScreenplayParser.parse(ScreenplayShelf.read(file_name))
		_check(play.is_valid(), "%s is valid: %s" % [file_name, ", ".join(play.problems)])
	_check(ScreenplayParser.parse(ScreenplayShelf.TEMPLATE).is_valid(), "the template is valid")


func _test_shelf() -> void:
	var usual := ScreenplayShelf.user_dir
	ScreenplayShelf.user_dir = TEST_DIR
	var file_name := ScreenplayShelf.make_new_name()
	_check(ScreenplayShelf.save(file_name, "Tên: Đã lưu"), "a script is saved")
	_check(ScreenplayShelf.read(file_name) == "Tên: Đã lưu" and ScreenplayShelf.list_files().has(file_name), "and found again")
	_check(ScreenplayShelf.make_new_name() != file_name, "the next new script has another name")
	DirAccess.remove_absolute(TEST_DIR.path_join(file_name))
	DirAccess.remove_absolute(TEST_DIR)
	ScreenplayShelf.user_dir = usual


# In every shape of the frame the speaker's name is right above the words.
func _test_name_place() -> void:
	for shape: Vector2 in [Vector2(1280, 720), Vector2(720, 1280), Vector2(720, 720)]:
		var captions := StageCaptions.new()
		root.add_child(captions)
		captions.size = shape
		captions.show_line("Đứng lại!", "Lan", Color.WHITE, 1.0)
		var gap := captions._text.position.y - captions._name.position.y - captions._name.size.y
		var type_size := captions._text.get_theme_font_size(&"font_size")
		_check(absf(gap) < type_size * 0.3 and captions._text.vertical_alignment == VERTICAL_ALIGNMENT_TOP, "the name is close to the words at %s: %.1f" % [shape, gap])
		captions.free()


# Plays every action and effect once, stepping by hand.
func _test_performance() -> void:
	var pieces := StageCaptions.split_pieces("Có những cánh cổng mở ra không phải vì phản bội, mà vì không còn cách nào khác.")
	_check(pieces == PackedStringArray(["Có những cánh cổng mở ra", "không phải vì phản bội,", "mà vì không còn cách nào khác."]), "captions break where a reader would: %s" % [pieces])
	_test_name_place()
	var lines := BEASTS + CAST
	var words := ScreenplayVocabulary.load_default()
	var seen: Dictionary[StringName, bool] = {}
	for phrase: String in words.actions:
		var action_id := words.actions[phrase]
		if seen.has(action_id):
			continue
		seen[action_id] = true
		var doer := "Lan"
		if ScreenplayBeasts.ANIMAL_ONLY.has(action_id):
			doer = {&"act.fly": "Vịt", &"act.flap": "Vịt", &"act.rear": "Ngựa", &"act.graze": "Ngựa"}.get(action_id, "Hổ")
		if action_id == &"act.skill":
			phrase = "tung mưa lửa vào"
		if action_id == &"act.face":
			phrase += " nghi ngờ"
		lines += "%s %s%s\n" % [doer, phrase, " Hùng" if StageActions.get_move(action_id) == StageActions.Move.STRIKE or action_id == &"act.skill" else ""]
	var effects := words.get_effects()
	for phrase: String in effects:
		if not seen.has(effects[phrase]):
			seen[effects[phrase]] = true
			lines += "+ Hiệu ứng: %s ở Hùng\n" % phrase
			if not ScreenplayParser.needs_actor(effects[phrase]):
				lines += "+ Hiệu ứng: %s\n" % phrase
	var play := ScreenplayParser.parse(lines + "Hùng: Xong rồi đó.\n")
	_check(play.is_valid(), "the long script reads: %s" % ", ".join(play.problems))
	var stage := StageView.new()
	stage.size = Vector2(360, 640)
	root.add_child(stage)
	stage.set_process(false)
	stage.open(play)
	var ends := [0]
	stage.finished.connect(func() -> void: ends[0] += 1)
	stage.play()
	var widest_mouth := 0
	while stage.is_playing and stage.time < stage.timeline.total_seconds + 5.0:
		stage.advance(STEP_SEC)
		for actor: StageActor in stage._get_troupe():
			widest_mouth = maxi(widest_mouth, _get_mouth(actor.puppet))
		if int(stage.time / STEP_SEC) % 20 == 0:
			await process_frame
	_check(ends[0] == 1, "the stage finishes once")
	stage.open(ScreenplayParser.parse(CAST + "Lan: Một.\nHùng: Hai.\nMáy quay: trung cảnh Lan\nChờ: 1\n"))
	stage.play()
	while stage.is_playing:
		stage.advance(STEP_SEC)
	_check(stage._shots._cast.map(func(actor: StageActor) -> String: return actor.actor.name) == ["Lan"], "a medium shot frames the one it names")
	_check(widest_mouth > 0, "a mouth moves without a voice")
	stage.rewind()
	_check(stage.time == 0.0 and not stage.is_playing, "and rewinds")
	stage.queue_free()
	await process_frame


# Opens the studio on a shelf of its own, plays, breaks the script and mends it.
func _test_studio() -> void:
	var usual := ScreenplayShelf.user_dir
	ScreenplayShelf.user_dir = TEST_DIR
	# Baked voices only: a test must not call the service.
	(root.get_node(^"Voice") as VoiceService).enabled = false
	var studio := StudioScreen.new()
	root.add_child(studio)
	await create_timer(0.5).timeout
	_check(studio.screenplay != null and studio.stage.timeline != null, "the studio opens the first sample")
	studio.toggle_play()
	_check(studio.stage.is_playing, "and plays it")
	var builder := studio.edit()
	_check(not studio.stage.is_playing, "editing pauses")
	builder.draft.replace_text("Cảnh: hỏa tinh")
	builder.close()
	studio.toggle_play()
	_check(not studio.screenplay.is_valid() and not studio.stage.is_playing, "a broken script does not play")
	_check(studio._status.text.contains("Dòng 1"), "its problem is shown")
	builder = studio.edit()
	builder.draft.replace_text(ScreenplayShelf.TEMPLATE)
	_check(ScreenplayShelf.read(studio.file_name) == ScreenplayShelf.TEMPLATE, "a change is saved before the page is closed")
	builder._watch(builder.draft.scenes[0].heading + 1)
	await create_timer(0.3).timeout
	_check(studio.stage.is_playing, "a mended one does, from the scene asked for")
	_check(ScreenplayShelf.read(studio.file_name) == ScreenplayShelf.TEMPLATE, "the edit is saved on the device")
	DirAccess.remove_absolute(TEST_DIR.path_join(studio.file_name))
	DirAccess.remove_absolute(TEST_DIR)
	ScreenplayShelf.user_dir = usual
	studio.queue_free()
	await process_frame


static func _get_mouth(puppet: StagePuppet) -> int:
	return (puppet as SidePuppet).figure.face.mouth if puppet is SidePuppet else 0
