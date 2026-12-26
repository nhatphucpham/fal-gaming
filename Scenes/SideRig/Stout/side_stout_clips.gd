class_name SideStoutClips
extends RefCounted
## What a stout man does his own way: he stands leaning back against his
## belly, holds it when he laughs, pushes it out when he is angry and cheers
## with both hands. Same
## key lists as SideClips; SideBody.manners puts them in place of the common
## ones.

const LOOP_FRAMES: Dictionary[StringName, float] = {&"clip.stout_stand": 120.0, &"clip.stout_stand_facing": 120.0}
const _REST := Vector2(16.0, 18.6)
const _REST_FAR := Vector2(16.0, 17.0)
const _REST_LOW := Vector2(16.4, 19.6)
const _HOLD_NEAR := Vector2(17.0, 19.0)
const _HOLD_FAR := Vector2(17.0, 17.0)
## Beside the ear, so that his face stays free.
const _UP := Vector2(-4.0, -31.5)
const _HIP := Vector2(-1.0, 21.0)

const CLIPS: Dictionary[StringName, Array] = {
	&"clip.stout_stand": [
		[14, "io", {"hy": 50.1, "sp": -2, "bd": 0, "hd": 0, "fx": -4, "gx": 4.4, "hF": _REST, "inF": 0.5, "hB": _REST_FAR, "inB": 0.5}],
		[60, "io", {"hy": 49.8, "sp": -1, "bd": 0.6, "hd": -1, "hF": _REST_LOW}],
		[60, "io", {"hy": 50.1, "sp": -2, "bd": 0, "hd": 0, "hF": _REST}],
	],
	&"clip.stout_stand_facing": [
		[14, "io", {"hy": 50.1, "sp": -2, "bd": 0, "hd": 0, "fx": 0.4, "gx": 0.4, "hF": _REST, "inF": 0.5, "hB": _REST_FAR, "inB": 0.5}],
		[60, "io", {"hy": 49.8, "sp": -1, "bd": 0.6, "hd": -1, "hF": _REST_LOW}],
		[60, "io", {"hy": 50.1, "sp": -2, "bd": 0, "hd": 0, "hF": _REST}],
	],
	&"clip.stout_laugh": [
		[12, "io", {"sp": 0, "bd": 4, "hd": 6, "hF": _HOLD_NEAR, "hB": _HOLD_FAR, "inF": 0.6, "inB": 0.6, "eyes": 1}],
		[8, "o", {"sp": -8, "bd": -6, "hd": -11}],
		[5, "q", {"hy": 50.8}], [5, "j", {"hy": 49.4, "bd": -3}], [5, "q", {"hy": 50.8, "bd": -7}], [5, "j", {"hy": 49.4, "bd": -3}],
		[5, "q", {"hy": 50.8, "bd": -7}], [5, "j", {"hy": 49.4, "bd": -3}], [5, "q", {"hy": 50.8, "bd": -7}], [5, "j", {"hy": 49.4, "bd": -3}],
		[12, "io", {"sp": 10, "hx": -3, "bd": 7, "hd": 2}],
		[5, "q", {"hy": 50.4, "bd": 5}], [5, "j", {"hy": 49.2, "bd": 8}], [5, "q", {"hy": 50.4, "bd": 5}], [5, "j", {"hy": 49.2, "bd": 8}],
		[16, "io", {"hy": 50.1, "hx": 0, "sp": -2, "bd": 0, "hd": 0, "eyes": 0}],
	],
	&"clip.stout_cheer": [
		[9, "q", {"hy": 46, "sp": 8, "hF": Vector2(18, 14), "hB": Vector2(16, 12), "fx": -6, "gx": 7}],
		[10, "o", {"y": 6, "hy": 50, "sp": -3, "bd": -3, "hd": -6, "hF": _UP, "hB": Vector2(20, -20), "fy": 0, "fa": 26, "ga": 26}],
		[8, "j", {"y": 0, "fa": 0, "ga": 0}], [6, "q", {"hy": 46.8, "sp": 3, "hF": Vector2(-1, -30)}],
		[9, "o", {"y": 5, "hy": 50, "sp": -3, "hF": _UP, "fa": 24, "ga": 24}], [8, "j", {"y": 0, "fa": 0, "ga": 0}],
		[6, "q", {"hy": 47}], [24, "io", {"hy": 50.1, "hF": _UP}],
	],
	&"clip.stout_rage": [
		[14, "io", {"sp": -7, "bd": 0, "hd": 5, "hF": _HIP, "hB": _HIP, "mood": 1}],
		[10, "o", {"gx": 9, "gy": 11, "ga": -4, "hy": 50.4, "hx": -1.4, "sp": -9}], [5, "j", {"gx": 6, "gy": 0, "ga": 0, "hy": 48, "hx": 0, "sp": -5}], [9, "io", {"hy": 50.1, "sp": -7}],
		[10, "o", {"gx": 9, "gy": 11, "ga": -4, "hy": 50.4, "hx": -1.4, "sp": -9}], [5, "j", {"gx": 6, "gy": 0, "ga": 0, "hy": 48, "hx": 0, "sp": -5}], [9, "io", {"hy": 50.1, "sp": -7}],
		[8, "o", {"sp": 5, "bd": 2, "hd": -4, "hF": Vector2(29, 1), "mood": 2}], [30, "l", {"sp": 4}],
	],
}
