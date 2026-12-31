class_name SideBody
extends RefCounted
## The measures of one type of character: bones, build, where its joints lie
## sideways, and how it walks. Clips are written once, at the size of the
## grown woman whose numbers are the defaults here; a body stretches their
## hip and feet by `leg_scale` and their hands by `arm_scale`, so any body
## plays any move with any weapon. Outfit, hair and weapon are SideLook's.
## [codeblock]
## var body := SideBodies.get_body(SideBodies.Kind.FIGHTER)
## var frame := SideFrame.new(pose, body)
## [/codeblock]

## No sideways place of its own: the table before it counts.
const NONE: float = INF

## Whose face it has; see SideHeads.
enum Head { WOMAN, MAN, SCHOLAR, CHILD, STOUT, GAUNT, OLD_MAN, OLD_WOMAN }

var head: Head = Head.WOMAN
var abdomen: float = 13.0
var chest: float = 15.0
## A bent back: degrees the chest leans ahead of the lower back, and a neck
## that leaves it as a bone of its own, jutting ahead by so many more.
var hump: float = 0.0
var neck_length: float = 0.0
var neck_jut: float = 0.0
## How thick the waist is for one so tall: hands on the hip keep off it.
var girth: float = 1.0
var upper_arm: float = 15.5
var forearm: float = 14.0
var thigh: float = 23.0
var shin: float = 22.5
var ankle: float = 3.4
## From ankle to toes.
var foot: float = 7.5
var leg_scale: float = 1.0
## How long a cane fits, for legs of this size.
var cane: float = 1.0
var arm_scale: float = 1.0
## Stretches how far and how high a clip goes: small legs jump low.
var way_scale: float = 1.0
var hand_scale: float = 1.0
## How tall it is beside the grown figures; shade and stage go by it.
var stature: float = 1.0
## The finished figure is shown this large: all measures here are before it.
var figure_scale: float = 1.0
## Of its head against the usual one of its type; hair and hats go with it.
var head_size: float = 1.0
## Of the usual width of its type at shoulders, waist and hips.
var build := Vector3.ONE
## Of its buttocks, against the grown woman's (SideSeated.get_buttocks).
var seat_size: float = 1.0
## How long skirts and coat tails are cut for its legs.
var cloth: float = 1.0
## How high its chest is when it stands.
var chest_height: float = 68.3
## How thick the head is behind the crown joint: a body lying down rests on
## it. 0 where the shoulders are wider.
var head_depth: float = 0.0
## How fast it walks and runs, sprints, and skips, beside them.
var pace := Vector3.ONE
## Where a hand held up over the head goes, for an arm too short to pass
## before the face; ZERO: where the clip says.
var overhead: Vector2 = Vector2.ZERO
## Near and far shoulder: how far ahead of the neck, how much a twist adds,
## and between which bounds.
var shoulders: Array[Vector4] = [Vector4(-0.8, 5.0, -20.0, 20.0), Vector4(1.2, -5.0, -20.0, 20.0)]
var shoulder_drop: float = 3.4
## How much further than the clips say its chest bends forward, in degrees.
var stoop: float = 0.0
## How much lower shoulders and elbows hang, seen from front or back.
var slope := Vector2(1.7, 0.8)
## How far ahead of the middle the near and far hip joints are.
var hips := Vector2(-1.6, 1.6)
## The scabbard's mouth and where the coat tails start (mirrored behind),
## from the pelvis.
var scabbard_at := Vector2(8.0, -2.0)
## How far the scabbard's mouth comes up to the belt when he levels the
## scabbard to draw; the sword arm then goes round the waist to it.
var scabbard_rise := Vector2.ZERO
var belt := Vector2(4.7, -4.4)
## A sword's hilt, and how far ahead of the palm its guard is, held with one
## hand and with two.
var hilt_length: float = 17.0
var guard_at := Vector2(5.2, 5.2)
## Between the middle of the forearm and of a haft passing under it.
## How long its sword is, against the usual one.
var blade_scale: float = 1.0
var haft_clearance: float = 4.5
## Points of the head, from the neck: hair at the nape and before the ear,
## a knot high at the back, the crown, and where a long beard starts.
var nape := Vector2(-9.8, -9.1)
var temple := Vector2(1.0, -16.1)
var knot := Vector2(-7.6, -12.6)
var crown := Vector2(0.0, -11.6)
var chin := Vector2(8.7, -2.1)
## Where food goes in, from the top of the neck.
var lips := Vector2(12.3, -6.3)
## Sideways place of each joint: seen from the side, and from the front;
## then by what the arms do there (NONE keeps the one before).
var depth: PackedFloat32Array
var wide: PackedFloat32Array
var narrow: PackedFloat32Array ## Hands met before the belly.
var walk: PackedFloat32Array
var run: PackedFloat32Array
var show_behind: PackedFloat32Array ## Added seen from behind, arm ahead.
var tuck: PackedFloat32Array ## Taken away when the elbow is bent.
var gait: SideGait
## Clips of its own instead of the common ones, by clip id.
var manners: Dictionary[StringName, StringName] = {}
## Raised arms always pass the front, in common clips too.
var has_natural_arms: bool = false
## The trunk is SideStoutShape, whose belly SideBelly swings.
var has_belly: bool = false
## Children: no weapon and no blow is ever theirs.
var is_harmless: bool = false


func _init() -> void:
	depth = make_joints({SideRig.SH: 7.4, SideRig.EL: 9.6, SideRig.WR: 9.0, SideRig.HA: 8.4, SideRig.FI: 8.2, SideRig.HIP: 3.5, SideRig.KN: 4.2, SideRig.AN: 4.0, SideRig.TOE: 5.0, SideRig.SOLE: 4.0},
		{SideRig.TIP: 8.4, SideRig.MID: 8.4, SideRig.BUTT: 8.4, SideRig.MOUTH: -6.0, SideRig.HILT: -6.0, SideRig.SCABBARD_END: -8.0}, 0.0)
	wide = make_joints({SideRig.SH: 8.1, SideRig.EL: 14.0, SideRig.WR: 16.2, SideRig.HA: 16.5, SideRig.FI: 16.3, SideRig.HIP: 4.6, SideRig.KN: 5.8, SideRig.AN: 6.3, SideRig.TOE: 6.3, SideRig.SOLE: 6.3},
		{SideRig.MOUTH: -11.2, SideRig.HILT: -9.9, SideRig.SCABBARD_END: -22.0}, NONE)
	narrow = make_joints({SideRig.EL: 13.4, SideRig.WR: 4.6, SideRig.HA: 2.2, SideRig.FI: 0.4}, {}, NONE)
	walk = make_joints({SideRig.EL: 13.6, SideRig.WR: 16.0, SideRig.HA: 16.5, SideRig.FI: 16.5, SideRig.KN: 4.7, SideRig.AN: 5.2, SideRig.TOE: 5.2, SideRig.SOLE: 5.2}, {}, NONE)
	run = make_joints({SideRig.EL: 14.4, SideRig.WR: 15.8, SideRig.HA: 15.8, SideRig.FI: 15.6, SideRig.KN: 4.8, SideRig.AN: 5.2, SideRig.TOE: 5.2, SideRig.SOLE: 5.2}, {}, NONE)
	show_behind = make_joints({SideRig.WR: 1.5, SideRig.HA: 2.2, SideRig.FI: 2.4}, {}, 0.0)
	tuck = make_joints({}, {}, 0.0)
	gait = SideGait.new()


## How far a hand reaches from its shoulder.
func get_reach() -> float:
	return upper_arm + forearm + SideRig.HAND * hand_scale


## A value for every joint: `paired` for near joints, mirrored for far ones,
## `single` for the rest, `missing` where neither says.
static func make_joints(paired: Dictionary, single: Dictionary, missing: float) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	out.resize(SideRig.JOINT_COUNT)
	out.fill(missing)
	for joint: int in paired:
		out[joint + SideRig.NEAR] = paired[joint]
		out[joint + SideRig.FAR] = -paired[joint]
	for joint: int in single:
		out[joint] = single[joint]
	return out
