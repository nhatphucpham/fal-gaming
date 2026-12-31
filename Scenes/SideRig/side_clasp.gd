class_name SideClasp
extends Node2D
## The bearer's near arm once more, over the thigh of who is on the back: a
## child of who is carried, drawn after them.
## [codeblock]
## clasp.show_arm(bearer.figure, bearer_x - own_x)
## [/codeblock]

var _bearer: SideFigure
var _canvas := ShapeCanvas.new()


## The arm of `bearer`, whose place is `ahead` of this one's parent.
func show_arm(bearer: SideFigure, ahead: float) -> void:
	_bearer = bearer
	transform = Transform2D(0.0, Vector2(ahead, 0.0)) * bearer.transform
	material = bearer.material
	queue_redraw()


func _draw() -> void:
	if is_instance_valid(_bearer):
		_bearer.record_near_arm(_canvas)
		_canvas.commit(get_canvas_item())
