class_name ScreenplayVoices
extends RefCounted
## How a mood and an actor's tone of voice turn into a VoiceStyle for the
## TTS service: [speed factor, pitch semitones, volume, effort] per mood,
## added to the tones of the actor. An ElevenLabs voice acts the mood itself,
## told by a tag before the line.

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

## The tag that tells an ElevenLabs voice a mood; the rest go without one, for
## it knows only a few.
const MOOD_TAGS: Dictionary[StringName, String] = {
	&"mood.happy": "excited", &"mood.angry": "angry", &"mood.sad": "sad", &"mood.surprise": "excited", &"mood.smirk": "sarcastic",
	&"mood.whisper": "whispers", &"mood.grief": "crying", &"mood.laugh": "laughs", &"mood.moved": "crying", &"mood.playful": "excited",
	&"mood.hate": "angry", &"mood.regret": "sad", &"mood.tired": "sighs",
}
## Who reads for an ElevenLabs voice until its line is bought.
const STAND_INS: Dictionary[String, String] = {
	"Thảo Vy-emotions": "Thùy Dung", "Gia Huy-emotions": "Hải Đăng", "Thu Hà-emotions": "Ngọc Huyền", "Ông Tư-emotions": "Ông Cụ", "Bà Thơm-emotions": "Bà Cụ",
}


## A spoken cue as the script has it.
static func make_request(cue: ScreenplayCue) -> VoiceRequest:
	var text := VoiceTags.fit_words(cue.text, cue.voice)
	if not VoiceTags.is_studio_voice(cue.voice):
		return VoiceRequest.new(text, cue.voice, cue.voice_style)
	if MOOD_TAGS.has(cue.mood_id) and not VoiceTags.has_studio_word(text):
		text = "[%s] %s" % [MOOD_TAGS[cue.mood_id], text]
	# Its own acting, not ours: only the tones, and the effort of a shout.
	var tones: Array[StringName] = []
	tones.assign(cue.voice_tones.split(",", false))
	var style := make_style(&"mood.neutral", tones)
	if cue.mood_id == &"mood.shout":
		style.effort = VoiceStyle.EFFORT_MAX
	return VoiceRequest.new(text, cue.voice, style)


## The same without ElevenLabs voices.
static func make_stand_in(cue: ScreenplayCue) -> VoiceRequest:
	var voice := name_stand_in(cue.voice)
	return VoiceRequest.new(VoiceTags.fit_words(cue.text, voice, name_stand_in), voice, cue.voice_style)


## Any other voice stands for itself.
static func name_stand_in(voice: String) -> String:
	return STAND_INS.get(voice, VoiceService.SERVER_DEFAULT_VOICE) if VoiceTags.is_studio_voice(voice) else voice


static func make_style(mood_id: StringName, tones: Array[StringName]) -> VoiceStyle:
	var mood: Array = MOODS.get(mood_id, [1.0, 0.0, 1.0, 0.0])
	var speed: float = mood[0]
	var pitch: float = mood[1]
	for tone_id: StringName in tones:
		speed *= TONES[tone_id][0]
		pitch += TONES[tone_id][1]
	return VoiceStyle.create(speed, pitch, mood[2], mood[3])
