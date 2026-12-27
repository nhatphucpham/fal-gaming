class_name SideHeadband
extends RefCounted
## A band of cloth round any head. Tied behind; its two ends hang on their
## own (SideCords).
## [codeblock]
## SideHeadband.paint(head)
## [/codeblock]

const _FRONT := "M-9.4-15.8Q0-18.2 9.4-15.8"
const _BACK := "M-9.6-15.4Q0-12.4 9.6-15.4"
const _SIDE := "M-12.8-14.6Q0-15.4 9.4-17.6"


static func paint(head: SideHead) -> void:
	var ribbon := head.get_color(SidePalette.RIBBON)
	match head.view:
		SideHead.View.FRONT:
			_paint_band(head, _FRONT, ribbon)
		SideHead.View.BACK:
			_paint_band(head, _BACK, ribbon)
			head.put_piece(SideBrush.ellipse(Vector2(0.0, -13.8), Vector2(2.3, 1.9)), ribbon)
		_:
			_paint_band(head, _SIDE, ribbon)
			var knot := Vector2(-13.0, -14.4)
			head.put_piece(SideBrush.ellipse(SideSkull.side_to_quarter(knot) if head.view == SideHead.View.QUARTER else knot, Vector2(2.0, 2.2), 0.2), ribbon)


static func _paint_band(head: SideHead, path: String, ribbon: Color) -> void:
	for part: PackedVector2Array in head.turn_path(path):
		head.put_line(part, SidePalette.INK, 4.6)
		head.put_line(part, ribbon, 2.7)
