class_name ScreenplayLineMemory
extends RefCounted
## What lines of a script were read as before. The studio reads a whole
## script again at every change of one line; all the others are the same cue
## as last time, which takes a tenth as long to make as to read. Only for
## lines that are one cue and depend on nothing but the cast.
## [codeblock]
## var memory := ScreenplayLineMemory.open(cast_lines, words)
## var cue := memory.recall(raw)
## if cue == null: memory.keep(raw, read(raw))
## [/codeblock]

## Of casts, the latest: the open film and what is written meanwhile.
const MAX_KEPT: int = 4
## Lines of one cast; then it begins afresh.
const MAX_LINES: int = 4000

static var _kept: Dictionary[String, ScreenplayLineMemory] = {}
## A cue nothing was said of, and all that may be said of one.
static var _blank := ScreenplayCue.new()
static var _fields: Array[StringName] = []

## By line: the fields that are not a blank cue's, each before its value.
var _cues: Dictionary[String, Array] = {}


## The memory of everything written under this cast. Another one after the
## words of the vocabulary have changed.
static func open(cast_lines: PackedStringArray, words: ScreenplayVocabulary) -> ScreenplayLineMemory:
	var key := "%d\n%s" % [words.revision, "\n".join(cast_lines)]
	var memory: ScreenplayLineMemory = _kept.get(key)
	if memory == null:
		memory = ScreenplayLineMemory.new()
	# The one used last is the last to go.
	_kept.erase(key)
	_kept[key] = memory
	if _kept.size() > MAX_KEPT:
		_kept.erase(_kept.keys()[0])
	return memory


## Every line is read again, as in a new program.
static func forget() -> void:
	_kept.clear()


## A new cue as `raw` was read before, but for the number of its line; null
## when it was not.
func recall(raw: String) -> ScreenplayCue:
	if not _cues.has(raw):
		return null
	var cue := ScreenplayCue.new()
	var told := _cues[raw]
	for index: int in range(0, told.size(), 2):
		cue.set(told[index], told[index + 1])
	return cue


## `cue` as it was read, before StageTimeline has planned it.
func keep(raw: String, cue: ScreenplayCue) -> void:
	if _cues.size() >= MAX_LINES:
		_cues.clear()
	if _fields.is_empty():
		for property: Dictionary in cue.get_script().get_script_property_list():
			# Of arrays there are only those StageTimeline fills.
			if property["usage"] & PROPERTY_USAGE_SCRIPT_VARIABLE and property["type"] < TYPE_ARRAY:
				_fields.append(property["name"])
	var told: Array = []
	for field: StringName in _fields:
		var value: Variant = cue.get(field)
		if value != _blank.get(field):
			told.append(field)
			told.append(value)
	_cues[raw] = told
