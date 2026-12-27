class_name SideStoutHat
extends RefCounted
## What a stout man wears on his head: a cloth wound round it and knotted
## behind, or the tall cap of a rich man with a gold border and a jade.

const _CLOTH_SIDE := "M9.81-16.4Q10.66-20.8 8.54-22.6Q-.58-21.2-12.66-19.4Q-14.78-16.4-13.51-13.6Q-1.64-14.2 9.81-16.4Z"
const _CLOTH_FRONT := "M-10.38-15.4Q-11.26-19.6-9.15-22.2Q0-24.4 9.15-22.2Q11.26-19.6 10.38-15.4Q0-19-10.38-15.4Z"
const _CLOTH_BACK := "M-10.38-13.6Q-11.26-18.6-9.15-21.6Q0-19.4 9.15-21.6Q11.26-18.6 10.38-13.6Q0-11.4-10.38-13.6Z"
const _CAP_SIDE := "M9.6-18Q11.08-29 1.54-31.6Q-10.12-31.4-13.3-17.4Z"
const _CAP_FULL := "M-10.21-17Q-10.21-30.6 0-31.6Q10.21-30.6 10.21-17Z"
const _BORDER_SIDE := "M10.24-16.2Q11.08-19.2 10.02-20.8Q-.58-19.6-13.3-18.8Q-14.78-16.4-13.93-13.8Q-1.64-14 10.24-16.2Z"
const _BORDER_FRONT := "M-10.74-15.2Q-11.26-18.4-10.38-20.6Q0-23 10.38-20.6Q11.26-18.4 10.74-15.2Q0-18.4-10.74-15.2Z"
const _BORDER_BACK := "M-10.74-13.8Q-11.26-17-10.38-19.4Q0-17 10.38-19.4Q11.26-17 10.74-13.8Q0-11.8-10.74-13.8Z"
const _JADE := Color("7cc7a1")
const _TASSEL := Color("d8452f")


static func paint_cloth(head: SideStoutHead) -> void:
	var color := head.get_color(SidePalette.RIBBON)
	var light := color.lerp(Color.WHITE, 0.3)
	match head.view:
		SideHead.View.FRONT:
			head.put_shaded(_CLOTH_FRONT, color, "M-13-24L-7.4-24L-8.4-10L-13-10Z")
			head.put_light("M-9.33-18.8Q0-21.8 9.33-18.8", light, 0.9)
		SideHead.View.BACK:
			head.put_shaded(_CLOTH_BACK, color, "M-13-24L-7.4-24L-8.4-10L-13-10Z")
			head.put_light("M-9.68-17.4Q0-15.2 9.68-17.4", light, 0.9)
			head.put_piece(SideOutline.read_shape("M0-16Q-5-11-7-6.4Q-3-6.6 0-14Q3-7 6.4-6Q5-11 0-16Z"), color)
			head.put_piece(SideBrush.ellipse(Vector2(0.0, -16.0), Vector2(2.4, 2.0)), color)
		_:
			var by := Vector2(1.0 if head.view == SideHead.View.QUARTER else -0.6, 0.0)
			head.put_shaded(_CLOTH_SIDE, color, "M-15.42-24L-5.88-24L-9.06-10L-15.42-10Z")
			head.put_light("M-11.18-17.2Q-.58-17.4 9.39-19.6", light, 0.9)
			head.put_piece(SideBrush.shifted(SideOutline.read_shape("M-12-17Q-17-16-18-11.6Q-15-11.4-12-14.6Z"), by), color)
			head.put_piece(SideBrush.ellipse(Vector2(-12.0, -16.6) + by, Vector2(2.2, 2.4)), color)


static func paint_cap(head: SideStoutHead) -> void:
	const JADES: Dictionary[SideHead.View, Array] = {
		SideHead.View.SIDE: [Vector2(8.2, -18.6), Vector2(1.4, 1.9)], SideHead.View.QUARTER: [Vector2(6.2, -18.6), Vector2(1.4, 1.9)], SideHead.View.FRONT: [Vector2(0.0, -19.2), Vector2(1.8, 1.9)],
	}
	var color := head.get_color(SidePalette.KNOT)
	var gold := head.get_color(SidePalette.GOLD)
	var light := color.lerp(Color.WHITE, 0.2)
	var is_turned := head.view == SideHead.View.FRONT or head.view == SideHead.View.BACK
	if is_turned:
		head.put_shaded(_CAP_FULL, color, "M-13-34L-4.4-34Q-8-26-7-14L-13-14Z")
		head.put_light("M3.6-29Q7.2-27 7.4-22.6", light, 1.3)
		head.put_shaded(_BORDER_BACK if head.view == SideHead.View.BACK else _BORDER_FRONT, gold, "M-14-24L-7-24L-8-10L-14-10Z")
	else:
		head.put_shaded(_CAP_SIDE, color, "M-15.42-34L-4.82-34Q-9.06-26-8-14L-15.42-14Z")
		head.put_light("M2.6-29.4Q7.27-27 7.48-22", light, 1.3)
		head.put_shaded(_BORDER_SIDE, gold, "M-14-24L-7-24L-8-10L-14-10Z")
	if JADES.has(head.view):
		head.put_piece(SideBrush.ellipse(JADES[head.view][0], JADES[head.view][1]), _JADE)
	head.put_piece(SideBrush.ellipse(Vector2(0.0 if is_turned else -0.6, -32.6), Vector2(1.6, 1.5)), _TASSEL)
