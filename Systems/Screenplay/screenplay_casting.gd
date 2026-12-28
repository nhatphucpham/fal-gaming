class_name ScreenplayCasting
extends RefCounted
## Gets the voices of a screenplay's lines from a VoiceService: the voice
## and style of each spoken cue as a request, and their audio by cue.
## [codeblock]
## var voices := await ScreenplayCasting.gather(screenplay, Voice)
## stage.open(screenplay, voices)
## [/codeblock]


## The audio of every line that can be voiced now; the rest are left out.
static func gather(screenplay: Screenplay, service: VoiceService) -> Dictionary[ScreenplayCue, AudioStream]:
	var voices: Dictionary[ScreenplayCue, AudioStream] = {}
	var lines := ask(screenplay, service)
	for cue: ScreenplayCue in lines:
		var stream := await lines[cue].wait()
		if stream != null:
			voices[cue] = stream
	return voices


## Asks for the voice of every line without waiting: those kept on the device
## are done at once, the rest are on their way.
static func ask(screenplay: Screenplay, service: VoiceService) -> Dictionary[ScreenplayCue, VoiceLine]:
	var lines: Dictionary[ScreenplayCue, VoiceLine] = {}
	for cue: ScreenplayCue in screenplay.get_spoken_cues():
		lines[cue] = service.get_line(cue.text, cue.voice, cue.voice_style)
	return lines


## What to ask the service for, line by line: [{"key", "body"}], for tools
## that fetch the audio outside the engine.
static func list_requests(screenplay: Screenplay, service: VoiceService) -> Array[Dictionary]:
	var requests: Array[Dictionary] = []
	for cue: ScreenplayCue in screenplay.get_spoken_cues():
		requests.append({"key": service.cache_key(cue.text, cue.voice, cue.voice_style), "body": service.get_request_body(cue.text, cue.voice, cue.voice_style)})
	return requests
