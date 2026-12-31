class_name SideFace
extends RefCounted
## What a side-view face shows: a mood, a mouth moving with the voice, tears.
## The pose's own face (clenched in a blow, shy) wins over the mood. It
## flows from one face to the next as `time` goes on; a face whose owner
## keeps no time changes at once.

const MOUTH_LEVELS: int = 3
## A face is two thirds of the way to the next after this long.
const FLOW_SEC: float = 0.07
## Longer than this unseen, it starts afresh.
const _FORGET_SEC: float = 0.5
const _STILL: float = 0.01

## One of SideMoodFaces.
var mood_id: StringName = &"mood.neutral"
## 0 shut to MOUTH_LEVELS wide open.
var mouth: int = 0
## In the middle of a line; `mouth` 0 is then a pause between words.
var is_speaking: bool = false
var is_crying: bool = false
## 0..1, moves the tears down.
var tear_phase: float = 0.0
var is_blinking: bool = false
## Seconds on the owner's clock at the moment it is painted; below 0 the
## owner keeps none.
var time: float = -1.0
## Red with anger, 0..1.
var flush: float = 0.0
## Purple with dread from the brow down, 0..1.
var dread: float = 0.0
## Eyes of SideEyes instead of its own.
var eyes_id: StringName
## What blows have left on it, besides those of its look.
var marks: Array[SideMark] = []
## The figure is shown looking left: writing on it is turned back.
var is_mirrored: bool = false

var _shown: Dictionary[StringName, Variant] = {}
var _shown_at: float = 0.0
var _is_flowing: bool = false


## Still on its way to the face it was last told to show.
func is_flowing() -> bool:
	return _is_flowing


## Turns `goal` into what shows at `time`. Painting the same moment twice
## gives the same face.
func flow(goal: SideExpression) -> void:
	var passed := time - _shown_at
	var share := 1.0 - exp(-passed / FLOW_SEC) if time >= 0.0 and passed >= 0.0 and passed < _FORGET_SEC else 1.0
	_is_flowing = false
	for field: StringName in SideExpression.FLOWING:
		var to: Variant = goal.get(field)
		if share < 1.0 and _shown.has(field):
			var now: Variant = lerp(_shown[field], to, share)
			var rest: float = (to - now as Vector2).length() if to is Vector2 else absf(to - now)
			_is_flowing = _is_flowing or rest > _STILL
			goal.set(field, now)
			to = now
		_shown[field] = to
	_shown_at = time
