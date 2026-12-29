class_name StageAudio
extends Node
## The sound of the stage: voices on the Voice bus, effects and music
## through Sound, and the music turned down while someone speaks.

const VOICE_BUS: StringName = &"Voice"
const MUSIC_BUS: StringName = &"Music"
const DUCK_DB: float = -11.0
const DUCK_PER_SEC: float = 30.0
## Whoever vanishes does so without a sound: no fx.dissolve, no fx.ashes here.
const EFFECT_SOUNDS: Dictionary[StringName, StringName] = {
	&"fx.lightning": &"thunder", &"fx.fire": &"fire_whoosh", &"fx.explosion": &"boom", &"fx.ice": &"ice_crack", &"fx.sparks": &"clash", &"fx.aura": &"skill_cast",
	&"fx.dark_aura": &"petrify", &"fx.sigil": &"epiphany", &"fx.heal": &"site_heal", &"fx.shockwave": &"boom", &"fx.slash": &"swing", &"fx.shake": &"boom",
	&"fx.campfire": &"fire_whoosh", &"fx.fire_trail": &"fire_whoosh", &"fx.orb": &"spell", &"fx.barrier": &"spell",
	&"fx.palm": &"spell", &"fx.heaven": &"thunder", &"fx.sword_wave": &"swing", &"fx.hit": &"hit_heavy", &"fx.wound": &"hit_heavy", &"fx.quake": &"boom", &"fx.root_grab": &"boom", &"fx.glint": &"sword_draw", &"fx.impact_frame": &"hit_heavy",
	&"fx.whip_pan": &"swing", &"fx.ink": &"wind_gust", &"fx.memory": &"bell", &"fx.danger": &"heartbeat",
	&"fx.eyes_beast": &"skill_cast", &"fx.eyes_demon": &"skill_cast", &"fx.eyes_fire": &"skill_cast", &"fx.eyes_trigrams": &"epiphany",
	&"fx.eyes_blossom": &"epiphany", &"fx.eyes_magic": &"spell", &"fx.eyes_soulless": &"petrify",
}
## No act.vanish either, for the same reason.
const ACTION_SOUNDS: Dictionary[StringName, StringName] = {
	&"act.fall": &"death", &"act.petrify": &"petrify", &"act.thaw": &"ice_crack", &"act.gather": &"skill_cast", &"act.palm": &"skill_cast", &"act.chant": &"epiphany", &"act.rage": &"skill_cast",
	&"act.raise": &"sword_draw", &"act.sword_wave": &"sword_draw", &"act.block": &"sword_draw", &"act.parry": &"sword_draw", &"act.hit": &"hit_heavy", &"act.hit_face": &"hit_heavy", &"act.hit_belly": &"hit_heavy", &"act.hit_back": &"hit_heavy", &"act.knocked_back": &"hit_heavy", &"act.dodge": &"swing", &"act.jump": &"swing", &"act.appear": &"spell",
}

## Added to a sound's own loudness by how loud the script wants it.
const LEVELS_DB: Dictionary[StringName, float] = {&"level.soft": -10.0, &"level.normal": 0.0, &"level.loud": 5.0}

## While the stage jumps, voices are remembered but not heard.
var is_jumping: bool = false

var _voice := AudioStreamPlayer.new()
## Where the voice goes on once unpaused, after a jump into a line; below 0
## it plays from where it is.
var _voice_from: float = -1.0
var _music_bus: int = -1
var _music_db: float = 0.0
var _duck: float = 0.0
## The music the script asked for last; empty for none.
var _music_id: StringName = &""
var _music_level_id: StringName = &"level.normal"


func _ready() -> void:
	_voice.bus = VOICE_BUS
	add_child(_voice)
	_music_bus = AudioServer.get_bus_index(MUSIC_BUS)
	if _music_bus >= 0:
		_music_db = AudioServer.get_bus_volume_db(_music_bus)


func _exit_tree() -> void:
	stop()
	_voice.stream = null
	if _music_bus >= 0:
		AudioServer.set_bus_volume_db(_music_bus, _music_db)


func speak(stream: AudioStream) -> void:
	_voice_from = -1.0
	if Sound.get_film() != null:
		Sound.get_film().speak(stream)
		return
	_voice.stream = stream
	if stream != null and not is_jumping:
		_voice.play()


## After a jump: the voice said now is `seconds` in, and waits to go on.
func hold_voice_at(seconds: float) -> void:
	_voice.stop()
	_voice_from = seconds if _voice.stream != null and seconds < _voice.stream.get_length() else -1.0


func is_speaking() -> bool:
	return Sound.get_film().is_speaking() if Sound.get_film() != null else _voice.playing


func play_music(music_id: StringName, level_id: StringName = &"level.normal") -> void:
	_music_id = music_id
	_music_level_id = level_id
	Sound.play_music(music_id, LEVELS_DB[level_id])


func play_sound(sound_id: StringName, level_id: StringName) -> void:
	Sound.play(sound_id, LEVELS_DB[level_id])


## Holds the voice and silences the music, which starts over afterwards.
func set_paused(is_paused: bool) -> void:
	_voice.stream_paused = is_paused
	if not is_paused and _voice_from >= 0.0:
		_voice.play(_voice_from)
		_voice_from = -1.0
	if _music_id != &"":
		Sound.play_music(&"" if is_paused else _music_id, LEVELS_DB[_music_level_id])


## Ends the voice and the stage's own music (never another screen's).
func stop() -> void:
	_voice_from = -1.0
	if Sound.get_film() != null:
		Sound.get_film().speak(null)
	_voice.stop()
	_voice.stream_paused = false
	if _music_id != &"":
		play_music(&"")


func advance(delta: float) -> void:
	var to_db := DUCK_DB if is_speaking() else 0.0
	if _duck == to_db:
		return
	_duck = move_toward(_duck, to_db, DUCK_PER_SEC * delta)
	if Sound.get_film() != null:
		Sound.get_film().set_duck(_duck)
	elif _music_bus >= 0:
		AudioServer.set_bus_volume_db(_music_bus, _music_db + _duck)


func play_for_effect(effect_id: StringName) -> void:
	if EFFECT_SOUNDS.has(effect_id):
		Sound.play(EFFECT_SOUNDS[effect_id])


## An animal is heard through BeastVoices instead, but for the blow it takes.
func play_for_action(action_id: StringName, actor: ScreenplayActor) -> void:
	if actor.is_beast() and action_id != &"act.hit" and BeastVoices.find_sound(action_id, actor) != &"":
		return
	if ACTION_SOUNDS.has(action_id):
		Sound.play(ACTION_SOUNDS[action_id])


## The cry of an animal that is struck.
func play_hurt(actor: ScreenplayActor) -> void:
	var sound_id := BeastVoices.find_hurt(actor)
	if sound_id != &"":
		Sound.play(sound_id)
