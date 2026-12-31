class_name SidePose
extends RefCounted
## One pose of the side-view rig as a flat list of numbers, so poses copy
## and blend in one loop. Read a field by its index; fields of a pair (near
## limb F, far limb B) sit next to each other, so `U + side` is the upper
## arm of either side. Angles are in degrees: 0 points down, 90 ahead, 180
## up. Lengths are rig units: the figure is about 100 tall, y grows down,
## feet are at y 0. Clips name the fields as in NAMES.
## [codeblock]
## var pose := SidePose.new()
## pose.v[SidePose.HY] = 45.0
## [/codeblock]

enum {
	X, Y, ROT, YAW, ## Place, height off the ground, somersault, spin.
	HX, HY, SP, BD, HD, TW, ## Hip place, spine lean, chest bend, head nod, shoulder twist.
	U, U_B, L, L_B, W, W_B, ## Upper arm, forearm, wrist.
	OPEN, OPEN_B, ## Hand: relaxed 1, fist 0.
	KF, ## Near upper arm shortened as the elbow points at us; below 0 it is behind.
	GRIP, PULL, SB, SC, ## Blade to forearm; sliding in the scabbard; scabbard pulled back; its tilt.
	DUO, SHEATHED, ## The far hand on the hilt too; the sword is put away.
	FOOT_X, FOOT_X_B, FOOT_Y, FOOT_Y_B, FOOT_A, FOOT_A_B, ## Sole place, lift and toe drop.
	HZ, AIM, TURNS, ## Hip shift seen from the front; where we look from (90 front, -90 back); turning.
	BOW, DRAW, GHOST, QUIET, MOOD, EYES,
	BARE, IN, IN_B, KNEE, ## No sword worn; hands met at the belly; knees together.
	FEM, SWAY, ROLL, ## Gait dress: 1 walk, 2 run; hip sway and roll.
	TILT, GAZE, NOD, BLUSH, ## The face seen from the front.
	IN_PLACE, RUSH, ## A gait seen from front or back; how hard it sprints.
	HOLD, TWO, SA, GF, SPAN, ## A shaft in the near hand (see SideShaft); the far hand on it too; where it points; how far the hands are from its butt and from each other.
	PLANT, LOOSE, KX, KY, ## A cane or broom whose tip stands at KX, KY and the hands follow it; it stands there alone.
	PROP, USE, ## SideProps in the near hand; how far it is opened, tipped or turned.
	TABLE, SET, WORD, ## SideProps furniture; how far it stands there; how much is written.
	OVER, ## The far hand passes before the body.
	JET, ## The hand that strikes just now: 0 none, 1 near, 2 far.
	O, O_B, Q, Q_B, ## Upper arm and forearm away to their own side, in degrees; below 0 across the body.
	LIPS, BROW, TEAR, LOOK_X, LOOK_Y, PUFF, JAW, ## A face a clip makes, see SideChildFace and SideElderFace; EYES says more there too.
	WHIRL, SKETCH, FLARE, ## How far a pinwheel has turned and a drawing on the ground has come, see SideToys; the skirt spread by a spin.
	SHAKE, ## How hard it shivers.
	FEEL, ## A face of SideFeeling, over the mood.
	ASTRIDE, ## In the saddle: the far leg is behind the horse or the statue it sits on. SideSeat sets it.
	WARD, ## How far a dome of light stands before the body, see SideLight.
	SHIELD, SLUNG, SK, ST, FAN, APART, ## It has a shield; 1 on the back, 0 in the far hand; how far that is turned to us and tilted back; how far a spear leans out, seen from the front; how far the feet stand apart there.
	ACROSS, ## How far the near arm reaches across the body to the scabbard, 0..1; see SideCross.
	WATCH, ## How closely the eyes follow what the near hand holds, 0..1; see SideReading.
	CLOSE, ## How much of the way to a target it has covered before its blows, 0..1; see SideMotion.approach.
	AWAY, ## How far the blade points to us instead of along the picture, in degrees.
	SWING, ## The arms swing as it goes, free of each other.
	WRAP, ## How much of a strip of cloth is wound round the near shin, 0..1; it stays on (SideMotion).
	ASIDE, ## How far the head turns to its near side, -1..1; it shows from the front.
	COUNT,
}

const NAMES: Dictionary[String, int] = {
	"x": X, "y": Y, "rot": ROT, "yaw": YAW, "hx": HX, "hy": HY, "sp": SP, "bd": BD, "hd": HD, "tw": TW,
	"uF": U, "uB": U_B, "lF": L, "lB": L_B, "wF": W, "wB": W_B, "openF": OPEN, "openB": OPEN_B, "kF": KF,
	"grip": GRIP, "pull": PULL, "sb": SB, "sc": SC, "duo": DUO, "sheathed": SHEATHED,
	"fx": FOOT_X, "gx": FOOT_X_B, "fy": FOOT_Y, "gy": FOOT_Y_B, "fa": FOOT_A, "ga": FOOT_A_B,
	"hz": HZ, "aim": AIM, "turns": TURNS, "bow": BOW, "draw": DRAW, "ghost": GHOST, "quiet": QUIET, "mood": MOOD, "eyes": EYES,
	"bare": BARE, "inF": IN, "inB": IN_B, "knee": KNEE, "fem": FEM, "sway": SWAY, "roll": ROLL,
	"tilt": TILT, "gaze": GAZE, "nod": NOD, "blush": BLUSH,
	"oF": O, "oB": O_B, "qF": Q, "qB": Q_B, "lips": LIPS, "brow": BROW, "tear": TEAR, "look_x": LOOK_X, "look_y": LOOK_Y, "puff": PUFF,
	"prop": PROP, "use": USE, "table": TABLE, "set": SET, "word": WORD, "whirl": WHIRL, "sketch": SKETCH, "flare": FLARE,
	"hold": HOLD, "two": TWO, "sa": SA, "gF": GF, "span": SPAN,
	"shake": SHAKE, "feel": FEEL, "ward": WARD,
	"slung": SLUNG, "sk": SK, "st": ST,
	"plant": PLANT, "loose": LOOSE, "kx": KX, "ky": KY, "over": OVER, "jaw": JAW, "close": CLOSE, "away": AWAY, "watch": WATCH, "astride": ASTRIDE, "swing": SWING, "aside": ASIDE, "wrap": WRAP,
}
## These jump to the new value instead of blending.
const STEPPED: Array[int] = [
	FEM, BARE, QUIET, TURNS, SHEATHED, PULL, BOW, GHOST, MOOD, EYES, IN_PLACE, HOLD, JET, LIPS, BROW, TEAR, PROP, TABLE, LOOSE, OVER, SHIELD, FEEL, SWING,
]
const BASE: Dictionary[int, float] = {HY: 50.1, SP: 3.0, KF: 1.0, GRIP: 60.0, SHEATHED: 1.0, FOOT_X: -6.0, FOOT_X_B: 7.0, SA: 180.0, GF: 60.0, SPAN: 30.0}

var v := PackedFloat32Array()


func _init() -> void:
	v.resize(COUNT)
	for field: int in BASE:
		v[field] = BASE[field]


func copy() -> SidePose:
	var other := SidePose.new()
	other.v = v.duplicate()
	return other


## Writes named fields, as clips give them; unknown names are a clip's bug.
func apply(fields: Dictionary) -> void:
	for field: String in fields:
		assert(NAMES.has(field), "SideRig: a pose has no field %s" % field)
		v[NAMES[field]] = fields[field]


## The pose `weight` of the way to `other`. Stepped fields are `other`'s.
func blended(other: SidePose, weight: float) -> SidePose:
	var out := SidePose.new()
	for field: int in COUNT:
		out.v[field] = lerpf(v[field], other.v[field], weight)
	for field: int in STEPPED:
		out.v[field] = other.v[field]
	return out
