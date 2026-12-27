class_name SideTorchClips
extends RefCounted
## With a torch, as SideKeys lists for any body; see SideRod for how it is
## held. Raised the arm is up, but whenever the flame goes ahead or down the
## whole arm goes with it. Sweeping keeps beasts off, down and up again.

const LOOP_FRAMES: Dictionary[StringName, float] = {&"clip.torch_guard": 84.0}
const _READY: Dictionary = {
	"hold": SideShaft.TORCH, "gF": SideRod.GRIP, "two": 0, "open": 0, "aF": [70, 132, 1], "oF": 28, "qF": -20, "sa": 188, "hB": Vector2(5.7, 22),
	"hx": 0, "hy": 46.7, "sp": 6, "bd": 2, "hd": -5, "tw": -0.3, "fx": -11.5, "fa": 0, "gx": 9.6, "mood": 1,
}
const _REST: Dictionary = {
	"x": 0, "aF": [72, 138, 1], "oF": 28, "qF": -20, "sa": 194, "hB": Vector2(3.3, 29.7),
	"hx": 0, "hy": 50.1, "sp": 3, "bd": 0, "hd": 0, "tw": 0, "fx": -6, "fa": 0, "gx": 7, "mood": 0,
}
const _WIND_UP: Dictionary = {"hF": Vector2(22, -14.4), "oF": 8, "qF": 8, "sa": 210, "hB": Vector2(14, 13.4), "hx": -3.8, "hy": 45.6, "sp": -4, "bd": -3, "hd": 2, "tw": -0.8, "fx": -13.4, "fa": 0, "gx": 8.6}
const _STRIKE: Dictionary = {
	"x": 24, "aF": [48, 74, 1], "oF": 20, "qF": -10, "sa": 128, "hB": Vector2(-8.6, 24), "hx": 2.9, "hy": 43.8, "sp": 17, "bd": 4, "hd": -10, "tw": 0.8,
	"fx": -19.2, "fa": 18, "gx": 15.4, "mood": 2, "ghost": 1,
}
const _DOWN: Dictionary = {
	"x": 24, "aF": [30, 58, 1], "oF": 20, "qF": -10, "sa": 112, "hB": Vector2(-8.6, 24), "hx": 2.9, "hy": 43.8, "sp": 15, "bd": 4, "hd": -10, "tw": 0.8,
	"fx": -19.2, "fa": 18, "gx": 15.4, "mood": 2, "ghost": 1,
}
const _LOW: Dictionary = {"aF": [18, 46, 1], "sa": 98, "hB": Vector2(7.7, 19), "hx": 0, "hy": 44.2, "sp": 13, "tw": -0.4, "fx": -12.5, "fa": 0, "gx": 11.5}
const _UP: Dictionary = {"x": 34, "hF": Vector2(24, -14.4), "oF": 8, "qF": 8, "sa": 196, "hB": Vector2(-8.6, 24), "hx": 2.9, "hy": 43.8, "sp": 5, "hd": -3, "tw": 0.8, "fx": -19.2, "fa": 18, "gx": 15.4, "ghost": 1}
const _LIFTED: Dictionary = {"aF": [98, 150, 1], "oF": 28, "qF": -20, "sa": 204, "hd": 4, "sp": -2, "hy": 49.4, "gx": 6.7}
static var clips: Dictionary[StringName, Array] = {
	&"clip.torch_guard": [[14, "io", _READY], [42, "io", {"hy": 46.2, "sp": 7, "sa": 185}], [42, "io", {"hy": 46.7, "sp": 6, "sa": 188}]],
	&"clip.torch_strike": [
		[14, "io", _READY], [14, "io", _WIND_UP], [5, "l", {}],
		[5, "o", _STRIKE, {"jet": "F", "pow": 7, "fx": [["embers", 0, 0]]}], [18, "l", {"ghost": 0}], [20, "io", _REST],
	],
	# Down before the feet, and thrown up again a step further on.
	&"clip.torch_sweeps": [
		[14, "io", _READY], [12, "io", _WIND_UP], [4, "l", {}],
		[6, "o", _DOWN, {"jet": "F", "pow": 5}], [8, "l", {"ghost": 0}], [8, "io", _LOW], [2, "l", {}],
		[7, "o", _UP, {"jet": "F", "pow": 5}], [10, "l", {"ghost": 0}],
		[6, "o", {"x": 36, "aF": [30, 58, 1], "oF": 20, "qF": -10, "sa": 112, "sp": 15, "hd": -10, "ghost": 1}, {"jet": "F", "pow": 5, "fx": [["embers", 0, 0]]}], [16, "l", {"ghost": 0}],
		[22, "io", _REST],
	],
	# Two sweeps drive it back, then the flame is brought down from high up.
	&"clip.torch_critical": [
		[12, "io", _READY], [10, "io", _WIND_UP], [3, "l", {}],
		[6, "o", _DOWN, {"jet": "F", "pow": 5}], [4, "l", {"ghost": 0}], [6, "io", _LOW],
		[6, "o", _UP, {"jet": "F", "pow": 5}], [4, "l", {"ghost": 0}],
		[18, "io", {"hF": Vector2(20, -17), "sa": 214, "hB": Vector2(16, 6), "hx": -4.8, "hy": 48, "sp": -9, "bd": -5, "hd": 5, "tw": -1, "fx": -14, "fa": 0, "gx": 8}], [10, "l", {}],
		[5, "j", _STRIKE.merged({"x": 40, "sp": 24, "hy": 41.6, "hd": -16, "sa": 120}, true), {"jet": "F", "pow": 13, "fx": [["embers", 0, 0, 0, 1.8]]}],
		[24, "l", {"ghost": 0}], [26, "io", _REST],
	],
	# Back out of the way, the flame between them.
	&"clip.torch_slip": [
		[6, "o", _READY.merged({"hx": -5, "hy": 45, "sp": -14, "bd": -6, "hd": 9, "tw": -0.6, "fx": -17, "gx": 12, "hB": Vector2(10, 18), "ghost": 1}, true)],
		[10, "l", {"ghost": 0}], [16, "io", {"hx": 0, "hy": 46.7, "sp": 6, "bd": 2, "hd": -5, "tw": -0.3, "fx": -11.5, "gx": 9.6, "hB": Vector2(5.7, 22)}], [16, "io", _REST],
	],
	&"clip.torch_raise": [[14, "io", _REST.merged({"hold": SideShaft.TORCH, "gF": SideRod.GRIP, "open": 0}, true)], [22, "io", _LIFTED], [40, "l", {}], [24, "io", _REST]],
	# Far off, slowly aside, then down at the ground before the feet.
	&"clip.torch_look": [
		[12, "io", _REST.merged({"hold": SideShaft.TORCH, "gF": SideRod.GRIP, "open": 0}, true)], [24, "io", _LIFTED], [18, "l", {}],
		[30, "io", {"x": 5, "aF": [80, 138, 1], "sa": 194, "sp": 5, "hd": -4, "hx": 1.9}], [18, "l", {}],
		[28, "io", {"aF": [20, 58, 1], "sa": 128, "sp": 19, "bd": 8, "hd": 8, "hy": 44.6, "fx": -8.6, "gx": 11.5}], [24, "l", {}], [28, "io", _REST],
	],
	# "use" is the fire in the brazier.
	&"clip.torch_light": [
		[16, "io", _REST.merged({"hold": SideShaft.TORCH, "gF": SideRod.GRIP, "two": 0, "open": 0, "table": SideProps.Table.BRAZIER, "set": 1}, true)],
		[26, "io", {"x": 4, "aF": [34, 80, 1], "sa": 146, "sp": 13, "bd": 5, "hd": 4, "hx": 1.9, "hy": 46.7, "fx": -10.6, "gx": 12.5}],
		[20, "io", {"aF": [14, 38, 1], "sa": 82, "sp": 25, "hy": 43.3, "hd": 10, "fx": -13.4, "gx": 14.4}], [10, "l", {}],
		[16, "io", {"aF": [72, 138, 1], "sa": 194, "sp": 0, "hx": -2.9, "hy": 48.6, "hd": -3, "use": 1}], [40, "l", {}], [28, "io", _REST], [20, "l", {}], [14, "io", {"set": 0}],
	],
}
