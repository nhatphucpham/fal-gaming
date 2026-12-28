class_name Screenplay
extends RefCounted
## A parsed script: its title, frame shape, cast and cues in order, plus
## the problems found while reading it. Made by ScreenplayParser.

## Frame size in design pixels by ratio id.
const FRAME_SIZES: Dictionary[StringName, Vector2i] = {
	&"ratio.tall": Vector2i(720, 1280), &"ratio.wide": Vector2i(1280, 720), &"ratio.square": Vector2i(960, 960),
}

var title: String = ""
var ratio_id: StringName = &"ratio.tall"
var has_subtitles: bool = true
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


func is_valid() -> bool:
	return problems.is_empty() and not cues.is_empty()


## The cues that are spoken (lines and narration), in order.
func get_spoken_cues() -> Array[ScreenplayCue]:
	return cues.filter(func(cue: ScreenplayCue) -> bool: return cue.kind == ScreenplayCue.SAY or cue.kind == ScreenplayCue.NARRATE)
