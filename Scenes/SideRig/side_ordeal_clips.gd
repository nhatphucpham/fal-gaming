class_name SideOrdealClips
extends RefCounted
## Hanging on for one's life, as SideKeys lists for any body: down a rope, on
## it, cutting it, on a rock face, round a beast's neck; dragged by the leg,
## carried off, and binding the wound after it. Both hands are free for it.
## The rope is part of the figure (SideDeeds), what else one clings to is not.

const LOOP_FRAMES: Dictionary[StringName, float] = {&"clip.carry": 144.0, &"clip.rope_hang": 168.0, &"clip.climb_rock": 176.0, &"clip.cling": 142.0, &"clip.lifted": 176.0}
## Off the ground, for the camera to follow.
const RISEN: Array[StringName] = [&"clip.rope_down", &"clip.rope_hang", &"clip.cut_rope", &"clip.climb_rock", &"clip.cling", &"clip.lifted"]
## In these the near hand itself moves what it holds.
const WITH_IT: Array[StringName] = [&"clip.cut_rope", &"clip.cling"]

const _SIDE := Vector2(2.4, 31)
const _HOME: Dictionary = {"x": 0, "y": 0, "rot": 0, "hx": 0, "hy": 50, "sp": 3, "bd": 0, "hd": 0, "tw": 0, "fx": -4, "fy": 0, "fa": 0, "gx": 5, "gy": 0, "ga": 0, "hF": _SIDE, "hB": _SIDE, "open": 0.7, "shake": 0, "prop": 0, "feel": 0}
const _HANG: Dictionary = {"y": 36, "hx": -3, "hy": 50, "sp": 6, "bd": 2, "hd": -14, "fx": 8, "fy": 5, "fa": 40, "gx": 4, "gy": 1, "ga": 48, "hF": Vector2(11, -19), "hB": Vector2(9, -27), "open": 0, "held": 0.8, "prop": 22, "use": 0}
const _PRONE: Dictionary = {"hx": -7.7, "hy": 6.2, "sp": 83, "bd": -8, "hd": -8, "fx": -53.2, "fy": 1.5, "gx": -51.3, "gy": 1.5, "fa": 112, "ga": 112}
const _ON_BACK: Dictionary = {"x": 0, "y": 0, "hx": -6, "hy": 5.4, "sp": -90, "bd": 0, "hd": -42, "fx": 40, "fy": 3, "fa": -62, "gx": 40, "gy": 3, "ga": -62, "hF": Vector2(27, 4), "hB": Vector2(29, 1), "sc": -55}
const _SITTING: Dictionary = {"hx": -13, "hy": 8, "sp": 14, "bd": 10, "hd": 10, "fx": 26, "fy": 0, "fa": -20, "gx": 11, "gy": 0, "ga": 0}

static var _dragged: Array = [
	[6, "o", {"hx": -8, "hy": 40, "sp": 30, "bd": 10, "hd": -20, "fx": -26, "fy": 6, "fa": 30, "gx": -6, "gy": 0, "hF": Vector2(26, 6), "hB": Vector2(28, 0), "feel": 1, "open": 1, "held": 0.6, "shake": 0}],
	[12, "j", _PRONE.merged({"hF": Vector2(28, 3), "hB": Vector2(30, 2), "fy": 9, "fa": 100}, true), {"fx": [["dust", 26, 0, 0, 1.0]]}],
	[14, "io", {"hF": Vector2(20, 8), "hd": -20, "tw": 0.5, "gy": 5}, {"fx": [["dust", 20, 0, 0, 0.6]]}], [12, "io", {"hF": Vector2(29, 3), "hB": Vector2(20, 7), "tw": -0.5, "fy": 12, "gy": 1.5}],
	[14, "io", {"hB": Vector2(30, 2), "hF": Vector2(20, 8), "tw": 0.5, "fy": 8, "gy": 6, "feel": 3}, {"fx": [["dust", 20, 0, 0, 0.6]]}], [12, "io", {"hF": Vector2(29, 3), "hB": Vector2(20, 7), "tw": -0.5, "fy": 12, "gy": 1.5}],
	[14, "io", {"hB": Vector2(30, 2), "hF": Vector2(20, 8), "tw": 0.5, "fy": 8, "gy": 6, "feel": 1}, {"fx": [["dust", 20, 0, 0, 0.6]]}], [12, "io", {"hF": Vector2(29, 3), "tw": 0, "fy": 9, "gy": 1.5}],
	[16, "io", {"fy": 2, "hd": 14, "bd": -3, "hF": Vector2(27, 4), "feel": 2}], [20, "l", {}],
]

# Hands behind the back under somebody's thighs, bent under the weight.
const _BEARING: Dictionary = {"hy": 46.5, "hx": -3, "sp": 20, "bd": 10, "hd": -11, "fx": -5, "gx": 6, "hF": Vector2(4, 23.5), "hB": Vector2(5, 23.5), "wF": 20, "wB": 20, "oF": 0.4, "oB": 0.4}

static var clips: Dictionary[StringName, Array] = {
	# From above the picture hand under hand to the ground.
	&"clip.rope_down": [
		[1, "l", _HANG.merged({"y": 118}, true), {"cut": true}],
		[16, "io", {"y": 98, "hF": Vector2(9, -27), "hB": Vector2(11, -14), "fx": 9, "fy": 12}], [14, "io", {"y": 88, "hB": Vector2(8, -28), "fx": 5, "fy": 4}],
		[16, "io", {"y": 68, "hF": Vector2(11, -14), "hB": Vector2(9, -27), "gx": 9, "gy": 12}], [14, "io", {"y": 58, "hF": Vector2(8, -28), "gx": 5, "gy": 2}],
		[16, "io", {"y": 38, "hF": Vector2(9, -27), "hB": Vector2(11, -14), "fx": 9, "fy": 12}], [14, "io", {"y": 28, "hB": Vector2(8, -28), "fx": 5, "fy": 4}],
		[16, "io", {"y": 7, "hF": Vector2(11, -14), "hB": Vector2(9, -27), "fx": -2, "gx": 6, "gy": 1, "hd": 8}],
		[8, "j", {"y": 0, "hy": 45, "fx": -5, "fy": 0, "fa": 0, "gx": 6, "gy": 0, "ga": 0, "sp": 9}, {"fx": [["dust", 0, 0, 0, 0.6]]}],
		[16, "io", {"hy": 49, "hF": Vector2(14, 0), "hB": Vector2(12, -8), "hd": -12}], [16, "io", _HOME],
	],
	# Sways, the feet feel for something, the hands take a new hold.
	&"clip.rope_hang": [
		[14, "io", _HANG],
		[28, "io", {"rot": 2.5, "fx": 11, "fy": 9, "gx": 2}], [28, "io", {"rot": -1.5, "fx": 5, "fy": 3, "gx": 7, "gy": 6}],
		[14, "io", {"hF": Vector2(10, -25), "y": 35}], [14, "io", {"hB": Vector2(9, -29), "y": 38, "shake": 0.35}], [28, "io", {"rot": 2, "fx": 9, "fy": 7, "gx": 3, "gy": 2, "hd": 6}],
		[28, "io", {"rot": -1, "hF": Vector2(11, -19), "hB": Vector2(9, -27), "y": 36, "shake": 0}], [28, "io", {"rot": 0, "fx": 8, "fy": 5, "gx": 4, "gy": 1, "hd": -14}],
	],
	# Winds the rope round the far hand, sets a foot against the wall and saws
	# above that hand with what the near one holds. The third cut goes through.
	&"clip.cut_rope": [
		[16, "io", _HANG],
		[9, "io", {"hB": Vector2(14, -22), "hF": Vector2(9, -14)}], [8, "io", {"hB": Vector2(12, -15)}], [8, "io", {"hB": Vector2(6, -18)}], [10, "io", {"hB": Vector2(10, -20)}],
		[16, "io", {"gx": 23, "gy": 27, "ga": -45, "fx": 6, "fy": 3, "hx": -5, "sp": 0, "hF": Vector2(17, -21), "hd": -18, "use": 0.05}],
		[11, "io", {"hF": Vector2(7, -26), "use": 0.3}], [10, "io", {"hF": Vector2(17, -23)}], [9, "l", {"shake": 0.4}],
		[11, "io", {"hF": Vector2(7, -26), "use": 0.62, "y": 35}], [10, "io", {"hF": Vector2(17, -23)}], [12, "l", {"shake": 0.7, "hd": -22}],
		[7, "j", {"hF": Vector2(6, -26), "use": 0.94, "shake": 0}],
		[4, "l", {"use": 1, "y": 33, "feel": 3}],
		[11, "j", {"y": 0, "hx": -6, "hy": 34, "sp": -28, "bd": -6, "hd": 12, "fx": 16, "fy": 2, "fa": 10, "gx": 24, "gy": 6, "ga": -10, "hF": Vector2(20, -14), "hB": Vector2(20, -20)}],
		[10, "j", _ON_BACK.merged({"hF": Vector2(18, -12), "hB": Vector2(20, -16)}, true), {"fx": [["dust", -40, 0, 0, 1.2], ["dust", 10, 0, 0, 0.9]]}],
		[5, "q", {"hy": 8, "bd": 5, "feel": 1}], [6, "j", {"hy": 5.4, "bd": 0, "hF": Vector2(27, 4), "hB": Vector2(29, 1), "open": 0.8}], [30, "l", {"feel": 2}],
	],
	# Pressed to a rock face: a hand and a foot at a time look for a hold.
	&"clip.climb_rock": [
		[18, "io", {"held": 0.8, "y": 26, "hx": 2, "hy": 42, "sp": 8, "bd": 2, "hd": -16, "fx": 14, "fy": 4, "fa": 30, "gx": 17, "gy": 17, "ga": 20, "hF": Vector2(22, -16), "hB": Vector2(20, -23), "open": 0.1, "feel": 0}],
		[20, "io", {"hF": Vector2(18, -8), "hd": -20}], [16, "io", {"hF": Vector2(17, -26)}], [20, "io", {"y": 29, "shake": 0.5}],
		[14, "io", {"fy": 10, "shake": 0}], [8, "j", {"fy": 1, "y": 25, "hF": Vector2(21, -20), "feel": 1, "hd": 4}, {"fx": [["dust", 14, -22, 0, 0.35]]}],
		[20, "l", {"shake": 0.7}], [18, "io", {"fx": 14, "fy": 4, "shake": 0.3, "feel": 0}], [18, "io", {"hB": Vector2(21, -19), "hd": -12}], [18, "io", {"hB": Vector2(20, -23), "y": 27}],
		[24, "io", {"y": 26, "hF": Vector2(22, -16), "hd": -16, "shake": 0}],
	],
	# Arms and legs round something thick that throws it about.
	&"clip.cling": [
		[14, "io", {"held": 0.85, "x": 0, "y": 30, "rot": 0, "hx": 2, "hy": 38, "sp": 34, "bd": 10, "hd": 6, "fx": 20, "fy": 16, "fa": 30, "gx": 24, "gy": 12, "ga": 20, "hF": Vector2(23, 8), "hB": Vector2(24, 3), "open": 0.1, "feel": 1}],
		[14, "io", {"x": 6, "y": 46, "rot": -14, "hd": -8}], [12, "j", {"x": 9, "y": 26, "rot": 12, "hd": 14, "sp": 38}], [7, "o", {"y": 23, "rot": 15, "fy": 12, "gy": 8}],
		[16, "io", {"x": -5, "y": 42, "rot": -20, "fy": 26, "gy": 20, "hd": -6, "sp": 30}], [12, "io", {"x": -9, "y": 34, "rot": -8}],
		[14, "io", {"x": 4, "y": 50, "rot": 10, "fy": 10, "gy": 6, "hd": 10}], [12, "j", {"x": 7, "y": 25, "rot": 18, "sp": 38}], [8, "o", {"y": 23, "fy": 14, "gy": 10}],
		[16, "io", {"x": -3, "y": 40, "rot": -14, "fy": 22, "gy": 18, "hd": -4, "sp": 32}], [17, "io", {"x": -4, "y": 33, "rot": -6}], [14, "io", {"x": 0, "y": 30, "rot": 0, "fy": 16, "gy": 12, "hd": 6, "sp": 34}],
		[14, "io", {"x": 6, "y": 46, "rot": -14, "hd": -8}],
	],
	# Pulled off its feet, then along the ground by a leg, the hands clawing.
	# Down with the back to who is to be carried, and up again with them.
	&"clip.carry_up": [
		[16, "io", {"hy": 36, "hx": -2, "sp": 34, "bd": 12, "hd": -22, "fx": -7, "fy": 0, "gx": 8, "gy": 0, "hF": Vector2(-14, 22), "hB": Vector2(-13, 22), "wF": 30, "wB": 30, "oF": 0.7, "oB": 0.7}],
		[30, "io", {"hy": 35, "sp": 32, "hF": Vector2(-9, 26), "hB": Vector2(-8, 26), "oF": 0.4, "oB": 0.4}],
		[8, "io", {"hy": 33.5, "sp": 35, "feel": 1}],
		[26, "io", {"hy": 47, "hx": -2.5, "sp": 21, "bd": 10, "hd": -11, "hF": Vector2(4, 23.5), "hB": Vector2(5, 23.5)}],
		[8, "io", {"hy": 45}],
		[10, "io", _BEARING],
	],
	&"clip.carry": [
		[1, "l", _BEARING],
		[70, "io", {"hy": 45.7, "sp": 21, "bd": 10.8}],
		[74, "io", {"hy": 46.5, "sp": 20, "bd": 10}],
	],
	&"clip.carry_down": [
		[1, "l", _BEARING],
		[24, "io", {"hy": 35, "hx": -2, "sp": 32, "bd": 12, "hd": -20, "fx": -7, "gx": 8}],
		[14, "io", {"hF": Vector2(-14, 20), "hB": Vector2(-13, 20), "oF": 0.8, "oB": 0.8}],
		[24, "io", {"hy": 50, "hx": 0, "sp": 3, "bd": 1, "hd": 0, "hF": Vector2(3, 29), "hB": Vector2(1, 29), "wF": 0, "wB": 0, "oF": 0.5, "oB": 0.5}],
	],
	&"clip.dragged": _dragged,
	# The same by a root that has wound itself round the shin.
	&"clip.root_dragged": [[14, "o", {"held": 0.4, "hx": -2, "hy": 46, "sp": 24, "bd": 12, "hd": 14, "fx": -8, "gx": 9, "hF": Vector2(16, 22), "hB": Vector2(18, 18), "feel": 3, "prop": 23, "use": 1}], [10, "l", {"shake": 0.6}]] + _dragged,
	# Something has it by the shin: the leg gives way and it tries to shake it off.
	&"clip.hit_leg": [
		[4, "o", {"held": 0.4, "hx": -4, "hy": 46, "sp": 26, "bd": 12, "hd": 8, "fx": -5, "gx": 14, "gy": 5, "ga": 14, "hF": Vector2(20, 14), "hB": Vector2(12, 20), "feel": 1, "open": 0.8}],
		[10, "q", {"hy": 41, "sp": 38, "bd": 16, "hF": {"knee": Vector2(5, 4)}, "hB": {"knee": Vector2(3, 3)}, "gx": 12, "gy": 0, "ga": 0}],
		[7, "io", {"gx": 18, "gy": 7, "hx": -7}], [7, "io", {"gx": 11, "gy": 3}], [7, "io", {"gx": 18, "gy": 7}], [9, "io", {"gx": 11, "gy": 0, "hx": -4}],
		[24, "l", {"shake": 0.6, "feel": 2}], [22, "io", {"shake": 0, "hy": 46, "sp": 16, "bd": 7, "hd": 4, "hF": Vector2(9, 24), "hB": Vector2(8, 26)}],
		[20, "io", _HOME],
	],
	# On its belly over a broad back that comes up from the ground under it.
	&"clip.lifted": [
		[18, "io", _PRONE.merged({"held": 0.7, "y": 0, "feel": 2, "hF": Vector2(24, 12), "hB": Vector2(27, 8), "open": 0.8, "hd": 10}, true)],
		[52, "io", {"y": 44, "sp": 98, "bd": 4, "hd": 34, "hF": Vector2(8, 28), "hB": Vector2(12, 27), "fx": -46, "fy": -10, "gx": -43, "gy": -12, "feel": 4}],
		[44, "io", {"y": 47, "rot": 2}], [44, "io", {"y": 43, "rot": -1.5}], [44, "io", {"y": 46, "rot": 1.5}], [44, "io", {"y": 44, "rot": 0}],
	],
	# Sits, tears a strip off the hem with teeth and hand, winds it three times
	# round the shin and pulls the knot tight. "wrap" is how much of it is wound.
	&"clip.bandage": [
		[18, "io", {"held": 0.7, "x": 0, "y": 0, "hx": -8, "hy": 26, "sp": 22, "bd": 6, "hd": 6, "fx": 12, "gx": 8, "hF": Vector2(6, 26), "hB": Vector2(-8, 26), "feel": 2}], [14, "j", _SITTING.merged({"hF": Vector2(14, 20), "hB": Vector2(14, 22)})],
		[14, "io", {"hF": {"lips": Vector2(4, 3)}, "hB": Vector2(16, 14), "prop": 21, "use": 0, "wrap": 0, "open": 0}], [5, "l", {}], [6, "o", {"hB": Vector2(25, 16), "hd": -4}], [10, "l", {}],
		[16, "io", {"hF": {"at": Vector2(14, -20)}, "hB": {"at": Vector2(21, -10)}, "sp": 26, "hd": 16, "watch": 1}],
		[11, "io", {"hF": {"at": Vector2(22, -10)}, "hB": {"at": Vector2(14, -18)}, "wrap": 0.16}], [11, "io", {"hF": {"at": Vector2(14, -20)}, "hB": {"at": Vector2(22, -9)}, "wrap": 0.33}],
		[11, "io", {"hF": {"at": Vector2(22, -10)}, "hB": {"at": Vector2(14, -18)}, "wrap": 0.5}], [11, "io", {"hF": {"at": Vector2(14, -20)}, "hB": {"at": Vector2(22, -9)}, "wrap": 0.67}],
		[11, "io", {"hF": {"at": Vector2(22, -10)}, "hB": {"at": Vector2(14, -18)}, "wrap": 0.84}], [11, "io", {"hF": {"at": Vector2(16, -16)}, "hB": {"at": Vector2(19, -13)}, "wrap": 0.95}],
		[8, "io", {"hd": 12}], [6, "o", {"hF": {"at": Vector2(10, -26)}, "hB": {"at": Vector2(28, -16)}, "wrap": 1, "use": 1, "feel": 1, "sp": 22}], [14, "l", {"shake": 0.5}],
		[18, "io", {"prop": 0, "shake": 0, "feel": 2, "hF": Vector2(6, 26), "hB": Vector2(16, 20), "sp": 6, "bd": 4, "hd": 2, "watch": 0}], [20, "l", {}],
	],
}
