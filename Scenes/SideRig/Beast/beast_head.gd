class_name BeastHead
extends RefCounted
## An animal's head from the side, painted in its own space: the origin is
## where the neck goes over into the skull, the muzzle points to +x. The
## body is painted between `paint_back` and `paint_front`; `paint_top` comes
## after the mane. Each head is a subclass.
## [codeblock]
## var head := BeastHead.make(kind, coat, pose)
## head.paint_front(pen)
## [/codeblock]

const NOSE := Color("d9777d")
const WHITE := Color.WHITE

var coat: BeastCoat
## Ink width, half of what is drawn.
var line: float
var jaw: float
var ear: float
var eye: float
var rage: float
## The way into this space.
var place: Transform2D
## What melts into the neck: same colour, one line around all.
var silhouettes: Array[PackedVector2Array] = []


static func make(kind: BeastKind, worn: BeastCoat, frame: BeastFrame) -> BeastHead:
	var head: BeastHead
	match kind.head_id:
		&"horse":
			head = BeastHeadHorse.new()
		&"ox":
			head = BeastHeadOx.new()
		&"pig":
			head = BeastHeadPig.new()
		&"tiger":
			head = BeastHeadTiger.new()
		&"cat":
			head = BeastHeadCat.new()
		&"deer":
			head = BeastHeadDeer.new()
		&"bear":
			head = BeastHeadBear.new()
		&"rabbit":
			head = BeastHeadRabbit.new()
		_:
			head = BeastHeadDog.new()
	var v := frame.pose.v
	head.coat = worn
	head.line = kind.line / kind.head_size
	head.jaw = v[BeastPose.JAW]
	head.ear = v[BeastPose.EAR]
	head.eye = v[BeastPose.EYE]
	head.rage = v[BeastPose.RAGE]
	head.place = frame.head
	head.shape()
	return head


## Builds the silhouettes for this pose.
func shape() -> void:
	pass


## Far ear, far horn and the ink of an open jaw.
func paint_back(_pen: BeastPen) -> void:
	pass


func paint_front(_pen: BeastPen) -> void:
	pass


## Near ear, horn and forelock.
func paint_top(_pen: BeastPen) -> void:
	pass


# An almond with the pupil at the front; shut, a curve is left.
func _paint_eye(pen: BeastPen, at: Vector2, turn: float, size: float, iris: Color = BeastCoat.NONE, has_slit: bool = false) -> void:
	const SHUT: float = 0.15
	const DARK := Color("3a1c1c")
	pen.enter(place * Transform2D(turn, Vector2.ONE * size, 0.0, at))
	if eye < SHUT:
		pen.line(PackedVector2Array([Vector2(-3.2, 0.2)]) + BeastCurve.quad(Vector2(-3.2, 0.2), Vector2(0.0, 2.0), Vector2(3.2, 0.2)), BeastPen.INK, 1.3)
	else:
		_paint_open_eye(pen, iris if BeastCoat.has(iris) else DARK, BeastCoat.has(iris), has_slit)
	if rage > 0.3:
		pen.line([Vector2(-3.4, -4.2), Vector2(3.8, -2.2)], BeastPen.INK, 1.7)
	pen.enter(place)


func _paint_open_eye(pen: BeastPen, color: Color, has_pupil: bool, has_slit: bool) -> void:
	var up := -3.0 * eye
	var corner := Vector2(-3.4, 0.3)
	var ball := PackedVector2Array([corner])
	ball.append_array(BeastCurve.quad(corner, Vector2(-1.0, up - 0.6), Vector2(1.6, up * 0.8)))
	ball.append_array(BeastCurve.quad(ball[-1], Vector2(3.4, -0.6), Vector2(3.6, 0.9)))
	ball.append_array(BeastCurve.quad(ball[-1], Vector2(0.6, 2.4 * eye), corner))
	pen.shape(ball, color, line * 0.56)
	pen.clip(ball)
	if has_pupil:
		pen.fill(BeastPen.oval(Vector2(1.0, -0.3), Vector2(0.75, 2.4) if has_slit else Vector2(1.35, 1.7)), BeastPen.INK)
	pen.dot(Vector2(1.9, -1.2), 0.75, WHITE)
	pen.unclip()
	var lid := PackedVector2Array([Vector2(-3.7, 0.3)])
	lid.append_array(BeastCurve.quad(lid[0], Vector2(-1.0, up - 1.0), Vector2(1.8, up * 0.95)))
	lid.append_array(BeastCurve.quad(lid[-1], Vector2(3.4, -0.8), Vector2(3.8, 0.7)))
	pen.line(lid, BeastPen.INK, 1.2)


# Outlined outside only: where it grows out of the head, between `from` and
# `to`, there is a shade instead of a line.
func _paint_ear(pen: BeastPen, points: PackedVector2Array, from: Vector2, to: Vector2, color: Color, shade: Color) -> void:
	pen.shape(points, color, line)
	var start := from.lerp(to, 0.05)
	var end := from.lerp(to, 0.95)
	var across := (end - start).normalized().orthogonal() * line * 1.35
	pen.fill([start + across, end + across, end - across, start - across], color)
	var bow := Vector2(-(to.y - from.y), to.x - from.x) * 0.16
	var middle := from.lerp(to, 0.5)
	pen.fill(PackedVector2Array([start]) + BeastCurve.quad(start, middle + bow * 2.0, end) + BeastCurve.quad(end, middle, start), shade)


# The skull's outline: `before` ends at the muzzle's tip, then back along the
# upper lip to its corner, then `after`.
static func _join_lip(before: String, lip: PackedVector2Array, after: String) -> PackedVector2Array:
	var back := lip.duplicate()
	back.reverse()
	return BeastCurve.trace(before) + back + BeastCurve.trace("M%s %s%s" % [lip[0].x, lip[0].y, after]).slice(1)
