class_name SideClips
extends RefCounted
## Every clip by id, and the approved moves with a sword, as SideKeys lists: standing,
## guard, turning, the cuts, the critical chain, bow, roll, dodge and the shy
## one. Numbers come from the frozen reference (Docs/systems/side_rig.md);
## change them only when the look itself is to change. Gestures for scripts
## are in SideGestures, other weapons' moves in tables of their own (get_tables).
## [codeblock]
## var keys := SideKeys.new(SideClips.get_keys(&"clip.combo"), body, weapon, pose)
## [/codeblock]

const AT_SIDE := Vector2(2.2, 30.9)

## Nearer than this to its place a figure needs no step back.
const AT_HOME: float = 12.0
## How far ahead the blow is that _HOP_BACK comes back from.
const BLOW_X: float = 86.0
## Where clips can be broken off that get_open_frame() cannot tell: back on
## its feet.
const OPEN_FRAMES: Dictionary[StringName, float] = {&"clip.roll": 86.0}
## Clips drawn for free hands that can be done sword in hand, and where the
## near hand then holds it.
const IN_HAND: Dictionary[StringName, Vector2] = {&"clip.hit": Vector2(11, 13), &"clip.dodge": Vector2(17, 13)}

## Loops: how many frames at a clip's end repeat; what comes before is the
## way in.
const LOOP_FRAMES: Dictionary[StringName, float] = {&"clip.stand": 110.0, &"clip.stand_facing": 110.0, &"clip.guard": 138.0, &"clip.guard_bare": 84.0, &"clip.shy": 194.0}
## Clips with the sword in hand from their first frame on.
const DRAWN: Array[StringName] = [&"clip.guard", &"clip.stagger", &"clip.raise_drawn", &"clip.cut", &"clip.combo", &"clip.critical", &"clip.sheathe", &"clip.blade_guard", &"clip.blade_cut", &"clip.blade_combo", &"clip.blade_critical", &"clip.lead_critical", &"clip.draw_cut"]
## Where the target of the combo and the critical stands, and how far from it
## the combo's blows are struck.
const TARGET_X: float = 134.0
const BLOW_REACH: float = 48.0
## Frames of each clip on which a blow lands.
const HITS: Dictionary[StringName, Array] = {
	&"clip.cut": [26, 38], &"clip.combo": [26, 38, 63], &"clip.critical": [37, 57, 69, 88, 103, 110, 120, 152, 235], &"clip.shoot": [82],
	&"clip.strike": [20], &"clip.palm": [43], &"clip.chant": [100], &"clip.strikes": [20, 69, 118],
}
const _TABLE_LOOPS: Array[Dictionary] = [
	SideFistClips.LOOP_FRAMES, SideSpearClips.LOOP_FRAMES, SideScholarClips.LOOP_FRAMES, SideBladeClips.LOOP_FRAMES,
	SideStudyClips.LOOP_FRAMES, SideChildClips.LOOP_FRAMES, SideStoutClips.LOOP_FRAMES, SidePauperClips.LOOP_FRAMES,
	SideCaneClips.LOOP_FRAMES, SideLifeClips.LOOP_FRAMES, SideTorchClips.LOOP_FRAMES, SideWandClips.LOOP_FRAMES, SideStaffClips.LOOP_FRAMES,
	SideShieldClips.LOOP_FRAMES, SidePainClips.LOOP_FRAMES, SideRestClips.LOOP_FRAMES, SideClimbClips.LOOP_FRAMES, SideFrailClips.LOOP_FRAMES,
	SideDeedClips.LOOP_FRAMES, SideOrdealClips.LOOP_FRAMES,
]
## With the bow; what flies then is an arrow.
const SHOTS: Array[StringName] = [&"clip.shoot", &"clip.shoots", &"clip.shoot_far"]
## The hit of the critical that lands once the sword is back: it breaks.
const LAST_IS_BURST: Array[StringName] = [&"clip.critical", &"clip.blade_critical", &"clip.lead_critical"]

const _STAND: Array = [
	[14, "io", {"hF": AT_SIDE, "hB": "scab"}],
	[55, "io", {"hy": 49.8, "sp": 4, "bd": 1, "hd": -1, "hF": Vector2(5.2, 30)}],
	[55, "io", {"hy": 50.1, "sp": 3, "bd": 0, "hd": 0, "hF": Vector2(2.2, 30.9)}],
]
# Seen from the front or back: feet side by side, weight on one hip.
const _STAND_FACING: Array = [
	[14, "io", {"hF": AT_SIDE, "hB": "scab", "fx": 1.5, "gx": 1.5, "hz": 0.6}],
	[55, "io", {"hy": 49.8, "sp": 4, "bd": 1, "hd": -1, "hF": Vector2(5.2, 30)}],
	[55, "io", {"hy": 50.1, "sp": 3, "bd": 0, "hd": 0, "hF": AT_SIDE}],
]
const _GUARD: Array = [
	[12, "io", {"sheathed": 0, "duo": 1, "quiet": 1, "mood": 1, "hx": 0, "hy": 47.6, "sp": 8, "bd": 2, "hd": -6, "tw": 0.2, "fx": -15, "fa": 0, "gx": 13, "hF": Vector2(18, 15.4), "hB": Vector2(14, 18)}, {"aim": 124}],
	[44, "io", {"hy": 47.2, "sp": 9, "hF": Vector2(17.5, 16.6)}, {"aim": 121}],
	[40, "io", {"hy": 47.7, "sp": 8, "hF": Vector2(18, 14.6)}, {"aim": 127}],
	[14, "io", {"hx": 1.4, "hy": 47.1, "sp": 9.5, "hF": Vector2(20.5, 14.4)}, {"aim": 117}],
	[40, "io", {"sheathed": 0, "duo": 1, "quiet": 1, "mood": 1, "hx": 0, "hy": 47.6, "sp": 8, "bd": 2, "hd": -6, "tw": 0.2, "fx": -15, "fa": 0, "gx": 13, "hF": Vector2(18, 15.4), "hB": Vector2(14, 18)}, {"aim": 124}],
]
const _DRAW_CUT: Array = [
	[9, "o", {"hx": -3, "hy": 45.8, "sp": 20, "bd": 7, "hd": -14, "tw": -0.5, "fx": -20, "gx": 14, "hF": "hilt", "hB": "scab", "mood": 1}],
	[9, "l", {"hy": 45.3}],
	[4, "j", {"hF": "draw", "sb": 8, "sheathed": 0, "pull": 1}],
]
# The same frames for a sword already out.
const _WIND_UP: Array = [
	[9, "o", {"hx": -3, "hy": 45.8, "sp": 20, "bd": 7, "hd": -14, "tw": -0.5, "fx": -20, "gx": 14, "sheathed": 0, "duo": 0, "hF": Vector2(-14, 23), "hB": Vector2(12, 22), "mood": 1}, {"aim": -40}],
	[9, "l", {"hy": 45.3}],
	[4, "j", {"hF": Vector2(-6, 27)}, {"aim": 0}],
]
const _TWO_BLOWS: Array = [
	[5, "q", {"x": 66, "y": 13, "hx": 2, "hy": 47, "sp": 10, "bd": -8, "hd": 0, "tw": 0.6, "pull": 0, "sb": 0, "grip": 42, "hF": Vector2(5.2, -30.8), "hB": Vector2(-22, 22), "fx": -23, "fy": 4, "fa": 50, "gx": 17, "gy": 8, "ga": -8, "ghost": 1, "mood": 2}],
	[8, "q", {"x": 78, "y": 20, "grip": 58, "duo": 1, "tw": 0.2, "sp": 4, "bd": -12, "hF": Vector2(10, -27.5), "hB": Vector2(6, -20), "ghost": 0}],
	[4, "j", {"x": 86, "y": 0, "hx": 2, "hy": 46.2, "sp": 24, "bd": 10, "hd": -16, "tw": 0.3, "grip": 36, "hF": Vector2(23.6, 19), "hB": Vector2(18, 20), "fx": -21, "fy": 1.5, "fa": 26, "gx": 21, "gy": 0, "ga": 0, "ghost": 1}],
	[13, "l", {"hy": 45.9, "ghost": 0}],
]
const _HOP_BACK: Array = [
	[7, "q", {"x": 40, "y": 9, "hy": 47, "sp": 6, "bd": 0, "hd": -4, "tw": 0, "grip": 44, "hF": Vector2(20, 12), "hB": Vector2(15, 15), "fx": -6, "fy": 3, "fa": 30, "gx": 14, "gy": 4, "ga": -8}],
	[6, "j", {"x": 0, "y": 0, "hy": 46, "sp": 14, "bd": 4, "hd": -8, "fx": -13, "fy": 0, "fa": 0, "gx": 12, "gy": 0, "ga": 0}],
]
# Out of the scabbard and into the guard.
const _UNSHEATHE: Array = [
	[7, "o", {"hy": 48, "sp": 11, "bd": 3, "hd": -6, "tw": -0.4, "fx": -12, "gx": 11, "hF": "hilt", "hB": "scab", "mood": 1}],
	[5, "j", {"hF": "draw", "sb": 8, "sheathed": 0, "pull": 1}],
]
const _SPIN_CUT: Array = [
	[6, "o", {"yaw": -32, "grip": 44, "hx": 0, "hy": 48.3, "sp": 8, "bd": 2, "hd": -4, "hF": Vector2(25, -7), "hB": Vector2(18, 4), "fx": -11, "fa": 0, "fy": 0, "gx": 12}],
	[6, "l", {"yaw": -360, "grip": 32, "hy": 46, "hx": 2, "sp": 16, "bd": 6, "hd": -9, "tw": 0.3, "hF": Vector2(28.6, 10), "hB": Vector2(20, 12), "fx": -22, "fy": 1.5, "fa": 26, "gx": 22, "ghost": 1}],
	[17, "l", {"hy": 45.7, "ghost": 0}],
]
const _SHEATHE: Array = [
	[10, "io", {"duo": 0, "sheathed": 0, "hy": 47.6, "hx": 0, "sp": 12, "bd": 3, "tw": -0.4, "hF": "draw", "sb": 8, "hB": "scab", "fx": -12, "fa": 0, "fy": 0, "gx": 12, "mood": 1}],
	[6, "q", {"pull": 1, "hF": "hilt", "sb": 0}],
	[1, "l", {"pull": 0, "sheathed": 1}],
]
const _CRITICAL: Array = [
	[12, "o", {"hx": -3, "hy": 45.8, "sp": 20, "bd": 7, "hd": -14, "tw": -0.5, "fx": -20, "gx": 14, "hF": "hilt", "hB": "scab", "mood": 1, "eyes": 1}],
	[18, "l", {"hy": 44.8, "sp": 23}],
	[4, "j", {"hF": "draw", "sb": 8, "sheathed": 0, "pull": 1}],
	[4, "l", {"x": 212, "eyes": 0, "pull": 0, "sb": 0, "grip": 10, "hx": 3, "hy": 44.6, "sp": 24, "bd": 6, "hd": -16, "tw": 1, "hF": Vector2(31.2, 2), "hB": Vector2(-29, 10), "fx": -25, "fy": 3, "fa": 34, "gx": 24, "ghost": 2, "mood": 2}],
	[11, "l", {"hy": 44.3, "ghost": 0}],
	[5, "io", {"yaw": -180, "x": 206, "hx": 0, "hy": 46, "sp": 20, "bd": 8, "hd": -12, "tw": -0.4, "duo": 1, "hF": Vector2(-9, 27), "hB": Vector2(4, 26), "fx": -19, "fy": 1.5, "fa": 22, "gx": 14}, {"aim": -62}],
	[4, "j", {"x": 164, "y": 24, "hy": 47, "sp": -4, "bd": -10, "hd": 4, "tw": 0.3, "grip": 34, "hF": Vector2(15, -25.5), "hB": Vector2(-23, 20), "fx": -15, "fy": -1, "fa": 62, "gx": 12, "gy": 12, "ga": 20, "ghost": 1}, {"up": 1}],
	[4, "l", {"y": 27, "ghost": 0}],
	[9, "l", {"duo": 0, "yaw": -540, "x": 160, "y": 15, "sp": 6, "bd": 0, "hd": -2, "grip": 8, "hF": Vector2(31.2, 1), "hB": Vector2(-30.6, 4), "fx": -10, "fy": 3, "fa": 60, "gx": 10, "gy": 13, "ghost": 1}, {"e": {"uF": "o", "lF": "o", "grip": "o", "duo": "o", "y": "j"}}],
	[4, "l", {"y": 14, "ghost": 0}],
	[5, "o", {"rot": -24, "x": 154, "y": 52, "quiet": 1, "grip": 40, "sp": -4, "bd": -8, "hF": Vector2(2, -31), "hB": Vector2(-20, 22)}],
	[10, "l", {"quiet": 0, "rot": 360, "x": 84, "y": 16, "grip": 8, "sp": 16, "bd": 12, "hd": 6, "hF": Vector2(27, 15.6), "hB": Vector2(-24, 18), "fx": 4, "fy": 8, "fa": 40, "gx": 13, "gy": 13, "ga": 30, "ghost": 1}, {"e": {"y": "i"}}],
	[4, "o", {"x": 74, "y": 0, "hy": 44.5, "sp": 20, "bd": 6, "hd": -12, "fx": -19, "fy": 1.5, "fa": 22, "gx": 17, "gy": 0, "ga": 0, "ghost": 0}],
	[1, "l", {"rot": 0}, {"cut": 2}],
	[6, "io", {"yaw": -720, "x": 70, "hx": -2, "hy": 47, "sp": 4, "bd": 0, "hd": 0, "tw": -0.8, "hF": Vector2(4, 9), "hB": Vector2(25, 10), "fx": -16, "gx": 14, "quiet": 1}, {"aim": 90}],
	[2, "j", {"x": 74, "hx": 2, "hy": 46, "sp": 14, "bd": 4, "hd": -8, "tw": 1, "hF": Vector2(31.2, 0), "hB": Vector2(-28, 11), "fx": -22, "fy": 1.5, "fa": 26, "gx": 20, "ghost": 1}, {"aim": 90}],
	[2, "l", {}],
	[3, "q", {"duo": 0, "hx": 0, "sp": 6, "tw": -0.4, "hF": Vector2(6, 8), "hB": Vector2(4, 22), "ghost": 0}, {"aim": 80}],
	[2, "j", {"x": 78, "hx": 2, "hy": 46, "sp": 14, "bd": 4, "hd": -8, "tw": 1, "hF": Vector2(30.2, 8), "hB": Vector2(-28, 11), "fx": -22, "fy": 1.5, "fa": 26, "gx": 20, "ghost": 1}, {"aim": 80}],
	[2, "l", {}],
	[6, "q", {"duo": 1, "hx": 0, "sp": 6, "tw": -0.4, "hF": Vector2(6, 8), "hB": Vector2(4, 22), "ghost": 0}, {"aim": 104}],
	[2, "j", {"x": 86, "hx": 2, "hy": 46, "sp": 14, "bd": 4, "hd": -8, "tw": 0.3, "hF": Vector2(27.6, 6), "hB": Vector2(18, 12), "fx": -22, "fy": 1.5, "fa": 26, "gx": 20, "ghost": 1}, {"aim": 108}],
	[2, "l", {}],
	[7, "l", {"ghost": 0}],
	[8, "o", {"x": 92, "y": 54, "hx": 0, "hy": 48, "sp": -8, "bd": -12, "hd": 8, "tw": 0, "duo": 1, "grip": 58, "hF": Vector2(9, -28), "hB": Vector2(6, -22), "fx": -18, "fy": 12, "fa": 66, "gx": 8, "gy": 9, "ga": 40, "ghost": 1}, {"e": {"grip": "io"}, "up": 1}],
	[12, "q", {"y": 58, "grip": 68, "ghost": 0}],
	[4, "j", {"quiet": 0, "x": 172, "y": 0, "hx": 3, "hy": 44.6, "sp": 27, "bd": 11, "hd": -17, "tw": 0.3, "grip": 36, "hF": Vector2(23, 19.6), "hB": Vector2(18, 20), "fx": -25, "fy": 3, "fa": 34, "gx": 23, "gy": 0, "ga": 0, "ghost": 1}, {"down": 1}],
	[9, "o", {"x": 216, "ghost": 1}],
	[16, "l", {"ghost": 0, "hy": 44.3}],
	[13, "io", {"hy": 48.8, "hx": 0, "sp": 4, "bd": 1, "hd": 1, "tw": 0.4, "hF": Vector2(23, 5), "hB": "scab", "fx": -10, "fy": 0, "fa": 0, "gx": 9, "eyes": 1, "mood": 0, "quiet": 1}, {"aim": 174}],
	[10, "l", {}],
	[9, "io", {"duo": 0, "hF": Vector2(25, 17), "tw": 0.5}, {"aim": 30}],
	[8, "io", {"hF": "draw", "sb": 8, "hy": 49, "sp": 6, "hd": 4, "tw": -0.2}],
	[14, "io", {"pull": 1, "hF": "hilt", "sb": 0}],
	[4, "l", {"pull": 0, "sheathed": 1, "hd": 7}],
	[26, "l", {"hy": 48.7}],
	[6, "o", {"eyes": 0, "yaw": -180}],
]
const _ROLL: Array = [
	[8, "o", {"hx": -3, "hy": 45.8, "sp": 20, "bd": 7, "hd": -14, "tw": -0.5, "fx": -20, "gx": 14, "hF": Vector2(-19, 23), "hB": Vector2(-12, 27), "mood": 1}],
	[4, "l", {}],
	[7, "l", {"x": 32, "y": 17, "rot": 62, "hy": 46, "sp": 12, "bd": 8, "hd": -8, "hF": Vector2(19, -23), "hB": Vector2(22, -20), "fx": -9, "fy": 0, "fa": 55, "gx": -2, "gy": 5, "ga": 55}, {"e": {"y": "q"}}],
	[5, "l", {"x": 50, "y": -12, "rot": 142, "hy": 40, "sp": 34, "bd": 32, "hd": 34, "hF": Vector2(16, 12), "hB": Vector2(18, 12), "fx": 13, "fy": 12, "fa": 40, "gx": 17, "gy": 15, "ga": 40}],
	[7, "l", {"x": 72, "y": -25, "rot": 244, "hy": 40, "sp": 40, "bd": 34, "hd": 34, "fx": 17, "fy": 20, "gx": 21, "gy": 23}],
	[6, "l", {"x": 90, "y": -7, "rot": 330, "hy": 33, "sp": 42, "bd": 20, "hd": 8, "fx": 6, "fy": 3, "fa": 0, "gx": 13, "gy": 5, "ga": 0}],
	[5, "o", {"x": 96, "y": 0, "rot": 360, "hy": 36, "hx": -3, "sp": 34, "bd": 10, "hd": -20, "fx": -14, "fy": 1.5, "fa": 20, "gx": 13, "gy": 0, "hF": "hilt", "hB": "scab"}],
	[12, "l", {"hy": 37}],
	[1, "l", {"rot": 0}, {"cut": 2}],
]
const _DODGE: Array = [
	[4, "o", {"x": -40, "hx": -5, "hy": 40.5, "sp": -34, "bd": -16, "hd": 24, "tw": -0.4, "fx": -19, "gx": 24, "gy": 1, "ga": -20, "hF": Vector2(25, 15), "hB": Vector2(-22, 20), "ghost": 2, "mood": 1}],
	[15, "q", {"x": -46, "hy": 39.5, "sp": -38, "ghost": 0, "hF": Vector2(21, 20), "hB": Vector2(-16, 24)}],
	[9, "io", {"x": -44, "hx": 2, "hy": 42.5, "sp": 22, "bd": 6, "hd": -14, "gx": 15, "gy": 0, "ga": 0, "fx": -15, "hF": "hilt", "hB": "scab"}],
	[9, "io", {"x": 0, "hx": 0, "hy": 46.5, "sp": 14, "fx": -12, "gx": 11, "ghost": 1, "hF": Vector2(-15, 25)}],
	[14, "io", {"hy": 50.1, "sp": 3, "bd": 0, "hd": 0, "tw": 0, "fx": -6, "gx": 7, "ghost": 0, "mood": 0, "hF": Vector2(2.2, 30.9)}],
]
const _SHOOT: Array = [
	[12, "io", {"bow": 1, "hy": 49.4, "sp": 2, "hF": Vector2(-8, 24), "hB": Vector2(18, 18), "fx": -9, "gx": 9}],
	[15, "io", {"bow": 2, "hy": 48.9, "sp": 0, "tw": -0.5, "aF": [84, 107, 0.52], "hB": Vector2(29, -1.6), "draw": 0.1, "fx": -12, "gx": 12, "mood": 1}],
	[26, "io", {"aF": [62, 82, -0.66], "hB": Vector2(29.5, -2.2), "draw": 1, "hy": 48.5, "tw": -1.4, "sp": -3, "bd": 1, "hd": 2}],
	[22, "l", {"aF": [62, 82, -0.7], "hy": 48.4}],
	[2, "l", {"bow": 1, "draw": 0, "aF": [66, 86, -0.98], "sp": -5, "mood": 2}, {"from": {"draw": 0}}],
	[18, "q", {"aF": [70, 92, -1], "sp": -4, "mood": 1}],
	[16, "io", {"hF": Vector2(-17, 24), "hB": Vector2(24, 17), "hy": 49, "sp": -1, "tw": -0.4}],
	[16, "io", {"hF": Vector2(2.2, 30.9), "hB": Vector2(12, 26), "hy": 49.3, "sp": 2, "tw": 0, "bd": 0, "fx": -7, "gx": 8, "mood": 0}],
	[12, "io", {"bow": 0, "hF": Vector2(2.2, 30.9), "hB": "scab", "hy": 50.1, "sp": 3, "hd": 0, "fx": -6, "gx": 7}],
]
const _SHY: Array = [
	[24, "io", {"hF": Vector2(9, 24.5), "hB": Vector2(10, 24), "inF": 1, "inB": 1, "knee": 1, "blush": 0.75, "hd": 9, "sp": 2, "tilt": 5, "gaze": -1, "nod": 0.9, "hz": -0.9, "fx": 1.5, "gx": 1.5, "aim": 90, "turns": 1}],
	[40, "io", {"hz": 1.6, "tilt": -5, "gaze": -1, "hy": 49.7, "hF": Vector2(8.6, 25), "hB": Vector2(9.6, 24.5)}],
	[34, "io", {"hz": -0.4, "tilt": 3, "gaze": 1, "nod": 0.5, "hy": 50.1, "hd": 5, "blush": 0.9}],
	[16, "l", {"hz": -0.8}],
	[26, "io", {"hF": Vector2(8.8, -4), "inF": 0.7, "tilt": 9, "hz": -1.8, "nod": 1.1, "hd": 12, "blush": 1, "eyes": 1, "hy": 49.6, "hB": Vector2(8, 22), "inB": 0.9, "ga": 16}],
	[36, "io", {"tilt": 6, "hz": -1.2, "hd": 10, "hF": Vector2(8.8, -3.5)}],
	[12, "io", {"eyes": 0, "gaze": -0.6}],
	[30, "io", {"hF": Vector2(9, 24.5), "hB": Vector2(10, 24), "inF": 1, "inB": 1, "blush": 0.75, "hd": 9, "hy": 50.1, "tilt": 5, "gaze": -1, "nod": 0.9, "hz": -0.9, "ga": 0}],
]

# The guard's way in just after the pull, which it ends.
static var _guard_after_pull: Array = _with_fields(_GUARD[0], {"pull": 0, "sb": 0})
static var _cache: Dictionary[StringName, Array] = {}


## Clips written for any body and weapon: arms keep within a shoulder's reach.
## Asked for anew each time: gathered in a static variable, a table whose
## class loads after this one would stay empty for good.
static func get_tables() -> Array[Dictionary]:
	return [
		SideFistClips.CLIPS, SideSpearClips.CLIPS, SideScholarClips.CLIPS, SideBladeClips.CLIPS,
		SideStudyClips.CLIPS, SideChildClips.CLIPS, SideStoutClips.CLIPS, SidePauperClips.CLIPS,
		SideCaneClips.CLIPS, SideLifeClips.CLIPS, SideTorchClips.clips, SideWandClips.clips, SideStaffClips.clips,
		SideShieldClips.CLIPS, SidePainClips.CLIPS, SideRestClips.clips, SideClimbClips.clips, SideFrailClips.clips,
		SideDeedClips.clips, SideOrdealClips.clips,
	]


static func has_clip(clip_id: StringName) -> bool:
	return not get_keys(clip_id).is_empty()


## The keys of a clip; `is_drawn`: the sword is out already, so a cut winds
## up instead of drawing, in the same time.
static func get_keys(clip_id: StringName, is_drawn: bool = false) -> Array:
	var cache_id := StringName("%s:%s" % [clip_id, is_drawn])
	if not _cache.has(cache_id):
		_cache[cache_id] = _make_keys(clip_id, _WIND_UP if is_drawn else _DRAW_CUT, is_drawn)
	return _cache[cache_id]


## How many frames at the end repeat; 0 for a clip that ends.
static func get_loop_frames(clip_id: StringName) -> float:
	for table: Dictionary in _TABLE_LOOPS:
		if table.has(clip_id):
			return table[clip_id]
	return LOOP_FRAMES.get(clip_id, 0.0)


## Arms keep within a shoulder's reach instead of whirling with a blade.
static func is_natural(clip_id: StringName) -> bool:
	return get_tables().any(func(table: Dictionary) -> bool: return table.has(clip_id))


## Moves of the sword arm that go round the shoulder.
static func is_whirling(clip_id: StringName) -> bool:
	return DRAWN.has(clip_id) or clip_id == &"clip.raise" or SHOTS.has(clip_id)


## Frames on which a blow lands.
static func get_hits(clip_id: StringName) -> Array:
	for table: Dictionary in [HITS, SideBladeClips.HITS, SideRangedClips.HITS, SideShieldClips.HITS]:
		if table.has(clip_id):
			return table[clip_id]
	var hits: Array = []
	var frame := 0
	for key: Array in get_keys(clip_id):
		var options: Dictionary = key[3] if key.size() > 3 else {}
		if options.has("pow"):
			hits.append(frame + int(options.get("on", key[0])))
		if options.has("throw"):
			hits.append(frame + int(options["throw"]["n"]))
		frame += key[0]
	return hits


static func get_frames(clip_id: StringName) -> float:
	var frames := 0.0
	for key: Array in get_keys(clip_id):
		frames += key[0]
	return frames


## Where a clip can be broken off for a guard: its first frame after the last
## blow on which the figure is back in its place, or starts to put the
## weapon away (x), and how many frames the way home takes from there (y).
static func get_open_frame(clip_id: StringName) -> Vector2:
	if OPEN_FRAMES.has(clip_id):
		return Vector2(OPEN_FRAMES[clip_id], 0.0)
	var hits := get_hits(clip_id)
	var last: float = hits[-1] if not hits.is_empty() else 0.0
	var frame := 0.0
	var x := 0.0
	for key: Array in get_keys(clip_id):
		var fields: Dictionary = key[2]
		var is_away := fields.get("hF") is String or fields.get("hB") is String
		if frame >= last and is_away and x != 0.0:
			break
		var was_ahead := x != 0.0
		x = fields.get("x", x)
		frame += key[0]
		if frame >= last and was_ahead and x == 0.0:
			break
	var home := get_way_home(x).reduce(func(sum: float, key: Array) -> float: return sum + key[0], 0.0) as float
	return Vector2(frame, home)


## The keys of a clip of IN_HAND with the sword out and held before the body.
static func keep_in_hand(clip_id: StringName, keys: Array) -> Array:
	var held := keys.duplicate(true)
	var is_first := true
	for key: Array in held:
		var fields: Dictionary = key[2]
		if is_first:
			fields.merge({"sheathed": 0, "pull": 0, "sb": 0, "duo": 0}, true)
		if is_first or fields.has("hF"):
			fields["hF"] = IN_HAND[clip_id]
			key.resize(4)
			key[3] = {"aim": 135}
		if fields.get("hB") is String:
			fields["hB"] = Vector2(14, 20)
		is_first = false
	return held


## Keys that bring a figure `x` ahead of its place back into it: a hop, as
## the cuts end with; from behind a step.
static func get_way_home(x: float) -> Array:
	if absf(x) < AT_HOME:
		return []
	if x < 0.0:
		return [[9, "io", {"x": 0, "hx": 0, "hy": 46.5, "sp": 14, "fx": -12, "gx": 11}]]
	var keys := _HOP_BACK.duplicate(true)
	keys[0][2]["x"] = x * _HOP_BACK[0][2]["x"] / BLOW_X
	return keys


## The keys of a guard taken `x` ahead of the figure's place: on the way back
## it holds the weapon as in the guard.
static func come_home(x: float, guard: Array) -> Array:
	const OF_THE_CUT: Array[String] = ["hF", "hB", "grip"]
	var way := get_way_home(x).duplicate(true)
	if way.is_empty():
		return guard
	for field: String in OF_THE_CUT:
		(way[0][2] as Dictionary).erase(field)
	(way[0][2] as Dictionary).merge(guard[0][2])
	if guard[0].size() > 3:
		(way[0] as Array).append(guard[0][3])
	return way + guard


static func _make_keys(clip_id: StringName, opening: Array, is_drawn: bool) -> Array:
	match clip_id:
		&"clip.stand":
			return _STAND
		&"clip.stand_facing":
			return _STAND_FACING
		&"clip.guard":
			return _GUARD if is_drawn else _UNSHEATHE + _guard_after_pull + _GUARD.slice(1)
		&"clip.sheathe":
			return _SHEATHE
		&"clip.cut":
			return opening + _TWO_BLOWS + _HOP_BACK + _SHEATHE
		&"clip.combo":
			return opening + _TWO_BLOWS + _SPIN_CUT + _SHEATHE + _backflip(86.0, 46.0)
		&"clip.critical":
			return (_long_wind_up() + _CRITICAL.slice(3) if is_drawn else _CRITICAL) + _backflip_round(216.0, 98.0)
		&"clip.roll":
			return _ROLL + _backflip(96.0, 54.0)
		&"clip.dodge":
			return _DODGE
		&"clip.shoot":
			return _SHOOT
		&"clip.shoots", &"clip.shoot_far":
			return SideRangedClips.get_shot(clip_id, _SHOOT)
		&"clip.shy":
			return _SHY
		&"clip.strikes":
			return SideGestures.CLIPS[&"clip.strike"] + SideGestures.CLIPS[&"clip.strike"] + SideGestures.CLIPS[&"clip.strike"]
	if SideBladeClips.CLIPS.has(clip_id):
		var home := _backflip_round(176.0, 98.0, 720.0) if clip_id in LAST_IS_BURST else []
		return SideBladeClips.get_keys(clip_id, is_drawn) + home
	if SideStudyClips.CLIPS.has(clip_id):
		return SideStudyClips.get_keys(clip_id)
	for table: Dictionary in get_tables():
		if table.has(clip_id):
			return table[clip_id]
	return SideGestures.CLIPS.get(clip_id, [])


static func _with_fields(key: Array, fields: Dictionary) -> Array:
	var changed := key.duplicate(true)
	(changed[2] as Dictionary).merge(fields)
	return [changed]


static func _long_wind_up() -> Array:
	var keys := _WIND_UP.duplicate(true)
	keys[0][0] = 12
	keys[1][0] = 18
	return keys


# A backward somersault from `from_x` home to 0, `height` high: push off,
# tuck, open, land low, rise.
static func _backflip(from_x: float, height: float) -> Array:
	return [
		[6, "o", {"hy": 41, "hx": -2, "sp": 28, "bd": 12, "hd": -12, "tw": 0, "fx": -11, "gx": 11, "fa": 0, "ga": 0, "hF": Vector2(-16, 25), "hB": Vector2(-9, 28)}],
		[7, "q", {"y": height * 0.72, "x": from_x * 0.72, "rot": -80, "hy": 47, "sp": -14, "bd": -14, "hd": -12, "fx": -4, "fy": -1, "fa": 58, "gx": 3, "gy": 0, "ga": 60, "hF": Vector2(4, -30), "hB": Vector2(10, -29)}],
		[6, "l", {"y": height, "x": from_x * 0.48, "rot": -170, "hy": 44, "sp": 14, "bd": 16, "hd": 12, "fx": 9, "fy": 13, "fa": 50, "gx": 15, "gy": 17, "ga": 50, "hF": Vector2(15, 18), "hB": Vector2(18, 15)}, {"e": {"y": "q"}}],
		[6, "l", {"y": height * 0.8, "x": from_x * 0.24, "rot": -262, "hy": 44, "sp": 16, "bd": 14, "hd": 8, "fx": 6, "fy": 11, "fa": 42, "gx": 14, "gy": 14, "ga": 45}, {"e": {"y": "j"}}],
		[6, "l", {"y": 0, "x": 0, "rot": -360, "hy": 40, "sp": 18, "bd": 6, "hd": -8, "fx": -9, "fy": 0, "fa": 12, "gx": 10, "gy": 1, "ga": 6, "hF": Vector2(-19, 22), "hB": Vector2(24, 17)}, {"e": {"y": "j", "rot": "q"}}],
		[4, "o", {"rot": -360, "hy": 41, "hx": -4, "sp": 32, "bd": 10, "hd": -20, "fx": -14, "fy": 1.5, "fa": 20, "gx": 12, "gy": 0, "ga": 0, "hF": Vector2(-16, 24), "hB": Vector2(18, 23)}],
		[16, "io", {"hy": 43, "hF": Vector2(-11, 26), "hB": Vector2(15, 24)}],
		[20, "io", {"hy": 50.1, "hx": 0, "sp": 3, "bd": 0, "hd": 0, "fx": -6, "fy": 0, "fa": 0, "gx": 7, "hF": AT_SIDE, "hB": "scab", "mood": 0}],
	]


# The critical ends looking the other way: the same flip over the target,
# turning to face it while landing. `yaw`: how far it has spun before.
static func _backflip_round(from_x: float, height: float, yaw: float = 0.0) -> Array:
	var keys := _backflip(from_x, height)
	for index: int in keys.size():
		var fields: Dictionary = keys[index][2]
		if index < 5:
			keys[index][0] += 2
		fields["yaw"] = yaw - (180.0 if index < 7 else 360.0)
		if fields.has("rot"):
			fields["rot"] = -fields["rot"]
	return keys
