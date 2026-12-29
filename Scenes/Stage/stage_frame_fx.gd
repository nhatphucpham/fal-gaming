class_name StageFrameFx
extends Control
## The part of the playing effects that covers the frame: lines, ink, an
## eye in close-up, and what they do to the colours of the picture below.
## StageFx keeps the list and says when to paint. The shader that reads the
## picture back is there only while an effect asks for it.

const _GRADE_SHADER: Shader = preload("res://Scenes/Stage/grade.gdshader")
## Apart from the other, for it has the picture blurred, which costs.
const _MEMORY_SHADER: Shader = preload("res://Scenes/Stage/memory.gdshader")

var shots: Array[FxShot]
## From the stage to the frame's pixels.
var world: Transform2D

var _pen := FxPen.new()
var _glass := ColorRect.new()
var _grade := ShaderMaterial.new()
var _memory := ShaderMaterial.new()


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_grade.shader = _GRADE_SHADER
	_memory.shader = _MEMORY_SHADER
	_glass.material = _grade
	_glass.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_glass.show_behind_parent = true
	_glass.visible = false
	_glass.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_glass)


func _draw() -> void:
	var grade: FxFrame.Grade
	_pen.fit(self)
	for shot: FxShot in shots:
		var effect := shot.effect
		if effect.over.is_valid() or effect.grade.is_valid():
			shot.fit_frame(size)
		if effect.over.is_valid():
			shot.focus = _get_focus(shot)
			_pen.begin(shot.home, shot.get_opacity(), shot.get_seed())
			effect.over.call(_pen, shot)
		if effect.grade.is_valid():
			grade = effect.grade.call(shot)
			grade.fade(shot.get_opacity())
	_pen.canvas.commit(get_canvas_item())
	_show_grade.call_deferred(grade)


func _get_focus(shot: FxShot) -> Vector2:
	if shot.actor == null:
		return shot.frame.get_center()
	return shot.home.affine_inverse() * (world * shot.actor.get_seen_chest())


func _show_grade(grade: FxFrame.Grade) -> void:
	_glass.visible = grade != null and grade.is_seen()
	if not _glass.visible:
		return
	if grade.memory > 0.0:
		_glass.material = _memory
		_memory.set_shader_parameter(&"size", _glass.size)
		_memory.set_shader_parameter(&"strength", grade.memory)
		for field: StringName in [&"veil", &"time", &"shift"]:
			_memory.set_shader_parameter(field, grade.get(field))
		return
	_glass.material = _grade
	_grade.set_shader_parameter(&"size", _glass.size)
	for field: StringName in [&"grey", &"negative", &"tint", &"lift", &"rim", &"rim_from", &"edge", &"edge_from"]:
		_grade.set_shader_parameter(field, grade.get(field))
