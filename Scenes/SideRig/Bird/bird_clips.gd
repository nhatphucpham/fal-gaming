class_name BirdClips
extends RefCounted
## The moves of birds that are not gaits, as lists for CreatureKeys. Fields
## are BirdPose.NAMES.
## [codeblock]
## var keys := BirdClips.make_keys(CreatureMoves.FLAP, &"rooster")
## [/codeblock]

const LOOP_FRAMES: Dictionary[StringName, float] = {CreatureMoves.STAND: CreatureKeys.LOOP_ALL, CreatureMoves.GRAZE: CreatureKeys.LOOP_ALL}

const _REST: Dictionary[String, float] = {
	"x": 0.0, "y": 0.0, "sq": 0.0, "pitch": 0.0, "nk": 0.0, "nl": 1.0, "crv": 0.0, "hb": 0.0, "hd": 0.0, "jaw": 0.0, "eye": 1.0,
	"wing": 0.0, "flap": 0.0, "tl": 0.0, "puff": 0.0, "down": 0.0,
}
const _STAND: Array = [
	[1, "l", {}], [40, "l", {}], [5, "o", {"hd": -0.16, "hb": 0.6}], [34, "l", {}], [5, "o", {"hd": 0.2, "hb": -0.8, "nk": 0.05}], [28, "l", {}],
	[6, "o", {"hd": 0.0, "hb": 0.0, "nk": 0.0}], [22, "l", {}],
]
const _HIT: Array = [
	[1, "l", {}], [4, "o", {"x": -3.0, "pitch": -0.2, "hd": -0.3, "jaw": 1.0, "eye": 0.0, "wing": 0.5, "flap": 0.6}], [6, "l", {}], [16, "io", {"x": 0.0, "pitch": 0.0, "hd": 0.0, "jaw": 0.0, "eye": 1.0, "wing": 0.0, "flap": 0.0}],
]
# It sinks onto its breast and lays its head down.
const _FALL: Array = [
	[1, "l", {}], [6, "o", {"hd": -0.3, "jaw": 0.8, "wing": 0.5, "flap": 0.6}], [14, "i", {"wing": 0.2, "flap": 1.2, "eye": 0.1}, &"dust"],
	[18, "io", {"wing": 0.0, "flap": 0.0, "jaw": 0.1, "eye": 0.0, "pitch": 0.1, "nk": -1.2, "hd": 0.6}],
]
# One wing beat, down and up.
const _BEAT: Array = [[4, "io", {"flap": 1.3}], [5, "io", {"flap": 0.1}]]
const _HOP: Array = [[4, "io", {"flap": 1.5, "y": 2.4}], [5, "io", {"flap": -0.2, "y": 0.0}]]
const _BOW: Array = [[1, "l", {}], [14, "io", {"pitch": 0.62, "nk": -1.75, "nl": 1.08, "crv": -0.25, "hd": 0.72, "sq": 1.0, "down": 0.6}]]
const _PECK: Array = [[4, "i", {"down": 1.0, "jaw": 0.5}], [3, "l", {"jaw": 0.0}], [4, "o", {"down": 0.6}], [6, "l", {}]]
const _LOOK_ROUND: Array = [[14, "io", _REST], [26, "l", {}], [5, "o", {"hd": -0.18}], [22, "l", {}], [5, "o", {"hd": 0.0}]]
const _CACKLE: Array = [[5, "o", {"nk": 0.1, "nl": 1.12, "hd": -0.2, "jaw": 1.0, "hb": 0.8}, &"bark"], [6, "io", {"jaw": 0.1, "nk": 0.0, "nl": 1.0, "hd": 0.0, "hb": 0.0}]]
const _CROW_IN: Array = [[1, "l", {}], [12, "io", {"sq": 1.5, "nk": -0.3, "wing": 0.6, "flap": 0.9}]]
const _CROW: Array = [
	[8, "io", {"wing": 0.0, "flap": 0.9}],
	[16, "io", {"sq": -1.0, "pitch": -0.34, "nk": 0.24, "nl": 1.24, "crv": -0.3, "hd": -0.55, "jaw": 1.0, "eye": 0.1, "puff": 1.0, "tl": 0.1}, &"crow"],
	[6, "io", {"hd": -0.62}], [6, "io", {"hd": -0.54}], [6, "io", {"hd": -0.62}], [6, "io", {"hd": -0.54}], [6, "io", {"hd": -0.62}], [6, "io", {"hd": -0.54}],
	[12, "io", {"jaw": 0.2}], [22, "io", _REST], [20, "l", {}],
]


static func can_play(id: StringName) -> bool:
	return id in [CreatureMoves.STAND, CreatureMoves.GRAZE, CreatureMoves.CALL, CreatureMoves.FLAP, CreatureMoves.HIT, CreatureMoves.FALL]


static func make_keys(id: StringName, kind_id: StringName) -> CreatureKeys:
	var entries := _get_fall(BirdKinds.get_kind(kind_id)) if id == CreatureMoves.FALL else _get_entries(id, kind_id)
	return CreatureKeys.new(entries, BirdPose.new(), LOOP_FRAMES.get(id, 0.0))


# Its legs are as long as they are: how low it sinks is their length.
static func _get_fall(kind: BirdKind) -> Array:
	var entries := _FALL.duplicate(true)
	entries[2][2]["sq"] = -(kind.middle.y + kind.half.y) / kind.unit * 0.85
	return entries


static func _get_entries(id: StringName, kind_id: StringName) -> Array:
	match id:
		CreatureMoves.STAND:
			return _STAND
		CreatureMoves.GRAZE:
			return _BOW + _PECK + _PECK + _PECK + _LOOK_ROUND
		CreatureMoves.HIT:
			return _HIT
		CreatureMoves.FLAP:
			var rise: Array = [[1, "l", {}], [10, "io", {"sq": 2.0, "nk": -0.2, "wing": 0.7, "flap": 1.2}], [6, "o", {"sq": -1.0, "pitch": -0.4, "wing": 1.0, "flap": -0.1, "nk": 0.2, "hd": -0.05}]]
			var settle: Array = [[8, "io", {"wing": 0.6, "flap": 0.9, "y": 0.0}], [8, "io", {"wing": 0.0, "pitch": 0.0, "sq": 1.0, "nk": 0.0}], [14, "io", _REST], [16, "l", {}]]
			return rise + _HOP + _HOP + _HOP + _HOP + _HOP + _HOP + settle
		CreatureMoves.CALL:
			if kind_id == &"rooster":
				return _CROW_IN + _BEAT + _BEAT + _BEAT + _CROW
			var once: Array = _CACKLE + [[6, "l", {}]]
			var pause: Array = _CACKLE + [[18, "l", {}]]
			return [[1, "l", {}]] + once + pause + once + pause + [[30, "io", _REST]]
	assert(false, "BirdClips: a bird has no clip %s" % id)
	return []
