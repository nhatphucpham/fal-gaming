class_name SideElderHat
extends RefCounted
## What the old wear on their heads: a turban of many turns, or a kerchief
## with a beak over the forehead that hides the ears and is tied at the nape.

const _TURBAN_FOLDS: float = 0.8
## Outline and folds, by view; the half-turned head bends those of the side.
const _TURBAN: Dictionary[SideHead.View, Array] = {
	SideHead.View.SIDE: ["M11.6-17.6Q12.6-21.6 9.6-24.6Q2-28.6-7.6-25.6Q-14.2-21.6-14.4-15.4Q-14-12.4-11.6-12.6Q-8-17.6-1-18.8Q6-19.6 11.6-17.6Z", "M11.4-20Q2-23.4-6-20.4Q-11-18-12.6-13.4M10.4-22.8Q2-26-6.6-22.8Q-11.4-20.4-13-15.6"],
	SideHead.View.FRONT: ["M-11.16-15.6Q-12.46-21-9.3-24.4Q0-28.8 9.3-24.4Q12.46-21 11.16-15.6Q5.58-19.4 0-20.4Q-5.58-19.4-11.16-15.6Z", "M-12.4-18Q-5-22 0-22.6Q5-22 12.4-18M-11-21.4Q-5-24.4 0-24.9Q5-24.4 11-21.4M0-20.4L0-27"],
	SideHead.View.BACK: ["M-11.16-13Q-12.65-20-9.3-24Q0-29 9.3-24Q12.65-20 11.16-13Q0-9.6-11.16-13Z", "M-13-17Q0-13.6 13-17M-12-20.6Q0-17.4 12-20.6"],
}
const _KERCHIEF: Dictionary[SideHead.View, Array] = {
	SideHead.View.SIDE: ["M10.6-17Q10-25.4 .4-26Q-12.2-25.8-14.4-15.4Q-14.8-6.6-10.6-2Q-6 1.8-1.4 .4Q.6-2.4 .4-7Q1-12.6 4.8-15.8Q7.6-17.8 10.6-17Z", "M9.6-20.4Q3.4-21.4-1-16Q-4-11-3.6-3M2.6-24Q-6-21.6-9.6-7"],
	SideHead.View.FRONT: ["M0-27.2Q-11.9-27-12.28-14Q-12.09-5-8-1Q-5.58 .6-3.16 .8Q-8.74-4-9.02-10.4Q-6.32-15.4 0-18.2Q6.32-15.4 9.02-10.4Q8.74-4 3.16 .8Q5.58 .6 8-1Q12.09-5 12.28-14Q11.9-27 0-27.2Z", "M0-27L0-19M-5-25Q-11-20-11.4-10M5-25Q11-20 11.4-10"],
	SideHead.View.BACK: ["M0-27.2Q-11.9-27-12.28-14Q-12.09-5-8.37-1.6Q0 1.8 8.37-1.6Q12.09-5 12.28-14Q11.9-27 0-27.2Z", "M-5-25Q-11-20-11.4-10M5-25Q11-20 11.4-10"],
}
## The kerchief's two ends.
const _ENDS: Dictionary[SideHead.View, Array] = {
	SideHead.View.SIDE: ["M-10-5Q-17-5.4-18.6 .4Q-13.6 1.4-9.4-1.8Z", "M-10-4Q-14.6 1-13.4 7Q-9 3-8-2Z"],
	SideHead.View.QUARTER: ["M-8.6-5Q-14.6-5.4-16.2 .4Q-11.8 1.4-8-1.8Z", "M-10-4Q-14.6 1-13.4 7Q-9 3-8-2Z"],
	SideHead.View.BACK: ["M0-4Q-8-2-9 5Q-3 4 1-1Z", "M0-4Q8-2 8 7Q2 5-1-1Z"],
}


static func paint_turban(head: SideHead, brush: SideBrush, s: SideSubject) -> void:
	_paint_cloth(head, brush, s, _TURBAN, _TURBAN_FOLDS)


static func paint_kerchief(head: SideHead, brush: SideBrush, s: SideSubject) -> void:
	var color := s.colors[SidePalette.HAT]
	if head.view != SideHead.View.BACK:
		_paint_ends(head, brush, color)
	_paint_cloth(head, brush, s, _KERCHIEF, 0.9)
	if head.view == SideHead.View.BACK:
		_paint_ends(head, brush, color)
		brush.draw(SideBrush.ellipse(Vector2(0.0, -3.4), Vector2(2.4, 2.0)), color, SideHead.OUTLINE)


static func _paint_ends(head: SideHead, brush: SideBrush, color: Color) -> void:
	for path: String in _ENDS.get(head.view, []):
		brush.draw(SideOutline.read_shape(path), color, SideHead.OUTLINE)


static func _paint_cloth(head: SideHead, brush: SideBrush, s: SideSubject, cloth: Dictionary[SideHead.View, Array], width: float) -> void:
	var paths: Array = cloth[SideHead.View.SIDE if head.view == SideHead.View.QUARTER else head.view]
	var outline: PackedVector2Array = head.turn_path(paths[0])[0]
	brush.draw(outline, s.colors[SidePalette.HAT], SideHead.OUTLINE)
	if s.is_plain:
		return
	brush.canvas.push_clip(outline)
	for fold: PackedVector2Array in head.turn_path(paths[1]):
		brush.trim(fold, s.colors[SidePalette.HAT_LIGHT], width)
	brush.canvas.pop_clip(1)
