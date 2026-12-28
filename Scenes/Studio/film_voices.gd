class_name FilmVoices
extends RefCounted
## The voices gathered for a film, by the line that is spoken, so that a
## script changed on the timeline is shown at once with the voices it has.
## [codeblock]
## voices.keep(source, play, gathered)
## if voices.know(changed, changed_play): stage.open(changed_play, voices.pick(changed, changed_play))
## [/codeblock]

## Null for a line that could not be voiced.
var _streams: Dictionary[String, AudioStream] = {}
## All a voice depends on besides its line.
var _cast: Array[String] = []


## With `is_whole` false the other voices are still on their way.
func keep(source: String, play: Screenplay, gathered: Dictionary[ScreenplayCue, AudioStream], is_whole: bool = true) -> void:
	_cast = _describe_cast(play)
	_streams.clear()
	var lines := source.split("\n")
	for cue: ScreenplayCue in play.get_spoken_cues():
		if is_whole or gathered.has(cue):
			_streams[_get_key(lines, cue)] = gathered.get(cue)


## Whether every line of a script was gathered, for the same cast.
func know(source: String, play: Screenplay) -> bool:
	var lines := source.split("\n")
	return play.is_valid() and _describe_cast(play) == _cast and play.get_spoken_cues().all(func(cue: ScreenplayCue) -> bool: return _streams.has(_get_key(lines, cue)))


func pick(source: String, play: Screenplay) -> Dictionary[ScreenplayCue, AudioStream]:
	var picked: Dictionary[ScreenplayCue, AudioStream] = {}
	var lines := source.split("\n")
	for cue: ScreenplayCue in play.get_spoken_cues():
		var stream: AudioStream = _streams.get(_get_key(lines, cue))
		if stream != null:
			picked[cue] = stream
	return picked


static func _get_key(lines: PackedStringArray, cue: ScreenplayCue) -> String:
	return ScreenplayParser.strip_mark(lines[cue.line_number - 1])


static func _describe_cast(play: Screenplay) -> Array[String]:
	var described: Array[String] = []
	for actor: ScreenplayActor in play.cast.values():
		described.append(ScreenplayWriter.write_actor(actor))
	described.sort()
	return described
