class_name BeastPen
extends RefCounted
## Draws an animal's shapes on a ShapeCanvas: ink lines go behind the fill
## of the same colour group, so a body melts into one with a line only
## around the outside. `line` widths are half of what is drawn, since the
## fill covers the inner half.
## [codeblock]
## pen.shape(ear, coat.base, 1.4)
## pen.clip(ear)
## pen.fill(inside, coat.shade)
## pen.unclip()
## [/codeblock]

const INK := SidePalette.INK

var canvas := ShapeCanvas.new()
## Where the whole animal is painted.
var place := Transform2D()


## Draws in a space of its own from now on, such as the head's.
func enter(local: Transform2D) -> void:
	canvas.transform = place * local


func leave() -> void:
	canvas.transform = place


func fill(points: PackedVector2Array, color: Color) -> void:
	canvas.fill(points, color)


func ink(points: PackedVector2Array, line: float) -> void:
	canvas.stroke_behind(points, INK, SideLine.outline(line * 2.0))


func shape(points: PackedVector2Array, color: Color, line: float) -> void:
	ink(points, line)
	fill(points, color)


## An open line of this width.
func line(points: PackedVector2Array, color: Color, width: float) -> void:
	canvas.stroke(points, false, color, SideLine.line(color, width))


## Ink under a coloured line `core` wide, `edge` wider in all.
func line_around(points: PackedVector2Array, core: float, edge: float) -> void:
	canvas.stroke(points, false, INK, SideLine.around(core, edge))


## The same all the way round.
func outline(points: PackedVector2Array, color: Color, width: float) -> void:
	canvas.stroke(points, true, color, SideLine.line(color, width))


## What follows shows only inside `points`.
func clip(points: PackedVector2Array) -> void:
	canvas.push_clip(points)


func unclip(count: int = 1) -> void:
	canvas.pop_clip(count)


func dot(at: Vector2, radius: float, color: Color) -> void:
	fill(oval(at, Vector2(radius, radius)), color)


static func oval(at: Vector2, radius: Vector2) -> PackedVector2Array:
	return SideBrush.ellipse(at, radius, 0.0, 40 if radius.x > 2.0 else 20)
