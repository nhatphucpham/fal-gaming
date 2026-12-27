class_name SideCaneClips
extends RefCounted
## With a cane, as SideKeys lists for any body, see SideCane for how it is
## held: "plant" 1 its tip stands at "kx", "ky" and the hand follows; 0 it goes
## where the hand holds it, its tip towards "sa" (0 down, 90 ahead, 180 up).
## The blows are an old man's: a tap, a scolding beating, one great swing that
## nearly throws him over. A broom is swung the same way.

const LOOP_FRAMES: Dictionary[StringName, float] = {&"clip.cane_stand": 300.0, &"clip.cane_guard": 84.0, &"clip.broom_stand": 100.0}
const CLIPS: Dictionary[StringName, Array] = {
	&"clip.cane_stand": [
		[16, "io", {"hF": {"hip": Vector2(-8.4, -5)}, "hB": Vector2(3.34, 29.7), "fx": -3.28, "gx": 3.72, "plant": 1, "hold": 2, "gF": 7.66, "kx": 23, "sa": 9}],
		[50, "io", {"sp": 4, "bd": 1, "hy": 49.3, "hd": 1}], [46, "io", {"sp": 3, "bd": 0, "hy": 50.1, "hd": 0}], [26, "io", {"hd": -9}], [50, "io", {"hd": -10, "sp": 2}], [22, "io", {"hd": 4}], [12, "io", {"hd": 8}],
		[12, "io", {"hd": 3}], [12, "io", {"hd": 7, "eyes": 2}], [14, "io", {"hd": 2}], [30, "io", {"sp": 4}], [26, "io", {"sp": 3, "hd": 0, "eyes": 0}],
	],
	&"clip.cane_scold": [
		[16, "io", {"hF": Vector2(3.34, 29.7), "hB": {"hip": Vector2(-8.4, -5)}, "fx": -3.28, "gx": 3.72, "plant": 1, "hold": 2, "gF": 7.66, "kx": 23, "sa": 9}],
		[14, "l", {"brow": 2, "lips": 2}], [10, "q", {"ky": 7.66, "hd": -4}], [5, "j", {"ky": 0, "hd": 3, "bd": 3}], [8, "io", {"bd": 0}], [10, "q", {"ky": 7.66, "hd": -4}], [5, "j", {"ky": 0, "hd": 3, "bd": 3}],
		[8, "io", {"bd": 0}], [4, "l", {}], [22, "io", {"kx": 74.4, "ky": 82, "sa": 102, "lips": 4, "sp": 7, "hd": -6}],
		[8, "io", {"ky": 91.9, "sa": 107, "hd": -8}], [8, "io", {"ky": 77.7, "sa": 98, "lips": 5, "hd": -3, "bd": 3}], [8, "io", {"ky": 91.9, "sa": 107, "lips": 4, "hd": -8, "bd": 0}],
		[8, "io", {"ky": 77.7, "sa": 98, "lips": 5, "hd": -3, "bd": 3}], [8, "io", {"ky": 91.9, "sa": 107, "lips": 4, "hd": -8, "bd": 0}], [8, "io", {"ky": 77.7, "sa": 98, "lips": 5, "hd": -3, "bd": 3}],
		[12, "l", {"lips": 2}], [24, "io", {"kx": 23, "ky": 0, "sa": 9, "sp": 3, "bd": 0}], [14, "io", {"puff": 1, "lips": 5, "eyes": 1, "hd": 3}], [24, "l", {}], [14, "io", {"puff": 0, "lips": 4, "hd": 6, "bd": 3}],
		[28, "io", {"bd": 0, "hd": 0, "eyes": 0, "lips": 0, "brow": 0}], [16, "l", {}],
	],
	# Up over the shoulder, down on the head.
	&"clip.cane_tap": [
		[16, "o", {"hold": 2, "gF": 7.66, "plant": 0, "two": 0, "open": 0, "hx": -3, "hy": 47.5, "sp": -4, "bd": -4, "hd": 2, "tw": -0.8, "fx": -11, "gx": 10, "hF": Vector2(-3, -24), "hB": Vector2(20, 12), "sa": 214, "mood": 1, "brow": 2}],
		[5, "l", {}],
		[5, "j", {"x": 30, "hx": 3, "hy": 46, "sp": 17, "bd": 6, "hd": -12, "tw": 0.8, "fx": -17, "fa": 20, "gx": 17, "hF": Vector2(27, -4), "hB": Vector2(-10, 24), "sa": 93, "mood": 2, "ghost": 1}, {"jet": "F", "pow": 6}],
		[12, "l", {"ghost": 0}],
		[18, "io", {"x": 0, "hx": 0, "hy": 49.4, "sp": 4, "bd": 0, "hd": 0, "tw": 0, "fx": -4, "fa": 0, "gx": 5, "hF": Vector2(17, 21), "hB": Vector2(3.3, 29.7), "sa": 12, "mood": 0, "brow": 0}],
	],
	# Three raps, high and low, then a jab.
	&"clip.cane_beat": [
		[14, "o", {"hold": 2, "gF": 7.66, "plant": 0, "two": 0, "open": 0, "hx": -3, "hy": 47.5, "sp": -4, "bd": -4, "hd": 2, "tw": -0.8, "fx": -11, "gx": 10, "hF": Vector2(-3, -24), "hB": Vector2(20, 12), "sa": 214, "mood": 1, "brow": 2}],
		[5, "j", {"x": 30, "hx": 3, "hy": 46, "sp": 16, "bd": 5, "hd": -11, "tw": 0.8, "fx": -17, "fa": 20, "gx": 17, "hF": Vector2(27, -4), "hB": Vector2(-10, 24), "sa": 93, "mood": 2, "ghost": 1}, {"jet": "F", "pow": 5}],
		[5, "l", {"ghost": 0}],
		[8, "q", {"x": 24, "hy": 47.4, "sp": 4, "bd": 0, "hd": -4, "tw": -0.4, "hF": Vector2(6, -22), "sa": 186}],
		[4, "j", {"x": 31, "hy": 45.6, "sp": 18, "bd": 6, "hd": -12, "tw": 0.8, "hF": Vector2(26, 2), "sa": 88, "ghost": 1}, {"jet": "F", "pow": 5}],
		[5, "l", {"ghost": 0}],
		[8, "q", {"x": 24, "hy": 47.4, "sp": 4, "bd": 0, "hd": -4, "tw": -0.6, "hF": Vector2(4, -23), "sa": 192}],
		[4, "j", {"x": 32, "hy": 45.4, "sp": 19, "bd": 6, "hd": -12, "tw": 0.8, "hF": Vector2(27, -2), "sa": 91, "ghost": 1}, {"jet": "F", "pow": 5}],
		[6, "l", {"ghost": 0}],
		[12, "o", {"x": 22, "hx": -5, "hy": 46, "sp": 6, "bd": 0, "hd": -4, "tw": -1, "fx": -15, "fa": 0, "gx": 14, "hF": Vector2(-11, 19), "sa": 92}],
		[4, "l", {}],
		[4, "j", {"x": 34, "hx": 4, "hy": 45.4, "sp": 18, "bd": 5, "hd": -14, "tw": 1, "fx": -19, "fa": 24, "gx": 18, "hF": Vector2(28, 5), "sa": 90, "ghost": 1}, {"jet": "F", "line": 1, "pow": 8}],
		[14, "l", {"ghost": 0}],
		[20, "io", {"x": 0, "hx": 0, "hy": 49.4, "sp": 4, "bd": 0, "hd": 0, "tw": 0, "fx": -4, "fa": 0, "gx": 5, "hF": Vector2(17, 21), "hB": Vector2(3.3, 29.7), "sa": 12, "mood": 0, "brow": 0}],
	],
	# He leans on it, puffs, whirls it before him and brings it down with both
	# hands, then has to catch his breath.
	&"clip.cane_critical": [
		[16, "io", {"hold": 2, "gF": 7.66, "plant": 1, "open": 0, "kx": 22, "sa": 9, "hx": 1, "hy": 48, "sp": 10, "bd": 4, "hd": 4, "fx": -6, "gx": 6, "hF": Vector2(17, 21), "hB": {"hip": Vector2(-8.4, -5)}, "puff": 1, "lips": 5, "brow": 2, "mood": 1}],
		[14, "l", {}],
		[8, "io", {"plant": 0, "hy": 48, "sp": 2, "bd": 0, "hd": -4, "fx": -11, "gx": 10, "hF": Vector2(20, 6), "hB": Vector2(-8, 26), "sa": 60, "puff": 0}],
		[30, "l", {"sa": 780, "hF": Vector2(19, 2)}, {"jet": "F"}],
		[12, "o", {"x": 8, "hx": -4, "hy": 46.4, "sp": -8, "bd": -6, "hd": 6, "tw": -0.4, "hF": Vector2(3, -23.5), "hB": Vector2(4, -25), "two": 1, "span": 6, "sa": 930, "mood": 2}],
		[8, "l", {"hx": -5, "sp": -10}],
		[5, "j", {"x": 40, "hx": 4, "hy": 43.4, "sp": 26, "bd": 9, "hd": -20, "tw": 0.4, "fx": -20, "fa": 24, "gx": 19, "hF": Vector2(25, 5), "sa": 804, "ghost": 1}, {"jet": "F", "pow": 13}],
		[16, "l", {"ghost": 0}],
		[8, "io", {"hF": Vector2(24, 0), "sa": 814, "sp": 22}], [3, "j", {"x": 42, "hF": Vector2(25, 7), "sa": 802, "sp": 27, "ghost": 1}, {"jet": "F", "pow": 7}],
		[12, "l", {"ghost": 0}],
		[24, "io", {"x": 0, "hx": 2, "hy": 47, "sp": 16, "bd": 6, "hd": 6, "tw": 0, "two": 0, "fx": -5, "fa": 0, "gx": 6, "hF": Vector2(17, 19), "hB": {"hip": Vector2(-8.4, -5)}, "sa": 731, "mood": 0, "brow": 0, "lips": 4, "eyes": 3}],
		[10, "io", {"bd": 9, "hy": 46.4}], [12, "io", {"bd": 6, "hy": 47}], [10, "io", {"bd": 9, "hy": 46.4}], [18, "io", {"bd": 0, "sp": 4, "hd": 0, "hx": 0, "hy": 49.4, "eyes": 0, "lips": 0}],
	],
	&"clip.cane_guard": [
		[14, "io", {"hold": 2, "plant": 0, "two": 1, "span": 22, "gF": 10, "open": 0, "hx": -2, "hy": 47, "sp": 6, "bd": 3, "hd": -4, "fx": -10, "gx": 9, "hF": Vector2(13, 3), "hB": Vector2(20, -4), "sa": 136, "mood": 1, "brow": 2}],
		[42, "io", {"hy": 46.4, "sp": 7, "hF": Vector2(12.6, 4)}], [42, "io", {"hy": 47, "sp": 6, "hF": Vector2(13, 3)}],
	],
	# Two small steps back, the cane feeling for the ground behind them.
	&"clip.cane_slip": [
		[6, "q", {"hold": 2, "gF": 7.66, "plant": 0, "open": 0, "hy": 46, "sp": 10, "hd": -6, "fx": -9, "gx": 9, "hF": Vector2(18, 10), "hB": Vector2(16, 16), "sa": 70, "brow": 3, "lips": 3}],
		[8, "l", {"x": -14, "hx": -3, "hy": 47, "sp": 2, "bd": -2, "fx": -13, "fy": 2, "gx": 4, "gy": 3, "hB": Vector2(20, 2)}], [6, "l", {"x": -24, "fy": 0, "gx": 2, "gy": 0}],
		[8, "l", {"x": -34, "fx": -8, "fy": 2, "gx": 7, "sp": 4}], [6, "o", {"x": -40, "fx": -6, "fy": 0, "gx": 7}],
		[18, "io", {"hx": 0, "hy": 49.4, "sp": 4, "bd": 0, "hd": 0, "hF": Vector2(17, 21), "hB": Vector2(3.3, 29.7), "sa": 12, "brow": 0, "lips": 0}],
	],
	&"clip.cane_raise": [
		[14, "io", {"hold": 2, "gF": 7.66, "plant": 0, "two": 0, "open": 0, "hy": 49.8, "sp": -1, "bd": -4, "hd": -8, "tw": 0.4, "hF": Vector2(10, -28), "hB": {"hip": Vector2(-8.4, -5)}, "sa": 168, "lips": 1}],
		[10, "io", {"hF": Vector2(12, -26), "sa": 160}], [10, "io", {"hF": Vector2(9, -28.4), "sa": 172}], [10, "io", {"hF": Vector2(12, -26), "sa": 160}], [14, "io", {"hF": Vector2(10, -28), "sa": 168}],
	],
	&"clip.cane_stagger": [
		[4, "o", {"hold": 2, "plant": 0, "two": 1, "span": 22, "gF": 10, "open": 0, "hx": -5, "hy": 45.6, "sp": -6, "bd": -2, "hd": 6, "fx": -14, "gx": 9, "hF": Vector2(9, 6), "hB": Vector2(16, 0), "sa": 150, "eyes": 3, "lips": 2, "mood": 1}],
		[20, "io", {"hx": -2, "hy": 47, "sp": 6, "bd": 3, "hd": -4, "fx": -10, "hF": Vector2(13, 3), "sa": 136, "eyes": 0}],
	],
	&"clip.cane_point": [
		[14, "io", {"hold": 2, "gF": 7.66, "plant": 0, "two": 0, "open": 0, "hF": Vector2(12, 12), "hB": {"hip": Vector2(-8.4, -5)}, "sa": 60, "sp": 4}],
		[10, "o", {"hF": Vector2(26, -2), "sa": 96, "sp": 8, "hd": -5, "tw": 0.5}], [34, "l", {"sa": 97}],
	],
	&"clip.broom_stand": [
		[16, "io", {"hold": 3, "plant": 1, "two": 0, "gF": 24, "kx": 21, "sa": 6, "fx": -3.28, "gx": 3.72, "hF": Vector2(17, 21), "hB": {"hip": Vector2(-8.4, -5)}}],
		[50, "io", {"sp": 4, "bd": 1, "hy": 49.3, "hd": 1}], [50, "io", {"sp": 3, "bd": 0, "hy": 50.1, "hd": 0}],
	],
}
