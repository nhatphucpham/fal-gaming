class_name SideStoutHat
extends RefCounted
## The headband, on him a cloth wound round the head and knotted behind, or the tall cap of a
## rich man with a gold border and a jade. In the head's own space.

const _CLOTH: Array[String] = [
	"M10.2-17.2Q10.8-21.4 8.8-23Q0-21.4-11.4-19.6Q-13.4-16.4-12.2-13.6Q-1-14.4 10.2-17.2Z",
	"M-11.8-14.4Q-12.8-19-10.4-21.8Q0-24 10.4-21.8Q12.8-19 11.8-14.4Q0-18.8-11.8-14.4Z",
	"M-11.8-13.6Q-12.8-18.6-10.4-21.6Q0-19.4 10.4-21.6Q12.8-18.6 11.8-13.6Q0-11.4-11.8-13.6Z",
]
const _CLOTH_FOLD: Array[String] = ["M-10-17.2Q0-17.6 9.6-20.2", "M-10.6-18Q0-21.4 10.6-18", "M-11-17.4Q0-15.2 11-17.4"]
const _CAP := "M9.6-18Q11-29 2-31.6Q-9-31.4-12-17.4Z"
const _CAP_FULL := "M-11.6-17Q-11.6-30.6 0-31.6Q11.6-30.6 11.6-17Z"
const _BORDER: Array[String] = [
	"M10.8-16.6Q11.4-19.4 10.4-21Q0-19.6-12-18.8Q-13.4-16.4-12.6-13.8Q-1-14 10.8-16.6Z",
	"M-12.2-14.6Q-12.8-17.8-11.8-20Q0-22.4 11.8-20Q12.8-17.8 12.2-14.6Q0-18-12.2-14.6Z",
	"M-12.2-13.8Q-12.8-17-11.8-19.4Q0-17 11.8-19.4Q12.8-17 12.2-13.8Q0-11.8-12.2-13.8Z",
]
const _LINE: float = SideBrush.LINE * 1.9
const _JADE := Color("7cc7a1")
const _TASSEL := Color("d8452f")


static func paint(brush: SideBrush, s: SideSubject) -> void:
	if s.look.hat == SideLook.Hat.RICH_CAP:
		_paint_cap(brush, s)
	elif s.look.has_headband:
		_paint_cloth(brush, s)


static func _get_view(s: SideSubject) -> int:
	return 0 if s.is_side else (2 if s.is_back else 1)


# The shape and its side away from the light.
static func _draw(brush: SideBrush, path: String, color: Color, shade: String) -> void:
	var points := SideOutline.read_shape(path)
	brush.draw(points, color, _LINE)
	if brush.is_plain or shade == "":
		return
	brush.canvas.push_clip(points)
	brush.fill(SideOutline.read_shape(shade), SideStoutTones.deepen(color, 0.32))
	brush.canvas.pop_clip(1)


static func _paint_cloth(brush: SideBrush, s: SideSubject) -> void:
	var color := s.colors[SidePalette.RIBBON]
	var view := _get_view(s)
	_draw(brush, _CLOTH[view], color, "M-14-24L-5-24L-8-10L-14-10Z" if s.is_side else "M-14-24L-8.4-24L-9.6-10L-14-10Z")
	brush.trim(SideOutline.read_shape(_CLOTH_FOLD[view]), color.lerp(Color.WHITE, 0.3), 0.9)
	if s.is_side:
		_draw(brush, "M-12-17Q-17-16-18-11.6Q-15-11.4-12-14.6Z", color, "")
		brush.draw(SideBrush.ellipse(Vector2(-12.0, -16.6), Vector2(2.2, 2.4)), color, _LINE)
	elif s.is_back:
		_draw(brush, "M0-16Q-5-11-7-6.4Q-3-6.6 0-14Q3-7 6.4-6Q5-11 0-16Z", color, "")
		brush.draw(SideBrush.ellipse(Vector2(0.0, -16.0), Vector2(2.4, 2.0)), color, _LINE)


static func _paint_cap(brush: SideBrush, s: SideSubject) -> void:
	var color := s.colors[SidePalette.KNOT]
	_draw(brush, _CAP if s.is_side else _CAP_FULL, color, "M-14-34L-4-34Q-8-26-7-14L-14-14Z" if s.is_side else "M-14-34L-5-34Q-9-26-8-14L-14-14Z")
	brush.trim(SideOutline.read_shape("M3-29.4Q7.4-27 7.6-22" if s.is_side else "M4-29Q8-27 8.4-22.6"), color.lerp(Color.WHITE, 0.2), 1.3)
	_draw(brush, _BORDER[_get_view(s)], s.colors[SidePalette.GOLD], "M-14-24L-8-24L-9-10L-14-10Z")
	if not s.is_back:
		brush.draw(SideBrush.ellipse(Vector2(8.4 if s.is_side else 0.0, -18.7), Vector2(1.3 if s.is_side else 1.8, 1.9)), _JADE, _LINE)
	brush.draw(SideBrush.ellipse(Vector2(-1.0 if s.is_side else 0.0, -32.6), Vector2(1.6, 1.5)), _TASSEL, _LINE)
