extends SceneTree

# Headless test of who sits where: one table and one stool each however often they sit, what lies on the table stays
# on it, and things nobody holds stand in their order, seen along the stage as well.

const CAST: String = "Nhân vật Lan: nữ, tay không\nNhân vật Hùng: nam, tay không\nCảnh: gian chính\nLan đứng sẵn chỗ -30\nHùng đứng sẵn chỗ 30\n"
const STEP_SEC: float = 0.05
const TABLE: StringName = &"prop.table"
const STOOL: StringName = &"prop.stool"

var _failures: int = 0


func _initialize() -> void:
	await process_frame
	_test_ids()
	_test_own_table()
	_test_brought()
	_test_repeated()
	_test_two()
	_test_stool()
	_test_facing()
	_test_order()
	_test_scenery()
	_test_edge()
	print("seating_test: %s" % ("OK" if _failures == 0 else "%d failures" % _failures))
	quit(1 if _failures > 0 else 0)


func _check(condition: bool, what: String) -> void:
	if not condition:
		_failures += 1
		printerr("FAIL: %s" % what)


func _play(text: String, seconds: float) -> StageView:
	var play := ScreenplayParser.parse(CAST + text + "Chờ: 30\n")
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
	return stage.props.get_pieces().filter(func(piece: PropPiece) -> bool: return piece.id == id)


func _get_actor(stage: StageView, actor_name: String) -> StageActor:
	return stage._find_actor(actor_name)


func _get_seat(stage: StageView, actor_name: String) -> SidePlace:
	return (_get_actor(stage, actor_name).puppet as SidePuppet).figure.seat


func _test_ids() -> void:
	_check(PropCatalog.has(StageSeats.TABLE) and PropCatalog.has(StageSeats.STOOL), "the table and the stool of the seats are in the store")
	_check(StageSeats.TABLE == TABLE and StageSeats.STOOL == STOOL, "the seats use the store's own table and stool")


func _test_own_table() -> void:
	var stage := _play("Đạo cụ: bàn ăn chỗ 0\nĐạo cụ: áo gấm trên bàn ăn\nLan ngồi vào bàn\n", 5.0)
	var coat := _get_pieces(stage, &"prop.brocade_coat")
	_check(_get_pieces(stage, TABLE).size() == 1 and _get_pieces(stage, STOOL).size() == 1, "sitting at the scene's table brings a stool alone")
	_check(_get_seat(stage, "Lan") != null and _get_seat(stage, "Lan").has_table, "she sits at that table")
	_check(is_zero_approx(_get_pieces(stage, TABLE)[0].x), "the table stays where it stood")
	_check(coat.size() == 1 and coat[0].is_covered and not coat[0].visible, "the coat on it is painted with the table")
	stage.free()


func _test_brought() -> void:
	for action: String in ["ngồi vào bàn", "ăn cơm"]:
		var stage := _play("Lan %s\n" % action, 4.0)
		_check(_get_pieces(stage, TABLE).size() == 1 and _get_pieces(stage, STOOL).size() == 1, "\"%s\" brings what is missing" % action)
		stage.free()


func _test_repeated() -> void:
	var stage := _play("Lan ngồi vào bàn\nLan đứng dậy\nLan ngồi vào bàn\nLan đứng dậy\nLan ăn cơm\nLan uống trà\n", 24.0)
	_check(_get_pieces(stage, TABLE).size() == 1 and _get_pieces(stage, STOOL).size() == 1, "sitting down again brings no second table or stool")
	stage.free()


func _test_two() -> void:
	var stage := _play("Đạo cụ: bàn ăn chỗ 0\nLan ngồi vào bàn\n+ Hùng ngồi vào bàn\n", 7.0)
	var lan := _get_actor(stage, "Lan")
	var hung := _get_actor(stage, "Hùng")
	_check(_get_pieces(stage, TABLE).size() == 1 and _get_pieces(stage, STOOL).size() == 2, "two share one table and have a stool each")
	_check(lan.position.x < 0.0 and hung.position.x > 0.0, "they sit on both sides of it")
	_check(lan.facing > 0.0 and hung.facing < 0.0, "they look at each other over it")
	stage.free()


func _test_stool() -> void:
	var stage := _play("Đạo cụ: ghế đẩu chỗ -26\nLan ngồi\n", 4.0)
	_check(_get_pieces(stage, STOOL).size() == 1 and _get_pieces(stage, TABLE).is_empty(), "sitting down takes the stool that is there")
	_check(_get_seat(stage, "Lan") != null and not _get_seat(stage, "Lan").has_table, "she sits on that stool")
	stage.free()


func _test_facing() -> void:
	var stage := _play("Đạo cụ: bàn ăn chỗ -20\nLan ngồi vào bàn\n", 6.0)
	var lan := _get_actor(stage, "Lan")
	_check(lan.facing * (-20.0 - lan.position.x) > 0.0, "she faces the table, even one she stepped back from")
	stage.free()


# The nearer to the camera, the later it is painted.
func _test_order() -> void:
	for along: Array in [["sau lưng", 1.0], ["trước mặt", -1.0]]:
		var stage := _play("Đạo cụ: áo gấm chỗ -60\nĐạo cụ: cuộn giấy chỗ 0\nMáy quay: toàn cảnh Lan từ %s\n" % along[0], 2.0)
		var lan := _get_actor(stage, "Lan")
		var coat := _get_pieces(stage, &"prop.brocade_coat")[0]
		var scroll := _get_pieces(stage, &"prop.scroll")[0]
		_check(stage.is_seen_along(), "seen along the stage from \"%s\"" % along[0])
		_check(coat.get_parent() == lan.get_parent() and scroll.get_parent() == lan.get_parent(), "things stand among the characters")
		_check((coat.get_index() - lan.get_index()) * float(along[1]) > 0.0 and (lan.get_index() - scroll.get_index()) * float(along[1]) > 0.0, "from \"%s\" the nearer hides the farther" % along[0])
		stage.free()


# The way runs through the scenery otherwise, or it is not to be seen at all.
func _test_scenery() -> void:
	for id: StringName in PropCatalog.list_ids():
		if not PropCatalog.get_row(id).is_set or PropCatalog.get_row(id).is_across:
			continue
		for way: float in [1.0, -1.0]:
			var lens := StageLens.new()
			lens.look(&"angle.behind", way)
			var piece := PropPiece.new(id, Color.WHITE)
			root.add_child(piece)
			piece.show_in(lens)
			_check(piece.visible and piece.get_aside(lens) != 0.0, "%s stands beside the way seen along" % id)
			piece.free()


func _test_edge() -> void:
	var stage := _play("Đạo cụ: bàn ăn chỗ 0\nĐạo cụ: áo gấm trên bàn ăn chỗ -12\n", 1.0)
	var coat := _get_pieces(stage, &"prop.brocade_coat")[0]
	var table := _get_pieces(stage, TABLE)[0]
	_check(coat.x < 0.0 and (absf(coat.x - table.x) + coat.row.size.x / 2.0 * SidePuppet.UNIT) <= table.row.size.x / 2.0 * SidePuppet.UNIT + 0.01, "a coat asked for at the edge lies on the table whole")
	stage.free()
