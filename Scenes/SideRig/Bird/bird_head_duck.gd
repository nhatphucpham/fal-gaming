class_name BirdHeadDuck
extends BirdHead
## A duck's round head with its flat bill.
## [codeblock]
## # Made by BirdHead.make for kinds with head_id `duck`.
## [/codeblock]


func get_skull() -> String:
	return "M-4.7 1Q-4.9-3.9-.9-4.4Q2.4-4.4 3.9-2.2Q4.6-.2 3.8 1.9Q2.5 4.1-.7 4.3Q-4.5 4.2-4.7 1"


func paint_front(pen: BeastPen) -> void:
	const CORNER := Vector2(2.8, 1.4)
	_paint_skull(pen, "M-6 2.4Q0 3.2 5 1.2L5 6L-6 6", "M-3.4-1.2Q-2.4-3 0-3.2")
	_paint_lower_beak(pen, "M2.8 1.3L10 1.9Q9.4 3.5 6 3.5Q3.6 3.4 2.8 2.8", CORNER, 9.4, jaw * 0.5)
	var bill := BeastCurve.trace("M3-1.9Q4.6-2 6-.6Q8 .4 10.3.2Q11.6.6 11 1.9Q9 2.5 6.4 2Q4.4 1.5 3.1 1.9Q2.5 0 3-1.9")
	pen.shape(bill, coat.beak, line * 0.8)
	pen.clip(bill)
	pen.fill(BeastPen.oval(Vector2(11.0, 1.1), Vector2(1.1, 0.9)), coat.beak_shade)
	pen.line(BeastCurve.trace("M3.4 1.2Q6.4.9 9.4 1.6"), coat.beak_shade, 0.5)
	pen.unclip()
	pen.line(BeastCurve.trace("M5.2-.1L6.1.3"), BeastPen.INK, 0.55)
	_paint_eye(pen, Vector2(1.5, -0.8))
