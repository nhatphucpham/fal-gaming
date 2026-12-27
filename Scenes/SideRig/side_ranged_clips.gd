class_name SideRangedClips
extends RefCounted
## What strikes from afar: a staff lifted and thrust ahead so that its light
## flies off, and shots of the bow made from the common one. As SideKeys
## lists; for the staff see SideStaff. The light or arrow is the stage's to
## fly, it leaves on the frames of HITS.

const HITS: Dictionary[StringName, Array] = {
	&"clip.shoots": [70, 118], &"clip.shoot_far": [110],
	&"clip.staff_bolt": [31], &"clip.staff_bolts": [27, 52, 81], &"clip.staff_critical": [79],
}
const _LIFTED: Dictionary = {
	"hold": SideShaft.STAFF, "gF": SideStaff.GRIP, "plant": 0, "two": 0, "open": 0, "hx": -2, "hy": 48, "sp": -4, "bd": -2, "hd": 2, "tw": -0.5, "fx": -10, "gx": 9,
	"hF": Vector2(12, -14), "hB": Vector2(12, 18), "sa": 6, "mood": 1,
}
const _THRUST: Dictionary = {"hx": 4, "hy": 46, "sp": 14, "bd": 4, "hd": -9, "tw": 0.7, "fx": -16, "fa": 18, "gx": 16, "hF": Vector2(26, 0), "hB": Vector2(-10, 24), "sa": -52, "mood": 2}
const _BACK: Dictionary = {"hx": 0, "hy": 49.4, "sp": 4, "bd": 0, "hd": 0, "tw": 0, "fx": -4, "fa": 0, "gx": 5, "hF": Vector2(17, 21), "hB": Vector2(3.3, 29.7), "sa": 9, "mood": 0}
const CLIPS: Dictionary[StringName, Array] = {
	&"clip.staff_bolt": [[16, "o", _LIFTED], [8, "l", {}], [6, "j", _THRUST], [16, "l", {}], [20, "io", _BACK]],
	# Three in a row, each from a shorter wind up.
	&"clip.staff_bolts": [
		[16, "o", _LIFTED], [4, "l", {}], [6, "j", _THRUST], [7, "l", {}],
		[12, "o", {"hx": 0, "hy": 47.4, "sp": 0, "tw": -0.4, "hF": Vector2(10, -10), "hB": Vector2(16, 12), "sa": 2}], [6, "j", _THRUST], [8, "l", {}],
		[15, "o", _LIFTED], [6, "j", _THRUST], [16, "l", {}], [20, "io", _BACK],
	],
	# Both hands lift it high, it gathers, and all of it goes at once.
	&"clip.staff_critical": [
		[20, "io", _LIFTED],
		[16, "io", {"two": 1, "span": 12, "hx": -3, "hy": 49, "sp": -10, "bd": -5, "hd": 8, "hF": Vector2(11, -20), "hB": Vector2(12, -8), "sa": 2}],
		[34, "l", {"hy": 49.8, "sp": -12}],
		[7, "j", _THRUST], [2, "l", {"two": 1, "span": 12, "ghost": 1}], [24, "l", {"ghost": 0}], [26, "io", _BACK],
	],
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
