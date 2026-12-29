class_name FilmSound
extends RefCounted
## The sound track of a film being made. While AudioService.film is set to
## one, everything the stage plays comes here instead of the speakers, and
## take() mixes it by the film's own time, however fast the film is made.
## Loudness follows the live buses, then GAIN_DB.
## [codeblock]
## Sound.set_film(sound)
## stage.advance(1.0 / 30.0)
## Sound.set_film(null)
## encoder.add_sound(sound.take(1600))
## [/codeblock]

const SFX_BUS: StringName = AudioService.SFX_BUS
const VOICE_BUS: StringName = &"Voice"
## Brings a film to about the loudness videos have on phones (-16 LUFS).
const GAIN_DB: float = 4.5


## One sound that is playing.
class Part extends RefCounted:
	## Empty for the voice.
	var id: StringName = &""
	var playback: AudioStreamPlayback
	var gain: float = 1.0
	## Its gain at the end of the last take(), to glide from.
	var last_gain: float = 1.0
	## Dies away and is dropped.
	var is_ending: bool = false
	## How much of it is heard while it swells or fades, and how fast that
	## changes; 0 for at once.
	var share: float = 1.0
	var share_per_sec: float = 0.0


## The loop of one bus.
class Loop extends RefCounted:
	var part: Part
	var db: float = 0.0
	var duck_db: float = 0.0


var _effects: Array[Part] = []
var _loops: Dictionary[StringName, Loop] = {}
var _voice: Part
var _ending: Array[Part] = []
## Samples mixed so far.
var _taken: int = 0
var _last_played: Dictionary[StringName, int] = {}


func play(sound: SoundData, extra_db: float) -> void:
	var now := _taken * 1000 / FilmEncoder.SOUND_RATE
	if now - _last_played.get(sound.id, -AudioService.COOLDOWN_MSEC) < AudioService.COOLDOWN_MSEC:
		return
	if _effects.filter(func(part: Part) -> bool: return part.id == sound.id).size() >= AudioService.MAX_VOICES_PER_ID:
		return
	_last_played[sound.id] = now
	var part := _begin(sound.stream, sound.volume_db + extra_db + _get_bus_db(SFX_BUS))
	part.id = sound.id
	_effects.append(part)


## Starts the loop of a bus of AudioService.LOOP_DB at `from_sec`; one that
## already plays goes on, at its new level. Null ends it. The one before fades
## over `fade_sec`, the new one swells over `rise_sec`.
func play_loop(bus: StringName, sound: SoundData, extra_db: float, from_sec: float = 0.0, fade_sec: float = 0.0, rise_sec: float = 0.0) -> void:
	if not _loops.has(bus):
		_loops[bus] = Loop.new()
	var loop := _loops[bus]
	if sound != null:
		# Not the bus's own level: a preview may have left it turned down.
		loop.db = sound.volume_db + extra_db + AudioService.LOOP_DB[bus]
		if loop.part != null and loop.part.id == sound.id:
			return
	_end(loop.part, fade_sec)
	loop.part = null
	if sound == null:
		return
	loop.part = _begin(sound.stream, loop.db + loop.duck_db, SoundLoop.wrap_time(sound.stream, from_sec))
	loop.part.id = sound.id
	if rise_sec > 0.0:
		loop.part.share = 0.0
		loop.part.last_gain = 0.0
		loop.part.share_per_sec = 1.0 / rise_sec


## Turns the loop of a bus down under a voice.
func set_duck(bus: StringName, db: float) -> void:
	if not _loops.has(bus):
		_loops[bus] = Loop.new()
	_loops[bus].duck_db = db


## Says a line; null ends the one being said.
func speak(stream: AudioStream) -> void:
	_end(_voice)
	_voice = _begin(stream, _get_bus_db(VOICE_BUS)) if stream != null else null


func is_speaking() -> bool:
	return _voice != null and _voice.playback.is_playing()


## The next `frames` samples of the film as 16-bit stereo.
func take(frames: int) -> PackedByteArray:
	var parts: Array[Part] = _effects + _ending
	for loop: Loop in _loops.values():
		if loop.part != null:
			loop.part.gain = db_to_linear(loop.db + loop.duck_db + GAIN_DB)
			parts.append(loop.part)
	if _voice != null:
		parts.append(_voice)
	# Streams mix at the speakers' rate; this turns it into the film's.
	var scale := AudioServer.get_mix_rate() / FilmEncoder.SOUND_RATE
	var pieces: Array[PackedVector2Array] = []
	var from := PackedFloat32Array()
	var to := PackedFloat32Array()
	for part: Part in parts:
		pieces.append(part.playback.mix_audio(scale, frames) if part.playback.is_playing() else PackedVector2Array())
		from.append(part.last_gain)
		var goal := 0.0 if part.is_ending else 1.0
		part.share = move_toward(part.share, goal, part.share_per_sec * frames / FilmEncoder.SOUND_RATE) if part.share_per_sec > 0.0 else goal
		part.last_gain = part.gain * part.share
		to.append(part.last_gain)
	_taken += frames
	_ending = _ending.filter(func(part: Part) -> bool: return part.share > 0.0 and part.playback.is_playing())
	_effects = _effects.filter(func(part: Part) -> bool: return part.playback.is_playing())
	return FilmTools.mix(pieces, from, to, frames)


func _begin(stream: AudioStream, db: float, from_sec: float = 0.0) -> Part:
	var part := Part.new()
	part.playback = stream.instantiate_playback()
	part.playback.start(from_sec)
	part.gain = db_to_linear(db + GAIN_DB)
	part.last_gain = part.gain
	return part


func _end(part: Part, fade_sec: float = 0.0) -> void:
	if part != null:
		part.is_ending = true
		part.share_per_sec = 1.0 / fade_sec if fade_sec > 0.0 else 0.0
		_ending.append(part)


static func _get_bus_db(bus: StringName) -> float:
	var index := AudioServer.get_bus_index(bus)
	return AudioServer.get_bus_volume_db(index) if index >= 0 else 0.0
