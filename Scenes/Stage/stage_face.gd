class_name StageFace
extends RefCounted
## The face of a stage character: eyes, brows and mouth that show a mood
## and move with the voice. It stands in for RigHeads.face_piece in the
## character's own RigKit as a live piece, so the board's cached faces stay
## as they are. Head space, see RigHeads.
## [codeblock]
## face.mood_id = &"mood.angry"
## face.mouth = 2  # half open
## [/codeblock]

const MOUTH_LEVELS: int = 3
const EYES_X: Array[float] = [-0.7, 4.9]
const EYE_Y: float = -5.4
const EYE_WHITE := Color("fbf6ea")
const MOUTH_DARK := Color("5a1f22")
const TONGUE := Color("c9625c")
const TEAR := Color("9fd8f2")
const BLUSH := Color("e0705a")
## By mood: how open the eyes are, how far the brows' inner ends drop
## (below 0: rise), how far the brows lift, and how the shut mouth bends
## (above 0: a smile).
const MOODS: Dictionary[StringName, Array] = {
	&"mood.neutral": [1.0, 0.0, 0.0, 0.15], &"mood.happy": [0.95, -0.2, 0.4, 1.0], &"mood.angry": [0.8, 1.1, -0.3, -0.8],
	&"mood.sad": [0.75, -0.9, 0.2, -0.8], &"mood.fear": [1.2, -0.9, 0.7, -0.5], &"mood.surprise": [1.3, -0.2, 1.1, 0.0],
	&"mood.cold": [0.65, 0.35, -0.2, -0.2], &"mood.smirk": [0.7, 0.5, 0.1, 0.8], &"mood.hurt": [0.5, -0.7, -0.1, -0.7],
	&"mood.shock": [1.35, -0.5, 1.2, -0.5], &"mood.grief": [0.55, -1.0, 0.1, -1.0],
	&"mood.shout": [1.05, 1.2, -0.1, -0.6], &"mood.whisper": [0.8, -0.1, 0.0, 0.0],
}

var mood_id: StringName = &"mood.neutral"
## 0 shut to MOUTH_LEVELS wide open.
var mouth: int = 0
var is_crying: bool = false
## 0..1, moves the tears down.
var tear_phase: float = 0.0
var eye_color := Color("3a2620")
var has_lashes: bool = false
var has_beard: bool = false


func paint(mesh: RigMesh, args: RigPiece.Args) -> void:
	var mood: Array = MOODS.get(mood_id, MOODS[&"mood.neutral"])
	if args.has_fur:
		RigHeads.wolf_muzzle(mesh)
	if mood_id == &"mood.happy" and not args.has_fur:
		for x: float in [-3.0, 6.0]:
			mesh.fill(RigPath.new().ellipse(x, -3.2, 1.1, 0.6, 0, 0, 7), Color(BLUSH, 0.45))
	for index: int in EYES_X.size():
		# The near ends of the brows: right of the left eye, left of the right.
		var inner := 1.0 if index == 0 else -1.0
		_eye(mesh, EYES_X[index], args.eyes, mood[0])
		_brow(mesh, EYES_X[index], inner, mood)
	if is_crying:
		_tears(mesh)
	if has_beard:
		mesh.fill_stroke(RigPath.new().move_to(-3.4, -3.4).quad_to(-3.0, 1.8, 2.4, 3.6).quad_to(6.9, 1.4, 6.8, -3.4)
			.quad_to(4.6, -3.4, 2.2, -3.7).quad_to(-0.4, -3.4, -3.4, -3.4).close(), RigPalette.HAIR, 0.7)
	if args.has_fur:
		_jaw(mesh)
	else:
		_mouth(mesh, mood[3])


func _eye(mesh: RigMesh, x: float, eyes: int, openness: float) -> void:
	if eyes == 1:
		mesh.stroke(RigPath.new().move_to(x - 1.5, EYE_Y + 0.1).quad_to(x, EYE_Y + 1.0, x + 1.5, EYE_Y + 0.1), RigPalette.INK, 0.75, true)
	elif eyes == 2:
		mesh.stroke(RigPath.new().arc(x, EYE_Y + 0.6, 1.4, PI * 1.1, PI * 1.9), RigPalette.INK, 0.85, true)
	else:
		var tall := 1.75 * openness
		mesh.fill(RigPath.new().ellipse(x, EYE_Y, 1.6, tall, 0, 0, 7), EYE_WHITE)
		mesh.fill(RigPath.new().ellipse(x + 0.35, EYE_Y + 0.1, 1.05, minf(1.35, tall), 0, 0, 7), eye_color)
		mesh.fill(RigPath.new().ellipse(x + 0.35, EYE_Y + 0.1, 0.55, minf(0.8, tall), 0, 0, 7), RigPalette.INK)
		mesh.fill(RigPath.new().arc(x + 0.75, EYE_Y - minf(0.45, tall * 0.4), 0.36, 0, 7), Color.WHITE)
		# The upper lid, heavier when the eye narrows.
		mesh.stroke(RigPath.new().move_to(x - 1.7, EYE_Y - tall * 0.45).quad_to(x, EYE_Y - tall * 1.45, x + 1.7, EYE_Y - tall * 0.45), RigPalette.INK, 0.75, true)
	if has_lashes:
		var side := -1.0 if x < 2.0 else 1.0
		mesh.stroke(RigPath.new().move_to(x + side * 1.5, EYE_Y - 0.5).line_to(x + side * 2.5, EYE_Y - 1.2), RigPalette.INK, 0.6, true)


func _brow(mesh: RigMesh, x: float, inner: float, mood: Array) -> void:
	var drop: float = mood[1]
	var y: float = EYE_Y - 2.9 - mood[2]
	var weight := 0.7 if has_lashes else 1.0
	mesh.stroke(RigPath.new().move_to(x + inner * 1.6, y + drop).quad_to(x, y - 0.4 + drop * 0.1, x - inner * 1.7, y - drop * 0.35), RigPalette.HAIR, weight, true)


func _mouth(mesh: RigMesh, bend: float) -> void:
	if mouth > 0:
		var tall := 0.35 + 0.5 * mouth
		var wide := 1.5 + (0.35 if mood_id == &"mood.shout" or mood_id == &"mood.angry" else 0.0)
		mesh.fill_stroke(RigPath.new().ellipse(2.2, -2.2, wide, tall, 0, 0, 7), MOUTH_DARK, 0.45)
		if mouth > 1:
			mesh.fill(RigPath.new().ellipse(2.2, -2.2 + tall * 0.55, wide * 0.6, tall * 0.35, 0, 0, 7), TONGUE)
	elif mood_id == &"mood.surprise":
		mesh.fill(RigPath.new().ellipse(2.2, -2.2, 0.8, 1.0, 0, 0, 7), MOUTH_DARK)
	else:
		var tilt := 0.6 if mood_id == &"mood.smirk" else 0.0
		mesh.stroke(RigPath.new().move_to(0.8, -2.4 - bend * 0.3).quad_to(2.2, -2.4 + bend * 0.9, 3.6, -2.4 - bend * 0.3 - tilt), RigPalette.INK, 0.65, true)


# Furred folk talk by dropping the jaw under the muzzle.
func _jaw(mesh: RigMesh) -> void:
	if mouth > 0:
		var tall := 0.3 + 0.55 * mouth
		mesh.fill_stroke(RigPath.new().ellipse(2.4, -1.7 + tall * 0.6, 1.7, tall, 0, 0, 7), MOUTH_DARK, 0.45)
		mesh.fill(RigPath.new().move_to(1.0, -1.9).line_to(1.7, -1.9).line_to(1.35, -0.9).close().move_to(3.1, -1.9).line_to(3.8, -1.9).line_to(3.45, -0.9).close(), Color.WHITE)


func _tears(mesh: RigMesh) -> void:
	for index: int in EYES_X.size():
		var u := fposmod(tear_phase + index * 0.5, 1.0)
		var x := EYES_X[index] + (-0.7 if index == 0 else 0.8)
		mesh.stroke(RigPath.new().move_to(x, EYE_Y + 1.6).line_to(x, EYE_Y + 2.4 + u * 2.6), Color(TEAR, 0.7), 0.7, true)
		mesh.fill(RigPath.new().ellipse(x, EYE_Y + 2.4 + u * 4.0, 0.65, 0.9, 0, 0, 7), TEAR)
