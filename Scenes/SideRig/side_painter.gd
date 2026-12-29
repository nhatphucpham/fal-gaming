class_name SidePainter
extends RefCounted
## Paints one moment of a side-view figure back to front on a ShapeCanvas.
## [codeblock]
## var painter := SidePainter.new()
## painter.paint(motion.frame, motion.strands.points, look, face)
## painter.canvas.commit(get_canvas_item())
## [/codeblock]

var brush := SideBrush.new()
var canvas: ShapeCanvas:
	get:
		return brush.canvas
	set(value):
		brush.canvas = value
## A prop it carries, or null; afterimages do without.
var carried: SideCarried
## What it sits at that is not its own, or null.
var seat: SidePlace
## Where the whole figure stands on its canvas.
var base := Transform2D()


## With `ghost_age` 0 or more it paints an afterimage in few pale colours,
## `ahead` rig units from the figure.
func paint(frame: SideFrame, strands: Array[PackedVector2Array], look: SideLook, face: SideFace, ghost_age: int = -1, ahead: float = 0.0) -> void:
	var is_plain := ghost_age >= 0
	brush.place = base * Transform2D(0.0, Vector2(ahead, 0.0))
	canvas.transform = brush.place
	brush.is_plain = is_plain
	var subject := SideSubject.new(frame, strands, look, face, look.get_faded(ghost_age) if is_plain else look.palette, is_plain)
	if not is_plain:
		subject.carried = carried
		subject.seat = seat
		SideLight.paint_glow(canvas, subject)
	if frame.is_weapon_free:
		SideSpearPainter.paint(brush, subject)
	SideProps.paint_behind(brush, subject)
	SideLoadPainter.paint(brush, subject, SideLoadPainter.Place.BEHIND)
	SideDress.get_dress(look.outfit).paint(brush, subject)
	SideArmorPainter.paint_shoulders(brush, subject)
	SideLoadPainter.paint(brush, subject, SideLoadPainter.Place.AHEAD)
	SideProps.paint_front(brush, subject)
	if not is_plain:
		SideLight.paint_front(canvas, subject)
		if carried != null:
			carried.paint_glow(brush, subject)
