class_name SideNeck
extends RefCounted
## The neck between the head and the collar. From the side the base of the
## skull slants into it and the throat curves in under the chin; its shade
## is the jaw's. Torsos fill it before their own cloth.
## [codeblock]
## SideNeck.new(s).paint(brush, s)
## [/codeblock]

const _STEPS: int = 4

var outline: PackedVector2Array
var shade: PackedVector2Array

var _skull: SideSkull
var _wide: float
var _neck: Vector2
var _face: float
var _head: Transform2D
var _body: Transform2D ## From the neck's end, y down the back.


## A bald head's nape is seen, so its skull runs into the neck in one line.
func _init(s: SideSubject, is_bald: bool = false) -> void:
	_skull = SideSkull.get_skull(s.frame.body.head, s.look.visage)
	_wide = _skull.neck_width
	_neck = s.at[SideRig.NECK]
	_face = s.frame.face
	var is_turned := s.is_full and not s.is_quarter
	_head = _skull.get_place(s, s.frame.head_facing if is_turned else s.frame.head_turn)
	if is_turned:
		_outline_full()
		return
	# A neck that juts ahead leans its own way, others lean with the back.
	var up := _neck - (s.at[SideRig.WAIST] if s.frame.body.neck_jut == 0.0 else s.frame.project(s.frame.trunk.nape))
	_body = Transform2D(0.0, Vector2(_face, 1.0), 0.0, _neck) * Transform2D(atan2(up.x, -up.y) * _face, Vector2.ZERO)
	if s.is_quarter:
		_outline_quarter(is_bald)
	else:
		_outline_side(is_bald)


func paint(brush: SideBrush, s: SideSubject) -> void:
	brush.add(outline, s.colors[SidePalette.SKIN])
	brush.shade_area(shade, s.colors[SidePalette.SKIN_DARK])
	brush.flush()


## The jaw's shade again, over a body that has been painted across the neck.
func cast_shade(brush: SideBrush, s: SideSubject) -> void:
	brush.canvas.push_clip(outline)
	brush.fill(shade, s.colors[SidePalette.SKIN_DARK])
	brush.canvas.pop_clip(1)


func _outline_full() -> void:
	var top := _head * Vector2(0.0, -6.0)
	var chin := _head * Vector2(0.0, 1.4)
	var middle := top.lerp(_neck, 0.7)
	var foot := _neck + Vector2(0.0, 3.0)
	var half := Vector2(_wide, 0.0)
	outline = _curve([top - half * 3.0, middle - half * 2.7, foot - half * 3.5])
	outline.append_array(_curve([foot + half * 3.5, middle + half * 2.7, top + half * 3.0]))
	shade = PackedVector2Array([Vector2(chin.x - 14.0, top.y - 4.0), Vector2(chin.x + 14.0, top.y - 4.0)])
	shade.append_array(_curve([chin + Vector2(9.0, -4.0), chin + Vector2(3.0, -0.5), chin + Vector2(-0.6, 0.2), chin + Vector2(-9.0, -1.4)]))


func _outline_quarter(is_bald: bool) -> void:
	if is_bald:
		outline = _curve([_on_head(-8.1, -9.8), _on_head(-8.1, -7.5), _on_head(-7.6, -6.3), _on_head(-7.0, -4.6).lerp(_on_body(-5.6 * _wide, -4.4), 0.25),
			_on_head(-6.4, -1.4).lerp(_on_body(-5.4 * _wide, -2.6), 0.55), _on_body(-5.8 * _wide, 1.2)])
	else:
		outline = _curve([_thick(-5.7, -7.0), _thick(-6.0, -4.8), _thick(-5.7, -2.6), _thick(-5.4, -0.4).lerp(_on_body(-5.4 * _wide, -2.6), 0.4), _on_body(-5.6 * _wide, 1.2)])
	outline.append_array(_curve([_on_body(2.2 * _wide, 1.6), _thick(2.9, 1.4).lerp(_on_body(2.0 * _wide, -1.0), 0.5), _thick(3.2, -0.4), _thick(3.9, -1.2)]))
	outline.append_array([_thick(3.0, -7.0), _thick(-5.0, -8.0)])
	shade = PackedVector2Array([_on_head(-7.0, -8.0)])
	shade.append_array(_curve([_on_head(-6.4, -6.0), _on_head(-3.8, -3.0), _on_head(-1.4, -1.0), _on_head(1.0, 0.4), _on_head(3.0, 1.2), _on_head(6.0, 0.6)]))
	shade.append(_on_head(7.0, -6.0))


func _outline_side(is_bald: bool) -> void:
	const BULL_NECK: float = 1.4
	var nape: Array[Vector2] = []
	var low := _on_head(_spread(-4.4), -0.6).lerp(_on_body(_spread(-3.6), -3.0), 0.5)
	if not is_bald:
		nape = [_on_head(-9.9, -6.4), _on_head(-8.8, -5.0), _on_head(_spread(-6.7), -3.7), _on_head(_spread(-4.9), -2.4), low]
	elif _wide > BULL_NECK:
		nape = [_on_head(-10.6, -10.0), _on_head(-10.8, -6.9), _on_head(-9.9, -5.3), _on_head(-8.9, -3.7)]
	else:
		nape = [_on_head(-10.6, -10.0), _on_head(-10.8, -6.9), _on_head(-9.9, -5.3), _on_head(-8.0, -3.7), _on_head(-5.8, -2.0), low]
	nape.append_array([_on_body(_spread(-3.5), -1.0), _on_body(_spread(-4.2), 1.8)])
	outline = _curve(nape)
	outline.append_array(_curve([_on_body(_spread(1.6), 2.4), _on_body(_spread(1.3), 0.2), _on_head(_spread(1.6), 1.0).lerp(_on_body(_spread(1.5), -1.6), 0.5),
		_on_head(_spread(2.8), -0.6), _on_head(5.0, -1.8)]))
	outline.append_array([_on_head(3.4, -10.0), _on_head(-4.8, -10.0)])
	shade = PackedVector2Array([_on_head(-10.7, -7.6)])
	shade.append_array(_curve([_on_head(-7.4, -1.8), _on_head(-4.4, -0.5), _on_head(-0.8, 0.8), _on_head(1.5, 2.2), _on_head(4.6, 3.4)]))
	shade.append_array([_on_head(9.4, -1.8), _on_head(4.6, -10.0)])


func _on_head(x: float, y: float) -> Vector2:
	return _head * Vector2(x, y)


func _on_body(x: float, y: float) -> Vector2:
	return _body * Vector2(x, y)


# Wider for a thicker neck, about its middle.
func _spread(x: float) -> float:
	return -1.0 + (x + 1.0) * _wide


func _thick(x: float, y: float) -> Vector2:
	return _on_head(-1.4 + (x + 1.4) * _wide, y)


static func _curve(points: Array[Vector2]) -> PackedVector2Array:
	return ShapeCanvas.smooth(PackedVector2Array(points), _STEPS)
