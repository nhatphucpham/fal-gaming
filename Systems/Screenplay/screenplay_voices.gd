class_name ScreenplayVoices
extends RefCounted
## How a mood and an actor's tone of voice turn into a VoiceStyle for the
## TTS service: [speed factor, pitch semitones, volume, effort] per mood,
## added to the tones of the actor.

const NARRATOR_VOICE: String = "Thiện Minh"
const MOODS: Dictionary[StringName, Array] = {
	&"mood.happy": [1.05, 1.0, 1.0, 0.0], &"mood.angry": [1.1, 0.0, 1.2, 1.2], &"mood.sad": [0.88, -1.0, 0.9, 0.0],
	&"mood.fear": [1.12, 1.0, 0.95, 0.4], &"mood.surprise": [1.1, 1.5, 1.1, 0.6], &"mood.cold": [0.94, -1.0, 1.0, 0.0],
	&"mood.smirk": [0.95, 0.5, 1.0, 0.0], &"mood.hurt": [0.85, -0.5, 0.85, 0.3], &"mood.shout": [1.05, 0.0, 1.3, 2.0],
	&"mood.whisper": [0.92, 0.0, 0.7, 0.0], &"mood.shock": [1.08, 1.5, 1.0, 0.6], &"mood.grief": [0.82, -0.5, 0.95, 0.5],
	&"mood.laugh": [1.08, 1.0, 1.1, 0.5], &"mood.gentle": [0.94, 0.3, 0.9, 0.0], &"mood.moved": [0.88, 0.3, 0.9, 0.2],
	&"mood.proud": [0.96, 0.3, 1.05, 0.2], &"mood.playful": [1.07, 1.0, 1.0, 0.0], &"mood.hate": [0.92, -1.0, 1.1, 1.2],
	&"mood.disgust": [0.95, -0.5, 1.0, 0.4], &"mood.resolve": [0.97, -0.5, 1.1, 0.5], &"mood.doubt": [0.93, 0.0, 0.95, 0.0],
	&"mood.think": [0.88, -0.5, 0.9, 0.0], &"mood.dazed": [0.92, 0.7, 0.95, 0.0], &"mood.worry": [1.04, 0.4, 0.92, 0.1],
	&"mood.panic": [1.16, 1.5, 1.15, 1.0], &"mood.shy": [0.95, 0.7, 0.82, 0.0], &"mood.regret": [0.86, -0.8, 0.88, 0.1],
	&"mood.tired": [0.83, -0.8, 0.85, 0.0],
}
const TONES: Dictionary[StringName, Array] = {
	&"tone.low": [1.0, -3.0], &"tone.high": [1.0, 2.5], &"tone.slow": [0.85, 0.0], &"tone.fast": [1.2, 0.0], &"tone.old": [0.88, -2.0],
}


static func make_style(mood_id: StringName, tones: Array[StringName]) -> VoiceStyle:
	var mood: Array = MOODS.get(mood_id, [1.0, 0.0, 1.0, 0.0])
	var speed: float = mood[0]
	var pitch: float = mood[1]
	for tone_id: StringName in tones:
		speed *= TONES[tone_id][0]
		pitch += TONES[tone_id][1]
	return VoiceStyle.create(speed, pitch, mood[2], mood[3])
