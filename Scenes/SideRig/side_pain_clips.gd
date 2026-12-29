class_name SidePainClips
extends RefCounted
## Being struck, shocked and heartbroken, as SideKeys lists for any body.
## Blows come from ahead unless the name says otherwise. "feel" is the face
## (SideFeeling): 1 pain, 2 ache, 3 shock, 4 numb, 5 grief, 6 wail. The ones
## in LOOP_FRAMES go on until something else happens.

const LOOP_FRAMES: Dictionary[StringName, float] = {
	&"clip.wounded": 104.0, &"clip.collapse": 120.0, &"clip.grieve": 144.0, &"clip.clutch_head": 112.0, &"clip.wail": 132.0,
}
## A hand goes to the hurt: the far one, when the near one holds a weapon.
const _TO_THE_HURT: Array[StringName] = [&"clip.hit_face", &"clip.gasp", &"clip.wounded", &"clip.thirsty", &"clip.faint"]
## The far hand shows only this far before the face, from the top of the neck.
const _FAR_ON_FACE: float = 11.2
## Turned over by more than this, the figure lies on its back.
const _LYING: float = -60.0
## Who is on the heels already goes on from this key.
const _FROM_HEELS: Dictionary[StringName, int] = {&"clip.collapse": 6, &"clip.wail": 3}
const _SIDE := Vector2(2.4, 31)
## Kneeling on both knees, sitting on the heels.
const _ON_HEELS: Dictionary = {"hx": -8, "hy": 13.6, "fx": -10.5, "fy": 0.4, "gx": -6.5, "gy": 0.4, "fa": 168, "ga": 168}
## How the knees give way, from standing.
const _KNEES_GIVE: Array = [
	[13, "j", {"hx": 2, "hy": 29, "fx": -19.4, "fy": 1.9, "gx": -16.5, "gy": 1.9, "fa": 70, "ga": 70}],
	[6, "o", {"hx": 1, "hy": 25.9, "fx": -21.3, "fy": 0.8, "gx": -18.4, "gy": 0.8, "fa": 160, "ga": 160}, {"fx": [["dust", -4, 0, 0, 0.7]]}],
]
const CLIPS: Dictionary[StringName, Array] = {
	&"clip.hit_face": [
		[3, "o", {"hx": -3, "hy": 48.6, "sp": -7, "bd": -7, "hd": -22, "tw": 0.5, "feel": 1, "hF": Vector2(12, 22), "hB": Vector2(14, 17), "fx": -7, "gx": 7}],
		[6, "q", {"hx": -7, "sp": -13, "bd": -10, "hd": -30, "hF": Vector2(17, 17), "hB": Vector2(20, 10), "fx": -14, "fy": 4}],
		[7, "j", {"hx": -11, "hy": 46.8, "sp": -4, "hd": -14, "fx": -21, "fy": 0}],
		[15, "io", {"hx": -10, "hy": 47.2, "sp": 9, "bd": 8, "hd": 14, "tw": 0, "hF": {"head": Vector2(6.5, -1.5)}, "hB": Vector2(10, 24)}],
		[16, "io", {"feel": 2, "bd": 10, "hd": 17}], [18, "io", {"bd": 8, "hd": 13}],
		[16, "io", {"hd": -2, "bd": 3, "sp": 5}], [20, "l", {}],
		[9, "io", {"hx": -5, "fx": -13, "fy": 3}], [9, "io", {"hx": 0, "hy": 49.6, "fx": -6, "fy": 0, "hF": _SIDE, "hB": _SIDE, "hd": 0, "bd": 1}],
	],
	&"clip.hit_belly": [
		[4, "o", {"hx": -9, "hy": 47, "sp": 24, "bd": 20, "hd": -16, "feel": 1, "hF": Vector2(20, 14), "hB": Vector2(22, 10), "fx": -7, "gx": 7}],
		[9, "q", {"hx": -13, "hy": 45, "sp": 32, "bd": 24, "hd": 4, "fx": -17, "fy": 3, "hF": Vector2(12, 20)}],
		[6, "j", {"fy": 0, "fx": -20, "hy": 43, "hF": {"hip": Vector2(8, -8)}, "hB": {"hip": Vector2(9, -5)}}],
		[14, "io", {"hy": 42, "sp": 36, "hd": 14, "shake": 0.7}], [34, "l", {"bd": 26}],
		[14, "io", {"feel": 2, "shake": 0.3, "hd": -4, "hy": 43.4, "bd": 20}], [14, "io", {"hd": 10, "hy": 42.4, "bd": 25}], [14, "io", {"hd": 0, "hy": 44, "bd": 19}],
		[22, "io", {"shake": 0, "hx": -8, "hy": 47, "sp": 18, "bd": 11, "hd": -2, "fx": -14}],
		[22, "io", {"hx": 0, "hy": 49.6, "sp": 5, "bd": 2, "hd": 0, "fx": -6, "hF": _SIDE, "hB": _SIDE}],
	],
	&"clip.hit_back": [
		[4, "o", {"hx": 6, "hy": 48.4, "sp": 4, "bd": -25, "hd": -22, "feel": 1, "hF": Vector2(-20, 18), "hB": Vector2(-14, 23), "fx": -7, "gx": 7}],
		[8, "q", {"hx": 12, "sp": 12, "bd": -14, "hd": -22, "gx": 7, "fx": 8, "fy": 6, "hF": Vector2(10, 16), "hB": Vector2(20, 8)}],
		[7, "j", {"hx": 17, "hy": 45, "sp": 26, "bd": 4, "hd": -14, "fx": 27, "fy": 0, "hF": Vector2(20, 12), "hB": Vector2(18, 16)}],
		[12, "io", {"hx": 15, "hy": 43, "sp": 32, "bd": 10, "hd": 2, "hF": {"knee": Vector2(1, -5)}, "hB": {"hip": Vector2(-7, -10)}}],
		[14, "io", {"feel": 2, "bd": 13, "hd": 8}], [14, "io", {"bd": 9, "hd": 0}], [14, "io", {"bd": 13, "hd": 7}],
		[20, "io", {"hx": 12, "hy": 47, "sp": 14, "bd": 4, "hd": -4, "hF": Vector2(6, 29)}],
		[10, "io", {"hx": 6, "fx": 10, "fy": 3}], [12, "io", {"hx": 0, "hy": 49.6, "sp": 4, "bd": 1, "hd": 0, "fx": -6, "fy": 0, "hF": _SIDE, "hB": _SIDE}],
	],
	# The stage carries it backwards meanwhile, see StageActions.Move.THROWN.
	&"clip.knocked_back": [
		[3, "o", {"hx": -6, "hy": 46, "sp": 20, "bd": 16, "hd": -10, "feel": 1, "hF": Vector2(22, 10), "hB": Vector2(24, 6), "fx": -4, "gx": 7}],
		[11, "q", {"y": 22, "rot": -24, "sp": 24, "bd": 16, "hd": -4, "hF": Vector2(26, 4), "hB": Vector2(27, 0), "fx": 12, "fy": 6, "fa": 16, "gx": 19, "gy": 9, "ga": 10}],
		[12, "j", {"x": -10, "y": -41, "rot": -84, "hx": 0, "hy": 44, "sc": 57, "sp": 6, "bd": 6, "hd": 14, "hF": Vector2(12, 4), "hB": Vector2(16, -6), "fx": 4, "fy": 8, "fa": 30, "gx": 14, "gy": 12, "ga": 24}, {"fx": [["dust", -26, 0, -1, 1.3], ["dust", 6, 0, -1, 1.0]]}],
		[5, "q", {"y": -36, "rot": -90, "bd": -3, "hd": -8, "hF": Vector2(4, 22), "hB": Vector2(12, -24), "fx": 2, "fy": 10}],
		[6, "j", {"x": -14, "y": -43, "rot": -88, "sp": 3, "bd": -2, "hd": -4, "hF": Vector2(-7, 27), "hB": Vector2(2, -29), "fx": -3, "fy": 1, "fa": 38, "gx": 9, "gy": 5, "ga": 30}],
		[10, "io", {"hd": -10, "gx": 7, "gy": 2}], [16, "io", {"feel": 2, "hd": 4, "bd": 3}], [16, "io", {"hd": -8, "bd": -2, "eyes": 1}],
	],
	&"clip.wounded": [
		[4, "o", {"hx": -6, "hy": 47, "sp": 14, "bd": 14, "hd": -8, "feel": 1, "hF": Vector2(18, 14), "hB": Vector2(20, 10), "fx": -9, "gx": 8}],
		[9, "io", {"hF": {"hip": Vector2(6, -11)}, "hd": 10}],
		[16, "io", {"hx": -4, "hy": 45, "sp": 18, "bd": 14, "shake": 0.5}],
		[16, "j", {"hy": 28, "hx": -1, "fx": -20, "fy": 2, "fa": 50, "gx": 15, "sp": 18, "bd": 14, "hd": 8, "hB": Vector2(14, 26)}],
		[6, "o", {"hy": 26.4, "fx": -24, "fa": 62, "sp": 24, "bd": 18, "hd": 14, "hB": {"knee": Vector2(1, -5)}, "shake": 0}, {"fx": [["dust", -20, 0, 0, 0.6]]}],
		[20, "io", {"feel": 2, "sp": 20, "bd": 12, "hd": 2}],
		[24, "io", {"sp": 23, "bd": 17, "hd": 10}], [26, "io", {"sp": 20, "bd": 11, "hd": -2}], [28, "io", {"sp": 23, "bd": 17, "hd": 12, "eyes": 1}], [26, "io", {"sp": 20, "bd": 12, "hd": 2, "eyes": 0}],
	],
	&"clip.shock": [
		[5, "o", {"hx": -4, "hy": 50.3, "sp": -7, "bd": -6, "hd": -7, "feel": 3, "hF": Vector2(15, 9), "hB": Vector2(18, 6), "open": 1, "fx": -6, "gx": 7}],
		[34, "l", {"shake": 0.35}],
		[9, "io", {"hx": -8, "fx": -12, "fy": 3, "shake": 0}], [7, "j", {"hx": -11, "hy": 48.8, "fx": -18, "fy": 0}],
		[8, "io", {"hx": -14, "gx": -1, "gy": 3}], [7, "j", {"hx": -14, "gx": -6, "gy": 0, "shake": 0.5}],
		[24, "io", {"sp": 0, "bd": 4, "hd": 2, "feel": 4, "hF": Vector2(5, 29), "hB": Vector2(6, 28)}],
		[44, "l", {}], [10, "io", {"shake": 0, "hx": -7, "fx": -6, "fy": 3}], [10, "io", {"hx": 0, "hy": 49.8, "fx": -6, "fy": 0, "gx": 7, "sp": 3, "bd": 1, "hF": _SIDE, "hB": _SIDE}],
	],
	&"clip.gasp": [
		[5, "o", {"hx": -3, "hy": 50.2, "sp": -5, "bd": -5, "hd": -6, "feel": 3, "hF": Vector2(14, 12), "hB": Vector2(13, 14), "fx": -6, "gx": 7}],
		[10, "io", {"hF": {"head": Vector2(11.2, 0.6)}, "hB": Vector2(8, 11), "openB": 0}],
		[40, "l", {"shake": 0.3, "sp": -3}],
		[24, "io", {"feel": 5, "sp": 6, "bd": 9, "hd": 8, "hy": 49, "shake": 0.6}], [44, "l", {"bd": 11}],
		[24, "io", {"shake": 0, "sp": 3, "bd": 1, "hd": 0, "hy": 49.8, "hF": _SIDE, "hB": _SIDE}],
	],
	&"clip.collapse": [
		[5, "o", {"hx": -2, "hy": 50, "sp": -4, "bd": -4, "hd": -5, "feel": 3, "hF": Vector2(8, 26), "hB": Vector2(9, 25), "fx": -4, "gx": 4}],
		[22, "l", {}], [18, "io", {"hx": -3, "sp": -2, "hd": -9, "feel": 4, "hF": Vector2(1, 31), "hB": Vector2(2, 31)}], [14, "io", {"hx": 2, "sp": 5, "hd": 2}],
		_KNEES_GIVE[0], [6, "o", {"hx": 1, "hy": 25.9, "sp": 16, "bd": 8, "hd": 10, "fx": -21.3, "fy": 0.8, "gx": -18.4, "gy": 0.8, "fa": 160, "ga": 160}, {"fx": [["dust", -4, 0, 0, 0.7]]}],
		[18, "io", _ON_HEELS], [20, "io", {"feel": 4, "sp": 9, "bd": 17, "hd": 13, "hF": Vector2(5, 29), "hB": Vector2(7, 28)}],
		[60, "io", {"bd": 20, "hd": 16}], [60, "io", {"bd": 17, "hd": 13}],
	],
	&"clip.grieve": [
		[20, "io", {"hy": 48.6, "sp": 8, "bd": 12, "hd": 14, "feel": 5, "hF": Vector2(5.5, 11), "openB": 1, "hB": Vector2(5, 30), "fx": -5, "gx": 6, "open": 0}],
		[7, "o", {"bd": 17, "hd": 18, "hy": 47.8}], [11, "io", {"bd": 13, "hd": 14, "hy": 48.6}], [7, "o", {"bd": 17, "hd": 18, "hy": 47.8}], [11, "io", {"bd": 13, "hd": 14, "hy": 48.6}],
		[7, "o", {"bd": 18, "hd": 19, "hy": 47.6}], [13, "io", {"bd": 14, "hd": 15, "hy": 48.4}],
		[28, "io", {"sp": 2, "bd": 4, "hd": -16, "eyes": 1, "hy": 49.2}], [26, "l", {"hd": -18, "shake": 0.5}],
		[34, "io", {"sp": 8, "bd": 13, "hd": 14, "eyes": 0, "hy": 48.6, "shake": 0}],
	],
	&"clip.clutch_head": [
		[14, "io", {"hy": 47.8, "sp": 10, "bd": 10, "hd": 12, "feel": 1, "fx": -8, "gx": 8, "open": 0, "openB": 0, "hF": {"head": Vector2(-1, -15.5)}, "hB": {"head": Vector2(8, -17)}}],
		[14, "io", {"hy": 45, "sp": 18, "bd": 18, "hd": 20, "shake": 1}],
		[26, "l", {"hx": -1.5}], [12, "io", {"hx": 1.5, "tw": 0.4, "hd": 12}], [12, "io", {"hx": -2, "tw": -0.4, "hd": 22}], [12, "io", {"hx": 1.5, "tw": 0.4, "hd": 12}],
		[16, "io", {"feel": 6, "hy": 46.6, "sp": 8, "bd": 2, "hd": -10, "tw": 0}], [16, "l", {"hd": -12}], [18, "io", {"feel": 1, "hx": 0, "hy": 45, "sp": 18, "bd": 18, "hd": 20}],
	],
	&"clip.wail": [
		[12, "io", {"hy": 49, "sp": 6, "bd": 6, "hd": 10, "feel": 5, "hF": Vector2(4, 30), "hB": Vector2(5, 30), "fx": -4, "gx": 4}],
		_KNEES_GIVE[0], _KNEES_GIVE[1], [14, "io", _ON_HEELS],
		[16, "io", {"sp": -6, "bd": -13, "hd": -26, "feel": 6, "hF": Vector2(10, 25), "hB": Vector2(13, 23)}], [48, "l", {"shake": 0.9, "hd": -29}],
		[16, "io", {"shake": 0, "hy": 14.2, "sp": 48, "bd": 18, "hd": 14, "hF": {"at": Vector2(26, -2)}, "hB": {"at": Vector2(30, -2)}, "open": 0, "openB": 0}],
		[9, "q", {"hF": {"at": Vector2(24, -17)}, "sp": 38, "hd": 4}], [5, "j", {"hF": {"at": Vector2(26, -2)}, "sp": 50, "hd": 16}, {"fx": [["dust", 26, 0, 0, 0.5]]}], [8, "l", {}],
		[9, "q", {"hF": {"at": Vector2(24, -17)}, "sp": 38, "hd": 4}], [5, "j", {"hF": {"at": Vector2(26, -2)}, "sp": 50, "hd": 16}, {"fx": [["dust", 26, 0, 0, 0.5]]}], [12, "l", {}],
		[22, "io", {"sp": 58, "bd": 20, "hd": 20, "shake": 0.6}], [32, "l", {}], [30, "io", {"sp": 50, "bd": 18, "hd": 16}],
	],
}


## The keys without going down on the knees, for who is there since
## `previous_id`.
static func start_low(clip_id: StringName, previous_id: StringName, keys: Array) -> Array:
	return keys.slice(_FROM_HEELS[clip_id]) if _FROM_HEELS.has(clip_id) and _FROM_HEELS.has(previous_id) else keys


## Weapons call it on the keys they adapt, before the near hand takes the
## weapon: the far hand does what the near one would have done.
static func change_hands(clip_id: StringName, keys: Array) -> void:
	if not _TO_THE_HURT.has(clip_id):
		return
	for key: Array in keys:
		var fields: Dictionary = key[2]
		fields.erase("hB")
		if not fields.has("hF"):
			continue
		var place: Variant = fields["hF"]
		if place is Dictionary and place.has("head"):
			place = {"head": Vector2(_FAR_ON_FACE, place["head"].y)}
		fields["hB"] = place


## What is held lies on the ground beside who was knocked down: `held` is
## merged into every key from the fall on.
static func lay_down(clip_id: StringName, keys: Array, held: Dictionary) -> void:
	if clip_id != &"clip.knocked_back":
		return
	for key: Array in keys:
		var fields: Dictionary = key[2]
		if fields.get("rot", 0.0) < _LYING:
			fields.merge(held, true)
