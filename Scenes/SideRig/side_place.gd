class_name SidePlace
extends RefCounted
## A table and a stool of the prop store that a figure sits at in place of
## the ones its clips bring along. The figure paints the table between its
## body and its near arm; the stool stands behind it by itself.
## [codeblock]
## figure.take_seat(seat)
## [/codeblock]

## func(brush: SideBrush) -> void: paints the table and what is on it.
var paint_table: Callable
## func(point: Vector3) -> Vector2: where a point of the clips' furniture (x
## along the way the figure looks, y up, z to its near side) is seen on the
## figure's canvas.
var see: Callable
var has_table: bool = false
## How much higher that seat or table is than the clips' own, in rig units.
var height: float = 0.0


## How far a figure in `pose` is raised by now: as far as it has sat down.
func get_lift(pose: PackedFloat32Array) -> float:
	return height * get_lift_share(pose)


## 0 while it stands beside it, 1 once it is seated or at work there.
func get_lift_share(pose: PackedFloat32Array) -> float:
	const UP: float = 50.0
	const DOWN: float = 29.8
	if pose[SidePose.TABLE] == SideProps.Table.NONE:
		return 0.0
	if pose[SidePose.TABLE] == SideProps.Table.DESK:
		return minf(pose[SidePose.SET], 1.0)
	return clampf(inverse_lerp(UP, DOWN, pose[SidePose.HY]), 0.0, 1.0)
