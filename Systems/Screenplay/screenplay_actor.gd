class_name ScreenplayActor
extends RefCounted
## One character of a screenplay: how it looks and how it sounds, read from
## its "Nhân vật" line. Colours left out (alpha 0) keep the race's own.

const NO_COLOR := Color(0, 0, 0, 0)
const DEFAULT_VOICES: Dictionary[StringName, String] = {&"gender.female": "Mai Anh", &"gender.male": "Hải Đăng"}

var name: String = ""
## The line of the script it comes from, from 1.
var line_number: int = 0
var gender: StringName = &"gender.male"
var race_id: StringName = &"race.human"
var class_id: StringName = &"class.sword"
## The script names a weapon, or bare hands.
var is_armed_by_script: bool = false
var hair_id: StringName = &""
## Empty: the class's own headgear; `hat.none` shows the hair.
var hat_id: StringName = &""
## A face of its own, `visage.strategist`; empty: that of its type.
var visage_id: StringName = &""
var hair_color := NO_COLOR
var skin_color := NO_COLOR
var coat_color := NO_COLOR
var eye_color := NO_COLOR
var is_big: bool = false
var is_small: bool = false
var has_beard: bool = false
## Also has a beard. Only the side rig's stout man shows how long it is.
var has_long_beard: bool = false
var has_beads: bool = false
## What it wears besides, by its place (`face`, `pin`, `ear`, `neck`,
## `back`), and the colours the script gives these.
var accessories: Dictionary[StringName, StringName] = {}
var accessory_colors: Dictionary[StringName, Color] = {}
## What blows have left on its face before the film begins.
var marks: Array[StringName] = []
## An animal instead of a person: an id of ScreenplayBeasts.OWN.
var beast_id: StringName = &""
## The horse it rides.
var mount_id: StringName = &""
## Which type of person, where a script says so; `body.fighter`: strong
## and broad, `body.scholar`: slender, `body.swordsman`: the same, trained,
## `body.stout`: with a big belly, `body.poor`: thin and
## bent, `body.elder`: old, `body.child`: never armed, never fights.
var body_id: StringName = &""
## Empty: the class's own dress; else `build.robe`, `build.armor`,
## `build.modern`, `build.bare`, `build.wrap`, `build.tunic`,
## `build.apron`, `build.silk`, `build.monk`, `build.rags` or
## `build.homespun`.
var dress_id: StringName = &""
var voice: String = ""
var voice_tones: Array[StringName] = []


func is_beast() -> bool:
	return beast_id != &""


func is_mounted() -> bool:
	return mount_id != &""


func copy() -> ScreenplayActor:
	var other := ScreenplayActor.new()
	for property: Dictionary in get_property_list():
		if property["usage"] & PROPERTY_USAGE_SCRIPT_VARIABLE:
			var value: Variant = get(property["name"])
			other.set(property["name"], value.duplicate() if value is Array else value)
	return other


## The TTS voice, picked by gender when the script names none.
func get_voice() -> String:
	return voice if voice != "" else DEFAULT_VOICES[gender]


func wear(accessory_id: StringName, color: Color = NO_COLOR) -> void:
	var slot := StringName(String(accessory_id).get_slice(".", 0))
	accessories[slot] = accessory_id
	accessory_colors.erase(slot)
	if color.a > 0.0:
		accessory_colors[slot] = color


## Every look field as text: the same text looks the same.
func get_look_key() -> String:
	return "|".join([gender, race_id, class_id, hair_id, hat_id, hair_color.to_html(), skin_color.to_html(),
		coat_color.to_html(), eye_color.to_html(), str(has_beard), str(has_beads), body_id, dress_id, str(has_long_beard), beast_id, mount_id, visage_id, str(accessories), str(accessory_colors), str(marks)])
