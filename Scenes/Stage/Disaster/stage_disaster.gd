class_name StageDisaster
extends RefCounted
## One disaster of a scene as its painter sees it. It is planned when the
## scene opens, so what will burn or fall stands there before (`time` below
## 0). Everything painted is a pure function of `time`.

var id: StringName
var painter: DisasterPainter
## When it begins, on the stage's clock, and how long it takes to be at its
## worst.
var start: float = 0.0
var seconds: float = 8.0
## When the script lets it calm down, and how long that takes.
var calm_start: float = INF
var calm_seconds: float = 5.0
var time: float = -INF
## Where it comes from, or stands: -1 left, 1 right.
var side: float = 1.0
## The script named that side.
var is_side_asked: bool = false
## The script has put the hollow tree on the stage itself.
var has_own_tree: bool = false
## Those of the place, as they are now.
var houses: Array[StageHouses.House] = []
var seed: float = 0.0
var place_id: StringName
var light: StageLight
## Half the width of the widest shot, in stage units.
var reach: float = 100.0
## Where people of the cast stand, and how deep water may get for them.
var spots := PackedFloat32Array()
var deepest: float = 40.0
## A row's layer only: where on the ground it stands.
var row_y: float = 0.0
## The frame's layer only: all there is to see, the ground near y 0.
var frame: Rect2


## 0 before it begins to 1 at its worst.
func get_grown() -> float:
	return clampf(time / seconds, 0.0, 1.0)


## Part of the way between two moments of its growth.
func part(from: float, to: float) -> float:
	return clampf((time / seconds - from) / (to - from), 0.0, 1.0)


## 0 raging to 1 over.
func get_calm() -> float:
	return clampf((time + start - calm_start) / calm_seconds, 0.0, 1.0)


func has_begun() -> bool:
	return time >= 0.0
