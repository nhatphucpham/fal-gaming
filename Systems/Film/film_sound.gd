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
	## Fades out over the next take() and is dropped.
	var is_ending: bool = false


var _effects: Array[Part] = []
var _music: Part
var _music_db: float = 0.0
var _voice: Part
var _ending: Array[Part] = []
var _duck_db: float = 0.0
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


## Starts a music loop; one that already plays goes on, at its new level.
## Null ends the music.
func play_music(sound: SoundData, extra_db: float) -> void:
	if sound != null:
		# Not the bus's own level: a preview may have left it turned down.
		_music_db = sound.volume_db + extra_db + AudioService.MUSIC_DB
		if _music != null and _music.id == sound.id:
			return
	_end(_music)
	_music = null
	if sound == null:
		return
	_music = _begin(sound.stream, _music_db + _duck_db)
	_music.id = sound.id


## Turns the music down under a voice.
func set_duck(db: float) -> void:
	_duck_db = db


## Says a line; null ends the one being said.
func speak(stream: AudioStream) -> void:
	_end(_voice)
	_voice = _begin(stream, _get_bus_db(VOICE_BUS)) if stream != null else null


func is_speaking() -> bool:
	return _voice != null and _voice.playback.is_playing()


## The next `frames` samples of the film as 16-bit stereo.
func take(frames: int) -> PackedByteArray:
	if _music != null:
		_music.gain = db_to_linear(_music_db + _duck_db + GAIN_DB)
	var parts: Array[Part] = _effects + _ending
	for part: Part in [_music, _voice]:
		if part != null:
			parts.append(part)
	# Streams mix at the speakers' rate; this turns it into the film's.
	var scale := AudioServer.get_mix_rate() / FilmEncoder.SOUND_RATE
	var pieces: Array[PackedVector2Array] = []
	var from := PackedFloat32Array()
	var to := PackedFloat32Array()
	for part: Part in parts:
		pieces.append(part.playback.mix_audio(scale, frames) if part.playback.is_playing() else PackedVector2Array())
		from.append(part.last_gain)
		to.append(0.0 if part.is_ending else part.gain)
		part.last_gain = part.gain
	_taken += frames
	_ending.clear()
	_effects = _effects.filter(func(part: Part) -> bool: return part.playback.is_playing())
	return FilmTools.mix(pieces, from, to, frames)


func _begin(stream: AudioStream, db: float) -> Part:
	var part := Part.new()
	part.playback = stream.instantiate_playback()
	part.playback.start()
	part.gain = db_to_linear(db + GAIN_DB)
	part.last_gain = part.gain
	return part


func _end(part: Part) -> void:
	if part != null:
		part.is_ending = true
		_ending.append(part)


static func _get_bus_db(bus: StringName) -> float:
	var index := AudioServer.get_bus_index(bus)
	return AudioServer.get_bus_volume_db(index) if index >= 0 else 0.0
