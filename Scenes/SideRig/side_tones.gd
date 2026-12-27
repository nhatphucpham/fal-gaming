class_name SideTones
extends RefCounted
## Colours of one limb: as they are, darker on the far one, and dimmed by
## the air the further something is behind.

const _FAR := Color(0.87, 0.83, 0.83)
## What the air tints distant skin and cloth with.
const DIM := Color("a5604f")

var _s: SideSubject
var _is_far: bool


func _init(subject: SideSubject, is_far: bool) -> void:
	_s = subject
	_is_far = is_far and not subject.is_plain


func get_color(id: int) -> Color:
	return _s.colors[id] * _FAR if _is_far else _s.colors[id]


func get_dim(id: int, share: float) -> Color:
	return _s.colors[id] if _s.is_plain else _s.colors[id].lerp(DIM, share)
