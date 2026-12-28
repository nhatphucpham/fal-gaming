class_name SideMoodFaces
extends RefCounted
## The face of every mood a script can name, as the fields of SideExpression
## that differ from a calm face. All heads share them; "mood.neutral" is
## the head as it was designed, and nothing here may change it.
## [codeblock]
## SideMoodFaces.lay_over(expression, &"mood.doubt")
## [/codeblock]

const _Eye := SideExpression.Eye
const _Mouth := SideExpression.Mouth
const FACES: Dictionary[StringName, Dictionary] = {
	&"mood.neutral": {},
	# Glad.
	&"mood.happy": {"openness": 0.94, "squint": 0.55, "frown": -0.2, "lift": 0.9, "bend": 1.0, "wide": 0.85, "fold": 0.5, "blush": 0.35},
	&"mood.laugh": {"eye": _Eye.HAPPY, "frown": -0.2, "lift": 1.4, "mouth": _Mouth.GRIN, "bend": 1.0, "wide": 0.7, "fold": 0.9, "blush": 0.45},
	&"mood.gentle": {"openness": 0.76, "slant": -0.25, "squint": 0.25, "frown": -0.5, "lift": 0.5, "bend": 0.8, "wide": 0.25, "blush": 0.4},
	&"mood.moved": {"openness": 0.92, "slant": -0.4, "squint": 0.3, "frown": -1.3, "lift": 0.6, "bend": 0.9, "wide": 0.3, "blush": 0.4, "has_wet_eyes": true},
	&"mood.proud": {"eye": _Eye.SHUT, "frown": 0.2, "lift": 1.3, "bend": 1.0, "wide": 0.45, "tilt": 0.35, "fold": 0.4},
	&"mood.playful": {"openness": 1.05, "is_winking": true, "frown": -0.2, "lift": 1.2, "skew": 0.7, "mouth": _Mouth.GRIN, "bend": 1.0, "wide": 0.25, "tilt": 0.5, "blush": 0.35},
	&"mood.smirk": {"openness": 0.7, "slant": 0.45, "squint": 0.45, "frown": 0.7, "lift": 0.5, "skew": 1.0, "bend": 0.7, "wide": 0.35, "tilt": 1.0, "fold": 0.6, "gaze": Vector2(0.4, 0.0)},
	# Angry.
	&"mood.angry": {"openness": 0.94, "slant": 1.0, "squint": 0.25, "iris": 0.92, "frown": 2.1, "lift": -0.3, "crease": 1.0, "bend": -1.0, "wide": 0.35, "fold": 0.5},
	&"mood.hate": {"openness": 0.86, "slant": 1.15, "squint": 0.6, "iris": 0.78, "frown": 2.4, "lift": -0.5, "crease": 1.0, "mouth": _Mouth.GRIT, "bend": -1.0, "wide": 0.35, "fold": 1.0},
	&"mood.shout": {"openness": 1.02, "slant": 1.0, "iris": 0.85, "frown": 2.2, "crease": 1.0, "mouth": _Mouth.SHOUT, "bend": -1.0, "wide": 0.35, "fold": 0.9},
	&"mood.disgust": {"openness": 0.62, "slant": 0.5, "squint": 0.7, "frown": 1.4, "lift": 0.1, "skew": 0.6, "crease": 0.8, "mouth": _Mouth.SNARL, "bend": -1.0, "wide": 0.3, "fold": 1.0, "gaze": Vector2(-0.5, 0.3)},
	&"mood.resolve": {"openness": 0.9, "slant": 0.7, "squint": 0.2, "frown": 1.5, "lift": -0.2, "crease": 0.5, "mouth": _Mouth.PRESSED, "wide": 0.25},
	&"mood.cold": {"openness": 0.66, "slant": 0.3, "frown": 0.5, "lift": -0.2, "mouth": _Mouth.PRESSED},
	# In doubt.
	&"mood.doubt": {"openness": 0.72, "slant": 0.3, "squint": 0.5, "frown": 0.5, "lift": 0.7, "skew": 1.6, "crease": 0.4, "bend": -0.5, "wide": 0.2, "tilt": 0.6, "gaze": Vector2(0.6, 0.0)},
	&"mood.think": {"openness": 0.8, "frown": 0.5, "lift": 0.4, "skew": 0.7, "crease": 0.4, "mouth": _Mouth.PRESSED, "gaze": Vector2(0.2, -1.0)},
	&"mood.dazed": {"openness": 1.08, "iris": 0.85, "frown": -0.5, "lift": 1.1, "skew": 1.1, "mouth": _Mouth.ROUND, "gape": 0.7, "gaze": Vector2(-0.4, -0.4)},
	# Afraid.
	&"mood.surprise": {"openness": 1.26, "iris": 0.88, "frown": -0.3, "lift": 2.1, "mouth": _Mouth.ROUND, "gape": 1.0},
	&"mood.shock": {"openness": 1.34, "iris": 0.62, "frown": -0.9, "lift": 2.2, "mouth": _Mouth.ROUND, "gape": 1.3},
	&"mood.worry": {"openness": 0.94, "slant": -0.4, "iris": 0.95, "frown": -1.4, "lift": 0.5, "crease": 0.5, "mouth": _Mouth.WAVE, "bend": -0.6, "gaze": Vector2(-0.4, 0.3)},
	&"mood.fear": {"openness": 1.2, "iris": 0.72, "frown": -1.8, "lift": 1.3, "crease": 0.4, "mouth": _Mouth.WAVE, "bend": -0.6, "wide": 0.35},
	&"mood.panic": {"openness": 1.36, "iris": 0.5, "frown": -2.0, "lift": 1.8, "crease": 0.6, "mouth": _Mouth.WAIL, "bend": -1.0, "gape": 1.0, "wide": 0.35, "fold": 0.6},
	&"mood.shy": {"openness": 0.72, "slant": -0.4, "squint": 0.2, "frown": -1.1, "lift": 0.4, "mouth": _Mouth.WAVE, "bend": 1.0, "blush": 1.0, "gaze": Vector2(-0.7, 0.9)},
	# Sad.
	&"mood.sad": {"openness": 0.74, "slant": -0.9, "frown": -1.8, "lift": 0.4, "bend": -1.0, "wide": 0.15, "gaze": Vector2(0.0, 0.6)},
	&"mood.regret": {"eye": _Eye.SHUT, "frown": -1.7, "lift": 0.2, "crease": 0.6, "mouth": _Mouth.PRESSED, "bend": -1.0},
	&"mood.grief": {"openness": 0.72, "slant": -0.75, "squint": 0.3, "frown": -2.1, "lift": 0.4, "crease": 0.6, "mouth": _Mouth.TREMBLE, "wide": 0.3, "fold": 0.5, "has_wet_eyes": true},
	&"mood.hurt": {"openness": 0.52, "slant": -0.4, "squint": 0.7, "frown": 1.3, "crease": 0.9, "mouth": _Mouth.GRIT, "bend": -1.0, "wide": 0.2, "fold": 0.7},
	&"mood.tired": {"openness": 0.46, "slant": -0.6, "frown": -0.9, "lift": 0.6, "bend": -0.4, "gaze": Vector2(0.0, 0.7)},
	&"mood.whisper": {"openness": 0.82, "squint": 0.2, "frown": -0.3, "lift": 0.3, "gaze": Vector2(0.4, 0.0)},
}


static func has_face(mood_id: StringName) -> bool:
	return FACES.has(mood_id)


## The number `field` of a mood's face, a calm one's where it says nothing.
static func get_number(mood_id: StringName, field: String, calm: float) -> float:
	return FACES[mood_id].get(field, calm)


static func lay_over(out: SideExpression, mood_id: StringName) -> void:
	var fields: Dictionary = FACES.get(mood_id, {})
	for field: String in fields:
		out.set(field, fields[field])
