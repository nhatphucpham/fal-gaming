class_name FilmOutline
extends RefCounted
## A film's scenes with their names and times, read once from the planned
## StageTimeline for the pages that list or draw them.

## One scene. `line` is what StageView.seek_scene() takes.
class Scene:
	extends RefCounted
	var name: String
	var line: int
	var start: float
	var end: float


var scenes: Array[Scene] = []


func _init(plan: StageTimeline) -> void:
	var words := ScreenplayVocabulary.load_default()
	for cue: ScreenplayCue in plan.cues:
		var is_scene := cue.kind == ScreenplayCue.SCENE
		# A title card or some music may come before the first scene.
		if not is_scene and not scenes.is_empty():
			continue
		var scene := Scene.new()
		scene.line = cue.line_number
		scene.start = cue.start
		if is_scene:
			scene.name = cue.text if cue.text != "" else str(words.places.find_key(cue.id))
			_close_last(cue.start)
		else:
			scene.name = TranslationServer.translate(&"STUDIO_BEFORE_SCENES")
		scenes.append(scene)
	_close_last(plan.total_seconds)


## Which scene plays at `time`; -1 in an empty film.
func find_at(time: float) -> int:
	for index: int in range(scenes.size() - 1, -1, -1):
		if time >= scenes[index].start:
			return index
	return -1 if scenes.is_empty() else 0


static func as_clock(seconds: float) -> String:
	return "%d:%02d" % [int(seconds) / 60, int(seconds) % 60]


# What came before the first scene and took no time is no scene.
func _close_last(end: float) -> void:
	if scenes.is_empty():
		return
	scenes[-1].end = end
	if end <= scenes[-1].start:
		scenes.pop_back()
