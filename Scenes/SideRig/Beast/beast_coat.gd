class_name BeastCoat
extends RefCounted
## The colours and markings of one animal. A colour left out is see-through
## and what it would paint is not drawn.

const NONE := Color(0, 0, 0, 0)

var kind_id: StringName
## `tiger`, `tabby`, `saddle`, `patch`, `spots` or none: see BeastMarks.
var mark_id: StringName = &""

var base: Color
var shade: Color
var light := NONE
## The legs on the far side.
var far: Color
var far_shade: Color
var belly := NONE
var belly_shade := NONE
## Fine lines in the coat.
var crease := NONE
## Mane, tail and forelock.
var hair := NONE
var hair_shade := NONE
var hair_light := NONE
var muzzle := NONE
var muzzle_shade := NONE
var blaze := NONE
var blush := NONE
var mask := NONE
var crown := NONE
var brow := NONE
## Red lines round the eye of the nine tailed fox.
var paint := NONE
var eye := NONE
var ear := NONE
var ear_inside := NONE
var ear_tip := NONE
var horn := NONE
var horn_shade := NONE
var stripe := NONE
var stripe_far := NONE
var saddle := NONE
var patch := NONE
var spot := NONE
var tail_tip := NONE
## Near lower legs, their shade (also the far ones), the far ones' shade.
var sock := NONE
var sock_shade := NONE
var sock_far_shade := NONE
var hoof := NONE
var hoof_far := NONE
var hoof_rim := Color("8d7466")

## How far down the leg the sock begins.
var sock_from: float = 0.74
var snout_length: float = 0.0
var snout_thin: float = 0.0
var ear_height: float = 24.0
var has_slit_eyes: bool = false
var has_short_horns: bool = false
var has_dark_tail: bool = false
var has_drooping_ears: bool = false
var has_antlers: bool = false
var has_tusks: bool = false


func _init(values: Dictionary) -> void:
	for field: String in values:
		assert(field in self, "BeastCoat: there is no colour %s" % field)
		set(field, values[field])


static func has(color: Color) -> bool:
	return color.a > 0.0
