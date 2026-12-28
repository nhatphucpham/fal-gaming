class_name SideRace
extends RefCounted
## What peoples other than humans have on any head: a beast's muzzle and
## ears, horns, leaves, cracks. Their colours are the palette's; their
## tails are SideLoadPainter's.
## [codeblock]
## SideRace.paint_face(head)
## [/codeblock]

const _HORN := Color("efe0c0")
const _LEAF := Color("6f9a4a")
const _NOSE := Color("3a2430")
const _INSIDE := Color("6e4048")
const _BEASTS: Array[SideLook.Race] = [SideLook.Race.WOLF, SideLook.Race.FOX]

const _MUZZLE_SIDE := "M9.8-10Q13.4-9.4 17.4-8.8Q19-7.8 17.6-6.1Q17-4.4 15.6-3.4Q13.4-.9 9.6-.7Q6-.6 4.6-3Q4.4-7.4 9.8-10Z"
const _OPEN_SIDE := "M9.8-10Q13.4-9.4 17.4-8.8Q19-7.8 17.6-6.1L10.4-4.8L15-1.6Q13 .8 9.2.4Q5.6-.2 4.6-3Q4.4-7.4 9.8-10Z"
const _THROAT_SIDE := "M16.4-6L9.4-4.8L14.4-1.8Q14.8-4 16.4-6Z"
const _NOSE_SIDE := "M16-9.2Q19.4-9.4 19-7.4Q18.2-6.2 16.8-7Z"
const _LIP_SIDE := "M17-6.2Q13.6-4.2 9-4.6"
## The corner of the lips from each view, which a mood moves.
const _CORNER_SIDE := Vector2(9.0, -4.6)
const _FANGS_SIDE := "M16-6.4L15.4-4.2L14.4-6L13.5-4.4L12.6-5.7L11.8-4.6L11-5.3Z"
const _MUZZLE_QUARTER := "M7.4-11Q10.6-9.8 13.2-8.6Q15-7 13.4-4.8Q11.6-1 7.2-.7Q2.6-1 1.8-4.6Q2.6-8.4 7.4-11Z"
const _NOSE_QUARTER := "M9.8-8.9Q13.4-9.8 13.6-8Q12.8-6.2 11.6-6.2Q10-7 9.8-8.9Z"
const _LIP_QUARTER := "M11.6-6.2L11.5-5Q9.4-3.2 5.4-4.6M11.5-5Q12.6-3.8 13.4-4.6"
const _MUZZLE_FRONT := "M0-10.4Q2.6-9.6 4.6-6.8Q5.8-3.8 3.6-1.6Q1.8-.5 0-.5Q-1.8-.5-3.6-1.6Q-5.8-3.8-4.6-6.8Q-2.6-9.6 0-10.4Z"
const _NOSE_FRONT := "M-2.1-8.4Q0-9.3 2.1-8.4Q1.9-6.7 0-6.1Q-1.9-6.7-2.1-8.4Z"
const _LIP_FRONT := "M0-6.1L0-4.7Q-1.8-3-3.8-4.4M0-4.7Q1.8-3 3.8-4.4"

const _EAR_SIDE := "M-6.4-20.4Q-8.4-27-6.6-32.4Q-1.6-29.4.6-22.4Z"
const _EAR_INSIDE_SIDE := "M-4.8-22Q-6-26.6-5.4-29.4Q-2.6-27-1.2-22.8Z"
const _EAR_FRONT := "M3-22.4Q5.4-29 10.4-31.8Q12-24.6 9.8-17.6Z"
const _EAR_INSIDE_FRONT := "M5.2-22Q6.8-26.6 9.4-28.8Q10-24 8.8-19.6Z"
const _HORNS_SIDE: Dictionary[SideLook.Race, String] = {
	SideLook.Race.DEMON: "M1.6-22.4Q7-25 9.6-33Q13.6-25.4 7.4-20.6Z",
	SideLook.Race.DRAGON: "M-1.6-22.4Q-5-29.6-12-33.6Q-9.6-30.2-9-28L-13.6-28.4Q-9.4-25.6-6.4-21.2Z",
}
const _HORNS_FRONT: Dictionary[SideLook.Race, String] = {
	SideLook.Race.DEMON: "M4.6-21.8Q9.8-24.6 12.8-32.4Q16.4-23.4 9.4-17.8Z",
	SideLook.Race.DRAGON: "M3-22Q4-29 9-34.4Q8.8-30.6 9-28.4L13.2-29Q10-24.6 8-19Z",
}
const _LEAVES: Array[String] = [
	"M-2-22.4Q-6.6-26.4-5.4-31.4Q-.6-28.4 .4-22.8Z", "M.6-22.6Q1.2-28.6 5.4-31.6Q7.2-26.4 4-21.8Z",
]
const _CRACKS: Array[String] = ["M8.6-16.6L6.4-14.6L7.2-13L5.4-12.4", "M.6-4.4L2.4-5.6L2.8-7.8L4.4-8.4", "M-1.4-15.6L.4-14L-.4-12.4"]

## How far a silent mouth is open, and which ones show fangs.
const _OPEN: Dictionary[SideExpression.Mouth, float] = {
	SideExpression.Mouth.LAUGH: 0.8, SideExpression.Mouth.GRIN: 0.7, SideExpression.Mouth.ROUND: 0.5, SideExpression.Mouth.WAIL: 1.0, SideExpression.Mouth.SHOUT: 1.0,
}
const _FANGED: Array[SideExpression.Mouth] = [SideExpression.Mouth.GRIT, SideExpression.Mouth.SNARL, SideExpression.Mouth.TEETH, SideExpression.Mouth.SHOUT]


static func has_fur(race: SideLook.Race) -> bool:
	return _BEASTS.has(race)


## Over the eyes and in place of nose and mouth, under the hair.
static func paint_face(head: SideHead, face: SideExpression) -> void:
	var race := head.get_race()
	if has_fur(race):
		_paint_muzzle(head, face)
	elif race == SideLook.Race.STONE:
		for crack: String in _CRACKS:
			head.put_light(crack, head.get_color(SidePalette.SKIN_DARK), 0.9)


## What stands on the crown, once the hair is on; a hat would hide it.
static func paint_top(head: SideHead) -> void:
	var race := head.get_race()
	if has_fur(race):
		_paint_pair(head, _EAR_SIDE, _EAR_FRONT, head.get_color(SidePalette.SKIN))
		if head.view != SideHead.View.BACK:
			_paint_ear_insides(head)
	elif _HORNS_SIDE.has(race):
		_paint_pair(head, _HORNS_SIDE[race], _HORNS_FRONT[race], _HORN)
	elif race == SideLook.Race.WOOD:
		for leaf: String in _LEAVES:
			head.put_piece(head.turn_path(leaf)[0], _LEAF)


static func _paint_muzzle(head: SideHead, face: SideExpression) -> void:
	const SPOKEN: float = 0.3
	var voice := maxf(face.voice, _OPEN.get(face.mouth, 0.0))
	var has_fangs := _FANGED.has(face.mouth)
	var fur := head.get_color(SidePalette.SKIN)
	var pale := fur.lerp(Color.WHITE, 0.5)
	var is_open := voice > SPOKEN
	match head.view:
		SideHead.View.SIDE:
			head.put_piece(SideOutline.read_shape(_OPEN_SIDE if is_open else _MUZZLE_SIDE), pale)
			if is_open:
				head.fill_piece(SideOutline.read_shape(_THROAT_SIDE), SidePalette.MOUTH)
			else:
				head.put_line(_droop(SideOutline.read_shape(_LIP_SIDE), face, _CORNER_SIDE), SidePalette.INK, 1.0)
			if has_fangs:
				head.fill_piece(SideOutline.read_shape(_FANGS_SIDE), Color.WHITE)
			head.fill_piece(SideOutline.read_shape(_NOSE_SIDE), _NOSE)
		SideHead.View.QUARTER:
			_paint_snout(head, [_MUZZLE_QUARTER, _NOSE_QUARTER, _LIP_QUARTER], pale, voice if is_open else 0.0, 9.6, face)
		_:
			_paint_snout(head, [_MUZZLE_FRONT, _NOSE_FRONT, _LIP_FRONT], pale, voice if is_open else 0.0, 0.0, face)


# Muzzle, nose and lips turned towards us; `middle` is where it opens.
static func _paint_snout(head: SideHead, paths: Array[String], pale: Color, voice: float, middle: float, face: SideExpression) -> void:
	var muzzle := SideOutline.read_shape(paths[0])
	head.fill_piece(muzzle, pale)
	head.put_line(muzzle, Color(SidePalette.INK, 0.55), 0.8)
	if voice > 0.0:
		head.fill_piece(SideBrush.ellipse(Vector2(middle, -2.9), Vector2(2.3, 0.6 + 1.1 * voice), 0.0, 14), SidePalette.MOUTH)
	head.fill_piece(SideOutline.read_shape(paths[1]), _NOSE)
	for lip: PackedVector2Array in SideOutline.read(paths[2]):
		head.put_line(_droop(lip, face, lip[-1]), SidePalette.INK, 0.9)
	if _FANGED.has(face.mouth):
		for side: float in [-1.0, 1.0]:
			var root := Vector2(middle + 1.9 * side, -4.1)
			head.fill_piece(PackedVector2Array([root + Vector2(-0.65, 0.0), root + Vector2(0.65, 0.0), root + Vector2(0.0, 1.9)]), Color.WHITE)


# Lips smile as a beast's do; a mood without a smile lets the corner hang.
static func _droop(lip: PackedVector2Array, face: SideExpression, corner: Vector2) -> PackedVector2Array:
	const REACH: float = 5.0
	const DROP: float = 1.15
	# The far half of the lips is short, so it falls less.
	var fall := (1.0 - face.bend) * DROP * minf(1.0, absf(lip[-1].x - lip[0].x) / REACH)
	var out := lip.duplicate()
	for index: int in out.size():
		var near := clampf(1.0 - absf(out[index].x - corner.x) / REACH, 0.0, 1.0)
		out[index].y += fall * (near * near * 1.3 - 0.3)
	return out


# One from the side; two from front and back, and the half-turned head has
# the far one bent with it.
static func _paint_pair(head: SideHead, side_path: String, front_path: String, color: Color) -> void:
	for points: PackedVector2Array in _get_pair(head, side_path, front_path):
		head.put_piece(points, color)


static func _paint_ear_insides(head: SideHead) -> void:
	for points: PackedVector2Array in _get_pair(head, _EAR_INSIDE_SIDE, _EAR_INSIDE_FRONT):
		head.fill_piece(points, _INSIDE)


static func _get_pair(head: SideHead, side_path: String, front_path: String) -> Array[PackedVector2Array]:
	if head.view == SideHead.View.SIDE:
		return [SideOutline.read_shape(side_path)]
	var right := SideOutline.read_shape(front_path)
	var left := Transform2D(0.0, Vector2(-1.0, 1.0), 0.0, Vector2.ZERO) * right
	if head.view != SideHead.View.QUARTER:
		return [left, right]
	# The skull half turned is as round, only its middle comes ahead.
	const AHEAD := Vector2(1.6, 0.0)
	const NARROW := Vector2(0.92, 1.0)
	var place := Transform2D(0.0, NARROW, 0.0, AHEAD)
	return [place * right, place * left]
