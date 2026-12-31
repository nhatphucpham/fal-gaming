class_name SideRestClips
extends RefCounted
## Resting at home, as SideKeys lists for any body: at a table, on both knees,
## lying down, and what is done there or standing: reading a book or a letter, eating rice.
## The eyes follow the hands with "watch"; SideReading turns a book to them.
## Which of these belong to a posture is SideGestures' table.

const LOOP_FRAMES: Dictionary[StringName, float] = {
	&"clip.read": 292.0, &"clip.read_letter": 246.0, &"clip.at_table": 100.0, &"clip.eat_table": 216.0, &"clip.dine": 216.0, &"clip.eat_bowl": 200.0, &"clip.table_drink": 328.0, &"clip.lying": 140.0,
}
## Clips of other tables that want both hands too.
const _BUSY_ELSEWHERE: Array[StringName] = [&"clip.eat", &"clip.drink", &"clip.elder_drink", &"clip.child_read"]
## Out of the elbows' way, on the edge of the table.
const _ON_TABLE_NEAR := Vector2(24.0, -40.0)
const _ON_TABLE_FAR := Vector2(27.0, -40.5)
## A shaft measured from its butt lies along who is down, the point past the
## head. At 270 it would count as -90 for the next clip, a whole turn away.
const LAID_BACK: float = 269.0
const _AT_TABLE: Dictionary = {"hx": -4.0, "hy": 29.8, "fx": 17.0, "fy": 0, "gx": 22.0, "gy": 0, "table": 5}

const _SIT_DOWN: Array = [
	[16, "io", {"hF": Vector2(3.34, 29.7), "hB": Vector2(3.34, 29.7), "hx": 2, "hy": 50.1, "sp": 3, "bd": 0, "hd": 4, "fx": 5, "gx": 10, "table": 5, "set": 1}],
	[16, "io", {"hF": {"at": _ON_TABLE_NEAR}, "hB": {"at": _ON_TABLE_FAR}, "sp": 16, "hy": 47.5, "hd": 8}],
	[32, "io", {"hx": -2, "hy": 34, "sp": 22, "bd": 4, "hd": -4, "fx": 10, "gx": 15}],
	[10, "j", {"hx": -4, "hy": 29.8, "sp": 14}],
	[24, "io", {"sp": 4, "bd": 0, "hd": 0, "fx": 17, "gx": 22}],
]
# The far hand brings the bowl to the lips and the near one pushes rice over
# its rim, three times; to chew, the bowl goes before the chest and the
# chopsticks point ahead under it: they never stand in the rice. "aim" is
# where their thick ends point, "use" is 1 with the bowl at the
# lips and 2 with their tips there.
const _EAT_FROM_BOWL: Array = [
	[22, "io", {"hF": {"lips": _PUSH_FROM}, "hB": _BOWL_AT_LIPS, "use": 1, "bd": 3, "hd": 18, "oF": 14, "qF": -14, "oB": 14, "qB": -14, "lips": 1, "jaw": 1.2}, {"aim": 100}],
	[8, "io", {"hF": {"lips": _PUSH_TO}, "use": 2}, {"aim": 100}], [7, "io", {"hF": {"lips": _PUSH_FROM}, "use": 1}, {"aim": 100}],
	[8, "io", {"hF": {"lips": _PUSH_TO}, "use": 2}, {"aim": 100}], [7, "io", {"hF": {"lips": _PUSH_FROM}, "use": 1}, {"aim": 100}],
	[8, "io", {"hF": {"lips": _PUSH_TO}, "use": 2}, {"aim": 100}], [6, "io", {"hF": {"lips": _PUSH_FROM}, "use": 1, "lips": 0, "jaw": 0}, {"aim": 100}],
	[24, "io", {"hF": _STICKS_LOW, "hB": _BOWL_LOW, "use": 0, "bd": 1, "hd": 3, "oF": 0, "qF": 0, "oB": 0, "qB": 0, "jaw": 1.4, "puff": 0.8}, {"aim": _AHEAD}],
	[9, "io", {"jaw": 0, "puff": 0.4, "hd": 4.5}], [9, "io", {"jaw": 1.6, "puff": 0.8, "hd": 3}], [9, "io", {"jaw": 0, "puff": 0.4, "hd": 4.5}], [9, "io", {"jaw": 1.6, "puff": 0.8, "hd": 3}],
	[9, "io", {"jaw": 0, "puff": 0.4, "hd": 4.5}], [9, "io", {"jaw": 1.6, "puff": 0.8, "hd": 3}], [14, "io", {"jaw": 0, "puff": 0, "lips": 0, "hd": 2}],
]
const _TAKE_FROM_DISH: Array = [
	[24, "io", {"hF": {"at": Vector2(36, -49)}, "sp": 11, "bd": 5, "hd": 6}, {"aim": 218}], [9, "io", {"hF": {"at": Vector2(37, -47)}}, {"aim": 214}], [8, "io", {"hF": {"at": Vector2(35, -51)}}, {"aim": 220}],
	[22, "io", {"hF": _STICKS_LOW, "sp": 5, "bd": 1, "hd": 5}, {"aim": _AHEAD}], [9, "l", {}],
]
const _BOWL_AT_LIPS: Dictionary = {"lips": Vector2(9.6, 6.6)}
const _PUSH_FROM := Vector2(8.4, -1)
const _PUSH_TO := Vector2(6, -0.6)
const _BOWL_LOW := Vector2(20.5, 5.5)
const _STICKS_LOW := Vector2(17, 13)
const _AHEAD: float = 255.0
const _RICE: Dictionary = {"prop": 19, "use": 0, "watch": 1, "held": 0.6, "open": 0, "sp": 5, "bd": 1, "hd": 5, "hF": _STICKS_LOW, "hB": _BOWL_LOW}

## Flat on the back, arms at the sides.
const _ON_BACK: Dictionary = {"x": 0, "y": 0, "hx": -6, "hy": 5.4, "sp": -90, "bd": 0, "hd": -42, "fx": 40, "fy": 3, "fa": -62, "gx": 40, "gy": 3, "ga": -62, "hF": Vector2(31, 1), "hB": Vector2(31, 1), "sc": -55}

static var clips: Dictionary[StringName, Array] = {
	&"clip.read": [
		[24, "io", {"held": 0.6, "x": 0, "sp": 2, "bd": 3, "hd": 9, "hx": 0, "hy": 50, "fx": -3.4, "fy": 0, "gx": 3.8, "gy": 0, "prop": 1, "use": 0, "watch": 1, "eyes": 0, "open": 0, "hF": Vector2(20, 10), "hB": Vector2(21.5, 9.5)}],
		[36, "io", {"bd": 4, "hd": 11}], [36, "io", {"bd": 3, "hd": 8}], [36, "io", {"bd": 4, "hd": 11}], [36, "io", {"bd": 3, "hd": 8}],
		[18, "io", {"hB": Vector2(24, 0)}], [24, "io", {"hd": 10, "use": 1, "hB": Vector2(19, 1)}], [21, "io", {"hd": 7, "hB": Vector2(21.5, 9.5)}],
		[30, "io", {"bd": 4, "hd": 10}], [30, "io", {"bd": 3, "hd": 12}], [24, "io", {"hd": 9}],
	],
	## Unfolds it, reads down the lines, and holds still over the last of them.
	&"clip.read_letter": [
		[22, "io", {"held": 0.6, "x": 0, "sp": 2, "bd": 3, "hd": 9, "hx": 0, "hy": 50, "fx": -3.4, "fy": 0, "gx": 3.8, "gy": 0, "prop": 18, "use": 1, "watch": 1, "eyes": 0, "open": 0, "hF": Vector2(19, 11), "hB": Vector2(20.5, 10.5)}],
		[24, "io", {"use": 0, "hF": Vector2(20, 10), "hB": Vector2(21.5, 9)}],
		[38, "io", {"hd": 13}], [16, "io", {"hd": 8}], [38, "io", {"hd": 13}], [16, "io", {"hd": 8, "bd": 4}], [46, "io", {"hd": 14}], [30, "l", {}],
		[36, "io", {"hF": Vector2(20, 11), "hB": Vector2(21.5, 10), "bd": 5}], [26, "io", {"hF": Vector2(20, 10), "hB": Vector2(21.5, 9), "bd": 3, "hd": 9}],
	],
	&"clip.sit_table": _SIT_DOWN,
	&"clip.at_table": [
		[18, "io", {"hF": {"at": _ON_TABLE_NEAR}, "hB": {"at": _ON_TABLE_FAR}, "sp": 4, "set": 1}.merged(_AT_TABLE)],
		[50, "io", {"sp": 5, "bd": 1, "hd": 1}], [50, "io", {"sp": 4, "bd": 0, "hd": 0}],
	],
	&"clip.leave_table": [
		[16, "io", {"hF": {"at": _ON_TABLE_NEAR}, "hB": {"at": _ON_TABLE_FAR}, "sp": 6, "set": 1}.merged(_AT_TABLE)],
		[16, "io", {"fx": 8, "gx": 13, "sp": 22, "bd": 4, "hd": -6}], [30, "io", {"hx": 2, "hy": 48, "sp": 14, "fx": 5, "gx": 10}],
		[18, "io", {"hF": Vector2(3.34, 29.7), "hB": Vector2(3.34, 29.7), "hx": 0, "hy": 50.1, "sp": 3, "bd": 0, "hd": 0, "fx": -3, "gx": 4}], [10, "io", {"set": 0}],
	],
	&"clip.eat_table": _lay_table() + _EAT_FROM_BOWL + _TAKE_FROM_DISH,
	&"clip.dine": _SIT_DOWN + _lay_table() + _EAT_FROM_BOWL + _TAKE_FROM_DISH,
	&"clip.eat_bowl": [[22, "io", _RICE, {"aim": _AHEAD}], [16, "l", {}]] + _EAT_FROM_BOWL + [[40, "io", {"hd": 0}], [16, "io", {"hd": 3}]],
	&"clip.table_drink": _drink_at_table(),
	## Down on one knee, then on the other, hands on the thighs.
	&"clip.kneel_both": [
		[16, "io", {"x": 0, "y": 0, "hy": 38, "hx": 0, "sp": 10, "bd": 3, "hd": 6, "fx": -14, "fy": 1, "fa": 30, "gx": 10, "gy": 0, "ga": 0, "hF": Vector2(8, 24), "hB": Vector2(9, 24)}],
		[14, "q", {"hy": 27.5, "fx": -20, "fy": 0.8, "fa": 100, "gx": 12}],
		[18, "io", {"hy": 25.9, "sp": 5, "bd": 1, "hd": 5, "fx": -21.3, "fa": 160, "gx": -18.4, "gy": 0.8, "ga": 160, "hF": Vector2(7.5, 24.5), "hB": Vector2(8.5, 24.5)}],
		[24, "io", {"sp": 2, "bd": 0, "hd": 2}],
	],
	## Sits down on the ground, stretches the legs and leans back.
	&"clip.lie": [
		[18, "io", {"x": 0, "y": 0, "hx": -4, "hy": 34, "sp": 26, "bd": 6, "hd": 2, "fx": 3, "fy": 0, "fa": 0, "gx": 8, "gy": 0, "ga": 0, "hF": Vector2(10, 25), "hB": Vector2(12, 25)}],
		[14, "j", {"hx": -12, "hy": 8, "sp": 14, "bd": 6, "hd": 4, "fx": 16, "gx": 20, "hF": Vector2(-10, 28), "hB": Vector2(-8, 28), "sc": -20}],
		[22, "io", {"hx": -9, "hy": 6, "sp": -14, "bd": 4, "hd": 2, "fx": 36, "fy": 2, "fa": -50, "gx": 37, "gy": 2, "ga": -50, "hF": Vector2(-14, 27), "hB": Vector2(-12, 27), "sc": -30}],
		[34, "io", _ON_BACK],
	],
	&"clip.lying": [[14, "io", _ON_BACK], [70, "io", {"bd": -1.5}], [70, "io", {"bd": 0}]],
}


static func is_lying_down(clip_id: StringName) -> bool:
	return clip_id == &"clip.lie" or clip_id == &"clip.lying"


## What `held` says of a shaft that stands by itself, but laid on the ground
## for who lies down beside it.
static func lay_beside(clip_id: StringName, held: Dictionary) -> Dictionary:
	const TIP := Vector2(34.0, 1.5)
	if not is_lying_down(clip_id):
		return held
	return held.merged({"kx": TIP.x, "ky": TIP.y, "sa": 90 if held["sa"] < 90 else LAID_BACK}, true)


## Both hands are busy, whatever weapon it has: that is put aside.
static func needs_hands(clip_id: StringName) -> bool:
	return _BUSY_ELSEWHERE.has(clip_id) or (clips.has(clip_id) and clip_id != &"clip.kneel_both") or SideDeedClips.clips.has(clip_id) or SideOrdealClips.clips.has(clip_id)


static func _lay_table() -> Array:
	return [[26, "io", _RICE.merged(_AT_TABLE).merged({"set": 2}), {"aim": _AHEAD}], [14, "l", {}]]


# As at the tea table, with the pot on this one.
static func _drink_at_table() -> Array:
	var keys: Array = SideStudyClips.CLIPS[&"clip.drink"].duplicate(true)
	(keys[0][2] as Dictionary).merge(_AT_TABLE, true)
	return keys
