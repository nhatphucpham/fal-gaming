class_name SideGestures
extends RefCounted
## The gestures scripts ask for that the approved moves lack: bows, nods,
## tears, a fall. Same key lists as SideClips; each ends wherever it ends,
## the figure then eases back to standing or rests in it (RESTS).

const CLIPS: Dictionary[StringName, Array] = {
	&"clip.bow": [
		[18, "io", {"hF": Vector2(20, 6), "hB": Vector2(20, 7), "sp": 4, "hd": 2, "fx": -5, "gx": 6}],
		[20, "io", {"sp": 30, "bd": 10, "hd": 8, "hx": -5, "hF": Vector2(23, 4), "hB": Vector2(23, 5)}],
		[24, "l", {"sp": 31}],
		[22, "io", {"sp": 4, "bd": 0, "hd": 0, "hx": 0, "hF": Vector2(18, 8), "hB": Vector2(18, 9)}],
	],
	&"clip.nod": [
		[10, "o", {"hd": 17, "bd": 3, "hF": Vector2(2.2, 30.9)}], [10, "io", {"hd": -2, "bd": 0}], [10, "o", {"hd": 13, "bd": 2}], [14, "io", {"hd": 0, "bd": 0}],
	],
	&"clip.shake_head": [
		[9, "o", {"hd": 10, "tw": -0.35, "aside": 1, "hF": Vector2(3, 30.6)}], [11, "io", {"hd": 1, "tw": 0.4, "aside": -1}], [11, "io", {"hd": 11, "tw": -0.35, "aside": 1}], [11, "io", {"hd": 2, "tw": 0.3, "aside": -0.8}], [14, "io", {"hd": 0, "tw": 0, "aside": 0}],
	],
	&"clip.kneel": [
		[18, "io", {"hy": 38, "sp": 14, "bd": 4, "hd": 4, "fx": -16, "fy": 1, "fa": 26, "gx": 12, "hF": Vector2(6, 28), "hB": "scab"}],
		[14, "q", {"hy": 26.4, "hx": -1, "sp": 13, "bd": 6, "hd": 9, "fx": -24, "fy": 2, "fa": 62, "gx": 15, "hF": Vector2(10, 21)}],
	],
	&"clip.point": [
		[10, "o", {"hF": Vector2(9, 8), "tw": -0.4, "sp": 0, "hd": 0, "fx": -8, "gx": 9, "mood": 1}],
		[6, "j", {"hF": Vector2(29, -5), "tw": 0.8, "sp": 7, "hd": -4, "hx": 1.5}],
		[34, "l", {"hF": Vector2(29, -4.4)}],
	],
	&"clip.raise": [
		[10, "o", {"hF": "hilt", "hB": "scab", "sp": 8, "tw": -0.4, "hd": -2}],
		[6, "j", {"hF": "draw", "sb": 8, "sheathed": 0, "pull": 1}],
		[10, "q", {"pull": 0, "sb": 0, "quiet": 1, "tw": 0.4, "sp": 0, "bd": -2, "hd": -6, "hF": Vector2(24, -14)}, {"aim": 150}],
		[8, "io", {"hF": Vector2(14, -27)}, {"aim": 176}],
		[34, "l", {"hF": Vector2(14, -27.4)}, {"aim": 178}],
		[12, "io", {"hF": Vector2(25, 13), "hd": 0}, {"aim": 40}],
		[10, "io", {"hF": "draw", "sb": 8, "tw": -0.3, "sp": 4}],
		[8, "io", {"pull": 1, "hF": "hilt", "sb": 0}],
		[1, "l", {"pull": 0, "sheathed": 1}],
	],
	&"clip.raise_drawn": [
		[14, "io", {"sheathed": 0, "duo": 0, "quiet": 1, "sp": 0, "bd": -2, "hd": -6, "tw": 0.4, "hF": Vector2(14, -27), "hB": Vector2(4, 29)}, {"aim": 176}],
		[44, "l", {"hF": Vector2(14, -27.4)}, {"aim": 178}],
	],
	&"clip.cheer": [
		[9, "q", {"hy": 45, "sp": 8, "hF": Vector2(12, 16), "hB": "scab", "fx": -7, "gx": 8}],
		[9, "o", {"y": 9, "hy": 50, "sp": -2, "bd": -4, "hd": -6, "hF": Vector2(9, -28), "fy": 0, "fa": 30, "ga": 30}],
		[9, "j", {"y": 0, "fa": 0, "ga": 0}], [6, "q", {"hy": 46.5, "sp": 4, "hF": Vector2(12, -24)}],
		[9, "o", {"y": 7, "hy": 50, "sp": -2, "hF": Vector2(8, -28.4), "fa": 28, "ga": 28}], [9, "j", {"y": 0, "fa": 0, "ga": 0}],
		[6, "q", {"hy": 47}], [24, "io", {"hy": 50.1, "hF": Vector2(9, -28)}],
	],
	&"clip.laugh": [
		[14, "io", {"sp": -4, "bd": -5, "hd": -8, "hF": Vector2(10, 14), "hB": Vector2(12, 13)}],
		[7, "io", {"hy": 49.4, "bd": -1, "hd": -4}], [7, "io", {"hy": 50.1, "bd": -5, "hd": -8}], [7, "io", {"hy": 49.4, "bd": -1, "hd": -4}], [7, "io", {"hy": 50.1, "bd": -5, "hd": -8}],
		[7, "io", {"hy": 49.4, "bd": -1, "hd": -4}], [7, "io", {"hy": 50.1, "bd": -5, "hd": -8}], [7, "io", {"hy": 49.4, "bd": -1, "hd": -4}], [16, "io", {"hy": 50.1, "bd": 0, "hd": 0}],
	],
	&"clip.cry": [
		[22, "io", {"sp": 9, "bd": 9, "hd": 15, "hF": Vector2(12.5, -5), "hB": Vector2(12, 9), "hy": 49}],
		[12, "io", {"bd": 11, "hd": 18, "hy": 48.5}], [12, "io", {"bd": 9, "hd": 15, "hy": 49}], [12, "io", {"bd": 11, "hd": 18, "hy": 48.5}], [12, "io", {"bd": 9, "hd": 15, "hy": 49}],
		[12, "io", {"bd": 11, "hd": 18, "hy": 48.5}], [14, "io", {"bd": 9, "hd": 15, "hy": 49}],
	],
	&"clip.rage": [
		[18, "io", {"hy": 45.5, "sp": 22, "bd": 8, "hd": 4, "fx": -13, "gx": 13, "hF": Vector2(8, 24), "hB": Vector2(12, 21), "mood": 1}],
		[6, "o", {"hy": 48.6, "sp": -5, "bd": -9, "hd": -4, "hF": Vector2(-14, 25), "hB": Vector2(17, 21), "mood": 2}],
		[40, "l", {"sp": -6}],
	],
	&"clip.tremble": [
		[14, "io", {"hy": 47.6, "sp": 10, "bd": 8, "hd": 6, "hF": Vector2(11, 7), "hB": Vector2(12, 10), "fx": -4, "gx": 4}],
		[4, "l", {"hx": 0.5, "bd": 9}], [4, "l", {"hx": -0.3, "bd": 7.6}], [4, "l", {"hx": 0.5, "bd": 9}], [4, "l", {"hx": -0.3, "bd": 7.6}], [4, "l", {"hx": 0.5, "bd": 9}], [4, "l", {"hx": -0.3, "bd": 7.6}],
		[4, "l", {"hx": 0.5, "bd": 9}], [4, "l", {"hx": -0.3, "bd": 7.6}], [4, "l", {"hx": 0.5, "bd": 9}], [4, "l", {"hx": -0.3, "bd": 7.6}], [4, "l", {"hx": 0.5, "bd": 9}], [4, "l", {"hx": -0.3, "bd": 7.6}],
		[12, "io", {"hx": 0}],
	],
	&"clip.think": [
		[22, "io", {"hF": Vector2(12.5, -2.5), "hB": Vector2(13, 11), "hd": 8, "sp": 4, "fx": -5, "gx": 6}], [48, "l", {"hd": 9.5}], [10, "io", {"hd": 6}],
	],
	&"clip.jump": [
		[9, "q", {"hy": 42.5, "sp": 18, "bd": 6, "hd": -8, "hF": Vector2(-14, 26), "hB": Vector2(-8, 28), "fx": -7, "gx": 8}],
		[12, "q", {"y": 34, "hy": 49, "sp": 2, "bd": -4, "hd": -2, "hF": Vector2(20, -8), "hB": Vector2(22, -3), "fy": 5, "fa": 48, "gy": 9, "ga": 34}],
		[11, "j", {"y": 0, "hy": 48, "sp": 8, "hF": Vector2(14, 20), "hB": Vector2(18, 16), "fy": 0, "fa": 10, "gy": 0, "ga": 4}],
		[6, "o", {"hy": 43, "sp": 18, "fa": 0, "ga": 0}],
	],
	&"clip.look": [[10, "o", {"hd": -5, "sp": 1, "hF": Vector2(2.2, 30.9)}], [14, "io", {"hd": 0}]],
	&"clip.hit": [
		[4, "o", {"hx": -6, "hy": 47, "sp": -17, "bd": -9, "hd": 15, "tw": -0.6, "fx": -14, "gx": 9, "ga": -10, "hF": Vector2(15, 18), "hB": Vector2(20, 12), "mood": 2, "feel": 1}],
		[12, "l", {"sp": -15}], [14, "io", {"hx": -1, "hy": 48.4, "sp": 8, "bd": 4, "hd": 4, "ga": 0, "feel": 2, "hF": Vector2(8, 26), "hB": Vector2(12, 24), "mood": 1}],
	],
	&"clip.stagger": [
		[4, "o", {"sheathed": 0, "duo": 1, "quiet": 1, "mood": 1, "hx": -5, "hy": 46.4, "sp": -2, "bd": -2, "hd": 2, "fx": -18, "gx": 12, "hF": Vector2(13, 5), "hB": Vector2(10, 8)}, {"aim": 142}],
		[18, "io", {"hx": 0, "hy": 47.6, "sp": 8, "bd": 2, "hd": -6, "fx": -15, "gx": 13, "hF": Vector2(18, 15.4), "hB": Vector2(14, 18)}, {"aim": 124}],
	],
	&"clip.fall": [
		[10, "o", {"hx": -6, "hy": 45, "sp": -16, "bd": -8, "hd": 14, "fx": -10, "gx": 12, "ga": -14, "hF": Vector2(18, 10), "hB": Vector2(20, 6), "mood": 2}],
		[12, "io", {"hx": -4, "hy": 34, "sp": 14, "bd": 8, "hd": 12, "fx": -14, "fa": 24, "gx": 11, "ga": 0, "hF": Vector2(10, 24), "hB": Vector2(14, 20), "eyes": 1}],
		[18, "j", {"x": -14, "hx": 0, "hy": 44, "rot": -88, "y": -43, "sc": 57, "sp": 3, "bd": -2, "hd": -6, "fx": -3, "fa": 38, "gx": 9, "gy": 5, "ga": 30, "hF": Vector2(-7, 27), "hB": Vector2(19, -18), "mood": 0}],
		[6, "q", {"hd": -9, "gx": 7, "gy": 2}],
	],
	&"clip.rise": [
		[26, "io", {"x": 0, "rot": 0, "y": 0, "sc": 0, "hy": 26.4, "hx": -1, "sp": 18, "bd": 8, "hd": 6, "fx": -24, "fy": 2, "fa": 62, "gx": 15, "gy": 0, "ga": 0, "hF": Vector2(12, 24), "hB": Vector2(14, 20), "eyes": 0}],
		[8, "l", {}], [22, "io", {"hy": 47, "hx": 0, "sp": 10, "bd": 3, "hd": 0, "fx": -10, "fy": 0, "fa": 0, "gx": 9, "hF": Vector2(5, 28)}],
	],
	&"clip.gather": [
		[20, "io", {"hy": 46.6, "sp": 6, "bd": 2, "hd": -2, "fx": -14, "gx": 13, "hF": Vector2(15, 12), "hB": Vector2(16, 3), "mood": 1}],
		[24, "io", {"hy": 46, "hF": Vector2(14, 10), "hB": Vector2(16, 4)}],
	],
	&"clip.release": [
		[5, "j", {"hy": 45.6, "hx": 3, "sp": 16, "bd": 6, "hd": -12, "tw": 0.5, "fx": -20, "fa": 20, "gx": 17, "hF": Vector2(29, 1), "hB": Vector2(28.6, -3), "mood": 2}],
		[26, "l", {}], [12, "io", {"hy": 48, "hx": 0, "sp": 6, "bd": 2, "hd": -2, "fx": -9, "fa": 0, "gx": 9, "hF": Vector2(12, 22), "hB": Vector2(14, 20), "mood": 1}],
	],
	&"clip.palm": [
		[20, "io", {"hy": 46.2, "hx": -2, "sp": 2, "bd": 0, "hd": -2, "tw": -0.6, "fx": -14, "gx": 13, "hF": Vector2(7, 15), "hB": Vector2(10, 11), "mood": 1}],
		[18, "io", {"hy": 45.4, "hx": -3, "sp": 0, "hF": Vector2(5, 14), "hB": Vector2(8, 10)}],
		[5, "j", {"hy": 45.6, "hx": 4, "sp": 16, "bd": 6, "hd": -12, "tw": 0.5, "fx": -20, "fa": 20, "gx": 17, "hF": Vector2(29, 1), "hB": Vector2(28.6, -3), "mood": 2}],
		[26, "l", {}], [14, "io", {"hy": 48, "hx": 0, "sp": 6, "bd": 2, "hd": -2, "tw": 0, "fx": -9, "fa": 0, "gx": 9, "hF": Vector2(12, 22), "hB": Vector2(14, 20), "mood": 1}],
	],
	&"clip.chant": [
		[18, "io", {"hy": 48.4, "sp": 1, "bd": 0, "hd": 5, "fx": -7, "gx": 7, "hF": Vector2(12, 7), "hB": Vector2(13, 4), "mood": 1, "eyes": 1}],
		[22, "io", {"hy": 48.8, "hd": 4, "hF": Vector2(12, 6), "hB": Vector2(13, 3)}], [20, "io", {"hy": 48.4, "hd": 5, "hF": Vector2(12, 7), "hB": Vector2(13, 4)}],
		[14, "io", {"hy": 49.6, "sp": -4, "bd": -5, "hd": -12, "hF": Vector2(11, 10), "hB": Vector2(12, -26), "eyes": 0}],
		[20, "l", {}],
		[6, "j", {"hy": 46.4, "sp": 12, "bd": 5, "hd": -6, "fx": -14, "gx": 13, "hF": Vector2(9, 14), "hB": Vector2(27, 6), "mood": 2}],
		[28, "l", {}], [14, "io", {"hy": 48, "sp": 6, "bd": 2, "hd": -2, "fx": -9, "gx": 9, "hF": Vector2(12, 22), "hB": Vector2(14, 20), "mood": 1}],
	],
	&"clip.strike": [
		[16, "o", {"hy": 46.6, "sp": 2, "bd": -2, "hd": 0, "tw": -0.8, "fx": -13, "gx": 12, "hF": Vector2(4, 14), "hB": Vector2(20, 6), "mood": 1}],
		[4, "j", {"x": 60, "hy": 46, "hx": 3, "sp": 16, "bd": 5, "hd": -11, "tw": 0.9, "fx": -21, "fa": 22, "gx": 19, "hF": Vector2(29.2, -2), "hB": Vector2(4, 16), "mood": 2, "ghost": 1}],
		[14, "l", {"ghost": 0}],
		[8, "q", {"x": 26, "y": 6, "hy": 47, "sp": 6, "bd": 0, "tw": 0, "hd": -3, "fx": -8, "fa": 14, "fy": 2, "gx": 10, "hF": Vector2(16, 16), "hB": Vector2(18, 12)}],
		[7, "j", {"x": 0, "y": 0, "hy": 47.5, "fa": 0, "fy": 0}],
	],
	&"clip.guard_bare": [
		[14, "io", {"hy": 47.4, "sp": 7, "bd": 3, "hd": -5, "tw": 0.2, "fx": -14, "gx": 13, "hF": Vector2(15, 6), "hB": Vector2(20, 2), "mood": 1}],
		[42, "io", {"hy": 46.9, "sp": 8, "hF": Vector2(14.6, 7)}], [42, "io", {"hy": 47.4, "sp": 7, "hF": Vector2(15, 6)}],
	],
	&"clip.turn_back": [[8, "j", {"aim": -45, "turns": 1, "fx": -2, "fy": 3.4, "gx": 4, "hy": 49.4}], [9, "q", {"aim": -90, "fx": 1.5, "fy": 0, "gx": 1.5, "gy": 2.6, "hy": 49.6}], [6, "o", {"gy": 0, "hy": 50.1, "hz": 0.6}]],
	&"clip.turn_us": [[8, "j", {"aim": 45, "turns": 1, "fx": 0, "fy": 3.4, "gx": 3, "hy": 49.4}], [9, "q", {"aim": 90, "fx": 1.5, "fy": 0, "gx": 1.5, "gy": 2.6, "hy": 49.6}], [6, "o", {"gy": 0, "hy": 50.1, "hz": 0.6}]],
	&"clip.turn_side": [[17, "io", {"aim": 0, "turns": 1, "hz": 0}], [1, "l", {"turns": 0}]],
}
## The figure stays in the last pose of these.
const RESTS: Array[StringName] = [&"clip.kneel", &"clip.kneel_both", &"clip.fall", &"clip.die", &"clip.gather", &"clip.knocked_back", &"clip.cut_rope", &"clip.dragged", &"clip.root_dragged", &"clip.bandage"]
## Gestures that can be made on one's knees.
const KNEELING: Array[StringName] = [
	&"clip.kneel", &"clip.bow", &"clip.nod", &"clip.shake_head", &"clip.point", &"clip.raise", &"clip.cheer",
	&"clip.laugh", &"clip.cry", &"clip.rage", &"clip.tremble", &"clip.think", &"clip.look", &"clip.hungry", &"clip.thirsty",
	&"clip.tear", &"clip.fold", &"clip.give", &"clip.receive", &"clip.take", &"clip.let_go", &"clip.put_away", &"clip.take_out", &"clip.pry", &"clip.touch_temple",
	&"clip.scholar_bow", &"clip.scholar_laugh", &"clip.scholar_cry", &"clip.scholar_think", &"clip.scholar_rage",
]
## Gestures that can be made on a bench, besides SideLifeClips.SEATED.
const SEATED: Array[StringName] = [
	&"clip.bow", &"clip.nod", &"clip.shake_head", &"clip.point", &"clip.laugh", &"clip.cry", &"clip.think", &"clip.look",
	&"clip.elder_laugh", &"clip.elder_cry", &"clip.cough", &"clip.elder_cough", &"clip.stroke_beard", &"clip.scold", &"clip.hungry", &"clip.thirsty",
	&"clip.tear", &"clip.fold", &"clip.give", &"clip.receive", &"clip.take", &"clip.let_go", &"clip.put_away", &"clip.take_out", &"clip.touch_temple",
	&"clip.scholar_bow", &"clip.scholar_laugh", &"clip.scholar_cry", &"clip.scholar_think",
]
## Gestures that can be made astride a statue: children sit there.
const PERCHED: Array[StringName] = [
	&"clip.bow", &"clip.nod", &"clip.shake_head", &"clip.point", &"clip.cheer", &"clip.laugh", &"clip.cry", &"clip.think", &"clip.look", &"clip.call",
	&"clip.child_wave", &"clip.child_clap", &"clip.child_cheer", &"clip.child_laugh", &"clip.child_cry", &"clip.child_sulk", &"clip.child_pinwheel", &"clip.child_bow",
	&"clip.scholar_bow", &"clip.scholar_laugh", &"clip.scholar_cry", &"clip.scholar_think", &"clip.elder_laugh", &"clip.elder_cry",
]
## Done in every posture: reading.
const ANYWHERE: Array[StringName] = [&"clip.read", &"clip.child_read", &"clip.read_letter"]
## What a figure does low down, by posture: the hip and feet of it ("y" and
## the turns stay out of it), the clips that are made there and take it there,
## the gestures that can be made there besides ANYWHERE, the clip it rests in,
## the one that gets it up, and what it plays there instead of another clip.
const _KNEES: Dictionary[String, float] = {"y": 0, "hy": 26.4, "hx": -1, "fx": -24, "fy": 2, "fa": 62, "gx": 15, "gy": 0, "ga": 0}
const _LOW: Dictionary[SideMotion.Posture, Dictionary] = {
	SideMotion.Posture.KNEELING: {
		"pose": _KNEES, "own": [&"clip.wounded"], "gestures": KNEELING, "rest": &"clip.kneel", "up": &"clip.rise", "instead": {&"clip.eat": &"clip.eat_bowl", &"clip.dine": &"clip.eat_bowl"},
	},
	SideMotion.Posture.ON_KNEES: {
		"pose": {"y": 0, "hy": 25.9, "hx": 0, "fx": -21.3, "fy": 0.8, "fa": 160, "gx": -18.4, "gy": 0.8, "ga": 160},
		"own": [&"clip.kneel_both"], "gestures": KNEELING, "rest": &"clip.kneel_both", "up": &"clip.rise", "instead": {&"clip.eat": &"clip.eat_bowl", &"clip.dine": &"clip.eat_bowl"},
	},
	SideMotion.Posture.SEATED: {
		"pose": {"y": 0, "hy": 27.8, "hx": -5.47, "fx": 15.3, "fy": 0, "fa": 0, "gx": 19.1, "gy": 0, "ga": 0, "table": 3, "set": 1},
		"own": SideLifeClips.SEATED, "gestures": SEATED, "rest": &"clip.seated", "up": &"clip.get_up", "instead": {&"clip.eat": &"clip.eat_bowl", &"clip.dine": &"clip.eat_bowl"},
	},
	SideMotion.Posture.AT_TABLE: {
		"pose": {"y": 0, "hy": 29.8, "hx": -4.0, "fx": 17.0, "fy": 0, "fa": 0, "gx": 22.0, "gy": 0, "ga": 0, "table": 5, "set": 1},
		"own": [&"clip.sit_table", &"clip.at_table", &"clip.eat_table", &"clip.dine", &"clip.table_drink"], "gestures": SEATED, "rest": &"clip.at_table", "up": &"clip.leave_table",
		"instead": {&"clip.eat": &"clip.eat_table", &"clip.dine": &"clip.eat_table", &"clip.drink": &"clip.table_drink", &"clip.elder_drink": &"clip.table_drink"},
	},
	SideMotion.Posture.PERCHED: {
		"pose": SideClimbClips.PERCHED, "own": [&"clip.climb_on", &"clip.perched"], "gestures": PERCHED, "rest": &"clip.perched", "up": &"clip.climb_off",
		"instead": {&"clip.eat": &"clip.eat_bowl", &"clip.dine": &"clip.eat_bowl", &"clip.sit": &"clip.perched", &"clip.child_wave": &"clip.perched_wave"},
	},
	# For a gesture it sits up on the ground.
	SideMotion.Posture.LYING: {
		"pose": {"y": 0, "hy": 6, "hx": -9, "fx": 36, "fy": 2, "fa": -50, "gx": 37, "gy": 2, "ga": -50},
		"own": [&"clip.lie", &"clip.lying"], "gestures": SEATED, "rest": &"clip.lying", "up": &"clip.rise", "instead": {&"clip.faint": &"clip.faint_lying", &"clip.eat": &"clip.eat_bowl", &"clip.dine": &"clip.eat_bowl"},
	},
}


## The keys as they are played in `posture`: only what is above the hip moves,
## unless the clip belongs there.
static func make_low(clip_id: StringName, keys: Array, posture: SideMotion.Posture) -> Array:
	if not _LOW.has(posture) or (_LOW[posture]["own"] as Array).has(clip_id):
		return keys
	var changed: Array = []
	for key: Array in keys:
		var copy := key.duplicate(true)
		(copy[2] as Dictionary).merge(_LOW[posture]["pose"], true)
		changed.append(copy)
	return changed


## The posture `clip_id` leaves a figure in that was in `posture`.
static func get_posture(clip_id: StringName, posture: SideMotion.Posture) -> SideMotion.Posture:
	if clip_id == &"clip.kneel":
		return SideMotion.Posture.KNEELING
	for low: SideMotion.Posture in _LOW:
		if (_LOW[low]["own"] as Array).has(clip_id):
			return low
	if _LOW.has(posture) and (ANYWHERE.has(clip_id) or (_LOW[posture]["gestures"] as Array).has(clip_id) or (_LOW[posture]["instead"] as Dictionary).values().has(clip_id)):
		return posture
	return SideMotion.Posture.STANDING


## What it plays in `posture` when it is asked for `clip_id`.
static func get_instead(clip_id: StringName, posture: SideMotion.Posture) -> StringName:
	return _LOW[posture]["instead"].get(clip_id, clip_id) if _LOW.has(posture) else clip_id


## Where it goes back to after a gesture in a low `posture`, and how it gets up.
static func get_rest(posture: SideMotion.Posture) -> StringName:
	return _LOW[posture]["rest"]


static func get_way_up(posture: SideMotion.Posture) -> StringName:
	return _LOW[posture]["up"]
