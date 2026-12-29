class_name FilmVoices
extends RefCounted
## The voices of the open film. Those kept on the device are there at once;
## the rest are made line by line from the first one on, only a few asked for
## at a time, so that a changed script never waits behind lines it lost.
## [codeblock]
## voices.changed.connect(func() -> void: stage.take_voices(voices.pick()))
## voices.follow(screenplay, Voice)
## stage.open(screenplay, voices.pick())
## [/codeblock]

## A line got its voice, or will not get one. Never from within follow().
signal changed()

## NONE is for whatever is not a line of the film.
enum State { NONE, WAITING, MAKING, READY, SILENT }

## Told by a service that is there but had no time: asked once more, last.
const BUSY_ERRORS: Array[String] = ["timeout", "http_429", "http_500"]

var _service: VoiceService
## Lines that sound the same share a key, and with it a voice.
var _keys: Dictionary[ScreenplayCue, String] = {}
var _requests: Dictionary[String, VoiceRequest] = {}
var _states: Dictionary[String, State] = {}
var _streams: Dictionary[String, AudioStream] = {}
## Still to be asked for, in the order of the script.
var _queue: Array[String] = []
## Asked for; some perhaps for a script of before.
var _asked: Dictionary[String, VoiceLine] = {}
var _asked_again: Dictionary[String, bool] = {}


## Turns to the lines of `play`, keeping the voices they share with the script
## before. Without a `service` they are silent.
func follow(play: Screenplay, service: VoiceService) -> void:
	var before := _streams
	# Looked for on the device already; get_line() looks again.
	var missing := _states
	clear()
	_service = service
	for cue: ScreenplayCue in play.get_spoken_cues():
		var request := ScreenplayCasting.pick_request(cue, service) if service != null else null
		var key := service.cache_key(request.text, request.voice, request.style) if service != null else ""
		_keys[cue] = key
		if _requests.has(key):
			continue
		_requests[key] = request
		_states[key] = State.SILENT
		if service == null:
			continue
		var stream: AudioStream = before.get(key)
		if stream == null and not missing.has(key):
			stream = service.get_kept_line(request.text, request.voice, request.style)
		if stream != null:
			_streams[key] = stream
			_states[key] = State.READY
		elif _asked.has(key):
			_states[key] = State.MAKING
		else:
			_states[key] = State.WAITING
			_queue.append(key)
	_ask()


## No film: nothing more is asked for.
func clear() -> void:
	_keys.clear()
	_requests.clear()
	_states = {}
	_streams = {}
	_queue.clear()
	_asked_again.clear()


func get_state(cue: ScreenplayCue) -> State:
	return _states[_keys[cue]] if _keys.has(cue) else State.NONE


## The voices there are by now.
func pick() -> Dictionary[ScreenplayCue, AudioStream]:
	var picked: Dictionary[ScreenplayCue, AudioStream] = {}
	for cue: ScreenplayCue in _keys:
		if _streams.has(_keys[cue]):
			picked[cue] = _streams[_keys[cue]]
	return picked


func count_lines() -> int:
	return _keys.size()


func count_ready() -> int:
	return _keys.values().filter(func(key: String) -> bool: return _streams.has(key)).size()


## Whether voices are still to come.
func is_making() -> bool:
	return _states.values().any(func(state: State) -> bool: return state == State.WAITING or state == State.MAKING)


func _ask() -> void:
	while not _queue.is_empty() and _asked.size() < maxi(1, _service.max_parallel):
		var key: String = _queue.pop_front()
		var request := _requests[key]
		var line := _service.get_line(request.text, request.voice, request.style)
		if line.done:
			_settle(key, line)
			continue
		_asked[key] = line
		_states[key] = State.MAKING
		line.finished.connect(_on_finished.bind(key), CONNECT_ONE_SHOT)


func _on_finished(_stream: AudioStream, key: String) -> void:
	var line := _asked[key]
	_asked.erase(key)
	if _states.has(key):
		_settle(key, line)
	_ask()
	changed.emit()


func _settle(key: String, line: VoiceLine) -> void:
	if line.stream != null:
		_streams[key] = line.stream
		_states[key] = State.READY
	elif BUSY_ERRORS.has(line.error) and not _asked_again.has(key):
		_asked_again[key] = true
		_states[key] = State.WAITING
		_queue.append(key)
	else:
		_states[key] = State.SILENT
