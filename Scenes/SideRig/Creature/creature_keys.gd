class_name CreatureKeys
extends RefCounted
## Plays a list of keys, [frames at 60 a second, easing, changed fields,
## event]: the pose at any frame and the events on the way. A field keeps its
## value until a key changes it, and the first key is the pose to start from.
## [codeblock]
## var keys := BeastClips.make_keys(CreatureMoves.CALL, &"tiger", kind)
## var pose := keys.get_pose(30.0)
## [/codeblock]


class KeyPose:
	extends RefCounted
	var start: float
	var frames: float
	var ease_id: String
	var pose: CreaturePose


## Something that is to be seen or heard: see CreatureFx.
class Cue:
	extends RefCounted
	var frame: float
	var kind: StringName


## Loops over all but the first key.
const LOOP_ALL: float = -1.0
## These come with their key's start, others with its end.
const _EARLY_EVENTS: Array[StringName] = [&"claw", &"roar", &"magic", &"bark", &"howl", &"crow", &"dust_hind"]

var total_frames: float = 0.0
## A loop repeats this many of its last frames; what comes before is the way
## in. 0: the clip ends.
var loop_frames: float = 0.0
var cues: Array[Cue] = []

var _keys: Array[KeyPose] = []


func _init(entries: Array, rest: CreaturePose, loop: float = 0.0) -> void:
	var pose := rest
	for entry: Array in entries:
		pose = _add_key(entry, pose)
		if entry.size() > 3:
			_add_cue(_keys[-1], entry[3])
	loop_frames = total_frames - _keys[0].frames if loop == LOOP_ALL else loop


func get_pose(frame: float) -> CreaturePose:
	var index := 0
	while index < _keys.size() - 1 and frame > _keys[index].start + _keys[index].frames:
		index += 1
	var key := _keys[index]
	if index == 0:
		return key.pose.copy()
	return _keys[index - 1].pose.blended(key.pose, _ease(key.ease_id, clampf((frame - key.start) / key.frames, 0.0, 1.0)))


## The frame to go on from after `frame`, which may be past the end.
func wrapped(frame: float) -> float:
	if loop_frames > 0.0 and frame > total_frames:
		return total_frames - loop_frames + fposmod(frame - total_frames, loop_frames)
	return minf(frame, total_frames)


func get_cues(from: float, to: float) -> Array[Cue]:
	return cues.filter(func(cue: Cue) -> bool: return cue.frame > from and cue.frame <= to)


## When it strikes, in frames: at its bite or claws, else where it comes
## down, else half way.
func get_hit_frame() -> float:
	for kinds: Array in [[&"hit", &"claw"], [&"dust"]]:
		for cue: Cue in cues:
			if kinds.has(cue.kind):
				return cue.frame
	return total_frames / 2.0


func _add_key(entry: Array, before: CreaturePose) -> CreaturePose:
	var key := KeyPose.new()
	key.start = total_frames
	key.frames = entry[0]
	key.ease_id = entry[1]
	key.pose = before.copy()
	key.pose.apply(entry[2])
	_keys.append(key)
	total_frames += key.frames
	return key.pose


func _add_cue(key: KeyPose, kind: StringName) -> void:
	var cue := Cue.new()
	cue.kind = kind
	cue.frame = key.start + (1.0 if _EARLY_EVENTS.has(kind) else key.frames - 1.0)
	cues.append(cue)


static func _ease(ease_id: String, t: float) -> float:
	match ease_id:
		"io":
			return smoothstep(0.0, 1.0, t)
		"o":
			return 1.0 - pow(1.0 - t, 3.0)
		"i":
			return t * t * t
	return t
