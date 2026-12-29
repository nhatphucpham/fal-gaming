extends SceneTree

# Headless test of props that come as files: a sound file is read, a broken one is told apart in words, one taken in is
# there for scripts and after a restart, and dropping one on the studio leads to the page where it is kept or not.

const TEST_DIR: String = "user://props_pack_test"
const SCRIPTS_DIR: String = "user://screenplays_pack_test"
const LAYOUT_PATH: String = "user://studio_layout_pack_test.json"
const ID: StringName = &"prop.test_box"
const STEP_SEC: float = 0.05
const FILM: String = "Khung: ngang\nNhân vật Lan: nữ, tay không\nCảnh: rừng trúc\n+ Lan đứng sẵn giữa\n"

var _failures: int = 0


func _initialize() -> void:
	await process_frame
	(root.get_node(^"Voice") as VoiceService).enabled = false
	PropPackShelf.folder = TEST_DIR
	ScreenplayShelf.user_dir = SCRIPTS_DIR
	DeskLayout.path = LAYOUT_PATH
	_clean()
	_test_reading()
	_test_problems()
	_test_shelf()
	_test_holding()
	_test_opening()
	await _test_studio()
	_clean()
	print("prop_pack_test: %s" % ("OK" if _failures == 0 else "%d failures" % _failures))
	quit(1 if _failures > 0 else 0)


func _check(condition: bool, what: String) -> void:
	if not condition:
		_failures += 1
		printerr("FAIL: %s" % what)


func _clean() -> void:
	DirAccess.remove_absolute(LAYOUT_PATH)
	for folder: String in [TEST_DIR, SCRIPTS_DIR]:
		for file: String in DirAccess.get_files_at(folder) if DirAccess.dir_exists_absolute(folder) else PackedStringArray():
			DirAccess.remove_absolute(folder.path_join(file))
		DirAccess.remove_absolute(folder)


# A box of 20 by 10 that opens, held in both hands.
func _make_data() -> Dictionary:
	var shut := [{"ink": 2.0, "points": [-10, 0, 10, 0, 10, -10, -10, -10]}, {"fill": "main", "points": [-10, 0, 10, 0, 10, -10, -10, -10]}]
	var open := shut + [{"clip": 1, "points": [-10, -10, 10, -10, 10, -20, -10, -20]}, {"fill": "main-0.3", "points": [-10, -10, 10, -10, 0, -30]}, {"unclip": 1}]
	var flag := [{"swing": [{"line": "#ff0000", "width": 1, "points": [0, -10, 0, -14]}], "at": [0, -10], "degrees": 8, "seconds": 2}]
	var near := {"kind": "cup", "at": [0, -5, 6], "fingers": [1, 0, 0], "palm": [0, 0, -1], "gap": 0.5}
	var far := {"kind": "cup", "at": [0, -5, -6], "fingers": [1, 0, 0], "palm": [0, 0, 1], "gap": 0.5}
	var both := {"carried": {"at": [16, -12, 0], "near": near, "far": far}, "used": {"at": [20, -10, 0], "near": near, "far": far}}
	return {
		"format": 1, "id": str(ID), "names": ["Hộp thử", "cái hộp thử"], "size": [20, 10], "color": "#9a5f36", "colors": ["#335577"], "open_seconds": 0.5,
		"views": {"side": {"frames": [shut, open]}, "above": {"frames": [shut]}},
		"held": {"-90": {"frames": [shut]}, "0": {"frames": [shut, open], "over": flag}, "90": {"frames": [open]}},
		"hold": {"with": "arms", "grip": [0, -5], "anybody": both},
	}


func _read(data: Dictionary) -> PropPackReader:
	return PropPackReader.read(JSON.stringify(data))


func _test_reading() -> void:
	var reading := _read(_make_data())
	_check(reading.pack != null, "a sound file is read: %s" % [reading.problems])
	var pack := reading.pack
	_check(pack.names[0] == "hộp thử" and pack.top == 10.0 and pack.is_restless, "names are small, what is not said is filled in")
	var look := PropLook.new()
	var shut := _count(pack, look)
	look.opening = 1.0
	_check(_count(pack, look) > shut, "opened, more is drawn")
	look.seen = &"front"
	_check(_count(pack, look) > shut, "a side that is not in the file is the one from the side")
	look.is_held = true
	look.opening = 0.0
	look.aim = 80.0
	_check(_count(pack, look) > shut, "held, the drawing nearest to the holder's turn is taken")
	look.is_over = true
	_check(_count(pack, look) == 0, "nothing lies over the hands there")
	look.aim = 5.0
	_check(_count(pack, look) > 0, "what lies over the hands is drawn by itself")
	_check(is_equal_approx(PropPack.Tint.new().get_color(Color.RED).a, 1.0), "a colour is itself")


func _count(pack: PropPack, look: PropLook) -> int:
	var brush := SideBrush.new()
	pack.paint(brush, look)
	return brush.canvas.get_triangle_count()


func _test_problems() -> void:
	_check(PropPackReader.read("không phải").pack == null and PropPackReader.read("[1]").pack == null, "another file is refused")
	var changes: Dictionary[String, Callable] = {
		"format": func(data: Dictionary) -> void: data["format"] = 2,
		"id": func(data: Dictionary) -> void: data["id"] = "../../x",
		"names": func(data: Dictionary) -> void: data["names"] = ["a, b"],
		"size": func(data: Dictionary) -> void: data["size"] = [0, 5],
		"color": func(data: Dictionary) -> void: data["color"] = "nâu",
		"views.side": func(data: Dictionary) -> void: data["views"].erase("side"),
		"views.under": func(data: Dictionary) -> void: data["views"]["under"] = {"frames": [[]]},
		"views.side.frames": func(data: Dictionary) -> void: data["views"]["side"]["frames"] = [],
		"views.above.frames[0]": func(data: Dictionary) -> void: data["views"]["above"]["frames"] = [[{"clip": 1, "points": [0, 0, 1, 0, 1, 1]}]],
		"views.above.frames[0][0]": func(data: Dictionary) -> void: data["views"]["above"]["frames"] = [[{"unclip": 1}]],
		"held.xa": func(data: Dictionary) -> void: data["held"]["xa"] = {"frames": [[]]},
		"hold.with": func(data: Dictionary) -> void: data["hold"]["with"] = "teeth",
		"hold.anybody.used.near.kind": func(data: Dictionary) -> void: data["hold"]["anybody"]["used"]["near"] = {"kind": "claw"},
	}
	for path: String in changes:
		var data: Dictionary = JSON.parse_string(JSON.stringify(_make_data()))
		changes[path].call(data)
		var reading := _read(data)
		_check(reading.pack == null and reading.problems.any(func(problem: String) -> bool: return problem.begins_with(path + ":")), "%s is told: %s" % [path, reading.problems])


func _test_shelf() -> void:
	var pack := _read(_make_data()).pack
	var line := FILM + "Đạo cụ: hộp thử chỗ 30\nChờ: 1\n"
	_check(not ScreenplayParser.parse(line).is_valid(), "nobody knows it yet")
	PropPackShelf.show(pack)
	_check(PropCatalog.has(ID) and SideHold.has(ID) and not ScreenplayParser.parse(line).is_valid(), "one only looked at is no word yet")
	PropPackShelf.let_go()
	_check(not PropCatalog.has(ID) and not SideHold.has(ID), "one not kept is gone")
	_check(PropPackShelf.keep(pack) and ScreenplayParser.parse(line).is_valid(), "one kept is there for scripts")
	PropPackShelf.load_all()
	_check(PropPackShelf.has(ID) and ScreenplayParser.parse(line).is_valid(), "it is there after a restart")
	var second := _make_data()
	second["size"] = [24, 12]
	PropPackShelf.show(_read(second).pack)
	PropPackShelf.let_go()
	_check(PropCatalog.get_row(ID).size.x == 20.0, "the one kept is back after a look at another")
	_check(PropPackShelf.keep(_read(second).pack) and PropCatalog.get_row(ID).size.x == 24.0 and FileAccess.file_exists(TEST_DIR.path_join("test_box.old")), "a new one takes its place, the old file stays")
	var taken := _make_data()
	taken["id"] = "prop.another"
	_check(PropPackShelf.find_clash(_read(taken).pack) != "", "a name belongs to one prop")
	taken["id"] = "prop.lute"
	taken["names"] = ["đàn thử"]
	_check(PropPackShelf.find_clash(_read(taken).pack) != "", "the app's own props are not replaced")
	taken["id"] = "prop.another"
	taken["names"] = ["mở"]
	_check(PropPackShelf.find_clash(_read(taken).pack) != "", "a word of the script is no name")
	_check(PropPackShelf.remove(ID) and not PropCatalog.has(ID) and not ScreenplayParser.parse(line).is_valid(), "one taken out is gone")
	PropPackShelf.load_all()
	_check(not PropPackShelf.has(ID), "and stays so")


# The hands of a grown person reach it from every side.
func _test_holding() -> void:
	PropPackShelf.keep(_read(_make_data()).pack)
	var play := ScreenplayParser.parse(FILM)
	for aim: float in PackSheet.AIMS:
		var cell := PackCell.make_held(PropPackShelf.list_packs()[0], SideCasting.make_look(play.cast["Lan"]), aim, "")
		root.add_child(cell)
		_check(cell.show_state(ScreenplayActor.NO_COLOR, 1.0, false) and cell.show_state(Color.BLUE, 0.0, true), "it is held, seen at %s" % aim)
		cell.free()


func _test_opening() -> void:
	var play := ScreenplayParser.parse(FILM + "Đạo cụ: hộp thử chỗ 30\nChờ: 0.5\nĐạo cụ: mở hộp thử\nChờ: 2\nĐạo cụ: đóng hộp thử\nChờ: 2\n")
	_check(play.is_valid(), "opening reads: %s" % [play.problems])
	_check(not ScreenplayParser.parse(FILM + "Đạo cụ: mở bình lưu ly\n").is_valid(), "a vase has no lid")
	var stage := StageView.new()
	stage.size = Vector2(640, 360)
	root.add_child(stage)
	stage.set_process(false)
	stage.open(play)
	stage.play()
	var widest := 0.0
	var last := 0.0
	while stage.time < 4.8:
		stage.advance(STEP_SEC)
		for piece: PropPiece in stage.props.get_pieces():
			last = piece.look.opening
			widest = maxf(widest, last)
	_check(widest == 1.0 and last == 0.0, "it opens and shuts, %s and %s" % [widest, last])
	PropPackShelf.remove(ID)
	stage.advance(STEP_SEC)
	stage.free()


func _test_studio() -> void:
	root.size = Vector2i(1920, 1080)
	root.content_scale_size = root.size
	var studio := StudioScreen.new()
	studio.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(studio)
	studio.add_script(FILM)
	var good := ProjectSettings.globalize_path("user://pack_test.falasset")
	var bad := ProjectSettings.globalize_path("user://pack_test_bad.falasset")
	FileAccess.open(good, FileAccess.WRITE).store_string(JSON.stringify(_make_data()))
	FileAccess.open(bad, FileAccess.WRITE).store_string("{}")
	root.files_dropped.emit(PackedStringArray([good, "x.txt"]))
	await process_frame
	var sheet := _find_sheet(studio) as PackSheet
	_check(sheet != null, "a file dropped on the window is shown")
	sheet.ask_for_change()
	await process_frame
	_check(_find_sheet(studio) == null and not PropPackShelf.has(ID), "one that needs changes is not taken in")
	root.files_dropped.emit(PackedStringArray([bad, good]))
	await process_frame
	var list := _find_sheet(studio) as PackListSheet
	_check(list != null, "what is wrong with a file is told")
	list.close()
	await process_frame
	await process_frame
	sheet = _find_sheet(studio) as PackSheet
	_check(sheet != null, "the next file is shown after it")
	sheet.keep_pack()
	await process_frame
	_check(PropPackShelf.has(ID) and ScreenplayVocabulary.load_default().props.has("hộp thử"), "one that is kept is in the store")
	_check(studio._rail.tab == LibraryShelves.PROPS and _find_card(studio, "Hộp thử") != null, "and is shown on the tab of props")
	studio._library.lead.get_child(0).pressed.emit()
	await process_frame
	list = _find_sheet(studio) as PackListSheet
	_check(list != null, "the button above the props leads to the page that takes files")
	list._remove(PropPackShelf.list_packs()[0])
	_check(_find_card(studio, "Hộp thử") == null and _find_card(studio, "Bàn ăn") != null, "one taken out is gone from the tab, the app's own stay")
	list.close()
	studio._open_tab(LibraryShelves.EFFECTS)
	_check(not studio._library.lead.visible, "other tabs have no such button")
	studio.free()
	DirAccess.remove_absolute(good)
	DirAccess.remove_absolute(bad)


func _find_card(studio: StudioScreen, title: String) -> LibraryCard:
	for item: LibraryItem in studio._library._cards:
		if item.title == title:
			return studio._library._cards[item]
	return null


func _find_sheet(studio: StudioScreen) -> StudioSheet:
	for child: Node in studio.get_children():
		if child is StudioSheet and not child.is_queued_for_deletion():
			return child
	return null
