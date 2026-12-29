class_name SideFrailClips
extends RefCounted
## A body that gives out, as SideKeys lists for any body: hunger, thirst,
## fainting and dying. Hunger and thirst go on until something else happens;
## who has fainted lies there breathing, who has died does not move again.

const LOOP_FRAMES: Dictionary[StringName, float] = {&"clip.hungry": 300.0, &"clip.thirsty": 340.0, &"clip.faint": 168.0, &"clip.faint_lying": 168.0}
## A shaft that has slipped out of the hand, on the ground beside its owner.
const DROPPED: Dictionary = {"loose": 1, "plant": 0, "two": 0, "kx": 34, "ky": 1.5, "sa": 90}
## Lower than this whoever goes down lets go of it.
const _LOW_HIP: float = 28.0
## Who is down already goes on from this key: on the back, or lower than
## standing.
const _FROM_BACK: Dictionary[StringName, int] = {&"clip.die": 9}
const _FROM_LOW: Dictionary[StringName, int] = {&"clip.die": 7, &"clip.faint": 7}
const _ON_BACK_CLIPS: Array[StringName] = [&"clip.lie", &"clip.lying"]
const _LOW_CLIPS: Array[StringName] = [
	&"clip.kneel", &"clip.kneel_both", &"clip.wounded", &"clip.collapse", &"clip.wail", &"clip.huddle", &"clip.plead", &"clip.sit", &"clip.seated", &"clip.sit_table", &"clip.at_table",
]

const _FALLEN_BACK: Dictionary = {"hx": -7, "hy": 5.4, "sp": -90, "bd": -3, "hd": -50, "fx": 36, "fy": 6, "fa": -50, "gx": 37, "gy": 5, "ga": -50, "hF": Vector2(18, 0), "hB": Vector2(20, -8), "sc": -55}
const _ON_BACK: Dictionary = {"x": 0, "y": 0, "hx": -6, "hy": 5.4, "sp": -90, "bd": 0, "hd": -42, "fx": 40, "fy": 3, "fa": -62, "gx": 40, "gy": 3, "ga": -62, "eyes": 0, "sc": -55}
const _BELLY: Dictionary = {"hip": Vector2(8, -11)}

static var clips: Dictionary[StringName, Array] = {
	# Rubs the empty belly, which cramps; looks up and sighs; wipes the mouth.
	&"clip.hungry": [
		[20, "io", {"hx": 0, "hy": 48.9, "fx": -2.9, "fy": 0, "gx": 3.9, "gy": 0, "sp": 8, "bd": 9, "hd": 11, "feel": 0, "eyes": 0, "shake": 0, "open": 0.6, "hF": _BELLY, "hB": {"hip": Vector2(12.5, -7)}}],
		[13, "io", {"hF": {"hip": Vector2(10, -7)}}], [13, "io", {"hF": {"hip": Vector2(8, -4)}, "bd": 11}], [13, "io", {"hF": {"hip": Vector2(6, -8)}}], [13, "io", {"hF": _BELLY, "bd": 9}],
		[13, "io", {"hF": {"hip": Vector2(10, -7)}}], [13, "io", {"hF": {"hip": Vector2(8, -4)}, "bd": 11}], [13, "io", {"hF": _BELLY}],
		[6, "o", {"hx": -4, "hy": 46.2, "sp": 19, "bd": 19, "hd": 10, "feel": 2, "shake": 1, "open": 0}], [40, "l", {"bd": 21}],
		[22, "io", {"hx": 0, "hy": 48.6, "sp": 9, "bd": 9, "hd": 6, "feel": 0, "shake": 0}],
		[24, "io", {"sp": 0, "bd": -2, "hd": -15, "eyes": 1}], [22, "l", {"bd": -4}], [16, "io", {"eyes": 0, "sp": 7, "bd": 7, "hd": 6}],
		[16, "io", {"hF": {"lips": Vector2(1.5, 1)}, "hd": 9}], [12, "io", {"hF": {"lips": Vector2(-2.5, 2)}, "hd": 4}], [10, "io", {"hd": 9}],
		[21, "io", {"hF": _BELLY, "sp": 8, "bd": 9, "hd": 11, "open": 0.6}],
	],
	# Pants, shades the eyes from the sun, wipes the brow, holds the dry
	# throat and swallows, and holds out a hand for water.
	&"clip.thirsty": [
		[20, "io", {"hx": 0, "hy": 48.4, "fx": -4.5, "fy": 0, "gx": 4.5, "gy": 0, "sp": 12, "bd": 10, "hd": 4, "feel": 8, "eyes": 0, "shake": 0, "hF": Vector2(8, 28), "hB": Vector2(10, 27), "open": 1}],
		[11, "io", {"bd": 14, "hy": 47.9}], [11, "io", {"bd": 9, "hy": 48.5}], [11, "io", {"bd": 14, "hy": 47.9}], [11, "io", {"bd": 9, "hy": 48.5}],
		[22, "io", {"hy": 49.3, "sp": -1, "bd": -3, "hd": -15, "hB": {"head": Vector2(12.5, -9.5)}}], [30, "l", {"hd": -17}],
		[18, "io", {"sp": 8, "bd": 7, "hd": 6, "hB": Vector2(8, 28), "hF": {"head": Vector2(9.5, -8)}, "eyes": 1}], [14, "io", {"hF": {"head": Vector2(3, -8.5)}, "hd": 9}],
		[18, "io", {"hF": {"head": Vector2(6.5, 7)}, "eyes": 0, "sp": 5, "bd": 5, "hd": -6}],
		[13, "io", {"hd": 5}], [13, "io", {"hd": -7, "hF": {"head": Vector2(6.5, 9)}}], [13, "io", {"hd": 5}], [13, "io", {"hd": -5, "hF": {"head": Vector2(6.5, 7)}}],
		[24, "io", {"hx": 1.5, "hy": 48, "sp": 15, "bd": 8, "hd": -10, "hB": Vector2(26, 6), "shake": 0.4}], [34, "l", {"hB": Vector2(26.5, 8)}],
		[28, "io", {"hx": 0, "shake": 0, "hd": 4, "sp": 12, "bd": 10, "hF": Vector2(8, 28), "hB": Vector2(10, 27)}], [36, "io", {"bd": 9, "hy": 48.4}],
	],
	# The world turns; one step does not catch it, then all strength is gone.
	&"clip.faint": [
		[18, "io", {"hx": -1.5, "hy": 49.5, "fx": -2.9, "fy": 0, "gx": 3.9, "gy": 0, "sp": -1, "bd": 1, "hd": -5, "feel": 7, "eyes": 0, "shake": 0, "hF": {"head": Vector2(9.5, -11)}, "hB": Vector2(7, 28), "open": 0.7}],
		[20, "io", {"hx": 2.5, "sp": 10, "bd": 4, "hd": 9}], [11, "io", {"hx": 0, "sp": 0, "hd": -4, "fx": -8, "fy": 3}], [9, "j", {"hx": -4, "sp": -7, "bd": -3, "hd": -10, "fx": -13, "fy": 0, "hB": Vector2(16, 20)}],
		[22, "io", {"hx": 2, "hy": 48.6, "sp": 9, "bd": 5, "hd": 11, "hB": Vector2(8, 27)}],
		[16, "io", {"hx": -1, "sp": -3, "bd": 0, "hd": -15, "feel": 9, "hF": Vector2(6, 27), "hB": Vector2(5, 29), "open": 1}],
		[13, "j", {"hx": 2, "hy": 30, "sp": 12, "bd": 9, "hd": 18, "fx": -19.4, "fy": 1.9, "gx": -16.5, "gy": 1.9, "fa": 70, "ga": 70, "hF": Vector2(4, 28), "hB": Vector2(6, 27)}],
		[7, "o", {"hx": 1, "hy": 25.9, "sp": 6, "bd": 12, "hd": 22, "fx": -21.3, "fy": 0.8, "gx": -18.4, "gy": 0.8, "fa": 160, "ga": 160, "feel": 9, "open": 1, "hF": Vector2(4, 29), "hB": Vector2(6, 28)}, {"fx": [["dust", -14, 0, 0, 0.7]]}],
		[10, "io", {"sp": 14, "bd": 13, "hd": 26}],
		[15, "j", {"hx": -7.7, "hy": 6.2, "fx": -53.2, "fy": 1.5, "gx": -51.3, "gy": 1.5, "sp": 83, "bd": -1, "hd": 28, "fa": 112, "ga": 112, "hF": Vector2(27.6, 5), "hB": Vector2(30.4, 4.1)}],
		[5, "q", {"hd": 22, "bd": -4}, {"fx": [["dust", 26, 0, 0, 1.0]]}], [9, "io", {"hd": 34, "bd": -3, "hF": Vector2(27.7, 5.4), "hB": Vector2(30.4, 4.5)}],
		[84, "io", {"bd": -6}], [84, "io", {"bd": -3}],
	],
	&"clip.faint_lying": [
		[24, "io", {"feel": 7, "hF": Vector2(28, 1), "hB": Vector2(31, 1), "open": 1}.merged(_ON_BACK)], [18, "io", {"feel": 9, "hd": -34}],
		[84, "io", {"bd": -2.4}], [84, "io", {"bd": 0}],
	],
	# Struck to the heart: staggers, reaches for something, sinks down and
	# falls on the back. The hand goes up once more, and drops.
	&"clip.die": [
		[5, "o", {"hx": -3, "hy": 48.8, "fx": -4, "fy": 0, "gx": 5, "gy": 0, "sp": -7, "bd": -7, "hd": -14, "feel": 1, "eyes": 0, "shake": 0, "hF": Vector2(9, 13), "hB": Vector2(18, 14), "open": 0, "openB": 1}],
		[10, "io", {"hx": -7, "sp": 2, "bd": 4, "hd": 2, "fx": -14, "fy": 3}], [7, "j", {"hx": -9, "hy": 47, "fx": -20, "fy": 0, "sp": 14, "bd": 15, "hd": 10}],
		[24, "l", {"feel": 2, "shake": 0.6, "bd": 18, "hd": 13, "hB": Vector2(13, 18)}],
		[22, "io", {"shake": 0.4, "sp": 5, "bd": 2, "hd": -15, "feel": 4, "hB": Vector2(27, -5)}], [22, "l", {"hB": Vector2(27, -3)}],
		[14, "io", {"shake": 0, "hx": -8, "hy": 44, "sp": 14, "bd": 8, "hd": 6, "hB": Vector2(18, 16)}],
		[15, "j", {"hx": -14, "hy": 9, "fx": 12, "fy": 0, "fa": 0, "gx": 17, "gy": 0, "ga": 0, "sp": 12, "bd": 10, "hd": 6, "feel": 4, "hF": Vector2(9, 13), "hB": Vector2(10, 26), "open": 0, "openB": 1, "sc": -20}, {"fx": [["dust", -14, 0, 0, 0.8]]}],
		[15, "j", _FALLEN_BACK, {"fx": [["dust", -40, 0, 0, 1.0]]}],
		[16, "io", _ON_BACK.merged({"feel": 4, "hF": Vector2(25, 0), "hB": Vector2(29, 1), "open": 0.5, "openB": 1})],
		[24, "io", {"hB": Vector2(17, -25), "hd": -36, "feel": 4, "shake": 0.35}], [30, "l", {"hB": Vector2(18, -24)}],
		[5, "io", {"feel": 9, "shake": 0}], [13, "j", {"hB": Vector2(30, 1), "hF": Vector2(31, 1), "open": 1}], [5, "q", {"hB": Vector2(29.5, -2)}], [5, "j", {"hB": Vector2(30, 1)}],
		[20, "io", {"hd": -50, "bd": 1}],
	],
}


## The keys without going down first, for who is down since `previous_id`.
static func start_low(clip_id: StringName, previous_id: StringName, keys: Array) -> Array:
	if _ON_BACK_CLIPS.has(previous_id) and _FROM_BACK.has(clip_id):
		return keys.slice(_FROM_BACK[clip_id])
	return keys.slice(_FROM_LOW[clip_id]) if _LOW_CLIPS.has(previous_id) and _FROM_LOW.has(clip_id) else keys


static func drops_shaft(clip_id: StringName) -> bool:
	return clip_id == &"clip.faint_lying" or _FROM_LOW.has(clip_id)


## Whoever goes down drops the shaft in the hand: `held` are the keys of the
## clip with it, `keys` those without, whose near hand is free from there on.
## `angle` lays down a shaft that is measured from its other end.
static func drop_shaft(clip_id: StringName, held: Array, keys: Array, angle: float = DROPPED["sa"]) -> Array:
	var from := _get_drop(clip_id, keys)
	if from < 0:
		return held
	var out := held.duplicate(true)
	(out[from][2] as Dictionary).merge(DROPPED.merged({"sa": angle}, true), true)
	for index: int in range(from, out.size()):
		var fields: Dictionary = out[index][2]
		for field: String in ["hF", "open"]:
			fields.erase(field)
			if keys[index][2].has(field):
				fields[field] = keys[index][2][field]
	return out


## A light is not dropped: the hand that has it comes to lie on the ground.
static func lay_light(clip_id: StringName, held: Array) -> void:
	var from := _get_drop(clip_id, held)
	if from >= 0:
		(held[from][2] as Dictionary).merge({"aF": [88, 90, 1], "oF": 0, "qF": 0, "sa": 88}, true)


# The key by whose end it lies on the ground, or -1.
static func _get_drop(clip_id: StringName, keys: Array) -> int:
	if not drops_shaft(clip_id):
		return -1
	if clip_id == &"clip.faint_lying":
		return 0
	return keys.find_custom(func(key: Array) -> bool: return (key[2] as Dictionary).get("hy", INF) < _LOW_HIP)
