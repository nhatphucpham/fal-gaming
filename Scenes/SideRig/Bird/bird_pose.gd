class_name BirdPose
extends CreaturePose
## One pose of a bird. Lengths are in units of the kind (BirdKind.unit),
## angles in radians; the near leg comes first.

enum {
	X, Y, SINK, PITCH, ## Place and height; the body low on bent legs; tilt.
	NECK, NECK_STRETCH, NECK_CURVE, ## Neck raised, its length 1 at rest, more or less curved.
	HEAD_AHEAD, HEAD, JAW, EYE, ## The head pushed ahead, nodded; beak open 0..1; eye 0 shut.
	WING, FLAP, ## Wings spread 0..1; their turn: 0 up, PI/2 level.
	TAIL, PUFF, SWAY,
	FOOT_X, FOOT_X_B, FOOT_Y, FOOT_Y_B, FOOT_TURN, FOOT_TURN_B,
	TUCK, ## Legs stretched out behind in flight, 0..1.
	PECK, ## The head lowered until the beak touches the ground, 0..1.
	AFLOAT, ## 1: in the water, legs out of sight.
	COUNT,
}

const NAMES: Dictionary[String, int] = {
	"x": X, "y": Y, "sq": SINK, "pitch": PITCH, "nk": NECK, "nl": NECK_STRETCH, "crv": NECK_CURVE, "hb": HEAD_AHEAD, "hd": HEAD, "jaw": JAW, "eye": EYE,
	"wing": WING, "flap": FLAP, "tl": TAIL, "puff": PUFF, "down": PECK,
}
const REST: Dictionary[int, float] = {NECK_STRETCH: 1.0, EYE: 1.0, SWAY: 1.0}


func _init() -> void:
	v.resize(COUNT)
	for field: int in REST:
		v[field] = REST[field]


func _get_names() -> Dictionary[String, int]:
	return NAMES
