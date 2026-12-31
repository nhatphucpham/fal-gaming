extends SceneTree

# Headless test of filming by hand: the words of a camera line, long walks
# that go on from shot to shot, and the camera round the stage: every shot
# from every angle with every move keeps whom it is about in the frame.

const CAST: String = """Nhân vật Lan: nữ, kiếm
Nhân vật Hùng: nam, thương
Nhân vật Bé: bé gái
Nhân vật Hổ: con hổ
"""
const STEP_SEC: float = 0.05

var _failures: int = 0
var _words := ScreenplayVocabulary.load_default()


func _initialize() -> void:
	await process_frame
	_test_tables()
	_test_words()
	_test_travel()
	_test_shots()
	_test_leaving()
	_test_lying()
	_test_views()
	_test_above()
	_test_hands()
	_test_form()
	print("camera_test: %s" % ("OK" if _failures == 0 else "%d failures" % _failures))
	quit(1 if _failures > 0 else 0)


func _check(condition: bool, what: String) -> void:
	if not condition:
		_failures += 1
		printerr("FAIL: %s" % what)


func _parse(text: String) -> Screenplay:
	var play := ScreenplayParser.parse(CAST + text)
	_check(play.is_valid(), "\"%s\" reads: %s" % [text, play.problems])
	return play


func _plan(text: String) -> StageTimeline:
	return StageTimeline.new(_parse(text), func(_cue: ScreenplayCue) -> float: return 0.0)


# A stage that has played `text` for `seconds`.
func _play(text: String, seconds: float, size := Vector2(360, 640)) -> StageView:
	var stage := StageView.new()
	stage.size = size
	root.add_child(stage)
	stage.set_process(false)
	stage.open(_parse(text))
	stage.play()
	while stage.time < seconds:
		stage.advance(STEP_SEC)
	return stage


# What the words name is what the stage can do.
func _test_tables() -> void:
	for table: Array in [[_words.angles, StageLens.ANGLES], [_words.camera_moves, StageCameraMove.MOVES]]:
		for id: StringName in table[0].values():
			_check(table[1].has(id), "the stage knows %s" % id)
		for id: StringName in table[1]:
			_check(table[0].values().has(id), "there is a word for %s" % id)


func _test_words() -> void:
	var cue := _parse("Máy quay: cận mắt Lan, từ trước mặt, đẩy vào trong 3 giây, cắt thẳng, phóng 1.3, lệch 10 -5").cues[0]
	_check(cue.id == &"shot.eyes" and cue.target == "Lan" and cue.angle_id == &"angle.front" and cue.move_id == &"move.push", "everything a camera line says")
	_check(cue.asked_seconds == 3.0 and cue.is_cut and is_equal_approx(cue.zoom, 1.3) and cue.shift.is_equal_approx(Vector2(10, -5)), "and its numbers")
	var same := _parse("Máy quay: phóng 1,3 cắt thẳng đẩy vào từ trước mặt lệch 10 -5 cận mắt Lan trong 3 giây").cues[0]
	for field: String in ["id", "target", "angle_id", "move_id", "is_cut", "zoom", "shift", "asked_seconds"]:
		_check(same.get(field) == cue.get(field), "%s is the same in any order" % field)
	# What was asked for in these words, as people say them.
	for said: Array in [
		["từ bầu trời chiếu xuống", &"shot.keep", &"angle.top", &""], ["hướng lên bầu trời", &"shot.keep", &"", &"move.up"], ["sau lưng Lan", &"shot.keep", &"angle.behind", &""],
		["đẩy vào", &"shot.push", &"", &""], ["đẩy vào Lan từ sau lưng", &"shot.keep", &"angle.behind", &"move.push"], ["đẩy vào, cận mặt Lan", &"shot.face", &"", &"move.push"],
		["cận Lan", &"shot.close", &"", &""], ["lia sang Hùng", &"shot.pan", &"", &""], ["toàn cảnh, lia sang phải", &"shot.wide", &"", &"move.right"], ["tự động", &"shot.auto", &"", &""],
	]:
		var read := _parse("Máy quay: %s" % said[0]).cues[0]
		_check([read.id, read.angle_id, read.move_id] == said.slice(1), "\"%s\" is %s" % [said[0], [read.id, read.angle_id, read.move_id]])
	for wrong: String in ["", "Lan", "cận Lan, từ trong nhà", "cận mặt Hổ, từ trước mặt", "tự động, đẩy vào", "đẩy vào, kéo ra", "cận Lan, phóng"]:
		_check(not ScreenplayParser.parse(CAST + "Máy quay: " + wrong).is_valid(), "\"%s\" is a mistake" % wrong)


func _test_travel() -> void:
	var text := "Cảnh: đường đất\nLan đi dọc đường trong 3 giây\nMáy quay: trung cảnh Lan, từ sau lưng\nLan đi dọc đường trong 3 giây\nLan đi tới bên trái\nHùng vào từ phải"
	var plan := _plan(text)
	var walks := plan.cues.filter(func(cue: ScreenplayCue) -> bool: return cue.id == &"act.travel")
	_check(walks[0].goes_on and walks[1].came_on and not walks[1].goes_on, "the same walk goes on in the next shot")
	_check(is_equal_approx(walks[1].start, walks[0].get_end()) and walks[1].from_x == walks[0].to_x, "without a stop or a gap")
	var last := plan.cues[-1]
	_check(is_equal_approx(plan.cues[-2].to_x, walks[1].origin_x + StageTimeline.SPOTS[&"spot.left"]) and last.from_x > last.to_x and last.to_x > plan.cues[-2].to_x, "left and right are where the walk has led")
	_check(is_zero_approx(plan.get_origin(walks[0].start)) and is_equal_approx(plan.get_origin(plan.total_seconds), walks[1].origin_x), "the stage comes along")
	_check(_plan("Lan đi dọc đường sang trái").cues[0].to_x < _plan("Lan đi dọc đường").cues[0].from_x, "to the left when asked")
	var pair := _plan("Lan đứng sẵn\nHùng đứng sẵn\nLan đi dọc đường\n+ Hùng đi dọc đường\nLan cười")
	_check(is_equal_approx(pair.cues[2].to_x - pair.cues[2].from_x, pair.cues[3].to_x - pair.cues[3].from_x) and is_equal_approx(pair.cues[-1].origin_x, pair.cues[2].to_x - pair.cues[2].from_x), "two together take the stage along once")
	_check(_plan("Lan đi dọc đường\n+ Lan tỏ vẻ buồn\nLan đi dọc đường").cues[2].came_on, "a face may change on the way")
	_check(_plan("Lan đi dọc đường\nLan cười\nLan đi dọc đường").cues[0].goes_on == false, "whoever stops to laugh stops")
	var stage := _play(text, 2.5)
	var was := stage.get_actor_x("Lan")
	var most := 0.0
	var least := INF
	while stage.time < walks[1].start + 1.5:
		stage.advance(STEP_SEC)
		var way := stage.get_actor_x("Lan") - was
		was = stage.get_actor_x("Lan")
		most = maxf(most, way)
		least = minf(least, way)
	_check(least > 0.0 and most < least * 1.1, "an even pace over the cut: %.2f to %.2f" % [least, most])
	stage.free()


func _test_shots() -> void:
	var people := "Lan đứng sẵn bên trái\n+ Hùng đứng sẵn bên phải\n+ Bé đứng sẵn giữa\n"
	for angle: String in ScreenplayVocabulary.first_phrases(_words.angles):
		for move: String in ScreenplayVocabulary.first_phrases(_words.camera_moves):
			var stage := _play(people + "Máy quay: trung cảnh Lan, từ %s, %s trong 1 giây\nChờ: 2" % [angle, move], 0.3)
			_check_sight(stage, "Lan", _words.camera_moves[move] == &"move.up", "%s, %s" % [angle, move])
			stage.free()
	for size: Vector2 in [Vector2(360, 640), Vector2(640, 360), Vector2(480, 480)]:
		for shot: String in ["toàn cảnh", "trung cảnh", "cận cảnh", "cận mặt", "cận mắt"]:
			for name: String in ["Lan", "Bé", "Hổ"]:
				var stage := _play(people.replace("Bé", "Hổ") + "Bé đứng sẵn sát trái\nMáy quay: %s %s\nChờ: 2" % [shot, name], 1.5, size)
				_check_sight(stage, name, false, "%s of %s in %s" % [shot, name, size])
				stage.free()


# Whoever leaves looks where they go until they are gone, and that is out of the picture.
func _test_leaving() -> void:
	const COMPANY: String = "Hùng đứng sẵn chỗ -40\n"
	var ways: Array[String] = [
		"Lan đứng sẵn chỗ 30\nLan đi ra bên phải", "Lan đứng sẵn chỗ 100\nLan chạy ra bên phải", "Lan chạy vào bên trái chỗ 100\nLan chạy ra bên phải",
		"Lan đứng sẵn chỗ 30\nMáy quay: toàn cảnh, phóng 0.8\nLan đi ra bên phải", "Lan đứng sẵn chỗ 30\nMáy quay: trung cảnh Lan, đi theo\nLan đi ra bên phải",
		"Lan đứng sẵn chỗ 30\nLan đi ra bên phải\n+ Hùng: Đi đường cẩn thận nhé, trời sắp mưa rồi đấy.",
	]
	for size: Vector2 in [Vector2(360, 640), Vector2(640, 360)]:
		for company: String in [COMPANY, ""]:
			for way: String in ways:
				if company != "" or not way.contains("Hùng:"):
					_check_leaving(company + way, size, true)
			_check_leaving(company + "Lan đứng sẵn chỗ 30\nLan đi tới chỗ 108\n+1.6 Lan biến mất", size, false)


func _check_leaving(text: String, size: Vector2, is_out: bool) -> void:
	var stage := _play(text + "\nChờ: 2", 0.0, size)
	var leaving: ScreenplayCue = stage.timeline.cues.filter(func(cue: ScreenplayCue) -> bool: return cue.kind == ScreenplayCue.ACT and StageActions.is_leaving(cue.id))[0]
	var what := "%s in %s" % [text.replace("\n", "; "), size]
	var was_back := false
	var last_x := 0.0
	while stage.time < leaving.get_end() + STEP_SEC * 2.0:
		stage.advance(STEP_SEC)
		var lan := stage._find_actor("Lan")
		if lan != null:
			was_back = was_back or (lan.facing < 0.0 and stage.time > leaving.start - 0.5)
			last_x = (stage._camera.get_transform() * lan.get_seen_chest()).x / size.x
	_check(stage._find_actor("Lan") == null, "%s: she is gone" % what)
	_check(not was_back, "%s: she does not turn back" % what)
	_check(not is_out or last_x > 1.0, "%s: gone at %.2f of the picture" % [what, last_x])
	stage.free()


# Whoever lies has the head a body's length away from where they stood.
func _test_lying() -> void:
	const LAID_SEC: float = 10.0
	for way: String in ["chết", "xỉu", "nằm ngửa"]:
		for shot: String in ["", "Máy quay: cận cảnh Hùng\n", "Máy quay: cận mặt Hùng\n"]:
			var stage := _play("Lan đứng sẵn bên trái\n+ Hùng đứng sẵn bên phải\nHùng %s\nChờ: 1\n%sChờ: 6" % [way, shot], LAID_SEC, Vector2(640, 360))
			var eyes := stage.get_eyes_point("Hùng")
			_check(Rect2(Vector2.ZERO, stage.size).grow(-10.0).has_point(eyes), "Hùng %s, %s: the eyes are at %s" % [way, shot, eyes])
			stage.free()


# The eyes are in the frame once the move is over, unless it left for the sky.
func _check_sight(stage: StageView, actor_name: String, is_gone: bool, what: String) -> void:
	while stage.time < 1.6:
		stage.advance(STEP_SEC)
	var eyes := stage.get_eyes_point(actor_name)
	_check(eyes.is_finite() and Rect2(Vector2.ZERO, stage.size).has_point(eyes) != is_gone, "%s: the eyes are at %s" % [what, eyes])


func _test_views() -> void:
	var people := "Lan đứng sẵn bên trái\n+ Hùng đứng sẵn bên phải\n"
	var stage := _play(people + "Máy quay: trung cảnh Lan, từ sau lưng\nChờ: 1\nLan chém Hùng\nChờ: 1", 0.5)
	_check(stage.is_seen_along() and stage.find_actor_at(stage.get_eyes_point("Lan")) == "", "from behind nobody can be dragged along the ground")
	while stage.time < 1.5:
		stage.advance(STEP_SEC)
	_check(not stage.is_seen_along(), "a blow is seen from the side")
	stage.free()
	stage = _play("Cảnh: làng quê\n" + people + "Máy quay: cận mắt Lan\nChờ: 1\nCảnh: rừng trúc\nLan đứng sẵn\nChờ: 1", 0.9)
	_check(stage.is_seen_along(), "eyes are seen from before")
	while stage.time < 3.2:
		stage.advance(STEP_SEC)
	_check(not stage.is_seen_along(), "a new scene begins from the side")
	stage.free()
	stage = _play("Lan đứng sẵn\nMáy quay: cận mặt Lan, từ góc chếch\nChờ: 1\nMáy quay: cận mắt Lan, cắt thẳng\nChờ: 1", 1.05)
	_check(absf(stage.get_eyes_point("Lan").x - 180.0) < 6.0, "a cut goes straight to where the eyes are now: %s" % stage.get_eyes_point("Lan"))
	stage.free()
	stage = _play("Hổ đứng sẵn\nMáy quay: cận mắt Hổ\nChờ: 1", 0.5)
	_check(not stage.is_seen_along(), "an animal's eyes are seen from the side")
	stage.free()


# From above everyone is drawn anew, at their own proportions, and comes back
# to the side view's drawing.
func _test_above() -> void:
	var text := "Lan đứng sẵn bên trái\n+ Hùng đứng sẵn bên phải\n+ Hổ đứng sẵn giữa\nMáy quay: toàn cảnh, từ %s\nChờ: 1\nMáy quay: toàn cảnh, từ bên cạnh\nChờ: 1"
	for angle: StringName in [&"angle.high", &"angle.top"]:
		var stage := _play(text % _words.angles.find_key(angle), 0.8)
		var actors := stage.find_children("*", "StageActor", true, false)
		_check(actors.size() == 3, "three on the stage")
		for actor: StageActor in actors:
			_check(is_equal_approx(actor.puppet.pitch, StageLens.ANGLES[angle].pitch), "%s has the drawing from above" % actor.name)
			_check(is_equal_approx(absf(actor.puppet.scale.x), absf(actor.puppet.scale.y)), "and it is not squashed: %s" % actor.puppet.scale)
		_check(Rect2(Vector2.ZERO, stage.size).encloses(stage.get_actor_rect("Lan")), "it is where its frame is")
		while stage.time < 1.8:
			stage.advance(STEP_SEC)
		for actor: StageActor in actors:
			_check(actor.puppet.pitch == 0.0, "from the side it is the usual one")
		stage.free()
	# The drawing itself: shorter than from the side, and as wide.
	for pitch: float in [40.0, 58.0]:
		var view := AboveView.new(pitch)
		var tall := view.project(Vector3.ZERO).y - view.project(Vector3(0.0, 50.0, 0.0)).y
		_check(tall < 50.0 and tall > 50.0 * cos(deg_to_rad(pitch)) * 0.9, "a height is seen shorter: %.1f" % tall)
		_check(view.project(Vector3(0.0, 0.0, 20.0)).y > view.project(Vector3.ZERO).y + 8.0, "what is nearer is seen lower")


# After a long walk a hand puts people where the picture shows them.
func _test_hands() -> void:
	var draft := ScreenplayDraft.new(CAST + "Cảnh: đường đất\nLan đi dọc đường trong 3 giây\nLan cười\nHùng vào từ phải\nChờ: 1")
	var plan := StageTimeline.new(draft.play, func(_cue: ScreenplayCue) -> float: return 0.0)
	var end := plan.total_seconds
	StageBlocking.put(draft, plan, "Hùng", plan.get_origin(end) + 60.0, end)
	_check(draft.get_text().contains("Hùng vào từ phải tới chỗ 60"), "the place is from the middle of the picture: %s" % draft.get_text())
	StageBlocking.put(draft, StageTimeline.new(draft.play, func(_cue: ScreenplayCue) -> float: return 0.0), "Lan", plan.get_origin(end) - 50.0, end)
	_check(draft.play.is_valid() and draft.get_text().contains("chỗ -50"), "also of who walked there: %s" % draft.get_text())


func _test_form() -> void:
	var play := _parse("Máy quay: cận mặt Lan, từ góc chếch, kéo ra, cắt thẳng, phóng 1.25, lệch 7 0")
	var form := StepForm.new(play.cues[0], "", play.cast, "Cảnh: làng quê")
	root.add_child(form)
	_check(form.stage.timeline != null, "the form shows the shot")
	form.cue.id = &"shot.auto"
	form.refresh()
	_check(form.stage.timeline != null and form.cue.move_id == &"", "a shot the engine picks has nothing to set")
	form.free()
