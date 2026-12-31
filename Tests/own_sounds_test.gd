extends SceneTree

# Headless test of the user's own sound files: names a script can use, files
# that are none, what is there for scripts and after a restart, the page that
# takes them in, and a film with one: heard beside the sound of a place, from
# the right moment after a jump, and in the film's own track.

const TEST_DIR: String = "user://own_sounds_test"
const SCRIPTS_DIR: String = "user://screenplays_own_sounds_test"
const LAYOUT_PATH: String = "user://studio_layout_own_sounds_test.json"
const SONG: String = "user://Trăng Khuyết (bản 2).wav"
const LOUD_SONG: String = "user://buồn.wav"
const NO_SONG: String = "user://hỏng.mp3"
const RATE: int = 22050
const SONG_SEC: float = 6.0

var _failures: int = 0


func _initialize() -> void:
	await process_frame
	(root.get_node(^"Voice") as VoiceService).enabled = false
	OwnSounds.folder = TEST_DIR
	ScreenplayShelf.user_dir = SCRIPTS_DIR
	DeskLayout.path = LAYOUT_PATH
	_clean()
	_write_song(SONG, 0.1)
	_write_song(LOUD_SONG, 0.9)
	FileAccess.open(NO_SONG, FileAccess.WRITE).store_string("không phải nhạc")
	_test_names()
	_test_shelf()
	_test_film()
	await _test_studio()
	_clean()
	for path: String in [SONG, LOUD_SONG, NO_SONG]:
		DirAccess.remove_absolute(path)
	# Let the audio server drop what was played.
	await create_timer(0.2).timeout
	print("own_sounds_test: %s" % ("OK" if _failures == 0 else "%d failures" % _failures))
	quit(1 if _failures > 0 else 0)


func _check(condition: bool, what: String) -> void:
	if not condition:
		_failures += 1
		printerr("FAIL: %s" % what)


func _clean() -> void:
	DirAccess.remove_absolute(LAYOUT_PATH)
	for folder: String in [TEST_DIR + "/music", TEST_DIR + "/ambience", TEST_DIR + "/sound", TEST_DIR, SCRIPTS_DIR]:
		for file: String in DirAccess.get_files_at(folder) if DirAccess.dir_exists_absolute(folder) else PackedStringArray():
			DirAccess.remove_absolute(folder.path_join(file))
		DirAccess.remove_absolute(folder)


# Two seconds of silence, then a tone.
func _write_song(path: String, level: float) -> void:
	var samples := PackedByteArray()
	samples.resize(int(SONG_SEC * RATE) * 2)
	for index: int in range(2 * RATE, samples.size() / 2):
		samples.encode_s16(index * 2, roundi(sin(index * TAU * 440.0 / RATE) * level * 32767.0))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = RATE
	wav.data = samples
	wav.save_to_wav(path)


func _test_names() -> void:
	_check(OwnSounds.suggest_name(OwnSounds.MUSIC, SONG) == "trăng khuyết bản 2", "marks are left out of a name: %s" % OwnSounds.suggest_name(OwnSounds.MUSIC, SONG))
	_check(OwnSounds.suggest_name(OwnSounds.MUSIC, LOUD_SONG) == "buồn 2", "a word of the app's gets a number")
	_check(OwnSounds.suggest_name(OwnSounds.AMBIENCE, LOUD_SONG) == "buồn", "unless it is of another kind")
	_check(OwnSounds.suggest_name(OwnSounds.MUSIC, "con.mp3") == "nhạc con" and OwnSounds.suggest_name(OwnSounds.SOUND, "---.wav") == "tiếng", "there is always a name")
	_check(OwnSounds.suggest_name(OwnSounds.MUSIC, "a.mp3", ["a"]) == "a 2", "two files at once have two names")
	_check(OwnSounds.find_problem(OwnSounds.MUSIC, "sáo trúc 5 giây") != "" and OwnSounds.find_problem(OwnSounds.MUSIC, "mưa, to") != "" and OwnSounds.find_problem(OwnSounds.MUSIC, "") != "", "what the grammar would misread is no name")
	_check(OwnSounds.find_problem(OwnSounds.MUSIC, "buồn man mác") == "", "a name may begin like another")
	_check(not ScreenplayVocabulary.load_default().musics.values().has(&"own.trial"), "asking leaves nothing behind")


func _test_shelf() -> void:
	const LINE: String = "Nhạc: trăng khuyết, nhỏ"
	_check(OwnSounds.keep(OwnSounds.MUSIC, "hỏng", NO_SONG) != "" and OwnSounds.list_entries().is_empty(), "a file without sound is refused")
	_check(OwnSounds.keep(OwnSounds.MUSIC, "trăng khuyết", SONG) == "", "a song is taken in")
	var cue := ScreenplayParser.parse(LINE).cues[0]
	_check(cue.id == &"own.music.trang_khuyet" and cue.level_id == &"level.soft", "a script calls it by its name")
	_check(ScreenplayWriter.write_cue(cue, "") == LINE, "and it is written back so")
	var json := ScreenplayJsonWriter.write("Cảnh: làng\n" + LINE, true)
	_check(ScreenplayJsonReader.read(json).text.contains(LINE), "JSON may call it by its id")
	OwnSounds.load_all()
	_check(ScreenplayParser.parse(LINE).is_valid() and OwnSounds.has(cue.id), "it is there after a restart")
	ScreenplayVocabulary.load_default().remove_words(ScreenplayVocabulary.load_default().musics, cue.id)
	ScreenplayVocabulary.load_default().musics["trăng khuyết"] = &"mus.new"
	OwnSounds.load_all()
	_check(ScreenplayParser.parse(LINE).cues[0].id == cue.id and OwnSounds.left_out.is_empty(), "a newer app with a song of that name does not take its place")
	ScreenplayVocabulary.load_default()._covered.erase(cue.id)
	_check(OwnSounds.keep(OwnSounds.MUSIC, "Trang Khuyet".to_lower(), SONG) != "", "a name without its marks is the same name")
	_check(OwnSounds.keep(OwnSounds.AMBIENCE, "ồn", LOUD_SONG) == "", "another kind has its own names")
	var soft := OwnSounds.find(cue.id)
	var loud := OwnSounds.make_sound(OwnSounds.MUSIC, OwnSounds.read(LOUD_SONG, true))
	_check((soft.stream as AudioStreamWAV).loop_mode == AudioStreamWAV.LOOP_FORWARD, "music goes round")
	_check(soft.volume_db > loud.volume_db + 12.0, "a soft file is played louder than a loud one: %.1f %.1f" % [soft.volume_db, loud.volume_db])


func _test_film() -> void:
	var play := ScreenplayParser.parse("Cảnh: làng quê, ngày\nChờ: 3\nNhạc: trăng khuyết\n+ Âm thanh nền: mưa, nhỏ\nChờ: 20\nCảnh: đèo núi, đêm\nChờ: 5\nÂm thanh nền: tắt\nChờ: 4")
	_check(play.is_valid(), "the film reads: %s" % [play.problems])
	var service := AudioService.instance
	service.is_silent = false
	service.set_muted(false)
	var stage := StageView.new()
	stage.size = Vector2(320, 576)
	root.add_child(stage)
	stage.set_process(false)
	stage.open(play)
	var began := play.cues[2].start
	stage.seek(began + 8.0)
	_check(service.get_music_id() == &"" and service.get_loop_id(AudioService.AMBIENCE_BUS) == &"", "a stopped film is still")
	stage.play()
	var music := service._loops[AudioService.MUSIC_BUS]
	_check(music.is_playing() and absf(music._playing.get_playback_position() - 2.0) < 0.3, "after a jump the song is where it would be: %.2f" % music._playing.get_playback_position())
	stage.pause()
	stage.seek(play.cues[5].start + 2.0)
	stage.play()
	_check(absf(music._playing.get_playback_position() - fposmod(stage.time - began, SONG_SEC)) < 0.3, "in a later scene too")
	_check(service.get_loop_id(AudioService.AMBIENCE_BUS) == &"amb_rain", "with the sound of the place")
	stage.seek(play.cues[8].start + 1.0)
	stage.play()
	_check(service.get_loop_id(AudioService.AMBIENCE_BUS) == &"" and service.get_music_id() != &"", "each ends by itself")
	stage.rewind()
	_check(service.get_music_id() == &"", "back at the beginning nothing plays")
	_check_track(stage, play)
	stage.free()
	service.is_silent = true


# The same film as FilmExport makes it: silence, the rain with the song's quiet
# beginning, the song.
func _check_track(stage: StageView, play: Screenplay) -> void:
	var track := FilmSound.new()
	var loudness: Array[float] = []
	Sound.set_film(track)
	stage.play()
	Sound.set_film(null)
	while stage.is_playing:
		var loudest := 0.0
		for frame: int in 30:
			Sound.set_film(track)
			stage.advance(1.0 / 30.0)
			Sound.set_film(null)
			var data := track.take(FilmEncoder.SOUND_RATE / 30)
			for index: int in range(0, data.size(), 64):
				loudest = maxf(loudest, absf(data.decode_s16(index)))
		loudness.append(loudest)
	var began := int(play.cues[2].start)
	_check(loudness.slice(0, began).max() == 0.0, "nothing is heard before: %s" % [loudness])
	_check(loudness[began + 1] > 0.0 and loudness[began + 3] > loudness[began + 1] * 1.5, "the rain comes first, then the song: %s" % [loudness])
	_check(AudioService.instance.get_music_id() == &"", "the speakers are left alone")


func _test_studio() -> void:
	root.size = Vector2i(1920, 1080)
	root.content_scale_size = root.size
	var studio := StudioScreen.new()
	studio.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(studio)
	studio.add_script("Khung: ngang\nNhân vật Lan: nữ, tay không\nCảnh: rừng trúc\n+ Lan đứng sẵn giữa\nChờ: 5")
	root.files_dropped.emit(PackedStringArray([NO_SONG, LOUD_SONG, "x.falasset", "y.txt"]))
	await process_frame
	var sheet := _find_sheet(studio)
	_check(sheet != null and sheet._pending.size() == 2, "dropped sound files are listed")
	root.files_dropped.emit(PackedStringArray([LOUD_SONG, SONG]))
	await process_frame
	_check(_find_sheet(studio) == sheet and sheet._pending.size() == 3, "more of them come to the same page, each once")
	sheet._set_kind(sheet._pending[2], OwnSounds.SOUND)
	sheet.add_all()
	await process_frame
	_check(sheet._pending.size() == 1 and sheet._pending[0].problem != "", "the one that is no sound stays, with the reason")
	_check(ScreenplayVocabulary.load_default().musics.has("buồn 2") and ScreenplayVocabulary.load_default().sounds.has("trăng khuyết bản 2"), "the others are added")
	sheet.close()
	await process_frame
	_check(studio._rail.tab == LibraryShelves.SOUNDS, "and the library shows them")
	var item := _find_item(studio, "Nhạc: buồn 2")
	studio.add_item(item)
	studio.add_item(_find_item(studio, "Âm thanh nền: mưa"))
	_check(studio.source.contains("Nhạc: buồn 2") and studio.source.contains("Âm thanh nền: mưa") and studio.screenplay.is_valid(), "a tap puts them into the film: %s" % studio.source)
	studio._library.lead.get_child(0).pressed.emit()
	await process_frame
	sheet = _find_sheet(studio)
	for entry: OwnSounds.Entry in OwnSounds.list_entries():
		if entry.name == "ồn":
			sheet._remove(entry)
	_check(_find_item(studio, "Âm thanh nền: ồn") == null and not ScreenplayParser.parse("Âm thanh nền: ồn").is_valid(), "one taken out is gone")
	studio.free()


func _find_item(studio: StudioScreen, line: String) -> LibraryItem:
	for item: LibraryItem in studio._library._cards:
		if item.line == line:
			return item
	return null


func _find_sheet(studio: StudioScreen) -> SoundSheet:
	for child: Node in studio.get_children():
		if child is SoundSheet and not child.is_queued_for_deletion():
			return child
	return null
