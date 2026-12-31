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

## In degrees: how steeply it is looked down on. Above 0 it is AbovePainter's
## drawing, not the side view's.
var pitch: float = 0.0:
	set(value):
		if value != pitch:
			pitch = value
			_view = null

## What it sits at in place of its clips' own furniture, or null.
var seat: SidePlace

var _painter := SidePainter.new()
var _above := AbovePainter.new(_painter.brush)
## Null until it is asked for.
var _view: AboveView
## How many pixels a unit has where it will be shown; 0 to ask the screen.
var _asked_pixels: float = 0.0


func _init(worn: SideLook) -> void:
	look = worn
	motion = SideMotion.new(worn)


## Paints the motion's present moment on the next frame.
func refresh() -> void:
	queue_redraw()


## Takes a prop into its hands, or none with null.
func carry(carried: SideCarried) -> void:
	motion.carried = carried
	_painter.carried = carried
	_above.carried = carried


## Sits down at a table or on a stool that is there, or null.
func take_seat(taken: SidePlace) -> void:
	seat = taken
	_painter.seat = taken
	_above.seat = taken


## How far off the ground that takes it, in rig units.
func get_lift() -> float:
	return seat.get_lift(motion.frame.pose.v) if seat != null and motion.frame != null else 0.0


## Whether it is AbovePainter's drawing: from a height, or because it is down on
## the ground and seen end on.
func is_seen_from_above() -> bool:
	return get_seen_pitch() > 0.0


## In degrees, `pitch` or how steeply one who is down has to be looked at.
func get_seen_pitch() -> float:
	return maxf(pitch, motion.get_low_pitch())


# One who lies with the feet to us keeps to its place on the ground: the way
# down the picture is most of a body long.
func _get_view() -> AboveView:
	const BELOW: float = 9.0
	const NEAR: float = 210.0
	const HEAD: float = 9.0
	var seen := get_seen_pitch()
	if _view == null or _view.pitch != seen:
		_view = AboveView.new(seen)
	_view.lift = 0.0
	_view.distance = AboveView.DISTANCE
	if seen > pitch:
		# From close by, or a body end on looks as if it stood.
		_view.distance = lerpf(AboveView.DISTANCE, NEAR, motion.get_lying())
		var lowest := _view.project(motion.frame.stand(motion.frame.local[SideRig.CROWN], 0.0)).y + HEAD
		for joint: int in [SideRig.SOLE, SideRig.SOLE_B, SideRig.KN, SideRig.KN_B, SideRig.HA, SideRig.HA_B]:
			lowest = maxf(lowest, _view.project(motion.frame.stand(motion.frame.local[joint], 0.0)).y)
		_view.lift = maxf(lowest - BELOW, 0.0)
	return _view


## Where a point of the figure's flat space is seen from above, where it
## `is_seen_from_above`.
func see(point: Vector2) -> Vector2:
	return see_aside(point, 0.0)


## The same, `z` to its near side.
func see_aside(point: Vector2, z: float) -> Vector2:
	return _get_view().project(motion.frame.stand(point, z))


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
	SideLine.set_pixel(pixel)
	canvas.transform = Transform2D()
	if is_seen_from_above():
		_get_view()
		_record_above(canvas, pixel)
		return
	canvas.transform = Transform2D(0.0, Vector2(0.0, get_lift()))
	SideTraces.paint_shade(canvas, motion.frame, SHADE)
	canvas.transform = Transform2D()
	canvas.tolerance = AFTERIMAGE_STRAY_PX * pixel
	_paint_afterimages()
	canvas.tolerance = STRAY_PX * pixel
	motion.fx.paint(canvas, motion, false)
	# A blade that comes round the far side leaves its trail behind the body.
	var is_trail_behind := motion.trail.any(func(point: SideMotion.TrailPoint) -> bool: return point.is_far)
	if is_trail_behind and motion.fx.ink == null:
		SideTraces.paint_trail(canvas, motion.trail, motion.weapon.trail_color)
	_painter.paint(motion.frame, motion.strands.points, look, face)
	SideTraces.paint_rush(canvas, motion.frame, motion.get_seconds())
	if not is_trail_behind and motion.fx.ink == null:
		SideTraces.paint_trail(canvas, motion.trail, motion.weapon.trail_color)
	motion.fx.paint(canvas, motion, true)


## Paints the near arm alone on `over`, to lie before somebody on the back.
func record_near_arm(over: ShapeCanvas) -> void:
	over.clear()
	if is_seen_from_above():
		return
	var pixel := 1.0 / maxf(_get_pixels_per_unit(), 0.01)
	over.feather = FEATHER_PX * pixel
	over.tolerance = STRAY_PX * pixel
	_painter.paint_near_arm(motion.frame, motion.strands.points, look, face, over)


func _record_above(canvas: ShapeCanvas, pixel: float) -> void:
	var frame := motion.frame
	# Effects are drawings of a side view; they only lie down a little.
	var lying := Transform2D(0.0, Vector2(1.0, cos(deg_to_rad(_view.pitch))), 0.0, Vector2.ZERO)
	canvas.transform = Transform2D(0.0, Vector2(0.0, get_lift() * lying.y.y))
	SideTraces.paint_shade_above(canvas, frame, SHADE, _view)
	canvas.transform = Transform2D()
	canvas.tolerance = AFTERIMAGE_STRAY_PX * pixel
	_paint_afterimages()
	canvas.tolerance = STRAY_PX * pixel
	motion.fx.base = lying
	motion.fx.paint(canvas, motion, false)
	_above.paint(frame, motion.strands.points, look, face, _view)
	if motion.fx.ink == null:
		var hand := AboveSolid.new(frame).at[SideRig.HA].z
		SideTraces.paint_trail(canvas, SideTraces.see_from_above(motion.trail, _view, hand), motion.weapon.trail_color)
	motion.fx.paint(canvas, motion, true)
	motion.fx.base = Transform2D()


# The oldest first; once the blow is over the ones left grow paler.
func _paint_afterimages() -> void:
	var count := motion.afterimages.size()
	var is_leaving := motion.frame.pose.v[SidePose.GHOST] >= 1.0
	for index: int in count:
		var image := motion.afterimages[index]
		var age := count - 1 - index + (0 if is_leaving else SideMotion.AFTERIMAGES - count)
		if is_seen_from_above():
			_above.paint(image.frame, image.points, look, face, _view, age, image.travel - motion.travel)
		else:
			_painter.paint(image.frame, image.points, look, face, age, image.travel - motion.travel)


func _get_pixels_per_unit() -> float:
	if _asked_pixels > 0.0:
		return _asked_pixels
	if not is_inside_tree():
		return 1.0
	return absf((get_viewport().get_final_transform() * get_global_transform_with_canvas()).get_scale().y)
