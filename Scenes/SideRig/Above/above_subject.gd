class_name AboveSubject
extends RefCounted
## One figure at one moment as the painters of the view from above need it:
## where it stands, how it is seen and what it wears. `s` is what the side
## view's painters read, its joints moved to where they are seen from above,
## so whatever hands hold is painted by the same code in both views.

var view: AboveView
var solid: AboveSolid
var brush: SideBrush
var s: SideSubject
var shape: AboveShape


func _init(seen_by: AboveView, on: SideBrush, subject: SideSubject) -> void:
	view = seen_by
	brush = on
	s = subject
	solid = AboveSolid.new(s.frame)
	shape = AboveShape.get_shape(s.frame.body.head)
	s.at = view.project_all(solid.at)


func joint(first: int, side: int) -> Vector3:
	return solid.at[first + side]


func color(id: int) -> Color:
	return s.colors[id]


func get_depth(first: int, side: int = 0) -> float:
	return view.get_depth(solid.at[first + side])


## See SideBrush.shade_edge.
func shade(area: PackedVector2Array, dark: Color, by := SideBrush.FROM_LIGHT) -> void:
	brush.shade_edge(area, dark, by)


## A line on a surface: only where that is turned to the eye.
func trace(points: PackedVector3Array, normals: PackedVector3Array, tone: Color, width: float) -> void:
	for run: PackedVector2Array in view.trace(points, normals):
		brush.trim(run, tone, width)


## Places counted from the end of the neck, see SideSpots.on_body.
func get_neck_spots() -> SideSpots:
	var neck := solid.at[SideRig.NECK]
	var seeing := func(at: Vector3) -> Vector2: return view.project(neck + solid.ahead * at.x - solid.up * at.y + solid.side * at.z)
	return SideSpots.new(seeing, Vector3(solid.ahead.dot(view.out), -solid.up.dot(view.out), solid.side.dot(view.out)), view.get_size(neck))
