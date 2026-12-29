class_name Screenplay
extends RefCounted
## A parsed script: its title, frame shape, cast and cues in order, plus
## the problems found while reading it. Made by ScreenplayParser.

## Frame size in design pixels by ratio id.
const FRAME_SIZES: Dictionary[StringName, Vector2i] = {
	&"ratio.tall": Vector2i(720, 1280), &"ratio.wide": Vector2i(1280, 720), &"ratio.square": Vector2i(960, 960),
}
## How a film is acted, by pace id: the speed of the moves beside the one they
## were drawn at (x), and the seconds of rest after each action (y).
const PACES: Dictionary[StringName, Vector2] = {
	&"pace.slow": Vector2(0.6, 0.8), &"pace.normal": Vector2(0.75, 0.45), &"pace.fast": Vector2(1.0, 0.0),
}

var title: String = ""
var ratio_id: StringName = &"ratio.tall"
var pace_id: StringName = &"pace.normal"
var has_subtitles: bool = true
## Finished videos before the first scene and after the last; empty for none.
var intro_id: StringName = &""
var outro_id: StringName = &""
## Moods and feelings bring their effects by themselves.
var has_mood_effects: bool = true
var cast: Dictionary[String, ScreenplayActor] = {}
var cues: Array[ScreenplayCue] = []
## Problems as shown to the writer, each naming its line.
var problems: Array[String] = []
## The line each problem is on, from 1; 0 for the script as a whole.
var problem_lines := PackedInt32Array()


func get_frame_size() -> Vector2i:
	return FRAME_SIZES[ratio_id]


func get_move_speed() -> float:
	return PACES[pace_id].x


func get_rest_sec() -> float:
	return PACES[pace_id].y


func is_valid() -> bool:
	return problems.is_empty() and not cues.is_empty()


## The cues that are spoken (lines and narration), in order.
func get_spoken_cues() -> Array[ScreenplayCue]:
	return cues.filter(func(cue: ScreenplayCue) -> bool: return cue.kind == ScreenplayCue.SAY or cue.kind == ScreenplayCue.NARRATE)
