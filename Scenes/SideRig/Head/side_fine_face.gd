class_name SideFineFace
extends RefCounted
## The drawing of one leading character's face: his own outline and the
## shapes of eyes, brows, nose and lips for SideFineFeatures. All in the
## head's space, seen from the front (his left half, turned for the other
## views) and in profile.
## [codeblock]
## visage.fine = SideFineFace.new()
## visage.fine.lid = "M2.2-10.5Q3.4-12.6 7-11.2"
## [/codeblock]

## From the temple on: the profile down to the chin, the far side of the
## half-turned face, and half of the front down to the middle of the chin.
var profile: String
var far_side: String
var half_front: String
## The jaw from the chin back to its corner under the ear and up, for the
## profile and the half-turned face; and just outside of it, where its line
## is seen.
var side_jaw: String = "L6-.75Q3.6-1.1 1.8-1.8Q.2-2.5-.8-3.4Q-1.5-4.3-1.7-5.6L-2.1-7.4L-7-5.6Z"
var quarter_jaw: String = "L2.5-1.05L.4-1.8L-1.6-2.8Q-2.9-3.5-3.5-4.8Q-4.1-6.2-4.5-7.6L-4.4-3.6L-5.2-2.9Z"
## In profile the head is carried this much lower, in radians.
var nod: float = 0.07
## How broad the whole head is, seen from the front or the back.
var front_width: float = 1.0

## The eye's opening, its upper lid and its lower one, each from the nose
## outwards.
var eye: String
var lid: String
var low_lid: String
var side_eye: String
var side_lid: String
var side_low_lid: String
## Half as thick as the line of the lid at its nose end, middle and outer end.
var lid_weight := Vector3(0.08, 0.26, 0.2)
## How far the lid's line runs on past the eye.
var wing := Vector2.ZERO
## The fold over the lid is this high.
var fold: float = 1.0
var iris_size := Vector2(1.42, 1.62)
## Lashes on the upper lid, and how long; on the lower one.
var lashes: int = 0
var lash_length: float = 1.0
var low_lashes: int = 0

## Half the brow's width at the nose, at its peak, at its end.
var brow := Vector3(0.3, 0.5, 0.06)
## The mouth is this far below, and half as wide as, that of other faces.
var mouth_down: float = 0.5
var mouth_half: float = 1.8

## The lips' upper edge and lower edge, the line between ending at x = 2.
var lip_top: String
var lip_low: String
var lip_strength: float = 1.0
var gloss: float = 0.0


## `path` with what follows its point `after` drawn anew.
static func redraw(path: String, after: String, rest: String) -> String:
	return path.left(path.find(after) + after.length()) + rest


## The front from its left half.
func get_front() -> String:
	const TOP := "M0-23.8L2.61-23.48L4.82-22.55L6.59-21.08L7.88-19.12L8.66-16.74L8.9-14"
	var half := SideOutline.read_shape(TOP + half_front)
	var out := "M0-23.8"
	for index: int in range(1, half.size()):
		out += "L%f %f" % [half[index].x, half[index].y]
	for index: int in range(half.size() - 2, 0, -1):
		out += "L%f %f" % [-half[index].x, half[index].y]
	return out + "Z"
