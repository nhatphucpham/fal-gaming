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
## Cast on the upper lip.
const _UNDER_NOSE := "M-1.5-7.4Q0-6.8 1-7.2Q.3-6.1-.9-6.1Z"
## Between brow and lid, deepest beside the nose.
const _SOCKET := "M1-13.8Q3-14.6 5-14.4Q6.6-14 7.4-12.6Q5.6-13.6 4.2-13.4Q2.4-12.9 1.8-10.9Q1.1-12.2 1-13.8Z"
const _SIDE_SOCKET := "M9.4-14Q7.4-14.8 5-13.8Q7-13.6 8-12.6Q8.6-11.9 9-10.8Q9.4-12.2 9.4-14Z"
const _BRIDGE: Dictionary[SideHead.View, String] = {
	SideHead.View.SIDE: "M9.2-12.2L10.9-9.1", SideHead.View.QUARTER: "M7.1-12.4Q7.1-11 7.7-9.4", SideHead.View.FRONT: "M.3-12.8Q.2-10.6 .3-8.7",
}

var _brush: SideBrush
var _dark: Color
var _light: Color
var _depth: float


func _init(brush: SideBrush, colors: PackedColorArray, depth: float) -> void:
	_brush = brush
	_dark = colors[SidePalette.SKIN_DARK]
	_light = colors[SidePalette.SKIN_LIGHT]
	_depth = depth


## Inside the face's outline, under eyes, nose and mouth, all of it soft.
func paint(view: SideHead.View, skull: SideSkull) -> void:
	const CHEEK: float = 0.85
	const SOCKET: float = 0.35
	const LIP: float = 0.8
	match view:
		SideHead.View.SIDE:
			_fade(_read(_CHEEK[view], skull, view), Vector2(-1.0, -2.0), Vector2(5.6, -6.6), CHEEK)
			_fade(_read(_SIDE_SOCKET, skull, view), Vector2(7.0, -13.6), Vector2(9.4, -12.6), SOCKET)
		SideHead.View.QUARTER:
			_fade(_read(_CHEEK[view], skull, view), Vector2(-3.6, -3.0), Vector2(2.6, -6.4), CHEEK)
			for side: float in [-0.92, 0.42]:
				_fade(Transform2D(0.0, Vector2(side, 1.0), 0.0, Vector2(6.35, 0.0)) * SideOutline.read_shape(_SOCKET), Vector2(6.35 + side * 5.0, -13.4), Vector2(6.35 + side * 1.1, -12.6), SOCKET)
			_fade(Transform2D(0.0, Vector2(0.9, 1.0), 0.0, Vector2(6.0, 0.0)) * SideOutline.read_shape(_UNDER_NOSE), Vector2(6.0, -7.2), Vector2(6.0, -6.0), LIP)
		_:
			_fade(_read(_CHEEK[view], skull, view), Vector2(-8.6, -5.6), Vector2(-3.4, -7.0), CHEEK)
			_fade(_read(_HOLLOW, skull, view), Vector2(8.4, -5.0), Vector2(4.8, -6.0), CHEEK * 0.6)
			for side: float in [-1.0, 1.0]:
				_fade(Transform2D(0.0, Vector2(side, 1.0), 0.0, Vector2.ZERO) * SideOutline.read_shape(_SOCKET), Vector2(side * 5.0, -13.4), Vector2(side * 1.1, -12.6), SOCKET)
			_fade(SideOutline.read_shape(_UNDER_NOSE), Vector2(0.0, -7.2), Vector2(0.0, -6.0), LIP)
	_brush.trim(_read(_BRIDGE[view], skull, view), Color(_light, minf(0.9 * _depth, 1.0)), 0.75)


func _fade(points: PackedVector2Array, from: Vector2, to: Vector2, share: float) -> void:
	_brush.fill_faded(points, from, to, Color(_dark, minf(share * _depth, 1.0)), Color(_dark, 0.0))


static func _read(path: String, skull: SideSkull, view: SideHead.View) -> PackedVector2Array:
	match view:
		SideHead.View.SIDE:
			return SideOutline.read_bent(path, skull.bend_side)[0]
		SideHead.View.FRONT:
			return SideOutline.read_bent(path, skull.bend_front)[0]
	return SideOutline.read_shape(path)
