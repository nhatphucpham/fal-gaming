class_name SideSkull
extends RefCounted
## One type of character's bare head: the shared outlines of SideHeadLines
## bent by a few numbers, and where the head sits on the neck. All of it is
## in the head's own space; `get_place` puts it on the figure.
## [codeblock]
## var skull := SideSkull.get_skull(SideBody.Head.WOMAN)
## brush.fill(skull.face_side, skin)
## [/codeblock]

## A child's forehead is high and all the rest lower: its heights against
## the grown-up ones.
const _CHILD_HEIGHTS: Array[Vector2] = [
	Vector2(-23.8, -23.8), Vector2(-14.4, -12.9), Vector2(-11.2, -9.8), Vector2(-7.3, -6.7), Vector2(-4.9, -4.5), Vector2(-0.75, -0.75), Vector2(3.0, 3.0),
]
## Turning from the profile, what lies behind the ear shrinks and the ear
## moves back; turning from the front, the far half of the face narrows.
const _BACK_TO_QUARTER: Array[Vector2] = [Vector2(-13.4, -10.9), Vector2(-5.4, -8.7), Vector2(-1.0, -4.3), Vector2(9.9, 10.0)]
const _FRONT_TO_QUARTER: Array[Vector2] = [Vector2(-10.0, -3.0), Vector2(0.0, 6.1), Vector2(1.6, 7.5), Vector2(6.0, 9.0)]

## A squarer jaw, fuller cheeks and chin, hollow cheeks, a bigger nose,
## a heavier brow; 0 is the reference.
var jaw: float = 0.0
var fat: float = 0.0
var gaunt: float = 0.0
var nose: float = 0.0
var ridge: float = 0.0
var is_child: bool = false
## Against the body, and where on the neck's end the head sits.
var size: float = 0.85
var offset := Vector2(0.1, -2.5)
## Seen from the side it is carried this far ahead.
var lead: float = 0.0
var neck_width: float = 1.0

var face_side: PackedVector2Array
var rim_side: PackedVector2Array
var jaw_side: PackedVector2Array
var jaw_shade_side: PackedVector2Array
var base_side: PackedVector2Array
var face_quarter: PackedVector2Array
var rim_quarter: PackedVector2Array
var jaw_quarter: PackedVector2Array
var jaw_shade_quarter: PackedVector2Array
var face_front: PackedVector2Array
var cheek_shade_front: PackedVector2Array

static var _skulls: Dictionary[Array, SideSkull] = {}


## With the bones of `visage`, if it has a face of its own.
static func get_skull(head: SideBody.Head, visage: SideVisage = null) -> SideSkull:
	var key := [head, visage]
	if not _skulls.has(key):
		_skulls[key] = _make(head, visage)
	return _skulls[key]


static func _make(head: SideBody.Head, visage: SideVisage) -> SideSkull:
	var skull := SideSkull.new()
	match head:
		SideBody.Head.MAN:
			skull._shape(1.25, 0.0, 0.0, 0.3, 0.35)
			skull._seat(0.85, Vector2(0.8, -1.6), 1.75)
		SideBody.Head.SCHOLAR:
			skull._shape(0.75, 0.0, 0.0, 0.0, 0.15)
			skull._seat(0.85, Vector2(0.1, -2.5), 1.1)
		SideBody.Head.CHILD:
			skull.is_child = true
			skull._shape(0.0, 0.42, 0.0, -0.7, 0.0)
			skull._seat(0.92, Vector2(0.0, 1.1 - SideChild.NECK_UP), 0.8)
		SideBody.Head.STOUT:
			skull._shape(0.3, 1.9, 0.0, 0.9, 0.0)
			skull._seat(1.0, Vector2(0.0, 1.2), 1.9)
		SideBody.Head.GAUNT:
			skull._shape(0.35, 0.0, 1.0, 0.0, 0.3)
			skull._seat(0.95, Vector2(0.0, 1.3), 0.86)
			skull.lead = 2.2
		SideBody.Head.OLD_MAN:
			skull._shape(0.45, 0.0, 0.7, 0.6, 0.35)
			skull._seat(0.95, Vector2(0.0, 0.9), 1.0)
		SideBody.Head.OLD_WOMAN:
			skull._shape(0.0, 0.38, 0.0, 0.3, 0.0)
			skull._seat(0.95, Vector2(0.0, 0.9), 1.0)
	if visage != null:
		skull._shape(skull.jaw + visage.jaw, skull.fat, skull.gaunt + visage.gaunt, skull.nose + visage.nose, skull.ridge + visage.ridge)
	skull._bend_all(visage.fine if visage != null else null)
	return skull


func _shape(jaw_width: float, fullness: float, hollowness: float, nose_size: float, brow_ridge: float) -> void:
	jaw = jaw_width
	fat = fullness
	gaunt = hollowness
	nose = nose_size
	ridge = brow_ridge


func _seat(head_size: float, on_neck: Vector2, neck_thickness: float) -> void:
	size = head_size
	offset = on_neck
	neck_width = neck_thickness


func _bend_all(fine: SideFineFace) -> void:
	face_side = _bend(SideHeadLines.FACE_SIDE, bend_side)
	rim_side = _bend(SideHeadLines.RIM_SIDE, bend_side)
	jaw_side = _bend(SideHeadLines.JAW_SIDE, bend_side)
	jaw_shade_side = _bend(SideHeadLines.JAW_SHADE_SIDE, bend_side)
	base_side = _bend(SideHeadLines.BASE_SIDE, bend_side)
	face_quarter = _bend(SideHeadLines.FACE_QUARTER, _bend_quarter)
	rim_quarter = _bend(SideHeadLines.RIM_QUARTER, _bend_quarter)
	jaw_quarter = _bend(SideHeadLines.JAW_QUARTER, _bend_quarter)
	jaw_shade_quarter = _bend(SideHeadLines.JAW_SHADE_QUARTER, _bend_quarter)
	face_front = _bend(SideHeadLines.FACE_FRONT, bend_front)
	cheek_shade_front = _bend(SideHeadLines.CHEEK_SHADE_FRONT, bend_front)
	if fine == null:
		return
	const END_SIDE := "L9-16.2"
	const END_QUARTER := "L9.14-16.61"
	rim_side = _bend(SideFineFace.redraw(SideHeadLines.RIM_SIDE, END_SIDE, fine.profile), bend_side)
	const JAW_SIDE := "M9.4-.4L9.2 .3L7.6 .6L6 .2Q3.6-.3 1.8-1.4L-.4-3.1Q.2-2.5 1.8-1.8Q3.6-1.1 6-.75L7-1.6Z"
	const JAW_QUARTER := "M4.4 .2L2.5-.3L.2-1.35L-2.2-3.05L-1.6-2.8L.4-1.8L2.5-1.05L4-.75Z"
	face_side = _bend(SideFineFace.redraw(SideHeadLines.RIM_SIDE, END_SIDE, fine.profile) + fine.side_jaw, bend_side)
	jaw_side = _bend(JAW_SIDE, bend_side)
	jaw_shade_side = PackedVector2Array()
	rim_quarter = _bend(SideFineFace.redraw(SideHeadLines.RIM_QUARTER, END_QUARTER, fine.far_side), _bend_quarter)
	face_quarter = _bend(SideFineFace.redraw(SideHeadLines.RIM_QUARTER, END_QUARTER, fine.far_side) + fine.quarter_jaw, _bend_quarter)
	jaw_quarter = _bend(JAW_QUARTER, _bend_quarter)
	jaw_shade_quarter = PackedVector2Array()
	face_front = _bend(fine.get_front(), bend_front)


static func _bend(path: String, bend: Callable) -> PackedVector2Array:
	return SideOutline.read_bent(path, bend)[0]


## Where on this head a height of the reference is.
func get_height(y: float) -> float:
	return _walk(_CHILD_HEIGHTS, y) if is_child else y


## How far below the reference's this head has that height.
func get_drop(y: float) -> float:
	return get_height(y) - y


## The head's space on the figure. `turn` in radians.
func get_place(s: SideSubject, turn: float, shift := Vector2.ZERO) -> Transform2D:
	var neck := s.at[SideRig.NECK] + Vector2(lead * s.frame.cosine, 0.0)
	var place := Transform2D(0.0, Vector2(s.frame.face, 1.0), 0.0, neck) * Transform2D(turn, Vector2.ZERO)
	return place * Transform2D(0.0, Vector2(size, size) * s.frame.body.head_size, 0.0, (offset + shift) * s.frame.body.head_size)


## From the profile's space to the half-turned head's.
static func side_to_quarter(point: Vector2) -> Vector2:
	# The top stays round; the hair at the nape comes ahead under the ear.
	var top := _ease((-12.5 - point.y) / 4.0)
	var low := 2.7 * _ease((point.y + 6.5) / 2.4) * clampf((point.x + 11.5) / 6.0, 0.0, 1.0) if point.x < 1.0 else 0.0
	return Vector2(lerpf(_walk(_BACK_TO_QUARTER, point.x), 0.92 * point.x + 1.15, top) + low, point.y)


## From the front's space to the half-turned head's.
static func front_to_quarter(point: Vector2) -> Vector2:
	return Vector2(_walk(_FRONT_TO_QUARTER, point.x), point.y)


## Points drawn on the reference head, on this one.
func bend_side(point: Vector2) -> Vector2:
	var x := point.x
	var y := point.y
	var low := _ease((y + 7.0) / 3.0)
	var ahead := _ease((x - 6.0) / 2.0)
	var out := Vector2(x, get_height(y))
	out.y += (jaw * 0.9 * _bell((x - 1.6) / 3.4) + fat * 1.9 * _bell((x - 3.6) / 4.0) - gaunt * 0.5 * _bell((x - 2.4) / 2.4)) * low
	out.x += (jaw * 0.35 + fat * 0.3) * ahead * _ease((y + 3.4) / 1.6) - jaw * 0.5 * low * _bell((x + 1.0) / 2.0)
	out.x += fat * 0.5 * ahead * _bell((y + 4.0) / 2.4) + ridge * ahead * _bell((y + 14.8) / 1.2)
	out.x += nose * _ease((x - 9.3) / 1.6) * _bell((y + 8.8) / 1.5)
	return out


func _bend_quarter(point: Vector2) -> Vector2:
	var x := point.x
	var y := point.y
	var low := _ease((y + 7.0) / 3.0)
	var near := _ease((3.0 - x) / 3.0) * low
	var far := _ease((x - 6.0) / 2.0)
	var out := Vector2(x, get_height(y))
	out.y += (jaw * 0.8 * _bell((x + 0.4) / 3.0) + fat * 1.7 * _bell((x - 2.0) / 4.0)) * low
	out.x -= near * (jaw * 0.6 * _bell((x + 2.6) / 2.0) + fat * 0.7 * _bell((x + 2.0) / 3.0))
	out.x += far * (jaw * 0.35 * _bell((y + 3.4) / 2.2) + fat * 1.3 * _bell((y + 5.2) / 3.0) - gaunt * 0.55 * _bell((y + 5.6) / 1.9))
	return out


## A point of the front on this head, half turned.
func turn_front(point: Vector2) -> Vector2:
	return Vector2(_walk(_FRONT_TO_QUARTER, point.x), get_height(point.y))


func bend_front(point: Vector2) -> Vector2:
	var y := point.y
	var width := 1.0 + jaw * 0.13 * _bell((y + 3.6) / 2.6) + fat * 0.3 * _bell((y + 5.0) / 3.6) - gaunt * 0.1 * _bell((y + 5.4) / 2.2)
	return Vector2(point.x * width, get_height(y) + fat * 1.3 * _ease((y + 4.0) / 3.0))


static func _ease(share: float) -> float:
	return smoothstep(0.0, 1.0, share)


static func _bell(share: float) -> float:
	return exp(-share * share)


# Straight between the steps, and on beyond the last ones.
static func _walk(steps: Array[Vector2], from: float) -> float:
	var index := 1
	while index < steps.size() - 1 and from > steps[index].x:
		index += 1
	var a := steps[index - 1]
	var b := steps[index]
	return a.y + (from - a.x) / (b.x - a.x) * (b.y - a.y)
