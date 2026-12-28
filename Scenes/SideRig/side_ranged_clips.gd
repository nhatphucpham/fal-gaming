class_name SideRangedClips
extends RefCounted
## What strikes from afar: a staff lifted and thrust ahead so that its light
## flies off, and shots of the bow made from the common one. As SideKeys
## lists; for the staff see SideStaff. The light or arrow is the stage's to
## fly, it leaves on the frames of HITS.

const HITS: Dictionary[StringName, Array] = {
	&"clip.shoots": [70, 118], &"clip.shoot_far": [110],
}


## The common shot `shot`, twice in a row, or held long before it goes.
static func get_shot(clip_id: StringName, shot: Array) -> Array:
	const DRAWN: int = 3
	const LOOSED: int = 5
	var draw := shot.slice(0, DRAWN)
	if clip_id == &"clip.shoot_far":
		return draw + [[50, "io", {"hy": 45.6, "sp": -5, "hd": 1, "ghost": 1, "fx": -16, "gx": 15}]] + shot.slice(DRAWN + 1)
	var again: Array = [_hurried(shot[1], 10), _hurried(shot[2], 20), _hurried(shot[DRAWN], 8)]
	return draw + [_hurried(shot[DRAWN], 10), shot[DRAWN + 1], _hurried(shot[LOOSED], 8)] + again + shot.slice(DRAWN + 1)


static func _hurried(key: Array, frames: int) -> Array:
	var out := key.duplicate(true)
	out[0] = frames
	return out
