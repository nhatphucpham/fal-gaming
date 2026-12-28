extends SceneTree

# Headless test of the loading screen and the studio's desk: the loading
# screen opens Main and leaves, the timeline and the scene list know the
# film, a tap and the arrows change scene, and the desk rearranges for a
# tall and a wide window without anything running off its edge.

const TEST_DIR: String = "user://screenplays_studio_test"
const FILM: String = """Tên: Ba cảnh
Nhân vật Lan: nữ, kiếm
Chữ: Mở đầu
Cảnh (Gặp gỡ): rừng trúc
Nhạc: nhẹ nhàng
Lan cúi chào
Cảnh: làng quê
Lan cười
Cảnh: đèo núi, đêm
Lan (buồn): Tạm biệt.
"""
const BOOT_FRAMES: int = 2000

var _failures: int = 0


class SlowVoice extends VoiceService:
	var lines: Dictionary[String, VoiceLine] = {}

	func get_line(text: String, _voice := "", _style: VoiceStyle = null) -> VoiceLine:
		if not lines.has(text):
			lines[text] = VoiceLine.new()
		return lines[text]


func _initialize() -> void:
	await process_frame
	(root.get_node(^"Voice") as VoiceService).enabled = false
	ScreenplayShelf.user_dir = TEST_DIR
	await _test_boot()
	_test_outline()
	await _test_desk()
	await _test_silent_lines()
	await _test_slow_voices()
	for file_name: String in DirAccess.get_files_at(TEST_DIR):
		DirAccess.remove_absolute(TEST_DIR.path_join(file_name))
	DirAccess.remove_absolute(TEST_DIR)
	print("studio_test: %s" % ("OK" if _failures == 0 else "%d failures" % _failures))
	quit(1 if _failures > 0 else 0)


func _check(condition: bool, what: String) -> void:
	if not condition:
		_failures += 1
		printerr("FAIL: %s" % what)


func _test_boot() -> void:
	var shares := 0.0
	for step: Array in BootScreen.STEPS:
		shares += step[2]
	_check(shares > 0.9 and shares < 1.0, "the steps leave the last bit of the round for the film: %s" % shares)
	var path: String = ProjectSettings.get_setting("application/run/main_scene")
	var boot := (load(path) as PackedScene).instantiate()
	_check(boot is BootScreen, "the tool starts with its loading screen")
	root.add_child(boot)
	for frame: int in BOOT_FRAMES:
		await process_frame
		if not is_instance_valid(boot):
			break
	_check(not is_instance_valid(boot), "the loading screen leaves")
	_check(current_scene != null and current_scene.get(&"studio") is StudioScreen, "and the studio is there")
	if current_scene != null:
		current_scene.queue_free()
	await process_frame


func _test_outline() -> void:
	var plan := StageTimeline.new(ScreenplayParser.parse(FILM), func(_cue: ScreenplayCue) -> float: return 0.0)
	var outline := FilmOutline.new(plan)
	_check(outline.scenes.map(func(scene: FilmOutline.Scene) -> String: return scene.name) == ["Trước cảnh đầu tiên", "Gặp gỡ", "làng quê", "đèo núi"], "every scene has a name")
	_check(outline.scenes[0].start == 0.0 and outline.scenes[-1].end == plan.total_seconds, "from the first moment to the last")
	_check(outline.find_at(outline.scenes[2].start) == 2 and outline.find_at(plan.total_seconds + 5.0) == 3, "a time belongs to a scene")
	var silent := FilmOutline.new(StageTimeline.new(ScreenplayParser.parse("Nhạc: nhẹ nhàng\nCảnh: làng quê"), func(_cue: ScreenplayCue) -> float: return 0.0))
	_check(silent.scenes.size() == 1, "music set before the first scene is not a scene")


func _test_desk() -> void:
	var studio := StudioScreen.new()
	root.add_child(studio)
	studio.add_script(FILM)
	await create_timer(0.2).timeout
	_check(ScreenplayShelf.read(studio.file_name) == FILM and not studio.is_opening, "a script handed over is saved and opened")
	studio.step_scene(1)
	studio.step_scene(1)
	_check(studio._outline.find_at(studio.stage.time) == 2 and not studio.stage.is_playing, "the arrows change scene and stay stopped")
	_tap_timeline(studio, 3)
	_check(studio._outline.find_at(studio.stage.time) == 3, "a tap on the timeline goes there")
	studio.step_scene(1)
	_check(studio._outline.find_at(studio.stage.time) == 3, "after the last scene there is nothing")
	for window: Vector2 in [Vector2(720, 1280), Vector2(720, 1560), Vector2(2275, 1280)]:
		studio.set_anchors_preset(Control.PRESET_TOP_LEFT)
		studio.size = window
		await process_frame
		await process_frame
		_check(studio._rail.vertical == (window.x > window.y), "the tabs stand at the side only on a wide window")
		_check(studio._desk._rows.get_combined_minimum_size().x <= window.x - StudioScreen.MARGIN * 2.0, "nothing runs off a %s window" % window)
		var playhead := roundf(studio.stage.time * studio._timeline._px_per_sec)
		_check(studio._timeline._playhead.position.x == playhead, "the playhead keeps its time on a %s window" % window)
		_check(studio.stage.size.y > window.y * 0.35, "the picture stays large on a %s window: %s" % [window, studio.stage.size])
	studio.add_script(FILM + "\nCảnh: đèo núi\nLan cười\nChờ: 30\nChờ: 30\nCảnh: làng quê\nLan cười")
	studio.go_to_scene(studio._outline.scenes[-1].line)
	for width: float in [2275.0, 720.0]:
		studio.size = Vector2(width, 1280)
		await create_timer(0.1).timeout
	var timeline := studio._timeline
	var seen := timeline._playhead.position.x - timeline._scroll_x
	_check(timeline._scroll_x > 0.0 and seen >= 0.0 and seen <= timeline._view.size.x, "a narrower window still shows the playhead")
	studio.go_to_scene(studio._outline.scenes[-1].line)
	studio.add_script("Lan bay lên trời xanh")
	_check(studio.stage.time > 0.0 and studio._outline == null, "a broken script leaves the stage where it was")
	studio._arrange()
	_check(studio._transport._clock.text.begins_with("0:00"), "but the clock does not show that time")
	studio.add_script(FILM)
	studio._toggle_expanded()
	_check(not studio._timeline.visible and studio._transport.visible, "the picture alone, with its controls")
	studio.add_script("Nhân vật Lan: nữ\nCảnh: làng quê\nLan cười\nCảnh: rừng trúc\nCảnh: đèo núi\nLan cười")
	await process_frame
	for expected: int in [1, 2]:
		studio.step_scene(1)
		_check(studio._outline.find_at(studio.stage.time) == expected, "a scene without steps can be stepped into and out of")
	studio.step_scene(-1)
	studio.step_scene(-1)
	_check(studio._outline.find_at(studio.stage.time) == 0, "and passed on the way back")
	await _test_frames(studio)
	studio.queue_free()
	await process_frame


# A film without its voices says why, and a tap on that leads on.
func _test_silent_lines() -> void:
	var studio := StudioScreen.new()
	root.add_child(studio)
	var tap := InputEventMouseButton.new()
	tap.button_index = MOUSE_BUTTON_LEFT
	tap.pressed = true
	studio.add_script("Nhân vật Lan: nữ\nCảnh: làng quê\nLan: Câu này chưa ai đọc bao giờ.")
	await create_timer(0.1).timeout
	_check(studio._status.text.contains("0/1") and studio._status.text.contains(studio.tr("STUDIO_VOICE_DISABLED")), "a silent line is explained: %s" % studio._status.text)
	studio._on_status_input(tap)
	_check(studio.get_children().any(func(child: Node) -> bool: return child is SettingsSheet), "a tap opens the settings")
	studio.add_script("Nhân vật Lan: nữ\nCảnh: làng quê\nLan cười")
	await create_timer(0.1).timeout
	var count := studio.get_child_count()
	studio._on_status_input(tap)
	_check(studio._status.text == "" and studio.get_child_count() == count, "nothing is said where nothing is missing")
	studio.open_settings()
	_check(studio.get_child(-1) is SettingsSheet, "and the settings open at any time")
	studio.free()


# A service that has not answered yet does not keep the film from the screen.
func _test_slow_voices() -> void:
	var studio := StudioScreen.new()
	root.add_child(studio)
	var service := SlowVoice.new()
	root.add_child(service)
	studio._voice = service
	studio.add_script("Nhân vật Lan: nữ\nCảnh: làng quê\nLan: Một câu.\nLan: Hai câu.")
	_check(studio._is_ready_to_play and not studio.is_opening and studio.stage.timeline.total_seconds > 0.0, "the film is shown before its voices")
	_check(studio._status.text == studio.tr("STUDIO_VOICING_FORMAT") % [0, 2], "which are said to be on their way: %s" % studio._status.text)
	var silent_seconds := studio.stage.timeline.total_seconds
	for line: VoiceLine in service.lines.values():
		var stream := AudioStreamWAV.new()
		stream.format = AudioStreamWAV.FORMAT_16_BITS
		stream.mix_rate = 8000
		var data := PackedByteArray()
		data.resize(8000 * 2 * 9)
		stream.data = data
		line._resolve(stream, "")
	await create_timer(0.1).timeout
	_check(studio._status.text == "" and studio.stage.timeline.total_seconds > silent_seconds + 5.0, "and give the lines their length: %f" % studio.stage.timeline.total_seconds)
	studio.free()
	service.free()


func _test_frames(studio: StudioScreen) -> void:
	studio.add_script(FILM)
	await process_frame
	studio.step_scene(1)
	for expected: Array in [["ngang", &"ratio.wide"], ["vuông", &"ratio.square"], ["dọc", &"ratio.tall"], ["ngang", &"ratio.wide"]]:
		studio.change_ratio()
		await process_frame
		_check(studio.screenplay.ratio_id == expected[1] and ScreenplayShelf.read(studio.file_name).contains("Khung: %s" % expected[0]), "the frame's button writes %s" % expected[0])
		_check(studio._outline.find_at(studio.stage.time) == 1, "and stays in the scene")
	_check(absf(studio.stage.size.aspect() - 16.0 / 9.0) < 0.01, "a wide film has a wide picture: %s" % studio.stage.size)
	studio.toggle_play()
	studio.change_ratio()
	await process_frame
	_check(studio.stage.is_playing and studio._outline.find_at(studio.stage.time) == 1, "a playing film plays on in its new frame")
	studio._show_film(null)
	studio._plays_next = true
	studio._pause()
	_check(not studio._plays_next, "a page opened while voices load keeps the film stopped")
	studio._next_scene = 2
	studio.change_ratio()
	await process_frame
	_check(studio._outline.find_at(studio.stage.time) == 2, "pressed while voices load, the scene is kept")
	studio.change_ratio()
	await process_frame
	studio._create_new(&"ratio.square")
	_check(studio.screenplay.ratio_id == &"ratio.square" and studio.source.count("Khung:") == 1, "a new film has the frame asked for")


func _tap_timeline(studio: StudioScreen, index: int) -> void:
	var timeline := studio._timeline
	var scene := studio._outline.scenes[index]
	for is_pressed: bool in [true, false]:
		var tap := InputEventMouseButton.new()
		tap.button_index = MOUSE_BUTTON_LEFT
		tap.pressed = is_pressed
		tap.position = Vector2((scene.start + scene.end) / 2.0 * timeline._px_per_sec, 40)
		tap.global_position = tap.position
		timeline._on_strip_input(tap)
