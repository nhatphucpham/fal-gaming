class_name CreatureFigure
extends Node2D
## Shows a CreatureMotion on screen: shade, effects and the animal, with its
## rider if it has one, as one triangle array. It paints only when told to
## (`refresh`), so its owner decides how often. The origin is on the ground
## under the animal's middle; it looks right.
## [codeblock]
## var figure := CreatureFigure.new(CreatureRig.make(&"fox"))
## add_child(figure)
## figure.motion.play(CreatureMoves.SIT)
## figure.refresh()
## [/codeblock]

var motion: CreatureMotion
var has_shade: bool = true
## Sits on a horse; may be null.
var rider: BeastRider:
	set(value):
		rider = value
		_lay_tack()
## Saddled and bridled, though nobody rides it.
var is_saddled: bool = false:
	set(value):
		is_saddled = value
		_lay_tack()


## In degrees: how steeply it is looked down on. Above 0 it is
## AboveCreature's drawing, not the side view's.
var pitch: float = 0.0:
	set(value):
		if value != pitch:
			pitch = value
			_above = AboveCreature.make(motion.rig, AboveView.new(value)) if value > 0.0 else null

var _above: AboveCreature
## Set while a mesh is made, which is on no screen yet.
var _asked_pixels: float = 0.0


func _init(rig: CreatureRig) -> void:
	motion = CreatureMotion.new(rig)


func _lay_tack() -> void:
	var tack := Callable()
	if rider != null:
		tack = rider.paint.bind(motion.rig.pen, motion)
	elif is_saddled:
		tack = func() -> void: BeastTack.paint_waiting(motion.rig.pen, (motion.rig as BeastRig).frame)
	(motion.rig as BeastRig).paint_tack = tack


## Paints the motion's present moment on the next frame.
func refresh() -> void:
	queue_redraw()


func get_triangle_count() -> int:
	return motion.rig.pen.canvas.get_triangle_count()


func _draw() -> void:
	record()
	motion.rig.pen.canvas.commit(get_canvas_item())


## The motion's present moment as a mesh, to be shown many times: for herds
## too far away to be painted afresh. `pixels` a unit of it will have.
func make_mesh(pixels: float) -> ArrayMesh:
	_asked_pixels = pixels
	record()
	_asked_pixels = 0.0
	return motion.rig.pen.canvas.make_mesh()


## Fills the canvas without showing it.
func record() -> void:
	var rig := motion.rig
	var canvas := rig.pen.canvas
	motion.solve()
	canvas.clear()
	var pixel := 1.0 / maxf(_get_pixels_per_unit(), 0.01)
	canvas.feather = SideFigure.FEATHER_PX * pixel
	SideLine.set_pixel(pixel)
	canvas.tolerance = SideFigure.STRAY_PX * pixel
	rig.pen.leave()
	if _above != null:
		_record_above()
		return
	var shade := rig.get_shade()
	if has_shade and shade.y > 0.0:
		rig.pen.fill(BeastPen.oval(Vector2(shade.x, 1.0), Vector2(shade.y, shade.z)), SideFigure.SHADE)
	motion.fx.paint(rig, motion.travel, false)
	if rider != null:
		rider.face.is_mirrored = scale.x < 0.0
		rider.paint_fx(rig.pen, false)
	rig.paint(motion.clock)
	if rider != null:
		rider.paint_beside(rig.pen)
		rider.paint_fx(rig.pen, true)
	motion.fx.paint(rig, motion.travel, true)


## Where a point of the side view is on the picture as it is seen now.
func see(point: Vector2) -> Vector2:
	return _above.see(point) if _above != null else point


func _record_above() -> void:
	var rig := motion.rig
	var pen := rig.pen
	# Effects are drawings of a side view; they only lie down a little.
	var lying := Transform2D(0.0, Vector2(1.0, cos(deg_to_rad(pitch))), 0.0, Vector2.ZERO)
	pen.fill(_above.get_shade(), SideFigure.SHADE)
	pen.place = lying
	pen.leave()
	motion.fx.paint(rig, motion.travel, false)
	if rider != null:
		rider.face.is_mirrored = scale.x < 0.0
		rider.paint_fx(pen, false, lying)
	pen.place = Transform2D()
	pen.leave()
	_above.paint(motion.clock, rider, is_saddled)
	pen.place = lying
	pen.leave()
	if rider != null:
		rider.paint_fx(pen, true, lying)
	motion.fx.paint(rig, motion.travel, true)
	pen.place = Transform2D()
	pen.leave()


func _get_pixels_per_unit() -> float:
	if _asked_pixels > 0.0:
		return _asked_pixels
	if not is_inside_tree():
		return 1.0
	return absf((get_viewport().get_final_transform() * get_global_transform_with_canvas()).get_scale().y)
