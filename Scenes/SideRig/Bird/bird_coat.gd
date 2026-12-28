class_name BirdCoat
extends RefCounted
## The colours and feathers of one bird. A colour left out is see-through and
## what it would paint is not drawn, or it falls back on another: see _init.

const NONE := BeastCoat.NONE

var kind_id: StringName

var base: Color
var shade: Color
var far: Color
var far_shade: Color
var breast := NONE
var rump := NONE
## Edges of the small feathers on the body.
var scale := NONE

var neck: Color
var neck_middle := NONE
var neck_shade: Color
## Loose plumes hanging from the neck over the breast.
var neck_down := NONE

var thigh := NONE
var thigh_line := NONE
var leg: Color
var leg_far: Color
var leg_line: Color

var wing: Color
var wing_shade: Color
var wing_light: Color
var wing_edge := NONE
var wing_tip := NONE
var wing_bar := NONE
var wing_bar_edge := NONE

var tail: Color
var tail_shade: Color
var tail_edge := NONE
var tail_light := NONE
## A drake's curled feathers.
var tail_curl := NONE

var head: Color
var head_shade: Color
var shine := NONE
var red := NONE
var red_shade := NONE
var red_light := NONE
var lobe := NONE
## Bare skin between beak and eye.
var lore := NONE
var beak: Color
var beak_shade: Color
var beak_light := NONE
var eye: Color

var has_big_comb: bool = false
var has_hackle: bool = false
var has_spur: bool = false
var has_saddle: bool = false
var has_ring: bool = false
var has_crest: bool = false
var has_long_plumes: bool = false


func _init(values: Dictionary) -> void:
	for field: String in values:
		assert(field in self, "BirdCoat: there is no colour %s" % field)
		set(field, values[field])
	thigh = _either(thigh, shade)
	thigh_line = _either(thigh_line, wing_light)
	wing_edge = _either(wing_edge, wing_shade)
	wing_tip = _either(wing_tip, wing_shade)
	tail_edge = _either(tail_edge, tail_shade)
	scale = _either(scale, far)


static func _either(color: Color, other: Color) -> Color:
	return color if BeastCoat.has(color) else other
