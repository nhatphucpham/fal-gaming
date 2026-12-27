class_name SideBladeClips
extends RefCounted
## How a swordsman uses a sword: one hand on a long hilt, the other shaping
## the pose or pressing on the sword wrist. Short wind-ups, blows of three
## to five frames, a still moment, then he lets go of all tension. Only the
## last blow of a chain and the critical take both hands. A blow of one hand
## lands with the arm stretched out and the blade some 12 degrees above the
## forearm, so the wrist stays firm (SideHaft). Keys as in
## SideKeys; the body's `manners` put them in place of the common ones.

const LOOP_FRAMES: Dictionary[StringName, float] = {&"clip.blade_guard": 146.0, &"clip.shield_guard": 88.0}
## Frames on which blows land.
const HITS: Dictionary[StringName, Array] = {
	&"clip.blade_cut": [34], &"clip.draw_cut": [34], &"clip.blade_combo": [34, 53, 82, 108], &"clip.blade_critical": [133, 235],
}
## What a clip starts with when the sword is out already, in place of its
## first keys (as many as given), in the same time.
const DRAWN_OPENINGS: Dictionary[StringName, Array] = {
	&"clip.blade_cut": [5, _WIND_UP], &"clip.draw_cut": [5, _WIND_UP], &"clip.blade_combo": [3, _READY], &"clip.blade_critical": [3, _READY], &"clip.blade_guard": [3, _READY],
	&"clip.shield_guard": [3, _READY],
}
const CLIPS: Dictionary[StringName, Array] = {
	# The shield before chest and chin, the blade held back above it.
	&"clip.shield_guard": [
		[8, "io", {"x": 0, "y": 0, "rot": 0, "yaw": 0, "sp": 8, "bd": 3, "hd": -6, "tw": 0, "fa": 0, "ga": 0, "sc": 0, "sb": 0, "duo": 0, "hx": 0, "hy": 48.1, "fx": -8.7, "fy": 0, "gx": 9.6, "gy": 0, "sheathed": 1, "mood": 1, "eyes": 0, "hF": "hilt", "hB": "scab", "ghost": 0, "held": 0.95}],
		[4, "j", {"sb": 7, "sheathed": 0, "pull": 1, "hF": "draw"}],
		[6, "o", {"sp": 4, "bd": 1, "hd": -3, "sb": 0, "hy": 47.1, "fx": -11.5, "gx": 10.6, "pull": 0, "hF": Vector2(26.8, 8.6), "hB": Vector2(10, 16)}, {"blade": 116}],
		[14, "io", {"sp": 9, "bd": 4, "hd": -8, "tw": -0.5, "hx": -2, "hy": 45.6, "fx": -15, "gx": 13, "hF": Vector2(-13, 14), "hB": Vector2(24, 4)}, {"blade": 128}],
		[44, "io", {"hy": 45, "sp": 10, "hB": Vector2(23.4, 5)}, {"blade": 126}],
		[44, "io", {"hy": 45.6, "sp": 9, "hB": Vector2(24, 4)}, {"blade": 128}],
	],
	&"clip.blade_guard": [
		[8, "io", {"x": 0, "y": 0, "rot": 0, "yaw": 0, "sp": 8, "bd": 3, "hd": -6, "tw": 0, "fa": 0, "ga": 0, "sc": 0, "sb": 0, "duo": 0, "hx": 0, "hy": 48.1, "fx": -8.7, "fy": 0, "gx": 9.6, "gy": 0, "sheathed": 1, "mood": 1, "eyes": 0, "hF": "hilt", "hB": "scab", "ghost": 0, "held": 0.95}],
		[4, "j", {"sb": 7, "sheathed": 0, "pull": 1, "hF": "draw"}],
		[6, "o", {"sp": 4, "bd": 1, "hd": -3, "sb": 0, "hy": 47.1, "fx": -11.5, "gx": 10.6, "pull": 0, "hF": Vector2(26.8, 8.6), "hB": Vector2(-22, 21.8)}, {"blade": 116}],
		[40, "io", {"sp": 5, "hy": 46.7}, {"blade": 114}],
		[20, "io", {"bd": 2, "hd": -4, "tw": -0.6, "hx": -2.9, "hy": 45.6, "fx": -13.5, "hF": Vector2(-12.1, 25.2), "hB": Vector2(28, -0.9)}, {"blade": -62}],
		[46, "io", {"hy": 45.2}, {"blade": -60}],
		[16, "io", {"sp": 4, "bd": 1, "hd": -3, "tw": 0, "hx": 0, "hy": 47.1, "fx": -11.5, "hF": Vector2(26.8, 8.6), "hB": Vector2(-22, 21.8)}, {"blade": 116}],
		[24, "l", {}],
	],
	&"clip.blade_cut": [
		[8, "io", {"x": 0, "y": 0, "rot": 0, "yaw": 0, "sp": 8, "bd": 3, "hd": -6, "tw": 0, "fa": 0, "ga": 0, "sc": 0, "sb": 0, "duo": 0, "hx": 0, "hy": 48.1, "fx": -8.7, "fy": 0, "gx": 9.6, "gy": 0, "sheathed": 1, "mood": 1, "eyes": 0, "hF": "hilt", "hB": "scab", "ghost": 0, "held": 0.95}],
		[4, "l", {}],
		[9, "io", {"sp": 17, "bd": 7, "hd": -14, "sc": 6, "hy": 45.6, "fx": -11.5, "gx": 10.6}],
		[6, "l", {}],
		[3, "j", {"sp": 12, "sb": 7, "sheathed": 0, "pull": 1, "hF": "draw"}],
		[4, "o", {"x": 72, "sp": 7, "bd": 2, "hd": -4, "tw": 0.3, "fa": 22, "sc": 0, "sb": 0, "hx": 2.9, "hy": 42.7, "fx": -22.1, "gx": 16.3, "pull": 0, "hF": Vector2(29.3, -11.3), "hB": Vector2(23.1, -11.2), "ghost": 1}, {"blade": 123.6, "lead": 1, "fx": [["puff", 4, 0], ["stomp", 0, 0, 0, 0.6]]}],
		[14, "l", {"ghost": 0}],
		[7, "q", {"x": 30, "y": 8, "sp": 4, "bd": 0, "hd": -2, "tw": 0, "fa": 24, "ga": -6, "hx": 0, "hy": 48.1, "fx": -5.8, "fy": 3.8, "gx": 10.6, "gy": 4.8, "hF": Vector2(12.4, 28.3), "hB": Vector2(-22, 21.8)}, {"blade": 64}],
		[6, "j", {"x": 0, "y": 0, "sp": 8, "bd": 3, "hd": -5, "fa": 0, "ga": 0, "hy": 46.5, "fx": -10.6, "fy": 0, "gx": 9.6, "gy": 0}, {"blade": 46}],
		[15, "io", {"sp": 4, "bd": 5, "hd": -2, "hy": 48.7, "fx": -8.7, "gx": 7.7, "hF": Vector2(5.9, 30.7), "hB": Vector2(11.9, 28.9), "held": 0.7}, {"blade": 33}],
		[8, "io", {"sp": 3, "bd": 0, "hd": 0, "hy": 49, "fx": -6.7, "hF": Vector2(17.8, 22.4), "hB": "scab", "held": 0.95}, {"blade": 38}],
		[3, "l", {}],
		[10, "io", {"hd": 6, "sc": 10, "sb": 3, "hF": "draw"}],
		[10, "io", {"sc": 0, "sb": 0, "pull": 1, "hF": "hilt"}],
		[3, "o", {"pull": 0, "sheathed": 1, "hd": 2}, {"fx": [["click", 0, 0]]}],
		[16, "io", {"sp": 1, "hd": 0, "hy": 50, "fx": -3.4, "gx": 3.8, "mood": 0, "hF": Vector2(2.8, 29.9)}],
	],
	# The same cut on the spot: what it sends flying goes the rest of the way.
	&"clip.draw_cut": [
		[8, "io", {"x": 0, "y": 0, "rot": 0, "yaw": 0, "sp": 8, "bd": 3, "hd": -6, "tw": 0, "fa": 0, "ga": 0, "sc": 0, "sb": 0, "duo": 0, "hx": 0, "hy": 48.1, "fx": -8.7, "fy": 0, "gx": 9.6, "gy": 0, "sheathed": 1, "mood": 1, "eyes": 0, "hF": "hilt", "hB": "scab", "ghost": 0, "held": 0.95}],
		[4, "l", {}],
		[9, "io", {"sp": 17, "bd": 7, "hd": -14, "sc": 6, "hy": 45.6, "fx": -11.5, "gx": 10.6}],
		[6, "l", {}],
		[3, "j", {"sp": 12, "sb": 7, "sheathed": 0, "pull": 1, "hF": "draw"}],
		[4, "o", {"x": 20, "sp": 7, "bd": 2, "hd": -4, "tw": 0.3, "fa": 22, "sc": 0, "sb": 0, "hx": 2.9, "hy": 42.7, "fx": -22.1, "gx": 16.3, "pull": 0, "hF": Vector2(29.3, -11.3), "hB": Vector2(23.1, -11.2), "ghost": 1}, {"blade": 123.6, "lead": 1, "fx": [["puff", 4, 0], ["stomp", 0, 0, 0, 0.6]]}],
		[14, "l", {"ghost": 0}],
		[7, "q", {"x": 12, "y": 8, "sp": 4, "bd": 0, "hd": -2, "tw": 0, "fa": 24, "ga": -6, "hx": 0, "hy": 48.1, "fx": -5.8, "fy": 3.8, "gx": 10.6, "gy": 4.8, "hF": Vector2(12.4, 28.3), "hB": Vector2(-22, 21.8)}, {"blade": 64}],
		[6, "j", {"x": 0, "y": 0, "sp": 8, "bd": 3, "hd": -5, "fa": 0, "ga": 0, "hy": 46.5, "fx": -10.6, "fy": 0, "gx": 9.6, "gy": 0}, {"blade": 46}],
		[15, "io", {"sp": 4, "bd": 5, "hd": -2, "hy": 48.7, "fx": -8.7, "gx": 7.7, "hF": Vector2(5.9, 30.7), "hB": Vector2(11.9, 28.9), "held": 0.7}, {"blade": 33}],
		[8, "io", {"sp": 3, "bd": 0, "hd": 0, "hy": 49, "fx": -6.7, "hF": Vector2(17.8, 22.4), "hB": "scab", "held": 0.95}, {"blade": 38}],
		[3, "l", {}],
		[10, "io", {"hd": 6, "sc": 10, "sb": 3, "hF": "draw"}],
		[10, "io", {"sc": 0, "sb": 0, "pull": 1, "hF": "hilt"}],
		[3, "o", {"pull": 0, "sheathed": 1, "hd": 2}, {"fx": [["click", 0, 0]]}],
		[16, "io", {"sp": 1, "hd": 0, "hy": 50, "fx": -3.4, "gx": 3.8, "mood": 0, "hF": Vector2(2.8, 29.9)}],
	],
	&"clip.blade_combo": [
		[8, "io", {"x": 0, "y": 0, "rot": 0, "yaw": 0, "sp": 8, "bd": 3, "hd": -6, "tw": 0, "fa": 0, "ga": 0, "sc": 0, "sb": 0, "duo": 0, "hx": 0, "hy": 48.1, "fx": -8.7, "fy": 0, "gx": 9.6, "gy": 0, "sheathed": 1, "mood": 1, "eyes": 0, "hF": "hilt", "hB": "scab", "ghost": 0, "held": 0.95}],
		[4, "j", {"sb": 7, "sheathed": 0, "pull": 1, "hF": "draw"}],
		[6, "o", {"sp": 4, "bd": 1, "hd": -3, "sb": 0, "hy": 47.1, "fx": -11.5, "gx": 10.6, "pull": 0, "hF": Vector2(26.8, 8.6), "hB": Vector2(-22, 21.8)}, {"blade": 116}],
		[4, "l", {}],
		[8, "io", {"sp": -10, "bd": -4, "hd": 6, "tw": -0.7, "hx": -2.9, "hF": Vector2(16.3, -24.3), "hB": Vector2(28, -0.9)}, {"blade": 228}],
		[4, "o", {"x": 74, "sp": 14, "bd": 5, "hd": -11, "tw": 0.3, "fa": 22, "hx": 2.9, "hy": 42.7, "fx": -22.1, "gx": 16.3, "hF": Vector2(26.3, 17.1), "hB": Vector2(23.1, 11.5), "ghost": 1}, {"blade": 69.6, "lead": 1, "fx": [["stomp", 0, 0, 0, 0.6]]}],
		[9, "l", {"ghost": 0}],
		[6, "io", {"sp": 18, "tw": -0.7, "hx": -2.9, "hy": 44.6, "hF": Vector2(2.8, 26.1), "hB": Vector2(24.7, 18.8)}, {"blade": -52}],
		[4, "o", {"x": 77, "sp": -2, "bd": -3, "hd": 0, "tw": 0.3, "fa": 16, "hx": 2.9, "hy": 45.2, "fx": -17.3, "gx": 13.5, "hF": Vector2(28.5, -13.3), "hB": Vector2(22.2, -13), "ghost": 0.5}, {"blade": 127.6, "lead": 1, "fx": [["stomp", 0, 0, 0, 0.6]]}],
		[8, "l", {"ghost": 0}],
		[6, "io", {"yaw": -26, "sp": 4, "tw": -0.7, "fa": 0, "hx": -2.9, "hy": 47.7, "fx": -4.8, "gx": 5.8, "hF": Vector2(24.2, 5.6), "hB": Vector2(28, -0.9)}, {"blade": 91}],
		[12, "l", {"x": 81, "yaw": 360, "sp": 7, "tw": 0.3, "hx": 2.9, "hF": Vector2(31.2, 3.8), "hB": Vector2(25.9, 0.4), "ghost": 0.5}, {"blade": 95.6}],
		[3, "o", {"sp": 12, "bd": 4, "hd": -9, "fa": 22, "hy": 42.7, "fx": -22.1, "gx": 16.3, "hB": Vector2(25.8, 0.6)}, {"blade": 95.6, "lead": 1, "fx": [["stomp", 0, 0, 0, 0.6]]}],
		[9, "l", {"ghost": 0}],
		[9, "io", {"sp": -9, "bd": -4, "hd": 6, "fa": 0, "duo": 1, "hx": -2.9, "hy": 49.6, "fx": -4.8, "gx": 5.8, "hF": Vector2(14, -24.3), "hB": Vector2(19.1, -20.6)}, {"blade": 236}],
		[4, "l", {}],
		[4, "o", {"x": 88, "sp": 11, "bd": 4, "hd": -2, "tw": 1.25, "fa": 16, "hx": 1.9, "hy": 46.3, "fx": -19.2, "gx": 12.5, "hF": Vector2(12.5, 26.7), "hB": Vector2(17.6, 19.9), "ghost": 0.5}, {"blade": 25, "sweep": -211, "lead": 1, "fx": [["gust", 30, 0], ["stomp", 0, 0, 0, 1]]}],
		[14, "l", {"ghost": 0}],
		[15, "io", {"sp": 4, "bd": 5, "tw": 0, "fa": 0, "duo": 0, "hx": 0, "hy": 48.7, "fx": -8.7, "gx": 7.7, "hF": Vector2(5.9, 30.7), "hB": Vector2(11.9, 28.9), "held": 0.7}, {"blade": 33}],
		[7, "q", {"x": 30, "y": 8, "bd": 0, "fa": 24, "ga": -6, "hy": 48.1, "fx": -5.8, "fy": 3.8, "gx": 10.6, "gy": 4.8, "hF": Vector2(12.4, 28.3), "hB": Vector2(-22, 21.8), "held": 0.95}, {"blade": 64}],
		[6, "j", {"x": 0, "y": 0, "sp": 8, "bd": 3, "hd": -5, "fa": 0, "ga": 0, "hy": 46.5, "fx": -10.6, "fy": 0, "gx": 9.6, "gy": 0}, {"blade": 46}],
		[8, "io", {"sp": 3, "bd": 0, "hd": 0, "hy": 49, "fx": -6.7, "gx": 7.7, "hF": Vector2(17.8, 22.4), "hB": "scab"}, {"blade": 38}],
		[3, "l", {}],
		[10, "io", {"hd": 6, "sc": 10, "sb": 3, "hF": "draw"}],
		[10, "io", {"sc": 0, "sb": 0, "pull": 1, "hF": "hilt"}],
		[3, "o", {"pull": 0, "sheathed": 1, "hd": 2}, {"fx": [["click", 0, 0]]}],
		[16, "io", {"sp": 1, "hd": 0, "hy": 50, "fx": -3.4, "gx": 3.8, "mood": 0, "hF": Vector2(2.8, 29.9)}],
	],
	&"clip.blade_critical": [
		[8, "io", {"x": 0, "y": 0, "rot": 0, "yaw": 0, "sp": 8, "bd": 3, "hd": -6, "tw": 0, "fa": 0, "ga": 0, "sc": 0, "sb": 0, "duo": 0, "hx": 0, "hy": 48.1, "fx": -8.7, "fy": 0, "gx": 9.6, "gy": 0, "sheathed": 1, "mood": 1, "eyes": 0, "hF": "hilt", "hB": "scab", "ghost": 0, "held": 0.95}],
		[4, "j", {"sb": 7, "sheathed": 0, "pull": 1, "hF": "draw"}],
		[6, "o", {"sp": 4, "bd": 1, "hd": -3, "sb": 0, "hy": 47.1, "fx": -11.5, "gx": 10.6, "pull": 0, "hF": Vector2(26.8, 8.6), "hB": Vector2(-22, 21.8)}, {"blade": 116}],
		[6, "l", {}],
		[18, "io", {"sp": 25, "bd": 9, "hd": -22, "tw": -0.8, "fa": 14, "sc": 14, "duo": 1, "hx": -1.9, "hy": 41.9, "fx": -19.2, "gx": 13.5, "hF": Vector2(-6.5, 28), "hB": Vector2(-6.9, 21.7)}, {"blade": -72, "fx": [["ink", 0, 0]]}],
		[16, "l", {}],
		[16, "io", {"sp": -5, "bd": -3, "hd": 2, "tw": 0.5, "fa": 4, "sc": 0, "hx": 1, "hy": 48.5, "fx": -12.5, "gx": 8.7, "hF": Vector2(21.5, -21.5), "hB": Vector2(20.1, -14.3)}, {"blade": 166, "sweep": 238, "fx": [["glint", 0, 0]]}],
		[22, "l", {}],
		[7, "io", {"sp": 14, "bd": 7, "hd": -12, "fa": 8, "hx": -1.9, "hy": 39.4, "fx": -8.7, "hF": Vector2(22.3, -13), "hB": Vector2(21.3, -7.5)}, {"blade": 150}],
		[2, "l", {}],
		[9, "q", {"x": 28, "y": 34, "yaw": 330, "sp": 4, "bd": 2, "hd": 0, "fa": 34, "ga": 16, "tw": 0.45, "hx": 0, "hy": 48.1, "fx": -4.8, "fy": 8.7, "gx": 6.7, "gy": 19.2, "hF": Vector2(29.3, 3.1), "hB": Vector2(25.5, 1.7), "ghost": 0.5}, {"blade": 84, "e": {"yaw": "l", "x": "l"}, "fx": [["puff", 0, 0]]}],
		[6, "l", {"x": 46, "y": 42, "yaw": 540, "tw": 0.45, "hF": Vector2(29.4, -2.1), "hB": Vector2(25.4, -2.3)}, {"blade": 94}],
		[5, "l", {"x": 60, "y": 43, "yaw": 690, "sp": -8, "bd": -4, "hd": 5, "tw": 0, "hF": Vector2(16.8, -24.3), "hB": Vector2(17.3, -17.6), "ghost": 0}, {"blade": 224}],
		[4, "l", {"x": 80, "y": 20, "yaw": 720, "sp": 20, "bd": 8, "hd": -16, "tw": 0.45, "ga": 0, "fx": -9.6, "fy": 7.7, "gx": 11.5, "gy": 7.7, "hF": Vector2(27, -10), "hB": Vector2(23.5, -8), "ghost": 0.5}, {"blade": 128, "e": {"yaw": "o", "y": "q"}}],
		[4, "o", {"x": 176, "y": 0, "sp": 22, "hd": -18, "tw": 0.45, "fa": 22, "hx": 2.9, "hy": 41, "fx": -22.1, "fy": 0, "gx": 16.3, "gy": 0, "hF": Vector2(24.5, 16.5), "hB": Vector2(21.8, 13.4), "ghost": 2}, {"blade": 56, "lead": 1, "fx": [["gust", 38, 0], ["stomp", 0, 0, 0, 1]]}],
		[18, "l", {"ghost": 0}],
		[15, "io", {"sp": 4, "bd": 5, "hd": -2, "tw": 0, "fa": 0, "duo": 0, "hx": 0, "hy": 48.7, "fx": -8.7, "gx": 7.7, "hF": Vector2(5.9, 30.7), "hB": Vector2(11.9, 28.9), "held": 0.7}, {"blade": 33}],
		[18, "io", {"sp": 3, "bd": 0, "hd": 1, "hy": 48.5, "fx": -9.6, "gx": 8.7, "eyes": 1, "hF": Vector2(22.2, 3.7), "hB": Vector2(15.6, 6.4), "held": 0.95}, {"blade": 176}],
		[8, "l", {}],
		[9, "io", {"eyes": 0, "hF": Vector2(23.3, 14), "hB": "scab"}, {"blade": 72}],
		[8, "io", {"hd": 0, "hy": 49, "fx": -6.7, "gx": 7.7, "hF": Vector2(17.8, 22.4)}, {"blade": 38}],
		[3, "l", {}],
		[10, "io", {"hd": 6, "sc": 10, "sb": 3, "hF": "draw"}],
		[10, "io", {"sc": 0, "sb": 0, "pull": 1, "hF": "hilt"}],
		[3, "o", {"pull": 0, "sheathed": 1, "hd": 2, "eyes": 1}, {"fx": [["burst", 0, 0]]}],
		[40, "l", {}],
		[6, "o", {"yaw": 540, "eyes": 0}],
	],
}
const _WIND_UP: Array = [
	[21, "io", {"x": 0, "y": 0, "rot": 0, "yaw": 0, "sp": 17, "bd": 7, "hd": -14, "tw": 0, "fa": 0, "ga": 0, "sc": 0, "sb": 0, "duo": 0, "hx": 0, "hy": 45.6, "fx": -11.5, "fy": 0, "gx": 10.6, "gy": 0, "sheathed": 0, "mood": 1, "eyes": 0, "hF": Vector2(-8.4, 26.1), "hB": Vector2(28, -0.9), "ghost": 0, "held": 0.95}, {"blade": -58}],
	[6, "l", {"hy": 45}],
	[3, "j", {"sp": 12}, {"blade": -58}],
]
const _READY: Array = [
	[18, "io", {"x": 0, "y": 0, "rot": 0, "yaw": 0, "tw": 0, "fa": 0, "ga": 0, "sc": 0, "duo": 0, "hx": 0, "fy": 0, "gy": 0, "sheathed": 0, "mood": 1, "eyes": 0, "ghost": 0, "held": 0.95, "sp": 4, "bd": 1, "hd": -3, "sb": 0, "hy": 47.1, "fx": -11.5, "gx": 10.6, "pull": 0, "hF": Vector2(26.8, 8.6), "hB": Vector2(-22, 21.8)}, {"blade": 116}],
]


static func get_keys(clip_id: StringName, is_drawn: bool) -> Array:
	var keys := CLIPS[clip_id]
	if not is_drawn:
		return keys
	var opening := DRAWN_OPENINGS[clip_id]
	return (opening[1] as Array) + keys.slice(opening[0])
