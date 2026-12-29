class_name StepForm
extends StudioForm
## Everything a step of a scene, or a scene's heading, can say, as fields.
## The stage above plays the step with the characters it names.
## [codeblock]
## var form := StepForm.new(cue, line, draft.play.cast, "Cảnh: làng quê")
## form.done.connect(func(text: String) -> void: draft.set_line(index, text))
## [/codeblock]

const TITLES: Dictionary[StringName, String] = {
	ScreenplayCue.SAY: "STUDIO_STEP_SAY", ScreenplayCue.ACT: "STUDIO_STEP_ACT", ScreenplayCue.NARRATE: "STUDIO_STEP_NARRATE",
	ScreenplayCue.CAMERA: "STUDIO_STEP_CAMERA", ScreenplayCue.EFFECT: "STUDIO_STEP_EFFECT", ScreenplayCue.CROWD: "STUDIO_STEP_CROWD", ScreenplayCue.PROP: "STUDIO_STEP_PROP", ScreenplayCue.SOUND: "STUDIO_STEP_SOUND",
	ScreenplayCue.MUSIC: "STUDIO_STEP_MUSIC", ScreenplayCue.AMBIENCE: "STUDIO_STEP_AMBIENCE", ScreenplayCue.CARD: "STUDIO_STEP_CARD", ScreenplayCue.WAIT: "STUDIO_STEP_WAIT", ScreenplayCue.SCENE: "STUDIO_PLACE",
}
## What a new step of each kind begins with.
const FIRST_IDS: Dictionary[StringName, StringName] = {
	ScreenplayCue.ACT: &"act.enter", ScreenplayCue.CAMERA: &"shot.close", ScreenplayCue.EFFECT: &"fx.lightning", ScreenplayCue.CROWD: &"crowd.wander", ScreenplayCue.PROP: &"prop.lute", ScreenplayCue.SOUND: &"wind_gust",
	ScreenplayCue.MUSIC: &"music_prep", ScreenplayCue.AMBIENCE: &"amb_wind", ScreenplayCue.SCENE: &"place.village",
}

var cue: ScreenplayCue

var _original: String
var _cast: Dictionary[String, ScreenplayActor]
var _heading: String


## `heading` is the "Cảnh:" line the step belongs to; `original` the step's
## own line, "" for a new one.
func _init(edited: ScreenplayCue, original: String, cast: Dictionary[String, ScreenplayActor], heading: String) -> void:
	cue = edited
	_original = original
	_cast = cast
	_heading = heading
	super(TITLES[cue.kind], StepFields.new(cue, cast))


## A new step; `actor` is who most likely does it.
static func make_cue(kind: StringName, actor: String) -> ScreenplayCue:
	var made := ScreenplayCue.new()
	made.kind = kind
	made.id = FIRST_IDS.get(kind, &"")
	if kind == ScreenplayCue.SAY or kind == ScreenplayCue.ACT:
		made.actor = actor
	if kind == ScreenplayCue.WAIT:
		made.asked_seconds = 1.0
	return made


func _write() -> String:
	return ScreenplayWriter.write_cue(cue, _original)


# The cast, the place, whoever the step needs, and the step.
func _get_preview(line: String) -> String:
	var script: Array[String] = []
	for actor_name: String in _cast:
		script.append(ScreenplayWriter.write_actor(_cast[actor_name]))
	script.append(line if cue.kind == ScreenplayCue.SCENE else (_heading if _heading != "" else "Cảnh: đường đất"))
	var present: Array[String] = []
	for actor_name: String in [cue.actor, cue.target]:
		if actor_name != "" and not (actor_name == cue.actor and _comes_in()):
			present.append(actor_name)
	if present.is_empty() and cue.actor == "" and not _cast.is_empty():
		present.append(_cast.keys()[0])
	if cue.id != &"act.stand":
		for actor_name: String in present:
			script.append("%s đứng sẵn" % actor_name)
	if cue.kind != ScreenplayCue.SCENE:
		# After the scene has faded in, and long enough to be seen.
		script.append(ScreenplayParser.strip_mark(line))
	script.append("Chờ: 1")
	return "\n".join(script)


func _comes_in() -> bool:
	return cue.kind == ScreenplayCue.ACT and (StageActions.get_move(cue.id) == StageActions.Move.ENTER or cue.id == &"act.appear")
