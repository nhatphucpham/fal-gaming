class_name OwnSounds
extends RefCounted
## The user's own sound files: music, sounds of a place and short sounds.
## Each is kept as `user://sounds/<kind>/<name>.<ext>`, and its name is the
## word a script calls it by. A file is read when it is first heard.
## [codeblock]
## OwnSounds.load_all()
## var name := OwnSounds.suggest_name(OwnSounds.MUSIC, "C:/Trăng khuyết.mp3")
## var problem := OwnSounds.keep(OwnSounds.MUSIC, name, "C:/Trăng khuyết.mp3")
## [/codeblock]

const MUSIC: StringName = &"music"
const AMBIENCE: StringName = &"ambience"
const SOUND: StringName = &"sound"
## Kind: the word a script's line begins with.
const LEADS: Dictionary[StringName, String] = {MUSIC: "Nhạc", AMBIENCE: "Âm thanh nền", SOUND: "Âm thanh"}
const EXTENSIONS: Array[String] = ["mp3", "ogg", "wav"]
const MAX_BYTES: int = 200 * 1024 * 1024
const MAX_NAME_LENGTH: int = 40
const TAKEN_FORMAT: String = "Đã có \"%s\" rồi, đặt tên khác."
## Files Windows keeps for itself, whatever their extension.
const RESERVED: Array[String] = ["con", "prn", "aux", "nul"]
## About as loud as the app's own of that kind.
const LOUDNESS_DB: Dictionary[StringName, float] = {MUSIC: -22.0, AMBIENCE: -24.0, SOUND: -18.0}
const MOST_GAIN_DB: float = 12.0
## How a file's loudness is found: from this many pieces of it.
const PROBES: int = 24
const PROBE_FRAMES: int = 4096

## Where they are kept; a test has a place of its own.
static var folder: String = "user://sounds"

## Files that are kept but could not be used at the start, and why, in
## Vietnamese. They stay where they are.
static var left_out: Array[String] = []

static var _entries: Dictionary[StringName, Entry] = {}


class Entry:
	extends RefCounted
	var id: StringName
	var kind: StringName
	var name: String
	var path: String
	## Null until it is first heard.
	var sound: SoundData


## Finds those kept, once at the start. Their names go before those a newer
## version of the app brings.
static func load_all() -> void:
	left_out.clear()
	for id: StringName in _entries.keys():
		_leave(id)
	for kind: StringName in LEADS:
		var place := folder.path_join(kind)
		if not DirAccess.dir_exists_absolute(place):
			continue
		var files := DirAccess.get_files_at(place)
		files.sort()
		for file: String in files:
			if not is_sound_file(file):
				continue
			var name := file.get_basename()
			var owner: Variant = ScreenplayVocabulary.load_default().find(_get_table(kind), name)
			var is_taken := owner != null and _entries.has(owner)
			var problem := TAKEN_FORMAT % name if is_taken else _find_misreading(kind, name)
			if problem != "":
				push_warning("Audio: %s is left out: %s" % [file, problem])
				left_out.append("%s: %s" % [file, problem])
				continue
			_enter(kind, name, place.path_join(file))


static func list_entries(kind: StringName = &"") -> Array[Entry]:
	var found: Array[Entry] = []
	for entry: Entry in _entries.values():
		if kind == &"" or entry.kind == kind:
			found.append(entry)
	return found


static func has(id: StringName) -> bool:
	return _entries.has(id)


## The sound with this id, ready to play; null for none.
static func find(id: StringName) -> SoundData:
	if not _entries.has(id):
		return null
	var entry := _entries[id]
	if entry.sound == null:
		var stream := read(entry.path, entry.kind != SOUND)
		if stream == null:
			push_warning("Audio: cannot read %s" % entry.path)
			return null
		entry.sound = make_sound(entry.kind, stream)
		entry.sound.id = id
	return entry.sound


## `stream` at the loudness the app's own sounds of that kind have.
static func make_sound(kind: StringName, stream: AudioStream) -> SoundData:
	var sound := SoundData.new()
	sound.stream = stream
	sound.is_music = kind == MUSIC
	sound.volume_db = minf(MOST_GAIN_DB, LOUDNESS_DB[kind] - measure_db(stream))
	return sound


static func is_sound_file(path: String) -> bool:
	return EXTENSIONS.has(path.get_extension().to_lower())


## The sound in a file, or null when it is none Godot can play.
static func read(path: String, is_loop: bool) -> AudioStream:
	var stream: AudioStream
	match path.get_extension().to_lower():
		"mp3":
			var mp3 := AudioStreamMP3.load_from_file(path)
			if mp3 != null:
				mp3.loop = is_loop
			stream = mp3
		"ogg":
			var ogg := AudioStreamOggVorbis.load_from_file(path)
			if ogg != null:
				ogg.loop = is_loop
			stream = ogg
		"wav":
			var wav := AudioStreamWAV.load_from_file(path)
			if wav != null and is_loop:
				wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
				wav.loop_begin = 0
				wav.loop_end = roundi(wav.get_length() * wav.mix_rate)
			stream = wav
	return stream if stream != null and stream.get_length() > 0.0 else null


## How loud a stream is where it is not quiet, in dB below full scale.
static func measure_db(stream: AudioStream) -> float:
	var playback := stream.instantiate_playback()
	var powers: Array[float] = []
	for index: int in PROBES:
		playback.start(stream.get_length() * (index + 0.5) / PROBES)
		var power := 0.0
		for frame: Vector2 in playback.mix_audio(1.0, PROBE_FRAMES):
			power += frame.length_squared() / 2.0
		powers.append(power / PROBE_FRAMES)
	playback.stop()
	# The louder half, so that a long quiet beginning does not count.
	powers.sort()
	var loud := powers.slice(PROBES / 2)
	return linear_to_db(maxf(1e-4, sqrt(loud.reduce(func(sum: float, power: float) -> float: return sum + power, 0.0) / loud.size())))


## A name for a new file that a script can use and nothing else has.
static func suggest_name(kind: StringName, path: String, taken: Array[String] = []) -> String:
	var name := clean_name(path.get_file().get_basename())
	if name == "" or RESERVED.has(name):
		name = ("%s %s" % ["nhạc" if kind == MUSIC else "tiếng", name]).strip_edges()
	var free := name
	var number := 2
	while number < 100 and (taken.has(ScreenplayVocabulary.fold(free)) or find_problem(kind, free) != ""):
		free = "%s %d" % [name, number]
		number += 1
	return free


## Only letters, digits and single spaces: marks mean something in a script.
static func clean_name(text: String) -> String:
	var clean := ""
	for letter: String in text.to_lower():
		var code := letter.unicode_at(0)
		var is_letter := letter != letter.to_upper() or letter.is_valid_int() or code >= 0x300 and code < 0x370 or code >= 0x3040
		clean += letter if is_letter else " "
	return " ".join(clean.split(" ", false)).left(MAX_NAME_LENGTH).strip_edges()


## Why a script cannot call a sound of this kind so, in Vietnamese; "" if it
## can.
static func find_problem(kind: StringName, name: String) -> String:
	if name == "":
		return "Cần đặt tên."
	if ScreenplayVocabulary.load_default().find(_get_table(kind), name) != null:
		return TAKEN_FORMAT % name
	return _find_misreading(kind, name)


static func _find_misreading(kind: StringName, name: String) -> String:
	if name != clean_name(name) or RESERVED.has(name):
		return "Tên \"%s\" chỉ được có chữ, số và dấu cách, dài tối đa %d chữ." % [name, MAX_NAME_LENGTH]
	var words := ScreenplayVocabulary.load_default()
	# Whether the grammar takes a part of it for something else ("mưa 5 giây").
	var trial: StringName = &"own.trial"
	words.add_words(_get_table(kind), trial, [name])
	var play := ScreenplayParser.parse("%s: %s" % [LEADS[kind], name])
	words.remove_words(_get_table(kind), trial)
	return "" if play.is_valid() and play.cues[0].id == trial else "Kịch bản không hiểu tên \"%s\", đặt tên khác." % name


## Copies a file in; from now on every film can use it. Returns what went
## wrong, in Vietnamese, or "".
static func keep(kind: StringName, name: String, from_path: String) -> String:
	var problem := find_problem(kind, name)
	if problem != "":
		return problem
	var file := from_path.get_file()
	var source := FileAccess.open(from_path, FileAccess.READ)
	if source == null:
		return "Không mở được tệp \"%s\"." % file
	if source.get_length() > MAX_BYTES:
		return "Tệp \"%s\" lớn quá %d MB." % [file, MAX_BYTES / 1048576]
	source.close()
	if read(from_path, false) == null:
		return "Không đọc được \"%s\". Chỉ dùng được MP3, OGG (Vorbis) và WAV." % file
	var place := folder.path_join(kind)
	DirAccess.make_dir_recursive_absolute(place)
	var path := place.path_join("%s.%s" % [name, from_path.get_extension().to_lower()])
	var error := DirAccess.copy_absolute(from_path, path)
	if error != OK:
		push_warning("Audio: cannot write %s: %s" % [path, error_string(error)])
		return "Không ghi được \"%s\" vào máy, xem lại ổ đĩa." % name
	_enter(kind, name, path)
	return ""


## Out of the app, its file to the system's bin. False when that fails.
static func remove(id: StringName) -> bool:
	var path := ProjectSettings.globalize_path(_entries[id].path)
	if OS.move_to_trash(path) != OK and DirAccess.rename_absolute(path, path + ".old") != OK:
		push_warning("Audio: cannot remove %s" % path)
		return false
	_leave(id)
	return true


static func _enter(kind: StringName, name: String, path: String) -> void:
	var entry := Entry.new()
	entry.id = StringName("own.%s.%s" % [kind, ScreenplayVocabulary.fold(name).replace(" ", "_")])
	entry.kind = kind
	entry.name = name
	entry.path = path
	_entries[entry.id] = entry
	ScreenplayVocabulary.load_default().add_words(_get_table(kind), entry.id, [name])


static func _leave(id: StringName) -> void:
	ScreenplayVocabulary.load_default().remove_words(_get_table(_entries[id].kind), id)
	_entries.erase(id)


static func _get_table(kind: StringName) -> Dictionary[String, StringName]:
	var words := ScreenplayVocabulary.load_default()
	match kind:
		MUSIC:
			return words.musics
		AMBIENCE:
			return words.ambiences
	return words.sounds
