class_name StageEffect
extends RefCounted
## What the stage knows about one effect or weather: who paints it, for how
## long, in which colours, and what goes with it (a shake, a flash). Made by
## StageEffects from its table. The painter's methods share a name:
## `fire_behind` lies behind the characters, `fire` before them, `fire_over`
## covers the frame and `fire_grade` changes its colours; any may be missing.

var id: StringName
var behind: Callable
var front: Callable
var over: Callable
var grade: Callable
var seconds: float
var colors: PackedColorArray
## Beside the size its painter draws, and how opaque: nothing hides who it
## is about for long.
var scale: float = 1.0
var strength: float = 1.0
## Goes on evenly instead of happening once; fades in and out.
var is_loop: bool
## A loop that lasts until the scene ends unless the script gives a time.
var stays: bool
## How long the script waits for it; 0 for StageTimeline's usual time.
var cue_sec: float
## How far above the feet it happens, in rig units.
var lift: float
## Around the crown of the head instead of the feet.
var is_on_head: bool
## At the end of what the character carries, such as smouldering moxa.
var is_on_carried: bool
## Stays with the character it is on.
var follows: bool
## Runs up to the character it is on from this far before them.
var approach: float
## How far what flies goes when nothing says.
var reach: float = 100.0
## Leaves its place: the camera keeps where it goes in sight.
var travels: bool
## Goes from `at` to `to`, turned that way.
var is_flying: bool
## Hides the whole frame for a moment, so the scene may change under it.
var covers: bool
## Shakes of the camera: after how many seconds, how strong.
var shakes: PackedVector2Array
## A flash of the whole frame, 0 for none.
var flash: float
## The character dissolves, and comes back at the end unless `is_final`.
var dissolves: bool
var is_final: bool
## The face of the character it is on goes red, and calms down at the end.
var flushes: bool
## The same with dread: purple from the brow down, with lines over it.
var dreads: bool
## It kills the character it is on: after how many seconds they are held,
## and after how many they fall. 0 for never.
var seizes_sec: float = 0.0
var kills_sec: float = 0.0
## The face the character it is on makes; empty to keep the one it has.
var mood: StringName
## Eyes it gives a character.
var eyes_id: StringName


## Changes a character, so it is nothing without one.
func needs_actor() -> bool:
	return dissolves or kills_sec > 0.0 or eyes_id != &""


## At a place of the stage, not only over the frame.
func is_on_stage() -> bool:
	return front.is_valid() or behind.is_valid()
