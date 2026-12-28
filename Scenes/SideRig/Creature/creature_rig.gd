class_name CreatureRig
extends RefCounted
## One animal ready to play: its measures, colours, moves and painter behind
## one face, so CreatureMotion and the stage need not know its skeleton.
## BeastRig is four-legged, BirdRig a bird.
## [codeblock]
## var rig := CreatureRig.make(&"white_tiger")
## rig.solve(pose)
## rig.paint(clock)
## [/codeblock]

## What clips are played at.
const FPS: float = 60.0
# By path, so nothing of an animal is loaded until one is on stage.
const _BEASTS := "res://Scenes/SideRig/Beast/beast_rig.gd"
const _BIRDS := "res://Scenes/SideRig/Bird/bird_rig.gd"

var animal_id: StringName
var pen := BeastPen.new()


static func has_animal(id: StringName) -> bool:
	return load(_BEASTS).has_coat(id) or load(_BIRDS).has_coat(id)


static func make(id: StringName) -> CreatureRig:
	return load(_BEASTS).new(id) if load(_BEASTS).has_coat(id) else load(_BIRDS).new(id)


func can_play(_clip_id: StringName) -> bool:
	return false


func has_gait(_gait_id: StringName) -> bool:
	return false


func make_keys(_clip_id: StringName) -> CreatureKeys:
	return null


## `phase` counts strides.
func make_gait_pose(_gait_id: StringName, _phase: float) -> CreaturePose:
	return null


## Rig units ahead in one stride.
func get_stride(_gait_id: StringName) -> float:
	return 0.0


## Frames of one stride at its own pace.
func get_stride_frames(_gait_id: StringName) -> float:
	return 0.0


## How long going over into a clip takes, in seconds.
func get_fade_sec(_clip_id: StringName) -> float:
	const USUAL: float = 0.2
	return USUAL


## Radians the breath and sway go on in one frame.
func get_clock_step() -> float:
	return TAU / FPS


## Adds what every pose has from being alive: `eye` as the share it is open,
## `jaw` as far as a word opens it.
func enliven(_pose: CreaturePose, _breath: float, _eye: float, _jaw: float) -> void:
	pass


## `x`: where the body is in its clip, for clips that go ahead.
func get_x(_pose: CreaturePose) -> float:
	return 0.0


## Moves body and feet ahead by `by` rig units.
func shift(_pose: CreaturePose, _by: float) -> void:
	pass


## What follows the body on every frame, shown or not.
func follow(_pose: CreaturePose, _clock: float) -> void:
	pass


## Finds every joint of `pose`; the getters below and `paint` go by it.
func solve(_pose: CreaturePose) -> void:
	pass


func paint(_clock: float) -> void:
	pass


## Where its voice comes from, turned the way the head points.
func get_mouth() -> Transform2D:
	return Transform2D()


## The place an effect of a clip belongs to: see CreatureFx.
func get_fx_place(_kind: StringName) -> Vector2:
	return Vector2.ZERO


func get_head() -> Vector2:
	return Vector2.ZERO


func get_chest() -> Vector2:
	return Vector2.ZERO


## The furthest point ahead: mouth or forefoot.
func get_front_x() -> float:
	return 0.0


## Effects are drawn for a horse; smaller animals make smaller ones.
func get_fx_scale() -> float:
	return 1.0


## The shade on the ground: its middle, half its length and height.
func get_shade() -> Vector3:
	return Vector3.ZERO


## Beside a grown person, for the camera.
func get_stature() -> float:
	return 1.0


## Main colour, for captions and lights.
func get_color() -> Color:
	return Color.WHITE
