class_name PropPack
extends RefCounted
## A prop that came as a file (.falasset) instead of as code: its names, its
## size, its drawing from each side and how it is held. PropPackReader makes
## one of a file's text, PropPackShelf puts it into the store.
## [codeblock]
## var pack := PropPackReader.read(text).pack
## pack.enter_store()
## [/codeblock]

## The ways a prop on the stage is seen; every pack has the first.
const SIDE: StringName = &"side"
const ABOVE: StringName = &"above"
const STANDING: Array[StringName] = [SIDE, &"quarter", &"front", &"behind", ABOVE]
## A colour of the main one's shades goes this way.
const SHADE := Color("1a1026")


enum Kind { FILL, GRADIENT, LINE, INK, CLIP, UNCLIP, SWING, SPIN }


## One step of a drawing.
class Stroke:
	extends RefCounted
	var kind: Kind
	var points: PackedVector2Array
	var colors: Array[Tint] = []
	var width: float = 0.0
	var is_closed: bool = false
	## Of a gradient.
	var from: Vector2
	var to: Vector2
	var offsets: PackedFloat32Array
	## What swings or spins, round where, how far (degrees) and how long one
	## time to and fro or round takes.
	var parts: Array[Stroke] = []
	var pivot: Vector2
	var degrees: float = 0.0
	var seconds: float = 1.0


## A colour of a drawing: as it is, or the main colour, darker (below 0) or
## lighter by a share.
class Tint:
	extends RefCounted
	var color: Color
	var is_main: bool = false
	var shift: float = 0.0

	func get_color(main: Color) -> Color:
		if not is_main:
			return color
		return main.lerp(SHADE, -shift) if shift < 0.0 else main.lerp(Color.WHITE, shift)


## The thing from one side: one drawing, or one for each stage of its opening.
class View:
	extends RefCounted
	var frames: Array[Array] = []
	## What lies over the hand that holds it.
	var over: Array[Stroke] = []


var id: StringName
## In small letters, the usual one first.
var names: PackedStringArray
var size: Vector2
## Where something put on it stands.
var top: float = 0.0
var main_color: Color
## Other colours it was made to look good in.
var colors: PackedColorArray
var views: Dictionary[StringName, View] = {}
## By how far its holder is turned to us, in degrees; the same from above.
var held: Dictionary[int, View] = {}
var held_above: Dictionary[int, View] = {}
## `hold.hand`, `hold.hug`, or empty for what nobody carries.
var hold_id: StringName = &""
var grip: Vector2
## SideHold's two, for everybody and by build (SideHold.BUILDS).
var holds: Dictionary[StringName, Array] = {}
## Of its opening, 0 for what does not open.
var open_seconds: float = 0.0
## Swings or spins by itself.
var is_restless: bool = false
var glow := Color(0, 0, 0, 0)
var glow_at: Vector2
var glow_radius: float = 0.0
## The file as it came, to be kept.
var text: String


## Now the store has it under its id, in the place of any other.
func enter_store() -> void:
	var row := PropCatalog.Row.new(paint, size)
	row.top = top
	row.pack = self
	row.is_restless = is_restless
	row.open_seconds = open_seconds
	if hold_id != &"":
		row.carried(hold_id, grip)
	if glow_radius > 0.0:
		row.lit(glow, glow_at, glow_radius)
	PropCatalog.put_row(id, row)
	for build: StringName in SideHold.BUILDS:
		SideHold.put_hold(id, build, holds.get(build, []))


func leave_store() -> void:
	PropCatalog.erase_row(id)
	for build: StringName in SideHold.BUILDS:
		SideHold.put_hold(id, build, [])


func paint(brush: SideBrush, look: PropLook) -> void:
	var view := _find_view(look)
	var before := brush.canvas.transform
	if look.is_mirrored and not look.is_held:
		brush.canvas.transform = before * Transform2D(0.0, Vector2(-1.0, 1.0), 0.0, Vector2.ZERO)
	var main := look.get_color(main_color)
	if look.is_over:
		_paint_strokes(brush.canvas, view.over, main, look.seconds)
	else:
		_paint_strokes(brush.canvas, view.frames[roundi(look.opening * (view.frames.size() - 1))], main, look.seconds)
		# In nobody's hands there is nothing to be over.
		if not look.is_held:
			_paint_strokes(brush.canvas, view.over, main, look.seconds)
	brush.canvas.transform = before


func _find_view(look: PropLook) -> View:
	if look.is_held:
		var turned := held_above if look.seen == ABOVE and not held_above.is_empty() else held
		if not turned.is_empty():
			var nearest: int = turned.keys()[0]
			for aim: int in turned:
				if absf(aim - look.aim) < absf(nearest - look.aim):
					nearest = aim
			return turned[nearest]
	return views.get(look.seen, views[SIDE])


static func _paint_strokes(canvas: ShapeCanvas, strokes: Array, main: Color, seconds: float) -> void:
	var clips := 0
	for stroke: Stroke in strokes:
		match stroke.kind:
			Kind.FILL:
				canvas.fill(stroke.points, stroke.colors[0].get_color(main))
			Kind.GRADIENT:
				var shades := PackedColorArray()
				for tint: Tint in stroke.colors:
					shades.append(tint.get_color(main))
				canvas.fill_gradient(stroke.points, stroke.from, stroke.to, stroke.offsets, shades)
			Kind.LINE:
				var color: Color = stroke.colors[0].get_color(main)
				canvas.stroke(stroke.points, stroke.is_closed, color, SideLine.line(color, stroke.width))
			Kind.INK:
				canvas.stroke_behind(stroke.points, SideBrush.INK, SideLine.outline(stroke.width))
			Kind.CLIP:
				canvas.push_clip(stroke.points)
				clips += 1
			Kind.UNCLIP:
				canvas.pop_clip(1)
				clips -= 1
			Kind.SWING, Kind.SPIN:
				_paint_moving(canvas, stroke, main, seconds)
	assert(clips == 0, "Props: a drawing leaves %d clips open" % clips)


static func _paint_moving(canvas: ShapeCanvas, stroke: Stroke, main: Color, seconds: float) -> void:
	var share := seconds / stroke.seconds
	var turn := sin(share * TAU) * deg_to_rad(stroke.degrees) if stroke.kind == Kind.SWING else share * TAU
	var before := canvas.transform
	canvas.transform = before * Transform2D(turn, stroke.pivot).translated_local(-stroke.pivot)
	_paint_strokes(canvas, stroke.parts, main, seconds)
	canvas.transform = before
