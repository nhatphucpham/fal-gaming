class_name VoiceRequest
extends RefCounted
## What to ask [VoiceService] for: words, who says them and how.
## [codeblock]
## var request := VoiceRequest.new("Ai đấy?", "Mai Anh")
## Voice.get_line(request.text, request.voice, request.style)
## [/codeblock]

var text: String
var voice: String
var style: VoiceStyle


func _init(words: String, voice_name: String, how: VoiceStyle = null) -> void:
	text = words
	voice = voice_name
	style = how


## Whether an ElevenLabs voice reads any of it, which costs credits.
func is_studio() -> bool:
	return VoiceTags.is_studio_line(text, voice)
