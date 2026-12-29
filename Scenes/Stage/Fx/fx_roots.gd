class_name FxRoots
extends RefCounted
## Paints roots that take one of the cast: they break out under the feet,
## coil up the body and let go of it when it is dead (StageRoots has the
## times).


func root_grab_behind(pen: FxPen, p: FxShot) -> void:
	StageRoots.paint_grip_behind(pen, StageRoots.Bark.new(), p.time, _get_left(p), p.get_seed())


func root_grab(pen: FxPen, p: FxShot) -> void:
	StageRoots.paint_grip(pen, StageRoots.Bark.new(), p.time, p.get_seed())


# Back into the ground at last.
func _get_left(p: FxShot) -> float:
	return 0.55 * (1.0 - FxPen.part(p.time, p.seconds - 0.9, p.seconds))
