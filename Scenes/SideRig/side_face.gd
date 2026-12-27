class_name SideFace
extends RefCounted
## What a side-view face shows: a mood, a mouth moving with the voice, tears.
## The pose's own face (clenched in a blow, shy) wins over the mood.

const MOUTH_LEVELS: int = 3
## By mood: how open the eye is, how far the brow's end at the nose drops
## (below 0: rises), how far the brow lifts, how the shut mouth bends (above
## 0: a smile).
const MOODS: Dictionary[StringName, Vector4] = {
	&"mood.neutral": Vector4(1.0, 0.0, 0.0, 0.0), &"mood.happy": Vector4(1.0, -0.1, 0.5, 1.0), &"mood.angry": Vector4(0.86, 1.2, -0.2, -0.8),
	&"mood.sad": Vector4(0.78, -1.0, 0.2, -0.8), &"mood.fear": Vector4(1.12, -1.0, 0.7, -0.6), &"mood.surprise": Vector4(1.18, -0.2, 1.1, 0.0),
	&"mood.cold": Vector4(0.72, 0.5, -0.2, -0.2), &"mood.smirk": Vector4(0.76, 0.5, 0.2, 0.8), &"mood.hurt": Vector4(0.6, -0.8, 0.0, -0.8),
	&"mood.shout": Vector4(1.05, 1.2, 0.0, -0.6), &"mood.whisper": Vector4(0.85, -0.1, 0.0, 0.0),
}

var mood_id: StringName = &"mood.neutral"
## 0 shut to MOUTH_LEVELS wide open.
var mouth: int = 0
var is_crying: bool = false
## 0..1, moves the tears down.
var tear_phase: float = 0.0
var is_blinking: bool = false
## Eyes of SideEyes instead of its own, and the seconds that move them.
var eyes_id: StringName
var eyes_time: float = 0.0
## Set while painting: middle and radius (z) of each open eye, where the
## figure is painted.
var eye_spots := PackedVector3Array()
## The figure is shown looking left: writing on it is turned back.
var is_mirrored: bool = false


func get_mood() -> Vector4:
	return MOODS.get(mood_id, MOODS[&"mood.neutral"])
