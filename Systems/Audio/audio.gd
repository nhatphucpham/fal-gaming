class_name AudioService
extends Node
## The app's sound, as the autoload `Audio`: sound effects by id from a
## pool of players on the Sfx bus, one loop of music on the Music bus and one
## of a place's sound on the Ambience bus, and the mute switch saved in the
## settings. Presentation code reaches it through
## Sound's static calls.
## On the web nothing plays until the first user gesture ([method unlock]),
## and nothing here ever waits for audio. See Docs/systems/audio.md.
## [codeblock]
## Sound.play(&"spell")        # from presentation code
## Audio.set_muted(true)        # the autoload itself
## [/codeblock]

const BANK_PATH: String = "res://Data/Audio/sounds.tres"
const MUSIC_BUS: StringName = &"Music"
const SFX_BUS: StringName = &"Sfx"
const AMBIENCE_BUS: StringName = &"Ambience"
const POOL_SIZE: int = 8
## The same id plays again only after this long.
const COOLDOWN_MSEC: int = 40
## At most this many voices of one id at once.
const MAX_VOICES_PER_ID: int = 4
const SFX_DB: float = -3.0
## The buses with a loop in the background, and their loudness.
const LOOP_DB: Dictionary[StringName, float] = {MUSIC_BUS: -10.0, AMBIENCE_BUS: -12.0}

## The service in the tree (the autoload), for Sound's static calls; null
## when none is (a --script run without autoloads).
static var instance: AudioService


## A loop somebody wants to hear.
class LoopRequest extends RefCounted:
	var id: StringName
	var extra_db: float
	var from_sec: float
	var asked_msec: int



## False on the web until the first gesture; true elsewhere.
var is_unlocked: bool = true
## True with no sound device (headless runs and CI): nothing is started, so
## quitting mid-sound leaves no playback behind. Ids are still checked.
var is_silent: bool = false
## The milliseconds the cooldown is measured in; tests hold it still.
var clock_msec: Callable = Time.get_ticks_msec
## While set, everything played goes into this film's sound track and none
## of it to the speakers (FilmExport sets it around each step of its stage).
var film: FilmSound

var _bank: SoundBank
var _players: Array[AudioStreamPlayer] = []
## The id each pool player plays (or last played).
var _player_ids: Array[StringName] = []
var _loops: Dictionary[StringName, SoundLoop] = {}
## What is asked for on each bus, heard or not, while there is anything.
var _asked: Dictionary[StringName, LoopRequest] = {}
var _last_played_msec: Dictionary[StringName, int] = {}
var _warned_ids: Dictionary[StringName, bool] = {}
var _is_muted: bool = false
var _is_suspended: bool = false


func _enter_tree() -> void:
	instance = self


func _exit_tree() -> void:
	if instance == self:
		instance = null
	# Let go of every stream, so quitting while sounds play leaks nothing.
	for player: AudioStreamPlayer in _players:
		player.stop()
		player.stream = null


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for bus: StringName in LOOP_DB:
		_ensure_bus(bus, LOOP_DB[bus])
		_loops[bus] = SoundLoop.new(bus)
		add_child(_loops[bus])
	_ensure_bus(SFX_BUS, SFX_DB)
	for index: int in POOL_SIZE:
		var player := AudioStreamPlayer.new()
		player.bus = SFX_BUS
		add_child(player)
		_players.append(player)
		_player_ids.append(&"")
	if _bank == null and ResourceLoader.exists(BANK_PATH):
		_bank = load(BANK_PATH) as SoundBank
	is_unlocked = not OS.has_feature("web")
	# Movie Maker mode also mixes on the dummy driver, into the film.
	is_silent = AudioServer.get_driver_name() == "Dummy" and not OS.has_feature("movie")
	set_muted(AppSettings.load_muted())


## Uses another bank (tests).
func set_bank(bank: SoundBank) -> void:
	_bank = bank


## Called on the first user gesture (the first tap): from then on
## sounds play; on the web the browser allows audio only after one.
func unlock() -> void:
	if is_unlocked:
		return
	is_unlocked = true
	_start_asked()


## Plays a sound effect. An unknown id warns once and plays nothing; the
## same id is skipped within COOLDOWN_MSEC and past MAX_VOICES_PER_ID.
## `extra_db` is added to the sound's own loudness.
func play(id: StringName, extra_db: float = 0.0) -> void:
	var sound := _find(id)
	if film != null:
		if sound != null:
			film.play(sound, extra_db)
		return
	if sound == null or not is_unlocked or _is_muted or is_silent or _is_suspended:
		return
	var now: int = clock_msec.call()
	if now - _last_played_msec.get(id, -COOLDOWN_MSEC) < COOLDOWN_MSEC or count_voices(id) >= MAX_VOICES_PER_ID:
		return
	_last_played_msec[id] = now
	var index := _free_player_index()
	var player := _players[index]
	player.stream = sound.stream
	player.volume_db = sound.volume_db + extra_db
	_player_ids[index] = id
	player.play()


## Starts a music loop at once (keeps playing when it is already the one); an
## empty id stops the music.
func play_music(id: StringName, extra_db: float = 0.0) -> void:
	play_loop(MUSIC_BUS, id, extra_db)


## Starts the one loop of `bus` (one of LOOP_DB) at `from_sec`, or stops it
## with an empty id. The one before fades over `fade_sec`, the new one swells
## over `rise_sec`. What already plays goes on, at its new loudness.
func play_loop(bus: StringName, id: StringName, extra_db: float = 0.0, from_sec: float = 0.0, fade_sec: float = 0.0, rise_sec: float = 0.0) -> void:
	var sound := _find(id) if id != &"" else null
	if film != null:
		film.play_loop(bus, sound, extra_db, from_sec, fade_sec, rise_sec)
		return
	var loop := _loops[bus]
	if id == &"":
		_asked.erase(bus)
		loop.end(fade_sec)
		return
	var asked := LoopRequest.new()
	asked.id = id
	asked.extra_db = extra_db
	asked.from_sec = from_sec
	asked.asked_msec = Time.get_ticks_msec()
	_asked[bus] = asked
	if sound == null:
		loop.end(fade_sec)
	elif loop.id == id and loop.is_playing():
		loop.set_loudness(sound.volume_db + extra_db)
	elif is_unlocked and not _is_muted and not is_silent:
		loop.start(sound, extra_db, from_sec, fade_sec, rise_sec)
		loop.set_suspended(_is_suspended)
	else:
		loop.end()


func set_muted(muted: bool) -> void:
	_is_muted = muted
	AudioServer.set_bus_mute(0, muted or _is_suspended)
	if muted:
		for player: AudioStreamPlayer in _players:
			player.stop()
		for loop: SoundLoop in _loops.values():
			loop.end()
	else:
		_start_asked()


func is_muted() -> bool:
	return _is_muted


## Holds every sound where it is while the app is hidden (AppLifecycle):
## the Master bus goes silent and the players pause; false resumes them
## and gives the bus back the player's own mute. This node always
## processes, so the tree's pause alone would not stop it.
func set_suspended(suspended: bool) -> void:
	_is_suspended = suspended
	AudioServer.set_bus_mute(0, suspended or _is_muted)
	for player: AudioStreamPlayer in _players:
		player.stream_paused = suspended
	for loop: SoundLoop in _loops.values():
		loop.set_suspended(suspended)


func is_suspended() -> bool:
	return _is_suspended


## Flips mute and saves it in the settings.
func toggle_muted() -> bool:
	set_muted(not _is_muted)
	AppSettings.save_muted(_is_muted)
	return _is_muted


## Voices of `id` playing now.
func count_voices(id: StringName) -> int:
	var count := 0
	for index: int in _players.size():
		count += 1 if _player_ids[index] == id and _players[index].playing else 0
	return count


func get_music_id() -> StringName:
	return get_loop_id(MUSIC_BUS)


## The loop asked for on this bus, or an empty id.
func get_loop_id(bus: StringName) -> StringName:
	return _asked[bus].id if _asked.has(bus) else &""


# After the first gesture, or once no longer muted: from where they would be.
func _start_asked() -> void:
	for bus: StringName in _asked:
		var asked := _asked[bus]
		play_loop(bus, asked.id, asked.extra_db, asked.from_sec + (Time.get_ticks_msec() - asked.asked_msec) / 1000.0)


func _find(id: StringName) -> SoundData:
	var sound := _bank.get_sound(id) if _bank != null else null
	if sound == null:
		sound = OwnSounds.find(id)
	if sound == null and not _warned_ids.has(id):
		_warned_ids[id] = true
		push_warning("Audio: unknown sound id '%s'" % id)
	return sound


# A player that is not playing, else the one that started first (index
# order among busy ones is the start order closely enough for effects).
func _free_player_index() -> int:
	var oldest := 0
	var oldest_position := -1.0
	for index: int in _players.size():
		if not _players[index].playing:
			return index
		var position := _players[index].get_playback_position()
		if position > oldest_position:
			oldest = index
			oldest_position = position
	return oldest


func _ensure_bus(bus_name: StringName, volume_db: float) -> void:
	if AudioServer.get_bus_index(bus_name) >= 0:
		return
	AudioServer.add_bus()
	var index := AudioServer.bus_count - 1
	AudioServer.set_bus_name(index, bus_name)
	AudioServer.set_bus_send(index, &"Master")
	AudioServer.set_bus_volume_db(index, volume_db)
