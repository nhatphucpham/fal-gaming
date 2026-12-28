class_name SidePainter
extends RefCounted
## Paints one moment of a side-view figure back to front on a ShapeCanvas.
## [codeblock]
## var painter := SidePainter.new()
## painter.paint(motion.frame, motion.strands.points, look, face)
## painter.canvas.commit(get_canvas_item())
## [/codeblock]

var canvas: ShapeCanvas:
	get:
		return _brush.canvas
	set(value):
		_brush.canvas = value
## Where the whole figure stands on its canvas.
var base := Transform2D()

var _brush := SideBrush.new()


## With `ghost_age` 0 or more it paints an afterimage in few pale colours,
## `ahead` rig units from the figure.
func paint(frame: SideFrame, strands: Array[PackedVector2Array], look: SideLook, face: SideFace, ghost_age: int = -1, ahead: float = 0.0) -> void:
	var is_plain := ghost_age >= 0
	_brush.place = base * Transform2D(0.0, Vector2(ahead, 0.0))
	canvas.transform = _brush.place
	_brush.is_plain = is_plain
	var subject := SideSubject.new(frame, strands, look, face, look.get_faded(ghost_age) if is_plain else look.palette, is_plain)
	if not is_plain:
		SideLight.paint_glow(canvas, subject)
	if frame.is_weapon_free:
		SideSpearPainter.paint(_brush, subject)
	SideProps.paint_behind(_brush, subject)
	SideLoadPainter.paint(_brush, subject, SideLoadPainter.Place.BEHIND)
	SideDress.get_dress(look.outfit).paint(_brush, subject)
	SideArmorPainter.paint_shoulders(_brush, subject)
	SideLoadPainter.paint(_brush, subject, SideLoadPainter.Place.AHEAD)
	SideProps.paint_front(_brush, subject)
	if not is_plain:
		SideLight.paint_front(canvas, subject)
