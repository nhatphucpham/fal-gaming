class_name SideWandClips
extends RefCounted
## With a short wand, as SideKeys lists for any body; see SideRod for how it
## is held. It is lifted and brought down ahead, the arm going with it, and
## its light leaves on the blows ("pow") for the stage to fly.

const LOOP_FRAMES: Dictionary[StringName, float] = {&"clip.wand_guard": 84.0}
const _READY: Dictionary = {
	"hold": SideShaft.WAND, "gF": SideRod.GRIP, "two": 0, "open": 0, "aF": [50, 112, 1], "oF": 28, "qF": -20, "sa": 168, "hB": Vector3(5.7, 22, 4.8),
	"hx": 0, "hy": 46.7, "sp": 6, "bd": 2, "hd": -5, "tw": -0.3, "fx": -11.5, "fa": 0, "gx": 9.6, "mood": 1,
}
const _REST: Dictionary = {
	"x": 0, "aF": [60, 128, 1], "oF": 28, "qF": -20, "sa": 186, "aB": [2, 8, 1], "oB": 3, "qB": 3,
	"hx": 0, "hy": 50.1, "sp": 1, "bd": 0, "hd": -1, "tw": 0, "fx": -3.4, "fa": 0, "gx": 3.8, "mood": 0,
}
const _LIFTED: Dictionary = {"aF": [76, 146, 1], "oF": 28, "qF": -20, "sa": 202, "hB": Vector3(13.4, 14.4, 1.9), "hx": -2.9, "hy": 45.8, "sp": -2, "bd": -2, "hd": 1, "tw": -0.7, "fx": -11.5, "fa": 0, "gx": 8.6}
const _OUT: Dictionary = {"aF": [58, 74, 1], "sa": 112, "hB": Vector3(-8.6, 24, 5.8), "hx": 2.9, "hy": 43.8, "sp": 12, "bd": 4, "hd": -10, "tw": 0.8, "fx": -19.2, "fa": 18, "gx": 15.4, "mood": 2}
const _LET_GO: Dictionary = {"pow": 1, "fx": [["flash", 0, 0]]}
static var clips: Dictionary[StringName, Array] = {
	&"clip.wand_bolt": [[12, "io", _READY], [16, "io", _LIFTED], [8, "l", {}], [6, "o", _OUT.merged({"x": 7.7}), _LET_GO], [26, "l", {}], [20, "io", _READY], [8, "l", {}], [20, "io", _REST]],
	# Three in a row, each a step further and from a shorter wind up.
	&"clip.wand_bolts": [
		[12, "io", _READY], [14, "io", _LIFTED], [4, "l", {}], [5, "o", _OUT.merged({"x": 5.8}), _LET_GO], [7, "l", {}],
		[9, "io", _LIFTED], [5, "o", _OUT.merged({"x": 13.4}), _LET_GO], [6, "l", {}], [9, "io", _LIFTED], [5, "o", _OUT.merged({"x": 23}), _LET_GO],
		[26, "l", {}], [20, "io", _READY], [8, "l", {}], [20, "io", _REST],
	],
	# Held high it gathers light for almost a second, and all of it goes at once.
	&"clip.wand_critical": [
		[12, "io", _READY], [22, "io", {"aF": [104, 152, 1], "sa": 196, "hB": Vector3(-5.7, 26.8, 5.8), "hx": -1.9, "hy": 48, "sp": -7, "bd": -4, "hd": 7, "tw": -0.4, "fx": -10.6, "gx": 8.6}],
		[52, "l", {"hy": 48.6, "sp": -9}, {"fx": [["charge", 0, 0, 0, 52]]}],
		[7, "j", _OUT.merged({"x": 13.4, "sa": 110}, true), _LET_GO], [36, "l", {"x": 9.6, "hx": 1}], [16, "io", {"hx": 0, "sp": 8}], [20, "io", _READY], [8, "l", {}], [20, "io", _REST],
	],
	&"clip.wand_guard": [
		[14, "io", _READY.merged({"aF": [62, 104, 1], "sa": 164, "hB": Vector3(3.8, 23, 5.8), "hx": -1, "hy": 44.8, "sp": 5, "hd": -3, "fx": -14.4, "gx": 11.5, "ward": 1}, true)],
		[42, "io", {"hy": 44.3, "sp": 6}], [42, "io", {"hy": 44.8, "sp": 5}],
	],
	&"clip.wand_slip": [
		[6, "o", _READY.merged({"hx": -5, "hy": 45, "sp": -14, "bd": -6, "hd": 9, "tw": -0.6, "fx": -17, "gx": 12, "hB": Vector3(10, 18, 4), "ghost": 1}, true)],
		[10, "l", {"ghost": 0}], [16, "io", {"hx": 0, "hy": 46.7, "sp": 6, "bd": 2, "hd": -5, "tw": -0.3, "fx": -11.5, "gx": 9.6, "hB": Vector3(5.7, 22, 4.8)}], [16, "io", _REST],
	],
	&"clip.wand_raise": [
		[14, "io", _READY], [20, "io", {"aF": [104, 152, 1], "sa": 196, "hy": 50.1, "sp": -4, "bd": -3, "hd": 5, "tw": 0, "fx": -6, "gx": 7}],
		[6, "l", {}, {"fx": [["flash", 0, 0]]}], [34, "l", {}], [22, "io", _REST],
	],
	&"clip.wand_point": [[14, "io", _REST.merged({"hold": SideShaft.WAND, "gF": SideRod.GRIP, "open": 0}, true)], [16, "io", {"aF": [62, 78, 1], "sa": 106, "sp": 7, "hd": -4, "gx": 9}], [36, "l", {}], [20, "io", _REST]],
	# Its point draws a circle of light in the air, a rune fills it, and a
	# light goes through the middle: for show, so nothing is struck.
	&"clip.wand_rune": [
		[14, "io", _READY], [14, "io", {"hF": Vector3(19.2, -6.2, 1), "sa": 135, "hB": Vector3(1.9, 24, 5.8), "sp": 4, "hy": 46.5, "hd": -2}],
		[4, "l", {"hF": Vector3(21.9, -4.4, 1), "sa": 127}, {"fx": [["trace", 0, 0]]}], [4, "l", {"hF": Vector3(23, 0, 1), "sa": 108}], [4, "l", {"hF": Vector3(21.9, 4.4, 1), "sa": 89}],
		[4, "l", {"hF": Vector3(19.2, 6.2, 1), "sa": 81}], [4, "l", {"hF": Vector3(16.5, 4.4, 1), "sa": 89}], [4, "l", {"hF": Vector3(15.4, 0, 1), "sa": 108}],
		[4, "l", {"hF": Vector3(16.5, -4.4, 1), "sa": 127}], [4, "l", {"hF": Vector3(19.2, -6.2, 1), "sa": 135}],
		[10, "io", {"hF": Vector3(16.3, 4.8, 1.9), "sp": 2, "sa": 98}], [30, "l", {}, {"fx": [["rune", 24, 5]]}],
		[12, "io", _LIFTED], [3, "l", {}], [5, "o", _OUT.merged({"x": 4.8}), {"fx": [["flash", 0, 0]]}], [30, "l", {}], [20, "io", _READY], [8, "l", {}], [20, "io", _REST],
	],
}
