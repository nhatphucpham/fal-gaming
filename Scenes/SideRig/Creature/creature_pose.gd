class_name CreaturePose
extends RefCounted
## One pose of an animal's skeleton as a flat list of numbers. BeastPose has
## the fields of four-legged animals, BirdPose those of birds.
## [codeblock]
## var halfway := resting.blended(reared, 0.5)
## [/codeblock]

var v := PackedFloat32Array()


func copy() -> CreaturePose:
	var other: CreaturePose = get_script().new()
	other.v = v.duplicate()
	return other


## Writes named fields, as clips give them.
func apply(fields: Dictionary) -> void:
	var names := _get_names()
	for field: String in fields:
		assert(names.has(field), "CreaturePose: there is no field %s" % field)
		v[names[field]] = fields[field]


func blended(other: CreaturePose, weight: float) -> CreaturePose:
	var out := copy()
	for field: int in v.size():
		out.v[field] = lerpf(v[field], other.v[field], weight)
	return out


## How far the mouth is open, 0..1.
func get_jaw() -> float:
	return v[_get_names()["jaw"]]


func _get_names() -> Dictionary[String, int]:
	assert(false, "CreaturePose: _get_names is not overridden")
	return {}
