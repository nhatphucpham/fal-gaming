extends SceneTree

# Headless test of the prop store: every prop has a word and a drawing, and prop cues put, hand over and take away the
# right one, on any way of seeing the stage, until the scene changes.

const CAST: String = "Nhân vật Lan: nữ, tay không\nNhân vật Hùng: nam, kiếm\nNhân vật Hổ: con hổ\n"
const STEP_SEC: float = 0.05

var _failures: int = 0
var _words := ScreenplayVocabulary.load_default()


func _initialize() -> void:
	await process_frame
	_test_store()
	_test_problems()
	_test_hands()
	_test_using()
	_test_holds()
	_test_places()
	_test_scenes()
	_test_views()
	print("prop_test: %s" % ("OK" if _failures == 0 else "%d failures" % _failures))
	quit(1 if _failures > 0 else 0)


func _check(condition: bool, what: String) -> void:
	if not condition:
		_failures += 1
		printerr("FAIL: %s" % what)


func _play(text: String, seconds: float) -> StageView:
	var play := ScreenplayParser.parse(CAST + text)
	_check(play.is_valid(), "\"%s\" reads: %s" % [text, play.problems])
	var stage := StageView.new()
	stage.size = Vector2(640, 360)
	root.add_child(stage)
	stage.set_process(false)
	stage.open(play)
	stage.play()
	while stage.time < seconds:
		stage.advance(STEP_SEC)
	return stage


func _get_pieces(stage: StageView, id: StringName) -> Array[PropPiece]:
	var found: Array[PropPiece] = []
	for piece: PropPiece in stage.props.get_pieces():
		if piece.id == id:
			found.append(piece)
	return found


func _test_store() -> void:
	for phrase: String in _words.props:
		_check(PropCatalog.has(_words.props[phrase]), "the prop \"%s\" is in the store" % phrase)
	for id: StringName in PropCatalog.list_ids():
		_check(_words.props.values().has(id), "%s has a word" % id)
		var brush := SideBrush.new()
		PropCatalog.paint(id, brush, PropLook.new())
		_check(brush.canvas.get_triangle_count() > 0, "%s is drawn" % id)


func _test_problems() -> void:
	for line: String in ["Đạo cụ: máy bay", "Đạo cụ: cây đàn ở Hổ", "Đạo cụ: ban thờ ở Lan", "Đạo cụ: cây đàn ở Mai", "Đạo cụ: đưa ra cuộn giấy", "Máy quay: cận đạo cụ"]:
		var play := ScreenplayParser.parse(CAST + "Cảnh: làng quê\n" + line)
		_check(play.problems.size() == 1, "\"%s\" is a problem: %s" % [line, play.problems])


func _test_hands() -> void:
	var stage := _play("Cảnh: làng quê\nLan đứng sẵn chỗ -30\nHùng đứng sẵn chỗ 30\nĐạo cụ: cây đàn chỗ 0\nChờ: 1\nĐạo cụ: cây đàn ở Lan\nChờ: 1\nĐạo cụ: cây đàn ở Hùng\nChờ: 1\nĐạo cụ: xâu tiền ở Hùng\nChờ: 1\nĐạo cụ: cất xâu tiền\nChờ: 5", 0.5)
	var lute := _get_pieces(stage, &"prop.lute")
	_check(lute.size() == 1 and lute[0].holder == null and lute[0].x == 0.0, "it stands where it was put")
	while stage.time < 1.85:
		stage.advance(STEP_SEC)
	_check(lute[0].is_gliding() and lute[0].carried.is_coming, "on its way it is not yet in her hands")
	for step: Array in [[2.4, "Lan"], [3.4, "Hùng"]]:
		while stage.time < step[0]:
			stage.advance(STEP_SEC)
		lute = _get_pieces(stage, &"prop.lute")
		_check(lute.size() == 1 and lute[0].holder != null and lute[0].holder.actor.name == step[1] and not lute[0].carried.is_coming, "%s has it, and there is still one" % step[1])
	while stage.time < 4.4:
		stage.advance(STEP_SEC)
	_check(_get_pieces(stage, &"prop.lute").is_empty() and _get_pieces(stage, &"prop.coins").size() == 1, "one thing in the hands at a time")
	while stage.time < 5.4:
		stage.advance(STEP_SEC)
	_check(stage.props.get_pieces().is_empty(), "put away")
	stage.free()


func _test_using() -> void:
	var stage := _play("Cảnh: làng quê\nLan đứng sẵn chỗ -30\nHùng đứng sẵn chỗ 30\nĐạo cụ: cuộn giấy ở Lan\nChờ: 1\nĐạo cụ: đưa ra cuộn giấy ở Lan\nChờ: 1\nĐạo cụ: thu về cuộn giấy ở Lan\nChờ: 1\nĐạo cụ: gảy cây đàn ở Hùng\nChờ: 5", 0.9)
	var carried := _get_pieces(stage, &"prop.scroll")[0].carried
	_check(carried.use_goal == 0.0, "carried until told otherwise")
	for step: Array in [[1.9, 1.0], [2.9, 0.0]]:
		while stage.time < step[0]:
			stage.advance(STEP_SEC)
		var pieces := _get_pieces(stage, &"prop.scroll")
		_check(pieces.size() == 1 and pieces[0].carried == carried and carried.use_goal == step[1], "the same one, used %s" % step[1])
	while stage.time < 3.9:
		stage.advance(STEP_SEC)
	var lute := _get_pieces(stage, &"prop.lute")
	_check(lute.size() == 1 and lute[0].holder.actor.name == "Hùng" and lute[0].carried.use_goal == 1.0, "who plays what they did not have gets it")
	stage.free()


# Every hand on a prop is where the prop is, whatever else its holder has.
func _test_holds() -> void:
	const NEAR_ENOUGH: float = 2.6
	# One of two hands may stop on its way: an arm is shorter than a lute.
	const ONE_OF_TWO: float = 9.5
	for person: String in ["nữ, tay không", "nam, lính, thương", "ông lão, chống gậy"]:
		var play := ScreenplayParser.parse("Nhân vật Na: %s\nCảnh: làng quê\nNa: Chào.\n" % person)
		for id: StringName in PropCatalog.list_ids():
			if not SideHold.has(id):
				continue
			for use: float in [0.0, 1.0]:
				var motion := SideMotion.new(SideCasting.make_look(play.cast["Na"]))
				motion.carried = SideCarried.new(id)
				motion.carried.use_goal = use
				for _step: int in 40:
					motion.step(1.0 / 20)
				var frame := motion.frame
				_check(frame.held != null, "%s: %s is held" % [person, id])
				_check((frame.held.hands[SideRig.NEAR] == null) == (person != "nữ, tay không"), "%s: the hand with a weapon has nothing else" % person)
				for side: int in 2:
					var hand := frame.held.hands[side]
					if hand == null or hand.weight < 1.0:
						continue
					var palm := Vector3(frame.local[SideRig.HA + side].x, frame.local[SideRig.HA + side].y, frame.aside[SideRig.HA + side])
					_check(palm.distance_to(hand.at) < (NEAR_ENOUGH if frame.held.hands[1 - side] == null else ONE_OF_TWO), "%s: hand %d is %.1f off %s, used %s" % [person, side, palm.distance_to(hand.at), id, use])


func _test_places() -> void:
	var stage := _play("Cảnh: trong đền, cắt thẳng\nĐạo cụ: ban thờ giữa\nĐạo cụ: bình lưu ly trên ban thờ chỗ -20\nĐạo cụ: thêm bình lưu ly trên ban thờ chỗ 20\nChờ: 1\nĐạo cụ: cất bình lưu ly chỗ 25\nChờ: 3", 0.5)
	var vases := _get_pieces(stage, &"prop.glass_vase")
	_check(vases.size() == 2 and vases[0].height > 20.0, "two vases up on the altar")
	while stage.time < 2.5:
		stage.advance(STEP_SEC)
	vases = _get_pieces(stage, &"prop.glass_vase")
	_check(vases.size() == 1 and vases[0].x == -20.0, "the one named is taken away")
	stage.free()


func _test_scenes() -> void:
	var stage := _play("Cảnh: làng quê, cắt thẳng\nLan đứng sẵn giữa\nĐạo cụ: cây đàn ở Lan\nChờ: 1\nCảnh: trong lều, cắt thẳng\nLan đứng sẵn giữa\nChờ: 3", 2.5)
	_check(stage.props.get_pieces().is_empty(), "a new scene has none")
	stage.free()


# Close to each prop, from every angle, nothing fails.
func _test_views() -> void:
	var names := ScreenplayVocabulary.first_phrases(_words.props)
	for phrase: String in names:
		var held := PropCatalog.get_row(_words.props[phrase]).hold_id != &""
		for angle: String in ["bên cạnh", "trên cao", "trên trời", "trước mặt"]:
			var stage := _play("Cảnh: trong lều, cắt thẳng\nLan đứng sẵn chỗ -20\nĐạo cụ: %s %s\nMáy quay: cận đạo cụ %s, từ %s, cắt thẳng\nChờ: 2" % [phrase, "ở Lan" if held else "giữa", phrase, angle], 0.8)
			if angle == "bên cạnh":
				_check(_get_pieces(stage, _words.props[phrase]).size() == 1, "%s is there" % phrase)
			stage.free()
