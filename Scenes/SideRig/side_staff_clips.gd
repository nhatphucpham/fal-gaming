class_name SideStaffClips
extends RefCounted
## With a staff, as SideKeys lists for any body; see SideStaff for how it is
## held. "gF" counts from its light, "sa" points to its foot: 0 upright, -90
## with the light ahead. Both hands are on it but for bolts and the slam. A
## light leaves on the blows ("pow") for the stage to fly.

const LOOP_FRAMES: Dictionary[StringName, float] = {&"clip.staff_stand": 226.0, &"clip.staff_guard": 84.0}
const _BOTH: Dictionary = {"hold": SideShaft.STAFF, "two": 1, "span": SideStaff.SPAN, "open": 0, "plant": 0}
const _STANCE: Dictionary = {"hx": 0, "hy": 46.7, "sp": 6, "bd": 2, "hd": -5, "tw": -0.3, "fx": -11.5, "fa": 0, "gx": 9.6, "mood": 1}
const _READY: Dictionary = {"hF": Vector3(9.6, 16.3, -5.8), "hB": Vector2(12, 12), "gF": 53.8, "sa": -30}
const _READY_ALONE: Dictionary = {
	"hold": SideShaft.STAFF, "two": 0, "span": SideStaff.SPAN, "open": 0, "plant": 0, "hF": Vector3(13.4, 11.5, 3.8), "hB": Vector3(5.7, 22, 4.8), "gF": 44.2, "sa": -22,
	"hx": 0, "hy": 46.7, "sp": 6, "bd": 2, "hd": -5, "tw": -0.3, "fx": -11.5, "fa": 0, "gx": 9.6, "mood": 1,
}
const _HOME: Dictionary = {
	"x": 0, "hF": {"at": Vector2(15.4, -51.9)}, "hB": Vector2(12, 12), "gF": SideStaff.GRIP, "two": 1, "plant": 1, "kx": 15.4, "ky": 0, "sa": 0, "oF": SideStaff.ASIDE, "qF": SideStaff.ASIDE,
	"hx": 0, "hy": 50.1, "sp": 1, "bd": 0, "hd": -1, "tw": 0, "fx": -3.4, "fa": 0, "gx": 3.8, "mood": 0,
}
const _LIFTED: Dictionary = {"hF": Vector3(14.4, 0, 4.8), "hB": Vector3(13.4, 14.4, 1.9), "sa": -4, "hx": -2.9, "hy": 45.8, "sp": -2, "bd": -2, "hd": 1, "tw": -0.7, "fx": -11.5, "fa": 0, "gx": 8.6}
const _OUT: Dictionary = {"hF": Vector3(27.8, 2.9, 1.9), "hB": Vector3(-8.6, 24, 5.8), "sa": -54, "hx": 2.9, "hy": 43.8, "sp": 12, "bd": 4, "hd": -10, "tw": 0.8, "fx": -19.2, "fa": 18, "gx": 15.4, "mood": 2}
const _LET_GO: Dictionary = {"pow": 1, "fx": [["flash", 0, 0]]}
static var clips: Dictionary[StringName, Array] = {
	&"clip.staff_stand": [
		[16, "io", _HOME.merged({"hold": SideShaft.STAFF, "span": SideStaff.SPAN, "open": 0})],
		[56, "io", {"hy": 49.7, "bd": 1.2}], [56, "io", {"hy": 50.1, "bd": 0}], [24, "io", {"hd": 4}], [40, "l", {}], [20, "io", {"hd": -1}], [30, "l", {}],
	],
	&"clip.staff_guard": [
		[14, "io", _STANCE.merged(_BOTH).merged({"hF": Vector3(15.3, 9.6, -5.8), "hB": Vector2(16, 0), "gF": 50, "sa": -12, "hx": -1, "hy": 44.8, "sp": 5, "hd": -3, "fx": -14.4, "gx": 11.5, "ward": 1}, true)],
		[42, "io", {"hy": 44.3, "sp": 6}], [42, "io", {"hy": 44.8, "sp": 5}],
	],
	&"clip.staff_bolt": [[14, "io", _READY_ALONE], [16, "io", _LIFTED], [8, "l", {}], [6, "o", _OUT.merged({"x": 7.7}), _LET_GO], [26, "l", {}], [20, "io", _READY_ALONE], [8, "l", {}], [24, "io", _HOME]],
	# Three in a row, each a step further and from a shorter wind up.
	&"clip.staff_bolts": [
		[12, "io", _READY_ALONE], [14, "io", _LIFTED], [4, "l", {}], [5, "o", _OUT.merged({"x": 5.8}), _LET_GO], [7, "l", {}],
		[9, "io", _LIFTED], [5, "o", _OUT.merged({"x": 13.4}), _LET_GO], [6, "l", {}], [9, "io", _LIFTED], [5, "o", _OUT.merged({"x": 23}), _LET_GO],
		[26, "l", {}], [20, "io", _READY_ALONE], [8, "l", {}], [24, "io", _HOME],
	],
	# Both hands lift it, it gathers, and all of it goes at once.
	&"clip.staff_critical": [
		[14, "io", _STANCE.merged(_BOTH).merged(_READY)],
		[22, "io", {"hF": Vector3(16.3, -1.9, -5.8), "hB": Vector2(16, -12), "sa": -8, "hx": -1.9, "hy": 48, "sp": -7, "bd": -4, "hd": 7, "tw": -0.4, "fx": -10.6, "gx": 8.6}],
		[52, "l", {"hy": 48.6, "sp": -9}, {"fx": [["charge", 0, 0, 0, 52]]}],
		[7, "j", _OUT.merged({"x": 13.4, "hF": Vector3(12.5, 12.5, -7.7), "hB": Vector2(22, 6), "sa": -68}, true), _LET_GO], [36, "l", {"x": 9.6, "hx": 1}], [16, "io", {"hx": 0, "sp": 8}], [20, "io", _STANCE.merged(_BOTH).merged(_READY)], [8, "l", {}], [24, "io", _HOME],
	],
	&"clip.staff_slip": [
		[6, "o", _STANCE.merged(_BOTH).merged(_READY).merged({"hx": -5, "hy": 45, "sp": -14, "bd": -6, "hd": 9, "tw": -0.6, "fx": -17, "gx": 12, "ghost": 1}, true)],
		[10, "l", {"ghost": 0}], [16, "io", _STANCE], [18, "io", _HOME],
	],
	&"clip.staff_raise": [
		[14, "io", _STANCE.merged(_BOTH).merged(_READY)],
		[20, "io", {"hF": Vector3(16.3, -4, -5.8), "hB": Vector2(16, -14), "sa": -4, "hy": 50.1, "sp": -4, "bd": -3, "hd": 5, "tw": 0, "fx": -6, "gx": 7}],
		[6, "l", {}, {"fx": [["flash", 0, 0]]}], [34, "l", {}], [24, "io", _HOME],
	],
	&"clip.staff_point": [[16, "io", _READY_ALONE.merged({"mood": 0}, true)], [16, "io", {"hF": Vector3(24, 6, 2), "sa": -52, "sp": 7, "hd": -4}], [34, "l", {}], [24, "io", _HOME]],
	# Lifted straight up and brought down on its foot: light runs out over
	# the ground to both sides.
	&"clip.staff_slam": [
		[14, "io", _HOME.merged({"hold": SideShaft.STAFF, "span": SideStaff.SPAN, "open": 0, "two": 0, "hF": {"at": Vector2(16.3, -58.7)}, "aB": [2, 8, 1], "oB": 3, "qB": 3, "gF": SideStaff.GRIP_ALONE, "kx": 18.3, "oF": SideStaff.ASIDE_ALONE, "qF": SideStaff.ASIDE_ALONE}, true)],
		[20, "io", {"hF": {"at": Vector2(18.3, -74)}, "ky": 15.3, "hB": Vector3(7.7, 21, 4.8), "hy": 50.1, "sp": -4, "bd": -2, "hd": 3, "mood": 1}], [8, "l", {}],
		[5, "j", {"hF": {"at": Vector2(18.3, -58.7)}, "ky": 0, "hy": 43.3, "sp": 9, "bd": 5, "hd": -6, "fx": -11.5, "gx": 7.7, "mood": 2}, {"fx": [["slam", 18.3, 0], ["flash", 0, 0]]}],
		[30, "l", {}], [26, "io", _HOME],
	],
	# From low behind to high ahead, to push back whoever stands close.
	&"clip.staff_sweep": [
		[14, "io", _STANCE.merged(_BOTH).merged(_READY)],
		[16, "io", {"hF": Vector3(-6.7, 17.2, 0), "hB": Vector2(2, 22), "gF": 59.6, "sa": -128, "hx": -3.8, "hy": 44.2, "sp": 6, "tw": -0.8, "fx": -13.4, "gx": 10.6}], [4, "l", {}],
		[7, "o", _OUT.merged({"x": 15, "hF": Vector3(14.4, 8.6, -7.7), "hB": Vector2(22, 4), "gF": 59.6, "sa": -68, "sp": 9, "ghost": 1}, true)], [20, "l", {"ghost": 0}], [24, "io", _STANCE.merged(_BOTH).merged(_READY)], [8, "l", {}], [24, "io", _HOME],
	],
}
