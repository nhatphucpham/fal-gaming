class_name StageAudio
extends Node
## The sound of the stage: voices on the Voice bus, effects, music and the
## sound of the place through Sound, and those two turned down while someone
## speaks.

const VOICE_BUS: StringName = &"Voice"
## How far each loop goes down under a voice, and how long that takes.
const DUCK_DB: Dictionary[StringName, float] = {AudioService.MUSIC_BUS: -11.0, AudioService.AMBIENCE_BUS: -5.0}
const DUCK_SEC: float = 0.37
## A script's loops give way to one another this gently. Music begins as it
## was made to; the sound of a place swells.
const FADE_SEC: float = 1.2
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
	&"act.fall": &"death", &"act.die": &"death", &"act.petrify": &"petrify", &"act.thaw": &"ice_crack", &"act.gather": &"skill_cast", &"act.palm": &"skill_cast", &"act.chant": &"epiphany", &"act.rage": &"skill_cast",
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
## 1 while everything is turned down.
var _duck: float = 0.0
## The loudness of the buses before.
var _bus_db: Dictionary[StringName, float] = {}
## What the script asked for last, by bus.
var _loops: Dictionary[StringName, Loop] = {}


## Music, or the sound of a place.
class Loop extends RefCounted:
	## Empty for none.
	var id: StringName = &""
	var level_id: StringName = &"level.normal"
	## The film's time when it began.
	var since: float = 0.0
	## Of one that ended: how long it is still heard.
	var fading_sec: float = 0.0


func _ready() -> void:
	_voice.bus = VOICE_BUS
	add_child(_voice)
	for bus: StringName in DUCK_DB:
		_bus_db[bus] = AudioServer.get_bus_volume_db(AudioServer.get_bus_index(bus))


func _exit_tree() -> void:
	stop()
	_voice.stream = null
	for bus: StringName in _bus_db:
		AudioServer.set_bus_volume_db(AudioServer.get_bus_index(bus), _bus_db[bus])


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


## The loop of `bus` from now on, `now` being the film's time; an empty id
## ends it. The one before fades for `fade_sec`.
func play_loop(bus: StringName, id: StringName, level_id: StringName, now: float, fade_sec: float = FADE_SEC) -> void:
	set_loop(bus, id, level_id, now)
	_loops[bus].fading_sec = fade_sec
	Sound.play_loop(bus, id, LEVELS_DB[level_id], now - _loops[bus].since, fade_sec, fade_sec if bus == AudioService.AMBIENCE_BUS else 0.0)


## The same before a jump, for set_paused() to begin with.
func set_loop(bus: StringName, id: StringName, level_id: StringName, now: float) -> void:
	if not _loops.has(bus):
		_loops[bus] = Loop.new()
	var loop := _loops[bus]
	if loop.id != id:
		loop.id = id
		loop.since = now
	loop.level_id = level_id


func get_loop_id(bus: StringName) -> StringName:
	return _loops[bus].id if _loops.has(bus) else &""


## Lets the loops die away with the picture.
func end_loops(now: float, fade_sec: float) -> void:
	for bus: StringName in _loops:
		if _loops[bus].id != &"":
			play_loop(bus, &"", &"level.normal", now, fade_sec)


func play_sound(sound_id: StringName, level_id: StringName) -> void:
	Sound.play(sound_id, LEVELS_DB[level_id])


## Holds the voice and silences the loops, which go on afterwards from where
## they are at `now`, the film's time.
func set_paused(is_paused: bool, now: float) -> void:
	_voice.stream_paused = is_paused
	if not is_paused and _voice_from >= 0.0:
		_voice.play(_voice_from)
		_voice_from = -1.0
	for bus: StringName in _loops:
		var loop := _loops[bus]
		if loop.id != &"" or is_paused:
			Sound.play_loop(bus, &"" if is_paused else loop.id, LEVELS_DB[loop.level_id], now - loop.since)
	_forget_ended(INF if is_paused else 0.0)


## Ends the voice and the stage's own loops (never another screen's).
func stop() -> void:
	_voice_from = -1.0
	if Sound.get_film() != null:
		Sound.get_film().speak(null)
	_voice.stop()
	_voice.stream_paused = false
	for bus: StringName in _loops:
		Sound.play_loop(bus, &"")
	_loops.clear()


func advance(delta: float) -> void:
	_forget_ended(delta)
	var goal := 1.0 if is_speaking() else 0.0
	if _duck == goal:
		return
	_duck = move_toward(_duck, goal, delta / DUCK_SEC)
	for bus: StringName in DUCK_DB:
		if Sound.get_film() != null:
			Sound.get_film().set_duck(bus, DUCK_DB[bus] * _duck)
		else:
			AudioServer.set_bus_volume_db(AudioServer.get_bus_index(bus), _bus_db[bus] + DUCK_DB[bus] * _duck)


# Once a loop has died away its bus may be another screen's.
func _forget_ended(delta: float) -> void:
	for bus: StringName in _loops.keys():
		if _loops[bus].id == &"":
			_loops[bus].fading_sec -= delta
			if _loops[bus].fading_sec <= 0.0:
				_loops.erase(bus)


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
