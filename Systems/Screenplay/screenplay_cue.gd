class_name ScreenplayCue
extends RefCounted
## One thing that happens in a screenplay: a line said, an action, a new
## scene, a camera move, an effect, a sound, a pause. The parser fills what
## the script says; StageTimeline adds when it happens and where the
## actors stand.

const SAY: StringName = &"cue.say"
const NARRATE: StringName = &"cue.narrate"
const ACT: StringName = &"cue.act"
const SCENE: StringName = &"cue.scene"
const MUSIC: StringName = &"cue.music"
## The sound of a place, under everything else until it is changed.
const AMBIENCE: StringName = &"cue.ambience"
const LOOPS: Array[StringName] = [MUSIC, AMBIENCE]
const CAMERA: StringName = &"cue.camera"
const EFFECT: StringName = &"cue.effect"
const SOUND: StringName = &"cue.sound"
const WAIT: StringName = &"cue.wait"
const CARD: StringName = &"cue.card"
const CROWD: StringName = &"cue.crowd"
const PROP: StringName = &"cue.prop"
## Ways of a prop cue: hold it out, play it, hold it up; and back to how it
## is carried.
const USE_PROP: StringName = &"way.use"
const REST_PROP: StringName = &"way.rest"

var kind: StringName = WAIT
## The line of the script it comes from, from 1.
var line_number: int = 0
## Starts together with the cue before it (a line starting with "+").
var is_with_previous: bool = false
## How long after the beginning of that cue ("+1.5"), in seconds.
var delay: float = 0.0
## Who does it, and to whom (actor names); empty for none.
var actor: String = ""
var target: String = ""
## What: an action, shot, effect, sound, music, ambience or place id.
var id: StringName = &""
## The place's time of day and weather (scene cues).
var time_id: StringName = &"time.day"
var weather_id: StringName = &"weather.clear"
## A camera cue: from where it looks, how it moves, that it cuts instead of
## easing there, how much closer than usual, and how far beside (hundredths
## of the frame, right and down). `asked_seconds` is how long the move takes.
var angle_id: StringName = &""
var move_id: StringName = &""
var is_cut: bool = false
var zoom: float = 1.0
var shift := Vector2.ZERO
## Of an effect; NO_COLOR for its own.
var color := ScreenplayActor.NO_COLOR
## Of a crowd: how many, 0 for as many as there are, and who; empty for the
## same people. `id` is what they do.
var count: int = 0
var crowd_id: StringName = &""
## Of a prop: that it is one more or goes away (empty: it is put there), how
## `target` carries it (empty: as such a thing is carried) and what it is put
## on. A camera cue has the prop it looks at in `prop_id`, an action what is
## climbed.
var way_id: StringName = &""
var hold_id: StringName = &""
var prop_id: StringName = &""
## `skill`: the tactics skill whose look the action uses.
var skill_id: StringName = &""
## What a palm's force or a chant is made of; empty for bare force.
var element_id: StringName = &""
var spot_id: StringName = &""
## The exact place the script asks for ("chỗ -30"), in stage units from the
## middle; NAN for none. It wins over `spot_id`, which then only says from
## which side somebody comes.
var asked_x: float = NAN
## What is said or shown; a scene's own name, which only the writer sees.
var text: String = ""
## Of a line; of an action the face the script asks for, neutral for none.
var mood_id: StringName = &"mood.neutral"
var voice: String = ""
var voice_style: VoiceStyle
## The ids of the tones asked for, with commas: ScreenplayLineMemory keeps no
## arrays.
var voice_tones: String = ""
## Seconds the script asks for; below 0 the cue's own length.
var asked_seconds: float = -1.0
## How loud a sound or music is.
var level_id: StringName = &"level.normal"
## How the film goes over to this scene.
var transition_id: StringName = &"transition.fade"

# Set by StageTimeline.
var start: float = 0.0
var seconds: float = 0.0
## When each blow lands, from the cue's start.
var impacts := PackedFloat32Array()
## When a sword wave leaves the sword.
var launch_sec: float = 0.0
## Where the actor goes, in stage units.
var from_x: float = 0.0
var to_x: float = 0.0
## Where it stands afterwards (a step back after a blow).
var rest_x: float = 0.0
## Seconds of walking or running at the cue's beginning.
var move_seconds: float = 0.0
## A long walk that goes on into the next cue, or comes out of the one before,
## without a stop.
var goes_on: bool = false
var came_on: bool = false
## The next thing this actor does, at once, is to leave the stage.
var is_last: bool = false
## Where the middle of the stage is by then: long walks take it along.
var origin_x: float = 0.0
## Where the prop stands that is climbed, and which; whether it stands there
## without having been asked for.
var climbed_id: StringName = &""
var climbed_x: float = 0.0
var brings_prop: bool = false
## Who sits down at a table or on a stool of the scene: the way they look, 0
## for nobody; where the table and the stool then stand, NAN for none; and
## from where that is drawn up. `brings`: [prop id, x] of what has to stand
## there from the scene's beginning for that.
var seat_way: float = 0.0
var table_x: float = NAN
var stool_x: float = NAN
var stool_from: float = NAN
var brings: Array[Array] = []
## The horse that is got on or down from, and who the actor is afterwards.
var horse_name: String = ""
var becomes: ScreenplayActor
var is_running: bool = false
var is_sprinting: bool = false
var is_skipping: bool = false
## How it goes, when that is neither a walk nor a run.
var gait_id: StringName = &""
## Where the thing is that it does something to; NAN for none.
var deed_x: float = NAN
## The target was on guard: the blow clashes instead of hurting.
var is_blocked: bool = false
## The target got out of the way: blows before this, from the cue's start,
## miss.
var missed_until: float = 0.0
## When the actor breaks the move off to be on guard again, from the cue's
## start; 0 when it is shown to its end.
var guard_sec: float = 0.0
## How the script says the target takes the last blow (an action of
## StageActions.STRUCK), empty when it is up to the stage.
var answer_id: StringName = &""


## Whether it goes on until another of its kind begins.
func is_loop() -> bool:
	return LOOPS.has(kind)


## Forgets what StageTimeline set, so that it can plan the cue again.
func clear_plan() -> void:
	start = 0.0
	seconds = 0.0
	impacts.clear()
	launch_sec = 0.0
	from_x = 0.0
	to_x = 0.0
	rest_x = 0.0
	move_seconds = 0.0
	goes_on = false
	came_on = false
	is_last = false
	origin_x = 0.0
	climbed_id = &""
	climbed_x = 0.0
	brings_prop = false
	seat_way = 0.0
	table_x = NAN
	stool_x = NAN
	stool_from = NAN
	brings.clear()
	horse_name = ""
	becomes = null
	is_running = false
	is_sprinting = false
	is_skipping = false
	gait_id = &""
	deed_x = NAN
	is_blocked = false
	missed_until = 0.0
	guard_sec = 0.0
	answer_id = &""


func get_end() -> float:
	return start + seconds
