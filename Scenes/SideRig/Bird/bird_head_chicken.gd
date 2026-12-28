class_name BirdHeadChicken
extends BirdHead
## Cock and hen: a red face with comb, wattle and a pale ear lobe.
## [codeblock]
## # Made by BirdHead.make for kinds with head_id `chicken`.
## [/codeblock]

const _WATTLE_AT := Vector2(2.4, 2.0)


func get_skull() -> String:
	return "M-4.1 1.6Q-4.7-3.4-.6-4.1Q3-4 4-1.3Q4.3 1.4 2.8 2.9Q.4 4.4-2.6 4.2Q-4 3.6-4.1 1.6"


func paint_back(pen: BeastPen) -> void:
	var is_big := coat.has_big_comb
	var comb := BeastCurve.trace(
		"M-4.4.2Q-8.2-1.6-7.6-4.4Q-6.2-3.8-5.6-4Q-7-7.4-4.6-9Q-3.8-6.8-2.9-6.8Q-3-10.4-.5-11.4Q.1-8.2.9-7.7Q2-10.4 4.2-9.9Q3.6-7 4.3-6Q5.9-7 6.5-5Q5.8-2.6 3.4-1.8" if is_big
		else "M-2.6-2Q-3.6-4.6-1.9-5.6Q-1.3-4.7-.8-4.8Q-.6-6.6.9-6.6Q1.3-5.2 1.8-5.1Q2.8-6.2 3.8-5Q4-3.2 3-2")
	pen.shape(comb, coat.red, line * 0.85)
	pen.clip(comb)
	pen.fill(BeastCurve.trace("M-7.6-1.2Q-3-4.8 1-5Q4-5 6.4-3.6L4-1L-4 1" if is_big else "M-4-3Q0-4.6 4-3.6L4-1L-4-1"), coat.red_shade)
	if is_big:
		for shine: String in ["M-4.7-7Q-4.2-5.4-3.4-4.6", "M-1-9.4Q-.8-7-.2-5.8", "M3.4-8.6Q2.6-7 2.6-5.6"]:
			pen.line(BeastCurve.trace(shine), coat.red_light, 0.5)
	pen.unclip()


func paint_front(pen: BeastPen) -> void:
	const CORNER := Vector2(3.0, 1.0)
	var is_big := coat.has_big_comb
	_paint_skull(pen, "M-6 2.4Q0 3.2 5 1.2L5 6L-6 6", "M-2.9-1.4Q-2-2.9-.2-3.1")
	pen.fill(BeastCurve.trace("M-.4-2.2Q2.4-3.4 4.1-1.4Q4.4 1.6 2.6 2.8Q.2 3.4-.8 1.2Q-1.2-.8-.4-2.2" if is_big else "M.2-2Q2.4-2.8 3.9-1Q4 1.2 2.4 2Q.4 2.2-.2.6Q-.5-1 .2-2"), coat.red)
	pen.shape(BeastCurve.trace("M-3 .6Q-1.4.2-1.3 2Q-1.6 4-2.8 3.9Q-3.8 2.4-3 .6" if is_big else "M-2.4 1Q-1.4.8-1.3 2Q-1.6 3-2.3 2.9Q-3 2-2.4 1"), coat.lobe, 0.35)
	var wattle := "M.9 2.2Q3.4 1.5 3.6 3.4Q4 7.2 2.2 8.4Q.2 7.6.3 4.4" if is_big else "M1.5 2Q3 1.6 3.1 3Q3.1 4.6 2.1 5Q1.1 4.4 1.5 2"
	pen.shape(BeastCurve.turned(BeastCurve.trace(wattle), swing, _WATTLE_AT), coat.red, line * 0.8)
	if is_big:
		pen.line(BeastCurve.turned(BeastCurve.trace("M1.5 4.4Q1.4 6 2 7.2"), swing, _WATTLE_AT), coat.red_shade, 0.7)
	_paint_lower_beak(pen, "M2.9.8L7.3 1.2Q6 2.6 3.2 2.5", CORNER, 7.9, jaw * 0.62)
	pen.shape(BeastCurve.trace("M3.1-1.5Q5.9-1.7 7.7.2Q8.2.9 8 1.8Q7 1.1 3 1.1"), coat.beak, line * 0.8)
	pen.line(BeastCurve.trace("M3.8-.85Q5.6-1 6.8-.1"), coat.beak_light, 0.5)
	pen.line(BeastCurve.trace("M4.6 0L5.5.1"), BeastPen.INK, 0.5)
	_paint_eye(pen, Vector2(1.5, -0.8))
