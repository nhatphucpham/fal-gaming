class_name SideDeedClips
extends RefCounted
## What hands do with a thing, a door or another hand, as SideKeys lists for
## any body: tear, fold, give and take, pick up, pry, knock. Both hands are
## free for it. A thing of the prop store that is in the near hand goes where
## that hand goes (WITH_IT); on which second it changes owner is
## StageHandovers' table. Two people do some of them together: PARTNERS.

const LOOP_FRAMES: Dictionary[StringName, float] = {&"clip.hold_hands": 144.0, &"clip.hands_held": 144.0}
## In these the near hand itself moves what it holds.
const WITH_IT: Array[StringName] = [
	&"clip.give", &"clip.receive", &"clip.take", &"clip.let_go", &"clip.pick_up", &"clip.put_down", &"clip.put_away", &"clip.take_out", &"clip.pry", &"clip.tear_out", &"clip.fold",
]
## The other one's part, for who has nothing else to do.
const PARTNERS: Dictionary[StringName, StringName] = {&"clip.give": &"clip.receive", &"clip.take": &"clip.let_go", &"clip.hold_hands": &"clip.hands_held"}
## Hands in hands, and how high two of the clips' size have them.
const JOINED: Array[StringName] = [&"clip.hold_hands", &"clip.hands_held"]
const MET := Vector2(27.5, 52.0)

const _SIDE := Vector2(2.4, 31)
const _HOME: Dictionary = {"hx": 0, "hy": 50, "sp": 3, "bd": 0, "hd": 0, "tw": 0, "fx": -4, "fy": 0, "fa": 0, "gx": 5, "gy": 0, "ga": 0, "hF": _SIDE, "hB": _SIDE, "open": 0.7, "watch": 0, "shake": 0}
## Down to the ground and up again with one knee bent deeply.
const _STOOP: Dictionary = {"hx": -7, "hy": 30, "sp": 42, "bd": 16, "hd": -4, "fx": -17, "fy": 2.5, "fa": 42, "gx": 10}
const _ON_GROUND: Dictionary = {"at": Vector2(24, -4)}
const _MET: Dictionary = {"at": Vector2(MET.x, -MET.y)}

static var clips: Dictionary[StringName, Array] = {
	# Pulls a sheet apart from its upper edge down, looks at the halves and
	# lets them go in scraps. "use" is 1 when it is in two, 2 when it is gone.
	&"clip.tear": [
		[12, "io", _HOME.merged({"held": 0.7, "hF": Vector2(9, 17), "hB": Vector2(9, 15), "hd": 8}, true)],
		[16, "io", {"prop": 20, "use": 0, "watch": 1, "hF": Vector2(23, 9), "hB": Vector2(10, 9), "sp": 4, "hd": 9, "open": 0}], [10, "l", {}],
		[9, "io", {"hF": Vector2(25, 6), "hB": Vector2(9, 12), "tw": -0.2, "use": 0.12}],
		[14, "j", {"hF": Vector2(28, 14), "hB": Vector2(5, 5), "tw": 0.5, "sp": 6, "use": 0.96}],
		[5, "o", {"hF": Vector2(28.5, 17), "hB": Vector2(3, 4), "use": 1}], [16, "l", {}],
		[12, "io", {"hF": Vector2(26, 11), "hB": Vector2(12, 13), "tw": 0}],
		[44, "l", {"open": 1, "use": 2, "hd": 13}],
		[16, "io", _HOME.merged({"prop": 0}, true)],
	],
	# Takes hold of a leaf at the height of a table, bends it back and pulls it out.
	&"clip.tear_out": [
		[18, "io", _HOME.merged({"held": 0.6, "hF": Vector2(26, 13), "hB": Vector2(24, 17), "sp": 16, "bd": 7, "hd": 8, "hx": 2, "watch": 1, "open": 0.4}, true)],
		[10, "io", {"hF": Vector2(27, 16), "open": 0}], [12, "io", {"hF": Vector2(24, 12), "tw": -0.2}],
		[8, "j", {"hF": Vector2(12, 3), "tw": -0.7, "sp": 6, "bd": 0, "hd": 2, "hx": -2}], [22, "l", {"hd": 8}],
		[16, "io", _HOME],
	],
	# The far hand lays one half over the other, twice, and presses the edge.
	&"clip.fold": [
		[16, "io", _HOME.merged({"held": 0.6, "hF": Vector2(17, 11), "hB": Vector2(23, 4), "sp": 4, "bd": 2, "hd": 11, "watch": 1, "open": 0.2}, true)],
		[14, "io", {"hB": Vector2(18, 13)}], [8, "io", {"hB": Vector2(14, 12)}], [8, "io", {"hB": Vector2(20, 12)}],
		[10, "io", {"hB": Vector2(22, 5)}], [12, "io", {"hB": Vector2(17, 12)}], [8, "io", {"hB": Vector2(14, 12)}], [8, "io", {"hB": Vector2(19, 12)}], [8, "l", {}],
		[16, "io", _HOME],
	],
	# Holds it out, waits until it is taken, and draws the hand back.
	&"clip.give": [
		[12, "io", _HOME.merged({"held": 0.5, "hF": Vector2(10, 17), "tw": -0.3, "hd": 5}, true)],
		[16, "io", {"hF": Vector2(28, 6), "tw": 0.7, "sp": 9, "hx": 2, "hd": -1, "fx": -7, "gx": 9, "open": 0.2}], [22, "l", {}],
		[6, "io", {"open": 1}], [18, "io", _HOME],
	],
	&"clip.receive": [
		[14, "io", _HOME.merged({"held": 0.5, "hd": 6}, true)],
		[14, "io", {"hF": Vector2(27, 7), "tw": 0.6, "sp": 7, "hx": 1.5, "hd": 4, "open": 0.9}], [8, "l", {"open": 0}],
		[8, "l", {}], [18, "io", {"hF": Vector2(15, 13), "tw": 0, "sp": 3, "hx": 0, "hd": 11, "watch": 1}], [20, "l", {}], [14, "io", _HOME],
	],
	# Quick, and with the shoulder turned away at the end so it is not taken back.
	&"clip.take": [
		[10, "io", _HOME.merged({"held": 0.6, "hF": Vector2(9, 19), "tw": -0.4, "sp": 5}, true)],
		[7, "j", {"hF": Vector2(29, 4), "tw": 0.9, "sp": 15, "hx": 4, "gx": 13, "hd": -6, "open": 0.8}], [4, "l", {"open": 0}],
		[9, "o", {"hF": Vector2(5, 9), "tw": -0.9, "sp": -5, "hx": -4, "hd": 6, "hB": Vector2(14, 14)}], [24, "l", {}], [16, "io", _HOME],
	],
	&"clip.let_go": [
		[14, "io", _HOME.merged({"held": 0.6, "hF": Vector2(20, 12), "hd": 4}, true)], [7, "l", {}],
		[7, "o", {"hF": Vector2(27, 5), "sp": 9, "hd": -8, "hx": 2, "open": 1}], [20, "l", {"hF": Vector2(25, 9)}], [18, "io", _HOME],
	],
	&"clip.pick_up": [
		[10, "io", _HOME.merged({"held": 0.6, "hd": 14, "sp": 8}, true)],
		[20, "io", _STOOP.merged({"hF": _ON_GROUND, "hB": Vector2(10, 21), "open": 0.9, "watch": 1})], [8, "l", {"open": 0}],
		[24, "io", _HOME.merged({"hF": Vector2(13, 15), "hd": 9, "open": 0}, true)], [14, "l", {}], [14, "io", _HOME],
	],
	&"clip.put_down": [
		[10, "io", _HOME.merged({"held": 0.6, "hF": Vector2(13, 17), "hd": 12, "sp": 6}, true)],
		[24, "io", _STOOP.merged({"hF": _ON_GROUND, "hB": Vector2(10, 21), "open": 0, "watch": 1})], [10, "l", {"open": 1}], [26, "io", _HOME],
	],
	# Under the lapel, and a pat on the place.
	&"clip.put_away": [
		[14, "io", _HOME.merged({"held": 0.6, "hF": Vector2(14, 12), "hd": 10, "open": 0}, true)],
		[14, "io", {"hF": Vector2(6.5, 10), "hd": 14, "bd": 2, "tw": -0.2}], [8, "io", {"hF": Vector2(4.5, 12.5)}], [8, "l", {}],
		[8, "io", {"hF": Vector2(9, 10), "open": 1}], [6, "io", {"hF": Vector2(7, 11)}], [7, "io", {"hF": Vector2(9, 10)}], [6, "io", {"hF": Vector2(7, 11), "hd": 6}],
		[16, "io", _HOME],
	],
	&"clip.take_out": [
		[14, "io", _HOME.merged({"held": 0.6, "hF": Vector2(7, 10), "hd": 13, "bd": 2}, true)], [10, "io", {"hF": Vector2(4.5, 13), "open": 0}], [6, "l", {}],
		[16, "io", {"hF": Vector2(17, 9), "hd": 8, "bd": 0, "watch": 1}], [16, "l", {}], [14, "io", _HOME],
	],
	# The point goes in, then both hands throw their weight on it, three times.
	&"clip.pry": [
		[16, "io", _HOME.merged({"held": 0.7, "hF": Vector2(18, 10), "hB": Vector2(19, 13), "sp": 10, "bd": 5, "hd": 2, "fx": -12, "gx": 12, "hy": 47.5, "open": 0, "watch": 1}, true)],
		[7, "j", {"hF": Vector2(26, 7), "hB": Vector2(24, 11), "hx": 4, "sp": 15}], [6, "l", {"shake": 0.4}],
		[14, "io", {"hF": Vector2(24, 13), "hB": Vector2(22, 17), "hy": 45, "sp": 20, "shake": 0.8, "feel": 1}], [10, "io", {"hF": Vector2(26, 7), "hB": Vector2(24, 11), "hy": 47, "sp": 15, "shake": 0}],
		[14, "io", {"hF": Vector2(23, 14), "hB": Vector2(21, 18), "hy": 44, "sp": 21, "shake": 0.9}, {"fx": [["dust", 25, -62, 0, 0.45]]}], [10, "io", {"hF": Vector2(26, 7), "hB": Vector2(24, 11), "hy": 47, "sp": 15, "shake": 0}],
		[16, "io", {"hF": Vector2(23, 15), "hB": Vector2(21, 19), "hy": 43, "sp": 22, "shake": 1}],
		[6, "o", {"hF": Vector2(14, 13), "hB": Vector2(13, 17), "hx": -5, "hy": 47, "sp": 0, "bd": 0, "hd": 6, "shake": 0, "feel": 0}, {"fx": [["dust", 25, -62, 0, 0.8]]}], [18, "l", {}],
		[16, "io", _HOME],
	],
	# With the whole forearm across what stands at the height of a table.
	&"clip.knock_over": [
		[12, "io", _HOME.merged({"held": 0.7, "hF": Vector2(4, 16), "tw": -0.8, "sp": 4, "hx": -2, "hd": 4}, true)],
		[7, "j", {"hF": Vector2(28, 12), "tw": 0.9, "sp": 17, "bd": 6, "hx": 5, "gx": 13, "hd": 2}],
		[6, "o", {"hF": Vector2(25, 1), "sp": 14}], [22, "l", {"hd": 12}], [18, "io", _HOME],
	],
	# Bent over a table, one finger draws lines on it.
	&"clip.trace": [
		[20, "io", _HOME.merged({"held": 0.6, "hF": {"at": Vector2(30, -43)}, "hB": {"at": Vector2(22, -41)}, "sp": 22, "bd": 9, "hd": 8, "hx": -1, "fx": -7, "gx": 7, "watch": 1, "open": 0.15}, true)],
		[18, "io", {"hF": {"at": Vector2(38, -42)}}], [8, "io", {"hF": {"at": Vector2(33, -46)}}], [6, "io", {"hF": {"at": Vector2(30, -42)}}],
		[18, "io", {"hF": {"at": Vector2(38, -41)}}], [8, "io", {"hF": {"at": Vector2(34, -46)}}], [6, "io", {"hF": {"at": Vector2(34, -42)}}],
		[16, "io", {"hF": {"at": Vector2(28, -41)}}], [16, "io", {"hF": {"at": Vector2(37, -42)}}], [18, "l", {}], [18, "io", _HOME],
	],
	&"clip.touch_temple": [
		[18, "io", _HOME.merged({"held": 0.7, "hF": {"head": Vector2(5.5, -9)}, "hd": 9, "sp": 5, "bd": 3, "open": 0.9}, true)],
		[14, "io", {"hF": {"head": Vector2(3, -10.5)}}], [14, "io", {"hF": {"head": Vector2(5.5, -8)}}], [14, "io", {"hF": {"head": Vector2(3.5, -10)}, "hd": 12}], [24, "l", {}],
		[20, "io", _HOME],
	],
	# Goes on until one of them does something else.
	&"clip.hold_hands": [
		[12, "io", _HOME.merged({"held": 0.8, "hF": Vector2(15, 19), "hd": 3}, true)],
		[18, "io", {"hF": _MET, "hB": _MET, "sp": 6, "hd": 5, "hx": 1, "open": 0}],
		[36, "io", {"sp": 7, "hd": 7}], [36, "io", {"sp": 6, "hd": 4}], [36, "io", {"sp": 7, "hd": 6}], [36, "io", {"sp": 6, "hd": 5}],
	],
	&"clip.hands_held": [
		[20, "io", _HOME.merged({"held": 0.8, "hd": 7}, true)],
		[16, "io", {"hF": _MET, "hB": _MET, "sp": 5, "hd": 3, "hx": 0.5, "open": 0.2}],
		[36, "io", {"sp": 6, "hd": 5}], [36, "io", {"sp": 5, "hd": 2}], [36, "io", {"sp": 6, "hd": 4}], [36, "io", {"sp": 5, "hd": 3}],
	],
	# Leans the leaf shut, slides the bar across it and tries whether it gives.
	&"clip.close_door": [
		[14, "io", _HOME.merged({"held": 0.7, "hF": Vector2(18, 4), "hB": Vector2(19, 1), "sp": 4, "open": 1}, true)],
		[18, "io", {"hF": Vector2(28, 1), "hB": Vector2(28.5, -3), "sp": 14, "hx": 5, "fx": -11, "gx": 12, "hy": 48}], [10, "l", {}],
		[12, "io", {"hF": Vector2(14, 9), "hB": Vector2(27, 8), "sp": 7, "hx": 1, "hy": 49, "open": 0, "watch": 1}],
		[14, "j", {"hF": Vector2(28, 8), "tw": 0.6, "sp": 9}], [9, "l", {}],
		[8, "io", {"hF": Vector2(26, 2), "hB": Vector2(27, -1), "tw": 0, "watch": 0}],
		[5, "l", {"hx": -2, "sp": 5}], [5, "l", {"hx": 3, "sp": 10}], [5, "l", {"hx": -2, "sp": 5}], [5, "l", {"hx": 3, "sp": 10}], [5, "l", {"hx": -2, "sp": 5}], [12, "io", {"hx": 0}],
		[18, "io", _HOME],
	],
	&"clip.knock": [
		[16, "io", _HOME.merged({"held": 0.7, "hF": Vector2(20, -5), "sp": 5, "open": 0}, true)],
		[5, "j", {"hF": Vector2(26, -6)}], [7, "io", {"hF": Vector2(20, -6)}], [5, "j", {"hF": Vector2(26, -6)}], [7, "io", {"hF": Vector2(20, -6)}], [5, "j", {"hF": Vector2(26, -6)}],
		[8, "io", {"hF": Vector2(20, -4)}], [26, "l", {"hd": -5, "sp": 7}], [16, "io", _HOME],
	],
	# Both fists by turns, with the shoulder behind them.
	&"clip.pound": [
		[12, "io", _HOME.merged({"held": 0.7, "hF": Vector2(12, -14), "hB": Vector2(20, 2), "sp": 6, "fx": -11, "gx": 11, "hy": 48, "open": 0, "feel": 1}, true)],
		[6, "j", {"hF": Vector2(27, -2), "hB": Vector2(13, -14), "tw": 0.6, "sp": 14, "hx": 4}], [10, "io", {"tw": 0.2}],
		[6, "j", {"hF": Vector2(12, -14), "hB": Vector2(28, -3), "tw": -0.6}], [10, "io", {"tw": -0.2}],
		[6, "j", {"hF": Vector2(27, -2), "hB": Vector2(13, -14), "tw": 0.6}], [10, "io", {"tw": 0.2}],
		[6, "j", {"hF": Vector2(12, -14), "hB": Vector2(28, -3), "tw": -0.6}], [10, "io", {"tw": 0}],
		[7, "j", {"hF": Vector2(27, -4), "hB": Vector2(28, -7), "sp": 17, "hd": 8}], [22, "l", {"feel": 2}], [18, "io", _HOME.merged({"feel": 0})],
	],
}


## The keys of one of JOINED with the hands at `place`, up from the feet.
static func meet(keys: Array, place: Vector2) -> Array:
	var met := keys.duplicate(true)
	for key: Array in met:
		for field: String in ["hF", "hB"]:
			if (key[2] as Dictionary).get(field) is Dictionary:
				key[2][field] = {"at": Vector2(place.x, -place.y)}
	return met
