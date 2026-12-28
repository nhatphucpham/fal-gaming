class_name SideClimbClips
extends RefCounted
## Climbing, as SideKeys lists for any body, and the way that goes with each
## clip (see SideClimb). A way's keys are [frames, easing, changed fields]:
## "x" where the body is, in half widths of the thing from its middle and in
## arms' lengths of a grown body's units beyond that; "low" how far under its top the feet are, "hang"
## for as far as the arms let them, "ground" for the ground; "sinks" when
## there is no ground; "home" to where it began; and what keeps hold of it, near and far hand ("hF",
## "hB") and foot ("fF", "fB"): x as above and how far under the top, or
## null. The clips and their ways take equally long, key by key.

const LOOP_FRAMES: Dictionary[StringName, float] = {&"clip.perched": 120.0}

## The pose of who sits astride; the far leg is behind the statue.
const PERCHED: Dictionary = {"y": 0, "hy": 41, "hx": -1, "fx": 8.5, "fy": 0, "fa": 14, "gx": 8.5, "gy": 0, "ga": 14, "astride": 1}
## How far under the seat the feet hang.
const SEAT_LOW: float = 38.5
const _STANDS: Dictionary = {"hy": 50.1, "hx": 0, "sp": 3, "bd": 0, "hd": 0, "fx": -6, "fy": 0, "fa": 0, "gx": 7, "gy": 0, "ga": 0, "hF": Vector2(2.2, 30.9), "hB": Vector2(4, 30)}
const _ON_THIGHS: Dictionary = {"hF": Vector2(9, 21), "hB": Vector2(12, 20)}

static var clips: Dictionary[StringName, Array] = {
	## Both hands on its back, a jump onto the belly, a knee up, and round.
	&"clip.climb_on": [
		[18, "io", {"x": 0, "y": 0, "astride": 0, "hy": 49, "hx": 1, "sp": 7, "bd": -2, "hd": -14, "fx": -7, "fy": 0, "fa": 0, "gx": 4, "gy": 0, "ga": 0, "hF": Vector2(16, -14), "hB": Vector2(18, -14)}],
		[10, "io", {"hy": 41, "sp": 14, "hd": -20}],
		[13, "q", {"hy": 50, "hx": 0, "sp": 14, "hd": -8, "fx": -9, "fy": 2, "fa": 46, "gx": -3, "gy": 4, "ga": 40}],
		[18, "io", {"hy": 48, "hx": -4, "sp": 52, "bd": 6, "hd": -34, "fx": -2, "fy": 20, "fa": 50, "gx": -13, "gy": 5, "ga": 62}],
		[16, "io", {"hy": 45, "hx": -6, "sp": 44, "bd": 8, "hd": -30, "fx": -2, "fy": 22, "fa": 20, "gx": -20, "gy": 14, "ga": 70}],
		[20, "io", {"hy": 43, "sp": 16, "bd": 4, "hd": -8}.merged(PERCHED)],
		[18, "io", {"sp": 2, "bd": 0, "hd": 0}.merged(_ON_THIGHS)],
	],
	&"clip.perched": [
		[24, "io", {"x": 0, "sp": 2, "bd": 0, "hd": 0}.merged(PERCHED).merged(_ON_THIGHS)],
		[30, "io", {"sp": 3, "bd": 1, "hd": 1, "fx": 11}], [30, "io", {"sp": 2, "bd": 0, "hd": 0, "fx": 7}], [30, "io", {"sp": 3, "bd": 1, "hd": -1, "fx": 11}], [30, "io", {"sp": 2, "bd": 0, "hd": 0, "fx": 8.5}],
	],
	## Waving without turning to us, which the legs could not follow.
	&"clip.perched_wave": [
		[16, "io", {"x": 0, "sp": 1, "bd": 0, "hd": -5, "lips": 1, "open": 1, "eyes": 2}.merged(PERCHED).merged({"hF": Vector2(21, -15), "hB": Vector2(12, 20)})],
		[9, "io", {"hF": Vector2(25, -4)}], [9, "io", {"hF": Vector2(21, -15)}], [9, "io", {"hF": Vector2(25, -4)}], [9, "io", {"hF": Vector2(21, -15)}],
		[9, "io", {"hF": Vector2(25, -4)}], [9, "io", {"hF": Vector2(21, -15)}], [9, "io", {"hF": Vector2(25, -4)}],
		[18, "io", {"sp": 2, "hd": 0, "lips": 0, "open": 0, "eyes": 0}.merged(_ON_THIGHS)],
	],
	&"clip.climb_off": [
		[16, "io", {"x": 0, "sp": 24, "bd": 6, "hd": -6}.merged(PERCHED)],
		[18, "io", {"astride": 0, "hy": 46, "hx": -5, "sp": 48, "bd": 6, "hd": -26, "fx": -5, "fy": 16, "fa": 40, "gx": -18, "gy": 10, "ga": 66}],
		[16, "io", {"hy": 50, "hx": -1, "sp": 18, "hd": -8, "fx": -6, "fy": 2, "fa": 40, "gx": -1, "gy": 3, "ga": 36}],
		[9, "j", {"fa": 10, "ga": 10, "fy": 0, "gy": 0}],
		[8, "q", {"hy": 42, "sp": 18, "fa": 0, "ga": 0}],
		[18, "io", _STANDS],
	],
	## Up with a foot against it, straddles it, and drops on the other side.
	&"clip.climb_over": [
		[18, "io", {"x": 0, "y": 0, "hy": 49, "hx": 1, "sp": 5, "bd": -2, "hd": -14, "fx": -7, "fy": 0, "fa": 0, "gx": 5, "gy": 0, "ga": 0, "hF": Vector2(16, -14), "hB": Vector2(18, -14)}],
		[10, "io", {"hy": 41, "sp": 12, "hd": -20}],
		[13, "q", {"hy": 50, "hx": -2, "sp": 8, "hd": -10, "fx": -7, "fy": 2, "fa": 40, "gx": 8, "gy": 16, "ga": -20}],
		[18, "io", {"hy": 49, "hx": -4, "sp": 20, "bd": 4, "hd": -12, "fx": 7, "fy": 20, "fa": -16, "gx": 2, "gy": 6, "ga": 20}],
		[18, "io", {"hy": 50, "hx": -4, "sp": 36, "bd": 6, "hd": -20, "fx": -8, "fy": 5, "fa": 50, "gx": -2, "gy": 14, "ga": 30}],
		[20, "io", {"hy": 45, "hx": -3, "sp": 30, "bd": 6, "hd": -12, "fx": 6, "fy": 22, "fa": 6, "gx": -10, "gy": 4, "ga": 40}],
		[16, "io", {"hy": 46, "hx": 0, "sp": 14, "bd": 4, "hd": 4, "fx": 9, "fy": 3, "fa": 24, "gx": -8, "gy": 3, "ga": 36}],
		[18, "io", {"hy": 46, "hx": -2, "sp": 16, "bd": 4, "hd": 10, "fx": 7, "fy": 3, "fa": 26, "gx": 10, "gy": 10, "ga": 20}],
		[13, "j", {"hy": 49, "hx": 0, "sp": 6, "bd": 0, "hd": 8, "fx": -2, "fy": 0, "fa": 20, "gx": 6, "gy": 0, "ga": 16, "hF": Vector2(15, 14), "hB": Vector2(18, 12)}],
		[8, "q", {"hy": 38, "sp": 24, "bd": 6, "hd": -4, "fx": -6, "fa": 0, "gx": 8, "ga": 0, "hF": Vector2(14, 20), "hB": Vector2(17, 18)}],
		[20, "io", _STANDS],
	],
	## Sits down on the rim, lets itself down by the hands, the head last.
	&"clip.climb_down": [
		[20, "io", {"x": 0, "y": 0, "hy": 25, "hx": -7, "sp": 54, "bd": 12, "hd": -8, "fx": -8, "fy": 0, "fa": 24, "gx": 5, "gy": 0, "ga": 0, "hF": Vector2(12, 24), "hB": Vector2(16, 22)}],
		[24, "io", {"hy": 25, "hx": 0, "sp": 8, "bd": 6, "hd": 16, "fx": 15, "fy": 1, "fa": 10, "gx": 19, "gy": 0, "ga": 10}],
		[18, "io", {"hy": 42, "hx": 2, "sp": 12, "bd": 4, "hd": 8, "fx": 5, "fy": 0, "fa": 26, "gx": 9, "gy": 0, "ga": 26}],
		[20, "io", {"hy": 49, "hx": 0, "sp": 6, "bd": 2, "hd": -6, "fx": -2, "gx": 4}],
		[20, "j", {"hy": 50, "sp": 3, "hd": -2, "hF": Vector2(6, -24), "hB": Vector2(8, -24)}],
	],
	## The hands and the head first, then a knee over the rim.
	&"clip.climb_out": [
		[1, "l", {"x": 0, "y": 0, "hy": 50, "hx": 0, "sp": 3, "bd": 0, "hd": -10, "fx": -3, "fy": 0, "fa": 20, "gx": 4, "gy": 0, "ga": 20, "hF": Vector2(14, -10), "hB": Vector2(16, -10)}],
		[26, "io", {"sp": 5, "hd": -8}],
		[20, "io", {"hy": 49, "hx": -3, "sp": 16, "bd": 4, "hd": -10, "fx": 0, "gx": 6}],
		[20, "io", {"hy": 46, "hx": -6, "sp": 44, "bd": 8, "hd": -26, "fx": -8, "fy": 2, "fa": 50, "gx": 5, "gy": 24, "ga": 10}],
		[20, "io", {"hy": 34, "hx": 0, "sp": 38, "bd": 8, "hd": -20, "fx": -10, "fy": 6, "fa": 60, "gx": 8, "gy": 0, "ga": 0}],
		[18, "io", {"hy": 42, "hx": 1, "sp": 22, "bd": 4, "hd": -4, "fx": -7, "fy": 0, "fa": 16, "gx": 7, "hF": Vector2(10, 24), "hB": Vector2(14, 22)}],
		[16, "io", _STANDS],
	],
	## A foot in the stirrup, up, and the other leg over the croup.
	&"clip.mount": [
		[16, "io", {"x": 0, "y": 0, "astride": 0, "hy": 50, "hx": 0, "sp": 6, "bd": 0, "hd": -8, "fx": -4, "fy": 0, "fa": 0, "gx": 3, "gy": 0, "ga": 0, "hF": Vector2(20, -2), "hB": Vector2(22, -2)}],
		[16, "io", {"hy": 49, "hx": -2, "sp": 10, "fx": 9, "fy": 24, "fa": -6, "gx": -3}],
		[9, "io", {"hy": 44, "sp": 20, "hd": -16, "ga": 14}],
		[18, "io", {"hy": 49, "hx": 0, "sp": 26, "bd": 6, "hd": -22, "fx": 6, "fy": 0, "fa": 0, "gx": -3, "gy": 3, "ga": 40}],
		[16, "io", {"hy": 49, "hx": 1, "sp": 44, "bd": 8, "hd": -34, "gx": -34, "gy": 40, "ga": 78}],
		[13, "io", {"hy": 47, "sp": 34, "gx": -24, "gy": 46, "ga": 70}],
		[5, "l", {"hy": 45, "hx": 0, "sp": 26, "gx": -8, "gy": 34, "ga": 40}],
		[15, "io", {"sp": 8, "bd": 4, "hd": -6, "hF": Vector2(14, 21), "hB": Vector2(16, 20)}.merged(PERCHED)],
		[18, "io", {"sp": 3, "bd": 2, "hd": -5}],
	],
	&"clip.dismount": [
		[18, "io", {"x": 0, "sp": 22, "bd": 6, "hd": -12}.merged(PERCHED)],
		[5, "l", {"astride": 0, "hy": 45, "hx": 0, "sp": 30, "gx": -8, "gy": 34, "ga": 40}],
		[12, "io", {"hy": 48, "hx": 1, "sp": 44, "bd": 8, "hd": -30, "fx": 6, "fy": 0, "fa": 0, "gx": -34, "gy": 40, "ga": 78}],
		[18, "io", {"hy": 49, "hx": 0, "sp": 24, "bd": 4, "hd": -14, "gx": -4, "gy": 2, "ga": 40}],
		[16, "io", {"hy": 47, "hx": -2, "sp": 14, "hd": -6, "hF": Vector2(5, 27), "fx": 9, "fy": 22, "fa": -6, "gx": -3, "gy": 0, "ga": 0}],
		[14, "io", {"hy": 48, "sp": 8, "fx": -6, "fy": 0, "fa": 0, "gx": 6}],
		[18, "io", _STANDS],
	],
}
## The saddle's stirrup, from its middle.
const _STIRRUP := Vector3(0, 9, 39)
const _TOP_NEAR := Vector3(-1, 3, 0)
const _TOP_NEAR_B := Vector3(-1, 5, 0)

const _POMMEL := Vector3(0, 11, -5)
const _POMMEL_B := Vector3(0, 13, -5)

const WAYS: Dictionary[StringName, Array] = {
	&"clip.climb_on": [
		[18, "io", {"x": Vector2(-1, -14), "low": "ground", "hF": Vector3(-1, 6, 0), "hB": Vector3(-1, 9, 0)}],
		[10, "io", {}],
		[13, "q", {"low": "hang", "x": Vector2(-1, -9)}],
		[18, "io", {"low": 52.0, "x": Vector2(-1, 0), "hF": Vector3(-1, 13, 0), "hB": Vector3(-1, 16, 0)}],
		[16, "io", {"low": 36.0, "x": Vector2(-1, 6), "fF": Vector3(-1, 5, 2), "hF": Vector3(-1, 17, 0), "hB": Vector3(-1, 20, 0)}],
		[20, "io", {"low": SEAT_LOW, "x": Vector2(0, -2), "fF": null}],
		[18, "io", {"hF": null, "hB": null, "x": Vector2(0, 0)}],
	],
	&"clip.climb_off": [
		[16, "io", {"x": Vector2(0, 0), "low": SEAT_LOW, "hF": Vector3(0, 12, 0), "hB": Vector3(0, 14, 0)}],
		[18, "io", {"x": Vector2(-1, 0), "low": 50.0, "hF": Vector3(-1, 13, 0), "hB": Vector3(-1, 16, 0)}],
		[16, "io", {"x": Vector2(-1, -8), "low": "hang", "hF": _TOP_NEAR, "hB": _TOP_NEAR_B}],
		[9, "j", {"low": "ground", "x": Vector2(-1, -11), "hF": null, "hB": null}],
		[8, "q", {}], [18, "io", {}],
	],
	&"clip.climb_over": [
		[18, "io", {"x": Vector2(-1, -16), "low": "ground", "hF": Vector3(-1, 6, 0), "hB": Vector3(-1, 9, 0)}],
		[10, "io", {}],
		[13, "q", {"low": "hang", "x": Vector2(-1, -10), "fB": Vector3(-1, -1.5, 62)}],
		[18, "io", {"low": 66.0, "x": Vector2(-1, -8), "fF": Vector3(-1, -1.5, 40)}],
		[18, "io", {"low": 47.0, "x": Vector2(-1, -4), "fF": null, "fB": Vector3(-1, -1.5, 36)}],
		[20, "io", {"low": 40.0, "x": Vector2(-1, 2), "fF": Vector3(0, 0, 0), "hF": Vector3(0, 6, 0), "hB": Vector3(1, 0, 0)}],
		[16, "io", {"low": 43.0, "x": Vector2(0, 0), "fF": Vector3(1, 4, 38), "fB": Vector3(-1, -3, 36), "hF": Vector3(1, 0, 0)}],
		[18, "io", {"low": 45.0, "x": Vector2(1, 1), "fB": Vector3(1, 6, 30), "hF": Vector3(0, 0, 0), "hB": Vector3(1, -2, 0)}],
		[13, "j", {"low": "ground", "x": Vector2(1, 13), "fF": null, "fB": null, "hF": null, "hB": null}],
		[8, "q", {}], [20, "io", {"x": Vector2(1, 15)}],
	],
	&"clip.mount": [
		[16, "io", {"x": Vector2(0, -8), "low": "ground", "hF": _POMMEL, "hB": _POMMEL_B}],
		[16, "io", {"fF": _STIRRUP}],
		[9, "io", {}],
		[18, "io", {"low": 39.0, "x": Vector2(0, 1)}],
		[16, "io", {}], [13, "io", {}], [5, "l", {}],
		[15, "io", {"low": SEAT_LOW, "x": Vector2(0, 0)}],
		[18, "io", {"hF": null, "hB": null}],
	],
	&"clip.dismount": [
		[18, "io", {"x": Vector2(0, 0), "low": SEAT_LOW, "fF": _STIRRUP, "hF": _POMMEL, "hB": _POMMEL_B}],
		[5, "l", {}],
		[12, "io", {"low": 39.0, "x": Vector2(0, 1)}],
		[18, "io", {}],
		[16, "io", {"low": "ground", "x": Vector2(0, -9), "hF": null}],
		[14, "io", {"fF": null, "home": true}],
		[18, "io", {"hB": null}],
	],
	&"clip.climb_down": [
		[20, "io", {"x": Vector2(-1, -9), "low": "ground", "hF": Vector3(-1, 2, 0), "hB": Vector3(-1, 3, 0)}],
		[24, "io", {"x": Vector2(-1, 0), "low": 21.0, "sinks": true, "hF": Vector3(-1, -3, 0), "hB": Vector3(-1, 3, 0)}],
		[18, "io", {"x": Vector2(-1, 11), "low": 56.0, "hF": Vector3(-1, 0, 0), "hB": Vector3(-1, 3, 0)}],
		[20, "io", {"x": Vector2(-0.4, 0), "low": 92.0}],
		[20, "j", {"x": Vector2(-0.3, 0), "low": 132.0, "hF": null, "hB": null}],
	],
	&"clip.climb_out": [
		[1, "l", {"x": Vector2(0.4, 0), "low": 132.0, "sinks": true}],
		[26, "io", {"low": 90.0, "hF": Vector3(1, -2, 0), "hB": Vector3(1, 0, 0)}],
		[20, "io", {"low": 60.0, "x": Vector2(1, -10)}],
		[20, "io", {"low": 40.0, "x": Vector2(1, -5), "fB": Vector3(1, -1, 0)}],
		[20, "io", {"low": "ground", "x": Vector2(1, 6), "sinks": false, "fB": null, "hF": Vector3(1, 13, 0), "hB": Vector3(1, 15, 0)}],
		[18, "io", {"x": Vector2(1, 12), "hF": null, "hB": null}], [16, "io", {}],
	],
}
