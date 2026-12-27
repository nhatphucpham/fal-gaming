class_name SideTorchClips
extends RefCounted
## With a torch, as SideKeys lists for any body; see SideRod for how it is
## held. Raised the arm is up, but whenever the flame goes ahead or down the
## whole arm goes with it. Sweeping keeps beasts off, down and up again.

const LOOP_FRAMES: Dictionary[StringName, float] = {&"clip.torch_guard": 84.0}
const _READY: Dictionary = {
	"hold": SideShaft.TORCH, "gF": SideRod.GRIP, "two": 0, "open": 0, "aF": [70, 132, 1], "oF": 28, "qF": -20, "sa": 188, "hB": Vector3(5.7, 22, 4.8),
	"hx": 0, "hy": 46.7, "sp": 6, "bd": 2, "hd": -5, "tw": -0.3, "fx": -11.5, "fa": 0, "gx": 9.6, "mood": 1,
}
const _REST: Dictionary = {
	"x": 0, "aF": [72, 138, 1], "oF": 28, "qF": -20, "sa": 194, "aB": [2, 8, 1], "oB": 3, "qB": 3,
	"hx": 0, "hy": 50.1, "sp": 1, "bd": 0, "hd": -1, "tw": 0, "fx": -3.4, "fa": 0, "gx": 3.8, "mood": 0,
}
const _WIND_UP: Dictionary = {"hF": Vector3(22, -14.4, 5.8), "sa": 212, "hB": Vector3(15.4, 12.5, 1.9), "hx": -3.8, "hy": 45.6, "sp": -4, "bd": -3, "hd": 2, "tw": -0.8, "fx": -13.4, "fa": 0, "gx": 8.6}
## Shorter, to sweep down with.
const _RAISED: Dictionary = {"hF": Vector3(23, -14.4, 4.8), "sa": 206, "hB": Vector3(11.5, 16.3, 2.9), "hx": -2.9, "hy": 46.2, "sp": 0, "bd": -2, "hd": 0, "tw": -0.6}
const _STRIKE: Dictionary = {
	"x": 23, "aF": [48, 74, 1], "oF": 28, "qF": -20, "sa": 128, "hB": Vector3(-8.6, 24, 5.8), "hx": 2.9, "hy": 43.8, "sp": 17, "bd": 4, "hd": -10, "tw": 0.8,
	"fx": -19.2, "fa": 18, "gx": 15.4, "mood": 2, "ghost": 1,
}
const _DOWN: Dictionary = {
	"x": 15.4, "aF": [30, 58, 1], "oF": 28, "qF": -20, "sa": 112, "hB": Vector3(-8.6, 24, 5.8), "hx": 2.9, "hy": 43.8, "sp": 15, "bd": 4, "hd": -10, "tw": 0.8,
	"fx": -19.2, "fa": 18, "gx": 15.4, "mood": 2, "ghost": 1,
}
const _LOW: Dictionary = {"aF": [18, 46, 1], "sa": 98, "hB": Vector3(7.7, 19, 3.8), "hx": 0, "hy": 44.2, "sp": 13, "tw": -0.4, "fx": -12.5, "fa": 0, "gx": 11.5}
const _UP: Dictionary = {"x": 30.7, "hF": Vector3(24, -14.4, 3.8), "sa": 196, "hB": Vector3(-8.6, 24, 5.8), "hx": 2.9, "hy": 43.8, "sp": 5, "hd": -3, "tw": 0.8, "fx": -19.2, "fa": 18, "gx": 15.4, "ghost": 1}
const _LIFTED: Dictionary = {"aF": [98, 150, 1], "oF": 28, "qF": -20, "sa": 204, "hd": 4, "sp": -2, "hy": 49.4, "gx": 6.7}
static var clips: Dictionary[StringName, Array] = {
	&"clip.torch_guard": [[14, "io", _READY], [42, "io", {"hy": 46.2, "sp": 7, "sa": 185}], [42, "io", {"hy": 46.7, "sp": 6, "sa": 188}]],
	&"clip.torch_strike": [
		[14, "io", _READY], [16, "io", _WIND_UP], [6, "l", {}],
		[5, "o", _STRIKE, {"jet": "F", "pow": 7, "fx": [["embers", 0, 0]]}], [20, "l", {"ghost": 0}], [20, "io", _READY], [8, "l", {}], [20, "io", _REST],
	],
	# Down before the feet, and thrown up again a step further on.
	&"clip.torch_sweeps": [
		[14, "io", _READY], [14, "io", _RAISED], [4, "l", {}],
		[6, "o", _DOWN, {"jet": "F", "pow": 5}], [10, "l", {"ghost": 0}], [8, "io", _LOW], [2, "l", {}],
		[7, "o", _UP, {"jet": "F", "pow": 5}], [18, "l", {"ghost": 0}],
		[20, "io", _READY], [8, "l", {}], [20, "io", _REST],
	],
	# Two sweeps drive it back, then the flame is brought down from high up.
	&"clip.torch_critical": [
		[12, "io", _READY], [10, "io", _WIND_UP], [3, "l", {}],
		[6, "o", _DOWN.merged({"x": 24}, true), {"jet": "F", "pow": 5}], [4, "l", {"ghost": 0}], [6, "io", _LOW],
		[6, "o", _UP.merged({"x": 34}, true), {"jet": "F", "pow": 5}], [4, "l", {"ghost": 0}],
		[18, "io", {"hF": Vector3(20, -17, 5), "sa": 214, "hB": Vector3(16, 6, 2), "hx": -4.8, "hy": 48, "sp": -9, "bd": -5, "hd": 5, "tw": -1, "fx": -14, "fa": 0, "gx": 8}], [10, "l", {}],
		[5, "j", _STRIKE.merged({"x": 40, "sp": 24, "hy": 41.6, "hd": -16, "sa": 120}, true), {"jet": "F", "pow": 13, "fx": [["embers", 0, 0, 0, 1.8]]}],
		[24, "l", {"ghost": 0}], [26, "io", _REST],
	],
	# Back out of the way, the flame between them.
	&"clip.torch_slip": [
		[6, "o", _READY.merged({"hx": -5, "hy": 45, "sp": -14, "bd": -6, "hd": 9, "tw": -0.6, "fx": -17, "gx": 12, "hB": Vector3(10, 18, 4), "ghost": 1}, true)],
		[10, "l", {"ghost": 0}], [16, "io", {"hx": 0, "hy": 46.7, "sp": 6, "bd": 2, "hd": -5, "tw": -0.3, "fx": -11.5, "gx": 9.6, "hB": Vector3(5.7, 22, 4.8)}], [16, "io", _REST],
	],
	&"clip.torch_raise": [[14, "io", _REST.merged({"hold": SideShaft.TORCH, "gF": SideRod.GRIP, "open": 0}, true)], [22, "io", _LIFTED], [40, "l", {}], [24, "io", _REST]],
	# Far off, slowly aside, then down at the ground before the feet.
	&"clip.torch_look": [
		[12, "io", _REST.merged({"hold": SideShaft.TORCH, "gF": SideRod.GRIP, "open": 0}, true)], [26, "io", _LIFTED], [20, "l", {}],
		[34, "io", {"x": 5, "aF": [80, 138, 1], "sa": 194, "sp": 5, "hd": -4, "hx": 1.9}], [22, "l", {}],
		[30, "io", {"aF": [20, 58, 1], "sa": 128, "sp": 19, "bd": 8, "hd": 8, "hy": 44.6, "fx": -8.6, "gx": 11.5}], [26, "l", {}], [30, "io", _REST],
	],
	# "use" is the fire in the brazier.
	&"clip.torch_light": [
		[16, "io", _REST.merged({"hold": SideShaft.TORCH, "gF": SideRod.GRIP, "two": 0, "open": 0, "table": SideProps.Table.BRAZIER, "set": 1}, true)],
		[28, "io", {"x": 3.8, "aF": [34, 80, 1], "sa": 146, "sp": 13, "bd": 5, "hd": 4, "hx": 1.9, "hy": 46.7, "fx": -10.6, "gx": 12.5}],
		[22, "io", {"aF": [14, 38, 1], "sa": 82, "sp": 25, "hy": 43.3, "hd": 10, "fx": -13.4, "gx": 14.4}], [12, "l", {}],
		[16, "io", {"aF": [72, 138, 1], "sa": 194, "sp": 0, "hx": -2.9, "hy": 48.6, "hd": -3, "use": 1}], [26, "l", {}], [28, "io", _REST], [20, "l", {}], [14, "io", {"set": 0}],
	],
}
