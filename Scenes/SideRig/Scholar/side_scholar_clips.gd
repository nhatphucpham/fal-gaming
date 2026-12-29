class_name SideScholarClips
extends RefCounted
## How a well-mannered man stands and shows what he feels: a hand behind
## his back, hands joined for a deep bow, a sleeve before a laughing or
## weeping face, a sleeve flung in anger. Keys as in SideKeys; the body's
## `manners` put them in place of the common ones.

const LOOP_FRAMES: Dictionary[StringName, float] = {&"clip.scholar_stand": 298.0, &"clip.lead_stand": 110.0}
const CLIPS: Dictionary[StringName, Array] = {
	&"clip.lead_stand": [
		[14, "io", {"hy": 50.4, "sp": 1, "hd": 0, "fx": -2.4, "gx": 3.2, "hF": Vector2(1.4, 30.9), "hB": "scab"}], [54, "io", {"hy": 50.1, "bd": 1.4, "hd": 1}], [56, "io", {"hy": 50.4, "bd": 0, "hd": 0}],
	],
	&"clip.scholar_stand": [
		[20, "io", {"hy": 50, "sp": 1, "hd": -2, "fx": -3.5, "gx": 4, "hF": Vector2(-8.1, 20.2), "hB": Vector2(7.7, 27.3), "open": 1}],
		[56, "io", {"hy": 49.6, "bd": 1.4, "hd": -1}], [56, "io", {"hy": 50, "bd": 0, "hd": -3}], [30, "io", {"hd": -9}], [50, "io", {"hd": -8, "bd": 1.2, "hy": 49.7}],
		[30, "io", {"hd": 5, "bd": 0}], [40, "io", {"hd": 5}], [36, "io", {"hy": 50, "hd": -2}],
	],
	&"clip.scholar_bow": [
		[20, "io", {"hF": Vector2(16, 6.3), "hB": Vector2(16.8, 5.8), "fx": -1, "gx": 1.4, "open": 0}], [12, "io", {"hF": Vector2(16.8, 1.9), "hB": Vector2(17.5, 1.3), "hd": -2}],
		[26, "io", {"hx": -5, "hy": 49.4, "sp": 26, "bd": 12, "hd": 10, "hF": Vector2(17.3, 7.7), "hB": Vector2(18, 7.1), "eyes": 1}], [30, "l", {"hd": 11}],
		[26, "io", {"hx": 0, "hy": 50, "sp": 0, "bd": 0, "hd": -2, "hF": Vector2(16, 6.3), "hB": Vector2(16.8, 5.8), "eyes": 0}], [14, "l", {"hd": -1}],
	],
	&"clip.scholar_laugh": [
		[10, "io", {"eyes": 1, "hd": -3}], [16, "io", {"hB": Vector2(12.5, -4), "hF": Vector2(7.7, 21), "bd": 4, "hd": 5, "open": 0}],
		[7, "io", {"hy": 49.2, "bd": 6.4, "hd": 7}], [7, "io", {"hy": 50, "bd": 4, "hd": 4}], [7, "io", {"hy": 49.2, "bd": 6.4, "hd": 7}], [7, "io", {"hy": 50, "bd": 4, "hd": 4}],
		[7, "io", {"hy": 49.2, "bd": 6.4, "hd": 7}], [7, "io", {"hy": 50, "bd": 4, "hd": 4}], [7, "io", {"hy": 49.2, "bd": 6.4, "hd": 7}], [20, "io", {"hy": 50, "bd": 1, "hd": 0, "eyes": 0}],
	],
	&"clip.scholar_cry": [
		[24, "io", {"sp": 5, "bd": 10, "hd": 12, "hy": 49.2, "hF": Vector2(3.8, 28.4), "hB": Vector2(4.4, 28.4), "eyes": 1}], [20, "io", {"hF": Vector2(12.4, -13), "hd": 10, "open": 0}],
		[14, "io", {"hF": Vector2(8.8, -13.6), "hd": 12}], [14, "io", {"hF": Vector2(12.4, -13), "hd": 9}], [14, "io", {"hF": Vector2(8.8, -13.6), "hd": 12}], [14, "io", {"hF": Vector2(12.4, -13), "hd": 9}],
	],
	&"clip.scholar_think": [
		[24, "io", {"hB": Vector2(12.5, 14.4), "hF": Vector2(11.4, -4), "open": 0, "hd": 6, "bd": 3}], [26, "io", {"hd": 1}], [24, "io", {"hd": -4}], [20, "io", {"hd": 9}],
	],
	&"clip.scholar_rage": [
		[16, "io", {"hy": 48.6, "sp": 5, "bd": 5, "tw": -0.6, "hF": Vector2(16, 6), "hB": Vector2(6, 26), "fx": -7, "gx": 6, "mood": 1, "open": 0}],
		[7, "o", {"hy": 49.4, "sp": -3, "bd": -3, "hd": 4, "tw": 0.8, "hF": Vector2(-15, 24), "mood": 2}], [30, "l", {"sp": -2, "hF": Vector2(-13, 25), "mood": 1}],
	],
}
