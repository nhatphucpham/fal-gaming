class_name SideRelief
extends RefCounted
## The planes of one person's face: soft shade where it turns away from the
## light above ahead, a little light down the nose. All of it is the skin's own
## colors, so it goes with any skin and any light a scene has.
## [codeblock]
## SideRelief.new(brush, colors, visage.relief).paint(view, skull)
## [/codeblock]

## Seen from the front, on the side away from the light; then half turned
## and in profile.
const _CHEEK: Dictionary[SideHead.View, String] = {
	SideHead.View.SIDE: "M-2.4-8.4Q1-8 3.6-6.8Q5.6-5.8 6-4.4Q5.2-2.8 5.4-.6L-3-3Z",
	SideHead.View.QUARTER: "M-5-10Q-3-8.6-.6-7.6Q1.8-6.4 2.8-4.4Q3-2.6 3.4-.8L-4-3Z",
	SideHead.View.FRONT: "M-9.4-17Q-7.5-14-7.3-10.6Q-7.1-8.4-5.4-7Q-4.2-5.6-3.6-3.9Q-2.6-2.2-1.6-.4L-9 0Z",
}
## The hollow of the other cheek, much fainter.
const _HOLLOW := "M8.6-9Q7-7.6 5.2-5.9Q5.4-4.6 4.8-3.2L8.6-4Z"
const _NOSE: Dictionary[SideHead.View, String] = {
	SideHead.View.SIDE: "M11.8-8.1Q10.6-8.1 9.9-8.6Q8.9-8.6 8.8-7.5Q9.6-7 10.3-7.1Z",
	SideHead.View.QUARTER: "M6-13.2Q6.3-11.2 5.9-9.6Q4.9-8.6 5-7.5Q5.8-7 6.3-7.3Q6.1-9 6.7-10.4Q6.5-12 6.6-13.4Z",
	SideHead.View.FRONT: "M-1-13.2Q-.8-11.2-1.1-9.6Q-1.9-8.7-1.8-7.6Q-1-7-.4-7.3Q-.8-9-.4-10.8Q-.3-12.2-.5-13.4Z",
}
## Cast on the upper lip, and the dip under the lower one.
const _UNDER_NOSE := "M-1.5-7.4Q0-6.8 1-7.2Q.3-6.1-.9-6.1Z"
const _UNDER_LIP := "M-1.4-3.4Q0-2.9 1.4-3.4Q.7-2.4 0-2.4Q-.7-2.4-1.4-3.4Z"
const _SIDE_LIP := "M10.2-4Q9.2-3.9 8.4-3.3Q9-2.6 9.4-2.5Z"
## Between brow and lid, deepest beside the nose.
const _SOCKET := "M1-13.8Q3-14.6 5-14.4Q6.6-14 7.4-12.6Q5.6-13.6 4.2-13.4Q2.4-12.9 1.8-10.9Q1.1-12.2 1-13.8Z"
const _SIDE_SOCKET := "M9.4-14Q7.4-14.8 5-13.8Q7-13.6 8-12.6Q8.6-11.9 9-10.8Q9.4-12.2 9.4-14Z"
const _BRIDGE: Dictionary[SideHead.View, String] = {
	SideHead.View.SIDE: "M9.2-12.2L10.9-9.1", SideHead.View.QUARTER: "M7.1-12.4Q7.1-11 7.7-9.4", SideHead.View.FRONT: "M.3-12.8Q.2-10.6 .3-8.7",
}

var _brush: SideBrush
var _skin: Color
var _dark: Color
var _light: Color
var _depth: float


func _init(brush: SideBrush, colors: PackedColorArray, depth: float) -> void:
	_brush = brush
	_dark = colors[SidePalette.SKIN_DARK]
	_light = colors[SidePalette.SKIN_LIGHT]
	_depth = depth


## Inside the face's outline, under eyes, nose and mouth.
func paint(view: SideHead.View, skull: SideSkull) -> void:
	const CHEEK: float = 0.42
	const SOCKET: float = 0.4
	const NOSE: float = 0.5
	const LIP: float = 0.5
	_fill(_CHEEK[view], skull, view, CHEEK)
	_fill(_NOSE[view], skull, view, NOSE)
	match view:
		SideHead.View.SIDE:
			_fill(_SIDE_SOCKET, skull, view, SOCKET)
			_fill(_SIDE_LIP, skull, view, LIP)
		SideHead.View.QUARTER:
			_place(_SOCKET, Transform2D(0.0, Vector2(-0.92, 1.0), 0.0, Vector2(6.4, 0.0)), SOCKET)
			_place(_SOCKET, Transform2D(0.0, Vector2(0.42, 1.0), 0.0, Vector2(6.3, 0.0)), SOCKET)
			_place(_UNDER_NOSE, Transform2D(0.0, Vector2(0.9, 1.0), 0.0, Vector2(6.0, 0.0)), LIP)
			_place(_UNDER_LIP, Transform2D(0.0, Vector2(0.9, 1.0), 0.0, Vector2(6.0, 0.0)), LIP)
		_:
			_fill(_HOLLOW, skull, view, CHEEK * 0.6)
			_place(_SOCKET, Transform2D(), SOCKET)
			_place(_SOCKET, Transform2D(0.0, Vector2(-1.0, 1.0), 0.0, Vector2.ZERO), SOCKET)
			_place(_UNDER_NOSE, Transform2D(), LIP)
			_place(_UNDER_LIP, Transform2D(), LIP)
	_brush.trim(_read(_BRIDGE[view], skull, view), Color(_light, minf(0.9 * _depth, 1.0)), 0.75)


func _fill(path: String, skull: SideSkull, view: SideHead.View, share: float) -> void:
	_brush.fill(_read(path, skull, view), Color(_dark, minf(share * _depth, 1.0)))


func _place(path: String, place: Transform2D, share: float) -> void:
	_brush.fill(place * SideOutline.read_shape(path), Color(_dark, minf(share * _depth, 1.0)))


static func _read(path: String, skull: SideSkull, view: SideHead.View) -> PackedVector2Array:
	match view:
		SideHead.View.SIDE:
			return SideOutline.read_bent(path, skull.bend_side)[0]
		SideHead.View.FRONT:
			return SideOutline.read_bent(path, skull.bend_front)[0]
	return SideOutline.read_shape(path)
