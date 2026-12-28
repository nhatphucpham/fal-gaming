class_name SideFigure
extends Node2D
## Shows a SideMotion on screen: ground shade, afterimages, the figure,
## speed lines and the sword's trail, all as one triangle array. It paints
## only when told to (`refresh`), so its owner decides how often. The origin
## is between the feet, the figure about 100 tall, looking right.
## [codeblock]
## var figure := SideFigure.new(SideLook.new(SideLook.Outfit.ROBE, SideLook.Weapon.SWORD))
## add_child(figure)
## figure.motion.play(&"clip.combo")
## figure.refresh()
## [/codeblock]

const SHADE := Color(0.05, 0.05, 0.1, 0.28)
## In screen pixels: the soft edge, and how far a curve may stray.
const FEATHER_PX: float = 1.0
const STRAY_PX: float = 0.36
## Afterimages are pale and gone in a blink: coarser.
const AFTERIMAGE_STRAY_PX: float = 0.7

var motion: SideMotion
var look: SideLook
var face := SideFace.new()

var _painter := SidePainter.new()
## How many pixels a unit has where it will be shown; 0 to ask the screen.
var _asked_pixels: float = 0.0


func _init(worn: SideLook) -> void:
	look = worn
	motion = SideMotion.new(worn)


## Paints the motion's present moment on the next frame.
func refresh() -> void:
	queue_redraw()


func get_triangle_count() -> int:
	return _painter.canvas.get_triangle_count()


func _draw() -> void:
	record()
	_painter.canvas.commit(get_canvas_item())


## The motion's present moment as a mesh, to be shown many times: for people
## too far away to be painted afresh. `pixels` a unit of it will have.
func make_mesh(pixels: float) -> ArrayMesh:
	_asked_pixels = pixels
	record()
	_asked_pixels = 0.0
	return _painter.canvas.make_mesh()


## Fills the canvas without showing it.
func record() -> void:
	var canvas := _painter.canvas
	canvas.clear()
	face.is_mirrored = scale.x < 0.0
	var pixel := 1.0 / maxf(_get_pixels_per_unit(), 0.01)
	canvas.feather = FEATHER_PX * pixel
	canvas.transform = Transform2D()
	SideTraces.paint_shade(canvas, motion.frame, SHADE)
	canvas.tolerance = AFTERIMAGE_STRAY_PX * pixel
	_paint_afterimages()
	canvas.tolerance = STRAY_PX * pixel
	motion.fx.paint(canvas, motion, false)
	_painter.paint(motion.frame, motion.strands.points, look, face)
	SideTraces.paint_rush(canvas, motion.frame, motion.get_seconds())
	if motion.fx.ink == null:
		SideTraces.paint_trail(canvas, motion.trail, motion.weapon.trail_color)
	motion.fx.paint(canvas, motion, true)


# The oldest first; once the blow is over the ones left grow paler.
func _paint_afterimages() -> void:
	var count := motion.afterimages.size()
	var is_leaving := motion.frame.pose.v[SidePose.GHOST] >= 1.0
	for index: int in count:
		var image := motion.afterimages[index]
		var age := count - 1 - index + (0 if is_leaving else SideMotion.AFTERIMAGES - count)
		_painter.paint(image.frame, image.points, look, face, age, image.travel - motion.travel)


func _get_pixels_per_unit() -> float:
	if _asked_pixels > 0.0:
		return _asked_pixels
	if not is_inside_tree():
		return 1.0
	return absf((get_viewport().get_final_transform() * get_global_transform_with_canvas()).get_scale().y)
