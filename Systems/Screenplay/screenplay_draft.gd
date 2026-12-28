class_name ScreenplayDraft
extends RefCounted
## A script being written: its lines, which stay the only truth, seen as a
## cast and scenes of steps that can be added, changed, moved and removed.
## Lines nobody touches (comments and mistakes too) stay as they are.
## Every change is one undo step. Lines are counted from 0 here, from 1 in
## what the parser made.
## [codeblock]
## var draft := ScreenplayDraft.new(source)
## draft.add_line(draft.scenes[0], "Lan cúi chào")
## source = draft.get_text()
## [/codeblock]

signal changed()

const MAX_UNDO: int = 60


## A scene: the lines from its heading up to the next one.
class Scene:
	extends RefCounted
	## Line of "Cảnh:", or -1 for steps before the first one.
	var heading: int = -1
	var cue: ScreenplayCue
	## Its lines with what is written just above the heading.
	var first: int = 0
	var end: int = 0
	var steps: Array[int] = []


var lines: PackedStringArray = []
var play: Screenplay
var scenes: Array[Scene] = []
## Problems by line; the line is not in it when there is none.
var problems: Dictionary[int, String] = {}

var _cues: Dictionary[int, ScreenplayCue] = {}
var _undo: Array[PackedStringArray] = []
var _words := ScreenplayVocabulary.load_default()


func _init(source: String) -> void:
	lines = source.replace("\r", "").split("\n")
	_read()


func get_text() -> String:
	return "\n".join(lines)


## The cue a line makes, or null when it was not understood.
func get_cue(line: int) -> ScreenplayCue:
	return _cues.get(line)


func can_undo() -> bool:
	return not _undo.is_empty()


func undo() -> void:
	if can_undo():
		lines = _undo.pop_back()
		_read()
		changed.emit()


func replace_text(source: String) -> void:
	_change(source.replace("\r", "").split("\n"))


# --- Steps ---

func set_line(line: int, text: String) -> void:
	var next := lines.duplicate()
	next[line] = text
	_change(next)


## Puts a new step after line `after`, or at the scene's end; returns its line.
func add_line(scene: Scene, text: String, after: int = -1) -> int:
	var at := after + 1 if after >= 0 else (scene.steps[-1] + 1 if not scene.steps.is_empty() else maxi(scene.heading + 1, scene.first))
	var next := lines.duplicate()
	next.insert(at, text)
	_change(next)
	return at


func remove_line(line: int) -> void:
	var next := lines.duplicate()
	next.remove_at(line)
	_change(next)


func can_move_step(scene: Scene, line: int, by: int) -> bool:
	var index := scene.steps.find(line) + by
	return index >= 0 and index < scene.steps.size()


## Changes places with the step before (-1) or after (1); returns its new line.
func move_step(scene: Scene, line: int, by: int) -> int:
	if not can_move_step(scene, line, by):
		return line
	var other := scene.steps[scene.steps.find(line) + by]
	var next := lines.duplicate()
	next[line] = lines[other]
	next[other] = lines[line]
	_change(next)
	return other


# --- Scenes ---

## A new scene after `after`, or at the end; returns its place in `scenes`.
func add_scene(text: String, after: Scene = null) -> int:
	var next := lines.duplicate()
	var at := after.end if after != null else next.size()
	while at > 0 and next[at - 1].strip_edges() == "":
		at -= 1
	next.insert(at, "")
	next.insert(at + 1, text)
	if at + 2 < next.size() and next[at + 2].strip_edges() != "":
		next.insert(at + 2, "")
	_change(next)
	for index: int in scenes.size():
		if scenes[index].heading == at + 1:
			return index
	return scenes.size() - 1


func can_move_scene(index: int, by: int) -> bool:
	return index >= 0 and index < scenes.size() and index + by >= 0 and index + by < scenes.size() and scenes[index].heading >= 0 and scenes[index + by].heading >= 0


func move_scene(index: int, by: int) -> void:
	if not can_move_scene(index, by):
		return
	var upper := scenes[mini(index, index + by)]
	var lower := scenes[maxi(index, index + by)]
	var head := lines.slice(0, upper.first)
	_change(head + _spaced(lines.slice(lower.first, lower.end)) + _spaced(lines.slice(upper.first, upper.end)) + lines.slice(lower.end))


## Puts a scene before the one now at `to`, or last when `to` is past the end.
## What comes before the first heading stays first. Returns whether it moved.
func move_scene_to(index: int, to: int) -> bool:
	if index < 0 or index >= scenes.size() or scenes[index].heading < 0 or to == index or to == index + 1 or to < 0 or to > scenes.size() \
			or to < scenes.size() and scenes[to].heading < 0:
		return false
	var scene := scenes[index]
	var block := _spaced(lines.slice(scene.first, scene.end))
	var at := scenes[to].first if to < scenes.size() else lines.size()
	if at > scene.first:
		_change(lines.slice(0, scene.first) + _spaced(lines.slice(scene.end, at)) + block + lines.slice(at))
	else:
		_change(_spaced(lines.slice(0, at)) + block + lines.slice(at, scene.first) + lines.slice(scene.end))
	return true


func copy_scene(index: int) -> void:
	var scene := scenes[index]
	var copied: PackedStringArray = []
	for line: int in range(scene.first, scene.end):
		if not _is_about_the_film(line):
			copied.append(lines[line])
	_change(_spaced(lines.slice(0, scene.end)) + _spaced(copied) + lines.slice(scene.end))


## Characters introduced inside the scene stay.
func remove_scene(index: int) -> void:
	var scene := scenes[index]
	var kept: PackedStringArray = []
	for line: int in range(scene.first, scene.end):
		if _is_about_the_film(line):
			kept.append(lines[line])
	_change(lines.slice(0, scene.first) + kept + lines.slice(scene.end))


# --- The film and its cast ---

## Writes "Tên: ..." and the like where it stands, or on top. Of two such
## lines the last counts, as it does when performed.
func set_setting(command_id: StringName, text: String) -> void:
	for line: int in range(lines.size() - 1, -1, -1):
		if _get_command(line) == command_id:
			set_line(line, text)
			return
	var next := lines.duplicate()
	next.insert(0, text)
	_change(next)


## A new character, below the last one.
func add_actor(text: String) -> void:
	var at := 0
	for line: int in lines.size():
		if _get_command(line) in [&"command.title", &"command.ratio", &"command.pace", &"command.subtitles", &"command.mood_effects", &"command.actor"]:
			at = line + 1
	var next := lines.duplicate()
	next.insert(at, text)
	_change(next)


## Changes a character; under a new name, everywhere it is named.
func set_actor(actor: ScreenplayActor, old_name: String) -> void:
	var next := lines.duplicate()
	var line := play.cast[old_name].line_number - 1
	next[line] = ScreenplayWriter.write_actor(actor, lines[line])
	if actor.name != old_name:
		for used: int in find_lines_with(old_name):
			var cue := _cues[used]
			cue.actor = actor.name if cue.actor == old_name else cue.actor
			cue.target = actor.name if cue.target == old_name else cue.target
			next[used] = ScreenplayWriter.write_cue(cue, lines[used])
	_change(next)


## The steps that name a character.
func find_lines_with(actor_name: String) -> Array[int]:
	var found: Array[int] = []
	for line: int in _cues:
		if _cues[line].actor == actor_name or _cues[line].target == actor_name:
			found.append(line)
	return found


## Makes cues and cast afresh from the lines, after a form that changed
## them was given up.
func read_again() -> void:
	_read()


# --- Reading ---

func _change(next: PackedStringArray) -> void:
	if next == lines:
		return
	_undo.append(lines)
	if _undo.size() > MAX_UNDO:
		_undo.pop_front()
	lines = next
	_read()
	changed.emit()


func _read() -> void:
	play = ScreenplayParser.parse(get_text())
	_cues.clear()
	problems.clear()
	for cue: ScreenplayCue in play.cues:
		_cues[cue.line_number - 1] = cue
	for index: int in play.problems.size():
		var line := play.problem_lines[index] - 1
		if not problems.has(line):
			problems[line] = play.problems[index].trim_prefix("Dòng %d: " % (line + 1))
	_find_scenes()


func _find_scenes() -> void:
	scenes.clear()
	var scene := Scene.new()
	for line: int in lines.size():
		var command := _get_command(line)
		if command == &"command.scene":
			var first := line
			while first > scene.heading + 1 and _is_remark(first - 1) and not scene.steps.has(first - 1):
				first -= 1
			_close(scene, first)
			scene = Scene.new()
			scene.heading = line
			scene.first = first
			scene.cue = _cues.get(line)
		elif not _is_remark(line) and not _is_about_the_film(line):
			scene.steps.append(line)
	_close(scene, lines.size())


func _close(scene: Scene, end: int) -> void:
	scene.end = end
	if scene.heading >= 0 or not scene.steps.is_empty():
		scenes.append(scene)


func _is_remark(line: int) -> bool:
	var text := lines[line].strip_edges()
	return text == "" or text.begins_with(ScreenplayParser.COMMENT_MARK)


func _is_about_the_film(line: int) -> bool:
	return _get_command(line) in [&"command.title", &"command.ratio", &"command.pace", &"command.subtitles", &"command.mood_effects", &"command.actor"]


# What the line sets, or "" for a step: only what is not a cue.
func _get_command(line: int) -> StringName:
	# Read as ScreenplayParser reads it.
	var text := ScreenplayParser.strip_mark(lines[line].replace("\u00a0", " ").replace("：", ":"))
	if not text.contains(":") or _is_remark(line):
		return &""
	if _cues.has(line):
		return &"command.scene" if _cues[line].kind == ScreenplayCue.SCENE else &""
	var command: StringName = _words.match_start(_words.commands, text).get("id", &"")
	if command == &"command.actor":
		return &"" if lines[line].strip_edges().begins_with(ScreenplayParser.WITH_PREVIOUS_MARK) else command
	# A character may be called "Tên Cướp".
	if play.cast.keys().any(func(actor_name: String) -> bool: return ScreenplayVocabulary.starts_with_words(ScreenplayVocabulary.fold(text), ScreenplayVocabulary.fold(actor_name))):
		return &""
	return command if command in [&"command.title", &"command.ratio", &"command.pace", &"command.subtitles", &"command.mood_effects", &"command.scene"] else &""


static func _spaced(block: PackedStringArray) -> PackedStringArray:
	var out := block.duplicate()
	if out.is_empty() or out[-1].strip_edges() != "":
		out.append("")
	return out
