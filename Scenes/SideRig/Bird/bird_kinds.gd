class_name BirdKinds
extends RefCounted
## The measures of every kind of bird, in rig units like BeastKinds; what
## each means is in BirdKind.
## [codeblock]
## var heron := BirdKinds.get_kind(&"heron")
## [/codeblock]

const KINDS: Dictionary[StringName, Dictionary] = {
	&"rooster": {
		"head_id": &"chicken", "tail_id": &"sickle", "line": 1, "unit": 1,
		"middle": Vector2(0, -20.5), "half": Vector2(10.5, 8), "tilt": -0.3,
		"hip": Vector2(0.4, -15.4), "thigh": 8.4, "shank": 8.4, "shank_radius": 0.75, "toe": 4.6, "gap": 1.6,
		"neck_at": Vector2(7, -5), "neck_angle": 1.12, "neck_length": 13.5, "neck_curve": 0.24, "neck_radii": [6.8, 4.9, 3.6], "head_size": 3.6,
		"wing_at": Vector2(2.5, -3), "wing_size": Vector2(12.5, 6.2), "span": 20,
		"gaits": {&"walk": Vector2(17, 46), &"run": Vector2(34, 22)},
	},
	&"hen": {
		"head_id": &"chicken", "tail_id": &"fan", "line": 1, "unit": 1,
		"middle": Vector2(0, -16), "half": Vector2(10.4, 8.4), "tilt": -0.12,
		"hip": Vector2(0.6, -11), "thigh": 6.2, "shank": 6.6, "shank_radius": 0.7, "toe": 4, "gap": 1.5,
		"neck_at": Vector2(7, -4.6), "neck_angle": 1, "neck_length": 9.4, "neck_curve": 0.24, "neck_radii": [6, 4.2, 3.2], "head_size": 3.2,
		"wing_at": Vector2(2.6, -2.6), "wing_size": Vector2(12, 6), "span": 18,
		"gaits": {&"walk": Vector2(14, 42), &"run": Vector2(28, 20)},
	},
	&"duck": {
		"head_id": &"duck", "tail_id": &"short", "line": 1, "unit": 1, "is_webbed": true, "is_waddling": true, "can_swim": true, "can_fly": true,
		"middle": Vector2(-1, -12.6), "half": Vector2(13, 7.6), "tilt": -0.1,
		"hip": Vector2(-0.6, -8), "thigh": 4.4, "shank": 4.8, "shank_radius": 1.2, "toe": 4.2, "gap": 1.6,
		"neck_at": Vector2(9, -3), "neck_angle": 1.18, "neck_length": 11, "neck_curve": 0.36, "neck_radii": [5.4, 3.3, 2.9], "head_size": 3.7,
		"wing_at": Vector2(5, -3), "wing_size": Vector2(16, 6), "span": 22,
		"gaits": {&"walk": Vector2(12, 40), &"run": Vector2(24, 20)},
	},
	&"heron": {
		"head_id": &"heron", "tail_id": &"short", "line": 0.85, "unit": 1.3, "can_fly": true, "is_wader": true,
		"middle": Vector2(0, -31), "half": Vector2(11.4, 6.6), "tilt": -0.34,
		"hip": Vector2(-0.6, -26), "thigh": 13, "shank": 14, "shank_radius": 0.55, "toe": 5.4, "gap": 1.4,
		"neck_at": Vector2(4.6, -0.8), "neck_angle": 1.36, "neck_length": 29.5, "neck_curve": 0.6, "neck_radii": [5, 2.1, 1.75], "head_size": 2.9,
		"wing_at": Vector2(4, -2.4), "wing_size": Vector2(16, 5.4), "span": 31,
		"gaits": {&"walk": Vector2(27, 62), &"run": Vector2(46, 30)},
	},
}

static var _kinds: Dictionary[StringName, BirdKind] = {}


static func get_kind(kind_id: StringName) -> BirdKind:
	if not _kinds.has(kind_id):
		assert(KINDS.has(kind_id), "BirdKinds: there is no kind %s" % kind_id)
		_kinds[kind_id] = BirdKind.new(KINDS[kind_id])
	return _kinds[kind_id]
