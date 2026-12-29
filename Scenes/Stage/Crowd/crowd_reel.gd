class_name CrowdReel
extends RefCounted
## One look doing one thing (walking, running, standing, a gesture), filmed
## frame by frame into meshes the first time each is shown: a crowd of
## forty then costs forty meshes put in place, not forty figures painted.
## Frames follow one another, so the same frame always looks the same.
## CrowdPersonReel and CrowdAnimalReel hold the figures.
## [codeblock]
## var reel := look.make_reel(CrowdLook.Act.WALK, 3.0)
## draw_mesh(reel.get_mesh(reel.get_step_frame(distance)), null)
## [/codeblock]

## Frames of a whole turn of the feet, a walker's and a runner's, which takes
## half as long, and those a second of a clip.
const WALK_FRAMES: int = 24
const RUN_FRAMES: int = 16
const CLIP_RATE: float = 12.0

## Of a gait: how far one turn of the feet goes, in rig units, and how far it
## gets in a second. 0 for a clip.
var stride: float = 0.0
var speed: float = 0.0
## Of a clip.
var seconds: float = 0.0

var _pixels: float
var _count: int
var _meshes: Array[ArrayMesh] = []


## The frame `distance` rig units after setting off.
func get_step_frame(distance: float) -> int:
	return posmod(floori(distance / stride * _count), _count)


## The frame of a clip `time` seconds in; a clip starts over at its end.
func get_clip_frame(time: float) -> int:
	return posmod(floori(time * CLIP_RATE), _count)


## The same for a clip that ends, as a fall does.
func get_last_frame(time: float) -> int:
	return clampi(floori(time * CLIP_RATE), 0, _count - 1)


func get_mesh(frame: int) -> ArrayMesh:
	while _meshes.size() <= frame:
		film_next()
	return _meshes[frame]


func count_filmed() -> int:
	return _meshes.size()


func film_next() -> void:
	_meshes.append(_film())
	_move_on()


func _film() -> ArrayMesh:
	return null


# To the next frame.
func _move_on() -> void:
	pass
