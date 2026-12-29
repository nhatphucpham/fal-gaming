class_name ScreenplayCasting
extends RefCounted
## Gets the voices of a screenplay's lines from a VoiceService: the voice
## and style of each spoken cue as a request, and their audio by cue. A line
## in an ElevenLabs voice, which costs credits, is read by a stand-in until
## somebody buys it; once bought it is used everywhere.
## [codeblock]
## var voices := await ScreenplayCasting.gather(screenplay, Voice)
## stage.open(screenplay, voices)
## [/codeblock]


## The audio of every line that can be voiced now; the rest are left out.
## `on_progress`: func(done: int, count: int), told as line after line is there.
## Only with `buys` are ElevenLabs lines bought, after the person said so.
static func gather(screenplay: Screenplay, service: VoiceService, on_progress := Callable(), buys: bool = false) -> Dictionary[ScreenplayCue, AudioStream]:
	var voices: Dictionary[ScreenplayCue, AudioStream] = {}
	var lines := ask(screenplay, service, buys)
	var done := 0
	for cue: ScreenplayCue in lines:
		if on_progress.is_valid() and not lines[cue].done:
			on_progress.call(done, lines.size())
		var stream := await lines[cue].wait()
		done += 1
		if stream != null:
			voices[cue] = stream
	return voices


## Asks for the voice of every line without waiting: those kept on the device
## are done at once, the rest are on their way.
static func ask(screenplay: Screenplay, service: VoiceService, buys: bool = false) -> Dictionary[ScreenplayCue, VoiceLine]:
	if buys:
		service.resume_buying()
	var lines: Dictionary[ScreenplayCue, VoiceLine] = {}
	for cue: ScreenplayCue in screenplay.get_spoken_cues():
		var request := pick_request(cue, service, buys)
		if request.is_studio():
			lines[cue] = service.buy_line(request.text, request.voice, request.style)
		else:
			lines[cue] = service.get_line(request.text, request.voice, request.style)
	return lines


## What to ask the service for, line by line: [{"key", "body", "is_studio"}],
## for tools that fetch the audio outside the engine.
static func list_requests(screenplay: Screenplay, service: VoiceService, buys: bool = false) -> Array[Dictionary]:
	var requests: Array[Dictionary] = []
	for cue: ScreenplayCue in screenplay.get_spoken_cues():
		var request := pick_request(cue, service, buys)
		requests.append({
			"key": service.cache_key(request.text, request.voice, request.style),
			"body": service.get_request_body(request.text, request.voice, request.style), "is_studio": request.is_studio(),
		})
	return requests


## The ElevenLabs lines not bought yet, each once.
static func list_unbought(screenplay: Screenplay, service: VoiceService) -> Array[VoiceRequest]:
	var unbought: Dictionary[String, VoiceRequest] = {}
	for cue: ScreenplayCue in screenplay.get_spoken_cues():
		var request := pick_request(cue, service, true)
		if request.is_studio() and not service.is_kept(request.text, request.voice, request.style):
			unbought[service.cache_key(request.text, request.voice, request.style)] = request
	return unbought.values()


## About how many characters of the month's allowance the lines take: every
## letter, space and tag counts.
static func count_characters(requests: Array[VoiceRequest]) -> int:
	var count := 0
	for request: VoiceRequest in requests:
		count += VoiceService.normalize(request.text).length()
	return count


## How a line is asked for: as the script has it, or by a stand-in where that
## is an ElevenLabs voice neither bought before nor to be bought now.
static func pick_request(cue: ScreenplayCue, service: VoiceService, buys: bool = false) -> VoiceRequest:
	var request := ScreenplayVoices.make_request(cue)
	if not request.is_studio() or buys or service.is_kept(request.text, request.voice, request.style):
		return request
	return ScreenplayVoices.make_stand_in(cue)
