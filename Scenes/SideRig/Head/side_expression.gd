class_name SideExpression
extends RefCounted
## What a face shows at one moment, whoever's it is: SideFeatures draws it.
## Read from the script's mood and voice and from the pose, whose own face
## (clenched in a blow, shy, laughing) wins over the mood.
## [codeblock]
## var expression := SideExpression.new(subject)
## expression.eye = SideExpression.Eye.HAPPY
## [/codeblock]

## SHUT: asleep, blinking. DOWN: looking at what the hands hold. HAPPY: a
## bow. SQUINT: pressed shut. STRAIN, LINE: an old face's. SPIRAL: dizzy.
enum Eye { OPEN, SHUT, DOWN, HAPPY, SQUINT, STRAIN, LINE, SPIRAL }
## REST: a line that bends with the mood. SPEAK: open as far as the voice.
enum Mouth { REST, SPEAK, LAUGH, ROUND, WAIL, TEETH, TREMBLE }

## From this pose mood on the figure cries out in its blow.
const SHOUTING: float = 2.0
const _CLENCHED_FROWN: float = 1.1

var eye: Eye = Eye.OPEN
## How far the lids are open: 1 is calm, more is wide-eyed.
var openness: float = 1.0
## Size of the iris: small in a shock.
var iris: float = 1.0
## Where the iris goes, -1..1, ahead and down.
var gaze: Vector2
## How far the brow's end at the nose drops (below 0: rises), and how far
## the whole brow lifts.
var frown: float = 0.0
var lift: float = 0.0
var mouth: Mouth = Mouth.REST
## -1 sad, 0 flat, 1 a smile.
var bend: float = 0.0
## 0..1.
var voice: float = 0.0
var blush: float = 0.0
var has_wet_eyes: bool = false
var is_crying: bool = false
## Moves the features on a face seen from the front: looking aside, down.
var shift: Vector2


## `calm_bend`: how the mouth rests in no mood at all.
func _init(s: SideSubject, calm_bend: float = 1.0) -> void:
	var mood := s.face.get_mood()
	openness = mood.x
	frown = mood.y * 0.9
	lift = mood.z
	bend = calm_bend if mood.w == 0.0 else clampf(mood.w * 1.25, -1.0, 1.0)
	voice = float(s.face.mouth) / SideFace.MOUTH_LEVELS
	blush = s.v[SidePose.BLUSH]
	is_crying = s.face.is_crying
	shift = Vector2(s.v[SidePose.GAZE] * 0.5, s.v[SidePose.NOD])
	gaze = Vector2(s.v[SidePose.LOOK_X] + s.v[SidePose.GAZE] * 0.7, s.v[SidePose.LOOK_Y] + s.v[SidePose.NOD] * 0.4)
	var effort := s.v[SidePose.MOOD]
	if effort > 0.0:
		_clench(effort)
	if s.v[SidePose.EYES] > 0.0 or (s.face.is_blinking and effort <= 0.0):
		eye = Eye.SHUT
	if voice > 0.0:
		mouth = Mouth.SPEAK
	if blush > 0.5 and effort <= 0.0:
		frown = -0.7
		bend = 1.0


func _clench(effort: float) -> void:
	openness = 1.0
	frown = _CLENCHED_FROWN
	lift = 0.0
	bend = -0.7
	if effort >= SHOUTING:
		voice = 1.0
