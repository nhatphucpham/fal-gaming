class_name SideStudyClips
extends RefCounted
## What a well-read man does with his hands: reads, writes, fans himself,
## drinks tea, recites. The keys take the thing in the near hand ("prop",
## "use") and the furniture ("table", "set") from SideProps. Loops go on
## until something else happens. Any body can play them. Keys as in SideKeys.

const LOOP_FRAMES: Dictionary[StringName, float] = {
	&"clip.read": 325.0, &"clip.fan": 368.0, &"clip.drink": 328.0, &"clip.recite": 350.0,
}
const WRITE: StringName = &"clip.write"
const CLIPS: Dictionary[StringName, Array] = {
	&"clip.read": [
		[20, "io", {"held": 0.6, "x": 0, "sp": 1, "bd": 3, "hd": 9, "hx": 0, "hy": 50, "fx": -3.4, "fy": 0, "gx": 3.8, "gy": 0, "prop": 1, "use": 0, "eyes": 0, "open": 0, "hF": Vector2(15, 4.2), "hB": Vector2(-7.4, 19.8)}, {"aim": 158}],
		[40, "io", {"bd": 4}],
		[40, "io", {"bd": 3}],
		[20, "io", {"hB": Vector2(13.6, 2.4)}],
		[22, "io", {"hd": 11, "use": 1, "hB": Vector2(10.7, 0.9)}],
		[1, "l", {"use": 0}],
		[22, "io", {"hd": 8, "hB": Vector2(-7.4, 19.8)}],
		[17, "io", {"hd": 14}],
		[17, "io", {"hd": 7}],
		[17, "io", {"hd": 14}],
		[17, "io", {"hd": 7}],
		[22, "io", {"sp": -1, "hd": -3, "eyes": 1}, {"aim": 156}],
		[44, "l", {}],
		[26, "io", {"sp": 1, "hd": 9, "eyes": 0}, {"aim": 158}],
		[20, "l", {}],
	],
	&"clip.fan": [
		[20, "io", {"held": 0.6, "x": 0, "sp": 1, "bd": 0, "hd": 0, "hx": 0, "hy": 50, "fx": -3.4, "fy": 0, "gx": 3.8, "gy": 0, "prop": 2, "use": 0, "eyes": 0, "open": 0, "hF": Vector2(12.2, 8.2), "hB": Vector2(-7.4, 19.8)}, {"aim": 120}],
		[18, "l", {}],
		[12, "io", {"hd": 3, "hF": Vector2(11, 11)}, {"aim": 96}],
		[9, "o", {"hd": -4, "use": 1, "hF": Vector2(14.7, 8.8)}, {"aim": 120}],
		[16, "l", {}],
		[13, "io", {}, {"aim": 104}],
		[13, "io", {}, {"aim": 134}],
		[13, "io", {}, {"aim": 104}],
		[13, "io", {}, {"aim": 134}],
		[13, "io", {}, {"aim": 104}],
		[13, "io", {}, {"aim": 134}],
		[13, "io", {}, {"aim": 104}],
		[13, "io", {}, {"aim": 134}],
		[10, "io", {"hd": -7}, {"aim": 104}],
		[13, "io", {}, {"aim": 134}],
		[13, "io", {}, {"aim": 104}],
		[13, "io", {}, {"aim": 134}],
		[13, "io", {}, {"aim": 104}],
		[13, "io", {}, {"aim": 134}],
		[14, "io", {"hd": -3}, {"aim": 120}],
		[10, "o", {"use": 0, "hF": Vector2(12.2, 5.4)}, {"aim": 112}],
		[16, "io", {"hB": Vector2(13.8, 11)}, {"aim": 104}],
		[13, "io", {"hF": Vector2(12.1, 4.5)}, {"aim": 116}],
		[9, "j", {"hF": Vector2(12.2, 7.3)}, {"aim": 84}],
		[13, "io", {"hF": Vector2(12.1, 4.5)}, {"aim": 116}],
		[9, "j", {"hF": Vector2(12.2, 7.3)}, {"aim": 84}],
		[13, "io", {"hF": Vector2(12.1, 4.5)}, {"aim": 116}],
		[9, "j", {"hF": Vector2(12.2, 7.3)}, {"aim": 84}],
		[28, "io", {"hd": 0, "hF": Vector2(12.2, 8.2), "hB": Vector2(-7.4, 19.8)}, {"aim": 120}],
	],
	&"clip.drink": [
		[26, "io", {"table": 2, "set": 1, "held": 0.6, "x": 0, "sp": 2, "bd": 0, "hd": 0, "hx": -1.9, "hy": 29.8, "fx": 19.2, "fy": 0, "gx": 23.6, "gy": 0, "prop": 4, "use": 0, "eyes": 0, "open": 0, "hF": Vector2(21.2, 10.8), "hB": Vector2(20.4, 17.3)}, {"fx": [["steam", 2, -6]]}],
		[40, "io", {"bd": 1.6, "hd": 2}, {"fx": [["steam", 2, -6]]}],
		[30, "io", {"bd": 3, "hd": 3, "hF": Vector2(14, -4.3), "hB": Vector2(13.5, -2.4)}, {"fx": [["steam", 2, -6]]}],
		[12, "io", {}],
		[40, "l", {"bd": 4}, {"fx": [["steam", 2, -6]]}],
		[10, "io", {"bd": 2}],
		[22, "io", {"bd": 0, "hd": -7, "use": 0.6, "eyes": 1, "hF": Vector2(9.2, -8.4), "hB": Vector2(9, -6.5)}],
		[34, "io", {"hd": -11, "use": 1}],
		[24, "io", {"hd": 0, "use": 0, "hF": Vector2(13.7, -4.9), "hB": Vector2(13.3, -3)}, {"fx": [["steam", 2, -6]]}],
		[16, "io", {"sp": 0, "bd": 4, "hd": 3}, {"fx": [["steam", 2, -6]]}],
		[40, "io", {"eyes": 0}, {"fx": [["steam", 2, -6]]}],
		[30, "io", {"sp": 2, "bd": 0, "hd": 0, "hF": Vector2(21.2, 10.8), "hB": Vector2(20.4, 17.3)}, {"fx": [["steam", 2, -6]]}],
		[30, "l", {}, {"fx": [["steam", 2, -6]]}],
	],
	&"clip.recite": [
		[20, "io", {"x": 0, "sp": 1, "bd": 0, "hd": -6, "hx": 0, "hy": 50, "fx": -3.4, "fy": 0, "gx": 3.8, "gy": 0, "prop": 0, "use": 0, "eyes": 0, "open": 1, "hF": Vector2(-7.8, 19.4), "hB": Vector2(1.9, 30.3)}],
		[24, "l", {}],
		[34, "io", {"sp": -2, "hd": -11, "hB": Vector2(21.3, 4.6)}],
		[50, "io", {"sp": -3, "hd": -13, "hB": Vector2(24.2, -1.9)}],
		[26, "io", {"hd": -7, "hB": Vector2(20.3, 6.5)}],
		[30, "l", {}],
		[34, "io", {"sp": 1, "hd": -4, "hB": Vector2(16.5, -6.4)}],
		[50, "io", {"hd": 4, "hB": Vector2(22.3, 5.6)}],
		[26, "io", {"hd": 7, "eyes": 1, "hB": Vector2(9.3, 23.2)}],
		[40, "l", {"bd": 1}],
		[36, "io", {"bd": 0, "hd": -6, "eyes": 0, "hB": Vector2(1.9, 30.3)}],
	],
	## Dips the brush; SideWriting puts the strokes in here.
	&"clip.write": [
		[20, "io", {"table": 1, "set": 1, "word": 0, "held": 1, "x": 0, "sp": 1, "bd": 0, "hd": 6, "hx": 0, "hy": 50, "fx": -3.4, "fy": 0, "gx": 3.8, "gy": 0, "prop": 3, "use": 0, "eyes": 0, "open": 0, "hF": Vector2(15.7, 10.1), "hB": Vector2(-7.4, 19.8)}, {"aim": 34}],
		[14, "l", {}],
		[26, "io", {"sp": 14, "bd": 8, "hd": 8, "hF": {"at": Vector2(41.3, -51.9)}, "hB": Vector2(14.8, 13.9)}, {"aim": 8}],
		[10, "io", {"hF": {"at": Vector2(41.3, -50.6)}}, {"aim": 8}],
		[10, "io", {"hF": {"at": Vector2(41.3, -52.9)}}, {"aim": 8}],
	],
}
## Done: he looks it over and holds the sheet up for us.
const _SHOW: Array = [
	[26, "io", {"hx": 0, "sp": 3, "bd": 0, "hd": 6, "hF": Vector2(15.6, 10.1), "hB": Vector2(-7.4, 19.8)}, {"aim": 34}],
	[36, "io", {"hd": 12}],
	[14, "io", {"hd": 2}],
	[26, "l", {}],
	[22, "io", {"sp": 12, "bd": 4, "hd": 8, "hF": {"at": Vector2(23.1, -45.2)}, "hB": {"at": Vector2(25, -46.2)}}, {"aim": 34}],
	[26, "io", {"sp": 0, "bd": 0, "hd": 0, "fx": 0, "gx": 0, "prop": 5, "aim": 90, "turns": 1, "hF": Vector2(12.7, 4.5), "hB": Vector2(12.7, 4.5)}],
	[22, "io", {"hd": -2}],
	[70, "io", {"hd": 1}],
	[30, "l", {}],
	[17, "io", {"aim": 0, "turns": 1, "prop": 0, "set": 0, "hF": Vector2(-7.8, 19.4), "hB": Vector2(7.7, 27.3), "fx": -3.4, "gx": 3.8, "hd": 0}],
	[1, "l", {"turns": 0, "table": 0}],
]


static func get_keys(clip_id: StringName) -> Array:
	return CLIPS[clip_id] + SideWriting.make_keys() + _SHOW if clip_id == WRITE else CLIPS[clip_id]
