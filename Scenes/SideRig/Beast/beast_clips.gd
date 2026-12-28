class_name BeastClips
extends RefCounted
## The moves of four-legged animals that are not gaits, as lists for
## CreatureKeys. Fields are BeastPose.NAMES; "hips_down" and "chest_down" are
## shares of the way until the belly rests on the ground.
## Kinds of one skeleton share a move, some have their own.
## [codeblock]
## var keys := BeastClips.make_keys(CreatureMoves.CALL, kind_id, kind)
## [/codeblock]

## Loops repeat this many of their last frames; what comes before is the way
## in.
const LOOP_FRAMES: Dictionary[StringName, float] = {CreatureMoves.STAND: 180.0, CreatureMoves.GRAZE: CreatureKeys.LOOP_ALL, CreatureMoves.LIE: 190.0, CreatureMoves.SIT: 110.0}
## Seconds to go over into a clip that does not start from standing.
const FADE_SEC: Dictionary[StringName, float] = {CreatureMoves.GRAZE: 0.7}

const _SHARES: Dictionary[String, String] = {"hips_down": "rd", "chest_down": "cd"}
const _ALL: Array[StringName] = [CreatureMoves.STAND, CreatureMoves.HIT, CreatureMoves.FALL]
const _HOOFED: Array[StringName] = [CreatureMoves.GRAZE, CreatureMoves.CALL, CreatureMoves.LIE]
const _CLAWED: Array[StringName] = [CreatureMoves.SIT, CreatureMoves.LIE, CreatureMoves.CALL, CreatureMoves.POUNCE]
## Only for kinds with these heads.
const _BY_HEAD: Dictionary[StringName, Array] = {CreatureMoves.REAR: [&"horse"], CreatureMoves.CHARGE: [&"ox", &"pig", &"deer"], CreatureMoves.SWIPE: [&"tiger", &"cat", &"bear"]}

const _REST: Dictionary[String, float] = {
	"x": 0.0, "y": 0.0, "pitch": 0.0, "piv": 0.0, "rd": 0.0, "cd": 0.0, "arch": 0.0, "bend": 0.0, "nk": 0.0, "crv": 0.0, "hd": 0.0, "jaw": 0.0, "ear": 0.0, "eye": 1.0, "rage": 0.0,
	"tl": 0.0, "tw": 0.0, "sway": 1.0, "fan": 1.0, "wind": 0.0, "claw": 0.0, "reach": 0.0, "st": 1.0,
	"Hx": 0.0, "hx": 0.0, "Fx": 0.0, "fx": 0.0, "Hy": 0.0, "hy": 0.0, "Fy": 0.0, "fy": 0.0, "Hr": 0.0, "hr": 0.0, "Fr": 0.0, "fr": 0.0,
	"zh": 0.0, "zq": 0.9, "zf": 0.0, "zn": 0.0, "zx": 0.0,
}

const _STAND: Array = [
	[1, "l", {}], [70, "io", {"nk": 0.06, "hd": -0.04, "rd": 0.5}], [20, "io", {"ear": 0.9}], [16, "io", {"ear": -0.2}], [74, "io", {"nk": 0.0, "hd": 0.0, "rd": 0.0, "ear": 0.0}],
]
const _HIT: Array = [
	[1, "l", {}], [5, "o", {"x": -6.0, "cd": -4.0, "rd": -2.0, "nk": 0.12, "hd": -0.3, "jaw": 0.7, "ear": -1.0, "eye": 0.1, "tl": 0.3}], [7, "l", {}],
	[20, "io", {"x": 0.0, "cd": 0.0, "rd": 0.0, "nk": 0.0, "hd": 0.0, "jaw": 0.0, "ear": 0.0, "eye": 1.0, "tl": 0.0}],
]
# The legs give way, the head sinks last and rests on the ground.
const _FALL: Array = [
	[1, "l", {"zn": 1.0, "zx": 1.0}], [6, "o", {"nk": 0.15, "hd": -0.3, "jaw": 0.8, "ear": -1.0, "eye": 0.2}],
	[14, "i", {"st": 0.0, "chest_down": 0.7, "hips_down": 0.5, "zf": 0.7, "zh": 0.5, "zq": 1.1, "nk": -0.2}],
	[10, "o", {"hips_down": 1.0, "chest_down": 1.0, "zf": 1.0, "zh": 1.0, "eye": 0.05}, &"dust"],
	[26, "io", {"jaw": 0.1}],
]
const _NEIGH_IN: Array = [
	[1, "l", {}], [16, "io", {"nk": -0.1, "hd": 0.14, "cd": -1.0}],
	[12, "o", {"nk": 0.22, "hd": -0.5, "jaw": 1.0, "ear": -0.6, "cd": 1.5, "tl": 0.4, "eye": 0.4}, &"voice"],
]
const _NEIGH_OUT: Array = [
	[22, "io", {"nk": 0.1, "hd": -0.1, "jaw": 0.1, "eye": 1.0}], [26, "io", {"nk": 0.0, "hd": 0.0, "jaw": 0.0, "ear": 0.0, "cd": 0.0, "tl": 0.0}], [20, "l", {}],
]
# Weight onto the hind legs, a push up, both forefeet pawing the air, and
# down with weight.
const _REAR: Array = [
	[1, "l", {}], [16, "io", {"rd": -7.0, "cd": -3.0, "x": -5.0, "nk": -0.12, "hd": 0.2, "ear": -0.5}], [6, "l", {}],
	[15, "o", {
		"pitch": -0.8, "piv": -1.0, "x": 4.0, "rd": -5.0, "cd": 0.0, "Hx": -2.0, "hx": 4.0, "tl": 0.5, "nk": -0.18, "hd": 0.5, "ear": -0.4, "wind": 0.4,
		"Fx": 14.0, "Fy": 62.0, "Fr": 1.5, "fx": 24.0, "fy": 74.0, "fr": 1.2, "jaw": 0.8,
	}],
	[10, "io", {"Fx": 26.0, "Fy": 74.0, "Fr": 0.9, "fx": 13.0, "fy": 60.0, "fr": 1.6, "pitch": -0.86}],
	[10, "io", {"Fx": 13.0, "Fy": 60.0, "Fr": 1.6, "fx": 26.0, "fy": 74.0, "fr": 0.9}],
	[10, "io", {"Fx": 26.0, "Fy": 74.0, "Fr": 0.9, "fx": 13.0, "fy": 60.0, "fr": 1.6, "pitch": -0.8}],
	[8, "io", {"Fx": 20.0, "Fy": 58.0, "Fr": 0.9, "fx": 18.0, "fy": 62.0, "fr": 1.0, "jaw": 0.2}],
	[11, "i", {
		"x": 0.0, "pitch": 0.0, "piv": 0.0, "rd": 0.0, "jaw": 0.0, "ear": 0.0, "tl": 0.0, "Hx": 0.0, "hx": 0.0,
		"Fx": 4.0, "fx": 8.0, "Fy": 0.0, "fy": 0.0, "Fr": 0.0, "fr": 0.0, "cd": -6.0, "nk": -0.2, "hd": 0.12, "wind": 0.2,
	}, &"dust"],
	[12, "o", {"cd": 1.0}], [22, "io", {"cd": 0.0, "nk": 0.0, "hd": 0.0, "wind": 0.0}], [16, "l", {}],
]
# Pawing the ground, head down, a run and a toss of the horns.
const _CHARGE: Array = [
	[1, "l", {}], [18, "io", {"nk": -0.55, "hd": 0.5, "cd": -3.0, "x": -4.0, "ear": -0.7, "rage": 1.0, "jaw": 0.0}],
	[9, "io", {"Fx": 9.0, "Fy": 9.0, "Fr": 0.6}], [9, "i", {"Fx": -9.0, "Fy": 0.0, "Fr": 0.5}, &"dust_fore"],
	[9, "io", {"Fx": 8.0, "Fy": 9.0, "Fr": 0.6}], [9, "i", {"Fx": -9.0, "Fy": 0.0, "Fr": 0.5}, &"dust_fore"],
	[12, "io", {"x": -9.0, "rd": -4.0, "tl": 0.6}],
	[9, "i", {"x": 16.0, "y": 4.0, "Hx": -8.0, "hx": -4.0, "Hr": 0.8, "hr": 0.8, "Fx": 40.0, "Fy": 12.0, "Fr": 0.7, "fx": 30.0, "fy": 8.0, "fr": 0.7, "wind": 0.6}],
	[7, "l", {
		"x": 52.0, "y": 2.0, "Hx": 50.0, "hx": 40.0, "Hy": 7.0, "hy": 4.0, "Hr": 0.2, "hr": 0.6, "Fx": 54.0, "Fy": 0.0, "Fr": 0.0, "fx": 62.0, "fy": 0.0, "fr": 0.0, "rd": 0.0,
	}, &"dust"],
	[6, "o", {"x": 60.0, "y": 0.0, "Hx": 57.0, "hx": 60.0, "Hy": 0.0, "hy": 0.0, "Hr": 0.0, "hr": 0.0, "nk": 0.42, "hd": -0.55, "cd": 3.0}, &"hit"],
	[16, "l", {"nk": 0.38, "hd": -0.5}],
	[28, "io", {"nk": 0.0, "hd": 0.0, "cd": 0.0, "ear": 0.0, "rage": 0.0, "tl": 0.0, "x": 58.0, "Fx": 58.0, "fx": 58.0, "Hx": 58.0, "hx": 58.0, "wind": 0.0}], [18, "l", {}],
]
# Down on both knees, then the hindquarters, the hind legs folded away. A
# horse leaves one foreleg ahead ("zx", put in for it).
const _LIE_HOOFED: Array = [
	[1, "l", {}], [24, "io", {"st": 0.0, "chest_down": 0.55, "hips_down": 0.12, "zf": 0.6, "zh": 0.15, "zq": 1.05, "nk": -0.12, "x": 0.0}],
	[26, "io", {"hips_down": 1.0, "chest_down": 1.0, "zh": 1.0, "zf": 1.0, "tl": 0.4, "nk": 0.05, "hd": 0.0, "tw": -0.3}],
	[60, "io", {"nk": 0.12, "hd": -0.05, "ear": 0.7}], [60, "io", {"nk": 0.02, "hd": 0.08, "ear": -0.2, "eye": 0.1}],
	[40, "io", {"eye": 1.0, "nk": 0.08}], [30, "io", {"nk": 0.05, "hd": 0.0, "ear": 0.0}],
]
const _LIE_CLAWED: Array = [
	[1, "l", {"zn": 1.0, "zx": 1.0}], [22, "io", {"st": 0.0, "chest_down": 0.5, "hips_down": 0.45, "zf": 0.5, "zh": 0.45, "zq": 1.2, "nk": -0.05}],
	[22, "io", {"hips_down": 1.0, "chest_down": 1.0, "zf": 1.0, "zh": 1.0, "nk": 0.26, "hd": 0.12, "tw": -0.1}],
	[50, "io", {"nk": 0.32, "hd": 0.04, "ear": 0.6}], [50, "io", {"nk": 0.18, "hd": 0.2, "eye": 0.1, "ear": 0.0}], [30, "io", {"eye": 1.0, "nk": 0.26, "hd": 0.12}], [60, "l", {}],
]
const _SIT: Array = [
	[1, "l", {}],
	[24, "io", {
		"st": 0.0, "pitch": -0.62, "piv": 1.0, "x": 0.0, "rd": -4.0, "cd": 1.0, "bend": 0.22, "zh": 1.0, "zq": 1.45, "nk": 0.2, "hd": 0.5, "tl": 0.3, "tw": -0.55, "Fx": 9.0, "fx": 13.0,
	}],
	[40, "io", {"nk": 0.3, "hd": 0.36, "ear": 0.8}], [40, "io", {"nk": 0.22, "hd": 0.5, "ear": 0.0}], [30, "io", {"nk": 0.2}],
]
# Drawn together, the hips rocking for the spring, a push with both hind
# legs, long in the air, forefeet first onto the prey.
const _POUNCE: Array = [
	[1, "l", {}], [20, "io", {"cd": -13.0, "rd": -9.0, "x": -5.0, "nk": -0.32, "hd": 0.2, "ear": -0.5, "Fx": 7.0, "fx": 11.0, "Hx": 5.0, "hx": 10.0, "rage": 1.0, "tw": 0.2}],
	[8, "io", {"rd": -7.0, "x": -7.0}], [8, "io", {"rd": -10.0, "x": -4.0}], [8, "io", {"rd": -7.0, "x": -8.0}],
	[9, "i", {
		"x": 16.0, "y": 7.0, "rd": 4.0, "cd": 6.0, "pitch": -0.34, "Hx": 3.0, "hx": 8.0, "Hr": 0.9, "hr": 0.9, "Fx": 24.0, "Fy": 24.0, "Fr": 0.9, "fx": 32.0, "fy": 28.0, "fr": 0.8, "tl": 0.6,
	}, &"dust_hind"],
	[11, "o", {
		"x": 66.0, "y": 32.0, "rd": 0.0, "cd": 0.0, "pitch": -0.1, "arch": -4.0, "Hx": 34.0, "Hy": 26.0, "Hr": 1.5, "hx": 40.0, "hy": 30.0, "hr": 1.4,
		"Fx": 98.0, "Fy": 34.0, "Fr": -0.2, "fx": 104.0, "fy": 40.0, "fr": -0.2, "jaw": 1.0, "claw": 1.0, "nk": 0.05, "hd": -0.08, "ear": -1.0,
	}],
	[10, "i", {
		"x": 108.0, "y": 5.0, "pitch": 0.26, "arch": 3.0, "Fx": 124.0, "Fy": 0.0, "Fr": 0.0, "fx": 131.0, "fy": 0.0, "fr": 0.0, "Hx": 92.0, "Hy": 22.0, "Hr": 1.2, "hx": 98.0, "hy": 26.0, "hr": 1.2,
	}, &"hit"],
	[9, "o", {"x": 122.0, "y": 0.0, "pitch": 0.06, "arch": 4.0, "cd": -9.0, "rd": -3.0, "Hx": 122.0, "Hy": 0.0, "Hr": 0.0, "hx": 128.0, "hy": 0.0, "hr": 0.0}, &"dust"],
	[16, "io", {"cd": -7.0, "rd": -6.0, "arch": 0.0, "pitch": 0.0, "jaw": 0.3}],
	[30, "io", {
		"cd": 0.0, "rd": 0.0, "jaw": 0.0, "nk": 0.0, "hd": 0.0, "ear": 0.0, "rage": 0.0, "tw": 0.0, "tl": 0.0, "claw": 0.0, "x": 124.0, "Hx": 124.0, "hx": 124.0, "Fx": 124.0, "fx": 124.0,
	}],
	[20, "l", {}],
]
# The foreleg goes up high and comes round straight in a wide arc.
const _SWIPE_IN: Array = [
	[1, "l", {}], [16, "io", {"x": -5.0, "rd": -5.0, "cd": 2.0, "pitch": -0.12, "Fx": 4.0, "Fy": 14.0, "Fr": 1.3, "nk": -0.05, "ear": -0.8, "rage": 1.0, "jaw": 0.3}],
	[10, "io", {"x": -6.0, "pitch": -0.27, "piv": -0.6, "Fx": 52.0, "Fy": 82.0, "Fr": -0.9, "reach": 0.6, "claw": 1.0, "jaw": 0.6, "nk": 0.5, "hd": 0.3}],
	[7, "l", {"Fy": 85.0, "x": -7.0}],
	[5, "i", {"x": 8.0, "pitch": -0.26, "cd": 0.0, "Fx": 74.0, "Fy": 60.0, "Fr": -1.0, "reach": 1.0, "jaw": 1.0, "nk": 0.3, "hd": 0.16}, &"claw"],
	[5, "l", {"x": 15.0, "pitch": -0.08, "cd": -3.0, "Fx": 72.0, "Fy": 28.0, "Fr": -0.5, "nk": 0.14, "hd": 0.08}],
	[5, "o", {"Fx": 46.0, "Fy": 0.0, "Fr": 0.0, "reach": 0.0, "cd": -8.0, "x": 14.0, "pitch": 0.0, "hd": 0.06, "nk": -0.06}],
	[16, "l", {"x": 13.0}], [12, "io", {"Fx": 24.0, "Fy": 9.0, "Fr": 0.5, "x": 6.0, "cd": -3.0, "jaw": 0.3, "claw": 0.3}],
]
const _ROAR_IN: Array = [
	[1, "l", {}], [20, "io", {"nk": -0.32, "hd": 0.2, "cd": -3.0, "x": -3.0, "ear": -0.4, "rage": 1.0}], [5, "l", {}],
	[9, "o", {"nk": 0.06, "hd": -0.22, "cd": -1.0, "x": 3.0, "jaw": 1.0, "ear": -1.0, "eye": 0.7, "tl": 0.5}, &"roar"],
]
const _HOWL: Array = [
	[1, "l", {}], [22, "io", {"nk": -0.2, "hd": 0.2, "ear": -0.4}], [26, "io", {"nk": 0.42, "hd": -1.02, "jaw": 0.42, "ear": -0.8, "eye": 0.1, "cd": 1.0, "tl": 0.1}, &"howl"],
	[60, "l", {"nk": 0.46, "hd": -1.08}], [12, "io", {"jaw": 0.15}], [30, "io", _REST], [16, "l", {}],
]
const _FOXFIRE_IN: Array = [
	[1, "l", {"fan": 0.55}], [26, "io", {"nk": -0.24, "hd": 0.14, "cd": -3.0, "fan": 0.25, "tl": 0.0, "rage": 1.0, "ear": -0.5}], [6, "l", {}],
	[16, "o", {"nk": 0.22, "hd": -0.3, "cd": 1.0, "fan": 1.55, "tl": 0.55, "jaw": 0.7, "ear": 0.4}, &"magic"],
]
const _MEOW: Array = [
	[1, "l", {}], [18, "io", {"nk": -0.1, "hd": 0.1}], [12, "o", {"nk": 0.12, "hd": -0.3, "jaw": 0.8, "ear": -0.3, "eye": 0.3}, &"voice"], [16, "l", {}],
	[10, "io", {"jaw": 0.0, "hd": -0.1, "eye": 1.0}], [30, "io", _REST], [26, "l", {}],
]
const _BARK: Array = [
	[4, "o", {"jaw": 1.0, "hd": -0.2, "nk": 0.12, "x": 2.0, "cd": 2.0, "ear": -0.3}, &"bark"], [5, "io", {"jaw": 0.1, "hd": 0.0, "nk": -0.04, "x": 0.0, "cd": 0.0, "ear": 0.5}], [7, "l", {}],
]

## The clip as the kind plays it. `kind_id` picks an own version.
static func make_keys(id: StringName, kind_id: StringName, kind: BeastKind) -> CreatureKeys:
	var depth := _get_kneel_depth(kind)
	var entries := []
	for entry: Array in _get_entries(id, kind_id, kind):
		var fields: Dictionary = entry[2].duplicate()
		for part: String in _SHARES:
			if fields.has(part):
				fields[_SHARES[part]] = -depth * fields[part]
				fields.erase(part)
		entries.append([entry[0], entry[1], fields] + entry.slice(3))
	return CreatureKeys.new(entries, BeastPose.new(), LOOP_FRAMES.get(id, 0.0))


static func _get_entries(id: StringName, kind_id: StringName, kind: BeastKind) -> Array:
	assert(can_play(id, kind), "BeastClips: a %s has no clip %s" % [kind_id, id])
	match id:
		CreatureMoves.STAND:
			return _STAND
		CreatureMoves.GRAZE:
			return _get_graze(kind)
		CreatureMoves.CALL:
			return _get_call(kind_id, kind)
		CreatureMoves.REAR:
			return _REAR
		CreatureMoves.CHARGE:
			return _CHARGE
		CreatureMoves.LIE:
			return _get_lie(kind)
		CreatureMoves.SIT:
			return _SIT
		CreatureMoves.HIT:
			return _HIT
		CreatureMoves.FALL:
			return _get_fall(kind)
		CreatureMoves.POUNCE:
			return _POUNCE
	return _SWIPE_IN + [[14, "io", _REST], [18, "l", {}]]


static func can_play(id: StringName, kind: BeastKind) -> bool:
	if _BY_HEAD.has(id):
		return _BY_HEAD[id].has(kind.head_id)
	if id == CreatureMoves.GRAZE and kind.head_id == &"rabbit":
		return true
	return _ALL.has(id) or (_HOOFED if kind.is_hoofed else _CLAWED).has(id)


# How far the body sinks until the belly touches the ground, in units.
static func _get_kneel_depth(kind: BeastKind) -> float:
	const PLACES: PackedFloat32Array = [0.3, 0.45, 0.6, 0.75, 0.9]
	var standing := BeastFrame.new(kind, BeastPose.new())
	var lowest := -INF
	for t: float in PLACES:
		lowest = maxf(lowest, standing.get_low(t).y)
	return -lowest / kind.unit - 0.2


static func _get_lie(kind: BeastKind) -> Array:
	if not kind.is_hoofed:
		return _LIE_CLAWED
	return [[1, "l", {"zx": 1.0 if kind.has_long_neck() else 0.0}]] + _LIE_HOOFED.slice(1)


# How far neck and head go down differs with how long the neck is.
static func _get_fall(kind: BeastKind) -> Array:
	var down := {"nk": -0.3, "hd": -0.15}
	if kind.has_long_neck():
		down = {"nk": -0.6, "hd": -0.25}
	elif not kind.is_hoofed:
		down = {"nk": -0.35, "hd": 0.25}
	var last: Array = _FALL[-1].duplicate(true)
	last[2].merge(down)
	return _FALL.slice(0, -1) + [last]


static func _get_call(kind_id: StringName, kind: BeastKind) -> Array:
	if kind.is_hoofed:
		return _NEIGH_IN + _shiver(5, 0.22, -0.5) + _NEIGH_OUT
	if kind_id == &"nine_tails":
		return _FOXFIRE_IN + _shiver(5, 0.22, -0.3) + [[40, "io", {"jaw": 0.0, "fan": 1.4, "hd": -0.05, "rage": 0.0}], [40, "io", _REST], [10, "l", {}]]
	if kind_id == &"wolf":
		return _HOWL
	if kind.head_id == &"dog":
		var ready: Array = [[1, "l", {}], [14, "io", {"nk": -0.1, "hd": 0.06, "ear": 0.6, "tl": 0.6, "x": -2.0}]]
		return ready + _BARK + _BARK + [[20, "l", {}]] + _BARK + [[24, "io", _REST], [20, "l", {}]]
	if kind.head_id in [&"tiger", &"bear"]:
		return _ROAR_IN + _shiver(8, 0.06, -0.22) + [[24, "io", {"jaw": 0.25, "nk": -0.12, "hd": 0.04, "eye": 1.0, "ear": -0.4}], [26, "io", _REST], [16, "l", {}]]
	return _MEOW


# Head to the ground, one foreleg ahead, the jaw working; hoofed heads that
# are not a pig's look up now and then.
static func _get_graze(kind: BeastKind) -> Array:
	if kind.head_id == &"pig":
		return [[1, "l", {"nk": -0.75, "hd": 0.5, "cd": -3.0, "Fx": 5.0, "fx": -4.0}]] + _chew(8, -0.75, 0.5, 0.12)
	if kind.head_id == &"rabbit":
		return [[1, "l", {"nk": -1.0, "hd": 0.35, "cd": -0.8}]] + _chew(9, -1.0, 0.35, 0.03)
	var is_horse := kind.has_long_neck()
	# A deer reaches down farther on its longer neck.
	var reach := 0.3 if kind.head_id == &"deer" else 0.0
	var down := Vector2(-1.62 - reach, 0.2) if is_horse else Vector2(-1.12, 0.22)
	var up := Vector2(-1.3, 0.05) if is_horse else Vector2(-0.7, 0.1)
	var keys: Array = [[1, "l", {"nk": down.x, "hd": down.y, "cd": -2.0, "Fx": 9.0 if is_horse else 8.0, "fx": -4.0}]]
	keys += _chew(6, down.x, down.y, 0.05 if is_horse else 0.04) + [[46, "io", {"nk": up.x, "hd": up.y}]]
	return keys + _chew(3, up.x, up.y, 0.02) + [[40, "io", {"nk": down.x, "hd": down.y, "jaw": 0.0}]]


static func _chew(times: int, neck: float, head: float, nod: float) -> Array:
	var keys: Array = []
	for _bite: int in times:
		keys += [[9, "io", {"nk": neck, "hd": head + nod, "jaw": 0.42}], [9, "io", {"nk": neck, "hd": head, "jaw": 0.0}]]
	return keys


# The head trembles with the voice.
static func _shiver(times: int, neck: float, head: float) -> Array:
	var keys: Array = []
	for index: int in times:
		var way := 1.0 if index % 2 == 1 else -1.0
		keys.append([4, "io", {"hd": head + 0.03 * way, "nk": neck + 0.012 * way}])
	return keys
