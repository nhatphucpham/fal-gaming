extends SceneTree

# Headless test of making films: the colours and the sound mix (FilmTools),
# the sound track a stage leaves behind (FilmSound), file names, fades by
# the stage's clock, and a short film written with this machine's encoder.
# Without an encoder (Linux without ffmpeg) that part is skipped, unless
# `-- --needs-encoder` is given, as CI does on Windows. Drawing needs a
# screen: Tools/export_film.gd films a whole screenplay.

const SAMPLE: String = "res://Screenplays/ke_giu_cua_ai.txt"
const FOLDER: String = "user://film_test"
const FPS: int = 30


func _initialize() -> void:
	await process_frame
	var ok := true
	var checks: Array[Callable] = [_check_colours, _check_shrink, _check_mix, _check_sound_track, _check_stage_track, _check_names, _check_fades, _check_sizes,
		_check_file.bind(Vector2i(320, 576), FPS * 2), _check_file.bind(Vector2i(1920, 1080), FPS / 2)]
	for check: Callable in checks:
		if not await check.call():
			push_error("Film test failed in %s" % check.get_method())
			ok = false
	if ok:
		print("Film test passed")
	quit(0 if ok else 1)


func _check_colours() -> bool:
	var ok := true
	# BT.709, limited range.
	var expected: Dictionary[Color, Array] = {
		Color.BLACK: [16, 128, 128], Color.WHITE: [235, 128, 128], Color.RED: [63, 102, 240], Color.LIME: [173, 42, 26], Color.BLUE: [32, 240, 118],
	}
	for color: Color in expected:
		var image := Image.create_empty(4, 2, false, Image.FORMAT_RGBA8)
		image.fill(color)
		var planes := FilmTools.to_i420(image.get_data(), 4, 2)
		ok = _expect(planes.size() == 12, "a 4x2 picture should take 12 bytes, not %d" % planes.size()) and ok
		for plane: int in 3:
			var got := planes[[0, 8, 10][plane]]
			ok = _expect(absi(got - expected[color][plane]) <= 1, "%s plane %d is %d, not %d" % [color, plane, got, expected[color][plane]]) and ok
	return ok


func _check_shrink() -> bool:
	var image := Image.create_empty(4, 2, false, Image.FORMAT_RGBA8)
	image.fill(Color.BLACK)
	image.fill_rect(Rect2i(1, 0, 1, 2), Color.WHITE)
	var small := FilmTools.shrink(image.get_data(), 2, 1, 2)
	return _expect(small == PackedByteArray([128, 128, 128, 255, 0, 0, 0, 255]), "half black and half white should be grey: %s" % small)


func _check_mix() -> bool:
	var quiet := PackedVector2Array([Vector2(0.25, -0.25), Vector2(0.25, -0.25)])
	var short := PackedVector2Array([Vector2(0.25, 0.0)])
	var mixed := FilmTools.mix([quiet, short], [1.0, 1.0], [1.0, 1.0], 2)
	var ok := _expect(mixed.size() == 8, "two stereo samples should take 8 bytes")
	ok = _expect(absi(mixed.decode_s16(0) - 16384) <= 1 and absi(mixed.decode_s16(2) + 8192) <= 1 and absi(mixed.decode_s16(4) - 8192) <= 1, "parts should add up, a short one ending early") and ok
	var loud := PackedVector2Array([Vector2(3.0, -3.0)])
	var held := FilmTools.mix([loud], [1.0], [1.0], 1)
	ok = _expect(held.decode_s16(0) < 29500 and held.decode_s16(0) > 28000 and held.decode_s16(2) == -held.decode_s16(0), "peaks should stay under -1 dBFS, not %d" % held.decode_s16(0)) and ok
	return _expect(FilmTools.mix([], [], [], 3) == PackedByteArray([0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]), "nothing should be silence") and ok


func _check_sound_track() -> bool:
	var tone := PackedByteArray()
	tone.resize(24000)
	for index: int in 12000:
		tone.encode_s16(index * 2, 8000)
	var sound := SoundData.new()
	sound.id = &"tone"
	# Half a second at half the film's rate.
	sound.stream = VoiceWav.pcm_stream(tone, FilmEncoder.SOUND_RATE / 2)
	var track := FilmSound.new()
	track.play(sound, 0.0)
	track.play(sound, 0.0)
	var alone := _loudness(track.take(1600))
	var ok := _expect(alone > 0.0, "a sound should be heard in the film")
	track.play(sound, 0.0)
	ok = _expect(_loudness(track.take(1600)) < alone * 1.1, "the same sound should not start twice within the cooldown") and ok
	track.take(1600)
	track.play(sound, 0.0)
	ok = _expect(_loudness(track.take(1600)) > alone * 1.7, "it should start again after the cooldown, by the film's time") and ok
	track.take(FilmEncoder.SOUND_RATE)
	ok = _expect(_loudness(track.take(1600)) == 0.0, "half a second of sound should be over") and ok
	track.speak(sound.stream)
	ok = _expect(track.is_speaking(), "a line should be spoken") and ok
	track.take(FilmEncoder.SOUND_RATE)
	ok = _expect(not track.is_speaking(), "and end with its audio") and ok
	track.play_music(sound, 0.0)
	track.take(160)
	var music := _loudness(track.take(160))
	track.play_music(sound, -6.0)
	track.take(160)
	var softer := _loudness(track.take(160))
	ok = _expect(softer < music * 0.6 and softer > music * 0.4, "the same music should go on at its new level") and ok
	track.set_duck(-20.0)
	track.take(160)
	ok = _expect(_loudness(track.take(160)) < music * 0.2, "music should go down under a voice") and ok
	return ok


# Everything the sample plays goes to its film, none of it to the speakers.
func _check_stage_track() -> bool:
	var screenplay := ScreenplayParser.parse(FileAccess.get_file_as_string(SAMPLE))
	var voices := await ScreenplayCasting.gather(screenplay, root.get_node(^"Voice"))
	var stage := StageView.new()
	stage.size = Vector2(screenplay.get_frame_size())
	root.add_child(stage)
	stage.set_process(false)
	stage.open(screenplay, voices)
	stage.play()
	var service := AudioService.instance
	var music_before := service.get_music_id()
	var track := FilmSound.new()
	var loud_seconds := 0
	for second: int in 12:
		var loudest := 0.0
		for frame: int in FPS:
			Sound.set_film(track)
			stage.advance(1.0 / FPS)
			Sound.set_film(null)
			loudest = maxf(loudest, _loudness(track.take(FilmEncoder.SOUND_RATE / FPS)))
		loud_seconds += 1 if loudest > 100.0 else 0
	var ok := _expect(loud_seconds >= 10, "the film's first 12 seconds should have sound, only %d do" % loud_seconds)
	ok = _expect(service.get_music_id() == music_before, "the film's music should not play on the speakers") and ok
	ok = _expect(is_equal_approx(stage.time, 12.0), "only advance() should move the stage") and ok
	stage.free()
	return ok


func _check_names() -> bool:
	var ok := _expect(FilmFiles.make_name("Kẻ giữ cửa ải") == "Kẻ giữ cửa ải", "a Vietnamese title should stay as it is")
	var name := FilmFiles.make_name("a/b:c?\nd. ")
	ok = _expect(name.is_valid_filename() and not name.ends_with("."), "'%s' is not a file name" % name) and ok
	return _expect(FilmFiles.make_name(" .. ") == FilmFiles.NO_NAME, "a title of dots should get a name") and ok


func _check_fades() -> bool:
	var node := Node2D.new()
	var fades := StageFades.new()
	fades.start(node, ^"modulate:a", 0.0, 1.0)
	fades.advance(0.5)
	var ok := _expect(is_equal_approx(node.modulate.a, 0.5), "a fade should be half over")
	fades.start(node, ^"modulate:a", 1.0, 1.0)
	fades.advance(2.0)
	ok = _expect(node.modulate.a == 1.0, "a new fade should take over and end at its goal") and ok
	node.free()
	return ok


func _check_sizes() -> bool:
	var ok := true
	for ratio: StringName in Screenplay.FRAME_SIZES:
		var screenplay := Screenplay.new()
		screenplay.ratio_id = ratio
		for side: int in ExportSheet.SHORT_SIDES:
			var size := FilmExport.get_film_size(screenplay, side)
			ok = _expect(mini(size.x, size.y) == side and size.x % 2 == 0 and size.y % 2 == 0, "%s at %d gives %s" % [ratio, side, size]) and ok
	var wide := Screenplay.new()
	wide.ratio_id = &"ratio.wide"
	ok = _expect(FilmExport.get_film_size(wide, 1080) == Vector2i(1920, 1080), "a wide film should be 1920x1080") and ok
	return ok


# A moving stripe with a tone.
func _check_file(size: Vector2i, frames: int) -> bool:
	var encoder := FilmEncoder.make()
	if encoder == null:
		print("Film: no encoder on this machine, file not tried")
		return _expect(not OS.get_cmdline_user_args().has("--needs-encoder"), "this machine should have an encoder")
	FilmFiles.folder = FOLDER
	encoder.start("Thử phim", size, FPS)
	var image := Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)
	for frame: int in frames:
		image.fill(Color.DARK_SLATE_BLUE)
		image.fill_rect(Rect2i(frame * 4, 100, 60, 300), Color.ORANGE)
		var samples := PackedByteArray()
		samples.resize(FilmEncoder.SOUND_RATE / FPS * 4)
		for index: int in samples.size() / 2:
			samples.encode_s16(index * 2, int(6000.0 * sin(index / 2 * TAU / 100.0)))
		if encoder.problem == "":
			encoder.add_frame(FilmTools.to_i420(image.get_data(), size.x, size.y))
		if encoder.problem == "":
			encoder.add_sound(samples)
	if encoder.problem == "":
		encoder.finish()
	while encoder.is_busy():
		await process_frame
	var ok := _expect(encoder.problem == "", "no film at %s: %s" % [size, encoder.problem])
	var bytes := FileAccess.get_file_as_bytes(encoder.path)
	for box: String in ["ftyp", "moov", "avc1", "mp4a"]:
		ok = _expect(_has(bytes, box), "the file has no '%s'" % box) and ok
	var again := FilmEncoder.make()
	again.start("Thử phim", size, FPS)
	ok = _expect(again.problem == "", "no second film: %s" % again.problem) and ok
	again.cancel()
	var files := DirAccess.get_files_at(FOLDER)
	ok = _expect(files.size() == 1, "a cancelled film should leave nothing: %s" % files) and ok
	for file: String in files:
		DirAccess.remove_absolute(FOLDER.path_join(file))
	DirAccess.remove_absolute(FOLDER)
	FilmFiles.folder = ""
	return ok


static func _has(bytes: PackedByteArray, word: String) -> bool:
	return bytes.hex_encode().contains(word.to_ascii_buffer().hex_encode())


static func _loudness(samples: PackedByteArray) -> float:
	var sum := 0.0
	for index: int in samples.size() / 2:
		sum += absf(samples.decode_s16(index * 2))
	return sum / maxi(samples.size() / 2, 1)


func _expect(condition: bool, message: String) -> bool:
	if not condition:
		push_error(message)
	return condition
