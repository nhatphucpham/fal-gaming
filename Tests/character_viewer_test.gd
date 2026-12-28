extends SceneTree

# Headless test of the page that shows characters: every sample can do
# everything it is offered, from every side, alone and against someone; the
# page repeats, goes on by itself, and changes looks without the film.

const FILM: String = "Nhân vật Lan: nữ, kiếm\nCảnh: làng quê\nLan cười"
const TEST_DIR: String = "user://screenplays_viewer_test"
const STEP_SEC: float = 0.1
const MAX_STEPS: int = 2000

var _failures: int = 0


func _initialize() -> void:
	await process_frame
	(root.get_node(^"Voice") as VoiceService).enabled = false
	ScreenplayShelf.user_dir = TEST_DIR
	_test_samples()
	_test_scripts()
	await _test_viewer()
	await _test_picker()
	for file_name: String in DirAccess.get_files_at(TEST_DIR):
		DirAccess.remove_absolute(TEST_DIR.path_join(file_name))
	DirAccess.remove_absolute(TEST_DIR)
	print("character_viewer_test: %s" % ("OK" if _failures == 0 else "%d failures" % _failures))
	quit(1 if _failures > 0 else 0)


func _check(condition: bool, what: String) -> void:
	if not condition:
		_failures += 1
		printerr("FAIL: %s" % what)


func _list_samples() -> Array[ScreenplayActor]:
	var actors: Array[ScreenplayActor] = []
	for group: CharacterSamples.Group in CharacterSamples.load_default().get_groups():
		actors.append_array(group.actors)
	return actors


# Whatever the vocabulary has is there to look at.
func _test_samples() -> void:
	for line: String in CharacterSamples.load_default().lines:
		_check(ScreenplayParser.parse(line + "\nChờ: 1").is_valid(), "the engine understands: %s" % line)
	var words := ScreenplayVocabulary.load_default()
	var actors := _list_samples()
	for class_id: StringName in words.weapons.values():
		_check(actors.any(func(actor: ScreenplayActor) -> bool: return actor.class_id == class_id), "somebody carries %s" % class_id)
	for race_id: StringName in words.races.values():
		_check(actors.any(func(actor: ScreenplayActor) -> bool: return actor.race_id == race_id), "somebody is %s" % race_id)
	for phrase: String in words.builds:
		if words.builds[phrase].begins_with(CharacterSamples.BODY_PREFIX):
			var wanted := CharacterSamples.read("Nhân vật Ai: %s" % phrase).body_id
			_check(actors.any(func(actor: ScreenplayActor) -> bool: return actor.body_id == wanted), "somebody is %s" % phrase)


func _test_scripts() -> void:
	var actors := _list_samples()
	# Called like the one it is shown fighting.
	actors.append(CharacterSamples.read("Nhân vật %s: nữ, kiếm" % ActionPreview.PARTNER))
	for actor: ScreenplayActor in actors:
		var preview := ActionPreview.new(actor)
		var ids: Array[StringName] = []
		for group: ActionPreview.Group in preview.list_groups():
			for shown: ScreenplayCue in group.cues.values():
				ids.append(shown.id)
				for way: Array in [[ActionPreview.View.SIDE, true], [ActionPreview.View.FRONT, false], [ActionPreview.View.BACK, true]]:
					preview.view = way[0]
					preview.has_partner = way[1]
					var play := ScreenplayParser.parse(preview.write(shown))
					_check(play.is_valid(), "%s shows %s: %s" % [actor.name, shown.id, play.problems])
		if actor.body_id == &"body.child":
			_check(not ids.has(&"act.attack") and not ids.has(&"act.skill"), "a child is not shown fighting")
		_check(ids.has(&"fx.eyes_demon") != actor.is_beast(), "%s changes its eyes only if no animal" % actor.name)


func _test_viewer() -> void:
	var studio := StudioScreen.new()
	root.add_child(studio)
	studio.add_script(FILM)
	await create_timer(0.1).timeout
	var viewer := studio.open_viewer()
	viewer.set_process(false)
	_check(viewer.preview.actor.name == "Lan" and viewer.stage.is_playing, "the film's first character is there and moves")
	viewer.show_cue(_find(viewer, &"act.combo"))
	_check(viewer.stage._cast.size() == 2, "a fight has someone to fight")
	_play_until(viewer, func() -> bool: return viewer._repeats == 2)
	_check(viewer._repeats == 2 and viewer.stage.is_playing and viewer.cue.id == &"act.combo", "an action is repeated")
	_play_until(viewer, func() -> bool: return not viewer.stage.is_playing)
	_check(not viewer.stage.is_playing, "but not for ever")
	viewer.toggle_play()
	_check(viewer.stage.is_playing and viewer.stage.time < 1.0, "and played anew when asked")
	viewer._toggle_partner()
	_check(viewer.stage._cast.size() == 1, "or shown alone")
	viewer.show_actor(CharacterSamples.read("Nhân vật Hổ: nam, lực lưỡng, thương"))
	_check(viewer.cue.id == &"act.combo" and viewer._cues.has(viewer.cue), "another character does the same")
	viewer.show_actor(CharacterSamples.read("Nhân vật Bi: bé trai"))
	_check(viewer.cue == viewer._cues[0] and not viewer._weapon_button.visible, "a child does something else and gets no weapon")
	viewer.show_cue(_find(viewer, &"act.bow"))
	viewer._change_view()
	_check(viewer.preview.write(viewer.cue).contains(" quay "), "a bow is seen from the front")
	var before := viewer.cue
	viewer._toggle_tour()
	_play_until(viewer, func() -> bool: return viewer.cue != before)
	_check(viewer._cues.find(viewer.cue) == viewer._cues.find(before) + 1, "one action after the other")
	viewer.show_cue(viewer._cues[-1])
	_play_until(viewer, func() -> bool: return not viewer.stage.is_playing)
	_check(not viewer.is_touring and not viewer.stage.is_playing, "up to the last")
	viewer.speed = 1.0
	viewer._change_speed()
	var start := viewer.stage.time
	viewer._process(STEP_SEC)
	_check(is_equal_approx(viewer.stage.time - start, STEP_SEC / 2.0), "half as fast")
	viewer.show_actor(studio.screenplay.cast["Lan"])
	viewer._open_weapons()
	_check(not viewer.stage.is_playing, "nothing plays under another page")
	(viewer.get_child(-1) as ChoiceSheet)._choose(&"class.spear")
	_check(viewer.stage.is_playing and viewer.preview.actor.class_id == &"class.spear", "another weapon in its hands")
	viewer._open_look()
	(viewer.get_child(-1) as ActorForm).actor.name = "Mai"
	(viewer.get_child(-1) as ActorForm)._finish()
	_check(viewer.preview.actor.name == "Mai", "another look")
	await process_frame
	viewer._open_look()
	(viewer.get_child(-1) as ActorForm).actor.name = ""
	(viewer.get_child(-1) as ActorForm)._finish()
	_check(viewer.preview.actor.name == "Mai", "nobody without a name is shown")
	_check(studio.screenplay.cast["Lan"].class_id == &"class.sword" and ScreenplayShelf.read(studio.file_name) == FILM, "the film stays as it is")
	for window: Vector2 in [Vector2(720, 1280), Vector2(2275, 1280)]:
		viewer.set_anchors_preset(Control.PRESET_TOP_LEFT)
		viewer.size = window
		await process_frame
		await process_frame
		_check(viewer._rows.get_combined_minimum_size().x <= window.x - StudioSheet.MARGIN * 2.0, "nothing runs off a %s window" % window)
		_check(viewer._scroll.size.y > 250.0, "and the actions have room")
	studio.queue_free()
	await process_frame


func _test_picker() -> void:
	var cast: Array[ScreenplayActor] = [CharacterSamples.read("Nhân vật Lan: nữ, kiếm")]
	var picker := CharacterPicker.new(cast, cast[0])
	root.add_child(picker)
	while not picker._waiting.is_empty():
		await process_frame
	var cards := picker.find_children("*", "CharacterCard", true, false)
	_check(cards.size() == _list_samples().size() + 1, "a card for everyone: %d" % cards.size())
	_check((cards[0] as CharacterCard).theme_type_variation == &"PrimaryButton", "the present one is marked")
	var picked: Array[ScreenplayActor] = []
	picker.picked.connect(func(actor: ScreenplayActor) -> void: picked.append(actor))
	(cards[1] as CharacterCard).pressed.emit()
	_check(picked.size() == 1 and picker.is_queued_for_deletion(), "a tap picks it")
	await process_frame


func _find(viewer: CharacterViewer, action_id: StringName) -> ScreenplayCue:
	return viewer._cues.filter(func(shown: ScreenplayCue) -> bool: return shown.id == action_id)[0]


func _play_until(viewer: CharacterViewer, is_done: Callable) -> void:
	for step: int in MAX_STEPS:
		if is_done.call():
			return
		viewer._process(STEP_SEC)
	_check(false, "it comes to that in time")
