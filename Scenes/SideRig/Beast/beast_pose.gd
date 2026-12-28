class_name BeastPose
extends CreaturePose
## One pose of a four-legged skeleton as a flat list of numbers, like
## SidePose. Lengths are in units of the kind (BeastKind.unit), so one pose
## suits them all; angles are radians. Fields of the legs come in the order
## of BeastFrame: near hind, far hind, near fore, far fore.
## [codeblock]
## pose.v[BeastPose.FOOT_Y + BeastFrame.FORE] = 14.0
## [/codeblock]

enum {
	X, Y, PITCH, PIVOT, ## Place, height, tilt and what it tilts round: -1 hip, 1 elbow.
	HIP_UP, CHEST_UP, ARCH, BEND, ## Raised hips and chest; back rounded; body gathered (above 0) or stretched.
	NECK, NECK_CURVE, HEAD, JAW, EAR, EYE, RAGE, ## Neck raised, head nodded; jaw 0..1; ears back below 0; eye 0 shut.
	TAIL_UP, TAIL_TURN, SWAY, FAN, WIND, ## Tail raised 0..1, turned; how much it sways; nine tails spread; wind of a run.
	CLAW, REACH, ## Claws out; the near foreleg lifted off the shoulder to strike.
	CROUCH, STAGGER, ## Low on bent hind legs; feet set apart as in standing.
	FOOT_X, FOOT_X_HB, FOOT_X_F, FOOT_X_FB,
	FOOT_Y, FOOT_Y_HB, FOOT_Y_F, FOOT_Y_FB,
	FOOT_TURN, FOOT_TURN_HB, FOOT_TURN_F, FOOT_TURN_FB,
	THIGH, THIGH_B, THIGH_HOLD, THIGH_HOLD_B, ## The thigh's own angle in flight, and how far it counts.
	STRETCH, STRETCH_B, ## Forelegs straight ahead in flight.
	BLADE, BLADE_B, ## Shoulder blades standing out of the back.
	FOLD_HIND, FOLD_THIGH, FOLD_FORE, OUT, OUT_B, ## Sitting and lying: legs folded 0..1, the thigh's angle then, forelegs stretched out on the ground.
	BREATH, ## Radians.
	COUNT,
}

const NAMES: Dictionary[String, int] = {
	"x": X, "y": Y, "pitch": PITCH, "piv": PIVOT, "rd": HIP_UP, "cd": CHEST_UP, "arch": ARCH, "bend": BEND,
	"nk": NECK, "crv": NECK_CURVE, "hd": HEAD, "jaw": JAW, "ear": EAR, "eye": EYE, "rage": RAGE,
	"tl": TAIL_UP, "tw": TAIL_TURN, "sway": SWAY, "fan": FAN, "wind": WIND, "claw": CLAW, "reach": REACH, "st": STAGGER,
	"Hx": FOOT_X, "hx": FOOT_X_HB, "Fx": FOOT_X_F, "fx": FOOT_X_FB,
	"Hy": FOOT_Y, "hy": FOOT_Y_HB, "Fy": FOOT_Y_F, "fy": FOOT_Y_FB,
	"Hr": FOOT_TURN, "hr": FOOT_TURN_HB, "Fr": FOOT_TURN_F, "fr": FOOT_TURN_FB,
	"zh": FOLD_HIND, "zq": FOLD_THIGH, "zf": FOLD_FORE, "zn": OUT, "zx": OUT_B,
}
const REST: Dictionary[int, float] = {EYE: 1.0, SWAY: 1.0, FAN: 1.0, STAGGER: 1.0, FOLD_THIGH: 0.9}


func _init() -> void:
	v.resize(COUNT)
	for field: int in REST:
		v[field] = REST[field]


func _get_names() -> Dictionary[String, int]:
	return NAMES
