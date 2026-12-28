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
## GRIN: a smile that shows teeth. GRIT, TEETH: clenched teeth, bared or
## not. SNARL: a lip drawn up. PRESSED: lips held tight. WAVE: unsteady.
enum Mouth { REST, SPEAK, LAUGH, ROUND, WAIL, TEETH, TREMBLE, GRIN, GRIT, SNARL, PRESSED, WAVE, SHOUT }

## The furthest an eye turns down, for `gaze`.
const LOWEST_GAZE: float = 1.7
## From this pose mood on the figure cries out in its blow.
const SHOUTING: float = 2.0
const _CLENCHED: Dictionary[String, float] = {"openness": 0.94, "slant": 0.9, "squint": 0.3, "iris": 0.9, "frown": 1.9, "lift": -0.2, "skew": 0.0, "crease": 0.8, "tilt": 0.0, "bend": -0.7}
## What flows from one face to the next instead of jumping.
const FLOWING: Array[StringName] = [
	&"openness", &"slant", &"squint", &"iris", &"frown", &"lift", &"skew", &"crease", &"fold", &"bend", &"tilt", &"wide", &"gape", &"blush", &"gaze",
]

var eye: Eye = Eye.OPEN
## The near eye is shut, the other open.
var is_winking: bool = false
## How far the lids are open: 1 is calm, more is wide-eyed.
var openness: float = 1.0
## The upper lid cut off towards the nose, as in anger; below 0 it hangs at
## the other end, as in sorrow.
var slant: float = 0.0
## The lower lid pushed up, 0..1.
var squint: float = 0.0
## Size of the iris: small in a shock.
var iris: float = 1.0
## Where the iris goes, -1..1, ahead and down.
var gaze: Vector2
## How far the brow's end at the nose drops (below 0: rises), and how far
## the whole brow lifts.
var frown: float = 0.0
var lift: float = 0.0
## The near brow raised over the other.
var skew: float = 0.0
## Furrows between the brows and from the nose to the mouth, 0..1.
var crease: float = 0.0
var fold: float = 0.0
var mouth: Mouth = Mouth.REST
## -1 sad, 0 flat, 1 a smile.
var bend: float = 0.0
## One corner of the mouth drawn up, 0..1.
var tilt: float = 0.0
## How much broader the mouth is, and how far an open one gapes.
var wide: float = 0.0
var gape: float = 1.0
## 0..1.
var voice: float = 0.0
var blush: float = 0.0
var has_wet_eyes: bool = false
var is_crying: bool = false
## Moves the features on a face seen from the front: looking aside, down.
var shift: Vector2


## `calm_bend`: how the mouth rests in no mood at all.
func _init(s: SideSubject, calm_bend: float = 1.0) -> void:
	bend = calm_bend if s.look.visage == null else minf(calm_bend, s.look.visage.calm_bend)
	SideMoodFaces.lay_over(self, s.face.mood_id)
	voice = float(s.face.mouth) / SideFace.MOUTH_LEVELS
	blush = maxf(blush, s.v[SidePose.BLUSH])
	is_crying = s.face.is_crying
	shift = Vector2(s.v[SidePose.GAZE] * 0.5, s.v[SidePose.NOD])
	gaze += Vector2(s.v[SidePose.LOOK_X] + s.v[SidePose.GAZE] * 0.7, s.v[SidePose.LOOK_Y] + s.v[SidePose.NOD] * 0.4)
	if s.v[SidePose.WATCH] > 0.0 and SideProps.is_held(s):
		_watch(SideReading.get_gaze(s.frame), s.v[SidePose.WATCH], maxf(0.0, s.frame.sine))
	var effort := s.v[SidePose.MOOD]
	if effort > 0.0:
		_clench(effort)
	if s.v[SidePose.EYES] > 0.0 or (s.face.is_blinking and effort <= 0.0):
		eye = Eye.SHUT
	if voice > 0.0:
		mouth = Mouth.SPEAK
	elif s.face.is_speaking:
		mouth = Mouth.REST
	if s.v[SidePose.BLUSH] > 0.5 and effort <= 0.0:
		frown = -0.7
		bend = 1.0


# The upper lid goes down with the eye; from the front, by `front` 1, all of
# the look down is the lid's to show.
func _watch(target: Vector2, share: float, front: float) -> void:
	const SIDE_LID: float = 0.2
	const FRONT_LID: float = 0.5
	gaze = gaze.lerp(target, share)
	openness = minf(openness, 1.0 - lerpf(SIDE_LID, FRONT_LID, front) * share * clampf(gaze.y, 0.0, 1.0))


func _clench(effort: float) -> void:
	eye = Eye.OPEN
	is_winking = false
	for field: String in _CLENCHED:
		set(field, _CLENCHED[field])
	mouth = Mouth.REST
	if effort >= SHOUTING:
		mouth = Mouth.SHOUT
		fold = 0.8
