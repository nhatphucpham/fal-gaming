class_name SoundLoop
extends Node
## The loop playing in the background on one bus, music or the sound of a
## place: one at a time, the one before dying away under the next.
## AudioService has one for each bus.
## [codeblock]
## loop.start(sound, 0.0, 12.5, 1.0)
## loop.end(1.0)
## [/codeblock]

const SILENT_DB: float = -60.0

var id: StringName = &""

var _playing := AudioStreamPlayer.new()
var _leaving := AudioStreamPlayer.new()
## How loud `_playing` is once it is all there.
var _db: float = 0.0
## By player: [loudness from, to, over how many seconds, seconds gone].
var _glides: Dictionary[AudioStreamPlayer, Array] = {}


func _init(bus: StringName) -> void:
	for player: AudioStreamPlayer in [_playing, _leaving]:
		player.bus = bus
		add_child(player)
	set_process(false)


func _exit_tree() -> void:
	for player: AudioStreamPlayer in [_playing, _leaving]:
		player.stop()
		player.stream = null


## Plays `sound` from `from_sec` on, however often it has gone round by then.
## It swells for `rise_sec`, and the one before fades for `fade_sec`.
func start(sound: SoundData, extra_db: float, from_sec: float = 0.0, fade_sec: float = 0.0, rise_sec: float = 0.0) -> void:
	end(fade_sec)
	id = sound.id
	_db = sound.volume_db + extra_db
	_playing.stream = sound.stream
	_playing.volume_db = _db if rise_sec <= 0.0 else SILENT_DB
	_playing.play(wrap_time(sound.stream, from_sec))
	if rise_sec > 0.0:
		_glide(_playing, _db, rise_sec)


## Another loudness for what plays.
func set_loudness(db: float) -> void:
	_db = db
	_forget_glide(_playing)
	_playing.volume_db = db


func end(fade_sec: float = 0.0) -> void:
	id = &""
	_forget_glide(_leaving)
	_leaving.stop()
	if fade_sec <= 0.0 or not _playing.playing:
		_forget_glide(_playing)
		_playing.stop()
		return
	var gone := _playing
	_playing = _leaving
	_leaving = gone
	_glide(_leaving, SILENT_DB, fade_sec)


func is_playing() -> bool:
	return _playing.playing


func set_suspended(is_on: bool) -> void:
	_playing.stream_paused = is_on
	_leaving.stream_paused = is_on
	set_process(not is_on and not _glides.is_empty())


## Where a loop is after `seconds`.
static func wrap_time(stream: AudioStream, seconds: float) -> float:
	var length := stream.get_length()
	return fposmod(seconds, length) if length > 0.0 else 0.0


# --- Fades ---

func _process(delta: float) -> void:
	for player: AudioStreamPlayer in _glides.keys():
		var glide := _glides[player]
		glide[3] += delta
		var share := minf(1.0, glide[3] / glide[2])
		player.volume_db = linear_to_db(lerpf(db_to_linear(glide[0]), db_to_linear(glide[1]), share))
		if share >= 1.0:
			_forget_glide(player)
			if player == _leaving:
				player.stop()


func _glide(player: AudioStreamPlayer, to_db: float, seconds: float) -> void:
	_glides[player] = [player.volume_db, to_db, seconds, 0.0]
	set_process(true)


func _forget_glide(player: AudioStreamPlayer) -> void:
	_glides.erase(player)
	if _glides.is_empty():
		set_process(false)
