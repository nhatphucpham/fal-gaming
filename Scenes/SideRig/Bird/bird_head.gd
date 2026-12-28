class_name BirdHead
extends RefCounted
## A bird's head from the side, painted in its own space: the origin is the
## end of the neck, the beak points to +x. Combs and crests lie behind the
## skull (`paint_back`), which goes over into the neck; the rest comes last.
## [codeblock]
## var head := BirdHead.make(frame, coat, wattle_turn)
## head.paint_front(pen)
## [/codeblock]

const _HOLE := BeastMouth.HOLE
const _SHUT_EYE: float = 0.2

var skull: PackedVector2Array
## Ink width, half of what is drawn.
var line: float
var coat: BirdCoat
var jaw: float
var eye: float
## How far comb, wattles and crest swing, in radians.
var swing: float


static func make(frame: BirdFrame, worn: BirdCoat, turn: float) -> BirdHead:
	var head: BirdHead
	match frame.kind.head_id:
		&"chicken":
			head = BirdHeadChicken.new()
		&"duck":
			head = BirdHeadDuck.new()
		_:
			head = BirdHeadHeron.new()
	head.coat = worn
	head.line = frame.kind.line / frame.kind.get_head_scale()
	head.jaw = frame.pose.v[BirdPose.JAW]
	head.eye = frame.pose.v[BirdPose.EYE]
	head.swing = turn
	head.skull = BeastCurve.trace(head.get_skull())
	return head


func get_skull() -> String:
	assert(false, "BirdHead: get_skull is not overridden")
	return ""


## Comb and crest.
func paint_back(_pen: BeastPen) -> void:
	pass


func paint_front(_pen: BeastPen) -> void:
	pass


func _paint_skull(pen: BeastPen, shadow: String, shine: String) -> void:
	pen.fill(skull, coat.head)
	pen.clip(skull)
	pen.fill(BeastCurve.trace(shadow), coat.head_shade)
	if BeastCoat.has(coat.shine) and shine != "":
		pen.line(BeastCurve.trace(shine), coat.shine, 0.9)
	pen.unclip()


# The lower half of the beak turns round its corner; between the halves the
# inside of the mouth shows, hollow in the middle.
func _paint_lower_beak(pen: BeastPen, lower: String, corner: Vector2, tip_x: float, turn: float) -> void:
	const SHUT: float = 0.04
	if turn >= SHUT:
		var tip := Vector2(tip_x, corner.y + 0.3)
		var low_tip := corner + (tip - corner).rotated(turn)
		pen.shape([corner, tip, tip.lerp(low_tip, 0.5).lerp(corner, 0.35), low_tip], _HOLE, line * 0.7)
	pen.shape(BeastCurve.turned(BeastCurve.trace(lower), turn, corner), coat.beak_shade, line * 0.7)


func _paint_eye(pen: BeastPen, at: Vector2) -> void:
	if eye < _SHUT_EYE:
		pen.line(PackedVector2Array([at - Vector2(1.2, 0.0)]) + BeastCurve.quad(at - Vector2(1.2, 0.0), at + Vector2(0.0, 0.9), at + Vector2(1.2, 0.0)), BeastPen.INK, 0.85)
		return
	pen.shape(BeastPen.oval(at, Vector2(1.25, 1.25)), coat.eye, 0.45)
	pen.dot(at + Vector2(0.15, 0.0), 0.74, BeastPen.INK)
	pen.dot(at + Vector2(0.45, -0.42), 0.34, Color.WHITE)
	var from := at + Vector2(-1.4, -0.7)
	pen.line(PackedVector2Array([from]) + BeastCurve.quad(from, at + Vector2(0.0, -1.9), at + Vector2(1.4, -0.8)), BeastPen.INK, 0.45)
