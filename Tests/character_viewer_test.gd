extends SceneTree

# Headless test of the page that shows characters: every sample can do
# everything it is offered, from every side, alone and against someone; the
# page repeats, goes on by itself, keeps changed looks in the film or among
# the writer's own, makes new characters and puts them into the film.

const FILM: String = "Nhân vật Lan: nữ, kiếm\nCảnh: làng quê\nLan cười"
const TEST_DIR: String = "user://screenplays_viewer_test"
const TEST_SHELF: String = "user://characters_viewer_test.txt"
const STEP_SEC: float = 0.1
const MAX_STEPS: int = 2000

var _failures: int = 0


func _initialize() -> void:
	await process_frame
	(root.get_node(^"Voice") as VoiceService).enabled = false
	ScreenplayShelf.user_dir = TEST_DIR
	CharacterShelf.path = TEST_SHELF
	DirAccess.remove_absolute(TEST_SHELF)
	_test_samples()
	_test_scripts()
	_test_shelf()
	await _test_viewer()
	await _test_voices()
	await _test_changes()
	await _test_picker()
	DirAccess.remove_absolute(TEST_SHELF)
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


# The page is heard without a key or a network, whatever the mood.
func _test_voices() -> void:
	var service: VoiceService = root.get_node(^"Voice")
	var missing: Array[String] = []
	for sample: ScreenplayActor in _list_samples():
		for group: ActionPreview.Group in ActionPreview.new(sample).list_groups():
			for shown: ScreenplayCue in group.cues.values():
				if shown.kind != ScreenplayCue.SAY:
					continue
				var play := ScreenplayParser.parse(ActionPreview.new(sample).write(shown))
				for cue: ScreenplayCue in play.get_spoken_cues():
					var stream := service.get_line(cue.text, cue.voice, cue.voice_style).stream
					if stream == null:
						missing.append("%s %s" % [sample.name, shown.mood_id])
	_check(missing.is_empty(), "bundled voices are missing (run Tools/bake_viewer_voices.py): %s" % [missing])
	var viewer := CharacterViewer.new()
	root.add_child(viewer)
	viewer.set_process(false)
	viewer.show_actor(CharacterSamples.read("Nhân vật Lan: nữ"))
	viewer.show_cue(_find_line(viewer, &"mood.angry"))
	_check(viewer.stage._voices.size() == 1 and viewer.stage.is_playing and viewer._status.text == "", "a line is heard on the page")
	_play_until(viewer, func() -> bool: return viewer.stage._mouth != null)
	var levels: Array[int] = []
	for step: int in 30:
		levels.append(viewer.stage._mouth.get_level(step / 15.0))
	_check(levels.has(0) and levels.has(3), "the mouth follows a compressed voice: %s" % [levels])
	viewer.show_actor(CharacterSamples.read("Nhân vật Lan: nữ, giọng Trúc Ly"))
	_check(viewer.stage._voices.is_empty() and viewer.stage.is_playing and viewer._status.text != "" and viewer._can_mend_voice, "a silent line says why")
	viewer.show_cue(_find(viewer, &"act.bow"))
	_check(viewer._status.text == "" and not viewer._can_mend_voice, "another action says nothing of it")
	viewer.free()


func _find_line(viewer: CharacterViewer, mood_id: StringName) -> ScreenplayCue:
	return viewer._cues.filter(func(cue: ScreenplayCue) -> bool: return cue.kind == ScreenplayCue.SAY and cue.mood_id == mood_id)[0]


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
	viewer.show_actor(viewer.film.play.cast["Lan"])
	viewer._open_weapons()
	_check(not viewer.stage.is_playing, "nothing plays under another page")
	(viewer.get_child(-1) as ChoiceSheet)._choose(&"class.spear")
	_check(viewer.stage.is_playing and viewer.preview.actor.class_id == &"class.spear", "another weapon in its hands")
	await process_frame
	viewer._open_look()
	(viewer.get_child(-1) as ActorForm).actor.name = "Mai"
	(viewer.get_child(-1) as ActorForm)._finish()
	_check(viewer.preview.actor.name == "Mai", "another look")
	await process_frame
	viewer._open_look()
	(viewer.get_child(-1) as ActorForm).actor.name = ""
	(viewer.get_child(-1) as ActorForm)._finish()
	_check(viewer.preview.actor.name == "Mai", "nobody without a name is shown")
	_check(viewer.film.get_text() == FILM and ScreenplayShelf.read(studio.file_name) == FILM, "the film stays as it is when a sample changes")
	_check(CharacterShelf.list_names() == ["Mai"], "all of it is one character of the writer's own: %s" % [CharacterShelf.list_names()])
	CharacterShelf.remove("Mai")
	for window: Vector2 in [Vector2(720, 1280), Vector2(2275, 1280)]:
		viewer.set_anchors_preset(Control.PRESET_TOP_LEFT)
		viewer.size = window
		await process_frame
		await process_frame
		_check(viewer._rows.get_combined_minimum_size().x <= window.x - StudioSheet.MARGIN * 2.0, "nothing runs off a %s window" % window)
		_check(viewer._scroll.size.y > 250.0, "and the actions have room")
	studio.queue_free()
	await process_frame


func _test_shelf() -> void:
	_check(CharacterShelf.list_actors().is_empty(), "nobody is kept at first")
	CharacterShelf.save(CharacterSamples.read("Nhân vật Lan: nữ, kiếm"))
	CharacterShelf.save(CharacterSamples.read("Nhân vật Bi: bé trai"))
	CharacterShelf.save(CharacterSamples.read("Nhân vật Lan Anh: nữ, áo xanh"), "Lan")
	_check(CharacterShelf.list_names() == ["Bi", "Lan Anh"], "one changed keeps its place: %s" % [CharacterShelf.list_names()])
	_check(CharacterShelf.list_actors()[1].coat_color.a > 0.0, "with its new coat")
	_check(CharacterShelf.make_free_name("Bi", ["Bi", "Bi 2"]) == "Bi 3", "a free name")
	CharacterShelf.remove("Bi")
	CharacterShelf.remove("Lan Anh")
	_check(CharacterShelf.list_actors().is_empty(), "nobody is left")


# Every change is kept at once, where the character lives.
func _test_changes() -> void:
	var studio := StudioScreen.new()
	root.add_child(studio)
	studio.add_script(FILM + "\nLan đánh")
	await create_timer(0.1).timeout
	var viewer := studio.open_viewer("Lan")
	viewer.set_process(false)
	_check(viewer.home == CharacterSamples.Home.FILM and not viewer._to_film.visible, "who is in the film need not be put there")
	viewer._open_look()
	var form := viewer.get_child(-1) as ActorForm
	form.actor.hat_id = &"hat.helm"
	form.actor.name = "Lan Anh"
	form._finish()
	_check(viewer.preview.actor.name == "Lan Anh" and ScreenplayShelf.read(studio.file_name).contains("Lan Anh đánh"), "a new name is new everywhere in the film")
	var changed := viewer.film.get_text()
	await process_frame
	viewer._open_look()
	form = viewer.get_child(-1) as ActorForm
	(form.fields as ActorFields)._set_body(&"body.child")
	form._finish()
	_check(viewer.film.get_text() == changed and viewer._status.theme_type_variation == &"ProblemLabel", "who fights in the film cannot become a child")
	await process_frame
	viewer._create()
	form = viewer.get_child(-1) as ActorForm
	_check(not form._done_button.disabled, "a new character is ready to be kept")
	form.actor.dress_id = &"build.robe"
	form._finish()
	_check(viewer.home == CharacterSamples.Home.SHELF and CharacterShelf.list_names() == [viewer.preview.actor.name], "a new character is kept")
	_check(viewer.preview.actor.dress_id == &"build.robe" and viewer.film.get_text() == changed, "in its clothes, and not in the film yet")
	var new_name := viewer.preview.actor.name
	viewer._put_into_film()
	_check(viewer.film.play.is_valid() and viewer.film.play.cast.size() == 2 and viewer.home == CharacterSamples.Home.FILM, "until it is put there")
	viewer.show_actor(CharacterShelf.list_actors()[0], CharacterSamples.Home.SHELF)
	viewer._put_into_film()
	_check(viewer.film.play.is_valid() and viewer.film.play.cast.has(new_name + " 2"), "twice under two names")
	viewer.show_actor(CharacterShelf.list_actors()[0], CharacterSamples.Home.SHELF)
	await process_frame
	viewer._open_look()
	form = viewer.get_child(-1) as ActorForm
	_check(not form._done_button.disabled, "its own name is not taken")
	var remove := form.foot.get_child(-1) as PressButton
	remove.pressed.emit()
	_check(CharacterShelf.list_names() == [new_name], "one tap does not remove it")
	remove.pressed.emit()
	_check(CharacterShelf.list_names().is_empty() and viewer.preview.actor.name == "Lan Anh", "a second one does")
	await process_frame
	viewer.close()
	await create_timer(0.1).timeout
	_check(studio.screenplay.cast.size() == 3, "the studio shows the film as changed")
	studio.put_actor(new_name, 25.0)
	_check(studio.screenplay.is_valid() and studio.source.contains("%s đứng sẵn chỗ 25" % new_name), "and the new character can be put into the picture")
	studio.undo()
	studio.undo()
	_check(studio.source == FILM + "\nLan đánh", "all of it is one step to undo")
	studio.queue_free()
	await process_frame


func _test_picker() -> void:
	CharacterShelf.save(CharacterSamples.read("Nhân vật Mai: nữ"))
	var cast: Array[ScreenplayActor] = [CharacterSamples.read("Nhân vật Lan: nữ, kiếm")]
	var picker := CharacterPicker.new(cast, cast[0])
	root.add_child(picker)
	picker.size = Vector2(1100, 700)
	await _wait_for_figures(picker)
	var cards := picker.find_children("*", "CharacterCard", true, false)
	var last: CharacterCard = cards[-1]
	_check((cards[0] as CharacterCard).has_figure() and not last.has_figure(), "only those in sight have a figure")
	picker._scroll.ensure_control_visible(last)
	await _wait_for_figures(picker)
	_check(last.has_figure() and not (cards[0] as CharacterCard).has_figure(), "figures come into sight and are let go")
	_check(cards.size() == _list_samples().size() + 2, "a card for everyone: %d" % cards.size())
	_check((cards[0] as CharacterCard).theme_type_variation == &"PrimaryButton", "the present one is marked")
	var picked: Array[ScreenplayActor] = []
	picker.picked.connect(func(actor: ScreenplayActor, home: CharacterSamples.Home) -> void:
		picked.append(actor)
		_check(home == CharacterSamples.Home.SHELF, "the writer's own come after the film's"))
	(cards[1] as CharacterCard).pressed.emit()
	_check(picked.size() == 1 and picker.is_queued_for_deletion(), "a tap picks it")
	await process_frame


func _wait_for_figures(picker: CharacterPicker) -> void:
	for frame: int in 3:
		await process_frame
	while picker.is_processing():
		await process_frame


func _find(viewer: CharacterViewer, action_id: StringName) -> ScreenplayCue:
	return viewer._cues.filter(func(shown: ScreenplayCue) -> bool: return shown.id == action_id)[0]


func _play_until(viewer: CharacterViewer, is_done: Callable) -> void:
	for step: int in MAX_STEPS:
		if is_done.call():
			return
		viewer._process(STEP_SEC)
	_check(false, "it comes to that in time")
